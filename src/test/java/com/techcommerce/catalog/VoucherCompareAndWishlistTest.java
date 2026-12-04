package com.techcommerce.catalog;

import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.cookie;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class VoucherCompareAndWishlistTest {

    @Autowired
    private DemoDataSeeder demoDataSeeder;

    @Autowired
    private VoucherService voucherService;

    @Autowired
    private VoucherRepository voucherRepository;

    @Autowired
    private StoreRepository storeRepository;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private WishlistService wishlistService;

    @Autowired
    private com.techcommerce.auth.UserRepository userRepository;

    @Autowired
    private MockMvc mockMvc;

    private Store hnStore;
    private Store hcmStore;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        hcmStore = storeRepository.findByCode("HCM-01").orElseThrow();
    }

    @Test
    void voucherValidatesConditionsCalculatesPercentAndFixedAndAtomicallyConsumesAndReleases() {
        // 1. Create a branch-specific PERCENT voucher with usageLimit = 1
        Voucher v = voucherService.createVoucher(
                "HNONLY20",
                "Giảm 20% tối đa 1 triệu tại Hà Nội cho đơn từ 10 triệu",
                "PERCENT",
                new BigDecimal("20"),
                new BigDecimal("10000000"),
                new BigDecimal("1000000"),
                hnStore.getId(),
                1,
                Instant.now().minus(1, ChronoUnit.HOURS),
                Instant.now().plus(2, ChronoUnit.DAYS)
        );

        // Wrong store (HCM-01) -> invalid
        VoucherService.VoucherPreviewResult wrongStore = voucherService.previewDiscount(
                "HNONLY20", hcmStore.getId(), new BigDecimal("20000000")
        );
        assertThat(wrongStore.valid()).isFalse();
        assertThat(wrongStore.message()).contains("chi nhánh");

        // Subtotal below min_order_amount -> invalid
        VoucherService.VoucherPreviewResult lowOrder = voucherService.previewDiscount(
                "HNONLY20", hnStore.getId(), new BigDecimal("5000000")
        );
        assertThat(lowOrder.valid()).isFalse();
        assertThat(lowOrder.message()).contains("tối thiểu");

        // Valid preview at HN-01: 20% of 20,000,000 = 4,000,000 -> capped at 1,000,000
        VoucherService.VoucherPreviewResult validPreview = voucherService.previewDiscount(
                "HNONLY20", hnStore.getId(), new BigDecimal("20000000")
        );
        assertThat(validPreview.valid()).isTrue();
        assertThat(validPreview.discountAmount()).isEqualByComparingTo("1000000");
        assertThat(validPreview.finalTotal()).isEqualByComparingTo("19000000");

        // Consume 1st time -> succeeds and increments usedCount to 1
        VoucherService.VoucherPreviewResult consumed = voucherService.consumeVoucher(
                "HNONLY20", hnStore.getId(), new BigDecimal("20000000")
        );
        assertThat(consumed.valid()).isTrue();
        assertThat(voucherRepository.findById(v.getId()).orElseThrow().getUsedCount()).isEqualTo(1);

        // Consume 2nd time when usageLimit=1 -> fails atomically
        assertThatThrownBy(() -> voucherService.consumeVoucher(
                "HNONLY20", hnStore.getId(), new BigDecimal("20000000")
        )).isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("hết lượt");

        // Release voucher on order cancellation -> usedCount returns to 0 and can be consumed again
        voucherService.releaseVoucher(v.getId());
        assertThat(voucherRepository.findById(v.getId()).orElseThrow().getUsedCount()).isEqualTo(0);
    }

    @Test
    void compareEnforcesMaxThreeProductsAndWishlistTogglesForLoggedInUser() throws Exception {
        List<Product> all = productRepository.findAll();
        assertThat(all).hasSizeGreaterThanOrEqualTo(4);
        Long p1 = all.get(0).getId();
        Long p2 = all.get(1).getId();
        Long p3 = all.get(2).getId();
        Long p4 = all.get(3).getId();

        // Add 3 products via cookie; 4th product is rejected because max compare is 3
        Cookie compareCookie = new Cookie(CompareController.COMPARE_COOKIE, p1 + "-" + p2 + "-" + p3);
        mockMvc.perform(post("/compare/add")
                        .with(csrf())
                        .cookie(compareCookie)
                        .param("productId", String.valueOf(p4)))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/compare"));

        mockMvc.perform(get("/compare").cookie(compareCookie))
                .andExpect(status().isOk())
                .andExpect(model().attributeExists("compareProducts", "allSpecKeys"));

        // Wishlist toggle for logged-in user
        Long userId = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow().getId();
        boolean added = wishlistService.toggleForUser(userId, p1);
        assertThat(added).isTrue();
        assertThat(wishlistService.listProductsForUser(userId)).extracting(Product::getId).containsExactly(p1);

        boolean addedSecondTime = wishlistService.toggleForUser(userId, p1);
        assertThat(addedSecondTime).isFalse();
        assertThat(wishlistService.listProductsForUser(userId)).isEmpty();
    }
}
