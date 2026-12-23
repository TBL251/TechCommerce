package com.techcommerce.commerce;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Component
public class ReviewImageStorage {

    private static final Logger log = LoggerFactory.getLogger(ReviewImageStorage.class);
    private static final long MAX_IMAGE_BYTES = 5L * 1024 * 1024;
    private static final Set<String> ALLOWED_CONTENT_TYPES = Set.of(
            "image/jpeg", "image/jpg", "image/png", "image/webp"
    );

    private final Cloudinary cloudinary;
    private final boolean configured;

    public ReviewImageStorage(
            @Value("${app.cloudinary.cloud-name:}") String cloudName,
            @Value("${app.cloudinary.api-key:}") String apiKey,
            @Value("${app.cloudinary.api-secret:}") String apiSecret
    ) {
        this.configured = StringUtils.hasText(cloudName)
                && StringUtils.hasText(apiKey)
                && StringUtils.hasText(apiSecret);
        if (this.configured) {
            this.cloudinary = new Cloudinary(ObjectUtils.asMap(
                    "cloud_name", cloudName,
                    "api_key", apiKey,
                    "api_secret", apiSecret,
                    "secure", true
            ));
        } else {
            this.cloudinary = null;
        }
    }

    public record UploadResult(String url, String publicId) {
    }

    public UploadResult uploadReviewImage(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return null;
        }
        if (file.getSize() > MAX_IMAGE_BYTES) {
            throw new IllegalArgumentException("Ảnh đánh giá không được vượt quá 5MB.");
        }
        String contentType = file.getContentType();
        if (contentType == null || !ALLOWED_CONTENT_TYPES.contains(contentType.toLowerCase(Locale.ROOT))) {
            throw new IllegalArgumentException("Chỉ hỗ trợ ảnh định dạng JPG, PNG hoặc WEBP.");
        }
        try (InputStream is = file.getInputStream()) {
            BufferedImage image = ImageIO.read(is);
            if (image == null || image.getWidth() <= 0 || image.getHeight() <= 0) {
                throw new IllegalArgumentException("Tệp tải lên không phải là ảnh hợp lệ.");
            }
            if (image.getWidth() > 6000 || image.getHeight() > 6000) {
                throw new IllegalArgumentException("Kích thước ảnh đánh giá vượt quá giới hạn 6000×6000px.");
            }
            double ratio = (double) image.getWidth() / (double) image.getHeight();
            if (ratio < 0.4 || ratio > 2.5) {
                throw new IllegalArgumentException("Tỷ lệ khung hình ảnh không hợp lệ (chấp nhận từ 2:5 đến 5:2 để hiển thị đầy đủ sản phẩm).");
            }
        } catch (IOException ex) {
            throw new IllegalArgumentException("Không thể đọc nội dung tệp ảnh.");
        }

        if (!configured) {
            throw new IllegalStateException("Dịch vụ lưu trữ ảnh Cloudinary chưa được cấu hình.");
        }

        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> res = cloudinary.uploader().upload(
                    file.getBytes(),
                    ObjectUtils.asMap(
                            "folder", "techcommerce/reviews",
                            "resource_type", "image",
                            "crop", "limit",
                            "width", 1600,
                            "height", 1600
                    )
            );
            String url = String.valueOf(res.get("secure_url"));
            String publicId = String.valueOf(res.get("public_id"));
            return new UploadResult(url, publicId);
        } catch (IOException ex) {
            throw new IllegalStateException("Tải ảnh đánh giá lên Cloudinary thất bại.", ex);
        }
    }

    public void deleteImage(String publicId) {
        if (!configured || !StringUtils.hasText(publicId)) {
            return;
        }
        try {
            cloudinary.uploader().destroy(publicId, ObjectUtils.emptyMap());
        } catch (Exception ex) {
            log.warn("Không thể xóa ảnh Cloudinary publicId={}: {}", publicId, ex.getMessage());
        }
    }
}
