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
}
