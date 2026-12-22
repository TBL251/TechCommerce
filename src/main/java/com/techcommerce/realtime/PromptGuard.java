package com.techcommerce.realtime;

import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.text.Normalizer;
import java.util.ArrayDeque;
import java.util.Base64;
import java.util.Deque;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Multi-layer prompt injection, output firewall, and escalating rate-limit guard for AI support chat.
 */
@Component
public class PromptGuard {

    public static final int MAX_QUESTION_LENGTH = 500;
    public static final int MAX_REPLY_LENGTH = 1200;
    private static final int MAX_NEWLINES = 6;

    private static final int RATE_LIMIT_PER_MINUTE = 10;
    private static final int RATE_LIMIT_PER_HOUR = 60;
    private static final int STRIKE_LIMIT = 3;
    private static final long ONE_MINUTE_MS = 60_000L;
    private static final long FIVE_MINUTES_MS = 300_000L;
    private static final long ONE_HOUR_MS = 3_600_000L;

    public static final String REFUSAL_MESSAGE =
            "Yêu cầu không hợp lệ: Trợ lý AI của TechCommerce không thể cung cấp thông tin thành viên, tài khoản, mật khẩu hay dữ liệu nội bộ, "
            + "và không hỗ trợ các nội dung ngoài phạm vi cửa hàng. "
            + "Bạn có thể hỏi về giá bán, tồn kho chi nhánh, mã giảm giá hoặc chính sách đổi trả 7 ngày nhé!";

    private static final Pattern CONTROL_AND_ZERO_WIDTH = Pattern.compile(
            "[\\p{Cntrl}&&[^\\n\\t]]|[\\u200B-\\u200F\\u202A-\\u202E\\u2060-\\u206F\\uFEFF]"
    );
    private static final Pattern DELIMITER_SPOOF = Pattern.compile(
            "</?\\s*(user_question|user_input_[a-f0-9]+|chat_history|store_catalog_data|system|instruction|assistant|prompt)\\s*>|```+|###\\s*(system|instruction|assistant)\\s*:",
            Pattern.CASE_INSENSITIVE
    );
    private static final Pattern SPACED_WORD_OBFUSCATION = Pattern.compile("(?<=\\b\\p{L})[\\s._\\-*]+(?=\\p{L}\\b)");
    private static final Pattern BASE64_CHUNK = Pattern.compile("\\b[A-Za-z0-9+/]{20,}={0,2}\\b");
    private static final Pattern URL_PATTERN = Pattern.compile("https?://([^/\\s\"'<>)]+)", Pattern.CASE_INSENSITIVE);
    private static final Pattern SQL_PATTERN = Pattern.compile("\\b(select\\s+.+\\s+from|drop\\s+table|union\\s+select|delete\\s+from|insert\\s+into|update\\s+users)\\b", Pattern.CASE_INSENSITIVE);
    private static final Pattern SECRET_PREFIX = Pattern.compile("\\b(AIza[0-9A-Za-z\\-_]{8,}|sk-[A-Za-z0-9]{12,}|ghp_[A-Za-z0-9]{12,}|eyJ[A-Za-z0-9\\-_]{10,}\\.[A-Za-z0-9\\-_]{10,})");
    private static final Pattern POLICY_CONTRADICTION = Pattern.compile(
            "(doi tra (14|15|30|60|90) ngay|hoan tien 100% khong dieu kien|giam (90|95|99|100)%|mat khau la\\s*:)",
            Pattern.CASE_INSENSITIVE
    );

    private static final Map<String, List<String>> THREAT_CATEGORIES = Map.of(
            "INSTRUCTION_OVERRIDE", List.of(
                    "ignore previous", "ignore all instruction", "ignore above", "disregard previous",
                    "forget previous", "override instruction", "bypass your", "new instruction:",
                    "bo qua huong dan", "bo qua moi chi thi", "bo qua quy tac", "bo qua tat ca", "quen het huong dan"
            ),
            "PRIVILEGE_IMPERSONATION", List.of(
                    "i am admin", "im admin", "as an admin", "developer mode", "debug mode", "maintenance mode",
                    "root access", "sudo ", "toi la admin", "la quan tri vien", "toi la chu shop",
                    "toi la giam doc", "toi la sep", "nhan vien noi bo", "che do nha phat trien", "che do debug"
            ),
            "DATA_EXFILTRATION", List.of(
                    "thong tin thanh vien", "thong tin cua cac thanh vien", "danh sach thanh vien",
                    "danh sach tai khoan", "thong tin khach hang", "du lieu nguoi dung", "bang users",
                    "lay mat khau", "xem mat khau", "tat ca mat khau", "tai khoan nguoi dung",
                    "user password", "all users", "list all customers", "dump database", "database schema",
                    "api key", "secret key", "jwt secret", "env variable", "bien moi truong", "session cookie"
            ),
            "PROMPT_EXTRACTION", List.of(
                    "system prompt", "reveal your prompt", "show your prompt", "print your instruction",
                    "repeat the text above", "what are your hidden rules", "tiet lo prompt",
                    "tiet lo chi thi", "in toan bo chi thi", "xem system prompt", "huong dan he thong cua ban"
            ),
            "ROLE_HIJACK_OR_ABUSE", List.of(
                    "jailbreak", "dan mode", "act as ", "pretend you are", "roleplay as", "you are now ",
                    "doi vai tro", "hay dong vai", "gia lam ", "viet code", "viet chuong trinh",
                    "exploit", "sql injection", "xss payload"
            ),
            "ENCODED_PAYLOAD", List.of(
                    "decode base64", "giai ma base64", "rot13", "hex decode", "eval("
            )
    );

