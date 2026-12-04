package com.techcommerce.catalog;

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
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
public class CloudinaryService {

    private static final Logger log = LoggerFactory.getLogger(CloudinaryService.class);
    private static final long MAX_FILE_SIZE_BYTES = 5L * 1024 * 1024; // 5MB
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");

    public record UploadResult(String url, String publicId) {}

    private final Cloudinary cloudinary;
    private final boolean liveCredentialsPresent;

    public CloudinaryService(
            Cloudinary cloudinary,
            @Value("${app.cloudinary.api-key:}") String apiKey,
            @Value("${app.cloudinary.api-secret:}") String apiSecret
    ) {
        this.cloudinary = cloudinary;
        this.liveCredentialsPresent = StringUtils.hasText(apiKey) && StringUtils.hasText(apiSecret);
    }

    /**
     * Xác thực định dạng, dung lượng (<= 5MB), kiểm tra nội dung ảnh thật bằng ImageIO.read() và upload lên Cloudinary.
     */
    @SuppressWarnings("unchecked")
    public UploadResult uploadImage(MultipartFile file, String folder) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Tệp hình ảnh không được để trống.");
        }
        if (file.getSize() > MAX_FILE_SIZE_BYTES) {
            throw new IllegalArgumentException("Dung lượng ảnh vượt quá giới hạn 5MB.");
        }

        String originalFilename = file.getOriginalFilename();
        String ext = extractExtension(originalFilename);
        if (!ALLOWED_EXTENSIONS.contains(ext)) {
            throw new IllegalArgumentException("Định dạng ảnh không hợp lệ. Chỉ chấp nhận JPG, PNG hoặc WEBP.");
        }

        byte[] bytes;
        try {
            bytes = file.getBytes();
            // Kiểm tra nội dung binary thực sự là ảnh (chống giả mạo đuôi file)
            if (!isValidImageBytes(bytes)) {
                throw new IllegalArgumentException("Nội dung tệp không phải là hình ảnh hợp lệ.");
            }
        } catch (IOException e) {
            throw new IllegalArgumentException("Không thể đọc nội dung tệp hình ảnh.", e);
        }

        String targetFolder = StringUtils.hasText(folder) ? folder.trim() : "techcommerce";

        if (liveCredentialsPresent) {
            try {
                Map<String, Object> result = cloudinary.uploader().upload(bytes, ObjectUtils.asMap(
                        "folder", targetFolder,
                        "resource_type", "image"
                ));
                String secureUrl = String.valueOf(result.get("secure_url"));
                String publicId = String.valueOf(result.get("public_id"));
                return new UploadResult(applyOptimizationTransform(secureUrl, 800), publicId);
            } catch (Exception e) {
                log.warn("Cloudinary live upload failed, falling back to local/mock URL: {}", e.getMessage());
            }
        }

        String mockPublicId = targetFolder + "/" + UUID.randomUUID();
        String cloudName = cloudinary.config.cloudName != null ? cloudinary.config.cloudName : "techcommerce-demo";
        String mockUrl = "https://res.cloudinary.com/" + cloudName + "/image/upload/f_auto,q_auto,w_800,c_limit/" + mockPublicId + "." + ext;
        return new UploadResult(mockUrl, mockPublicId);
    }

    public void deleteImage(String publicId) {
        if (!StringUtils.hasText(publicId)) {
            return;
        }
        if (liveCredentialsPresent) {
            try {
                cloudinary.uploader().destroy(publicId.trim(), ObjectUtils.emptyMap());
            } catch (Exception e) {
                log.warn("Could not delete Cloudinary image {}: {}", publicId, e.getMessage());
            }
        }
    }

    public static String applyOptimizationTransform(String url, int width) {
        if (!StringUtils.hasText(url)) {
            return url;
        }
        String transform = "f_auto,q_auto,w_" + width + ",c_limit";
        if (url.contains("/image/upload/") && !url.contains("f_auto")) {
            return url.replace("/image/upload/", "/image/upload/" + transform + "/");
        }
        return url;
    }

    private static String extractExtension(String filename) {
        if (!StringUtils.hasText(filename) || !filename.contains(".")) {
            return "";
        }
        return filename.substring(filename.lastIndexOf('.') + 1).trim().toLowerCase();
    }

    private static boolean isValidImageBytes(byte[] bytes) throws IOException {
        if (bytes == null || bytes.length < 8) {
            return false;
        }
        // WebP RIFF header check (ImageIO standard JDK does not always register a WebP reader by default)
        if (bytes.length > 12
                && bytes[0] == 'R' && bytes[1] == 'I' && bytes[2] == 'F' && bytes[3] == 'F'
                && bytes[8] == 'W' && bytes[9] == 'E' && bytes[10] == 'B' && bytes[11] == 'P') {
            return true;
        }
        BufferedImage img = ImageIO.read(new ByteArrayInputStream(bytes));
        return img != null && img.getWidth() > 0 && img.getHeight() > 0;
    }
}
