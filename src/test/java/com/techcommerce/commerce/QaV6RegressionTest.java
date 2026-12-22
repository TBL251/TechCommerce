package com.techcommerce.commerce;

import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.config.DemoDataSeeder;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.flash;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class QaV6RegressionTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private UserRepository userRepository;
    @Autowired private PasswordEncoder passwordEncoder;
    @Autowired private JwtService jwtService;

    @BeforeEach
    void seed() {
        demoDataSeeder.seedIfEmpty();
    }

    private Cookie authCookie(String email) {
        User u = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        return new Cookie(JwtService.ACCESS_COOKIE_NAME, jwtService.generateAccessToken(u));
    }

    @Test
    void supportRouteIsPublicAndRedirectsToSupportWidget() throws Exception {
        mockMvc.perform(get("/support"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/stores?support=open"));
    }

    @Test
    void forgotPasswordPopulatesEmailInModel() throws Exception {
        mockMvc.perform(post("/auth/forgot-password")
                        .with(csrf())
                        .param("email", "customer@techcommerce.store"))
                .andExpect(status().isOk())
                .andExpect(model().attribute("email", "customer@techcommerce.store"))
                .andExpect(model().attributeExists("message"));
    }

    @Test
    void changePasswordAcceptsValidCurrentPassword() throws Exception {
        User customer = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
        customer.setPasswordHash(passwordEncoder.encode("Password123!"));
        userRepository.saveAndFlush(customer);

        mockMvc.perform(post("/profile/change-password")
                        .cookie(authCookie("customer@techcommerce.store"))
                        .with(csrf())
                        .param("currentPassword", "Password123!")
                        .param("newPassword", "NewPass456!")
                        .param("confirmPassword", "NewPass456!"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/profile"))
                .andExpect(flash().attribute("message", "Đã cập nhật mật khẩu thành công."));
    }

    @Test
    @SuppressWarnings("unchecked")
    void adminOrdersFiltersByStoreCodeWhileStaffStaysScopedToOwnBranch() throws Exception {
        MvcResult adminRes = mockMvc.perform(get("/admin/orders")
                        .cookie(authCookie("admin@techcommerce.store"))
                        .param("storeCode", "HCM-01"))
                .andExpect(status().isOk())
                .andExpect(model().attribute("selectedStoreCode", "HCM-01"))
                .andReturn();
        List<ShopOrder> adminOrders = (List<ShopOrder>) adminRes.getModelAndView().getModel().get("orders");
        assertThat(adminOrders).isNotEmpty().allMatch(o -> "HCM-01".equals(o.getStoreCode()));

        MvcResult staffRes = mockMvc.perform(get("/admin/orders")
                        .cookie(authCookie("staff.hn@techcommerce.store"))
                        .param("storeCode", "HCM-01"))
                .andExpect(status().isOk())
                .andReturn();
        List<ShopOrder> staffOrders = (List<ShopOrder>) staffRes.getModelAndView().getModel().get("orders");
        assertThat(staffOrders).isNotEmpty().allMatch(o -> "HN-01".equals(o.getStoreCode()));
    }

    @Test
    void adminCatalogCategoryAndBrandPostPreserveActiveTab() throws Exception {
        Cookie admin = authCookie("admin@techcommerce.store");
        mockMvc.perform(post("/admin/catalog/categories")
                        .cookie(admin)
                        .with(csrf())
                        .param("name", "QA6-Tab-Category"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/catalog?tab=CATEGORY"));

        mockMvc.perform(post("/admin/catalog/brands")
                        .cookie(admin)
                        .with(csrf())
                        .param("name", "QA6-Tab-Brand"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/catalog?tab=BRAND"));
    }
}
