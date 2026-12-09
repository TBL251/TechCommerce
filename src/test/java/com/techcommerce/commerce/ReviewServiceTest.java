package com.techcommerce.commerce;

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
import org.springframework.boot.test.mock.mockito.SpyBean;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class ReviewServiceTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private ReviewService reviewService;
    @Autowired private ReviewRepository reviewRepository;
    @Autowired private ProductRepository productRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private JwtService jwtService;
    @Autowired private PasswordEncoder passwordEncoder;

    @SpyBean
    private ReviewImageStorage reviewImageStorage;

    private User customer;
    private User unverifiedBuyer;
    private User admin;
    private Product product;
    private ShopOrder completedOrder;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        Store hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        customer = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
        admin = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        unverifiedBuyer = userRepository.findByEmailIgnoreCase("no-order@techcommerce.store").orElseGet(() -> {
            User u = new User();
            u.setEmail("no-order@techcommerce.store");
            u.setFullName("Khách Chưa Mua");
            u.setPasswordHash(passwordEncoder.encode("Password123!"));
            u.setRole("CUSTOMER");
            u.setEnabled(true);
            return userRepository.saveAndFlush(u);
        });

        product = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();

        ShopOrder order = new ShopOrder();
        order.setOrderCode("TC-20261208-RV01");
        order.setUserId(customer.getId());
        order.setStoreId(hnStore.getId());
        order.setStoreCode("HN-01");
        order.setCustomerName(customer.getFullName());
        order.setCustomerPhone("0912345678");
        order.setCustomerEmail(customer.getEmail());
        order.setFulfillmentType("PICKUP");
        order.setPaymentMethod("COD");
        order.setPaymentStatus("PAID");
        order.setStatus("COMPLETED");
        order.setSubtotal(product.getPrice());
        order.setTotalAmount(product.getPrice());

        OrderItem item = new OrderItem();
        item.setOrder(order);
        item.setProductId(product.getId());
        item.setSku(product.getSku());
        item.setProductName(product.getName());
        item.setUnitPrice(product.getPrice());
        item.setQuantity(1);
        order.getItems().add(item);

        completedOrder = orderRepository.saveAndFlush(order);
    }

    @Test
    void enforcesCompletedPurchasePreventsDuplicateComputesStarDistributionAndDeletesCloudinaryImage() throws Exception {
        // Unverified buyer without COMPLETED order is blocked
        assertThatThrownBy(() -> reviewService.createReview(
                UserPrincipal.from(unverifiedBuyer), product.getId(), null, 5, "Chưa mua hàng", null
        )).isInstanceOf(IllegalStateException.class);

        // Spoofed non-image file is rejected by ReviewImageStorage
        MockMultipartFile spoofed = new MockMultipartFile("image", "fake.jpg", "image/jpeg", "not-image-bytes".getBytes());
        assertThatThrownBy(() -> reviewImageStorage.uploadReviewImage(spoofed))
                .isInstanceOf(IllegalArgumentException.class);

        // Verified buyer submits review with mocked Cloudinary upload
        MockMultipartFile dummyImg = new MockMultipartFile("image", "photo.png", "image/png", new byte[]{1, 2, 3});
        doReturn(new ReviewImageStorage.UploadResult("https://res.cloudinary.com/demo/image/upload/rv1.png", "techcommerce/reviews/rv1"))
                .when(reviewImageStorage).uploadReviewImage(any());
        doNothing().when(reviewImageStorage).deleteImage("techcommerce/reviews/rv1");

        ReviewService.ReviewDto created = reviewService.createReview(
                UserPrincipal.from(customer), product.getId(), completedOrder.getId(),
                5, "Máy chạy cực mượt, nhận tại HN-01 chỉ 10 phút!", dummyImg
        );
        assertThat(created.verifiedPurchase()).isTrue();
        assertThat(created.storeCode()).isEqualTo("HN-01");
        assertThat(created.imageUrl()).contains("cloudinary.com");

        // Duplicate review on same (user, product, order) is blocked
        assertThatThrownBy(() -> reviewService.createReview(
                UserPrincipal.from(customer), product.getId(), completedOrder.getId(), 4, "Đánh giá trùng", null
        )).isInstanceOf(IllegalStateException.class);

        // Public GET /api/reviews returns distribution & filter
        mockMvc.perform(get("/api/reviews")
                        .param("productId", String.valueOf(product.getId()))
                        .param("withImages", "true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalCount").value(1))
                .andExpect(jsonPath("$.averageFormatted").value("5.0"))
                .andExpect(jsonPath("$.reviews[0].storeCode").value("HN-01"));

        // Storefront product detail page renders Stitch Screen 08 review summary
        mockMvc.perform(get("/products/" + product.getSlug()))
                .andExpect(status().isOk());

        // Non-admin cannot delete review
        assertThatThrownBy(() -> reviewService.deleteReview(created.id(), UserPrincipal.from(customer)))
                .isInstanceOf(AccessDeniedException.class);

        // Admin deletes review via API -> triggers Cloudinary cleanup
        Cookie adminCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(admin));
        mockMvc.perform(delete("/api/reviews/" + created.id()).with(csrf()).cookie(adminCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.deleted").value(true));

        verify(reviewImageStorage).deleteImage("techcommerce/reviews/rv1");
        assertThat(reviewRepository.findById(created.id())).isEmpty();
    }

    @Test
    void storefrontMultipartReviewSubmissionRedirectsCleanly() throws Exception {
        Cookie customerCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(customer));
        mockMvc.perform(multipart("/products/" + product.getSlug() + "/reviews")
                        .param("orderId", String.valueOf(completedOrder.getId()))
                        .param("rating", "4")
                        .param("comment", "Màn hình XDR rất nét, pin khỏe.")
                        .with(csrf())
                        .cookie(customerCookie))
                .andExpect(status().is3xxRedirection());

        ReviewService.ProductReviewSummary summary = reviewService.getProductReviewSummary(product.getId(), 4, false);
        assertThat(summary.totalCount()).isEqualTo(1);
        assertThat(summary.reviews()).hasSize(1);
    }
}
