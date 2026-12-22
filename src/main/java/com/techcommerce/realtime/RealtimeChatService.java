package com.techcommerce.realtime;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.commerce.SupportMessage;
import com.techcommerce.commerce.SupportMessageRepository;
import com.techcommerce.common.validation.ValidationUtils;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Service
public class RealtimeChatService {

    private static final int MAX_CHAT_LENGTH = 2000;

    private final SupportMessageRepository supportMessageRepository;
    private final StoreRepository storeRepository;
    private final SimpMessagingTemplate messagingTemplate;

    public RealtimeChatService(
            SupportMessageRepository supportMessageRepository,
            StoreRepository storeRepository,
            SimpMessagingTemplate messagingTemplate
    ) {
        this.supportMessageRepository = supportMessageRepository;
        this.storeRepository = storeRepository;
        this.messagingTemplate = messagingTemplate;
    }

    public record ChatMessagePayload(
            Long id,
            String threadCode,
            Long storeId,
            String storeCode,
            Long customerUserId,
            String customerName,
            String productRef,
            String senderRole,
            String message,
            String createdAtFormatted
    ) {
        public static ChatMessagePayload from(SupportMessage entity) {
            return new ChatMessagePayload(
                    entity.getId(),
                    entity.getThreadCode(),
                    entity.getStoreId(),
                    entity.getStoreCode(),
                    entity.getCustomerUserId(),
                    entity.getCustomerName(),
                    entity.getProductRef(),
                    entity.getSenderRole(),
                    entity.getMessage(),
                    entity.getCreatedAtFormatted()
            );
        }
    }

    public record CustomerThreadResponse(
            String threadCode,
            Long storeId,
            String storeCode,
            String storeName,
            List<ChatMessagePayload> messages
    ) {
    }

    public record InboundChatRequest(
            String threadCode,
            Long storeId,
            String productRef,
            String message
    ) {
    }

    public static String buildCustomerThreadCode(Long userId, Long storeId) {
        return "USR-" + userId + "-ST-" + storeId;
    }

    @Transactional(readOnly = true)
    public CustomerThreadResponse getCustomerThread(UserPrincipal user, Long requestedStoreId) {
        if (user == null || user.id() == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập để chat trực tuyến.");
        }
        Store store = resolveActiveStore(requestedStoreId);
        String threadCode = buildCustomerThreadCode(user.id(), store.getId());
        List<SupportMessage> list = supportMessageRepository.findByThreadCodeOrderByCreatedAtAscIdAsc(threadCode);
        int fromIdx = Math.max(0, list.size() - 50);
        List<ChatMessagePayload> recent = list.subList(fromIdx, list.size())
                .stream()
                .map(ChatMessagePayload::from)
                .toList();
        return new CustomerThreadResponse(threadCode, store.getId(), store.getCode(), store.getName(), recent);
    }

    @Transactional
    public ChatMessagePayload sendCustomerMessage(
            UserPrincipal customer,
            Long requestedStoreId,
            String productRef,
            String rawMessage
    ) {
        if (customer == null || customer.id() == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập để gửi tin nhắn.");
        }
        String cleanMsg = validateMessage(rawMessage);
        Store store = resolveActiveStore(requestedStoreId);
        String threadCode = buildCustomerThreadCode(customer.id(), store.getId());
        String cleanProductRef = StringUtils.hasText(productRef)
                ? ValidationUtils.requireMaxLength(productRef, 200, "Sản phẩm tham chiếu")
                : "Tư vấn trực tuyến";

        SupportMessage entity = new SupportMessage();
        entity.setThreadCode(threadCode);
        entity.setStoreId(store.getId());
        entity.setStoreCode(store.getCode());
        entity.setCustomerUserId(customer.id());
        entity.setCustomerName(customer.fullName());
        entity.setProductRef(cleanProductRef);
        entity.setSenderRole("CUSTOMER");
        entity.setMessage(cleanMsg);
        entity.setRead(false);
        entity.setCreatedAt(Instant.now());

        SupportMessage saved = supportMessageRepository.save(entity);
        ChatMessagePayload payload = ChatMessagePayload.from(saved);
        broadcast(payload);
        return payload;
    }

