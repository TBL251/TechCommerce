package com.techcommerce.commerce;

import com.techcommerce.auth.User;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.common.validation.ValidationUtils;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
public class ReviewService {

    private static final int MAX_COMMENT_LENGTH = 2000;

    private final ReviewRepository reviewRepository;
    private final ShopOrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;
    private final ReviewImageStorage imageStorage;

    public ReviewService(
            ReviewRepository reviewRepository,
            ShopOrderRepository orderRepository,
            ProductRepository productRepository,
            UserRepository userRepository,
            ReviewImageStorage imageStorage
    ) {
        this.reviewRepository = reviewRepository;
        this.orderRepository = orderRepository;
        this.productRepository = productRepository;
        this.userRepository = userRepository;
        this.imageStorage = imageStorage;
    }

    public record StarStat(int star, long count, int percent) {
    }

    public record EligibleOrderOption(Long orderId, String orderCode, String storeCode) {
    }

    public record ReviewDto(
            Long id,
            Long productId,
            Long userId,
            String authorName,
            Long orderId,
            String storeCode,
            int rating,
            String comment,
            String imageUrl,
            boolean verifiedPurchase,
            String createdAtFormatted
    ) {
    }

    public record ProductReviewSummary(
            long totalCount,
            double averageRating,
            String averageFormatted,
            List<StarStat> distribution,
            List<ReviewDto> reviews
    ) {
    }

    @Transactional(readOnly = true)
    public List<EligibleOrderOption> findEligibleOrdersForReview(Long userId, Long productId) {
        if (userId == null || productId == null) {
            return List.of();
        }
        return orderRepository.findByUserIdOrderByCreatedAtDescIdDesc(userId).stream()
                .filter(o -> "COMPLETED".equalsIgnoreCase(o.getStatus()))
                .filter(o -> containsProduct(o, productId))
                .filter(o -> !reviewRepository.existsByUserIdAndProductIdAndOrderId(userId, productId, o.getId()))
                .map(o -> new EligibleOrderOption(o.getId(), o.getOrderCode(), o.getStoreCode()))
                .toList();
    }

    @Transactional
    @CacheEvict(value = "activeProducts", allEntries = true)
    public ReviewDto createReview(
            UserPrincipal actor,
            Long productId,
            Long orderId,
            int rating,
            String comment,
            MultipartFile image
    ) {
        if (actor == null || actor.id() == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập để đánh giá sản phẩm.");
        }
        if (productId == null) {
            throw new IllegalArgumentException("Thiếu mã sản phẩm cần đánh giá.");
        }
        if (rating < 1 || rating > 5) {
            throw new IllegalArgumentException("Số sao đánh giá phải từ 1 đến 5.");
        }
        if (!StringUtils.hasText(comment)) {
            throw new IllegalArgumentException("Vui lòng nhập nội dung nhận xét.");
        }
        String cleanComment = ValidationUtils.requireMaxLength(comment, MAX_COMMENT_LENGTH, "Nội dung đánh giá");

        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm."));

        ShopOrder targetOrder;
        if (orderId != null) {
            targetOrder = orderRepository.findById(orderId)
                    .orElseThrow(() -> new IllegalStateException("Không tìm thấy đơn hàng tương ứng."));
            if (targetOrder.getUserId() == null || !targetOrder.getUserId().equals(actor.id())) {
                throw new IllegalStateException("Bạn chỉ được đánh giá trên đơn hàng của chính mình.");
            }
            if (!"COMPLETED".equalsIgnoreCase(targetOrder.getStatus())) {
                throw new IllegalStateException("Chỉ đơn hàng đã hoàn tất bàn giao mới đủ điều kiện đánh giá.");
            }
            if (!containsProduct(targetOrder, productId)) {
                throw new IllegalStateException("Đơn hàng đã chọn không chứa sản phẩm này.");
            }
            if (reviewRepository.existsByUserIdAndProductIdAndOrderId(actor.id(), productId, orderId)) {
                throw new IllegalStateException("Bạn đã gửi đánh giá cho sản phẩm này trên đơn hàng đã chọn.");
            }
        } else {
            List<EligibleOrderOption> eligible = findEligibleOrdersForReview(actor.id(), productId);
            if (eligible.isEmpty()) {
                throw new IllegalStateException("Bạn chỉ có thể đánh giá sản phẩm sau khi có đơn hàng đã hoàn tất.");
            }
            targetOrder = orderRepository.findById(eligible.get(0).orderId())
                    .orElseThrow(() -> new IllegalStateException("Không tìm thấy đơn hàng đủ điều kiện."));
        }

        ReviewImageStorage.UploadResult uploaded = imageStorage.uploadReviewImage(image);

        Review review = new Review();
        review.setProductId(productId);
        review.setUserId(actor.id());
        review.setOrderId(targetOrder.getId());
        review.setStoreCode(StringUtils.hasText(targetOrder.getStoreCode()) ? targetOrder.getStoreCode() : "HN-01");
        review.setRating(rating);
        review.setComment(cleanComment);
        review.setVerifiedPurchase(true);
        if (uploaded != null) {
            review.setImageUrl(uploaded.url());
            review.setImagePublicId(uploaded.publicId());
        }

        Review saved = reviewRepository.saveAndFlush(review);
        syncProductRatingStats(product);

        return new ReviewDto(
                saved.getId(),
                saved.getProductId(),
                saved.getUserId(),
                actor.fullName(),
                saved.getOrderId(),
                saved.getStoreCode(),
                saved.getRating(),
                saved.getComment(),
                saved.getImageUrl(),
                saved.isVerifiedPurchase(),
                saved.getCreatedAtFormatted()
        );
    }