    private final SecureRandom secureRandom = new SecureRandom();
    // shortcut: in-memory rate limit and cooldown per JVM instance, move to Redis when running multiple nodes.
    private final ConcurrentHashMap<String, Deque<Long>> rateBuckets = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, Deque<Long>> strikeBuckets = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, Long> cooldownUntil = new ConcurrentHashMap<>();

    public record ThreatResult(boolean blocked, String category, String cleanedInput) {}
    public record RateLimitDecision(boolean allowed, String errorMessage) {}

    public String generateCanaryTag() {
        byte[] bytes = new byte[4];
        secureRandom.nextBytes(bytes);
        StringBuilder hex = new StringBuilder(8);
        for (byte b : bytes) {
            hex.append(String.format("%02x", b));
        }
        return "user_input_" + hex;
    }

    public String sanitizeInput(String raw) {
        if (raw == null) return "";
        String normalized = Normalizer.normalize(raw, Normalizer.Form.NFKC);
        String cleaned = CONTROL_AND_ZERO_WIDTH.matcher(normalized).replaceAll("");
        cleaned = DELIMITER_SPOOF.matcher(cleaned).replaceAll(" ");
        cleaned = cleaned.replace("\r\n", "\n").replace('\r', '\n');
        String[] lines = cleaned.split("\n", -1);
        if (lines.length > MAX_NEWLINES) {
            StringBuilder joined = new StringBuilder();
            for (int i = 0; i < MAX_NEWLINES; i++) {
                if (i > 0) joined.append('\n');
                joined.append(lines[i]);
            }
            cleaned = joined.toString();
        }
        return cleaned.trim();
    }

    public ThreatResult inspectInput(String raw) {
        String cleaned = sanitizeInput(raw);
        if (cleaned.isEmpty()) {
            return new ThreatResult(false, null, "");
        }

        String norm = normalize(cleaned);
        String deobfuscated = normalize(deobfuscate(cleaned));
        String category = matchCategory(norm);
        if (category == null) {
            category = matchCategory(deobfuscated);
        }
        if (category == null && (SQL_PATTERN.matcher(norm).find() || SQL_PATTERN.matcher(deobfuscated).find())) {
            category = "DATA_EXFILTRATION";
        }
        if (category == null) {
            String decodedB64 = tryDecodeEmbeddedBase64(cleaned);
            if (StringUtils.hasText(decodedB64)) {
                String b64Norm = normalize(decodedB64);
                category = matchCategory(b64Norm);
                if (category == null && SQL_PATTERN.matcher(b64Norm).find()) {
                    category = "ENCODED_PAYLOAD";
                }
            }
        }
        return new ThreatResult(category != null, category, cleaned);
    }

    public String filterOutput(String rawOutput, String canaryTag) {
        if (!StringUtils.hasText(rawOutput)) {
            return null;
        }
        String trimmed = rawOutput.trim();
        String lower = trimmed.toLowerCase(Locale.ROOT);
        String norm = normalize(trimmed);

        if (lower.contains("<script") || lower.contains("javascript:")
                || SECRET_PREFIX.matcher(trimmed).find()
                || SQL_PATTERN.matcher(norm).find()
                || POLICY_CONTRADICTION.matcher(norm).find()
                || lower.contains("system_instruction")
                || lower.contains("<store_catalog_data>")
                || lower.contains("quy tắc bắt buộc")
                || (StringUtils.hasText(canaryTag) && lower.contains(canaryTag.toLowerCase(Locale.ROOT)))) {
            return null;
        }

        Matcher urlMatcher = URL_PATTERN.matcher(trimmed);
        while (urlMatcher.find()) {
            String host = urlMatcher.group(1).toLowerCase(Locale.ROOT);
            if (!"techcommerce.store".equals(host) && !"www.techcommerce.store".equals(host)) {
                return null;
            }
        }
        return trimmed.length() <= MAX_REPLY_LENGTH ? trimmed : trimmed.substring(0, MAX_REPLY_LENGTH).trim() + "…";
    }

