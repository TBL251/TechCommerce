package com.techcommerce.commerce;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.PasswordResetService;
import com.techcommerce.auth.PasswordResetToken;
import com.techcommerce.auth.PasswordResetTokenRepository;
import com.techcommerce.auth.RegistrationService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.auth.UserService;
import com.techcommerce.common.event.DomainEvents;
import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.head;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.flash;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** Regression tests for docs/qa/FULL-WEBSITE-QA-REPORT-V5-2026-12-22.md. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
@RecordApplicationEvents
class QaV5RegressionTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private ApplicationEvents events;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private CommerceService commerceService;
    @Autowired private ProductRepository productRepository;
    @Autowired private ProductVariantRepository variantRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private VoucherRepository voucherRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private JwtService jwtService;
    @Autowired private UserService userService;
    @Autowired private PasswordEncoder passwordEncoder;
    @Autowired private RegistrationService registrationService;
    @Autowired private PasswordResetService passwordResetService;
    @Autowired private PasswordResetTokenRepository resetTokenRepository;

    private UserPrincipal admin;
    private UserPrincipal customer;
    private Cookie adminCookie;
    private Store hn;
    private Product macbook;
    private ProductVariant silver;
    private Product keyboard;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        User adminUser = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        admin = UserPrincipal.from(adminUser);
        adminCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(adminUser));
        customer = UserPrincipal.from(userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow());
        hn = storeRepository.findByCode("HN-01").orElseThrow();
        macbook = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();
        silver = variantRepository.findBySkuIgnoreCase("MBP14-M4-SL-1TB").orElseThrow();
        keyboard = productRepository.findBySlug("keychron-k2-pro-qmk").orElseThrow();
        for (Product p : List.of(macbook, keyboard)) {
            BranchInventory stock = inventoryRepository.findByStoreIdAndProductId(hn.getId(), p.getId()).orElseThrow();
            stock.setQuantity(10);
            stock.setReservedQuantity(0);
            inventoryRepository.saveAndFlush(stock);
        }
    }

    private ShopOrder checkout(MockHttpSession session, String fulfillment, String payment, String voucher) {
        return commerceService.placeOrder(session, customer, hn.getId(), "Khách QA", "0903444555", customer.email(),
                "1 Võ Văn Ngân", fulfillment, payment, voucher);
    }

    private ShopOrder order(Product product, String fulfillment, String payment) {
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, product.getId(), 1);
        return checkout(session, fulfillment, payment, null);
    }

    @Test
    void v5_02_chosenVariantKeepsItsPriceAndSkuFromCartToOrderAndReorder() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mockMvc.perform(post("/cart/add").with(csrf()).session(session)
                .param("productId", macbook.getId().toString()).param("variantId", silver.getId().toString()));
        commerceService.addToCart(session, macbook.getId(), 1);
        assertThat(commerceService.getCartLines(session, hn.getId()))
                .extracting(CommerceService.CartLine::getSku, CommerceService.CartLine::lineTotal)
                .containsExactly(org.assertj.core.groups.Tuple.tuple("MBP14-M4-SL-1TB", 42_990_000L),
                        org.assertj.core.groups.Tuple.tuple(macbook.getSku(), macbook.getPrice()));
        commerceService.removeFromCart(session, macbook.getId(), null);

        ShopOrder placed = checkout(session, "PICKUP", "COD", null);
        OrderItem item = placed.getItems().get(0);
        assertThat(placed.getTotalAmount()).isEqualTo(42_990_000L);
        assertThat(item.getSku()).isEqualTo("MBP14-M4-SL-1TB");
        assertThat(item.getVariantId()).isEqualTo(silver.getId());
        assertThat(item.getVariantLabel()).isEqualTo(silver.getVariantLabel());
        assertThat(inventoryRepository.findByStoreIdAndProductId(hn.getId(), macbook.getId()).orElseThrow().getQuantity()).isEqualTo(9);

        MockHttpSession again = new MockHttpSession();
        commerceService.reorder(placed.getId(), customer, hn.getId(), again);
        assertThat(commerceService.getCartLines(again, hn.getId()).get(0).getVariantId()).isEqualTo(silver.getId());
    }

    @Test
    void v5_02_quickAddAsksForVariantAndRejectsForeignVariant() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mockMvc.perform(post("/cart/add").with(csrf()).session(session).param("productId", macbook.getId().toString()))
                .andExpect(redirectedUrl("/products/macbook-pro-14-m4?chooseVariant=true"));
        assertThat(commerceService.addToCart(session, keyboard.getId(), silver.getId(), 1)).isFalse();
        assertThat(commerceService.getCartCount(session)).isZero();
    }

    @Test
    void v5_24_itemsNoLongerSoldLeaveTheCartWithANotice() throws Exception {
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, macbook.getId(), silver.getId(), 1);
        commerceService.addToCart(session, keyboard.getId(), 1);
        silver.setActive(false);
        variantRepository.saveAndFlush(silver);
        assertThatThrownBy(() -> checkout(session, "PICKUP", "COD", null)).hasMessageContaining("ngừng bán");
        assertThat(commerceService.getCartCount(session)).isOne();
    }

    @Test
    void v5_05_unpaidOrdersCannotBeCompleted() {
        ShopOrder vnpay = order(keyboard, "PICKUP", "VNPAY");
        assertThatThrownBy(() -> commerceService.updateOrderStatus(admin, vnpay.getId(), "COMPLETED", null))
                .hasMessageContaining("chưa thanh toán");
        ShopOrder delivery = order(keyboard, "DELIVERY", "VNPAY");
        assertThatThrownBy(() -> commerceService.updateOrderStatus(admin, delivery.getId(), "SHIPPING", null))
                .hasMessageContaining("chưa thanh toán");
        ShopOrder cod = order(keyboard, "PICKUP", "COD");
        assertThatThrownBy(() -> commerceService.updateOrderStatus(admin, cod.getId(), "COMPLETED", null))
                .hasMessageContaining("đã thu đủ tiền");
        assertThat(commerceService.updateOrderStatus(admin, cod.getId(), "COMPLETED", null, true).getPaymentStatus()).isEqualTo("PAID");
    }

    @Test
    void v5_06_cancellingPaidOrderQueuesRefundThatOnlyAdminCanClose() throws Exception {
        ShopOrder paid = order(keyboard, "DELIVERY", "VNPAY");
        paid.setPaymentStatus("PAID");
        orderRepository.saveAndFlush(paid);
        commerceService.updateOrderStatus(admin, paid.getId(), "CANCELLED", null);
        assertThat(paid.getPaymentStatus()).isEqualTo("REFUND_PENDING");
        assertThat(paid.getPaymentLabel()).contains("Chờ hoàn tiền");
        assertThat(events.stream(DomainEvents.RefundRequiredEvent.class).count()).isOne();

        UserPrincipal staff = UserPrincipal.from(userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store").orElseThrow());
        assertThatThrownBy(() -> commerceService.markRefunded(staff, paid.getId())).isInstanceOf(AccessDeniedException.class);
        mockMvc.perform(post("/admin/orders/" + paid.getId() + "/refunded").with(csrf()).cookie(adminCookie))
                .andExpect(status().is3xxRedirection()).andExpect(flash().attributeExists("message"));
        assertThat(orderRepository.findById(paid.getId()).orElseThrow().getPaymentStatus()).isEqualTo("REFUNDED");
        assertThatThrownBy(() -> commerceService.markRefunded(admin, paid.getId())).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void v5_07_zeroTotalOrderIsSettledAndCancelsWithoutRefund() {
        Voucher free = commerceService.createVoucher("QAFREE100", "", "PERCENT", 100, 0, 5, null);
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, keyboard.getId(), 1);
        ShopOrder placed = checkout(session, "PICKUP", "VNPAY", free.getCode());
        assertThat(placed.getTotalAmount()).isZero();
        assertThat(placed.getPaymentStatus()).isEqualTo("PAID");
        assertThat(commerceService.isVnpayPaymentPending(placed)).isFalse();
        commerceService.cancelMyOrder(placed.getId(), customer);
        assertThat(events.stream(DomainEvents.RefundRequiredEvent.class)).isEmpty();
    }

    @Test
    void v5_09_customerCanCancelPickupOrderAndStockReturns() {
        ShopOrder pickup = order(keyboard, "PICKUP", "COD");
        assertThat(pickup.getStatus()).isEqualTo("READY_PICKUP");
        commerceService.cancelMyOrder(pickup.getId(), customer);
        assertThat(pickup.getStatus()).isEqualTo("CANCELLED");
        assertThat(inventoryRepository.findByStoreIdAndProductId(hn.getId(), keyboard.getId()).orElseThrow().getQuantity()).isEqualTo(10);
        assertThat(events.stream(DomainEvents.OrderStatusChangedEvent.class))
                .extracting(DomainEvents.OrderStatusChangedEvent::oldStatus).containsExactly("READY_PICKUP");
    }

    @Test
    void v5_18_returnOfUncollectedOrderRefundsNothing() {
        ShopOrder cod = order(keyboard, "PICKUP", "COD");
        cod.setStatus("COMPLETED");
        orderRepository.saveAndFlush(cod);
        assertThat(commerceService.createReturnRequest(cod.getId(), customer, "Lỗi phím").getRefundAmount()).isZero();
    }

    @Test
    void v5_04_revenueSeriesUsesRealOrdersInVietnamTime() {
        // Tuesday 2026-12-22; 17:30Z on the 21st is already the 22nd in Vietnam.
        var series = CommerceService.RevenueSeries.of(List.of(
                paidOn("2026-12-21T17:30:00Z", 100), paidOn("2026-12-20T05:00:00Z", 20),
                paidOn("2026-11-30T05:00:00Z", 3), paidOn("2025-12-22T05:00:00Z", 7)), LocalDate.of(2026, 12, 22));
        assertThat(series.getWeekCsv()).isEqualTo("0,100,0,0,0,0,0");
        assertThat(series.previousWeek()).isEqualTo(20);
        assertThat(series.getMonthCsv()).isEqualTo("0,0,20,100,0");
        assertThat(series.previousMonth()).isEqualTo(3);
        assertThat(series.getYearCsv()).isEqualTo("0,0,0,0,0,0,0,0,0,0,3,120");
        assertThat(series.previousYear()).isEqualTo(7);
    }

    private static ShopOrder paidOn(String instant, long amount) {
        ShopOrder order = new ShopOrder();
        order.setCreatedAt(Instant.parse(instant));
        order.setTotalAmount(amount);
        return order;
    }

    @Test
    void v5_08_newProductsAndStoresStartWithoutStock() {
        Product created = commerceService.createProduct("QA-ZERO-1", "Sản phẩm QA tồn kho", macbook.getCategory().getId(),
                macbook.getBrand().getId(), 1_000_000L, null, null);
        assertThat(inventoryRepository.findByStoreIdAndProductId(hn.getId(), created.getId()).orElseThrow().getQuantity()).isZero();
        Store store = commerceService.saveStore("QA-ZERO", "Chi nhánh QA", "Hà Nội", "1 Phố QA", "0901234567", "08:00 - 21:00");
        assertThat(inventoryRepository.findByStoreIdOrderByProductIdAsc(store.getId())).isNotEmpty()
                .allMatch(i -> i.getQuantity() == 0);
    }

    private void setCustomerPassword(String password) {
        User user = userRepository.findById(customer.id()).orElseThrow();
        user.setPasswordHash(passwordEncoder.encode(password));
        userRepository.saveAndFlush(user);
    }

    @Test
    void v5_13_changingThePasswordInvalidatesOpenResetLinks() {
        setCustomerPassword("OldPass#123");
        String link = passwordResetService.requestPasswordReset(customer.email()).orElseThrow();
        userService.changePassword(customer.id(), "OldPass#123", "ChangedPass#1");
        assertThat(passwordResetService.isResetTokenValid(link)).isFalse();
        assertThat(passwordResetService.resetPassword(link, "StolenPass#1")).isFalse();
    }

    @Test
    void v5_15_otpAndResetLinksAreSentAtMostOncePerMinute() throws Exception {
        assertThat(registrationService.sendOtp("qa-cooldown@techcommerce.store", "QA", null, "GoodPass#1"))
                .isEqualTo(RegistrationService.SendOtpResult.SENT);
        mockMvc.perform(post("/auth/register/send-otp").with(csrf()).param("fullName", "QA")
                        .param("email", "QA-cooldown@techcommerce.store")
                        .param("password", "GoodPass#1").param("confirmPassword", "GoodPass#1"))
                .andExpect(status().isTooManyRequests());

        String link = passwordResetService.requestPasswordReset(customer.email()).orElseThrow();
        assertThat(passwordResetService.requestPasswordReset(customer.email())).isEmpty();
        assertThat(passwordResetService.isResetTokenValid(link)).isTrue();
        PasswordResetToken token = resetTokenRepository.findByTokenHash(JwtService.sha256Hex(link)).orElseThrow();
        token.setCreatedAt(Instant.now().minusSeconds(61));
        resetTokenRepository.saveAndFlush(token);
        assertThat(passwordResetService.requestPasswordReset(customer.email())).isPresent();
    }

    @Test
    void v5_29_blankOrUnchangedPasswordsAreRejectedEverywhere() throws Exception {
        setCustomerPassword("OldPass#123");
        String blank = " ".repeat(10);
        mockMvc.perform(post("/auth/register/send-otp").with(csrf()).param("fullName", "QA")
                        .param("email", "qa-blank@techcommerce.store").param("password", blank).param("confirmPassword", blank))
                .andExpect(status().isBadRequest());
        String link = passwordResetService.requestPasswordReset(customer.email()).orElseThrow();
        assertThat(passwordResetService.resetPassword(link, blank)).isFalse();
        assertThatThrownBy(() -> userService.changePassword(customer.id(), "OldPass#123", blank)).hasMessageContaining("dấu cách");
        assertThatThrownBy(() -> userService.changePassword(customer.id(), "OldPass#123", "OldPass#123")).hasMessageContaining("phải khác");
    }

    @Test
    void v5_10_searchIgnoresAccentsAndWordOrder() {
        assertThat(search("tai nghe")).isNotEmpty().isEqualTo(search("TAI NGHE"));
        assertThat(search("ban phim")).contains(keyboard.getId()).isEqualTo(search("bàn phím"));
        assertThat(search("m4 macbook")).contains(macbook.getId());
        assertThat(search("!!!")).isEmpty();
        assertThat(search("macbook khongcotu")).isEmpty();
    }

    private List<Long> search(String keyword) {
        return commerceService.filterProducts(keyword, null, null, null, false, null, null).stream().map(Product::getId).toList();
    }

    @Test
    void v5_11_voucherConditionsAreEnforced() {
        commerceService.createVoucher("QAVNPAY", "", "FIXED", 100_000, 0, 5, null, "VNPAY", null, null);
        commerceService.createVoucher("QAPICKUP", "", "FIXED", 100_000, 0, 5, null, null, "PICKUP", null);
        commerceService.createVoucher("QALAPTOP", "", "PERCENT", 10, 0, 5, null, null, null, List.of("laptop"));
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, keyboard.getId(), 1);
        assertThatThrownBy(() -> checkout(session, "PICKUP", "COD", "QAVNPAY")).hasMessageContaining("VNPay");
        assertThatThrownBy(() -> checkout(session, "DELIVERY", "COD", "QAPICKUP")).hasMessageContaining("nhận tại quầy");
        assertThatThrownBy(() -> checkout(session, "PICKUP", "COD", "QALAPTOP")).hasMessageContaining("không hợp lệ");
        assertThatThrownBy(() -> commerceService.createVoucher("QABAD", "", "FIXED", 1, 0, 1, null, null, null, List.of("khong-co")))
                .isInstanceOf(IllegalArgumentException.class);
        assertThat(checkout(session, "PICKUP", "VNPAY", "QAVNPAY").getDiscountAmount()).isEqualTo(100_000);

        Voucher laptopOnly = voucherRepository.findByCodeIgnoreCase("QALAPTOP").orElseThrow();
        laptopOnly.setMaxDiscount(0);
        voucherRepository.saveAndFlush(laptopOnly);
        commerceService.addToCart(session, keyboard.getId(), 1);
        commerceService.addToCart(session, macbook.getId(), silver.getId(), 1);
        assertThat(checkout(session, "PICKUP", "COD", "QALAPTOP").getDiscountAmount()).isEqualTo(4_299_000);
    }

    @Test
    void v5_17_and_25_ratingsAndLikesComeFromRealData() throws Exception {
        Product created = commerceService.createProduct("QA-RATE-1", "Sản phẩm chưa đánh giá", macbook.getCategory().getId(),
                macbook.getBrand().getId(), 1_000_000L, null, null);
        assertThat(created.getRating()).isEqualTo("0.0");
        long before = commerceService.countWishlisted(new MockHttpSession(), null, created.getId());
        commerceService.toggleWishlist(new MockHttpSession(), customer, created.getId());
        mockMvc.perform(get("/products/" + created.getSlug()))
                .andExpect(model().attribute("wishlistCount", before + 1)).andExpect(model().attribute("wishlisted", false));
    }

    @Test
    void v5_19_soldOutProductsCannotBeAddedAtTheSelectedStore() throws Exception {
        BranchInventory stock = inventoryRepository.findByStoreIdAndProductId(hn.getId(), keyboard.getId()).orElseThrow();
        stock.setQuantity(0);
        inventoryRepository.saveAndFlush(stock);
        MockHttpSession session = new MockHttpSession();
        mockMvc.perform(post("/cart/add").with(csrf()).session(session).param("productId", keyboard.getId().toString())
                .cookie(new Cookie("SELECTED_STORE_ID", hn.getId().toString()))).andExpect(flash().attributeExists("error"));
        assertThat(commerceService.getCartCount(session)).isZero();
    }

    @Test
    void v5_20_closedOrUnknownStoreIsRejectedInsteadOfSwitchingBranch() {
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, keyboard.getId(), 1);
        assertThatThrownBy(() -> commerceService.placeOrder(session, customer, 999_999L, "Khách QA", "0903444555",
                customer.email(), "", "PICKUP", "COD", null)).hasMessageContaining("Chi nhánh không tồn tại");
        assertThat(commerceService.getCartCount(session)).isOne();
    }

    @Test
    void v5_22_and_23_togglesReportWhatReallyHappened() throws Exception {
        MockHttpSession session = new MockHttpSession();
        Long laptopCategoryId = macbook.getCategory().getId();
        List<Product> products = commerceService.listActiveProducts().stream()
                .filter(p -> p.getCategory() != null && laptopCategoryId.equals(p.getCategory().getId()))
                .toList();
        for (Product p : products.subList(0, 4)) {
            assertThat(commerceService.toggleCompare(session, p.getId())).isEqualTo(CommerceService.ToggleResult.ADDED);
        }
        assertThat(commerceService.toggleCompare(session, products.get(4).getId())).isEqualTo(CommerceService.ToggleResult.FULL);
        assertThat(commerceService.toggleCompare(session, products.get(0).getId())).isEqualTo(CommerceService.ToggleResult.REMOVED);
        for (String path : List.of("/compare/toggle", "/wishlist/toggle")) {
            mockMvc.perform(post(path).with(csrf()).session(session).param("productId", "999999"))
                    .andExpect(flash().attributeExists("error"));
        }
    }

    @Test
    void v5_34_returnWindowStartsWhenTheOrderIsCompleted() {
        ShopOrder late = order(keyboard, "PICKUP", "COD");
        late.setCreatedAt(Instant.now().minus(9, ChronoUnit.DAYS));
        assertThat(commerceService.updateOrderStatus(admin, late.getId(), "COMPLETED", null, true).isReturnEligible()).isTrue();
        assertThat(commerceService.createReturnRequest(late.getId(), customer, "Lỗi phím").getStatus()).isEqualTo("PENDING");

        ShopOrder legacy = new ShopOrder();
        legacy.setStatus("COMPLETED");
        legacy.setCreatedAt(Instant.now().minus(9, ChronoUnit.DAYS));
        assertThat(legacy.isReturnEligible()).isFalse();
    }

    @Test
    void v5_35_reorderWithoutASelectedStoreUsesAllBranches() {
        ShopOrder placed = order(keyboard, "PICKUP", "COD");
        MockHttpSession session = new MockHttpSession();
        commerceService.reorder(placed.getId(), customer, null, session);
        assertThat(commerceService.getCartCount(session)).isOne();
    }

    @Test
    void v5_26_and_30_absurdPricesAndStockAreRejected() {
        Long cat = macbook.getCategory().getId();
        Long brand = macbook.getBrand().getId();
        assertThatThrownBy(() -> commerceService.createProduct("QA-PRICE", "Giá quá lớn", cat, brand, 10_000_000_001L, null, null))
                .hasMessageContaining("Giá bán không được vượt quá");
        assertThatThrownBy(() -> commerceService.createProductVariant(macbook.getId(), "QA-PRICE-V", null, null, Long.MAX_VALUE, null, null, null))
                .hasMessageContaining("Giá bán không được vượt quá");
        Long row = inventoryRepository.findByStoreIdAndProductId(hn.getId(), keyboard.getId()).orElseThrow().getId();
        assertThatThrownBy(() -> commerceService.adjustInventory(admin, row, Integer.MAX_VALUE, null)).hasMessageContaining("tối đa");
        assertThatThrownBy(() -> commerceService.adjustInventory(admin, row, 0, 100_001)).hasMessageContaining("tối đa");
        assertThat(commerceService.adjustInventory(admin, row, 0, 100_000).getQuantity()).isEqualTo(100_000);
    }

    @Test
    void v5_27_duplicateCategoryAndBrandNamesAreRejected() {
        assertThatThrownBy(() -> commerceService.createCategory(" lAPTOP ", null, null)).hasMessageContaining("đã tồn tại");
        assertThatThrownBy(() -> commerceService.createBrand(macbook.getBrand().getName().toUpperCase(), null)).hasMessageContaining("đã tồn tại");
    }

    @Test
    void v5_28_returnReasonIsLimited() {
        ShopOrder cod = order(keyboard, "PICKUP", "COD");
        commerceService.updateOrderStatus(admin, cod.getId(), "COMPLETED", null, true);
        assertThatThrownBy(() -> commerceService.createReturnRequest(cod.getId(), customer, "x".repeat(1001)))
                .hasMessageContaining("Lý do đổi trả");
        assertThat(commerceService.createReturnRequest(cod.getId(), customer, "x".repeat(1000)).getReason()).hasSize(1000);
    }

    @Test
    void v5_32_and_33_malformedJsonIsBadRequestAndHeadMatchesGet() throws Exception {
        mockMvc.perform(post("/api/chat/send").with(csrf()).cookie(adminCookie)
                .contentType("application/json").content("{bad")).andExpect(status().isBadRequest());
        for (String path : List.of("/", "/products", "/products/macbook-pro-14-m4", "/api/health")) {
            mockMvc.perform(head(path)).andExpect(status().isOk());
        }
        for (String path : List.of("/admin/orders", "/orders", "/profile")) {
            mockMvc.perform(head(path)).andExpect(redirectedUrl("/auth/login"));
        }
    }
}
