package com.techcommerce.commerce;

import com.techcommerce.auth.UserPrincipal;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Map;

@Controller
public class ReviewController {

    private final ReviewService reviewService;
    private final ProductRepository productRepository;

    public ReviewController(ReviewService reviewService, ProductRepository productRepository) {
        this.reviewService = reviewService;
        this.productRepository = productRepository;
    }

    @GetMapping("/api/reviews")
    @ResponseBody
    public ResponseEntity<ReviewService.ProductReviewSummary> listApi(
            @RequestParam Long productId,
            @RequestParam(required = false) Integer rating,
            @RequestParam(defaultValue = "false") boolean withImages
    ) {
        return ResponseEntity.ok(reviewService.getProductReviewSummary(productId, rating, withImages));
    }

    @PostMapping("/api/reviews")
    @ResponseBody
    public ResponseEntity<?> createApi(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestParam Long productId,
            @RequestParam(required = false) Long orderId,
            @RequestParam int rating,
            @RequestParam String comment,
            @RequestParam(required = false) MultipartFile image
    ) {
        if (principal == null) {
            return ResponseEntity.status(401).body(Map.of("error", "Vui lòng đăng nhập để đánh giá"));
        }
        try {
            return ResponseEntity.ok(reviewService.createReview(principal, productId, orderId, rating, comment, image));
        } catch (IllegalArgumentException | IllegalStateException ex) {
            return ResponseEntity.badRequest().body(Map.of("error", ex.getMessage()));
        }
    }

    @DeleteMapping("/api/reviews/{id}")
    @ResponseBody
    public ResponseEntity<?> deleteApi(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        reviewService.deleteReview(id, principal);
        return ResponseEntity.ok(Map.of("deleted", true));
    }

    @PostMapping("/products/{slug}/reviews")
    public String submitStorefrontReview(
            @PathVariable String slug,
            @RequestParam(required = false) Long orderId,
            @RequestParam int rating,
            @RequestParam String comment,
            @RequestParam(required = false) MultipartFile image,
            @AuthenticationPrincipal UserPrincipal principal,
            RedirectAttributes ra
    ) {
        Product product = productRepository.findBySlug(slug != null ? slug.trim() : "")
                .filter(Product::isActive)
                .orElse(null);
        if (product == null) {
            ra.addFlashAttribute("error", "Không tìm thấy sản phẩm.");
            return "redirect:/products";
        }
        try {
            reviewService.createReview(principal, product.getId(), orderId, rating, comment, image);
            ra.addFlashAttribute("message", "Đã đăng đánh giá xác thực mua hàng của bạn.");
        } catch (IllegalArgumentException | IllegalStateException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/products/" + product.getSlug() + "#product-reviews";
    }

    @PostMapping("/products/{slug}/reviews/{id}/delete")
    public String deleteStorefrontReview(
            @PathVariable String slug,
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal principal,
            RedirectAttributes ra
    ) {
        try {
            reviewService.deleteReview(id, principal);
            ra.addFlashAttribute("message", "Đã xóa đánh giá vi phạm.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/products/" + slug + "#product-reviews";
    }
}