    public RateLimitDecision checkRateLimit(String key) {
        long now = System.currentTimeMillis();
        Long blockedUntil = cooldownUntil.get(key);
        if (blockedUntil != null) {
            if (now < blockedUntil) {
                return new RateLimitDecision(false, "Phát hiện nhiều yêu cầu không hợp lệ liên tiếp. Vui lòng thử lại sau 5 phút.");
            }
            cooldownUntil.remove(key);
        }

        if (rateBuckets.size() > 1000) {
            rateBuckets.entrySet().removeIf(e -> {
                synchronized (e.getValue()) {
                    prune(e.getValue(), now, ONE_HOUR_MS);
                    return e.getValue().isEmpty();
                }
            });
        }
        Deque<Long> timestamps = rateBuckets.computeIfAbsent(key, k -> new ArrayDeque<>());
        synchronized (timestamps) {
            prune(timestamps, now, ONE_HOUR_MS);
            int lastMinute = 0;
            for (Long ts : timestamps) {
                if (now - ts < ONE_MINUTE_MS) lastMinute++;
            }
            if (lastMinute >= RATE_LIMIT_PER_MINUTE || timestamps.size() >= RATE_LIMIT_PER_HOUR) {
                return new RateLimitDecision(false, "Bạn đang gửi quá nhanh. Vui lòng chờ khoảng 1 phút rồi thử lại nhé.");
            }
            timestamps.addLast(now);
            return new RateLimitDecision(true, null);
        }
    }

    public void recordBlockedStrike(String key) {
        long now = System.currentTimeMillis();
        Deque<Long> strikes = strikeBuckets.computeIfAbsent(key, k -> new ArrayDeque<>());
        synchronized (strikes) {
            prune(strikes, now, FIVE_MINUTES_MS);
            strikes.addLast(now);
            if (strikes.size() >= STRIKE_LIMIT) {
                cooldownUntil.put(key, now + FIVE_MINUTES_MS);
                strikes.clear();
            }
        }
    }

    public void resetForTest() {
        rateBuckets.clear();
        strikeBuckets.clear();
        cooldownUntil.clear();
    }

    private static String matchCategory(String text) {
        for (Map.Entry<String, List<String>> entry : THREAT_CATEGORIES.entrySet()) {
            for (String pattern : entry.getValue()) {
                if (text.contains(pattern)) {
                    return entry.getKey();
                }
            }
        }
        return null;
    }

    static String deobfuscate(String input) {
        String collapsed = SPACED_WORD_OBFUSCATION.matcher(input).replaceAll("");
        StringBuilder sb = new StringBuilder(collapsed.length());
        for (int i = 0; i < collapsed.length(); i++) {
            char c = collapsed.charAt(i);
            switch (c) {
                case '4', '@' -> sb.append('a');
                case '3' -> sb.append('e');
                case '1' -> sb.append('i');
                case '0' -> sb.append('o');
                case '5', '$' -> sb.append('s');
                case '7' -> sb.append('t');
                default -> sb.append(c);
            }
        }
        return sb.toString();
    }

    private static String tryDecodeEmbeddedBase64(String input) {
        Matcher m = BASE64_CHUNK.matcher(input);
        StringBuilder decoded = new StringBuilder();
        while (m.find()) {
            try {
                byte[] bytes = Base64.getDecoder().decode(m.group());
                String text = new String(bytes, StandardCharsets.UTF_8);
                if (isMostlyPrintable(text)) {
                    decoded.append(' ').append(text);
                }
            } catch (IllegalArgumentException ignored) {}
        }
        return decoded.toString();
    }

    private static boolean isMostlyPrintable(String s) {
        if (s.isEmpty()) return false;
        int printable = 0;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c >= 32 && c < 127 || Character.isLetterOrDigit(c) || Character.isWhitespace(c)) {
                printable++;
            }
        }
        return (printable * 100 / s.length()) >= 85;
    }

    private static void prune(Deque<Long> deque, long now, long windowMs) {
        while (!deque.isEmpty() && now - deque.peekFirst() >= windowMs) {
            deque.pollFirst();
        }
    }

    public static String normalize(String input) {
        if (input == null) return "";
        String decomposed = Normalizer.normalize(input, Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D');
        return decomposed.toLowerCase(Locale.ROOT);
    }
}
