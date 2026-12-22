package com.techcommerce.realtime;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.commerce.SupportMessage;
import com.techcommerce.commerce.SupportMessageRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.ServerHttpRequest;
import org.springframework.http.server.ServerHttpResponse;
import org.springframework.http.server.ServletServerHttpRequest;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.socket.WebSocketHandler;
import org.springframework.web.socket.server.HandshakeInterceptor;

import java.security.Principal;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class WebSocketAuthInterceptor implements HandshakeInterceptor, ChannelInterceptor {

    public static final String ATTR_USER_PRINCIPAL = "wsUserPrincipal";

    private static final String USER_NOTIFICATIONS = "/user/queue/notifications";
    private static final Pattern STORE_TOPIC_PATTERN = Pattern.compile("^/topic/store/(\\d{1,18})/(?:chat|orders)$");
    private static final Pattern CHAT_THREAD_TOPIC_PATTERN = Pattern.compile("^/topic/chat/thread/([A-Za-z0-9_-]{3,40})$");
    private static final Pattern DETERMINISTIC_THREAD_PATTERN = Pattern.compile("^USR-(\\d+)-ST-(\\d+)$");

    private final JwtService jwtService;
    private final UserRepository userRepository;
    private final SupportMessageRepository supportMessageRepository;

    public WebSocketAuthInterceptor(
            JwtService jwtService,
            UserRepository userRepository,
            SupportMessageRepository supportMessageRepository
    ) {
        this.jwtService = jwtService;
        this.userRepository = userRepository;
        this.supportMessageRepository = supportMessageRepository;
    }

    @Override
    public boolean beforeHandshake(
            ServerHttpRequest request,
            ServerHttpResponse response,
            WebSocketHandler wsHandler,
            Map<String, Object> attributes
    ) {
        if (!(request instanceof ServletServerHttpRequest servletRequest)) {
            response.setStatusCode(HttpStatus.UNAUTHORIZED);
            return false;
        }

        HttpServletRequest httpRequest = servletRequest.getServletRequest();
        Optional<String> tokenOpt = JwtService.readCookie(httpRequest, JwtService.ACCESS_COOKIE_NAME);
        if (tokenOpt.isEmpty()) {
            String authHeader = httpRequest.getHeader(HttpHeaders.AUTHORIZATION);
            if (StringUtils.hasText(authHeader) && authHeader.startsWith("Bearer ")) {
                tokenOpt = Optional.of(authHeader.substring(7).trim());
            }
        }

        Optional<UserPrincipal> principalOpt = tokenOpt.flatMap(jwtService::parseAccessToken);
        if (principalOpt.isEmpty()) {
            response.setStatusCode(HttpStatus.UNAUTHORIZED);
            return false;
        }

        UserPrincipal tokenPrincipal = principalOpt.get();
        Optional<User> userOpt = userRepository.findById(tokenPrincipal.id());
        if (userOpt.isEmpty()
                || !userOpt.get().isEnabled()
                || userOpt.get().isCurrentlyLocked(Instant.now())
                || userOpt.get().getTokenVersion() != tokenPrincipal.tokenVersion()) {
            response.setStatusCode(HttpStatus.UNAUTHORIZED);
            return false;
        }

        attributes.put(ATTR_USER_PRINCIPAL, UserPrincipal.from(userOpt.get()));
        return true;
    }

    @Override
    public void afterHandshake(
            ServerHttpRequest request,
            ServerHttpResponse response,
            WebSocketHandler wsHandler,
            Exception exception
    ) {
        // No-op
    }

    @Override
    public Message<?> preSend(Message<?> message, MessageChannel channel) {
        StompHeaderAccessor accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
        if (accessor == null) {
            return message;
        }

        UserPrincipal principal = extractPrincipal(accessor);
        if (StompCommand.CONNECT.equals(accessor.getCommand())) {
            if (principal == null) {
                throw new AccessDeniedException("Yêu cầu xác thực WebSocket hợp lệ");
            }
            accessor.setUser(new WsUserPrincipal(principal));
        } else if (StompCommand.SUBSCRIBE.equals(accessor.getCommand())) {
            if (principal == null) {
                throw new AccessDeniedException("Chưa xác thực phiên WebSocket");
            }
            authorizeSubscription(principal, accessor.getDestination());
        } else if (StompCommand.SEND.equals(accessor.getCommand())) {
            if (principal == null) {
                throw new AccessDeniedException("Chưa xác thực phiên WebSocket");
            }
            // Only the server may publish to broker topics.
            if (accessor.getDestination() == null || !accessor.getDestination().startsWith("/app/")) {
                throw new AccessDeniedException("Đích gửi không hợp lệ");
            }
        }
        return message;
    }

    private void authorizeSubscription(UserPrincipal principal, String destination) {
        if (!StringUtils.hasText(destination)) {
            throw new AccessDeniedException("Đích đăng ký không hợp lệ");
        }
        if (USER_NOTIFICATIONS.equals(destination)) {
            return;
        }

        Matcher storeMatcher = STORE_TOPIC_PATTERN.matcher(destination);
        if (storeMatcher.matches()) {
            Long targetStoreId = Long.valueOf(storeMatcher.group(1));
            if ("ADMIN".equals(principal.role())) {
                return;
            }
            if ("STAFF".equals(principal.role()) && targetStoreId.equals(principal.storeId())) {
                return;
            }
            throw new AccessDeniedException("Không có quyền theo dõi kênh chi nhánh " + targetStoreId);
        }

        Matcher threadMatcher = CHAT_THREAD_TOPIC_PATTERN.matcher(destination);
        if (threadMatcher.matches()) {
            String threadCode = threadMatcher.group(1);
            if ("ADMIN".equals(principal.role())) {
                return;
            }
            Matcher detMatcher = DETERMINISTIC_THREAD_PATTERN.matcher(threadCode);
            if (detMatcher.matches()) {
                Long ownerUserId = Long.valueOf(detMatcher.group(1));
                Long threadStoreId = Long.valueOf(detMatcher.group(2));
                boolean allowed = ownerUserId.equals(principal.id())
                        || ("STAFF".equals(principal.role()) && threadStoreId.equals(principal.storeId()));
                if (!allowed) {
                    throw new AccessDeniedException("Không có quyền truy cập hội thoại này");
                }
                return;
            }

            List<SupportMessage> threadMsgs = supportMessageRepository.findByThreadCodeOrderByCreatedAtAscIdAsc(threadCode);
            if (threadMsgs.isEmpty()) {
                throw new AccessDeniedException("Không tìm thấy hội thoại");
            }
            SupportMessage anchor = threadMsgs.get(0);
            boolean allowed = ("STAFF".equals(principal.role()) && anchor.getStoreId() != null && anchor.getStoreId().equals(principal.storeId()))
                    || (anchor.getCustomerUserId() != null && anchor.getCustomerUserId().equals(principal.id()));
            if (!allowed) {
                throw new AccessDeniedException("Không có quyền truy cập hội thoại này");
            }
            return;
        }
        throw new AccessDeniedException("Đích đăng ký không được phép");
    }

    private UserPrincipal extractPrincipal(StompHeaderAccessor accessor) {
        Principal p = accessor.getUser();
        if (p instanceof WsUserPrincipal wsPrincipal) {
            return wsPrincipal.getUserPrincipal();
        }
        Map<String, Object> attrs = accessor.getSessionAttributes();
        if (attrs != null && attrs.get(ATTR_USER_PRINCIPAL) instanceof UserPrincipal up) {
            return up;
        }
        return null;
    }

    public static final class WsUserPrincipal implements Principal {
        private final UserPrincipal userPrincipal;

        public WsUserPrincipal(UserPrincipal userPrincipal) {
            this.userPrincipal = userPrincipal;
        }

        @Override
        public String getName() {
            return String.valueOf(userPrincipal.id());
        }

        public UserPrincipal getUserPrincipal() {
            return userPrincipal;
        }
    }
}
