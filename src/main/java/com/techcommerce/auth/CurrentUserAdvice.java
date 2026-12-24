package com.techcommerce.auth;

import com.techcommerce.commerce.Category;
import com.techcommerce.commerce.CommerceService;
import com.techcommerce.commerce.Product;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

@ControllerAdvice
public class CurrentUserAdvice {

    private final StoreRepository storeRepository;
    private final CommerceService commerceService;
    private final UserRepository userRepository;

    public CurrentUserAdvice(
            StoreRepository storeRepository,
            CommerceService commerceService,
            UserRepository userRepository
    ) {
        this.storeRepository = storeRepository;
        this.commerceService = commerceService;
        this.userRepository = userRepository;
    }

    @ModelAttribute("currentUser")
    public UserPrincipal currentUser(HttpServletRequest request) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null) {
            if (auth.getPrincipal() instanceof UserPrincipal principal) {
                request.setAttribute("currentUser", principal);
                return principal;
            }
            if (auth.getPrincipal() instanceof UserDetails springUser) {
                UserPrincipal resolved = userRepository.findByEmailIgnoreCase(springUser.getUsername())
                        .map(UserPrincipal::from)
                        .orElse(null);
                if (resolved != null) {
                    request.setAttribute("currentUser", resolved);
                    return resolved;
                }
            }
        }
        Object attr = request.getAttribute("currentUser");
        if (attr instanceof UserPrincipal principal) {
            return principal;
        }
        return null;
    }

    @ModelAttribute("activeStores")
    public List<Store> activeStores(HttpServletRequest request) {
        if (isApiRequest(request)) {
            return List.of();
        }
        @SuppressWarnings("unchecked")
        List<Store> cached = (List<Store>) request.getAttribute("tc.activeStores");
        if (cached == null) {
            cached = commerceService.listActiveStores();
            request.setAttribute("tc.activeStores", cached);
        }
        return cached;
    }

    @ModelAttribute("navCategories")
    public List<Category> navCategories(HttpServletRequest request) {
        if (isApiRequest(request)) {
            return List.of();
        }
        return commerceService.listCategories();
    }

    @ModelAttribute("cartCount")
    public int cartCount(HttpServletRequest request) {
        if (isApiRequest(request)) {
            return 0;
        }
        HttpSession session = request.getSession(false);
        return commerceService.getCartCount(session);
    }

    @ModelAttribute("compareBarItems")
    public List<Product> compareBarItems(HttpServletRequest request) {
        if (isApiRequest(request)) {
            return List.of();
        }
        @SuppressWarnings("unchecked")
        List<Product> cached = (List<Product>) request.getAttribute("tc.compareBarItems");
        if (cached != null) {
            return cached;
        }
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(CommerceService.SESSION_COMPARE) == null) {
            cached = List.of();
        } else {
            cached = commerceService.getCompareProducts(session);
        }
        request.setAttribute("tc.compareBarItems", cached);
        return cached;
    }

    @ModelAttribute("compareProductIds")
    public Set<Long> compareProductIds(HttpServletRequest request) {
        List<Product> items = compareBarItems(request);
        if (items.isEmpty()) return Set.of();
        Set<Long> ids = new LinkedHashSet<>();
        for (Product p : items) ids.add(p.getId());
        return ids;
    }

    @ModelAttribute("compareCategoryId")
    public Long compareCategoryId(HttpServletRequest request) {
        List<Product> items = compareBarItems(request);
        if (items.isEmpty() || items.get(0).getCategory() == null) return null;
        return items.get(0).getCategory().getId();
    }

    @ModelAttribute("compareCategoryName")
    public String compareCategoryName(HttpServletRequest request) {
        List<Product> items = compareBarItems(request);
        if (items.isEmpty() || items.get(0).getCategory() == null) return "";
        return items.get(0).getCategory().getName();
    }

    @ModelAttribute("currentStore")
    public Store currentStore(HttpServletRequest request) {
        if (isApiRequest(request)) {
            return null;
        }
        String storeId = readCookie(request, "SELECTED_STORE_ID");
        if (storeId == null) return null;
        try {
            long parsedId = Long.parseLong(storeId);
            return activeStores(request).stream()
                    .filter(s -> s.getId() != null && s.getId().equals(parsedId))
                    .findFirst()
                    .orElse(null);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static boolean isApiRequest(HttpServletRequest request) {
        if (request == null) return false;
        String uri = request.getRequestURI();
        String ctx = request.getContextPath();
        String path = (ctx != null && !ctx.isEmpty() && uri != null && uri.startsWith(ctx))
                ? uri.substring(ctx.length())
                : uri;
        return path != null && path.startsWith("/api/");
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