    @Transactional(readOnly = true)
    public ProductReviewSummary getProductReviewSummary(Long productId, Integer filterRating, boolean withImagesOnly) {
        List<Review> all = reviewRepository.findByProductIdOrderByCreatedAtDescIdDesc(productId);
        long total = all.size();

        Map<Integer, Long> countsByStar = new LinkedHashMap<>();
        for (int star = 5; star >= 1; star--) {
            countsByStar.put(star, 0L);
        }
        long sum = 0;
        for (Review r : all) {
            sum += r.getRating();
            countsByStar.computeIfPresent(r.getRating(), (k, v) -> v + 1L);
        }

        double avg = total == 0 ? 0.0 : Math.round((sum * 10.0) / total) / 10.0;
        String avgFmt = total == 0 ? "0.0" : String.format(Locale.US, "%.1f", avg);

        List<StarStat> distribution = countsByStar.entrySet().stream()
                .map(e -> new StarStat(
                        e.getKey(),
                        e.getValue(),
                        total == 0 ? 0 : (int) Math.round((e.getValue() * 100.0) / total)
                ))
                .toList();

        List<Review> filtered = all.stream()
                .filter(r -> filterRating == null || r.getRating() == filterRating)
                .filter(r -> !withImagesOnly || StringUtils.hasText(r.getImageUrl()))
                .toList();

        Set<Long> userIds = new HashSet<>();
        for (Review r : filtered) {
            userIds.add(r.getUserId());
        }
        Map<Long, String> authorNames = new HashMap<>();
        if (!userIds.isEmpty()) {
            for (User u : userRepository.findAllById(userIds)) {
                authorNames.put(u.getId(), u.getFullName());
            }
        }

        List<ReviewDto> dtos = filtered.stream()
                .map(r -> new ReviewDto(
                        r.getId(),
                        r.getProductId(),
                        r.getUserId(),
                        authorNames.getOrDefault(r.getUserId(), "Khách hàng"),
                        r.getOrderId(),
                        r.getStoreCode(),
                        r.getRating(),
                        r.getComment(),
                        r.getImageUrl(),
                        r.isVerifiedPurchase(),
                        r.getCreatedAtFormatted()
                ))
                .toList();

        return new ProductReviewSummary(total, avg, avgFmt, distribution, dtos);
    }

    @Transactional
    @CacheEvict(value = "activeProducts", allEntries = true)
    public void deleteReview(Long reviewId, UserPrincipal requester) {
        if (requester == null || !"ADMIN".equals(requester.role())) {
            throw new AccessDeniedException("Chỉ quản trị viên mới có quyền xóa đánh giá vi phạm.");
        }
        Review review = reviewRepository.findById(reviewId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đánh giá."));
        Long productId = review.getProductId();
        if (StringUtils.hasText(review.getImagePublicId())) {
            imageStorage.deleteImage(review.getImagePublicId());
        }
        reviewRepository.delete(review);
        reviewRepository.flush();
        productRepository.findById(productId).ifPresent(this::syncProductRatingStats);
    }

    private void syncProductRatingStats(Product product) {
        List<Review> all = reviewRepository.findByProductIdOrderByCreatedAtDescIdDesc(product.getId());
        product.setReviewCount(all.size());
        if (!all.isEmpty()) {
            long sum = all.stream().mapToLong(Review::getRating).sum();
            double avg = Math.round((sum * 10.0) / all.size()) / 10.0;
            product.setRating(String.format(Locale.US, "%.1f", avg));
        } else {
            product.setRating("0.0");
        }
        productRepository.save(product);
    }

    private boolean containsProduct(ShopOrder order, Long productId) {
        if (order.getItems() == null) {
            return false;
        }
        return order.getItems().stream()
                .anyMatch(it -> it.getProductId() != null && it.getProductId().equals(productId));
    }
}
