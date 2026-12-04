package com.techcommerce.catalog;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
class ProductAndCatalogServiceTest {

    @Autowired
    private ProductService productService;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private BrandRepository brandRepository;

    @Test
    void createsCategoryBrandProductAndPreventsHardDeletingTaxonomyWithProducts() {
        Category emptyCat = productService.createCategory("Thiết bị mạng", null, "Router Wi-Fi 7, Mesh");
        assertThat(emptyCat.getSlug()).isEqualTo("thiet-bi-mang");

        // Hard delete succeeds when category has 0 products
        boolean hardDeleted = productService.deleteOrDeactivateCategory(emptyCat.getId());
        assertThat(hardDeleted).isTrue();
        assertThat(categoryRepository.findById(emptyCat.getId())).isEmpty();

        // Create category & brand with a product
        Category cat = productService.createCategory("Máy trạm AI", null, "Workstation chuyên dụng");
        Brand brand = productService.createBrand("Dell Technologies", "dell-tech", null);

        Product product = productService.createProduct(
                cat.getId(),
                brand.getId(),
                "Dell Precision 5690 Workstation Ultra 9",
                null,
                "Máy trạm di động màn hình 4K OLED, RTX 5000 Ada",
                "Chi tiết cấu hình Dell Precision 5690",
                "{\"CPU\":\"Intel Core Ultra 9 185H\",\"RAM\":\"64GB LPDDR5x\"}",
                true,
                null,
                "DELL-P5690-U9",
                "Ultra 9 / 64GB / 2TB",
                "Titan Gray",
                "64GB/2TB",
                new BigDecimal("89900000"),
                new BigDecimal("95000000")
        );

        assertThat(product.getId()).isNotNull();
        assertThat(product.getSlug()).isEqualTo("dell-precision-5690-workstation-ultra-9");
        assertThat(product.getVariants()).hasSize(1);

        // Duplicate SKU must be rejected
        assertThatThrownBy(() -> productService.addVariant(
                product.getId(),
                "DELL-P5690-U9",
                "Duplicate SKU",
                "Gray",
                "64GB",
                new BigDecimal("89900000"),
                null,
                null
        )).isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("SKU đã tồn tại");

        // Deleting category that has products must soft-disable (active=false) instead of hard delete
        boolean catHardDeleted = productService.deleteOrDeactivateCategory(cat.getId());
        assertThat(catHardDeleted).isFalse();
        assertThat(categoryRepository.findById(cat.getId())).get().extracting(Category::isActive).isEqualTo(false);

        // Deleting brand that has products must soft-disable (active=false) instead of hard delete
        boolean brandHardDeleted = productService.deleteOrDeactivateBrand(brand.getId());
        assertThat(brandHardDeleted).isFalse();
        assertThat(brandRepository.findById(brand.getId())).get().extracting(Brand::isActive).isEqualTo(false);
    }

    @Test
    void unaccentedVietnameseSearchAndAutocompleteMatchAccentedProducts() {
        Category cat = productService.createCategory("Điện thoại di động", "dien-thoai-test", null);
        Brand brand = productService.createBrand("Apple VN", "apple-test", null);

        productService.createProduct(
                cat.getId(),
                brand.getId(),
                "Điện thoại iPhone 16 Pro Max 512GB Chính hãng",
                "iphone-16-pro-max-512gb-test",
                "Khung viền Titan, màn hình 6.9 inch",
                "Mô tả chi tiết",
                "{\"CPU\":\"A18 Pro\"}",
                true,
                null,
                "IP16PM-512-TEST",
                "512GB Titan",
                "Titan",
                "512GB",
                new BigDecimal("39990000"),
                null
        );

        // Search without Vietnamese diacritics ("dien thoai") must find "Điện thoại iPhone 16 Pro Max..."
        Page<Product> page = productService.searchActiveProducts("dien thoai", null, null, PageRequest.of(0, 10));
        assertThat(page.getContent())
                .extracting(Product::getSlug)
                .contains("iphone-16-pro-max-512gb-test");

        // Autocomplete suggestions for "dien thoai" or "iphone 16"
        List<Product> suggestions = productService.suggestProducts("dien thoai", 6);
        assertThat(suggestions)
                .extracting(Product::getSlug)
                .contains("iphone-16-pro-max-512gb-test");
    }
}
