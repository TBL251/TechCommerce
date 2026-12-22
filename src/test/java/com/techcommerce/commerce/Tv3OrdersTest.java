package com.techcommerce.commerce;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.transaction.annotation.Transactional;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.common.event.DomainEvents;
import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.util.LinkedHashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.flash;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.view;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@RecordApplicationEvents
@Transactional
class Tv3OrdersTest {
    @Autowired private ApplicationEvents events;

    @Autowired private MockMvc mockMvc;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private CommerceService commerceService;
    @Autowired private ProductRepository productRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private VoucherRepository voucherRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private JwtService jwtService;

    @Value("${app.vnpay.hash-secret}")
    private String vnpaySecret;

    private User adminUser;
    private User customerUser;
    private Cookie customerCookie;
    private Store hnStore;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        adminUser = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        customerUser = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
        customerCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(customerUser));
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
    }

    private ShopOrder pendingOrder() {
        Product product = productRepository.findBySlug("keychron-k2-pro-qmk").orElseThrow();
        BranchInventory stock = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), product.getId()).orElseThrow();
        stock.setQuantity(5);
        stock.setReservedQuantity(0);
        inventoryRepository.saveAndFlush(stock);
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, product.getId(), 2);
        return commerceService.placeOrder(session, UserPrincipal.from(customerUser), hnStore.getId(),
                "Khách kiểm thử", "0903444555", customerUser.getEmail(),
                "123 Võ Văn Ngân, Thủ Đức", "DELIVERY", "VNPAY", null);
    }

    private Map<String, String> callback(ShopOrder order) {
        return new LinkedHashMap<>(Map.of("vnp_TmnCode", "TESTTMN1", "vnp_TxnRef", order.getOrderCode(),
                "vnp_Amount", String.valueOf(order.getTotalAmount() * 100), "vnp_ResponseCode", "00",
                "vnp_TransactionStatus", "00", "vnp_TransactionNo", "123456"));
    }

    private void ipn(Map<String, String> params, String expected) throws Exception {
        params.putIfAbsent("vnp_SecureHash", VnpaySignatureVerifier.signFields(params, vnpaySecret));
        var req = get("/api/payments/vnpay/ipn");
        params.forEach(req::param);
        mockMvc.perform(req).andExpect(status().isOk()).andExpect(jsonPath("$.RspCode").value(expected));
    }

    @Test
    void ipnAndReturnOnlyConfirmOnce() throws Exception {
        ShopOrder order = pendingOrder();
        var params = callback(order);
        ipn(params, "00");
        ipn(params, "02");
        commerceService.processVnpayReturn(params, UserPrincipal.from(customerUser));
        assertThat(orderRepository.findById(order.getId()).orElseThrow().getPaymentStatus()).isEqualTo("PAID");
        assertThat(events.stream(CommerceService.PaymentConfirmed.class).count()).isOne();
        assertThatThrownBy(() -> commerceService.cancelMyOrder(order.getId(), UserPrincipal.from(customerUser)))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void rejectsTamperingAndKeepsFailedAttemptsRetryable() throws Exception {
        ShopOrder order = pendingOrder();
        for (var entry : Map.of("vnp_SecureHash", "bad", "vnp_TmnCode", "UNKNOWN",
                "vnp_Amount", "1", "vnp_TxnRef", "TC-20000101-ABC", "vnp_ResponseCode", "24").entrySet()) {
            var params = callback(order);
            params.put(entry.getKey(), entry.getValue());
            ipn(params, switch (entry.getKey()) {
                case "vnp_Amount" -> "04";
                case "vnp_TxnRef" -> "01";
                case "vnp_ResponseCode" -> "00";
                default -> "97";
            });
        }
        assertThat(orderRepository.findById(order.getId()).orElseThrow().getPaymentStatus()).isEqualTo("UNPAID");
        assertThat(events.stream(CommerceService.PaymentConfirmed.class)).isEmpty();
    }

    @Test
    void cancellationRestoresOnceAndQueuesRefundForLatePayment() throws Exception {
        ShopOrder order = pendingOrder();
        Voucher voucher = voucherRepository.findAll().get(0);
        voucher.setUsedCount(1);
        voucherRepository.saveAndFlush(voucher);
        order.setVoucherCode(voucher.getCode());
        orderRepository.saveAndFlush(order);
        String path = "/orders/" + order.getId() + "/cancel";
        mockMvc.perform(post(path).cookie(customerCookie).with(csrf())).andExpect(redirectedUrl("/orders"));
        mockMvc.perform(post(path).cookie(customerCookie).with(csrf())).andExpect(flash().attributeExists("error"));
        var late = callback(order);
        ipn(late, "00");
        ipn(late, "02");
        ShopOrder refundable = orderRepository.findById(order.getId()).orElseThrow();
        assertThat(refundable.getPaymentStatus()).isEqualTo("REFUND_PENDING");
        assertThat(refundable.getPaymentTxnRef()).isEqualTo("123456");
        assertThat(events.stream(DomainEvents.RefundRequiredEvent.class).count()).isOne();
        assertThat(events.stream(CommerceService.PaymentConfirmed.class)).isEmpty();
        Long productId = order.getItems().get(0).getProductId();
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), productId).orElseThrow().getQuantity()).isEqualTo(5);
        assertThat(voucherRepository.findById(voucher.getId()).orElseThrow().getUsedCount()).isZero();
        assertThat(orderRepository.findById(order.getId()).orElseThrow().getTimeline())
                .extracting(ShopOrder.Milestone::status).containsExactly("CREATED", "PENDING", "CANCELLED");
    }

    @Test
    void reorderRespectsSelectedStoreAndExistingCart() throws Exception {
        ShopOrder order = pendingOrder();
        MockHttpSession session = new MockHttpSession();
        Long productId = order.getItems().get(0).getProductId();
        commerceService.addToCart(session, productId, 2);
        mockMvc.perform(post("/orders/" + order.getId() + "/reorder").session(session).with(csrf())
                        .cookie(customerCookie, new Cookie("SELECTED_STORE_ID", hnStore.getId().toString())))
                .andExpect(redirectedUrl("/cart")).andExpect(flash().attributeExists("message"));
        assertThat(commerceService.getCartCount(session)).isEqualTo(3);
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), productId).orElseThrow().getQuantity()).isEqualTo(3);
    }

    @Test
    void soldOutDoesNotReplaceExistingCart() {
        ShopOrder order = pendingOrder();
        Long productId = order.getItems().get(0).getProductId();
        BranchInventory stock = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), productId).orElseThrow();
        stock.setReservedQuantity(stock.getQuantity());
        inventoryRepository.saveAndFlush(stock);
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, productId, 1);
        assertThatThrownBy(() -> commerceService.reorder(order.getId(), UserPrincipal.from(customerUser),
                hnStore.getId(), session)).isInstanceOf(IllegalArgumentException.class).hasMessageContaining("hết hàng");
        assertThat(commerceService.getCartCount(session)).isOne();
    }

    @Test
    void returnBeforeIpnDoesNotPublishTwice() throws Exception {
        ShopOrder order = pendingOrder();
        var params = callback(order);
        params.put("vnp_SecureHash", VnpaySignatureVerifier.signFields(params, vnpaySecret));
        commerceService.processVnpayReturn(params, UserPrincipal.from(customerUser));
        ipn(params, "02");
        assertThat(events.stream(CommerceService.PaymentConfirmed.class).count()).isOne();
    }

    @Test
    void ownerOnlyEvenForOtherAuthenticatedUsers() {
        ShopOrder order = pendingOrder();
        var other = UserPrincipal.from(adminUser);
        assertThatThrownBy(() -> commerceService.reorder(order.getId(), other, hnStore.getId(), new MockHttpSession()))
                .isInstanceOf(AccessDeniedException.class);
        assertThatThrownBy(() -> commerceService.cancelMyOrder(order.getId(), other))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void normalizesClientIpHandlesZeroTotalOrderAndRendersOrdersView() throws Exception {
        assertThat(VnpaySignatureVerifier.normalizeClientIp(null)).isEqualTo("127.0.0.1");
        assertThat(VnpaySignatureVerifier.normalizeClientIp("0:0:0:0:0:0:0:1")).isEqualTo("127.0.0.1");
        assertThat(VnpaySignatureVerifier.normalizeClientIp("::1")).isEqualTo("127.0.0.1");
        assertThat(VnpaySignatureVerifier.normalizeClientIp("203.113.152.10, 10.0.0.1")).isEqualTo("203.113.152.10");
        assertThat(VnpaySignatureVerifier.normalizeClientIp("x".repeat(50))).isEqualTo("127.0.0.1");

        String payUrl = VnpaySignatureVerifier.buildPaymentUrl(
                "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html",
                "TESTTMN1", vnpaySecret, "https://techcommerce.store/payments/vnpay/return",
                "TC-20261219-ABC12345", 500000L, "0:0:0:0:0:0:0:1");
        assertThat(payUrl).contains("vnp_IpAddr=127.0.0.1");

        ShopOrder zeroTotalOrder = pendingOrder();
        zeroTotalOrder.setTotalAmount(0L);
        orderRepository.saveAndFlush(zeroTotalOrder);
        assertThat(commerceService.buildVnpayUrlForOrder(zeroTotalOrder, "127.0.0.1")).isEmpty();

        mockMvc.perform(get("/order/success").cookie(customerCookie).param("orderCode", zeroTotalOrder.getOrderCode()))
                .andExpect(status().isOk())
                .andExpect(view().name("order/success"));

        mockMvc.perform(get("/orders").cookie(customerCookie))
                .andExpect(status().isOk())
                .andExpect(view().name("order/list"))
                .andExpect(model().attributeExists("orders"));

        MockHttpSession noCookieSession = new MockHttpSession();
        mockMvc.perform(post("/orders/" + zeroTotalOrder.getId() + "/reorder").session(noCookieSession).with(csrf())
                        .cookie(customerCookie))
                .andExpect(redirectedUrl("/cart"))
                .andExpect(flash().attributeExists("message"));
        assertThat(commerceService.getCartCount(noCookieSession)).isEqualTo(2);
    }
}
