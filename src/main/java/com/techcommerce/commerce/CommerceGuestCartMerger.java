package com.techcommerce.commerce;

import com.techcommerce.common.cart.GuestCartMerger;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.Set;

@Component
public class CommerceGuestCartMerger implements GuestCartMerger {

    private final ProductRepository productRepository;
    private final WishlistItemRepository wishlistItemRepository;

    public CommerceGuestCartMerger(
            ProductRepository productRepository,
            WishlistItemRepository wishlistItemRepository
    ) {
        this.productRepository = productRepository;
        this.wishlistItemRepository = wishlistItemRepository;
    }

    @Override
    @Transactional
    @SuppressWarnings("unchecked")
    public void mergeGuestCart(Long userId, Long selectedStoreId, HttpServletRequest request, HttpServletResponse response) {
        Object capturedObj = request.getAttribute(CommerceService.CAPTURED_GUEST_STATE_ATTR);
        if (!(capturedObj instanceof CommerceService.GuestSessionSnapshot snapshot)) {
            return;
        }
        HttpSession newSession = request.getSession(true);
        if (!snapshot.cart().isEmpty()) {
            newSession.setAttribute(CommerceService.SESSION_CART, new LinkedHashMap<>(snapshot.cart()));
        }
        if (!snapshot.saved().isEmpty()) {
            newSession.setAttribute(CommerceService.SESSION_SAVED, new LinkedHashSet<>(snapshot.saved()));
        }
        if (!snapshot.compare().isEmpty()) {
            newSession.setAttribute(CommerceService.SESSION_COMPARE, new LinkedHashSet<>(snapshot.compare()));
        }
        if (snapshot.voucherCode() != null && !snapshot.voucherCode().isBlank()) {
            newSession.setAttribute(CommerceService.SESSION_VOUCHER, snapshot.voucherCode());
        }
        if (userId != null && !snapshot.guestWishlist().isEmpty()) {
            for (Long productId : snapshot.guestWishlist()) {
                if (productId == null) continue;
                if (wishlistItemRepository.findByUserIdAndProductId(userId, productId).isEmpty()) {
                    productRepository.findById(productId).ifPresent(product -> {
                        WishlistItem item = new WishlistItem();
                        item.setUserId(userId);
                        item.setProduct(product);
                        wishlistItemRepository.save(item);
                    });
                }
            }
        }
    }

    @SuppressWarnings("unchecked")
    public static CommerceService.GuestSessionSnapshot captureBeforeInvalidate(HttpSession session) {
        if (session == null) {
            return null;
        }
        Map<CartKey, Integer> cart = session.getAttribute(CommerceService.SESSION_CART) instanceof Map<?, ?> m
                ? new LinkedHashMap<>((Map<CartKey, Integer>) m)
                : Map.of();
        Set<CartKey> saved = session.getAttribute(CommerceService.SESSION_SAVED) instanceof Set<?> s
                ? new LinkedHashSet<>((Set<CartKey>) s)
                : Set.of();
        Set<Long> compare = session.getAttribute(CommerceService.SESSION_COMPARE) instanceof Set<?> c
                ? new LinkedHashSet<>((Set<Long>) c)
                : Set.of();
        Set<Long> wishlist = session.getAttribute(CommerceService.SESSION_GUEST_WISHLIST) instanceof Set<?> w
                ? new LinkedHashSet<>((Set<Long>) w)
                : Set.of();
        String voucher = session.getAttribute(CommerceService.SESSION_VOUCHER) instanceof String vc ? vc : "";
        if (cart.isEmpty() && saved.isEmpty() && compare.isEmpty() && wishlist.isEmpty() && voucher.isBlank()) {
            return null;
        }
        return new CommerceService.GuestSessionSnapshot(cart, saved, compare, wishlist, voucher);
    }
}
