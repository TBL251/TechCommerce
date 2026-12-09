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
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class RealtimeChatTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private RealtimeChatService chatService;
    @Autowired private RealtimeChatController chatController;
    @Autowired private UserRepository userRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private JwtService jwtService;

    private Store hnStore;
    private Store hcmStore;
    private User customer;
    private User staffHn;
    private User staffHcm;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        hcmStore = storeRepository.findByCode("HCM-01").orElseThrow();
        customer = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
        staffHn = userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store").orElseThrow();
        staffHcm = userRepository.findByEmailIgnoreCase("staff.hcm@techcommerce.store").orElseThrow();
    }

    @Test
    void customerAndBranchStaffExchangeRealtimeMessagesWhileCrossBranchStaffIsBlocked() throws Exception {
        Cookie customerCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(customer));

        mockMvc.perform(post("/api/chat/send")
                        .with(csrf())
                        .cookie(customerCookie)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"storeId\":" + hnStore.getId() + ",\"productRef\":\"MacBook Pro 14 M4\",\"message\":\"Còn bản 16GB tại Cầu Giấy không ạ?\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.senderRole").value("CUSTOMER"))
                .andExpect(jsonPath("$.storeCode").value("HN-01"));

        String threadCode = RealtimeChatService.buildCustomerThreadCode(customer.getId(), hnStore.getId());

        // Cross-branch STAFF HCM cannot reply to HN thread
        assertThatThrownBy(() -> chatService.sendStaffReply(UserPrincipal.from(staffHcm), threadCode, "Trả lời chéo"))
                .isInstanceOf(AccessDeniedException.class);

        // STOMP inbound from STAFF HN succeeds
        chatController.onStompSend(
                new RealtimeChatService.InboundChatRequest(threadCode, hnStore.getId(), null, "Dạ HN-01 còn sẵn 3 máy nguyên seal ạ!"),
                new WebSocketAuthInterceptor.WsUserPrincipal(UserPrincipal.from(staffHn))
        );

        mockMvc.perform(get("/api/chat/thread")
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .cookie(customerCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.threadCode").value(threadCode))
                .andExpect(jsonPath("$.messages.length()").value(2))
                .andExpect(jsonPath("$.messages[1].senderRole").value("STAFF"));

        var loaded = chatService.getCustomerThread(UserPrincipal.from(customer), hnStore.getId());
        assertThat(loaded.messages()).hasSize(2);
    }
}
