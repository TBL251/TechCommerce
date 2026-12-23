package com.techcommerce.auth;

import com.techcommerce.commerce.Category;
import com.techcommerce.commerce.CommerceService;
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

import java.util.List;

@ControllerAdvice
public class CurrentUserAdvice {

    private static final long NAV_CACHE_TTL_MS = 15_000L;

    private final StoreRepository storeRepository;
    private final CommerceService commerceService;
    private final UserRepository userRepository;
    private volatile List<Store> cachedActiveStores;
    private volatile long cachedActiveStoresAt;
    private volatile List<Category> cachedNavCategories;
    private volatile long cachedNavCategoriesAt;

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
        @SuppressWarnings("unchecked")
        List<Store> reqCached = (List<Store>) request.getAttribute("tc.activeStores");
        if (reqCached != null) {
            return reqCached;
        }
        long now = System.currentTimeMillis();
        boolean isWrite = !"GET".equalsIgnoreCase(request.getMethod());
        List<Store> mem = cachedActiveStores;
        if (!isWrite && mem != null && !mem.isEmpty() && (now - cachedActiveStoresAt) < NAV_CACHE_TTL_MS) {
            request.setAttribute("tc.activeStores", mem);
            return mem;
        }
        List<Store> fresh = storeRepository.findByActiveTrueOrderByIdAsc();
        cachedActiveStores = fresh;
        cachedActiveStoresAt = now;
        request.setAttribute("tc.activeStores", fresh);
        return fresh;
    }

    @ModelAttribute("navCategories")
    public List<Category> navCategories(HttpServletRequest request) {
        long now = System.currentTimeMillis();
        boolean isWrite = !"GET".equalsIgnoreCase(request.getMethod());
        List<Category> mem = cachedNavCategories;
        if (!isWrite && mem != null && !mem.isEmpty() && (now - cachedNavCategoriesAt) < NAV_CACHE_TTL_MS) {
            return mem;
        }
        List<Category> fresh = commerceService.listCategories();
        cachedNavCategories = fresh;
        cachedNavCategoriesAt = now;
        return fresh;
    }

    @ModelAttribute("cartCount")
    public int cartCount(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return commerceService.getCartCount(session);
    }

    @ModelAttribute("currentStore")
    public Store currentStore(HttpServletRequest request) {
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

    private static String readCookie(HttpServletRequest request, String name) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) return null;
        for (Cookie c : cookies) {
            if (name.equals(c.getName())) return c.getValue();
        }
        return null;
    }
}
