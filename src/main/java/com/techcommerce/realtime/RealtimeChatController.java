package com.techcommerce.realtime;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.realtime.RealtimeChatService.ChatMessagePayload;
import com.techcommerce.realtime.RealtimeChatService.InboundChatRequest;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.security.Principal;
import java.util.Map;

@RestController
public class RealtimeChatController {

    private final RealtimeChatService chatService;
    private final SupportAiService supportAiService;

    public RealtimeChatController(RealtimeChatService chatService, SupportAiService supportAiService) {
        this.chatService = chatService;
        this.supportAiService = supportAiService;
    }

    @MessageMapping("/chat.send")
    public void onStompSend(@Payload InboundChatRequest payload, Principal principal) {
        if (principal instanceof WebSocketAuthInterceptor.WsUserPrincipal wsPrincipal) {
            chatService.handleInboundStomp(wsPrincipal.getUserPrincipal(), payload);
        }
    }

    @GetMapping("/api/chat/thread")
    public ResponseEntity<?> getCustomerThread(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestParam(required = false) Long storeId,
            HttpServletRequest request
    ) {
        if (principal == null) {
            return ResponseEntity.status(401).body(Map.of("error", "Vui lòng đăng nhập"));
        }
        Long resolvedStoreId = storeId != null ? storeId : readSelectedStoreCookie(request);
        return ResponseEntity.ok(chatService.getCustomerThread(principal, resolvedStoreId));
    }

    @PostMapping("/api/chat/send")
    public ResponseEntity<?> sendHttpFallback(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestBody InboundChatRequest body,
            HttpServletRequest request
    ) {
        if (principal == null) {
            return ResponseEntity.status(401).body(Map.of("error", "Vui lòng đăng nhập"));
        }
        try {
            Long resolvedStoreId = body.storeId() != null ? body.storeId() : readSelectedStoreCookie(request);
            InboundChatRequest normalized = new InboundChatRequest(
                    body.threadCode(), resolvedStoreId, body.productRef(), body.message()
            );
            ChatMessagePayload saved = chatService.handleInboundStomp(principal, normalized);
            return ResponseEntity.ok(saved);
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("error", ex.getMessage()));
        }
    }

    @PostMapping("/api/chat/ai")
    public ResponseEntity<?> askAiAssistant(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestBody InboundChatRequest body,
            HttpServletRequest request
    ) {
        if (body == null || body.message() == null || body.message().isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Nội dung câu hỏi không được để trống."));
        }
        if (body.message().trim().length() > SupportAiService.MAX_QUESTION_LENGTH) {
            return ResponseEntity.badRequest().body(Map.of(
                    "error", "Câu hỏi tối đa " + SupportAiService.MAX_QUESTION_LENGTH + " ký tự. Bạn vui lòng rút gọn lại nhé."
            ));
        }
        String rateKey = principal != null
                ? "u:" + principal.id()
                : "ip:" + (request.getRemoteAddr() != null ? request.getRemoteAddr() : "unknown");
        PromptGuard.RateLimitDecision limit = supportAiService.checkRateLimit(rateKey);
        if (!limit.allowed()) {
            return ResponseEntity.status(429).body(Map.of("error", limit.errorMessage()));
        }
        Long resolvedStoreId = body.storeId() != null ? body.storeId() : readSelectedStoreCookie(request);
        java.util.List<String> recentHistory = java.util.List.of();
        if (principal != null) {
            try {
                var thread = chatService.getCustomerThread(principal, resolvedStoreId);
                var msgs = thread.messages();
                int from = Math.max(0, msgs.size() - 4);
                recentHistory = msgs.subList(from, msgs.size()).stream()
                        .map(m -> m.senderRole() + ": " + m.message())
                        .toList();
            } catch (Exception ignored) {}
        }
        SupportAiService.AiReply aiReply = supportAiService.generateReply(
                body.message(), resolvedStoreId, body.productRef(), recentHistory
        );
        if ("blocked".equals(aiReply.provider())) {
            supportAiService.recordBlockedStrike(rateKey);
        }
        if (principal != null) {
            ChatMessagePayload saved = chatService.saveAiReply(principal, resolvedStoreId, body.productRef(), aiReply.text());
            return ResponseEntity.ok(Map.of(
                    "reply", aiReply.text(),
                    "provider", aiReply.provider(),
                    "message", saved
            ));
        }
        return ResponseEntity.ok(Map.of(
                "reply", aiReply.text(),
                "provider", aiReply.provider()
        ));
    }

    private Long readSelectedStoreCookie(HttpServletRequest request) {
        return JwtService.readCookie(request, "SELECTED_STORE_ID")
                .filter(v -> !v.isBlank() && !"ALL".equalsIgnoreCase(v))
                .map(v -> {
                    try {
                        return Long.valueOf(v);
                    } catch (NumberFormatException ex) {
                        return null;
                    }
                })
                .orElse(null);
    }
}
