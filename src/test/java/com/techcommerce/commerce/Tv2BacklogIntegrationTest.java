package com.techcommerce.commerce;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.common.StorefrontUiController;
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
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.cookie;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.flash;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class Tv2BacklogIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private UserRepository userRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private ProductRepository productRepository;
    @Autowired private ProductVariantRepository variantRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private StockAlertRepository stockAlertRepository;
    @Autowired private JwtService jwtService;
    @Autowired private EmailService emailService;

    private User admin;
    private User staffHn;
    private Store hnStore;
    private Product mbp14;
    private Product iphone16;
    private Product sonyXm5;
    private Integer originalSonyHnQty;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        emailService.clearRecordedEmails();
        admin = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        staffHn = userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store").orElseThrow();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        mbp14 = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();
        iphone16 = productRepository.findBySlug("iphone-16-pro-256").orElseThrow();
        sonyXm5 = productRepository.findBySlug("sony-wh-1000xm5").orElseThrow();
        originalSonyHnQty = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), sonyXm5.getId())
                .map(BranchInventory::getQuantity)
                .orElse(16);
    }

    @AfterEach
    void tearDown() {
        stockAlertRepository.deleteAll();
        variantRepository.findBySkuIgnoreCase("MBP14-TV2-TEST-2TB").ifPresent(variantRepository::delete);
        inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), sonyXm5.getId()).ifPresent(inv -> {
            inv.setQuantity(originalSonyHnQty);
            inv.setReservedQuantity(0);
            inventoryRepository.save(inv);
        });
        emailService.clearRecordedEmails();
    }

    private Cookie authCookie(User u) {
        return new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(u));
    }

    @Test
    void productVariantsCrudSpecsJsonAndStorefrontDisplayWorkWithAdminRbac() throws Exception {
        // Seeded variants exist and are exposed on /products/{slug}
        List<ProductVariant> seeded = variantRepository.findByProductIdAndActiveTrueOrderByPriceAscIdAsc(mbp14.getId());
        assertThat(seeded).hasSizeGreaterThanOrEqualTo(2);
        assertThat(seeded.get(0).getSpecsMap()).containsKey("cpu");

        mockMvc.perform(get("/products/" + mbp14.getSlug()))
                .andExpect(status().isOk())
                .andExpect(model().attributeExists("variants"))
                .andExpect(result -> {
                    @SuppressWarnings("unchecked")
                    List<ProductVariant> modelVariants = (List<ProductVariant>) result.getModelAndView().getModel().get("variants");
                    assertThat(modelVariants).hasSizeGreaterThanOrEqualTo(2);
                });

        // STAFF cannot manage catalog variants (403)
        mockMvc.perform(post("/admin/catalog/variants")
                        .with(csrf())
                        .cookie(authCookie(staffHn))
                        .param("productId", String.valueOf(mbp14.getId()))
                        .param("sku", "MBP14-TV2-TEST-2TB")
                        .param("color", "Space Black")
                        .param("storage", "32GB / 2TB")
                        .param("price", "52990000"))
                .andExpect(status().isForbidden());

        // Invalid JSON specs rejected cleanly with flash error
        mockMvc.perform(post("/admin/catalog/variants")
                        .with(csrf())
                        .cookie(authCookie(admin))
                        .param("productId", String.valueOf(mbp14.getId()))
                        .param("sku", "MBP14-TV2-TEST-2TB")
                        .param("color", "Space Black")
                        .param("storage", "32GB / 2TB")
                        .param("price", "52990000")
                        .param("specsJson", "not-valid-json"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));
        assertThat(variantRepository.findBySkuIgnoreCase("MBP14-TV2-TEST-2TB")).isEmpty();

        // Valid ADMIN variant create + toggle + delete
        mockMvc.perform(post("/admin/catalog/variants")
                        .with(csrf())
                        .cookie(authCookie(admin))
                        .param("productId", String.valueOf(mbp14.getId()))
                        .param("sku", "MBP14-TV2-TEST-2TB")
                        .param("color", "Space Black")
                        .param("storage", "32GB / 2TB")
                        .param("price", "52990000")
                        .param("specsJson", "{\"ram\":\"32GB Unified\",\"ssd\":\"2TB NVMe\"}"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));

        ProductVariant created = variantRepository.findBySkuIgnoreCase("MBP14-TV2-TEST-2TB").orElseThrow();
        assertThat(created.getSpecsMap()).containsEntry("ram", "32GB Unified").containsEntry("ssd", "2TB NVMe");
        assertThat(created.isActive()).isTrue();

        // Toggle variant inactive
        mockMvc.perform(post("/admin/catalog/variants/" + created.getId() + "/toggle")
                        .with(csrf())
                        .cookie(authCookie(admin)))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));
        assertThat(variantRepository.findById(created.getId()).orElseThrow().isActive()).isFalse();

        // Delete variant
        mockMvc.perform(post("/admin/catalog/variants/" + created.getId() + "/delete")
                        .with(csrf())
                        .cookie(authCookie(admin)))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));
        assertThat(variantRepository.findById(created.getId())).isEmpty();
    }

    @Test
    void recentlyViewedCookieTracksMostRecentOrderDeduplicatesAndRendersAcrossPages() throws Exception {
        // 1. View mbp14 -> sets RECENTLY_VIEWED=<mbp14.id>
        MvcResult r1 = mockMvc.perform(get("/products/" + mbp14.getSlug()))
                .andExpect(status().isOk())
                .andExpect(cookie().value(StorefrontUiController.RECENTLY_VIEWED_COOKIE, String.valueOf(mbp14.getId())))
                .andReturn();
        Cookie rv1 = r1.getResponse().getCookie(StorefrontUiController.RECENTLY_VIEWED_COOKIE);
        assertThat(rv1).isNotNull();

        // 2. View iphone16 carrying rv1 -> updates cookie to <iphone16.id>-<mbp14.id> and model shows [mbp14]
        MvcResult r2 = mockMvc.perform(get("/products/" + iphone16.getSlug()).cookie(rv1))
                .andExpect(status().isOk())
                .andExpect(cookie().value(StorefrontUiController.RECENTLY_VIEWED_COOKIE, iphone16.getId() + "-" + mbp14.getId()))
                .andReturn();
        @SuppressWarnings("unchecked")
        List<Product> detailRv = (List<Product>) r2.getModelAndView().getModel().get("recentlyViewedProducts");
        assertThat(detailRv).extracting(Product::getId).containsExactly(mbp14.getId());

        Cookie rv2 = r2.getResponse().getCookie(StorefrontUiController.RECENTLY_VIEWED_COOKIE);
        assertThat(rv2).isNotNull();

        // 3. Home & /products render both products in most-recent-first order
        MvcResult listRes = mockMvc.perform(get("/products").cookie(rv2))
                .andExpect(status().isOk())
                .andReturn();
        @SuppressWarnings("unchecked")
        List<Product> listRv = (List<Product>) listRes.getModelAndView().getModel().get("recentlyViewedProducts");
        assertThat(listRv).extracting(Product::getId).containsExactly(iphone16.getId(), mbp14.getId());

        MvcResult homeRes = mockMvc.perform(get("/").cookie(rv2))
                .andExpect(status().isOk())
                .andReturn();
        @SuppressWarnings("unchecked")
        List<Product> homeRv = (List<Product>) homeRes.getModelAndView().getModel().get("recentlyViewedProducts");
        assertThat(homeRv).extracting(Product::getId).containsExactly(iphone16.getId(), mbp14.getId());
    }

    @Test
    void stockAlertSubscribesWhenOutOfStockAndSendsAsyncEmailOnceOnRestockFromZero() throws Exception {
        BranchInventory inv = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), sonyXm5.getId()).orElseThrow();

        // When still in stock (> 0), subscribing for stock alert is rejected gracefully
        inv.setQuantity(5);
        inv.setReservedQuantity(0);
        inventoryRepository.save(inv);

        mockMvc.perform(post("/products/" + sonyXm5.getSlug() + "/stock-alert")
                        .with(csrf())
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("email", "alert.buyer@example.com"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("error"));

        // Set stock to 0
        inv.setQuantity(0);
        inventoryRepository.save(inv);

        // Missing CSRF -> 403
        mockMvc.perform(post("/products/" + sonyXm5.getSlug() + "/stock-alert")
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("email", "alert.buyer@example.com"))
                .andExpect(status().isForbidden());

        // Valid stock alert subscription succeeds
        mockMvc.perform(post("/products/" + sonyXm5.getSlug() + "/stock-alert")
                        .with(csrf())
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("email", "alert.buyer@example.com"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));

        // Duplicate subscription does not create a second row
        mockMvc.perform(post("/products/" + sonyXm5.getSlug() + "/stock-alert")
                        .with(csrf())
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("email", "alert.buyer@example.com"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));

        List<StockAlert> pending = stockAlertRepository
                .findByProductIdAndStoreIdAndNotifiedFalseOrderByCreatedAtAsc(sonyXm5.getId(), hnStore.getId());
        assertThat(pending).hasSize(1);

        // ADMIN restocks from 0 -> 4 via /admin/inventory/{id}/adjust -> triggers StockRestockedEvent AFTER_COMMIT
        mockMvc.perform(post("/admin/inventory/" + inv.getId() + "/adjust")
                        .with(csrf())
                        .cookie(authCookie(admin))
                        .param("exactQty", "4"))
                .andExpect(status().is3xxRedirection())
                .andExpect(flash().attributeExists("message"));

        // Verify email was recorded and alert marked notified=true
        assertThat(emailService.getRecordedEmails())
                .anySatisfy(mail -> {
                    assertThat(mail.to()).isEqualTo("alert.buyer@example.com");
                    assertThat(mail.subject()).contains(sonyXm5.getName());
                });
        List<StockAlert> afterRestock = stockAlertRepository
                .findByProductIdAndStoreIdOrderByCreatedAtDesc(sonyXm5.getId(), hnStore.getId());
        assertThat(afterRestock).hasSize(1);
        assertThat(afterRestock.get(0).isNotified()).isTrue();
        assertThat(afterRestock.get(0).getNotifiedAt()).isNotNull();

        // Further restock 4 -> 8 must NOT send another email
        int recordedBefore = emailService.getRecordedEmails().size();
        mockMvc.perform(post("/admin/inventory/" + inv.getId() + "/adjust")
                        .with(csrf())
                        .cookie(authCookie(admin))
                        .param("exactQty", "8"))
                .andExpect(status().is3xxRedirection());
        assertThat(emailService.getRecordedEmails()).hasSize(recordedBefore);
    }
}
