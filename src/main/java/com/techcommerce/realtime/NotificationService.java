package com.techcommerce.realtime;

import com.techcommerce.auth.User;
import com.techcommerce.auth.UserRepository;
import org.springframework.data.domain.PageRequest;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

@Service
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final UserRepository userRepository;
    private final SimpMessagingTemplate messagingTemplate;

    public NotificationService(
            NotificationRepository notificationRepository,
            UserRepository userRepository,
            SimpMessagingTemplate messagingTemplate
    ) {
        this.notificationRepository = notificationRepository;
        this.userRepository = userRepository;
        this.messagingTemplate = messagingTemplate;
    }

    // Called from AFTER_COMMIT listeners, where joining the finished transaction would silently save nothing.
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public NotificationDto notifyUser(Long userId, Long storeId, String type, String title, String message, String link) {
        Notification notification = new Notification();
        notification.setRecipientUserId(userId);
        notification.setStoreId(storeId);
        notification.setType(type);
        notification.setTitle(title);
        notification.setMessage(message);
        notification.setLink(link);
        Notification saved = notificationRepository.save(notification);
        NotificationDto dto = NotificationDto.from(saved);
        pushAfterCommit(() -> messagingTemplate.convertAndSendToUser(String.valueOf(userId), "/queue/notifications", dto));
        return dto;
    }

    /** Browsers refetch the list as soon as they get the push, so the rows must already be committed. */
    private static void pushAfterCommit(Runnable push) {
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                push.run();
            }
        });
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void notifyStoreStaffAndAdmins(Long storeId, String type, String title, String message, String link) {
        Set<Long> recipientIds = new LinkedHashSet<>();
        if (storeId != null) {
            for (User staff : userRepository.findByRoleAndStoreIdAndEnabledTrue("STAFF", storeId)) {
                recipientIds.add(staff.getId());
            }
        }
        for (User admin : userRepository.findByRoleAndEnabledTrue("ADMIN")) {
            recipientIds.add(admin.getId());
        }

        NotificationDto sampleDto = null;
        for (Long recipientId : recipientIds) {
            sampleDto = notifyUser(recipientId, storeId, type, title, message, link);
        }

        if (storeId != null && sampleDto != null) {
            Object payload = sampleDto;
            pushAfterCommit(() -> messagingTemplate.convertAndSend("/topic/store/" + storeId + "/orders", payload));
        }
    }

    @Transactional(readOnly = true)
    public List<NotificationDto> getRecentNotifications(Long userId, int limit) {
        int safeLimit = Math.max(1, Math.min(limit, 50));
        return notificationRepository
                .findByRecipientUserIdOrderByCreatedAtDesc(userId, PageRequest.of(0, safeLimit))
                .stream()
                .map(NotificationDto::from)
                .toList();
    }

    @Transactional(readOnly = true)
    public long getUnreadCount(Long userId) {
        return notificationRepository.countByRecipientUserIdAndReadFalse(userId);
    }

    @Transactional
    public boolean markAsRead(Long id, Long userId) {
        return notificationRepository.markReadByIdAndUserId(id, userId) > 0;
    }

    @Transactional
    public int markAllAsRead(Long userId) {
        return notificationRepository.markAllReadByUserId(userId);
    }
}
