package com.techcommerce.common;

import com.techcommerce.commerce.BranchInventoryRepository;
import com.techcommerce.commerce.ProductRepository;
import com.techcommerce.commerce.ProductVariantRepository;
import com.techcommerce.commerce.ShopOrderRepository;
import com.techcommerce.commerce.VoucherRepository;
import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.StoreRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrlPattern;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.view;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class UiRoutesControllerTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private ProductRepository productRepository;
    @Autowired private ProductVariantRepository variantRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private VoucherRepository voucherRepository;
    @Autowired private StoreRepository storeRepository;

    @BeforeEach
    void seedDemo() {
        demoDataSeeder.seedIfEmpty();
    }

    @Test
    void publicStorefrontUiRoutesAndLiveSuggestApiWorkWithSeededDbData() throws Exception {
        mockMvc.perform(get("/products").param("q", "MacBook"))
                .andExpect(status().isOk())
                .andExpect(view().name("product/list"))
                .andExpect(model().attributeExists("products", "categories", "brands", "stockByProduct"));

        mockMvc.perform(get("/api/products/suggest").param("q", "MacBook"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].name").exists())
                .andExpect(jsonPath("$[0].url").exists());

        mockMvc.perform(get("/products/macbook-pro-14-m4"))
                .andExpect(status().isOk())
                .andExpect(view().name("product/detail"))
                .andExpect(model().attributeExists("product", "branchStocks", "questions"));

        mockMvc.perform(get("/compare")).andExpect(status().isOk()).andExpect(view().name("product/compare-wishlist"));
        mockMvc.perform(get("/wishlist")).andExpect(status().isOk()).andExpect(view().name("product/compare-wishlist"));
        mockMvc.perform(get("/cart")).andExpect(status().isOk()).andExpect(view().name("cart/index"));
    }

    @Test
    void anonymousCheckoutAndOrdersRedirectToLogin() throws Exception {
        mockMvc.perform(get("/checkout")).andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/auth/login"));
        mockMvc.perform(get("/orders")).andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/auth/login"));
        mockMvc.perform(get("/order/success")).andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    @WithMockUser(username = "customer@techcommerce.store", roles = "CUSTOMER")
    void authenticatedCustomerCanAddToCartApplyVoucherAndPlaceRealOrderInDb() throws Exception {
        var mbp = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();
        long ordersBefore = orderRepository.count();
        MockHttpSession session = new MockHttpSession();

        mockMvc.perform(post("/cart/add").with(csrf()).session(session)
                        .param("productId", String.valueOf(mbp.getId()))
                        .param("variantId", String.valueOf(variantRepository
                                .findByProductIdAndActiveTrueOrderByPriceAscIdAsc(mbp.getId()).get(0).getId()))
                        .param("quantity", "1"))
                .andExpect(status().is3xxRedirection());

        mockMvc.perform(post("/cart/voucher").with(csrf()).session(session)
                        .param("code", "TECH500K"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/cart"));

        var chkRes = mockMvc.perform(get("/checkout").session(session))
                .andExpect(status().isOk())
                .andReturn();
        String checkoutToken = String.valueOf(chkRes.getModelAndView().getModel().get("checkoutToken"));

        mockMvc.perform(post("/checkout").with(csrf()).session(session)
                        .param("customerName", "Nguyễn Văn Test")
                        .param("customerPhone", "0909888777")
                        .param("fulfillmentType", "PICKUP")
                        .param("paymentMethod", "VNPAY")
                        .param("checkoutToken", checkoutToken))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrlPattern("/order/success?orderCode=TC-*"));

        assertThat(orderRepository.count()).isEqualTo(ordersBefore + 1);
    }

    @Test
    @WithMockUser(username = "staff.hn@techcommerce.store", roles = "STAFF")
    void staffAccessesBranchOpsAndAdjustsInventoryButIsForbiddenFromAdminOnlyRoutes() throws Exception {
        var hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        var firstInv = inventoryRepository.findByStoreIdOrderByProductIdAsc(hnStore.getId()).get(0);
        int qtyBefore = firstInv.getQuantity();

        mockMvc.perform(get("/admin/inventory")).andExpect(status().isOk()).andExpect(view().name("admin/inventory/list"));
        mockMvc.perform(post("/admin/inventory/" + firstInv.getId() + "/adjust").with(csrf()).param("delta", "2"))
                .andExpect(status().is3xxRedirection());
        assertThat(inventoryRepository.findById(firstInv.getId()).orElseThrow().getQuantity()).isEqualTo(qtyBefore + 2);

        mockMvc.perform(get("/admin/orders")).andExpect(status().isOk()).andExpect(view().name("admin/orders/list"));
        mockMvc.perform(get("/admin/returns")).andExpect(status().isOk()).andExpect(view().name("admin/returns/list"));
        mockMvc.perform(get("/admin/chat")).andExpect(status().isOk()).andExpect(view().name("admin/support/chat"));

        mockMvc.perform(get("/admin/stores")).andExpect(status().isForbidden());
        mockMvc.perform(get("/admin/catalog")).andExpect(status().isForbidden());
        mockMvc.perform(get("/admin/vouchers")).andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(username = "admin@techcommerce.store", roles = "ADMIN")
    void adminAccessesAllManagementViewsCreatesVoucherAndExportsRealCsv() throws Exception {
        mockMvc.perform(get("/admin/stores")).andExpect(status().isOk()).andExpect(model().attributeExists("stores"));
        mockMvc.perform(get("/admin/catalog")).andExpect(status().isOk()).andExpect(model().attributeExists("products", "categories", "brands"));
        mockMvc.perform(get("/admin/vouchers")).andExpect(status().isOk()).andExpect(model().attributeExists("vouchers"));

        mockMvc.perform(post("/admin/vouchers").with(csrf())
                        .param("code", "TESTNEW250")
                        .param("discountType", "FIXED")
                        .param("discountValue", "250000")
                        .param("minOrderAmount", "1000000")
                        .param("usageLimit", "50"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/vouchers"));
        assertThat(voucherRepository.findByCodeIgnoreCase("TESTNEW250")).isPresent();

        mockMvc.perform(get("/admin/dashboard/export.csv"))
                .andExpect(status().isOk())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("OrderCode,Store,Customer")));
    }

    @Test
    void allNewJspViewsExistAndUseJakartaCore() throws Exception {
        List<String> expectedViews = List.of(
                "product/list.jsp", "product/detail.jsp", "product/compare-wishlist.jsp",
                "cart/index.jsp", "order/checkout.jsp", "order/success.jsp", "order/list.jsp",
                "admin/stores/list.jsp", "admin/catalog/list.jsp", "admin/inventory/list.jsp",
                "admin/vouchers/list.jsp", "admin/orders/list.jsp", "admin/returns/list.jsp",
                "admin/support/chat.jsp"
        );
        for (String rel : expectedViews) {
            Path p = Path.of("src/main/webapp/WEB-INF/jsp/" + rel);
            assertThat(Files.exists(p)).as("JSP exists: %s", rel).isTrue();
            assertThat(Files.readString(p)).contains("jakarta.tags.core");
        }
    }

    @Test
    @SuppressWarnings("unchecked")
    void categoryFiltersOnlyRelevantBrandsAndSupportsDetailedFilters() throws Exception {
        // Selecting a category exposes only brands belonging to that category and auto-drops incompatible brands.
        var tabletRes = mockMvc.perform(get("/products")
                        .param("category", "may-tinh-bang")
                        .param("brand", "dell"))
                .andExpect(status().isOk())
                .andExpect(view().name("product/list"))
                .andReturn();
        var tabletModel = tabletRes.getModelAndView().getModel();
        List<com.techcommerce.commerce.Brand> tabletBrands =
                (List<com.techcommerce.commerce.Brand>) tabletModel.get("brands");
        var expectedTablets = productRepository.findAll().stream()
                .filter(p -> p.isActive() && p.getCategory() != null && "may-tinh-bang".equals(p.getCategory().getSlug()))
                .toList();
        var expectedTabletBrandSlugs = expectedTablets.stream()
                .map(p -> p.getBrand().getSlug())
                .distinct()
                .toList();
        assertThat(tabletBrands).extracting(com.techcommerce.commerce.Brand::getSlug)
                .containsExactlyInAnyOrderElementsOf(expectedTabletBrandSlugs)
                .contains("apple", "samsung", "xiaomi")
                .doesNotContain("dell");
        assertThat((int) tabletModel.get("totalProducts")).isEqualTo(expectedTablets.size());
        List<com.techcommerce.commerce.CategoryFilterCatalog.FilterGroup> tabletGroups =
                (List<com.techcommerce.commerce.CategoryFilterCatalog.FilterGroup>) tabletModel.get("filterGroups");
        assertThat(tabletGroups).extracting(com.techcommerce.commerce.CategoryFilterCatalog.FilterGroup::label)
                .containsExactly("Nhu cầu sử dụng", "Hệ điều hành", "Kích thước màn hình", "RAM", "Bộ nhớ trong", "Tần số quét & Tấm nền", "Tính năng đặc biệt");

        // Phone has the full 8-group filter set
        var phoneRes = mockMvc.perform(get("/products")
                        .param("category", "dien-thoai")
                        .param("spec", "os:android", "refresh:120"))
                .andExpect(status().isOk())
                .andReturn();
        List<com.techcommerce.commerce.CategoryFilterCatalog.FilterGroup> phoneGroups =
                (List<com.techcommerce.commerce.CategoryFilterCatalog.FilterGroup>) phoneRes.getModelAndView().getModel().get("filterGroups");
        assertThat(phoneGroups).extracting(com.techcommerce.commerce.CategoryFilterCatalog.FilterGroup::label)
                .containsExactly("Nhu cầu sử dụng", "Hệ điều hành", "Kích thước màn hình", "RAM", "Bộ nhớ trong", "Tần số quét", "Chipset", "Tính năng đặc biệt");
        List<com.techcommerce.commerce.Product> android120 =
                (List<com.techcommerce.commerce.Product>) phoneRes.getModelAndView().getModel().get("products");
        assertThat(android120).extracting(com.techcommerce.commerce.Product::getSlug)
                .containsExactlyInAnyOrder("samsung-galaxy-s24-ultra", "xiaomi-14-ultra-5g");

        // OR within same group (cpu:m4 OR cpu:m3 OR cpu:i7) AND across different groups (screen:13-14)
        var laptopRes = mockMvc.perform(get("/products")
                        .param("category", "laptop")
                        .param("spec", "cpu:m4", "cpu:m3", "cpu:i7", "screen:13-14"))
                .andExpect(status().isOk())
                .andReturn();
        List<com.techcommerce.commerce.Product> laptopProducts =
                (List<com.techcommerce.commerce.Product>) laptopRes.getModelAndView().getModel().get("products");
        assertThat(laptopProducts).extracting(com.techcommerce.commerce.Product::getSlug)
                .contains("macbook-pro-14-m4", "macbook-air-13-m3", "thinkpad-x1-carbon-g11")
                .doesNotContain("macbook-air-15-m3", "dell-xps-13-9340");

        // Category-specific price bucket (Laptop > 35M)
        var lapPriceRes = mockMvc.perform(get("/products")
                        .param("category", "laptop")
                        .param("priceRange", "lap_over35"))
                .andExpect(status().isOk())
                .andReturn();
        List<com.techcommerce.commerce.Product> expensiveLaptops =
                (List<com.techcommerce.commerce.Product>) lapPriceRes.getModelAndView().getModel().get("products");
        assertThat(expensiveLaptops).isNotEmpty().allMatch(p -> p.getPrice() > 35_000_000L);

        // Multi-brand + custom price + onSale + discount_desc sort
        var filteredRes = mockMvc.perform(get("/products")
                        .param("category", "gaming-console")
                        .param("brand", "sony", "nintendo")
                        .param("minPrice", "7000000")
                        .param("maxPrice", "15000000")
                        .param("onSale", "true")
                        .param("sort", "discount_desc"))
                .andExpect(status().isOk())
                .andReturn();
        List<com.techcommerce.commerce.Product> gamingProducts =
                (List<com.techcommerce.commerce.Product>) filteredRes.getModelAndView().getModel().get("products");
        assertThat(gamingProducts).hasSize(2);
        assertThat(gamingProducts).extracting(p -> p.getBrand().getSlug())
                .containsExactlyInAnyOrder("sony", "nintendo");

        // Structured spec filter within gaming-console
        var specRes = mockMvc.perform(get("/products")
                        .param("category", "gaming-console")
                        .param("spec", "display:oled"))
                .andExpect(status().isOk())
                .andReturn();
        List<com.techcommerce.commerce.Product> oledGaming =
                (List<com.techcommerce.commerce.Product>) specRes.getModelAndView().getModel().get("products");
        assertThat(oledGaming).extracting(com.techcommerce.commerce.Product::getSlug)
                .containsExactlyInAnyOrder("nintendo-switch-oled", "steam-deck-oled-512gb");
    }
}
