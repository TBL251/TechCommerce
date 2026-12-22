package com.techcommerce.commerce;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.PasswordResetService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreController;
import com.techcommerce.store.StoreRepository;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.http.Cookie;
import org.hibernate.SessionFactory;
import org.hibernate.stat.Statistics;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.net.URI;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.flash;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrlPattern;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.view;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class V3BugfixRegressionTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private CommerceService commerceService;
    @Autowired private ProductRepository productRepository;
    @Autowired private CategoryRepository categoryRepository;
    @Autowired private BrandRepository brandRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private VoucherRepository voucherRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private ReturnRequestRepository returnRequestRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private JwtService jwtService;
    @Autowired private PasswordResetService passwordResetService;
    @Autowired private StoreController storeController;
    @Autowired private EntityManagerFactory entityManagerFactory;

    @Value("${app.vnpay.hash-secret}")
    private String vnpaySecret;

    private User adminUser;
    private User customerUser;
    private Cookie adminCookie;
    private Cookie customerCookie;
    private Store hnStore;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        adminUser = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        customerUser = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
        adminCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(adminUser));
        customerCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(customerUser));
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
    }

    @Test
    void bugQa01_concurrentDoubleSubmitCheckoutOnSameSessionCreatesAtMostOneOrder() throws Exception {
        Product ssd = productRepository.findBySlug("samsung-t7-shield-1tb").orElseThrow();
        BranchInventory invBefore = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), ssd.getId()).orElseThrow();
        invBefore.setQuantity(10);
        invBefore.setReservedQuantity(0);
        inventoryRepository.saveAndFlush(invBefore);

        MockHttpSession sharedSession = new MockHttpSession();
        mockMvc.perform(post("/cart/add").with(csrf()).session(sharedSession).cookie(customerCookie)
                        .param("productId", String.valueOf(ssd.getId()))
                        .param("quantity", "1"))
                .andExpect(status().is3xxRedirection());

        MvcResult getCheckout = mockMvc.perform(get("/checkout").session(sharedSession).cookie(customerCookie))
                .andExpect(status().isOk())
                .andReturn();
        Object tokenObj = getCheckout.getModelAndView() != null
                ? getCheckout.getModelAndView().getModel().get("checkoutToken")
                : null;
        String checkoutToken = tokenObj != null ? tokenObj.toString() : "";

        long ordersBefore = orderRepository.count();
        CountDownLatch ready = new CountDownLatch(2);
        CountDownLatch start = new CountDownLatch(1);
        ExecutorService pool = Executors.newFixedThreadPool(2);
        try {
            Callable<String> submitTask = () -> {
                ready.countDown();
                start.await(5, TimeUnit.SECONDS);
                MvcResult res = mockMvc.perform(post("/checkout").with(csrf())
                                .session(sharedSession)
                                .cookie(customerCookie)
                                .param("storeId", String.valueOf(hnStore.getId()))
                                .param("customerName", "Khách Chống Trùng Đơn")
                                .param("customerPhone", "0901234567")
                                .param("fulfillmentType", "PICKUP")
                                .param("paymentMethod", "COD")
                                .param("checkoutToken", checkoutToken))
                        .andReturn();
                return res.getResponse().getRedirectedUrl();
            };
            Future<String> f1 = pool.submit(submitTask);
            Future<String> f2 = pool.submit(submitTask);
            assertThat(ready.await(5, TimeUnit.SECONDS)).isTrue();
            start.countDown();

            String r1 = f1.get(10, TimeUnit.SECONDS);
            String r2 = f2.get(10, TimeUnit.SECONDS);
            assertThat(List.of(r1 == null ? "" : r1, r2 == null ? "" : r2))
                    .anyMatch(url -> url.startsWith("/order/success?orderCode=TC-"));
        } finally {
            pool.shutdownNow();
        }

        long ordersAfter = orderRepository.count();
        BranchInventory invAfter = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), ssd.getId()).orElseThrow();
        assertThat(ordersAfter - ordersBefore)
                .as("Concurrent double-submit on same session must create exactly 1 order")
                .isEqualTo(1L);
        assertThat(invAfter.getQuantity())
                .as("Stock must be deducted once, not twice")
                .isEqualTo(9);
    }

    @Test
    void bugQa02_codCompletedOrderStaysUnpaidUntilExplicitConfirmCodPaid() throws Exception {
        Product mouse = productRepository.findBySlug("logitech-mx-master-3s").orElseThrow();
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, mouse.getId(), 1);
        ShopOrder codOrder = commerceService.placeOrder(
                session, UserPrincipal.from(customerUser), hnStore.getId(),
                "Khách COD Tiền Mặt", "0902333444", customerUser.getEmail(),
                "", "PICKUP", "COD", null);

        UserPrincipal adminPrincipal = UserPrincipal.from(adminUser);
        long revenueBefore = commerceService.computeDashboardStats(adminPrincipal).netRevenue();

        // 1. Completing COD order WITHOUT confirmCodPaid is rejected
        mockMvc.perform(post("/admin/orders/" + codOrder.getId() + "/status")
                        .with(csrf()).cookie(adminCookie)
                        .param("status", "COMPLETED")
                        .param("serialNote", "SN-COD-001"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));

        ShopOrder stillUnpaid = orderRepository.findById(codOrder.getId()).orElseThrow();
        assertThat(stillUnpaid.getStatus()).isEqualTo("READY_PICKUP");
        assertThat(stillUnpaid.getPaymentStatus()).isEqualTo("UNPAID");
        assertThat(commerceService.computeDashboardStats(adminPrincipal).netRevenue()).isEqualTo(revenueBefore);

        // 2. Explicit confirmCodPaid=true completes the COD order, marks it PAID and adds to net revenue
        mockMvc.perform(post("/admin/orders/" + codOrder.getId() + "/status")
                        .with(csrf()).cookie(adminCookie)
                        .param("status", "COMPLETED")
                        .param("serialNote", "SN-COD-001")
                        .param("confirmCodPaid", "true"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));

        ShopOrder completedPaid = orderRepository.findById(codOrder.getId()).orElseThrow();
        assertThat(completedPaid.getPaymentStatus()).isEqualTo("PAID");
        assertThat(commerceService.computeDashboardStats(adminPrincipal).netRevenue())
                .isEqualTo(revenueBefore + codOrder.getTotalAmount());
    }

    @Test
    void bugQa03_vnpayOrderExposesSignedPaymentUrlAndRetryPayEndpoint() throws Exception {
        Product kb = productRepository.findBySlug("keychron-k2-pro-qmk").orElseThrow();
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, kb.getId(), 1);
        ShopOrder vnpOrder = commerceService.placeOrder(
                session, UserPrincipal.from(customerUser), hnStore.getId(),
                "Khách VNPay QR", "0903444555", customerUser.getEmail(),
                "", "PICKUP", "VNPAY", null);

        assertThat(vnpOrder.getPaymentStatus()).isEqualTo("UNPAID");

        mockMvc.perform(get("/order/success").cookie(customerCookie).param("orderCode", vnpOrder.getOrderCode()))
                .andExpect(status().isOk())
                .andExpect(model().attributeExists("vnpayPayUrl"))
                .andExpect(model().attribute("paymentPending", true));

        MvcResult payRedirect = mockMvc.perform(get("/orders/" + vnpOrder.getOrderCode() + "/pay").cookie(customerCookie))
                .andExpect(status().is3xxRedirection())
                .andReturn();

        String location = payRedirect.getResponse().getRedirectedUrl();
        assertThat(location).isNotNull().startsWith("https://sandbox.vnpayment.vn/paymentv2/vpcpay.html?");

        Map<String, String> queryParams = parseQueryParams(URI.create(location).getRawQuery());
        assertThat(queryParams.get("vnp_TxnRef")).isEqualTo(vnpOrder.getOrderCode());
        assertThat(queryParams.get("vnp_Amount")).isEqualTo(String.valueOf(vnpOrder.getTotalAmount() * 100L));
        assertThat(VnpaySignatureVerifier.verify(queryParams, vnpaySecret)).isTrue();
    }

    @Test
    void bugQa04_returnDecisionSynchronizesParentOrderStatusPaymentStatusAndRevenue() throws Exception {
        Product sony = productRepository.findBySlug("sony-wh-1000xm5").orElseThrow();
        UserPrincipal customerPrincipal = UserPrincipal.from(customerUser);
        UserPrincipal adminPrincipal = UserPrincipal.from(adminUser);

        // Case A: REJECTED return restores parent order back to COMPLETED
        ShopOrder ordReject = createPaidCompletedOrder(sony, "TC-20261207-V3REJ1");
        ReturnRequest retReject = commerceService.createReturnRequest(ordReject.getId(), customerPrincipal, "Đổi ý màu sắc");
        assertThat(orderRepository.findById(ordReject.getId()).orElseThrow().getStatus()).isEqualTo("RETURN_REQUESTED");

        commerceService.decideReturn(adminPrincipal, retReject.getId(), "REJECTED", "Máy không lỗi kỹ thuật", false);
        ShopOrder afterReject = orderRepository.findById(ordReject.getId()).orElseThrow();
        assertThat(afterReject.getStatus()).isEqualTo("COMPLETED");
        assertThat(afterReject.getPaymentStatus()).isEqualTo("PAID");

        // Case B: APPROVED + restock marks parent order RETURNED + REFUNDED and deducts from revenue
        ShopOrder ordApprove = createPaidCompletedOrder(sony, "TC-20261207-V3APP1");
        long revenueWithPaidOrder = commerceService.computeDashboardStats(adminPrincipal).netRevenue();
        ReturnRequest retApprove = commerceService.createReturnRequest(ordApprove.getId(), customerPrincipal, "Lỗi chống ồn ANC");

        commerceService.decideReturn(adminPrincipal, retApprove.getId(), "APPROVED", "Xác nhận lỗi, hoàn tiền & nhập kho", true);
        ShopOrder afterApprove = orderRepository.findById(ordApprove.getId()).orElseThrow();
        assertThat(afterApprove.getStatus()).isEqualTo("RETURNED");
        assertThat(afterApprove.getPaymentStatus()).isEqualTo("REFUNDED");
        assertThat(commerceService.computeDashboardStats(adminPrincipal).netRevenue())
                .isEqualTo(revenueWithPaidOrder - ordApprove.getTotalAmount());
    }

    @Test
    void bugQa05_removingItemBelowVoucherMinimumAutoClearsSessionVoucherAndUnblocksCheckout() throws Exception {
        Product mbp = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();
        String mbpVariantId = String.valueOf(commerceService.listActiveProductVariants(mbp.getId()).get(0).getId());
        Product mouse = productRepository.findBySlug("logitech-mx-master-3s").orElseThrow();
        MockHttpSession session = new MockHttpSession();

        mockMvc.perform(post("/cart/add").with(csrf()).session(session).cookie(customerCookie)
                        .param("productId", String.valueOf(mbp.getId())).param("variantId", mbpVariantId).param("quantity", "1"))
                .andExpect(status().is3xxRedirection());
        mockMvc.perform(post("/cart/add").with(csrf()).session(session).cookie(customerCookie)
                        .param("productId", String.valueOf(mouse.getId())).param("quantity", "1"))
                .andExpect(status().is3xxRedirection());

        // Apply TECH500K (minOrderAmount = 15,000,000)
        mockMvc.perform(post("/cart/voucher").with(csrf()).session(session).cookie(customerCookie)
                        .param("code", "TECH500K"))
                .andExpect(status().is3xxRedirection());
        assertThat(session.getAttribute(CommerceService.SESSION_VOUCHER)).isEqualTo("TECH500K");

        // Remove MacBook -> subtotal drops to 2,490,000 (< 15,000,000)
        mockMvc.perform(post("/cart/remove").with(csrf()).session(session).cookie(customerCookie)
                        .param("productId", String.valueOf(mbp.getId())).param("variantId", mbpVariantId))
                .andExpect(status().is3xxRedirection());

        assertThat(session.getAttribute(CommerceService.SESSION_VOUCHER))
                .as("Stale ineligible voucher must be cleared from session")
                .isNull();

        String checkoutToken = commerceService.issueCheckoutToken(session);
        mockMvc.perform(post("/checkout").with(csrf()).session(session).cookie(customerCookie)
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("customerName", "Khách Giỏ Nhỏ")
                        .param("customerPhone", "0905666777")
                        .param("fulfillmentType", "PICKUP")
                        .param("paymentMethod", "COD")
                        .param("checkoutToken", checkoutToken))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrlPattern("/order/success?orderCode=TC-*"));
    }

    @Test
    void bugQa06_adminOrdersAndReturnsWithMissingSelectedIdReturn404InsteadOf500() throws Exception {
        mockMvc.perform(get("/admin/orders").cookie(adminCookie).param("selectedId", "99999999"))
                .andExpect(status().isNotFound())
                .andExpect(view().name("error/404"));

        mockMvc.perform(get("/admin/returns").cookie(adminCookie).param("selectedId", "99999999"))
                .andExpect(status().isNotFound())
                .andExpect(view().name("error/404"));
    }

    @Test
    void bugQa07_createProductRejectsUnsafeJavascriptAndDataImageUrls() throws Exception {
        Long catId = categoryRepository.findAll().get(0).getId();
        Long brandId = brandRepository.findAll().get(0).getId();

        mockMvc.perform(post("/admin/catalog/products").with(csrf()).cookie(adminCookie)
                        .param("sku", "XSS-IMG-001")
                        .param("name", "Sản phẩm test URL độc hại")
                        .param("categoryId", String.valueOf(catId))
                        .param("brandId", String.valueOf(brandId))
                        .param("price", "10000000")
                        .param("imageUrl", "javascript:alert(1)"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/catalog"))
                .andExpect(flash().attributeExists("error"));
        assertThat(productRepository.findBySku("XSS-IMG-001")).isEmpty();

        assertThatThrownBy(() -> commerceService.createProduct(
                "XSS-IMG-002", "Data URI Product", catId, brandId, 10_000_000L, "data:text/html,<script>alert(1)</script>", null))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void bugQa08_oversizedStringInputsReturnCleanValidationFlashErrorsInsteadOfHttp500() throws Exception {
        String over200 = "A".repeat(220);
        String over64 = "SKU" + "X".repeat(70);
        String over40 = "VC" + "9".repeat(50);

        mockMvc.perform(post("/profile/update").with(csrf()).cookie(customerCookie)
                        .param("fullName", over200)
                        .param("phone", "0901234567"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/profile"))
                .andExpect(flash().attributeExists("error"));

        mockMvc.perform(post("/admin/stores").with(csrf()).cookie(adminCookie)
                        .param("code", over40)
                        .param("name", "Showroom Test")
                        .param("phone", "0901234567"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/stores"))
                .andExpect(flash().attributeExists("error"));

        Long catId = categoryRepository.findAll().get(0).getId();
        Long brandId = brandRepository.findAll().get(0).getId();
        mockMvc.perform(post("/admin/catalog/products").with(csrf()).cookie(adminCookie)
                        .param("sku", over64)
                        .param("name", "Laptop Test")
                        .param("categoryId", String.valueOf(catId))
                        .param("brandId", String.valueOf(brandId))
                        .param("price", "15000000"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/catalog"))
                .andExpect(flash().attributeExists("error"));

        mockMvc.perform(post("/admin/vouchers").with(csrf()).cookie(adminCookie)
                        .param("code", over40)
                        .param("discountType", "FIXED")
                        .param("discountValue", "100000"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/vouchers"))
                .andExpect(flash().attributeExists("error"));
    }

    @Test
    void bugQa09_vietnameseSlugTransliterationPunctuationRejectionAndStorePhoneValidation() {
        Category cat = commerceService.createCategory("Điện Thoại Đẹp", "Flagship 5G", "smartphone");
        try {
            assertThat(cat.getSlug()).startsWith("dien-thoai-dep");
        } finally {
            categoryRepository.deleteById(cat.getId());
        }

        assertThatThrownBy(() -> commerceService.createCategory("!!!", null, null))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> commerceService.createBrand("???", null))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> commerceService.saveStore("INVALID-PH", "Showroom Test", "Hà Nội", "123 Phố Huế", "not-a-phone-abc", null))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void bugQa10_missingAddressActionsAndInvalidCartAdditionsFlashErrorNotSuccess() throws Exception {
        mockMvc.perform(post("/profile/addresses/99999999/default").with(csrf()).cookie(customerCookie))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/profile"))
                .andExpect(flash().attributeExists("error"))
                .andExpect(flash().attributeCount(1));

        mockMvc.perform(post("/profile/addresses/99999999/delete").with(csrf()).cookie(customerCookie))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/profile"))
                .andExpect(flash().attributeExists("error"))
                .andExpect(flash().attributeCount(1));

        mockMvc.perform(post("/cart/add").with(csrf()).cookie(customerCookie)
                        .param("productId", "99999999")
                        .param("quantity", "1")
                        .param("buyNow", "true"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/cart"))
                .andExpect(flash().attributeExists("error"))
                .andExpect(flash().attributeCount(1));
    }

    @Test
    void bugQa12_storeCookieSecureFlagNginxUpstreamAndCiCdQualityGatesAreEnforced() throws Exception {
        Object prevSecure = ReflectionTestUtils.getField(storeController, "cookieSecure");
        try {
            ReflectionTestUtils.setField(storeController, "cookieSecure", true);
            MockHttpServletRequest req = new MockHttpServletRequest("GET", "/stores/select");
            MockHttpServletResponse res = new MockHttpServletResponse();
            storeController.select(hnStore.getId(), null, req, res);
            Cookie cookie = res.getCookie("SELECTED_STORE_ID");
            assertThat(cookie).isNotNull();
            assertThat(cookie.getSecure()).isTrue();
        } finally {
            if (prevSecure != null) {
                ReflectionTestUtils.setField(storeController, "cookieSecure", prevSecure);
            }
        }

        String nginxConf = Files.readString(Path.of("docker/nginx/default.conf"));
        assertThat(nginxConf).contains("server app:8080");
        assertThat(nginxConf).contains("zone=interaction_limit");

        String cdYml = Files.readString(Path.of(".github/workflows/cd.yml"));
        assertThat(cdYml).doesNotContain("docker login ghcr.io -u \"${{ github.actor }}\" -p");
        assertThat(cdYml).contains("--password-stdin");

        String ciYml = Files.readString(Path.of(".github/workflows/ci.yml"));
        assertThat(ciYml).contains("concurrency:");
        assertThat(ciYml).contains("upload-artifact");

        String pomXml = Files.readString(Path.of("pom.xml"));
        assertThat(pomXml).contains("<goal>check</goal>");
    }

    @Test
    void bugQa13_resetPasswordPreValidatesTokenOnGetAndPreservesTokenWhenPasswordTooShort() throws Exception {
        mockMvc.perform(get("/auth/reset-password").param("token", "expired-or-bogus-token"))
                .andExpect(status().isOk())
                .andExpect(view().name("auth/reset-password"))
                .andExpect(model().attribute("tokenInvalid", true))
                .andExpect(model().attributeExists("error"));

        String validToken = passwordResetService.requestPasswordReset(customerUser.getEmail()).orElseThrow();

        MvcResult shortRes = mockMvc.perform(post("/auth/reset-password").with(csrf())
                        .param("token", validToken)
                        .param("newPassword", "12345")
                        .param("confirmPassword", "12345"))
                .andExpect(status().isOk())
                .andExpect(view().name("auth/reset-password"))
                .andExpect(model().attributeExists("error"))
                .andReturn();
        String errText = String.valueOf(shortRes.getModelAndView().getModel().get("error"));
        assertThat(errText).contains("8 ký tự");

        // Token was NOT consumed by short password validation failure
        mockMvc.perform(post("/auth/reset-password").with(csrf())
                        .param("token", validToken)
                        .param("newPassword", "StrongResetPass123!")
                        .param("confirmPassword", "StrongResetPass123!"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/auth/login"));

        // Restore original demo password so other tests remain isolated
        String restoreToken = passwordResetService.requestPasswordReset(customerUser.getEmail()).orElseThrow();
        passwordResetService.resetPassword(restoreToken, "Customer@123");
    }

    @Test
    void bugQa14And15_materialSymbolsFontIsSubsettedAlphabeticallyAndCatalogAvoidsNPlusOne() throws Exception {
        Pattern iconParam = Pattern.compile("icon_names=([a-z0-9_,]+)");
        for (String decorator : List.of("web.jsp", "admin.jsp", "auth.jsp")) {
            String content = Files.readString(Path.of("src/main/webapp/WEB-INF/decorators/" + decorator));
            Matcher m = iconParam.matcher(content);
            assertThat(m.find()).as("Decorator %s subsets Material Symbols via icon_names", decorator).isTrue();
            List<String> icons = List.of(m.group(1).split(","));
            List<String> sorted = new ArrayList<>(icons);
            sorted.sort(String::compareTo);
            assertThat(icons).as("Google Fonts requires alphabetical icon_names in %s", decorator).isEqualTo(sorted);
        }

        SessionFactory sf = entityManagerFactory.unwrap(SessionFactory.class);
        sf.getStatistics().setStatisticsEnabled(true);
        Statistics stats = sf.getStatistics();
        stats.clear();

        List<Product> products = commerceService.listActiveProducts();
        assertThat(products).isNotEmpty();
        for (Product p : products) {
            assertThat(p.getCategory().getName()).isNotBlank();
            assertThat(p.getBrand().getName()).isNotBlank();
        }
        assertThat(stats.getPrepareStatementCount())
                .as("listActiveProducts with JOIN FETCH must execute at most 1 SQL query")
                .isLessThanOrEqualTo(1L);
    }

    @Test
    void bugQaV4_enforcesCheckoutTokenOnHttpPostAndDarkModeOpacityContrastRules() throws Exception {
        Product mouse = productRepository.findBySlug("logitech-mx-master-3s").orElseThrow();
        MockHttpSession session = new MockHttpSession();
        mockMvc.perform(post("/cart/add").with(csrf()).session(session).cookie(customerCookie)
                        .param("productId", String.valueOf(mouse.getId())).param("quantity", "1"))
                .andExpect(status().is3xxRedirection());

        long ordersBefore = orderRepository.count();

        // Missing checkoutToken on HTTP POST /checkout must be rejected
        mockMvc.perform(post("/checkout").with(csrf()).session(session).cookie(customerCookie)
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("customerName", "Khách Thiếu Token")
                        .param("customerPhone", "0901234567")
                        .param("fulfillmentType", "PICKUP")
                        .param("paymentMethod", "COD"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/checkout"))
                .andExpect(flash().attributeExists("error"));

        // Unissued/forged checkoutToken before GET /checkout must also be rejected
        mockMvc.perform(post("/checkout").with(csrf()).session(session).cookie(customerCookie)
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("customerName", "Khách Giả Token")
                        .param("customerPhone", "0901234567")
                        .param("fulfillmentType", "PICKUP")
                        .param("paymentMethod", "COD")
                        .param("checkoutToken", "unissued-forged-token-v4"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/checkout"))
                .andExpect(flash().attributeExists("error"));

        assertThat(orderRepository.count()).isEqualTo(ordersBefore);

        String mainCss = Files.readString(Path.of("src/main/webapp/assets/css/main.css"));
        assertThat(mainCss).contains(".bg-primary-fixed\\/40");
        assertThat(mainCss).contains(".bg-primary-fixed\\/25");
        assertThat(mainCss).contains(".bg-surface-container-low\\/60");

        // Cart/wishlist/compare actions on filtered /products?category=... must preserve query string
        String filteredReferer = "https://techcommerce.store/products?category=laptop&sort=price_asc";
        mockMvc.perform(post("/cart/add").with(csrf()).session(session).cookie(customerCookie)
                        .header("Referer", filteredReferer)
                        .param("productId", String.valueOf(mouse.getId())).param("quantity", "1"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/products?category=laptop&sort=price_asc"));

        mockMvc.perform(post("/wishlist/toggle").with(csrf()).session(session).cookie(customerCookie)
                        .header("Referer", filteredReferer)
                        .param("productId", String.valueOf(mouse.getId())))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/products?category=laptop&sort=price_asc"));

        mockMvc.perform(post("/compare/toggle").with(csrf()).session(session).cookie(customerCookie)
                        .header("Referer", filteredReferer)
                        .param("productId", String.valueOf(mouse.getId())))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/products?category=laptop&sort=price_asc"));
    }

    @Test
    void unpaidExpiredOrdersAutoCancelAndRestoreStockAndVoucherOnceWithoutTouchingPaidOrShippingCod() throws Exception {
        Product mbp = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();
        BranchInventory inv = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), mbp.getId()).orElseThrow();
        inv.setQuantity(10);
        inv.setReservedQuantity(0);
        inventoryRepository.saveAndFlush(inv);

        Voucher tech500k = voucherRepository.findByCodeIgnoreCase("TECH500K").orElseThrow();
        int usedBefore = tech500k.getUsedCount();

        // 1. Place VNPAY order with TECH500K, verify vnp_ExpireDate in generated payment URL, then backdate 20 min
        MockHttpSession s1 = new MockHttpSession();
        commerceService.addToCart(s1, mbp.getId(), 1);
        ShopOrder expiredVnpay = commerceService.placeOrder(
                s1, UserPrincipal.from(customerUser), hnStore.getId(),
                "Khách VNPay Quá Hạn", "0901234567", customerUser.getEmail(),
                "", "PICKUP", "VNPAY", "TECH500K");
        String payUrl = commerceService.buildVnpayUrlForOrder(expiredVnpay, "127.0.0.1").orElseThrow();
        Map<String, String> vnpParams = parseQueryParams(URI.create(payUrl).getRawQuery());
        assertThat(vnpParams).containsKey("vnp_ExpireDate");
        assertThat(VnpaySignatureVerifier.verify(vnpParams, vnpaySecret)).isTrue();

        expiredVnpay.setCreatedAt(Instant.now().minusSeconds(20 * 60));
        orderRepository.saveAndFlush(expiredVnpay);

        // 2. Place fresh VNPAY order (only 5 min old -> must NOT be cancelled)
        MockHttpSession s2 = new MockHttpSession();
        commerceService.addToCart(s2, mbp.getId(), 1);
        ShopOrder freshVnpay = commerceService.placeOrder(
                s2, UserPrincipal.from(customerUser), hnStore.getId(),
                "Khách VNPay Còn Hạn", "0901234567", customerUser.getEmail(),
                "", "PICKUP", "VNPAY", null);
        freshVnpay.setCreatedAt(Instant.now().minusSeconds(5 * 60));
        orderRepository.saveAndFlush(freshVnpay);

        // 3. Place PICKUP COD order and backdate 25 hours (> 24h -> must be cancelled)
        MockHttpSession s3 = new MockHttpSession();
        commerceService.addToCart(s3, mbp.getId(), 1);
        ShopOrder expiredPickupCod = commerceService.placeOrder(
                s3, UserPrincipal.from(customerUser), hnStore.getId(),
                "Khách Giữ Máy Quá 24h", "0901234567", customerUser.getEmail(),
                "", "PICKUP", "COD", null);
        expiredPickupCod.setCreatedAt(Instant.now().minusSeconds(25 * 3600));
        orderRepository.saveAndFlush(expiredPickupCod);

        // Stock after 3 orders placed: 10 - 3 = 7
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), mbp.getId()).orElseThrow().getQuantity())
                .isEqualTo(7);
        assertThat(voucherRepository.findByCodeIgnoreCase("TECH500K").orElseThrow().getUsedCount())
                .isEqualTo(usedBefore + 1);

        int cancelled = commerceService.cancelExpiredUnpaidOrders(Instant.now());
        assertThat(cancelled).isGreaterThanOrEqualTo(2);

        ShopOrder afterExpiredVnpay = orderRepository.findById(expiredVnpay.getId()).orElseThrow();
        ShopOrder afterFreshVnpay = orderRepository.findById(freshVnpay.getId()).orElseThrow();
        ShopOrder afterExpiredPickup = orderRepository.findById(expiredPickupCod.getId()).orElseThrow();
        ShopOrder seededShippingCod = orderRepository.findByOrderCode("TC-20261205-012").orElseThrow();

        assertThat(afterExpiredVnpay.getStatus()).isEqualTo("CANCELLED");
        assertThat(afterExpiredVnpay.isStockRestored()).isTrue();
        assertThat(afterExpiredVnpay.getSerialNote()).contains("quá hạn thanh toán VNPay");

        assertThat(afterExpiredPickup.getStatus()).isEqualTo("CANCELLED");
        assertThat(afterExpiredPickup.isStockRestored()).isTrue();
        assertThat(afterExpiredPickup.getSerialNote()).contains("quá hạn giữ máy tại quầy");

        assertThat(afterFreshVnpay.getStatus()).isNotEqualTo("CANCELLED");
        assertThat(seededShippingCod.getStatus()).isEqualTo("SHIPPING");

        // 2 cancelled orders restored +2 stock (7 -> 9) and decremented voucher once
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), mbp.getId()).orElseThrow().getQuantity())
                .isEqualTo(9);
        assertThat(voucherRepository.findByCodeIgnoreCase("TECH500K").orElseThrow().getUsedCount())
                .isEqualTo(usedBefore);

        // Second run is idempotent: 0 newly cancelled, stock stays 9
        assertThat(commerceService.cancelExpiredUnpaidOrders(Instant.now())).isZero();
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), mbp.getId()).orElseThrow().getQuantity())
                .isEqualTo(9);
    }

    private ShopOrder createPaidCompletedOrder(Product product, String code) {
        ShopOrder ord = new ShopOrder();
        ord.setOrderCode(code);
        ord.setUserId(customerUser.getId());
        ord.setStoreId(hnStore.getId());
        ord.setStoreCode(hnStore.getCode());
        ord.setCustomerName(customerUser.getFullName());
        ord.setCustomerPhone("0909111222");
        ord.setCustomerEmail(customerUser.getEmail());
        ord.setFulfillmentType("PICKUP");
        ord.setShippingAddress("Nhận tại quầy HN-01");
        ord.setPaymentMethod("VNPAY");
        ord.setPaymentStatus("PAID");
        ord.setStatus("COMPLETED");
        ord.setSubtotal(product.getPrice());
        ord.setDiscountAmount(0L);
        ord.setTotalAmount(product.getPrice());
        ord.setCreatedAt(Instant.now().minusSeconds(3600));

        OrderItem item = new OrderItem();
        item.setOrder(ord);
        item.setProductId(product.getId());
        item.setSku(product.getSku());
        item.setProductName(product.getName());
        item.setImageUrl(product.getImageUrl());
        item.setUnitPrice(product.getPrice());
        item.setQuantity(1);
        ord.getItems().add(item);
        return orderRepository.saveAndFlush(ord);
    }

    private static Map<String, String> parseQueryParams(String rawQuery) {
        Map<String, String> map = new LinkedHashMap<>();
        if (rawQuery == null || rawQuery.isBlank()) {
            return map;
        }
        for (String pair : rawQuery.split("&")) {
            int idx = pair.indexOf('=');
            if (idx > 0) {
                String k = URLDecoder.decode(pair.substring(0, idx), StandardCharsets.UTF_8);
                String v = URLDecoder.decode(pair.substring(idx + 1), StandardCharsets.UTF_8);
                map.put(k, v);
            }
        }
        return map;
    }
}
