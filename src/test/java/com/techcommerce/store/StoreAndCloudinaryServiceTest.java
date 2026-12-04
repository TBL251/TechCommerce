package com.techcommerce.store;

import com.techcommerce.catalog.CloudinaryService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
class StoreAndCloudinaryServiceTest {

    @Autowired
    private StoreService storeService;

    @Autowired
    private CloudinaryService cloudinaryService;

    @Test
    void cloudinaryServiceValidatesExtensionSizeBinaryAndAppliesAutoOptimizationTransform() throws Exception {
        // 1. Rejects invalid extension (.gif / .exe)
        MockMultipartFile badExt = new MockMultipartFile(
                "file", "malware.exe", "application/octet-stream", new byte[]{1, 2, 3}
        );
        assertThatThrownBy(() -> cloudinaryService.uploadImage(badExt, "stores"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("JPG, PNG hoặc WEBP");

        // 2. Rejects oversized file (> 5MB)
        byte[] over5Mb = new byte[5 * 1024 * 1024 + 1024];
        MockMultipartFile tooBig = new MockMultipartFile(
                "file", "huge.jpg", "image/jpeg", over5Mb
        );
        assertThatThrownBy(() -> cloudinaryService.uploadImage(tooBig, "stores"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("5MB");

        // 3. Rejects fake image binary (text content renamed to .png)
        MockMultipartFile fakePng = new MockMultipartFile(
                "file", "fake.png", "image/png", "not-an-actual-image-binary".getBytes()
        );
        assertThatThrownBy(() -> cloudinaryService.uploadImage(fakePng, "stores"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("không phải là hình ảnh hợp lệ");

        // 4. Accepts valid real PNG binary and returns f_auto,q_auto URL
        BufferedImage img = new BufferedImage(16, 16, BufferedImage.TYPE_INT_RGB);
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        ImageIO.write(img, "png", baos);
        MockMultipartFile validPng = new MockMultipartFile(
                "file", "branch.png", "image/png", baos.toByteArray()
        );

        CloudinaryService.UploadResult res = cloudinaryService.uploadImage(validPng, "stores");
        assertThat(res.url()).contains("f_auto,q_auto");
        assertThat(res.publicId()).startsWith("stores/");
    }

    @Test
    void storeServiceCrudAndEvictsActiveStoresCacheOnCreateUpdateToggle() {
        List<Store> before = storeService.findActiveStores();
        int initialActive = before.size();

        Store created = storeService.createStore(
                "HP-01",
                "TechCommerce Hải Phòng",
                "15 Lạch Tray, Ngô Quyền",
                "Hải Phòng",
                "02253888999",
                "08:00 - 21:30",
                null
        );
        assertThat(created.getId()).isNotNull();
        assertThat(storeService.findActiveStores()).hasSize(initialActive + 1);

        // Update store details
        Store updated = storeService.updateStore(
                created.getId(),
                "TechCommerce Hải Phòng Flagship",
                "15 Lạch Tray, Quận Ngô Quyền",
                "Hải Phòng",
                "02253888000",
                "08:30 - 22:00",
                true,
                null
        );
        assertThat(updated.getName()).isEqualTo("TechCommerce Hải Phòng Flagship");

        // Toggle active -> false evicts cache and hides from activeStores
        Store toggled = storeService.toggleActive(created.getId());
        assertThat(toggled.isActive()).isFalse();
        assertThat(storeService.findActiveStores()).hasSize(initialActive);
    }
}
