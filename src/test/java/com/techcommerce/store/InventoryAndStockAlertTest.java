package com.techcommerce.store;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.catalog.Brand;
import com.techcommerce.catalog.Category;
import com.techcommerce.catalog.Product;
import com.techcommerce.catalog.ProductService;
import com.techcommerce.catalog.ProductVariant;
import com.techcommerce.common.mail.EmailService;
import com.techcommerce.config.DemoDataSeeder;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
class InventoryAndStockAlertTest {

    @Autowired
    private DemoDataSeeder demoDataSeeder;

    @Autowired
    private StoreRepository storeRepository;

    @Autowired
    private ProductService productService;

    @Autowired
    private InventoryService inventoryService;

    @Autowired
    private StockAlertService stockAlertService;

    @Autowired
    private StockAlertRepository stockAlertRepository;

    @Autowired
    private EmailService emailService;

    private Store hnStore;
    private Store hcmStore;
    private ProductVariant testVariant;

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        emailService.clearRecordedEmails();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        hcmStore = storeRepository.findByCode("HCM-01").orElseThrow();

        Category cat = productService.createCategory("Linh kiện Test", "linh-kien-inv-test", null);
        Brand brand = productService.createBrand("NVIDIA Test", "nvidia-inv-test", null);
        Product product = productService.createProduct(
                cat.getId(), brand.getId(),
                "GeForce RTX 4090 Founders Edition",
                "rtx-4090-fe-test",
                "Card đồ họa 24GB GDDR6X",
                null, "{}", true, null,
                "RTX4090-FE-TEST", "24GB GDDR6X", "Black", "24GB",
                new BigDecimal("55000000"), null
        );
        testVariant = product.getDefaultVariant();
    }

    @Test
    void staffCanOnlyUpdateAssignedBranchWhileAdminCanUpdateAnyBranch() {
        UserPrincipal staffHn = new UserPrincipal(
                101L, "staff.hn@techcommerce.store", "Staff HN", "STAFF", hnStore.getId()
        );
        UserPrincipal admin = new UserPrincipal(
                1L, "admin@techcommerce.store", "Admin", "ADMIN", null
        );

        // STAFF HN updates HN-01 -> allowed
        StoreInventory updatedHn = inventoryService.updateStock(staffHn, hnStore.getId(), testVariant.getId(), 7);
        assertThat(updatedHn.getQuantity()).isEqualTo(7);

        // STAFF HN tries to update HCM-01 -> must throw AccessDeniedException (403)
        assertThatThrownBy(() -> inventoryService.updateStock(staffHn, hcmStore.getId(), testVariant.getId(), 5))
                .isInstanceOf(AccessDeniedException.class);

        // ADMIN updates HCM-01 -> allowed
        StoreInventory updatedHcm = inventoryService.updateStock(admin, hcmStore.getId(), testVariant.getId(), 12);
        assertThat(updatedHcm.getQuantity()).isEqualTo(12);
    }

    @Test
    void restockingFromZeroToPositivePublishesEventAndSendsAlertEmailExactlyOnce() {
        UserPrincipal admin = new UserPrincipal(
                1L, "admin@techcommerce.store", "Admin", "ADMIN", null
        );

        // Initialize stock at 0
        inventoryService.updateStock(admin, hnStore.getId(), testVariant.getId(), 0);

        // Customer subscribes to stock alert at HN-01
        StockAlert alert = stockAlertService.registerAlert("buyer@techcommerce.store", hnStore.getId(), testVariant.getId());
        assertThat(alert.getNotifiedAt()).isNull();

        // Update stock from 0 -> 4 -> triggers StockRestockedEvent and sends email
        inventoryService.updateStock(admin, hnStore.getId(), testVariant.getId(), 4);

        assertThat(emailService.getRecordedEmails())
                .hasSize(1)
                .first()
                .satisfies(mail -> {
                    assertThat(mail.to()).isEqualTo("buyer@techcommerce.store");
                    assertThat(mail.subject()).contains("đã có hàng trở lại");
                });

        StockAlert reloaded = stockAlertRepository.findById(alert.getId()).orElseThrow();
        assertThat(reloaded.getNotifiedAt()).isNotNull();

        // Updating stock again (4 -> 8, or 8 -> 0 -> 3) must NOT re-notify already notified alert
        emailService.clearRecordedEmails();
        inventoryService.updateStock(admin, hnStore.getId(), testVariant.getId(), 0);
        inventoryService.updateStock(admin, hnStore.getId(), testVariant.getId(), 3);
        assertThat(emailService.getRecordedEmails()).isEmpty();
    }
}
