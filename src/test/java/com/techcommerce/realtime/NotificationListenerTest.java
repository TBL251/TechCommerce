package com.techcommerce.realtime;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.common.event.DomainEvents.OrderCreatedEvent;
import com.techcommerce.common.event.DomainEvents.OrderStatusChangedEvent;
import com.techcommerce.common.event.DomainEvents.ReturnRequestEvent;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.commerce.BranchInventory;
import com.techcommerce.commerce.BranchInventoryRepository;
import com.techcommerce.commerce.CommerceService;
import com.techcommerce.commerce.Product;
import com.techcommerce.commerce.ProductRepository;
import com.techcommerce.commerce.ShopOrder;
import com.techcommerce.commerce.ShopOrderRepository;
import com.techcommerce.common.mail.EmailService;
import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.SpyBean;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.atomic.AtomicLong;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.atLeastOnce;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class NotificationListenerTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private OrderNotificationListener listener;
    @Autowired private NotificationService notificationService;
    @Autowired private UserRepository userRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private JwtService jwtService;

    @Autowired private NotificationRepository notificationRepository;
    @Autowired private CommerceService commerceService;
    @Autowired private ProductRepository productRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private EmailService emailService;

    @SpyBean
    private SimpMessagingTemplate messagingTemplate;

    private Store hnStore;
    private User staffHn;
    private User customer;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        notificationRepository.deleteAll();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        staffHn = userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store").orElseThrow();
        customer = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
    }

    @AfterEach
    void cleanUp() {
        notificationRepository.deleteAll();
    }

    /** V5-03 and V5-12: goes through a really committed order, which direct listener calls cannot cover. */
    @Test
    void committedOrderStoresNotificationsBeforePushAndSendsConfirmationEmail() {
        Product product = productRepository.findBySlug("keychron-k2-pro-qmk").orElseThrow();
        BranchInventory stock = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), product.getId()).orElseThrow();
        stock.setQuantity(5);
        inventoryRepository.saveAndFlush(stock);
        AtomicLong storedWhenPushed = new AtomicLong(-1);
        doAnswer(call -> {
            storedWhenPushed.set(CompletableFuture.supplyAsync(() -> notificationRepository
                    .countByRecipientUserIdAndReadFalse(customer.getId())).get());
            return null;
        }).when(messagingTemplate).convertAndSendToUser(eq(customer.getId().toString()), any(), any());

        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, product.getId(), 1);
        ShopOrder order = commerceService.placeOrder(session, UserPrincipal.from(customer), hnStore.getId(), "Khách QA",
                "0903444555", customer.getEmail(), "1 Võ Văn Ngân", "DELIVERY", "COD", null);
        try {
            assertThat(notificationService.getRecentNotifications(customer.getId(), 15))
                    .extracting(NotificationDto::type).containsExactly("ORDER_CREATED");
            assertThat(notificationService.getRecentNotifications(staffHn.getId(), 15))
                    .extracting(NotificationDto::type).containsExactly("ORDER_CREATED");
            assertThat(storedWhenPushed.get()).isEqualTo(1);
            await().atMost(Duration.ofSeconds(5)).untilAsserted(() -> assertThat(emailService.getRecordedEmails())
                    .anyMatch(mail -> mail.toString().contains(order.getOrderCode())));
        } finally {
            orderRepository.delete(order);
        }
    }

    @Test
    void domainEventsCreatePersistedNotificationsPushStompAndSupportReadApi() throws Exception {
        listener.onOrderCreated(new OrderCreatedEvent(701L, "TC-20261208-701", hnStore.getId(), customer.getId(), customer.getEmail()));
        listener.onOrderStatusChanged(new OrderStatusChangedEvent(701L, "TC-20261208-701", hnStore.getId(), customer.getId(), "PENDING", "READY_PICKUP"));
        listener.onReturnRequest(new ReturnRequestEvent(88L, 701L, "TC-20261208-701", hnStore.getId(), customer.getId(), customer.getEmail(), "REQUESTED"));
        listener.onReturnRequest(new ReturnRequestEvent(88L, 701L, "TC-20261208-701", hnStore.getId(), customer.getId(), customer.getEmail(), "RESTOCKED"));

        List<NotificationDto> staffNotifs = notificationService.getRecentNotifications(staffHn.getId(), 15);
        assertThat(staffNotifs).extracting(NotificationDto::type)
                .contains("ORDER_CREATED", "RETURN_REQUESTED");

        List<NotificationDto> customerNotifs = notificationService.getRecentNotifications(customer.getId(), 15);
        assertThat(customerNotifs).extracting(NotificationDto::type)
                .contains("ORDER_CREATED", "ORDER_STATUS_CHANGED", "RETURN_UPDATED");

        verify(messagingTemplate, atLeastOnce())
                .convertAndSend(eq("/topic/store/" + hnStore.getId() + "/orders"), any(Object.class));

        Cookie customerCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(customer));

        mockMvc.perform(get("/api/notifications").cookie(customerCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.unreadCount").value(customerNotifs.size()));

        Long firstId = customerNotifs.get(0).id();
        mockMvc.perform(post("/api/notifications/" + firstId + "/read").with(csrf()).cookie(customerCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.updated").value(true));

        mockMvc.perform(post("/api/notifications/read-all").with(csrf()).cookie(customerCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.unreadCount").value(0));
    }
}
