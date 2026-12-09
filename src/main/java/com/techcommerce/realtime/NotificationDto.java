package com.techcommerce.realtime;

import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;

public record NotificationDto(
        Long id,
        Long recipientUserId,
        Long storeId,
        String type,
        String title,
        String message,
        String link,
        boolean read,
        Instant createdAt,
        String createdAtFormatted
) {
    private static final DateTimeFormatter VN_FMT =
            DateTimeFormatter.ofPattern("HH:mm · dd/MM").withZone(ZoneId.of("Asia/Ho_Chi_Minh"));

    public static NotificationDto from(Notification entity) {
        Instant ts = entity.getCreatedAt() != null ? entity.getCreatedAt() : Instant.now();
        return new NotificationDto(
                entity.getId(),
                entity.getRecipientUserId(),
                entity.getStoreId(),
                entity.getType(),
                entity.getTitle(),
                entity.getMessage(),
                entity.getLink(),
                entity.isRead(),
                ts,
                VN_FMT.format(ts)
        );
    }
}
