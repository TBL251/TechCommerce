package com.techcommerce.commerce;

import com.techcommerce.config.DemoDataSeeder;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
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
class ProductDetailedSpecsTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private DemoDataSeeder demoDataSeeder;

    @Autowired
    private CommerceService commerceService;

    @Test
    void allSeededProductsHaveDetailedSpecs() {
        demoDataSeeder.seedIfEmpty();
        List<Product> products = productRepository.findAllByOrderByIdAsc();
        assertThat(products).hasSizeGreaterThanOrEqualTo(36);
        for (Product product : products) {
            assertThat(product.getDetailedSpecs())
                    .as("Expected detailed specs for product slug=%s", product.getSlug())
                    .isNotEmpty();
            assertThat(product.getDetailedSpecCount())
                    .as("Expected at least 5 spec items for product slug=%s", product.getSlug())
                    .isGreaterThanOrEqualTo(5);
        }
    }

    @Test
    void productHandlesEmptyOrInvalidSpecsJsonGracefully() {
        Product p = new Product();
        p.setSpecsJson("");
        assertThat(p.getDetailedSpecs()).isEmpty();
        assertThat(p.getDetailedSpecCount()).isZero();

        p.setSpecsJson("{invalid");
        assertThat(p.getDetailedSpecs()).isEmpty();
    }

    @Test
    void adminCanUpdateAndValidateProductSpecsJson() {
        demoDataSeeder.seedIfEmpty();
        Product product = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();
        String original = product.getSpecsJson();
        try {
            String valid = "[{\"group\":\"Kiểm thử\",\"items\":[{\"label\":\"Cổng\",\"value\":\"3x Thunderbolt 4\"}]}]";
            Product updated = commerceService.updateProductSpecs(product.getId(), valid);
            assertThat(updated.getDetailedSpecs()).hasSize(1);
            assertThat(updated.getDetailedSpecs().get(0).group()).isEqualTo("Kiểm thử");

            Product cleared = commerceService.updateProductSpecs(product.getId(), "  ");
            assertThat(cleared.getSpecsJson()).isEqualTo("[]");
            assertThat(cleared.getDetailedSpecs()).isEmpty();

            assertThatThrownBy(() -> commerceService.updateProductSpecs(product.getId(), "{\"not\":\"array\"}"))
                    .isInstanceOf(IllegalArgumentException.class);
            assertThatThrownBy(() -> commerceService.updateProductSpecs(product.getId(), "[{\"group\":\"\",\"items\":[{\"label\":\"A\",\"value\":\"B\"}]}]"))
                    .isInstanceOf(IllegalArgumentException.class);
            assertThatThrownBy(() -> commerceService.updateProductSpecs(product.getId(), "[{\"group\":\"G\",\"items\":[{\"label\":\"A\",\"value\":\"\"}]}]"))
                    .isInstanceOf(IllegalArgumentException.class);
        } finally {
            commerceService.updateProductSpecs(product.getId(), original);
        }
    }

    @Test
    void productDetailJspContainsDetailedSpecsModalAndTrigger() throws Exception {
        String jsp = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/product/detail.jsp"));
        assertThat(jsp)
                .contains("id=\"open-specs-modal-btn\"")
                .contains("Xem cấu hình chi tiết")
                .contains("id=\"specs-detail-modal\"")
                .contains("role=\"dialog\"")
                .contains("product.detailedSpecs");

        String adminJsp = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/admin/catalog/list.jsp"));
        assertThat(adminJsp)
                .contains("id=\"admin-create-product-modal\"")
                .contains("id=\"create-specs-json-hidden\"")
                .contains("id=\"admin-product-specs-modal\"")
                .contains("js-edit-product-specs");

        String pagesJs = Files.readString(Path.of("src/main/webapp/assets/js/tc-pages.js"));
        assertThat(pagesJs).contains("tcOpenProductSpecsModal");
    }

    @Test
    void compareEnforcesSameCategoryShowsDetailedSpecsAndKeepsActiveTabOnDelete() throws Exception {
        demoDataSeeder.seedIfEmpty();
        Product macbookPro = productRepository.findBySlug("macbook-pro-14-m4").orElseThrow();
        Product macbookAir = productRepository.findBySlug("macbook-air-13-m3").orElseThrow();
        Product iphone = productRepository.findBySlug("iphone-16-pro-256").orElseThrow();

        MockHttpSession session = new MockHttpSession();
        // Adding first laptop succeeds; adding a phone (different category) is rejected; adding second laptop succeeds
        assertThat(commerceService.toggleCompare(session, macbookPro.getId()))
                .isEqualTo(CommerceService.ToggleResult.ADDED);
        assertThat(commerceService.toggleCompare(session, iphone.getId()))
                .isEqualTo(CommerceService.ToggleResult.CATEGORY_MISMATCH);
        assertThat(commerceService.toggleCompare(session, macbookAir.getId()))
                .isEqualTo(CommerceService.ToggleResult.ADDED);

        List<Product> compared = commerceService.getCompareProducts(session);
        assertThat(compared).extracting(Product::getId).containsExactly(macbookPro.getId(), macbookAir.getId());

        // Same-category candidates only include laptops and exclude already-compared items
        List<Product> candidates = commerceService.listSameCategoryCompareCandidates(compared);
        assertThat(candidates).isNotEmpty();
        assertThat(candidates).allMatch(p -> p.getCategory().getId().equals(macbookPro.getCategory().getId()));
        assertThat(candidates).extracting(Product::getId).doesNotContain(macbookPro.getId(), macbookAir.getId(), iphone.getId());

        // Detailed spec groups match product.getDetailedSpecs()
        List<CommerceService.CompareSpecGroup> specGroups = commerceService.buildCompareSpecGroups(compared);
        assertThat(specGroups).isNotEmpty();
        int totalRows = specGroups.stream().mapToInt(g -> g.rows().size()).sum();
        assertThat(totalRows).isGreaterThanOrEqualTo(macbookPro.getDetailedSpecCount());

        // GET /compare exposes detailed spec groups and same-category candidates
        mockMvc.perform(get("/compare").session(session))
                .andExpect(status().isOk())
                .andExpect(model().attribute("activeTab", "COMPARE"))
                .andExpect(model().attributeExists("compareCategory", "sameCategoryCompareCandidates", "compareSpecGroups"));

        // Deleting a compared item while Referer is /wishlist must stay on /compare (not jump to /wishlist)
        mockMvc.perform(post("/compare/toggle").with(csrf()).session(session)
                        .header("Referer", "https://techcommerce.store/wishlist")
                        .param("productId", String.valueOf(macbookAir.getId())))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/compare"));

        // Attempting to add a different-category product via HTTP sets an error flash
        mockMvc.perform(post("/compare/toggle").with(csrf()).session(session)
                        .header("Referer", "https://techcommerce.store/products")
                        .param("productId", String.valueOf(iphone.getId())))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/products"))
                .andExpect(flash().attributeExists("error"));

        // Deleting a wishlist item while Referer is /compare must stay on /wishlist (not jump to /compare)
        commerceService.toggleWishlist(session, null, iphone.getId());
        mockMvc.perform(post("/wishlist/toggle").with(csrf()).session(session)
                        .header("Referer", "https://techcommerce.store/compare")
                        .param("productId", String.valueOf(iphone.getId())))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/wishlist"));

        // returnTab=ALL preserves the combined tab
        mockMvc.perform(post("/compare/toggle").with(csrf()).session(session)
                        .param("productId", String.valueOf(macbookPro.getId()))
                        .param("returnTab", "ALL"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/compare?tab=ALL"));

        // AJAX checkbox toggle returns JSON state and enforces first product's category as standard
        MockHttpSession ajaxSession = new MockHttpSession();
        mockMvc.perform(post("/compare/toggle").with(csrf()).session(ajaxSession)
                        .header("X-Requested-With", "XMLHttpRequest")
                        .param("productId", String.valueOf(macbookPro.getId())))
                .andExpect(status().isOk())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath("$.result").value("ADDED"))
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath("$.categoryId").value(macbookPro.getCategory().getId()))
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath("$.items.length()").value(1));

        mockMvc.perform(post("/compare/toggle").with(csrf()).session(ajaxSession)
                        .header("X-Requested-With", "XMLHttpRequest")
                        .param("productId", String.valueOf(iphone.getId())))
                .andExpect(status().isOk())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath("$.result").value("CATEGORY_MISMATCH"))
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath("$.items.length()").value(1));
    }
}
