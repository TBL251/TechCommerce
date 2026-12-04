package com.techcommerce.catalog;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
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
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.cookie;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.view;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class Tv2StorefrontAndAdminControllersTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DemoDataSeeder demoDataSeeder;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private StoreRepository storeRepository;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private JwtService jwtService;

    private Cookie adminCookie;
    private Cookie staffHnCookie;
    private Store hnStore;
    private Store hcmStore;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        User admin = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        User staffHn = userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store").orElseThrow();
        adminCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(admin));
        staffHnCookie = new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(staffHn));
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        hcmStore = storeRepository.findByCode("HCM-01").orElseThrow();
    }

    @Test
    void storefrontSearchSuggestDetailWishlistAjaxAndVoucherPreviewWork() throws Exception {
        // 1. Homepage loads featured products
        mockMvc.perform(get("/"))
                .andExpect(status().isOk())
                .andExpect(model().attributeExists("featuredProducts", "productStockMap"));

        // 2. Unaccented Vietnamese search on /products and JSON autocomplete on /api/products/suggest
        mockMvc.perform(get("/products").param("q", "dien thoai"))
                .andExpect(status().isOk())
                .andExpect(view().name("catalog/list"))
                .andExpect(model().attributeExists("products", "categories", "brands"));

        mockMvc.perform(get("/api/products/suggest").param("q", "dien thoai"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].slug").value("iphone-16-pro-max-256gb"));

        // 3. Product detail sets RECENTLY_VIEWED cookie and provides branchStockMap
        Product iphone = productRepository.findBySlug("iphone-16-pro-max-256gb").orElseThrow();
        mockMvc.perform(get("/products/" + iphone.getSlug())
                        .cookie(new Cookie("SELECTED_STORE_ID", String.valueOf(hnStore.getId()))))
                .andExpect(status().isOk())
                .andExpect(view().name("catalog/detail"))
                .andExpect(model().attributeExists("product", "selectedVariant", "branchStockMap", "specsMap"))
                .andExpect(cookie().exists(StorefrontProductController.RECENTLY_VIEWED_COOKIE));

        // 4. AJAX wishlist toggle returns JSON
        mockMvc.perform(post("/api/wishlist/toggle")
                        .with(csrf())
                        .header("X-Requested-With", "XMLHttpRequest")
                        .param("productId", String.valueOf(iphone.getId())))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.saved").value(true));

        // 5. Voucher preview API
        mockMvc.perform(get("/api/vouchers/preview")
                        .param("code", "TECH500K")
                        .param("subtotal", "20000000"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.valid").value(true))
                .andExpect(jsonPath("$.discountAmount").value(500000));
    }

    @Test
    void adminAndStaffRbacEnforcedAcrossStoresCatalogVouchersAndInventory() throws Exception {
        // ADMIN can access /admin/stores, /admin/catalog, /admin/vouchers, /admin/inventory
        mockMvc.perform(get("/admin/stores").cookie(adminCookie)).andExpect(status().isOk());
        mockMvc.perform(get("/admin/catalog").cookie(adminCookie)).andExpect(status().isOk());
        mockMvc.perform(get("/admin/vouchers").cookie(adminCookie)).andExpect(status().isOk());
        mockMvc.perform(get("/admin/inventory").cookie(adminCookie)).andExpect(status().isOk());

        // STAFF cannot access /admin/stores, /admin/catalog, /admin/vouchers (403 Forbidden)
        mockMvc.perform(get("/admin/stores").cookie(staffHnCookie)).andExpect(status().isForbidden());
        mockMvc.perform(get("/admin/catalog").cookie(staffHnCookie)).andExpect(status().isForbidden());
        mockMvc.perform(get("/admin/vouchers").cookie(staffHnCookie)).andExpect(status().isForbidden());

        // STAFF can view /admin/inventory and update own branch (HN-01), but gets 403 on other branch (HCM-01)
        mockMvc.perform(get("/admin/inventory").cookie(staffHnCookie)).andExpect(status().isOk());

        Product mbp = productRepository.findBySlug("macbook-pro-14-m3-pro").orElseThrow();
        Long variantId = mbp.getDefaultVariant().getId();

        mockMvc.perform(post("/admin/inventory/update")
                        .with(csrf())
                        .cookie(staffHnCookie)
                        .param("storeId", String.valueOf(hnStore.getId()))
                        .param("variantId", String.valueOf(variantId))
                        .param("quantity", "11"))
                .andExpect(status().is3xxRedirection());

        mockMvc.perform(post("/admin/inventory/update")
                        .with(csrf())
                        .cookie(staffHnCookie)
                        .param("storeId", String.valueOf(hcmStore.getId()))
                        .param("variantId", String.valueOf(variantId))
                        .param("quantity", "99"))
                .andExpect(status().isForbidden());
    }
}
