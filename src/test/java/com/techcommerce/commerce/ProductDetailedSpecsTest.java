package com.techcommerce.commerce;

import com.techcommerce.config.DemoDataSeeder;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
class ProductDetailedSpecsTest {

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
}
