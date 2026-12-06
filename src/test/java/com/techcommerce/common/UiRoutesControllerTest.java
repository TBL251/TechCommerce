package com.techcommerce.common;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.view;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class UiRoutesControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void publicStorefrontUiRoutesRenderExpectedViews() throws Exception {
        mockMvc.perform(get("/products").param("q", "macbook"))
                .andExpect(status().isOk())
                .andExpect(view().name("product/list"))
                .andExpect(model().attributeExists("products", "categories", "brands"));

        mockMvc.perform(get("/products/macbook-pro-14-m4"))
                .andExpect(status().isOk())
                .andExpect(view().name("product/detail"))
                .andExpect(model().attributeExists("product", "relatedProducts"));

        mockMvc.perform(get("/compare"))
                .andExpect(status().isOk())
                .andExpect(view().name("product/compare-wishlist"));

        mockMvc.perform(get("/wishlist"))
                .andExpect(status().isOk())
                .andExpect(view().name("product/compare-wishlist"));

        mockMvc.perform(get("/cart"))
                .andExpect(status().isOk())
                .andExpect(view().name("cart/index"));

        mockMvc.perform(get("/order/success"))
                .andExpect(status().isOk())
                .andExpect(view().name("order/success"));
    }

    @Test
    void anonymousCheckoutAndOrdersRedirectToLogin() throws Exception {
        mockMvc.perform(get("/checkout"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/auth/login"));

        mockMvc.perform(get("/orders"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    @WithMockUser(roles = "CUSTOMER")
    void authenticatedCustomerCanViewCheckoutAndOrders() throws Exception {
        mockMvc.perform(get("/checkout"))
                .andExpect(status().isOk())
                .andExpect(view().name("order/checkout"));

        mockMvc.perform(get("/orders"))
                .andExpect(status().isOk())
                .andExpect(view().name("order/list"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    void staffAccessesBranchOpsOnlyAndIsForbiddenFromAdminOnlyRoutes() throws Exception {
        mockMvc.perform(get("/admin/inventory"))
                .andExpect(status().isOk())
                .andExpect(view().name("admin/inventory/list"));

        mockMvc.perform(get("/admin/orders"))
                .andExpect(status().isOk())
                .andExpect(view().name("admin/orders/list"));

        mockMvc.perform(get("/admin/returns"))
                .andExpect(status().isOk())
                .andExpect(view().name("admin/returns/list"));

        mockMvc.perform(get("/admin/chat"))
                .andExpect(status().isOk())
                .andExpect(view().name("admin/support/chat"));

        mockMvc.perform(get("/admin/stores")).andExpect(status().isForbidden());
        mockMvc.perform(get("/admin/catalog")).andExpect(status().isForbidden());
        mockMvc.perform(get("/admin/vouchers")).andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    void adminAccessesAllManagementViews() throws Exception {
        mockMvc.perform(get("/admin/stores"))
                .andExpect(status().isOk())
                .andExpect(view().name("admin/stores/list"))
                .andExpect(model().attributeExists("stores"));

        mockMvc.perform(get("/admin/catalog"))
                .andExpect(status().isOk())
                .andExpect(view().name("admin/catalog/list"));

        mockMvc.perform(get("/admin/vouchers"))
                .andExpect(status().isOk())
                .andExpect(view().name("admin/vouchers/list"));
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
