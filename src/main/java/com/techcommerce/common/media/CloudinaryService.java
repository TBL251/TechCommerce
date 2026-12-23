package com.techcommerce.common.media;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
public class CloudinaryService {

    public static final long MAX_FILE_SIZE_BYTES = 5L * 1024 * 1024; // 5MB
    public static final int MAX_IMAGE_DIMENSION = 6000;
    public static final double MIN_ASPECT_RATIO = 0.4;
    public static final double MAX_ASPECT_RATIO = 2.5;
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");
    private static final Set<String> ALLOWED_CONTENT_TYPES = Set.of("image/jpeg", "image/png", "image/webp");
    private static final Logger log = LoggerFactory.getLogger(CloudinaryService.class);

    public record UploadResult(String url, String publicId) {}

    private final Cloudinary cloudinary;
    private final boolean configured;

    public CloudinaryService(
            Cloudinary cloudinary,
            @Value("${app.cloudinary.cloud-name:}") String cloudName,
            @Value("${app.cloudinary.api-key:}") String apiKey,
            @Value("${app.cloudinary.api-secret:}") String apiSecret
    ) {
        this.cloudinary = cloudinary;
        this.configured = StringUtils.hasText(cloudName)
                && StringUtils.hasText(apiKey)
                && StringUtils.hasText(apiSecret);
    }

    public boolean isConfigured() {
        return configured;
    }

