package com.techcommerce.auth;

import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class LoginAttemptService {

    static final int MAX_FAILED_ATTEMPTS_PER_IP = 5;
    static final int MAX_DISTRIBUTED_FAILURES_PER_EMAIL = 20;
    static final long LOCK_DURATION_SECONDS = 900; // 15 minutes
    private static final int MAX_TRACKED_KEYS = 10_000;

    private record AttemptState(int failures, Instant lockedUntil, Instant lastSeen) {}

    private final ConcurrentHashMap<String, AttemptState> ipEmailAttempts = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, AttemptState> emailDistributedAttempts = new ConcurrentHashMap<>();

    public boolean isLocked(String clientIp, String email, Instant now) {
        return isEntryLocked(ipEmailAttempts, ipKey(clientIp, email), now);
    }

    public boolean isDistributedLocked(String email, Instant now) {
        return isEntryLocked(emailDistributedAttempts, normalizeEmail(email), now);
    }

    public boolean hasTrackedFailuresForEmail(String email, Instant now) {
        String norm = normalizeEmail(email);
        AttemptState dist = emailDistributedAttempts.get(norm);
        if (dist != null && dist.failures() > 0 && dist.lastSeen().plusSeconds(LOCK_DURATION_SECONDS).isAfter(now)) {
            return true;
        }
        String suffix = "|" + norm;
        for (Map.Entry<String, AttemptState> entry : ipEmailAttempts.entrySet()) {
            if (entry.getKey().endsWith(suffix)) {
                AttemptState st = entry.getValue();
                if (st.failures() > 0 && st.lastSeen().plusSeconds(LOCK_DURATION_SECONDS).isAfter(now)) {
                    return true;
                }
            }
        }
        return false;
    }

    public boolean recordFailure(String clientIp, String email, Instant now) {
        if (ipEmailAttempts.size() >= MAX_TRACKED_KEYS) {
            evictExpired(ipEmailAttempts, now);
        }
        if (emailDistributedAttempts.size() >= MAX_TRACKED_KEYS) {
            evictExpired(emailDistributedAttempts, now);
        }
        AttemptState ipState = increment(ipEmailAttempts, ipKey(clientIp, email), MAX_FAILED_ATTEMPTS_PER_IP, now);
        increment(emailDistributedAttempts, normalizeEmail(email), MAX_DISTRIBUTED_FAILURES_PER_EMAIL, now);
        return ipState.lockedUntil() != null && ipState.lockedUntil().isAfter(now);
    }

    public void recordSuccess(String clientIp, String email) {
        ipEmailAttempts.remove(ipKey(clientIp, email));
        emailDistributedAttempts.remove(normalizeEmail(email));
    }

    public void clearAll() {
        ipEmailAttempts.clear();
        emailDistributedAttempts.clear();
    }

    private static boolean isEntryLocked(ConcurrentHashMap<String, AttemptState> map, String key, Instant now) {
        AttemptState state = map.get(key);
        if (state == null || state.lockedUntil() == null) {
            return false;
        }
        if (state.lockedUntil().isAfter(now)) {
            return true;
        }
        map.remove(key, state);
        return false;
    }

    private static AttemptState increment(ConcurrentHashMap<String, AttemptState> map, String key, int maxAttempts, Instant now) {
        return map.compute(key, (ignored, current) -> {
            if (current != null && current.lockedUntil() != null && !current.lockedUntil().isAfter(now)) {
                current = null;
            }
            if (current != null && current.lastSeen().plusSeconds(LOCK_DURATION_SECONDS).isBefore(now)) {
                current = null;
            }
            int nextFailures = (current == null ? 0 : current.failures()) + 1;
            Instant lockUntil = nextFailures >= maxAttempts
                    ? now.plusSeconds(LOCK_DURATION_SECONDS)
                    : (current != null ? current.lockedUntil() : null);
            return new AttemptState(nextFailures, lockUntil, now);
        });
    }

    private static void evictExpired(ConcurrentHashMap<String, AttemptState> map, Instant now) {
        Instant cutoff = now.minusSeconds(LOCK_DURATION_SECONDS);
        for (Map.Entry<String, AttemptState> entry : map.entrySet()) {
            AttemptState st = entry.getValue();
            boolean lockExpired = st.lockedUntil() == null || !st.lockedUntil().isAfter(now);
            if (lockExpired && st.lastSeen().isBefore(cutoff)) {
                map.remove(entry.getKey(), st);
            }
        }
        if (map.size() >= MAX_TRACKED_KEYS) {
            map.clear();
        }
    }

    private static String normalizeEmail(String email) {
        return email == null ? "" : email.trim().toLowerCase();
    }

    private static String ipKey(String clientIp, String email) {
        String ip = (clientIp == null || clientIp.isBlank()) ? "unknown" : clientIp.trim();
        return ip + "|" + normalizeEmail(email);
    }
}
