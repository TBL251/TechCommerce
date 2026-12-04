package com.techcommerce.catalog;

import com.techcommerce.auth.UserPrincipal;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;
import java.util.Map;

@Controller
public class WishlistController {

    public static final String WISHLIST_COOKIE = "WISHLIST_IDS";
    private static final int COOKIE_MAX_AGE = 60 * 60 * 24 * 30; // 30 days

    private final WishlistService wishlistService;

    public WishlistController(WishlistService wishlistService) {
        this.wishlistService = wishlistService;
    }

    @GetMapping("/wishlist")
    public String wishlistPage(
            @AuthenticationPrincipal UserPrincipal currentUser,
            HttpServletRequest request,
            Model model
    ) {
        List<Product> products;
        if (currentUser != null) {
            products = wishlistService.listProductsForUser(currentUser.getId());
        } else {
            List<Long> cookieIds = StorefrontProductController.parseIdListCookie(readCookie(request, WISHLIST_COOKIE));
            products = wishlistService.listProductsByIds(cookieIds);
        }
        model.addAttribute("wishlistProducts", products);
        return "catalog/wishlist";
    }

    @PostMapping(value = "/api/wishlist/toggle", produces = MediaType.APPLICATION_JSON_VALUE, headers = "X-Requested-With=XMLHttpRequest")
    public ResponseEntity<Map<String, Object>> toggleWishlistAjax(
            @RequestParam Long productId,
            @AuthenticationPrincipal UserPrincipal currentUser,
            HttpServletRequest request,
            HttpServletResponse response
    ) {
        boolean added = performToggle(productId, currentUser, request, response);
        String msg = added ? "Đã lưu sản phẩm vào danh sách yêu thích." : "Đã gỡ sản phẩm khỏi danh sách yêu thích.";
        return ResponseEntity.ok(Map.of("saved", added, "productId", productId, "message", msg));
    }

    @PostMapping("/api/wishlist/toggle")
    public String toggleWishlistForm(
            @RequestParam Long productId,
            @AuthenticationPrincipal UserPrincipal currentUser,
            HttpServletRequest request,
            HttpServletResponse response,
            RedirectAttributes redirectAttributes
    ) {
        boolean added = performToggle(productId, currentUser, request, response);
        redirectAttributes.addFlashAttribute("message",
                added ? "Đã lưu sản phẩm vào danh sách yêu thích." : "Đã gỡ sản phẩm khỏi danh sách yêu thích.");
        return "redirect:/wishlist";
    }

    private boolean performToggle(
            Long productId,
            UserPrincipal currentUser,
            HttpServletRequest request,
            HttpServletResponse response
    ) {
        if (currentUser != null) {
            return wishlistService.toggleForUser(currentUser.getId(), productId);
        }
        List<Long> ids = StorefrontProductController.parseIdListCookie(readCookie(request, WISHLIST_COOKIE));
        boolean added;
        if (ids.contains(productId)) {
            ids.remove(productId);
            added = false;
        } else {
            ids.add(0, productId);
            added = true;
        }
        writeWishlistCookie(response, ids);
        return added;
    }

    private static void writeWishlistCookie(HttpServletResponse response, List<Long> ids) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) sb.append('-');
            sb.append(ids.get(i));
        }
        Cookie cookie = new Cookie(WISHLIST_COOKIE, sb.toString());
        cookie.setPath("/");
        cookie.setMaxAge(ids.isEmpty() ? 0 : COOKIE_MAX_AGE);
        cookie.setHttpOnly(true);
        cookie.setAttribute("SameSite", "Lax");
        response.addCookie(cookie);
    }

    private static String readCookie(HttpServletRequest request, String name) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) return null;
        for (Cookie c : cookies) {
            if (name.equals(c.getName())) return c.getValue();
        }
        return null;
    }
}
