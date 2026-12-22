package com.techcommerce.realtime;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.ServletServerHttpRequest;
import org.springframework.http.server.ServletServerHttpResponse;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.MessageBuilder;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.socket.WebSocketHandler;

import java.util.HashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
class WebSocketAuthTest {

    @Autowired private WebSocketAuthInterceptor interceptor;
    @Autowired private JwtService jwtService;
    @Autowired private UserRepository userRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private DemoDataSeeder demoDataSeeder;

    private Store hnStore;
    private Store hcmStore;
    private User staffHn;
    private User admin;
    private User customer;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        hcmStore = storeRepository.findByCode("HCM-01").orElseThrow();
        staffHn = userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store").orElseThrow();
        admin = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        customer = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
    }

    @Test
    void handshakeRejectsMissingOrRevokedTokenAndAcceptsValidCookieOrBearer() {
        MockHttpServletRequest noAuthReq = new MockHttpServletRequest();
        MockHttpServletResponse noAuthRes = new MockHttpServletResponse();
        assertThat(interceptor.beforeHandshake(
                new ServletServerHttpRequest(noAuthReq),
                new ServletServerHttpResponse(noAuthRes),
                mock(WebSocketHandler.class),
                new HashMap<>()
        )).isFalse();
        assertThat(noAuthRes.getStatus()).isEqualTo(HttpStatus.UNAUTHORIZED.value());

        // Valid cookie handshake
        String validToken = jwtService.generateAccessToken(staffHn);
        MockHttpServletRequest cookieReq = new MockHttpServletRequest();
        cookieReq.setCookies(new Cookie(JwtService.ACCESS_COOKIE_NAME, validToken));
        MockHttpServletResponse cookieRes = new MockHttpServletResponse();
        Map<String, Object> attrs = new HashMap<>();
        assertThat(interceptor.beforeHandshake(
                new ServletServerHttpRequest(cookieReq),
                new ServletServerHttpResponse(cookieRes),
                mock(WebSocketHandler.class),
                attrs
        )).isTrue();
        assertThat(attrs.get(WebSocketAuthInterceptor.ATTR_USER_PRINCIPAL)).isInstanceOf(UserPrincipal.class);

        // Bearer fallback handshake
        MockHttpServletRequest bearerReq = new MockHttpServletRequest();
        bearerReq.addHeader(HttpHeaders.AUTHORIZATION, "Bearer " + validToken);
        assertThat(interceptor.beforeHandshake(
                new ServletServerHttpRequest(bearerReq),
                new ServletServerHttpResponse(new MockHttpServletResponse()),
                mock(WebSocketHandler.class),
                new HashMap<>()
        )).isTrue();

        // Revoked tokenVersion must be rejected
        staffHn.setTokenVersion(staffHn.getTokenVersion() + 1);
        userRepository.saveAndFlush(staffHn);
        MockHttpServletResponse revokedRes = new MockHttpServletResponse();
        assertThat(interceptor.beforeHandshake(
                new ServletServerHttpRequest(cookieReq),
                new ServletServerHttpResponse(revokedRes),
                mock(WebSocketHandler.class),
                new HashMap<>()
        )).isFalse();
    }

    @Test
    void stompConnectAndSubscribeEnforceBranchAndThreadIsolation() {
        // CONNECT attaches WsUserPrincipal from session attributes
        StompHeaderAccessor connectAcc = StompHeaderAccessor.create(StompCommand.CONNECT);
        connectAcc.setSessionAttributes(Map.of(WebSocketAuthInterceptor.ATTR_USER_PRINCIPAL, UserPrincipal.from(staffHn)));
        connectAcc.setLeaveMutable(true);
        Message<byte[]> connectMsg = MessageBuilder.createMessage(new byte[0], connectAcc.getMessageHeaders());
        interceptor.preSend(connectMsg, mock(MessageChannel.class));
        assertThat(connectAcc.getUser()).isNotNull();

        // Unauthenticated CONNECT rejected
        StompHeaderAccessor anonConnect = StompHeaderAccessor.create(StompCommand.CONNECT);
        Message<byte[]> anonMsg = MessageBuilder.createMessage(new byte[0], anonConnect.getMessageHeaders());
        assertThatThrownBy(() -> interceptor.preSend(anonMsg, mock(MessageChannel.class)))
                .isInstanceOf(AccessDeniedException.class);

        // Staff HN blocked from Store HCM orders topic
        Message<byte[]> crossStoreSub = buildSubscribe(staffHn, "/topic/store/" + hcmStore.getId() + "/orders");
        assertThatThrownBy(() -> interceptor.preSend(crossStoreSub, mock(MessageChannel.class)))
                .isInstanceOf(AccessDeniedException.class);

        // Staff HN allowed on Store HN orders topic; Admin allowed on Store HCM
        assertThat(interceptor.preSend(buildSubscribe(staffHn, "/topic/store/" + hnStore.getId() + "/orders"), mock(MessageChannel.class))).isNotNull();
        assertThat(interceptor.preSend(buildSubscribe(admin, "/topic/store/" + hcmStore.getId() + "/orders"), mock(MessageChannel.class))).isNotNull();

        // Deterministic customer thread isolation
        String custHnThread = "/topic/chat/thread/USR-" + customer.getId() + "-ST-" + hnStore.getId();
        assertThat(interceptor.preSend(buildSubscribe(customer, custHnThread), mock(MessageChannel.class))).isNotNull();
        assertThat(interceptor.preSend(buildSubscribe(staffHn, custHnThread), mock(MessageChannel.class))).isNotNull();

        String otherThread = "/topic/chat/thread/USR-999999-ST-" + hcmStore.getId();
        assertThatThrownBy(() -> interceptor.preSend(buildSubscribe(customer, otherThread), mock(MessageChannel.class)))
                .isInstanceOf(AccessDeniedException.class);
        assertThatThrownBy(() -> interceptor.preSend(buildSubscribe(staffHn, otherThread), mock(MessageChannel.class)))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void stompRejectsWildcardAndUnknownDestinationsForEveryRole() {
        for (User user : new User[]{customer, staffHn, admin}) {
            for (String destination : new String[]{"/topic/**", "/topic/store/*/chat", "/topic/store/*/orders",
                    "/topic/chat/thread/*", "/topic/store/" + hnStore.getId() + "/**", "/user/queue/**", "/queue/x"}) {
                assertThatThrownBy(() -> interceptor.preSend(buildSubscribe(user, destination), mock(MessageChannel.class)))
                        .as(user.getRole() + " " + destination).isInstanceOf(AccessDeniedException.class);
            }
            assertThat(interceptor.preSend(buildSubscribe(user, "/user/queue/notifications"), mock(MessageChannel.class))).isNotNull();
        }
    }

    @Test
    void stompSendIsLimitedToApplicationDestinations() {
        for (String destination : new String[]{"/topic/chat/thread/CH-102", "/user/1/queue/notifications", "/queue/x"}) {
            assertThatThrownBy(() -> interceptor.preSend(build(StompCommand.SEND, staffHn, destination), mock(MessageChannel.class)))
                    .as(destination).isInstanceOf(AccessDeniedException.class);
        }
        assertThat(interceptor.preSend(build(StompCommand.SEND, customer, "/app/chat.send"), mock(MessageChannel.class))).isNotNull();
    }

    private Message<byte[]> buildSubscribe(User user, String destination) {
        return build(StompCommand.SUBSCRIBE, user, destination);
    }

    private Message<byte[]> build(StompCommand command, User user, String destination) {
        StompHeaderAccessor accessor = StompHeaderAccessor.create(command);
        accessor.setDestination(destination);
        accessor.setUser(new WebSocketAuthInterceptor.WsUserPrincipal(UserPrincipal.from(user)));
        return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
    }
}
