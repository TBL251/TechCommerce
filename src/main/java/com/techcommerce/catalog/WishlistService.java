package com.techcommerce.catalog;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
public class WishlistService {

    private final WishlistItemRepository wishlistRepository;
    private final ProductRepository productRepository;

    public WishlistService(WishlistItemRepository wishlistRepository, ProductRepository productRepository) {
        this.wishlistRepository = wishlistRepository;
        this.productRepository = productRepository;
    }

    /**
     * Bật/tắt sản phẩm yêu thích cho tài khoản đã đăng nhập.
     * Trả về true nếu vừa được thêm vào yêu thích, false nếu vừa bị gỡ bỏ.
     */
    @Transactional
    public boolean toggleForUser(Long userId, Long productId) {
        if (userId == null) {
            throw new IllegalArgumentException("Tài khoản không hợp lệ.");
        }
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm #" + productId));

        Optional<WishlistItem> existing = wishlistRepository.findByUserIdAndProductId(userId, productId);
        if (existing.isPresent()) {
            wishlistRepository.delete(existing.get());
            return false;
        }

        WishlistItem item = new WishlistItem();
        item.setUserId(userId);
        item.setProduct(product);
        wishlistRepository.save(item);
        return true;
    }

    @Transactional(readOnly = true)
    public List<Product> listProductsForUser(Long userId) {
        List<WishlistItem> items = wishlistRepository.findByUserIdOrderByCreatedAtDesc(userId);
        List<Product> products = new ArrayList<>(items.size());
        for (WishlistItem item : items) {
            if (item.getProduct() != null && item.getProduct().isActive()) {
                products.add(item.getProduct());
            }
        }
        return products;
    }

    @Transactional(readOnly = true)
    public List<Product> listProductsByIds(List<Long> ids) {
        List<Product> products = new ArrayList<>();
        if (ids == null) {
            return products;
        }
        for (Long id : ids) {
            productRepository.findById(id)
                    .filter(Product::isActive)
                    .ifPresent(products::add);
        }
        return products;
    }
}
