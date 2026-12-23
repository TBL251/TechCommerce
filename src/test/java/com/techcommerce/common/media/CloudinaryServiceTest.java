package com.techcommerce.common.media;

import com.cloudinary.Cloudinary;
import com.cloudinary.Uploader;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class CloudinaryServiceTest {

    private static byte[] validPngBytes() throws IOException {
        BufferedImage img = new BufferedImage(4, 4, BufferedImage.TYPE_INT_RGB);
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        ImageIO.write(img, "png", baos);
        return baos.toByteArray();
    }

    private static byte[] validJpegBytes() throws IOException {
        BufferedImage img = new BufferedImage(4, 4, BufferedImage.TYPE_INT_RGB);
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        ImageIO.write(img, "jpg", baos);
        return baos.toByteArray();
    }

    private static byte[] validWebpHeaderBytes() {
        byte[] header = new byte[24];
        System.arraycopy("RIFF".getBytes(StandardCharsets.US_ASCII), 0, header, 0, 4);
        System.arraycopy("WEBP".getBytes(StandardCharsets.US_ASCII), 0, header, 8, 4);
        System.arraycopy("VP8 ".getBytes(StandardCharsets.US_ASCII), 0, header, 12, 4);
        return header;
    }

    @Test
    void uploadsValidPngJpegAndWebpWithAutoTransformAndDeletesByPublicId() throws Exception {
        Cloudinary cloudinary = mock(Cloudinary.class);
        Uploader uploader = mock(Uploader.class);
        when(cloudinary.uploader()).thenReturn(uploader);
        when(uploader.upload(any(byte[].class), anyMap())).thenReturn(Map.of(
                "secure_url", "https://res.cloudinary.com/demo/image/upload/v1700000/techcommerce/stores/hn01.png",
                "public_id", "techcommerce/stores/hn01"
        ));
        when(uploader.destroy(eq("techcommerce/stores/hn01"), anyMap())).thenReturn(Map.of("result", "ok"));

        CloudinaryService service = new CloudinaryService(cloudinary, "demo", "key", "secret");
        assertThat(service.isConfigured()).isTrue();

        MockMultipartFile pngFile = new MockMultipartFile("imageFile", "store.png", "image/png", validPngBytes());
        CloudinaryService.UploadResult res = service.uploadImage(pngFile, "techcommerce/stores");
        assertThat(res.publicId()).isEqualTo("techcommerce/stores/hn01");
        assertThat(res.url()).isEqualTo("https://res.cloudinary.com/demo/image/upload/f_auto,q_auto/v1700000/techcommerce/stores/hn01.png");

        MockMultipartFile jpgFile = new MockMultipartFile("imageFile", "laptop.JPG", "image/jpeg", validJpegBytes());
        assertThat(service.uploadImage(jpgFile, "techcommerce/products").publicId()).isEqualTo("techcommerce/stores/hn01");

        MockMultipartFile webpFile = new MockMultipartFile("imageFile", "banner.webp", "image/webp", validWebpHeaderBytes());
        assertThat(service.uploadImage(webpFile, null).publicId()).isEqualTo("techcommerce/stores/hn01");

        assertThat(service.deleteByPublicId("techcommerce/stores/hn01")).isTrue();
        verify(uploader).destroy(eq("techcommerce/stores/hn01"), anyMap());
    }

    @Test
    void rejectsSpoofedExtensionOversizedFileEmptyFileAndInvalidContentType() throws Exception {
        Cloudinary cloudinary = mock(Cloudinary.class);
        CloudinaryService service = new CloudinaryService(cloudinary, "demo", "key", "secret");

        // Fake .jpg containing plain HTML/script -> blocked by ImageIO.read()
        MockMultipartFile spoofedJpg = new MockMultipartFile(
                "imageFile", "evil.jpg", "image/jpeg", "<html><script>alert(1)</script></html>".getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> service.uploadImage(spoofedJpg, "techcommerce/products"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("ImageIO");

        // Fake .webp
        MockMultipartFile spoofedWebp = new MockMultipartFile(
                "imageFile", "fake.webp", "image/webp", "NOT_A_WEBP_FILE_AT_ALL".getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> service.uploadImage(spoofedWebp, "techcommerce/products"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("WEBP");

        // Disallowed extension (.svg / .exe)
        MockMultipartFile svgFile = new MockMultipartFile("imageFile", "icon.svg", "image/svg+xml", "<svg/>".getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> service.uploadImage(svgFile, "techcommerce/products"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("JPG, PNG hoặc WEBP");

        // Invalid content type with valid extension
        MockMultipartFile badMime = new MockMultipartFile("imageFile", "photo.png", "application/octet-stream", validPngBytes());
        assertThatThrownBy(() -> service.uploadImage(badMime, "techcommerce/products"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Loại nội dung");

        // Oversized > 5MB
        byte[] huge = new byte[(int) CloudinaryService.MAX_FILE_SIZE_BYTES + 1];
        MockMultipartFile oversized = new MockMultipartFile("imageFile", "huge.png", "image/png", huge);
        assertThatThrownBy(() -> service.uploadImage(oversized, "techcommerce/products"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("5MB");

        // Empty file
        MockMultipartFile empty = new MockMultipartFile("imageFile", "empty.png", "image/png", new byte[0]);
        assertThatThrownBy(() -> service.uploadImage(empty, "techcommerce/products"))
                .isInstanceOf(IllegalArgumentException.class);

        // Extreme aspect ratio (1000x100 -> ratio 10:1) rejected to prevent distorted product framing
        BufferedImage stretched = new BufferedImage(1000, 100, BufferedImage.TYPE_INT_RGB);
        ByteArrayOutputStream stretchedOut = new ByteArrayOutputStream();
        ImageIO.write(stretched, "png", stretchedOut);
        MockMultipartFile stretchedFile = new MockMultipartFile("imageFile", "banner-thin.png", "image/png", stretchedOut.toByteArray());
        assertThatThrownBy(() -> service.uploadImage(stretchedFile, "techcommerce/products"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Tỷ lệ khung hình");
    }

    @Test
    void handlesUnconfiguredCloudinaryDeleteFailuresAndTransformIdempotency() throws Exception {
        Cloudinary cloudinary = mock(Cloudinary.class);
        Uploader uploader = mock(Uploader.class);
        when(cloudinary.uploader()).thenReturn(uploader);
        when(uploader.destroy(any(), anyMap())).thenThrow(new IOException("network error"));

        CloudinaryService unconfigured = new CloudinaryService(cloudinary, "", "", "");
        assertThat(unconfigured.isConfigured()).isFalse();
        assertThat(unconfigured.deleteByPublicId("abc")).isFalse();

        MockMultipartFile validPng = new MockMultipartFile("imageFile", "ok.png", "image/png", validPngBytes());
        assertThatThrownBy(() -> unconfigured.uploadImage(validPng, "folder"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("chưa được cấu hình");

        CloudinaryService configured = new CloudinaryService(cloudinary, "demo", "k", "s");
        assertThat(configured.deleteByPublicId("   ")).isFalse();
        assertThat(configured.deleteByPublicId("bad-id")).isFalse();

        assertThat(CloudinaryService.applyAutoTransform("")).isEmpty();
        assertThat(CloudinaryService.applyAutoTransform("https://example.com/a.jpg")).isEqualTo("https://example.com/a.jpg");
        String already = "https://res.cloudinary.com/demo/image/upload/f_auto,q_auto/v1/x.png";
        assertThat(CloudinaryService.applyAutoTransform(already)).isEqualTo(already);
    }
}