    @Transactional
    public ChatMessagePayload saveAiReply(
            UserPrincipal customer,
            Long requestedStoreId,
            String productRef,
            String aiText
    ) {
        if (customer == null || customer.id() == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập để lưu phản hồi AI.");
        }
        String cleanMsg = validateMessage(aiText);
        Store store = resolveActiveStore(requestedStoreId);
        String threadCode = buildCustomerThreadCode(customer.id(), store.getId());
        String cleanProductRef = StringUtils.hasText(productRef)
                ? ValidationUtils.requireMaxLength(productRef, 200, "Sản phẩm tham chiếu")
                : "Tư vấn trực tuyến";

        SupportMessage reply = new SupportMessage();
        reply.setThreadCode(threadCode);
        reply.setStoreId(store.getId());
        reply.setStoreCode(store.getCode());
        reply.setCustomerUserId(customer.id());
        reply.setCustomerName(customer.fullName());
        reply.setProductRef(cleanProductRef);
        reply.setSenderRole("AI");
        reply.setMessage(cleanMsg);
        reply.setRead(true);
        reply.setCreatedAt(Instant.now());

        SupportMessage saved = supportMessageRepository.save(reply);
        ChatMessagePayload payload = ChatMessagePayload.from(saved);
        broadcast(payload);
        return payload;
    }

    @Transactional
    public ChatMessagePayload sendStaffReply(UserPrincipal actor, String threadCode, String rawMessage) {
        if (actor == null || (!"ADMIN".equals(actor.role()) && !"STAFF".equals(actor.role()))) {
            throw new AccessDeniedException("Không có quyền phản hồi hội thoại chi nhánh.");
        }
        if (!StringUtils.hasText(threadCode)) {
            throw new IllegalArgumentException("Vui lòng chọn hội thoại cần phản hồi.");
        }
        String cleanMsg = validateMessage(rawMessage);
        List<SupportMessage> threadMsgs = supportMessageRepository.findByThreadCodeOrderByCreatedAtAscIdAsc(threadCode.trim());
        if (threadMsgs.isEmpty()) {
            throw new IllegalArgumentException("Không tìm thấy hội thoại " + threadCode.trim());
        }
        SupportMessage anchor = threadMsgs.stream()
                .filter(m -> "CUSTOMER".equalsIgnoreCase(m.getSenderRole()))
                .findFirst()
                .orElse(threadMsgs.get(0));

        if ("STAFF".equals(actor.role())) {
            if (actor.storeId() == null || !actor.storeId().equals(anchor.getStoreId())) {
                throw new AccessDeniedException("Nhân viên không được phản hồi hội thoại của chi nhánh khác.");
            }
        }

        SupportMessage reply = new SupportMessage();
        reply.setThreadCode(anchor.getThreadCode());
        reply.setStoreId(anchor.getStoreId());
        reply.setStoreCode(anchor.getStoreCode());
        reply.setCustomerUserId(anchor.getCustomerUserId());
        reply.setCustomerName(anchor.getCustomerName());
        reply.setProductRef(anchor.getProductRef());
        reply.setSenderRole("STAFF");
        reply.setMessage(cleanMsg);
        reply.setRead(true);
        reply.setCreatedAt(Instant.now());

        SupportMessage saved = supportMessageRepository.save(reply);
        ChatMessagePayload payload = ChatMessagePayload.from(saved);
        broadcast(payload);
        return payload;
    }

    @Transactional
    public ChatMessagePayload handleInboundStomp(UserPrincipal sender, InboundChatRequest req) {
        if (sender == null) {
            throw new AccessDeniedException("Chưa xác thực người gửi.");
        }
        if (req == null) {
            throw new IllegalArgumentException("Dữ liệu tin nhắn không hợp lệ.");
        }
        boolean isStaffReply = ("ADMIN".equals(sender.role()) || "STAFF".equals(sender.role()))
                && StringUtils.hasText(req.threadCode())
                && !req.threadCode().startsWith("USR-" + sender.id() + "-");
        if (isStaffReply) {
            return sendStaffReply(sender, req.threadCode(), req.message());
        }
        return sendCustomerMessage(sender, req.storeId(), req.productRef(), req.message());
    }

    public void broadcast(ChatMessagePayload payload) {
        messagingTemplate.convertAndSend("/topic/chat/thread/" + payload.threadCode(), payload);
        if (payload.storeId() != null) {
            messagingTemplate.convertAndSend("/topic/store/" + payload.storeId() + "/chat", payload);
        }
    }

    private String validateMessage(String rawMessage) {
        if (!StringUtils.hasText(rawMessage)) {
            throw new IllegalArgumentException("Nội dung tin nhắn không được để trống.");
        }
        return ValidationUtils.requireMaxLength(rawMessage, MAX_CHAT_LENGTH, "Nội dung tin nhắn");
    }

    private Store resolveActiveStore(Long requestedStoreId) {
        Optional<Store> found = requestedStoreId != null
                ? storeRepository.findById(requestedStoreId).filter(Store::isActive)
                : Optional.empty();
        return found.or(() -> storeRepository.findByActiveTrueOrderByIdAsc().stream().findFirst())
                .orElseThrow(() -> new IllegalArgumentException("Hiện chưa có chi nhánh hoạt động."));
    }
}
