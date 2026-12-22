package com.techcommerce.auth;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface PasswordResetTokenRepository extends JpaRepository<PasswordResetToken, Long> {

    Optional<PasswordResetToken> findByTokenHash(String tokenHash);

    boolean existsByUserIdAndUsedAtIsNullAndCreatedAtAfter(Long userId, Instant since);

    List<PasswordResetToken> findByUserIdAndUsedAtIsNull(Long userId);

    default void invalidateAll(Long userId) {
        List<PasswordResetToken> open = findByUserIdAndUsedAtIsNull(userId);
        open.forEach(t -> t.setUsedAt(Instant.now()));
        saveAll(open);
    }
}