    /**
     * Xác thực định dạng, dung lượng (tối đa 5MB) và nội dung ảnh thực sự bằng ImageIO.read()
     * (kèm kiểm tra header RIFF/WEBP cho ảnh WebP), sau đó tải lên Cloudinary với f_auto,q_auto.
     */
    public UploadResult uploadImage(MultipartFile file, String folder) {
        byte[] bytes = validateAndReadImage(file);
        if (!configured) {
            throw new IllegalArgumentException(
                    "Cloudinary chưa được cấu hình (thiếu CLOUDINARY_CLOUD_NAME / API_KEY / API_SECRET). Vui lòng nhập URL ảnh hợp lệ hoặc cấu hình Cloudinary trong .env.");
        }
        String targetFolder = StringUtils.hasText(folder) ? folder.trim() : "techcommerce/uploads";
        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> result = cloudinary.uploader().upload(
                    bytes,
                    ObjectUtils.asMap(
                            "folder", targetFolder,
                            "resource_type", "image",
                            "crop", "limit",
                            "width", 1600,
                            "height", 1600
                    )
            );
            String secureUrl = asString(result.get("secure_url"));
            if (!StringUtils.hasText(secureUrl)) {
                secureUrl = asString(result.get("url"));
            }
            String publicId = asString(result.get("public_id"));
            if (!StringUtils.hasText(secureUrl) || !StringUtils.hasText(publicId)) {
                throw new IllegalArgumentException("Cloudinary không trả về đường dẫn ảnh hợp lệ.");
            }
            return new UploadResult(applyAutoTransform(secureUrl), publicId);
        } catch (IOException ex) {
            log.error("Cloudinary upload failed for folder {}: {}", targetFolder, ex.getMessage());
            throw new IllegalArgumentException("Không thể tải ảnh lên Cloudinary. Vui lòng thử lại sau.");
        }
    }

    /**
     * Xóa ảnh cũ trên Cloudinary theo public_id. Lỗi mạng không làm rollback giao dịch nghiệp vụ.
     */
    public boolean deleteByPublicId(String publicId) {
        if (!configured || !StringUtils.hasText(publicId)) {
            return false;
        }
        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> res = cloudinary.uploader().destroy(publicId.trim(), ObjectUtils.emptyMap());
            String outcome = asString(res.get("result"));
            return "ok".equalsIgnoreCase(outcome) || "not found".equalsIgnoreCase(outcome);
        } catch (Exception ex) {
            log.warn("Could not delete Cloudinary image {}: {}", publicId, ex.getMessage());
            return false;
        }
    }

    /**
     * Bổ sung biến đổi tối ưu băng thông f_auto,q_auto vào URL Cloudinary nếu chưa có.
     */
    public static String applyAutoTransform(String url) {
        if (!StringUtils.hasText(url)) {
            return "";
        }
        String trimmed = url.trim();
        if (trimmed.contains("/upload/f_auto,q_auto/")) {
            return trimmed;
        }
        int marker = trimmed.indexOf("/upload/");
        if (marker >= 0) {
            return trimmed.substring(0, marker + "/upload/".length())
                    + "f_auto,q_auto/"
                    + trimmed.substring(marker + "/upload/".length());
        }
        return trimmed;
    }

    byte[] validateAndReadImage(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn tệp ảnh hợp lệ để tải lên.");
        }
        if (file.getSize() > MAX_FILE_SIZE_BYTES) {
            throw new IllegalArgumentException("Dung lượng ảnh vượt quá giới hạn 5MB.");
        }

        String originalName = file.getOriginalFilename();
        String extension = extractExtension(originalName);
        if (!ALLOWED_EXTENSIONS.contains(extension)) {
            throw new IllegalArgumentException("Chỉ chấp nhận ảnh định dạng JPG, PNG hoặc WEBP.");
        }

        String contentType = file.getContentType();
        if (StringUtils.hasText(contentType)
                && !ALLOWED_CONTENT_TYPES.contains(contentType.trim().toLowerCase(Locale.ROOT))) {
            throw new IllegalArgumentException("Loại nội dung tệp không hợp lệ (chỉ chấp nhận image/jpeg, image/png, image/webp).");
        }

        byte[] bytes;
        try {
            bytes = file.getBytes();
        } catch (IOException ex) {
            throw new IllegalArgumentException("Không thể đọc nội dung tệp ảnh tải lên.");
        }
        if (bytes.length == 0 || bytes.length > MAX_FILE_SIZE_BYTES) {
            throw new IllegalArgumentException("Tệp ảnh rỗng hoặc vượt quá 5MB.");
        }

        if ("webp".equals(extension)) {
            BufferedImage webpImg = tryReadRasterImage(bytes);
            if (webpImg != null) {
                validateImageDimensions(webpImg);
            } else if (!isValidWebp(bytes)) {
                throw new IllegalArgumentException("Tệp ảnh WEBP không hợp lệ hoặc bị giả mạo định dạng.");
            }
        } else {
            BufferedImage img = tryReadRasterImage(bytes);
            if (img == null) {
                throw new IllegalArgumentException("Nội dung tệp không phải là ảnh hợp lệ (bị chặn bởi kiểm tra ImageIO).");
            }
            validateImageDimensions(img);
        }
        return bytes;
    }

    private static BufferedImage tryReadRasterImage(byte[] bytes) {
        try {
            BufferedImage img = ImageIO.read(new ByteArrayInputStream(bytes));
            return (img != null && img.getWidth() > 0 && img.getHeight() > 0) ? img : null;
        } catch (IOException ex) {
            return null;
        }
    }

    private static void validateImageDimensions(BufferedImage img) {
        int w = img.getWidth();
        int h = img.getHeight();
        if (w > MAX_IMAGE_DIMENSION || h > MAX_IMAGE_DIMENSION) {
            throw new IllegalArgumentException("Kích thước ảnh vượt quá giới hạn tối đa " + MAX_IMAGE_DIMENSION + "×" + MAX_IMAGE_DIMENSION + "px.");
        }
        double ratio = (double) w / (double) h;
        if (ratio < MIN_ASPECT_RATIO || ratio > MAX_ASPECT_RATIO) {
            throw new IllegalArgumentException("Tỷ lệ khung hình ảnh không hợp lệ (chấp nhận từ 2:5 đến 5:2 để hiển thị đầy đủ sản phẩm, khuyến nghị 1:1 hoặc 4:3).");
        }
    }

    private static boolean isValidWebp(byte[] bytes) {
        if (bytes.length < 16) {
            return false;
        }
        String riff = new String(bytes, 0, 4, StandardCharsets.US_ASCII);
        String webp = new String(bytes, 8, 4, StandardCharsets.US_ASCII);
        String chunk = new String(bytes, 12, 4, StandardCharsets.US_ASCII);
        return "RIFF".equals(riff)
                && "WEBP".equals(webp)
                && ("VP8 ".equals(chunk) || "VP8L".equals(chunk) || "VP8X".equals(chunk));
    }

    private static String extractExtension(String filename) {
        if (!StringUtils.hasText(filename)) {
            return "";
        }
        String clean = filename.trim();
        int dot = clean.lastIndexOf('.');
        if (dot < 0 || dot == clean.length() - 1) {
            return "";
        }
        return clean.substring(dot + 1).toLowerCase(Locale.ROOT);
    }

    private static String asString(Object value) {
        return value == null ? "" : String.valueOf(value).trim();
    }
}
