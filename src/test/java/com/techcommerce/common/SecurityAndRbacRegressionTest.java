package com.techcommerce.common;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.commerce.BranchInventory;
import com.techcommerce.commerce.BranchInventoryRepository;
import com.techcommerce.commerce.Product;
import com.techcommerce.commerce.ProductRepository;
import com.techcommerce.commerce.ReturnRequest;
import com.techcommerce.commerce.ReturnRequestRepository;
import com.techcommerce.commerce.ShopOrder;
import com.techcommerce.commerce.ShopOrderRepository;
import com.techcommerce.commerce.SupportMessageRepository;
import com.techcommerce.commerce.VnpaySignatureVerifier;
import com.techcommerce.commerce.Voucher;
import com.techcommerce.commerce.VoucherRepository;
import com.techcommerce.commerce.WishlistItemRepository;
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
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.annotation.Transactional;

import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.flash;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class SecurityAndRbacRegressionTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private UserRepository userRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private ProductRepository productRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private ReturnRequestRepository returnRequestRepository;
    @Autowired private VoucherRepository voucherRepository;
    @Autowired private SupportMessageRepository supportMessageRepository;
    @Autowired private WishlistItemRepository wishlistItemRepository;
    @Autowired private JwtService jwtService;
    @Autowired private PasswordEncoder passwordEncoder;

    @Value("${app.vnpay.hash-secret}")
    private String vnpaySecret;

    private User admin;
    private User staffHn;
    private User staffHcm;
    private User customerA;
    private User customerB;
    private Store hnStore;
    private Store hcmStore;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        hcmStore = storeRepository.findByCode("HCM-01").orElseThrow();
        admin = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        staffHn = userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store").orElseThrow();
        staffHcm = userRepository.findByEmailIgnoreCase("staff.hcm@techcommerce.store").orElseThrow();
        customerA = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();

        customerB = userRepository.findByEmailIgnoreCase("customer.b@techcommerce.store").orElseGet(() -> {
            User u = new User();
            u.setEmail("customer.b@techcommerce.store");
            u.setFullName("Khách Hàng B");
            u.setPhone("0912345679");
            u.setPasswordHash(passwordEncoder.encode("Password123!"));
            u.setRole("CUSTOMER");
            u.setEnabled(true);
            return userRepository.saveAndFlush(u);
        });
    }

    private Cookie authCookie(User u) {
        return new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(u));
    }

    // --- BUG-01: Order Access Control & Official VNPay Callback Verification ---

    @Test
    void bug01_enforcesOrderOwnershipRemovesFallbackAndVerifiesVnpaySignatures() throws Exception {
        ShopOrder orderOfA = orderRepository.findByOrderCode("TC-20261206-018").orElseThrow();
        orderOfA.setUserId(customerA.getId());
        orderOfA.setPaymentMethod("VNPAY");
        orderOfA.setPaymentStatus("UNPAID");
        orderRepository.saveAndFlush(orderOfA);

        // 1. Anonymous blocked from /order/success
        mockMvc.perform(get("/order/success").param("orderCode", orderOfA.getOrderCode()))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/auth/login"));

        // 2. Customer B blocked from viewing Customer A's order (403)
        mockMvc.perform(get("/order/success")
                        .cookie(authCookie(customerB))
                        .param("orderCode", orderOfA.getOrderCode()))
                .andExpect(status().isForbidden());

        // 3. Missing, malformed, or non-existent orderCode returns 404 (no fallback to latest order!)
        mockMvc.perform(get("/order/success").cookie(authCookie(customerA)))
                .andExpect(status().isNotFound());
        mockMvc.perform(get("/order/success").cookie(authCookie(customerA)).param("orderCode", "INVALID-FORMAT"))
                .andExpect(status().isNotFound());
        mockMvc.perform(get("/order/success").cookie(authCookie(customerA)).param("orderCode", "TC-20261207-ZZZZ9999"))
                .andExpect(status().isNotFound());

        // 4. Owner Customer A can view their own order
        mockMvc.perform(get("/order/success").cookie(authCookie(customerA)).param("orderCode", orderOfA.getOrderCode()))
                .andExpect(status().isOk())
                .andExpect(model().attribute("orderCode", orderOfA.getOrderCode()));

        // 5. Forged VNPay signature rejected with 400 and does NOT mark PAID
        mockMvc.perform(get("/payments/vnpay/return")
                        .cookie(authCookie(customerA))
                        .param("vnp_TxnRef", orderOfA.getOrderCode())
                        .param("vnp_Amount", String.valueOf(orderOfA.getTotalAmount() * 100L))
                        .param("vnp_ResponseCode", "00")
                        .param("vnp_SecureHash", "deadbeef"))
                .andExpect(status().isBadRequest());
        assertThat(orderRepository.findById(orderOfA.getId()).orElseThrow().getPaymentStatus()).isEqualTo("UNPAID");

        // 6. Valid VNPay signature with failed vnp_ResponseCode=24 keeps UNPAID
        Map<String, String> failedParams = new LinkedHashMap<>();
        failedParams.put("vnp_TxnRef", orderOfA.getOrderCode());
        failedParams.put("vnp_Amount", String.valueOf(orderOfA.getTotalAmount() * 100L));
        failedParams.put("vnp_ResponseCode", "24");
        failedParams.put("vnp_TransactionStatus", "24");
        String failedSig = VnpaySignatureVerifier.signFields(failedParams, vnpaySecret);
        mockMvc.perform(get("/payments/vnpay/return")
                        .cookie(authCookie(customerA))
                        .param("vnp_TxnRef", failedParams.get("vnp_TxnRef"))
                        .param("vnp_Amount", failedParams.get("vnp_Amount"))
                        .param("vnp_ResponseCode", "24")
                        .param("vnp_TransactionStatus", "24")
                        .param("vnp_SecureHash", failedSig))
                .andExpect(status().isBadRequest());
        assertThat(orderRepository.findById(orderOfA.getId()).orElseThrow().getPaymentStatus()).isEqualTo("UNPAID");

        // 7. Valid VNPay signature + response 00 marks order PAID, and duplicate replay is idempotent
        Map<String, String> okParams = new LinkedHashMap<>();
        okParams.put("vnp_TxnRef", orderOfA.getOrderCode());
        okParams.put("vnp_Amount", String.valueOf(orderOfA.getTotalAmount() * 100L));
        okParams.put("vnp_ResponseCode", "00");
        okParams.put("vnp_TransactionStatus", "00");
        okParams.put("vnp_TransactionNo", "VNP14567890");
        String okSig = VnpaySignatureVerifier.signFields(okParams, vnpaySecret);

        for (int attempt = 1; attempt <= 2; attempt++) {
            mockMvc.perform(get("/payments/vnpay/return")
                            .cookie(authCookie(customerA))
                            .param("vnp_TxnRef", okParams.get("vnp_TxnRef"))
                            .param("vnp_Amount", okParams.get("vnp_Amount"))
                            .param("vnp_ResponseCode", "00")
                            .param("vnp_TransactionStatus", "00")
                            .param("vnp_TransactionNo", "VNP14567890")
                            .param("vnp_SecureHash", okSig))
                    .andExpect(status().isOk());
        }
        assertThat(orderRepository.findById(orderOfA.getId()).orElseThrow().getPaymentStatus()).isEqualTo("PAID");

        // 8. COD order cannot be processed via VNPay callback
        ShopOrder codOrder = orderRepository.findByOrderCode("TC-20261205-012").orElseThrow();
        codOrder.setUserId(customerA.getId());
        orderRepository.saveAndFlush(codOrder);
        Map<String, String> codParams = new LinkedHashMap<>();
        codParams.put("vnp_TxnRef", codOrder.getOrderCode());
        codParams.put("vnp_Amount", String.valueOf(codOrder.getTotalAmount() * 100L));
        codParams.put("vnp_ResponseCode", "00");
        String codSig = VnpaySignatureVerifier.signFields(codParams, vnpaySecret);
        mockMvc.perform(get("/payments/vnpay/return")
                        .cookie(authCookie(customerA))
                        .param("vnp_TxnRef", codOrder.getOrderCode())
                        .param("vnp_Amount", codParams.get("vnp_Amount"))
                        .param("vnp_ResponseCode", "00")
                        .param("vnp_SecureHash", codSig))
                .andExpect(status().isBadRequest());
        assertThat(orderRepository.findById(codOrder.getId()).orElseThrow().getPaymentStatus()).isEqualTo("UNPAID");
    }

    // --- BUG-02 & BUG-18: Strict Branch Isolation for STAFF across Inventory, Orders, Returns, Chat, Dashboard & CSV ---

    @Test
    void bug02_and_bug18_staffIsStrictlyScopedToAssignedBranchWhileAdminManagesAll() throws Exception {
        BranchInventory hcmInv = inventoryRepository.findByStoreIdOrderByProductIdAsc(hcmStore.getId()).get(0);
        int hcmQtyBefore = hcmInv.getQuantity();
        ShopOrder hcmOrder = orderRepository.findByOrderCode("TC-20261205-012").orElseThrow();
        String hcmStatusBefore = hcmOrder.getStatus();
        ReturnRequest dnReturn = returnRequestRepository.findByReturnCode("RT-2026-019").orElseThrow();

        // STAFF HN cannot view or modify HCM inventory
        mockMvc.perform(get("/admin/inventory").cookie(authCookie(staffHn)).param("storeId", String.valueOf(hcmStore.getId())))
                .andExpect(status().isForbidden());
        mockMvc.perform(post("/admin/inventory/" + hcmInv.getId() + "/adjust")
                        .with(csrf()).cookie(authCookie(staffHn)).param("exactQty", "999"))
                .andExpect(status().isForbidden());
        assertThat(inventoryRepository.findById(hcmInv.getId()).orElseThrow().getQuantity()).isEqualTo(hcmQtyBefore);

        // STAFF HN cannot modify HCM order
        mockMvc.perform(post("/admin/orders/" + hcmOrder.getId() + "/status")
                        .with(csrf()).cookie(authCookie(staffHn)).param("status", "COMPLETED"))
                .andExpect(status().isForbidden());
        assertThat(orderRepository.findById(hcmOrder.getId()).orElseThrow().getStatus()).isEqualTo(hcmStatusBefore);

        // STAFF HN cannot decide DN return
        mockMvc.perform(post("/admin/returns/" + dnReturn.getId() + "/decision")
                        .with(csrf()).cookie(authCookie(staffHn)).param("decision", "APPROVED"))
                .andExpect(status().isForbidden());
        assertThat(returnRequestRepository.findById(dnReturn.getId()).orElseThrow().getStatus()).isEqualTo("PENDING");

        // STAFF HN CSV export contains ONLY HN-01 orders and forbids ?storeId=HCM
        MvcResult staffCsv = mockMvc.perform(get("/admin/dashboard/export.csv").cookie(authCookie(staffHn)))
                .andExpect(status().isOk())
                .andReturn();
        String csvBody = staffCsv.getResponse().getContentAsString();
        assertThat(csvBody).contains("HN-01").doesNotContain("HCM-01").doesNotContain("DN-01");

        mockMvc.perform(get("/admin/dashboard/export.csv").cookie(authCookie(staffHn))
                        .param("storeId", String.valueOf(hcmStore.getId())))
                .andExpect(status().isForbidden());

        // STAFF HN cannot reply to HCM chat thread CH-102, but CAN reply to HN thread CH-101
        mockMvc.perform(post("/admin/chat/reply").with(csrf()).cookie(authCookie(staffHn))
                        .param("threadCode", "CH-102").param("message", "Cross-branch reply"))
                .andExpect(status().isForbidden());
        mockMvc.perform(post("/admin/chat/reply").with(csrf()).cookie(authCookie(staffHn))
                        .param("threadCode", "CH-101").param("message", "Phản hồi hợp lệ từ HN-01"))
                .andExpect(status().is3xxRedirection());
        var ch101 = supportMessageRepository.findByThreadCodeOrderByCreatedAtAscIdAsc("CH-101");
        assertThat(ch101.get(ch101.size() - 1).getCustomerName()).isEqualTo("Phạm Gia Huy");

        // BUG-18: STAFF and ADMIN with no personal orders see empty /orders list
        mockMvc.perform(get("/orders").cookie(authCookie(staffHn)))
                .andExpect(status().isOk())
                .andExpect(model().attribute("orders", List.of()));
        mockMvc.perform(get("/orders").cookie(authCookie(admin)))
                .andExpect(status().isOk())
                .andExpect(model().attribute("orders", List.of()));

        // ADMIN can adjust HCM inventory across branches legitimately
        mockMvc.perform(post("/admin/inventory/" + hcmInv.getId() + "/adjust")
                        .with(csrf()).cookie(authCookie(admin)).param("delta", "1"))
                .andExpect(status().is3xxRedirection());
        assertThat(inventoryRepository.findById(hcmInv.getId()).orElseThrow().getQuantity()).isEqualTo(hcmQtyBefore + 1);
    }

    // --- BUG-03 & BUG-04: Return Ownership, 7-Day Window, Duplicate Prevention & Return Decision Flow ---

    @Test
    void bug03_and_bug04_returnRequestsEnforceOwnershipEligibilityAndSingleRestock() throws Exception {
        Product prod = productRepository.findBySlug("sony-wh-1000xm5").orElseThrow();
        ShopOrder freshCompleted = new ShopOrder();
        freshCompleted.setOrderCode("TC-20261207-RET001");
        freshCompleted.setUserId(customerA.getId());
        freshCompleted.setStoreId(hnStore.getId());
        freshCompleted.setStoreCode(hnStore.getCode());
        freshCompleted.setCustomerName(customerA.getFullName());
        freshCompleted.setCustomerPhone("0901000004");
        freshCompleted.setStatus("COMPLETED");
        freshCompleted.setPaymentStatus("PAID");
        freshCompleted.setTotalAmount(prod.getPrice());
        freshCompleted.setCreatedAt(Instant.now().minus(2, ChronoUnit.DAYS));
        com.techcommerce.commerce.OrderItem oi = new com.techcommerce.commerce.OrderItem();
        oi.setOrder(freshCompleted);
        oi.setProductId(prod.getId());
        oi.setSku(prod.getSku());
        oi.setProductName(prod.getName());
        oi.setUnitPrice(prod.getPrice());
        oi.setQuantity(1);
        freshCompleted.getItems().add(oi);
        freshCompleted = orderRepository.saveAndFlush(freshCompleted);

        // Customer B blocked from creating return on Customer A's order (IDOR -> 403)
        mockMvc.perform(post("/orders/" + freshCompleted.getId() + "/return")
                        .with(csrf()).cookie(authCookie(customerB)).param("reason", "IDOR attempt"))
                .andExpect(status().isForbidden());

        // Pending order cannot be returned
        ShopOrder pendingOrd = orderRepository.findByOrderCode("TC-20261206-017").orElseThrow();
        pendingOrd.setUserId(customerA.getId());
        orderRepository.saveAndFlush(pendingOrd);
        mockMvc.perform(post("/orders/" + pendingOrd.getId() + "/return")
                        .with(csrf()).cookie(authCookie(customerA)).param("reason", "Chưa giao xong"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));

        // Order older than 7 days cannot be returned
        ShopOrder expiredOrd = new ShopOrder();
        expiredOrd.setOrderCode("TC-20261101-OLD001");
        expiredOrd.setUserId(customerA.getId());
        expiredOrd.setStoreId(hnStore.getId());
        expiredOrd.setStoreCode(hnStore.getCode());
        expiredOrd.setCustomerName(customerA.getFullName());
        expiredOrd.setCustomerPhone("0901000004");
        expiredOrd.setStatus("COMPLETED");
        expiredOrd.setTotalAmount(1_000_000L);
        expiredOrd.setCreatedAt(Instant.now().minus(9, ChronoUnit.DAYS));
        expiredOrd = orderRepository.saveAndFlush(expiredOrd);
        mockMvc.perform(post("/orders/" + expiredOrd.getId() + "/return")
                        .with(csrf()).cookie(authCookie(customerA)).param("reason", "Quá 7 ngày"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));

        // Owner Customer A creates valid return once; second attempt is blocked
        long countBefore = returnRequestRepository.count();
        mockMvc.perform(post("/orders/" + freshCompleted.getId() + "/return")
                        .with(csrf()).cookie(authCookie(customerA)).param("reason", "Lỗi tai nghe bên trái"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));
        assertThat(returnRequestRepository.count()).isEqualTo(countBefore + 1);

        mockMvc.perform(post("/orders/" + freshCompleted.getId() + "/return")
                        .with(csrf()).cookie(authCookie(customerA)).param("reason", "Tạo trùng lần 2"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));
        assertThat(returnRequestRepository.count()).isEqualTo(countBefore + 1);

        // BUG-04: Admin approves & restocks once; missing decision returns 400 (not 500); second restock is blocked
        ReturnRequest createdRet = returnRequestRepository.findAllByOrderByCreatedAtDescIdDesc().get(0);
        int stockBeforeRestock = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), prod.getId()).orElseThrow().getQuantity();

        mockMvc.perform(post("/admin/returns/" + createdRet.getId() + "/decision")
                        .with(csrf()).cookie(authCookie(admin)))
                .andExpect(status().isBadRequest());

        mockMvc.perform(post("/admin/returns/" + createdRet.getId() + "/decision")
                        .cookie(authCookie(admin)).param("decision", "APPROVED"))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/admin/returns/" + createdRet.getId() + "/decision")
                        .with(csrf()).cookie(authCookie(admin))
                        .param("decision", "APPROVED")
                        .param("restock", "true")
                        .param("technicianNote", "Đã kiểm tra và nhập lại kho"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));

        int stockAfterFirstRestock = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), prod.getId()).orElseThrow().getQuantity();
        assertThat(stockAfterFirstRestock).isEqualTo(stockBeforeRestock + 1);

        // Second restock attempt must NOT add inventory again
        mockMvc.perform(post("/admin/returns/" + createdRet.getId() + "/decision")
                        .with(csrf()).cookie(authCookie(admin))
                        .param("decision", "APPROVED")
                        .param("restock", "true"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), prod.getId()).orElseThrow().getQuantity())
                .isEqualTo(stockAfterFirstRestock);
    }

    // --- BUG-05, BUG-07 & BUG-13: Checkout Stock Check, Order Cancellation Restoration & State Machine ---

    @Test
    void bug05_bug07_bug13_blocksOversellingRestoresStockOnCancelAndEnforcesOrderStateMachine() throws Exception {
        Product thinkpad = productRepository.findBySlug("thinkpad-x1-carbon-g11").orElseThrow();
        BranchInventory hnThinkpad = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), thinkpad.getId()).orElseThrow();
        hnThinkpad.setQuantity(1);
        hnThinkpad.setReservedQuantity(0);
        inventoryRepository.saveAndFlush(hnThinkpad);

        // 1. Stock = 1, order quantity = 2 -> rejected!
        MockHttpSession session = new MockHttpSession();
        mockMvc.perform(post("/cart/add").with(csrf()).session(session)
                .param("productId", String.valueOf(thinkpad.getId())).param("quantity", "2"));

        MvcResult chkRes = mockMvc.perform(get("/checkout").session(session).cookie(authCookie(customerA)))
                .andExpect(status().isOk())
                .andReturn();
        String checkoutToken = String.valueOf(chkRes.getModelAndView().getModel().get("checkoutToken"));

        mockMvc.perform(post("/checkout").with(csrf()).session(session).cookie(authCookie(customerA))
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("customerName", "Khách Mua")
                        .param("customerPhone", "0901234567")
                        .param("fulfillmentType", "PICKUP")
                        .param("paymentMethod", "COD")
                        .param("checkoutToken", checkoutToken))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/checkout"))
                .andExpect(flash().attributeExists("error"));
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), thinkpad.getId()).orElseThrow().getQuantity()).isEqualTo(1);

        // 2. DELIVERY without shippingAddress or with invalid phone -> rejected!
        mockMvc.perform(post("/cart/update").with(csrf()).session(session)
                .param("productId", String.valueOf(thinkpad.getId())).param("quantity", "1"));
        mockMvc.perform(post("/checkout").with(csrf()).session(session).cookie(authCookie(customerA))
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("customerName", "Khách Mua")
                        .param("customerPhone", "0901234567")
                        .param("fulfillmentType", "DELIVERY")
                        .param("shippingAddress", "   ")
                        .param("paymentMethod", "COD")
                        .param("checkoutToken", checkoutToken))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));

        // 3. Valid DELIVERY order for 1 unit deducts stock to 0 and keeps paymentStatus = UNPAID
        MvcResult okOrder = mockMvc.perform(post("/checkout").with(csrf()).session(session).cookie(authCookie(customerA))
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("customerName", "Khách Mua")
                        .param("customerPhone", "0901234567")
                        .param("fulfillmentType", "DELIVERY")
                        .param("shippingAddress", "12 Cầu Giấy, Hà Nội")
                        .param("paymentMethod", "COD")
                        .param("checkoutToken", checkoutToken))
                .andExpect(status().is3xxRedirection())
                .andReturn();
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), thinkpad.getId()).orElseThrow().getQuantity()).isZero();

        String loc = okOrder.getResponse().getRedirectedUrl();
        String orderCode = loc.substring(loc.indexOf("orderCode=") + "orderCode=".length());
        ShopOrder placed = orderRepository.findByOrderCode(orderCode).orElseThrow();
        assertThat(placed.getPaymentStatus()).isEqualTo("UNPAID");
        assertThat(placed.getStatus()).isEqualTo("PENDING");

        // 4. Transition PENDING -> PREPARING succeeds; INVALID_STATE rejected
        mockMvc.perform(post("/admin/orders/" + placed.getId() + "/status")
                        .with(csrf()).cookie(authCookie(admin)).param("status", "INVALID_STATE"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));

        mockMvc.perform(post("/admin/orders/" + placed.getId() + "/status")
                        .with(csrf()).cookie(authCookie(admin)).param("status", "PREPARING"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));

        // 5. Cancel order -> restores stock back to 1; second cancel rejected; CANCELLED -> COMPLETED rejected!
        mockMvc.perform(post("/admin/orders/" + placed.getId() + "/status")
                        .with(csrf()).cookie(authCookie(admin)).param("status", "CANCELLED"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), thinkpad.getId()).orElseThrow().getQuantity()).isEqualTo(1);

        mockMvc.perform(post("/admin/orders/" + placed.getId() + "/status")
                        .with(csrf()).cookie(authCookie(admin)).param("status", "CANCELLED"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), thinkpad.getId()).orElseThrow().getQuantity()).isEqualTo(1);

        mockMvc.perform(post("/admin/orders/" + placed.getId() + "/status")
                        .with(csrf()).cookie(authCookie(admin)).param("status", "COMPLETED"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));
        assertThat(orderRepository.findById(placed.getId()).orElseThrow().getStatus()).isEqualTo("CANCELLED");
    }

    // --- BUG-08, BUG-09, BUG-11, BUG-14, BUG-16, BUG-17: Session Cleanliness, Guest Merge, Admin Lock Guard, JWT Revocation, 400/404, Headers & Static Tailwind ---

    @Test
    void bug08_freshSessionIsEmptyStaysEmptyAfterClearAndMergesGuestCartAndWishlistOnLogin() throws Exception {
        MockHttpSession guestSession = new MockHttpSession();
        mockMvc.perform(get("/cart").session(guestSession))
                .andExpect(status().isOk())
                .andExpect(model().attribute("cartLines", List.of()))
                .andExpect(model().attribute("savedItems", List.of()));
        mockMvc.perform(get("/compare").session(guestSession))
                .andExpect(status().isOk())
                .andExpect(model().attribute("compareItems", List.of()));
        mockMvc.perform(get("/wishlist").session(guestSession))
                .andExpect(status().isOk())
                .andExpect(model().attribute("wishlistItems", List.of()));

        Product p = productRepository.findBySlug("keychron-k2-pro-qmk").orElseThrow();
        // Add then remove sole item from Compare -> remains empty!
        mockMvc.perform(post("/compare/toggle").with(csrf()).session(guestSession).param("productId", String.valueOf(p.getId())));
        mockMvc.perform(post("/compare/toggle").with(csrf()).session(guestSession).param("productId", String.valueOf(p.getId())));
        mockMvc.perform(get("/compare").session(guestSession))
                .andExpect(model().attribute("compareItems", List.of()));

        // Guest adds to cart and wishlist, then logs in as Customer B -> preserved in new session + DB wishlist!
        mockMvc.perform(post("/cart/add").with(csrf()).session(guestSession).param("productId", String.valueOf(p.getId())).param("quantity", "2"));
        mockMvc.perform(post("/wishlist/toggle").with(csrf()).session(guestSession).param("productId", String.valueOf(p.getId())));

        MvcResult loginRes = mockMvc.perform(post("/auth/login").with(csrf()).session(guestSession)
                        .param("email", customerB.getEmail()).param("password", "Password123!"))
                .andExpect(status().is3xxRedirection())
                .andReturn();
        assertThat(wishlistItemRepository.findByUserIdAndProductId(customerB.getId(), p.getId())).isPresent();
        MockHttpSession postLoginSession = (MockHttpSession) loginRes.getRequest().getSession(false);
        assertThat(postLoginSession).isNotNull();
        Cookie custBCookie = loginRes.getResponse().getCookie(JwtService.ACCESS_COOKIE_NAME);
        mockMvc.perform(get("/cart").session(postLoginSession).cookie(custBCookie))
                .andExpect(status().isOk())
                .andExpect(result -> assertThat((List<?>) result.getModelAndView().getModel().get("cartLines")).hasSize(1));
    }

    @Test
    void bug09_and_bug11_preventsAdminSelfOrLastAdminLockoutAndRevokesAccessTokenOnLogout() throws Exception {
        // Sole ADMIN cannot lock themselves
        mockMvc.perform(post("/admin/users/" + admin.getId() + "/toggle-status")
                        .with(csrf()).cookie(authCookie(admin)))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));
        assertThat(userRepository.findById(admin.getId()).orElseThrow().isEnabled()).isTrue();

        // Add backup ADMIN #2 -> ADMIN #1 can lock ADMIN #2, then ADMIN #1 still cannot lock themselves
        User admin2 = new User();
        admin2.setEmail("admin2@techcommerce.store");
        admin2.setFullName("Backup Admin");
        admin2.setPasswordHash(passwordEncoder.encode("Password123!"));
        admin2.setRole("ADMIN");
        admin2.setEnabled(true);
        admin2 = userRepository.saveAndFlush(admin2);

        mockMvc.perform(post("/admin/users/" + admin2.getId() + "/toggle-status")
                        .with(csrf()).cookie(authCookie(admin)))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));
        assertThat(userRepository.findById(admin2.getId()).orElseThrow().isEnabled()).isFalse();

        // BUG-11: Logout immediately revokes pre-logout ACCESS_TOKEN while keeping other user's token valid
        Cookie staffHnToken = authCookie(staffHn);
        Cookie staffHcmToken = authCookie(staffHcm);

        mockMvc.perform(post("/auth/logout").with(csrf()).cookie(staffHnToken))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/auth/login?logout=true"));

        // Replay pre-logout ACCESS_TOKEN -> rejected!
        mockMvc.perform(get("/admin/dashboard").cookie(staffHnToken))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/auth/login"));

        // Other user's token unaffected
        mockMvc.perform(get("/admin/dashboard").cookie(staffHcmToken))
                .andExpect(status().isOk());
    }

    @Test
    void bug14_bug16_bug17_enforcesHttp400And404SecurityHeadersAndStaticTailwindBundle() throws Exception {
        // BUG-14: Type mismatch & missing required param return 400 (never 500)
        mockMvc.perform(post("/cart/add").with(csrf()).param("productId", "not-a-long"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post("/cart/update").with(csrf()).param("productId", "1"))
                .andExpect(status().isBadRequest());

        // Non-existent product slug and empty /products/detail return 404
        mockMvc.perform(get("/products/slug-does-not-exist-99999"))
                .andExpect(status().isNotFound());
        mockMvc.perform(get("/products/detail"))
                .andExpect(status().isNotFound());

        // BUG-16: Security headers (CSP, Permissions-Policy, XFO, XCTO, Referrer-Policy) + /api/** private default
        mockMvc.perform(get("/"))
                .andExpect(status().isOk())
                .andExpect(header().exists("Content-Security-Policy"))
                .andExpect(header().exists("Permissions-Policy"))
                .andExpect(header().string("X-Frame-Options", "SAMEORIGIN"))
                .andExpect(header().string("X-Content-Type-Options", "nosniff"));

        mockMvc.perform(post("/api/private-test").with(csrf()))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/does-not-exist").accept(org.springframework.http.MediaType.APPLICATION_JSON))
                .andExpect(status().isNotFound());

        mockMvc.perform(get("/WEB-INF/jsp/health.jsp"))
                .andExpect(status().isForbidden());

        // BUG-17 & BUG-12: Static tailwind.min.css exists and decorators contain zero cdn.tailwindcss.com
        assertThat(Files.exists(Path.of("src/main/webapp/assets/css/tailwind.min.css"))).isTrue();
        assertThat(Files.size(Path.of("src/main/webapp/assets/css/tailwind.min.css"))).isGreaterThan(10_000L);
        for (String dec : List.of("web.jsp", "admin.jsp", "auth.jsp")) {
            String content = Files.readString(Path.of("src/main/webapp/WEB-INF/decorators/" + dec));
            assertThat(content).doesNotContain("cdn.tailwindcss.com").contains("tailwind.min.css");
        }
    }
}
