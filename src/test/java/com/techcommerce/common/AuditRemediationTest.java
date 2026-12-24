package com.techcommerce.common;

import com.techcommerce.store.Store;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.nio.file.Files;
import java.nio.file.Path;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.lessThanOrEqualTo;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.flash;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AuditRemediationTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void bug004_storeRegionKeysMapAllEightBranchesAccurately() {
        assertThat(storeWith("HN-01", "Hà Nội").getRegionKey()).isEqualTo("NORTH");
        assertThat(storeWith("HP-01", "Hải Phòng").getRegionKey()).isEqualTo("NORTH");
        assertThat(storeWith("DN-01", "Đà Nẵng").getRegionKey()).isEqualTo("CENTRAL");
        assertThat(storeWith("HUE-01", "Thừa Thiên Huế").getRegionKey()).isEqualTo("CENTRAL");
        assertThat(storeWith("NT-01", "Khánh Hòa").getRegionKey()).isEqualTo("CENTRAL");
        assertThat(storeWith("HCM-01", "TP.HCM").getRegionKey()).isEqualTo("SOUTH");
        assertThat(storeWith("BD-01", "Bình Dương").getRegionKey()).isEqualTo("SOUTH");
        assertThat(storeWith("CT-01", "Cần Thơ").getRegionKey()).isEqualTo("SOUTH");
    }

    @Test
    void bug003_and_bug022_cspAllowsCloudflareInsightsAndSeoEndpointsWork() throws Exception {
        mockMvc.perform(get("/"))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Security-Policy", containsString("https://static.cloudflareinsights.com")))
                .andExpect(header().string("Content-Security-Policy", containsString("script-src 'self' https://cdn.jsdelivr.net https://static.cloudflareinsights.com")))
                .andExpect(header().string("Content-Security-Policy", org.hamcrest.Matchers.not(containsString("'unsafe-eval'"))))
                .andExpect(header().doesNotExist("Content-Security-Policy-Report-Only"))
                .andExpect(header().string("Content-Language", containsString("vi")));

        mockMvc.perform(get("/sitemap.xml"))
                .andExpect(status().isOk())
                .andExpect(content().contentTypeCompatibleWith("application/xml"))
                .andExpect(content().string(containsString("<urlset")))
                .andExpect(content().string(containsString("/products")));

        mockMvc.perform(get("/robots.txt"))
                .andExpect(status().isOk())
                .andExpect(content().string(containsString("Sitemap:")));
    }

    @Test
    void bug012_emptyVoucherSubmissionReturnsValidationError() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mockMvc.perform(post("/cart/voucher").with(csrf()).session(session).param("code", ""))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/cart"))
                .andExpect(flash().attributeExists("error"));
    }

    @Test
    @WithMockUser(username = "staff.hn@techcommerce.store", roles = {"STAFF"})
    void bug013_and_bug027_accountAndStaffAliasesRedirectCleanly() throws Exception {
        mockMvc.perform(get("/account"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/profile"));

        mockMvc.perform(get("/staff"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/admin/dashboard"));
    }

    @Test
    void tc009_catalogPaginationLimitsItemsPerPage() throws Exception {
        mockMvc.perform(get("/products").param("page", "1"))
                .andExpect(status().isOk())
                .andExpect(model().attribute("currentPage", 1))
                .andExpect(model().attribute("products", hasSize(lessThanOrEqualTo(12))));
    }

    @Test
    void bug023_prodConfigEnablesSecureAndSameSiteOnSessionCookie() throws Exception {
        String prodYaml = Files.readString(Path.of("src/main/resources/application-prod.yml"));
        assertThat(prodYaml).contains("secure: true");
        assertThat(prodYaml).contains("same-site: lax");
    }

    private static Store storeWith(String code, String city) {
        Store s = new Store();
        s.setCode(code);
        s.setCity(city);
        return s;
    }
}
