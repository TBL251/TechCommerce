package com.techcommerce.common;

import com.techcommerce.auth.AddressService;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserAddress;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.commerce.CommerceService;
import com.techcommerce.commerce.Product;
import com.techcommerce.commerce.ReviewService;
import com.techcommerce.commerce.ShopOrder;
import com.techcommerce.commerce.Voucher;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.web.util.WebUtils;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Controller
public class StorefrontUiController {

    public static final String RECENTLY_VIEWED_COOKIE = "RECENTLY_VIEWED";
    private static final int RECENTLY_VIEWED_MAX = 6;
    private static final int RECENTLY_VIEWED_MAX_AGE = 60 * 60 * 24 * 30; // 30 ngày

    private final CommerceService commerceService;
    private final ReviewService reviewService;
    private final StoreRepository storeRepository;
    private final UserRepository userRepository;
    private final AddressService addressService;
    private final boolean cookieSecure;

    @Autowired
    public StorefrontUiController(
            CommerceService commerceService,
            ReviewService reviewService,
            StoreRepository storeRepository,
            UserRepository userRepository,
            AddressService addressService,
            @Value("${app.cookie-secure:false}") boolean cookieSecure
    ) {
        this.commerceService = commerceService;
        this.reviewService = reviewService;
        this.storeRepository = storeRepository;
        this.userRepository = userRepository;
        this.addressService = addressService;
        this.cookieSecure = cookieSecure;
    }

    @GetMapping("/api/products/suggest")
    @ResponseBody
    public List<Map<String, String>> suggestProducts(@RequestParam(required = false) String q) {
        return commerceService.filterProductsWithStock(
                        commerceService.listActiveProducts(), q, null, List.of(), null,
                        null, null, false, false, List.of(), null, Map.of()).stream()
                .limit(5)
                .map(p -> Map.of(
                        "name", p.getName(),
                        "meta", p.getCategory().getName() + " · " + p.getPriceFormatted(),
                        "category", p.getCategory().getSlug() != null ? p.getCategory().getSlug() : "",
                        "url", "/products/" + p.getSlug()
                ))
                .toList();
    }

    @GetMapping("/account")
    public String accountAlias() {
        return "redirect:/profile";
    }

    @GetMapping("/staff")
    public String staffAlias() {
        return "redirect:/admin/dashboard";
    }

    @GetMapping("/products")
    public String products(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) List<String> brand,
            @RequestParam(required = false) String priceRange,
            @RequestParam(required = false) Long minPrice,
            @RequestParam(required = false) Long maxPrice,
            @RequestParam(required = false) Boolean inStock,
            @RequestParam(required = false) Boolean onSale,
            @RequestParam(required = false) List<String> spec,
            @RequestParam(required = false) String sort,
            @RequestParam(defaultValue = "1") int page,
            @ModelAttribute("currentStore") Store currentStore,
            HttpServletRequest request,
            Model model
    ) {
        Long storeId = currentStore != null ? currentStore.getId() : null;
        List<Product> activeProducts = commerceService.listActiveProducts();
        var availableBrands = commerceService.listBrandsForCategory(category, activeProducts);
        java.util.Set<String> allowedBrandSlugs = availableBrands.stream()
                .map(b -> b.getSlug().toLowerCase(java.util.Locale.ROOT))
                .collect(Collectors.toCollection(LinkedHashSet::new));
        // Auto-drop brands that do not belong to the newly selected category so switching categories never dead-ends.
        List<String> effectiveBrands = brand == null ? List.of() : brand.stream()
                .filter(StringUtils::hasText)
                .map(s -> s.trim().toLowerCase(java.util.Locale.ROOT))
                .filter(b -> !StringUtils.hasText(category) || allowedBrandSlugs.contains(b))
                .distinct()
                .toList();

        var filterProfile = commerceService.getFilterProfile(category);
        var optionIndex = filterProfile.optionIndex();
        List<String> effectiveSpecs = spec == null ? List.of() : spec.stream()
                .filter(StringUtils::hasText)
                .map(String::trim)
                .filter(s -> !StringUtils.hasText(category) || optionIndex.containsKey(s))
                .distinct()
                .toList();
        List<String> selectedSpecLabels = effectiveSpecs.stream()
                .map(s -> optionIndex.containsKey(s) ? optionIndex.get(s).label() : s)
                .toList();

        Long effectiveMin = minPrice != null && minPrice >= 0 ? minPrice : null;
        Long effectiveMax = maxPrice != null && maxPrice >= 0 ? maxPrice : null;
        boolean priceRangeSwapped = false;
        if (effectiveMin != null && effectiveMax != null && effectiveMin > effectiveMax) {
            Long tmp = effectiveMin;
            effectiveMin = effectiveMax;
            effectiveMax = tmp;
            priceRangeSwapped = true;
        }
        model.addAttribute("priceRangeSwapped", priceRangeSwapped);
        String effectivePriceRange = (effectiveMin != null || effectiveMax != null) ? ""
                : (priceRange != null && filterProfile.findPriceBucket(priceRange) != null ? priceRange : "");
        var activePriceBucket = filterProfile.findPriceBucket(effectivePriceRange);

        Map<Long, Integer> stockByProduct = commerceService.getStockByProduct(storeId);
        List<Product> filtered = commerceService.filterProductsWithStock(
                activeProducts, q, category, effectiveBrands, effectivePriceRange,
                effectiveMin, effectiveMax, Boolean.TRUE.equals(inStock), Boolean.TRUE.equals(onSale),
                effectiveSpecs, sort, stockByProduct);

        int pageSize = 12;
        int totalProducts = filtered.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalProducts / pageSize));
        int currentPage = Math.max(1, Math.min(page, totalPages));
        int fromIdx = (currentPage - 1) * pageSize;
        int toIdx = Math.min(fromIdx + pageSize, totalProducts);
        List<Product> pageProducts = fromIdx < totalProducts ? filtered.subList(fromIdx, toIdx) : List.of();
        List<Product> recentlyViewed = commerceService.getRecentlyViewedProducts(parseRecentlyViewedCookie(request), null);
        java.util.Set<Long> candidateVariantIds = new LinkedHashSet<>();
        for (Product p : pageProducts) candidateVariantIds.add(p.getId());
        for (Product p : recentlyViewed) candidateVariantIds.add(p.getId());
        java.util.Set<Long> multiVariantProductIds = commerceService.findProductIdsWithActiveVariants(candidateVariantIds);

        boolean hasActiveFilters = StringUtils.hasText(q) || StringUtils.hasText(category)
                || !effectiveBrands.isEmpty() || StringUtils.hasText(effectivePriceRange)
                || effectiveMin != null || effectiveMax != null
                || Boolean.TRUE.equals(inStock) || Boolean.TRUE.equals(onSale) || !effectiveSpecs.isEmpty();

        model.addAttribute("products", pageProducts);
        model.addAttribute("totalProducts", totalProducts);
        model.addAttribute("currentPage", currentPage);
        model.addAttribute("totalPages", totalPages);
        model.addAttribute("multiVariantProductIds", multiVariantProductIds);
        model.addAttribute("stockByProduct", stockByProduct);
        model.addAttribute("recentlyViewedProducts", recentlyViewed);
        model.addAttribute("query", q == null ? "" : q);
        model.addAttribute("selectedCategory", category == null ? "" : category);
        model.addAttribute("selectedBrand", effectiveBrands.isEmpty() ? "" : effectiveBrands.get(0));
        model.addAttribute("selectedBrands", new LinkedHashSet<>(effectiveBrands));
        model.addAttribute("selectedPriceRange", effectivePriceRange);
        model.addAttribute("minPrice", effectiveMin);
        model.addAttribute("maxPrice", effectiveMax);
        model.addAttribute("selectedSort", sort == null ? "" : sort);
        model.addAttribute("inStockOnly", Boolean.TRUE.equals(inStock));
        model.addAttribute("onSaleOnly", Boolean.TRUE.equals(onSale));
        model.addAttribute("priceBuckets", filterProfile.priceBuckets());
        model.addAttribute("activePriceBucketLabel", activePriceBucket != null ? activePriceBucket.label() : "");
        model.addAttribute("filterGroups", filterProfile.groups());
        model.addAttribute("selectedSpecs", new LinkedHashSet<>(effectiveSpecs));
        model.addAttribute("selectedSpecLabels", selectedSpecLabels);
        model.addAttribute("hasActiveFilters", hasActiveFilters);
        model.addAttribute("categories", commerceService.listCategories());
        model.addAttribute("brands", availableBrands);
        return "product/list";
    }

    @GetMapping({"/products/detail", "/products/{slug}"})
    public String productDetail(
            @PathVariable(required = false) String slug,
            @RequestParam(required = false) Integer rating,
            @RequestParam(defaultValue = "false") boolean withImages,
            @RequestParam(defaultValue = "false") boolean chooseVariant,
            @ModelAttribute("currentStore") Store currentStore,
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            Model model
    ) {
        Product product = commerceService.findProductBySlug(slug).orElse(null);
        if (product == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("errorMessage", "Không tìm thấy sản phẩm bạn yêu cầu.");
            return "error/404";
        }
        List<Long> previousIds = parseRecentlyViewedCookie(request);
        writeRecentlyViewedCookie(previousIds, product.getId(), response);

        var branchStocks = commerceService.getProductBranchStocks(product.getId());
        boolean hasOutOfStockBranch = branchStocks.stream().anyMatch(inv -> inv.getAvailable() <= 0);

        model.addAttribute("product", product);
        if (chooseVariant && !model.containsAttribute("error") && !model.containsAttribute("message")) {
            model.addAttribute("message", "Vui lòng chọn phiên bản cấu hình hoặc màu sắc bên dưới trước khi thêm vào giỏ hàng.");
        }
        model.addAttribute("wishlisted", commerceService.isWishlisted(session, currentUser, product.getId()));
        model.addAttribute("wishlistCount", commerceService.countWishlisted(session, currentUser, product.getId()));
        model.addAttribute("variants", commerceService.listActiveProductVariants(product.getId()));
        model.addAttribute("branchStocks", branchStocks);
        model.addAttribute("hasOutOfStockBranch", hasOutOfStockBranch);
        model.addAttribute("questions", commerceService.getProductQuestions(product.getId()));
        model.addAttribute("reviewSummary", reviewService.getProductReviewSummary(product.getId(), rating, withImages));
        model.addAttribute("eligibleReviewOrders",
                currentUser != null ? reviewService.findEligibleOrdersForReview(currentUser.id(), product.getId()) : List.of());
        model.addAttribute("selectedRating", rating);
        model.addAttribute("withImagesOnly", withImages);
        List<Product> recentlyViewed = commerceService.getRecentlyViewedProducts(previousIds, product.getId());
        model.addAttribute("recentlyViewedProducts", recentlyViewed);
        Long productCategoryId = product.getCategory() != null ? product.getCategory().getId() : null;
        List<Product> related = commerceService.listActiveProducts().stream()
                .filter(p -> !p.getId().equals(product.getId()))
                .sorted((a, b) -> {
                    boolean aSame = productCategoryId != null && a.getCategory() != null && productCategoryId.equals(a.getCategory().getId());
                    boolean bSame = productCategoryId != null && b.getCategory() != null && productCategoryId.equals(b.getCategory().getId());
                    return Boolean.compare(bSame, aSame);
                })
                .limit(4)
                .toList();
        Long storeId = currentStore != null ? currentStore.getId() : null;
        java.util.Set<Long> candidateVariantIds = new LinkedHashSet<>();
        for (Product p : recentlyViewed) candidateVariantIds.add(p.getId());
        for (Product p : related) candidateVariantIds.add(p.getId());
        java.util.Set<Long> multiVariantIds = commerceService.findProductIdsWithActiveVariants(candidateVariantIds);
        model.addAttribute("relatedProducts", related);
        model.addAttribute("stockByProduct", commerceService.getStockByProduct(storeId));
        model.addAttribute("multiVariantProductIds", multiVariantIds);
        model.addAttribute("stores", commerceService.listActiveStores());
        return "product/detail";
    }

    @PostMapping("/products/{slug}/stock-alert")
    public String subscribeStockAlert(
            @PathVariable String slug,
            @RequestParam Long storeId,
            @RequestParam(required = false) String email,
            @ModelAttribute("currentUser") UserPrincipal user,
            RedirectAttributes ra
    ) {
        try {
            boolean created = commerceService.subscribeStockAlert(slug, storeId, email, user);
            ra.addFlashAttribute("message", created
                    ? "Đã đăng ký nhận thông báo qua email ngay khi chi nhánh nhập lại hàng."
                    : "Email của bạn đã đăng ký nhận thông báo cho sản phẩm tại chi nhánh này rồi.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/products/" + slug;
    }

    public static List<Long> parseRecentlyViewedCookie(HttpServletRequest request) {
        if (request == null || request.getCookies() == null) {
            return List.of();
        }
        String raw = null;
        for (Cookie c : request.getCookies()) {
            if (RECENTLY_VIEWED_COOKIE.equals(c.getName())) {
                raw = c.getValue();
                break;
            }
        }
        if (!StringUtils.hasText(raw)) {
            return List.of();
        }
        LinkedHashSet<Long> ids = new LinkedHashSet<>();
        for (String part : raw.split("-")) {
            if (!StringUtils.hasText(part)) {
                continue;
            }
            try {
                long id = Long.parseLong(part.trim());
                if (id > 0) {
                    ids.add(id);
                    if (ids.size() >= RECENTLY_VIEWED_MAX) {
                        break;
                    }
                }
            } catch (NumberFormatException ignored) {
                // ignore malformed token
            }
        }
        return new ArrayList<>(ids);
    }

    private void writeRecentlyViewedCookie(List<Long> previousIds, Long currentProductId, HttpServletResponse response) {
        if (currentProductId == null || response == null) {
            return;
        }
        LinkedHashSet<Long> updated = new LinkedHashSet<>();
        updated.add(currentProductId);
        for (Long id : previousIds) {
            if (updated.size() >= RECENTLY_VIEWED_MAX) {
                break;
            }
            updated.add(id);
        }
        String value = updated.stream().map(String::valueOf).collect(Collectors.joining("-"));
        Cookie cookie = new Cookie(RECENTLY_VIEWED_COOKIE, value);
        cookie.setPath("/");
        cookie.setMaxAge(RECENTLY_VIEWED_MAX_AGE);
        cookie.setHttpOnly(true);
        cookie.setSecure(cookieSecure);
        cookie.setAttribute("SameSite", "Lax");
        response.addCookie(cookie);
    }

    @PostMapping("/products/{slug}/questions")
    public String askQuestion(
            @PathVariable String slug,
            @RequestParam(required = false) String customerName,
            @RequestParam String question,
            @ModelAttribute("currentUser") UserPrincipal user,
            RedirectAttributes ra
    ) {
        try {
            String author = StringUtils.hasText(customerName) ? customerName : (user != null ? user.getFullName() : "Khách hàng");
            commerceService.askProductQuestion(slug, author, question);
            ra.addFlashAttribute("message", "Đã gửi câu hỏi tới kỹ thuật viên chi nhánh.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/products/" + slug;
    }

    @GetMapping("/support")
    public String support() {
        return "redirect:/stores?support=open";
    }

    @GetMapping("/compare")
    public String compare(@RequestParam(required = false) String tab,
                          HttpSession session, @ModelAttribute("currentUser") UserPrincipal user,
                          @ModelAttribute("currentStore") Store currentStore, Model model) {
        populateCompareWishlist(session, user, currentStore, model, normalizeCompareWishlistTab(tab, "COMPARE"));
        return "product/compare-wishlist";
    }

    @GetMapping("/wishlist")
    public String wishlist(@RequestParam(required = false) String tab,
                           HttpSession session, @ModelAttribute("currentUser") UserPrincipal user,
                           @ModelAttribute("currentStore") Store currentStore, Model model) {
        populateCompareWishlist(session, user, currentStore, model, normalizeCompareWishlistTab(tab, "WISHLIST"));
        return "product/compare-wishlist";
    }

    private String normalizeCompareWishlistTab(String tab, String defaultTab) {
        if (!StringUtils.hasText(tab)) {
            return defaultTab;
        }
        String upper = tab.trim().toUpperCase(java.util.Locale.ROOT);
        if ("COMPARE".equals(upper) || "WISHLIST".equals(upper) || "ALL".equals(upper)) {
            return upper;
        }
        return defaultTab;
    }

    private void populateCompareWishlist(HttpSession session, UserPrincipal user, Store currentStore, Model model, String tab) {
        Long storeId = currentStore != null ? currentStore.getId() : null;
        List<Product> compareItems = commerceService.getCompareProducts(session);
        List<Long> compareIds = compareItems.stream().map(Product::getId).toList();
        Map<Long, String> firstVariantSku = commerceService.findFirstActiveVariantSkuByProduct(compareIds);
        Map<Long, String> skuByProduct = new java.util.HashMap<>();
        for (Product p : compareItems) {
            skuByProduct.put(p.getId(), firstVariantSku.getOrDefault(p.getId(), p.getSku()));
        }
        model.addAttribute("activeTab", tab);
        model.addAttribute("compareItems", compareItems);
        model.addAttribute("compareCategory", compareItems.isEmpty() ? null : compareItems.get(0).getCategory());
        model.addAttribute("sameCategoryCompareCandidates", commerceService.listSameCategoryCompareCandidates(compareItems));
        model.addAttribute("compareSpecGroups", commerceService.buildCompareSpecGroups(compareItems));
        model.addAttribute("skuByProduct", skuByProduct);
        model.addAttribute("wishlistItems", commerceService.getWishlistProducts(session, user));
        model.addAttribute("stockByProduct", commerceService.getStockByProduct(storeId));
    }

    @PostMapping(value = "/compare/toggle", headers = "X-Requested-With=XMLHttpRequest")
    @ResponseBody
    public Map<String, Object> toggleCompareAjax(@RequestParam Long productId, HttpSession session) {
        CommerceService.ToggleResult res = commerceService.toggleCompare(session, productId);
        List<Product> items = commerceService.getCompareProducts(session);
        Long categoryId = (!items.isEmpty() && items.get(0).getCategory() != null)
                ? items.get(0).getCategory().getId() : null;
        String categoryName = (!items.isEmpty() && items.get(0).getCategory() != null)
                ? items.get(0).getCategory().getName() : "";
        String msg = switch (res) {
            case ADDED -> "Đã thêm sản phẩm vào danh sách so sánh.";
            case REMOVED -> "Đã bỏ sản phẩm khỏi danh sách so sánh.";
            case FULL -> "Chỉ so sánh được tối đa 4 sản phẩm. Hãy bỏ bớt một sản phẩm trước.";
            case CATEGORY_MISMATCH -> "Chỉ so sánh được các sản phẩm cùng loại (" + categoryName
                    + "). Hãy bỏ sản phẩm đang so sánh trước khi chọn loại khác.";
            case NOT_FOUND -> "Sản phẩm không tồn tại hoặc đã ngừng kinh doanh.";
        };
        List<Map<String, Object>> dtoItems = items.stream().map(p -> {
            Map<String, Object> m = new java.util.LinkedHashMap<>();
            m.put("id", p.getId());
            m.put("name", p.getName());
            m.put("slug", p.getSlug());
            m.put("imageUrl", p.getImageUrl());
            m.put("categoryId", p.getCategory() != null ? p.getCategory().getId() : null);
            m.put("categoryName", p.getCategory() != null ? p.getCategory().getName() : "");
            return m;
        }).toList();
        Map<String, Object> body = new java.util.LinkedHashMap<>();
        body.put("result", res.name());
        body.put("message", msg);
        body.put("categoryId", categoryId);
        body.put("categoryName", categoryName);
        body.put("items", dtoItems);
        return body;
    }

    @PostMapping("/compare/toggle")
    public String toggleCompare(@RequestParam Long productId,
                                @RequestParam(required = false) String returnTab,
                                HttpSession session, HttpServletRequest req, RedirectAttributes ra) {
        switch (commerceService.toggleCompare(session, productId)) {
            case ADDED -> ra.addFlashAttribute("message", "Đã thêm sản phẩm vào danh sách so sánh.");
            case REMOVED -> ra.addFlashAttribute("message", "Đã bỏ sản phẩm khỏi danh sách so sánh.");
            case FULL -> ra.addFlashAttribute("error", "Chỉ so sánh được tối đa 4 sản phẩm. Hãy bỏ bớt một sản phẩm trước.");
            case CATEGORY_MISMATCH -> {
                List<Product> existing = commerceService.getCompareProducts(session);
                String catName = (!existing.isEmpty() && existing.get(0).getCategory() != null)
                        ? existing.get(0).getCategory().getName() : "hiện tại";
                ra.addFlashAttribute("error", "Chỉ so sánh được các sản phẩm cùng loại (" + catName
                        + "). Hãy bỏ sản phẩm đang so sánh trước khi chọn loại khác.");
            }
            case NOT_FOUND -> ra.addFlashAttribute("error", "Sản phẩm không tồn tại hoặc đã ngừng kinh doanh.");
        }
        return resolveCompareWishlistRedirect(req, returnTab, "/compare");
    }

    @PostMapping("/wishlist/toggle")
    public String toggleWishlist(@RequestParam Long productId,
                                 @RequestParam(required = false) String returnTab,
                                 HttpSession session,
                                 @ModelAttribute("currentUser") UserPrincipal user, HttpServletRequest req, RedirectAttributes ra) {
        switch (commerceService.toggleWishlist(session, user, productId)) {
            case ADDED -> ra.addFlashAttribute("message", "Đã lưu sản phẩm vào danh sách yêu thích.");
            case REMOVED -> ra.addFlashAttribute("message", "Đã bỏ khỏi danh sách yêu thích.");
            default -> ra.addFlashAttribute("error", "Sản phẩm không tồn tại hoặc đã ngừng kinh doanh.");
        }
        return resolveCompareWishlistRedirect(req, returnTab, "/wishlist");
    }

    private String resolveCompareWishlistRedirect(HttpServletRequest req, String returnTab, String ownPath) {
        if (StringUtils.hasText(returnTab)) {
            if ("ALL".equalsIgnoreCase(returnTab.trim())) {
                return "redirect:" + ownPath + "?tab=ALL";
            }
            return "redirect:" + ownPath;
        }
        String referer = req.getHeader("Referer");
        if (StringUtils.hasText(referer)) {
            try {
                String path = java.net.URI.create(referer).getRawPath();
                if ("/compare".equals(path) || "/wishlist".equals(path)) {
                    return "redirect:" + ownPath;
                }
            } catch (IllegalArgumentException ignored) {}
        }
        return safeRedirectBack(req, ownPath);
    }

    private boolean warnAboutRemovedItems(HttpSession session, RedirectAttributes ra) {
        List<String> removed = commerceService.pruneCart(session);
        if (removed.isEmpty()) return false;
        ra.addFlashAttribute("error", "Đã gỡ khỏi giỏ vì ngừng bán: " + String.join(", ", removed) + ".");
        return true;
    }

    @GetMapping("/cart")
    public String cart(HttpSession session, @ModelAttribute("currentStore") Store currentStore, Model model, RedirectAttributes ra) {
        if (warnAboutRemovedItems(session, ra)) return "redirect:/cart";
        Long storeId = currentStore != null ? currentStore.getId() : null;
        List<CommerceService.CartLine> lines = commerceService.getCartLines(session, storeId);
        long subtotal = lines.stream().mapToLong(CommerceService.CartLine::lineTotal).sum();
        Optional<Voucher> v = commerceService.previewAppliedVoucher(session, lines);
        long discount = v.map(voucher -> commerceService.calculateDiscount(voucher, lines)).orElse(0L);
        String voucherCode = v.map(Voucher::getCode).orElse("");

        model.addAttribute("cartLines", lines);
        model.addAttribute("savedItems", commerceService.getSavedForLater(session));
        model.addAttribute("subtotalFormatted", Product.formatVnd(subtotal));
        model.addAttribute("discountAmount", discount);
        model.addAttribute("discountFormatted", Product.formatVnd(discount));
        model.addAttribute("totalFormatted", Product.formatVnd(Math.max(0L, subtotal - discount)));
        model.addAttribute("appliedVoucher", voucherCode);
        model.addAttribute("voucherCondition", v.map(Voucher::getConditionLabel).orElse(""));
        model.addAttribute("availableVouchers", commerceService.listCustomerAvailableVouchers());
        return "cart/index";
    }

    @PostMapping("/cart/add")
    public String addToCart(@RequestParam Long productId, @RequestParam(required = false) Long variantId,
                            @RequestParam(defaultValue = "1") int quantity,
                            @RequestParam(defaultValue = "false") boolean buyNow,
                            @ModelAttribute("currentStore") Store currentStore,
                            HttpSession session, HttpServletRequest req, RedirectAttributes ra) {
        if (variantId == null && !commerceService.listActiveProductVariants(productId).isEmpty()) {
            Optional<Product> product = commerceService.findActiveProduct(productId);
            if (product.isPresent()) {
                return "redirect:/products/" + product.get().getSlug() + "?chooseVariant=true";
            }
        }
        if (commerceService.findActiveProduct(productId).isPresent()
                && commerceService.getStockByProduct(currentStore != null ? currentStore.getId() : null)
                        .getOrDefault(productId, 0) <= 0) {
            ra.addFlashAttribute("error", currentStore != null
                    ? "Sản phẩm đã hết hàng tại " + currentStore.getName() + ". Hãy chọn chi nhánh khác."
                    : "Sản phẩm đã hết hàng tại mọi chi nhánh.");
            return safeRedirectBack(req, "/cart");
        }
        boolean added = commerceService.addToCart(session, productId, variantId, quantity);
        if (!added) {
            ra.addFlashAttribute("error", "Không thể thêm sản phẩm (sản phẩm không tồn tại, đã ngừng kinh doanh hoặc số lượng không hợp lệ).");
            return safeRedirectBack(req, "/cart");
        }
        if (buyNow) return "redirect:/checkout";
        ra.addFlashAttribute("message", "Đã thêm sản phẩm vào giỏ hàng.");
        return safeRedirectBack(req, "/cart");
    }

    @PostMapping("/cart/update")
    public String updateCart(@RequestParam Long productId, @RequestParam(required = false) Long variantId,
                             @RequestParam int quantity, HttpSession session) {
        commerceService.updateCartQty(session, productId, variantId, quantity);
        return "redirect:/cart";
    }

    @PostMapping("/cart/remove")
    public String removeFromCart(@RequestParam Long productId, @RequestParam(required = false) Long variantId, HttpSession session) {
        commerceService.removeFromCart(session, productId, variantId);
        return "redirect:/cart";
    }

    @PostMapping("/cart/save-later")
    public String saveForLater(@RequestParam Long productId, @RequestParam(required = false) Long variantId,
                               HttpSession session, RedirectAttributes ra) {
        commerceService.saveCartItemForLater(session, productId, variantId);
        ra.addFlashAttribute("message", "Đã chuyển sản phẩm sang mục Để dành mua sau.");
        return "redirect:/cart";
    }

    @PostMapping("/cart/voucher")
    public String applyVoucher(@RequestParam(required = false) String code,
                               @RequestParam(defaultValue = "false") boolean remove,
                               HttpSession session,
                               @ModelAttribute("currentStore") Store currentStore, RedirectAttributes ra) {
        List<CommerceService.CartLine> lines = commerceService.getCartLines(session, currentStore != null ? currentStore.getId() : null);
        if (!StringUtils.hasText(code)) {
            if (remove || commerceService.previewAppliedVoucher(session, lines).isPresent()) {
                commerceService.applyVoucherToSession(session, "", lines);
                ra.addFlashAttribute("message", "Đã gỡ mã giảm giá.");
            } else {
                ra.addFlashAttribute("error", "Vui lòng nhập mã giảm giá trước khi áp dụng.");
            }
            return "redirect:/cart";
        }
        Optional<Voucher> applied = commerceService.applyVoucherToSession(session, code, lines);
        if (applied.isPresent()) {
            ra.addFlashAttribute("message", "Đã áp dụng mã " + applied.get().getCode() + " (" + applied.get().getDiscountLabel() + "). "
                    + applied.get().getConditionLabel());
        } else {
            ra.addFlashAttribute("error", "Mã giảm giá không hợp lệ, đã hết hạn, hết lượt, chưa đủ giá trị tối thiểu hoặc không áp dụng cho sản phẩm trong giỏ.");
        }
        return "redirect:/cart";
    }

    @GetMapping("/checkout")
    public String checkout(
            HttpSession session,
            @ModelAttribute("currentStore") Store currentStore,
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            Model model,
            RedirectAttributes ra
    ) {
        if (warnAboutRemovedItems(session, ra)) return "redirect:/cart";
        Long storeId = currentStore != null ? currentStore.getId() : null;
        List<CommerceService.CartLine> lines = commerceService.getCartLines(session, storeId);
        long subtotal = lines.stream().mapToLong(CommerceService.CartLine::lineTotal).sum();
        Optional<Voucher> v = commerceService.previewAppliedVoucher(session, lines);
        long discount = v.map(voucher -> commerceService.calculateDiscount(voucher, lines)).orElse(0L);
        String voucherCode = v.map(Voucher::getCode).orElse("");

        String checkoutPhone = "";
        String checkoutAddress = "";
        if (currentUser != null && currentUser.id() != null) {
            User dbUser = userRepository.findById(currentUser.id()).orElse(null);
            List<UserAddress> addrs = addressService.listUserAddresses(currentUser.id());
            if (dbUser != null && StringUtils.hasText(dbUser.getPhone())) {
                checkoutPhone = dbUser.getPhone();
            } else if (!addrs.isEmpty() && StringUtils.hasText(addrs.get(0).getPhone())) {
                checkoutPhone = addrs.get(0).getPhone();
            }
            if (!addrs.isEmpty()) {
                checkoutAddress = addrs.get(0).getAddressLine() + ", " + addrs.get(0).getCity();
            }
        }

        model.addAttribute("cartLines", lines);
        model.addAttribute("stores", commerceService.listActiveStores());
        model.addAttribute("subtotalFormatted", Product.formatVnd(subtotal));
        model.addAttribute("discountAmount", discount);
        model.addAttribute("discountFormatted", Product.formatVnd(discount));
        model.addAttribute("totalFormatted", Product.formatVnd(Math.max(0L, subtotal - discount)));
        model.addAttribute("appliedVoucher", voucherCode);
        model.addAttribute("voucherCondition", v.map(Voucher::getConditionLabel).orElse(""));
        model.addAttribute("checkoutPhone", checkoutPhone);
        model.addAttribute("checkoutAddress", checkoutAddress);
        model.addAttribute("checkoutToken", commerceService.issueCheckoutToken(session));
        return "order/checkout";
    }

    @PostMapping("/checkout")
    public String submitCheckout(
            @RequestParam(required = false) Long storeId,
            @RequestParam(required = false) String customerName,
            @RequestParam(required = false) String customerPhone,
            @RequestParam(required = false) String customerEmail,
            @RequestParam(required = false) String shippingAddress,
            @RequestParam(defaultValue = "PICKUP") String fulfillmentType,
            @RequestParam(defaultValue = "VNPAY") String paymentMethod,
            @RequestParam(required = false) String voucherCode,
            @RequestParam(required = false) String checkoutToken,
            HttpSession session,
            @ModelAttribute("currentUser") UserPrincipal user,
            RedirectAttributes ra
    ) {
        synchronized (WebUtils.getSessionMutex(session)) {
            if (!StringUtils.hasText(checkoutToken)) {
                ra.addFlashAttribute("error", "Phiên đặt hàng không hợp lệ hoặc đã hết hạn. Vui lòng kiểm tra lại và đặt hàng.");
                return commerceService.getCartCount(session) > 0 ? "redirect:/checkout" : "redirect:/cart";
            }
            try {
                ShopOrder order = commerceService.placeOrder(
                        session, user, storeId, customerName, customerPhone, customerEmail,
                        shippingAddress, fulfillmentType, paymentMethod, voucherCode, checkoutToken);
                return "redirect:/order/success?orderCode=" + order.getOrderCode();
            } catch (IllegalArgumentException ex) {
                ra.addFlashAttribute("error", ex.getMessage());
                return commerceService.getCartCount(session) > 0 ? "redirect:/checkout" : "redirect:/cart";
            }
        }
    }

    @GetMapping("/order/success")
    public String orderSuccess(
            @RequestParam(required = false) String orderCode,
            @ModelAttribute("currentUser") UserPrincipal user,
            HttpServletRequest req,
            HttpServletResponse response,
            Model model
    ) {
        Optional<ShopOrder> opt = commerceService.getAuthorizedOrderByCode(orderCode, user);
        if (opt.isEmpty()) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("errorMessage", "Không tìm thấy đơn hàng hoặc mã đơn hàng không hợp lệ.");
            return "error/404";
        }
        ShopOrder order = opt.get();
        boolean paymentPending = commerceService.isVnpayPaymentPending(order);
        model.addAttribute("order", order);
        model.addAttribute("orderCode", order.getOrderCode());
        model.addAttribute("paymentPending", paymentPending);
        if (paymentPending) {
            commerceService.buildVnpayUrlForOrder(order, req.getRemoteAddr())
                    .ifPresent(url -> model.addAttribute("vnpayPayUrl", url));
        }
        return "order/success";
    }

    @GetMapping("/orders/{orderCode}/pay")
    public String payOrderViaVnpay(
            @PathVariable String orderCode,
            @ModelAttribute("currentUser") UserPrincipal user,
            HttpServletRequest req,
            HttpServletResponse response,
            Model model,
            RedirectAttributes ra
    ) {
        Optional<ShopOrder> opt = commerceService.getAuthorizedOrderByCode(orderCode, user);
        if (opt.isEmpty()) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("errorMessage", "Không tìm thấy đơn hàng cần thanh toán.");
            return "error/404";
        }
        ShopOrder order = opt.get();
        if (!commerceService.isVnpayPaymentPending(order)) {
            ra.addFlashAttribute("message", "Đơn hàng này đã thanh toán hoặc không áp dụng thanh toán trực tuyến VNPay.");
            return "redirect:/order/success?orderCode=" + order.getOrderCode();
        }
        Optional<String> payUrl = commerceService.buildVnpayUrlForOrder(order, req.getRemoteAddr());
        if (payUrl.isEmpty()) {
            ra.addFlashAttribute("error", "Cổng thanh toán VNPay chưa được cấu hình mã định danh website. Đơn hàng đang ở trạng thái chờ thanh toán.");
            return "redirect:/order/success?orderCode=" + order.getOrderCode();
        }
        return "redirect:" + payUrl.get();
    }

    @GetMapping("/payments/vnpay/return")
    public String vnpayReturn(
            @RequestParam Map<String, String> allParams,
            @ModelAttribute("currentUser") UserPrincipal user,
            HttpServletRequest req,
            HttpServletResponse response,
            Model model
    ) {
        CommerceService.VnpayReturnResult result = commerceService.processVnpayReturn(allParams, user);
        if (!result.validSignature()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("errorMessage", result.message());
            return "error/400";
        }
        if (!result.paymentSuccess()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            model.addAttribute("paymentFailed", true);
            model.addAttribute("paymentPending", commerceService.isVnpayPaymentPending(result.order()));
            model.addAttribute("errorMessage", result.message());
            model.addAttribute("order", result.order());
            model.addAttribute("orderCode", result.order() != null ? result.order().getOrderCode() : "");
            if (result.order() != null) {
                commerceService.buildVnpayUrlForOrder(result.order(), req.getRemoteAddr())
                        .ifPresent(url -> model.addAttribute("vnpayPayUrl", url));
            }
            return "order/success";
        }
        if (result.order() == null) {
            return "redirect:/order/success?orderCode=" + allParams.get("vnp_TxnRef");
        }
        model.addAttribute("order", result.order());
        model.addAttribute("orderCode", result.order().getOrderCode());
        model.addAttribute("paymentPending", false);
        model.addAttribute("message", result.message());
        return "order/success";
    }

    @GetMapping("/orders")
    public String orders(@ModelAttribute("currentUser") UserPrincipal user, Model model) {
        model.addAttribute("orders", commerceService.listCustomerOrders(user));
        return "order/list";
    }

    @PostMapping("/orders/{id}/cancel")
    public String cancelOrder(@PathVariable Long id,
            @ModelAttribute(value = "currentUser", binding = false) UserPrincipal user,
            RedirectAttributes ra) {
        try {
            commerceService.cancelMyOrder(id, user);
            ra.addFlashAttribute("message", "Đã hủy đơn hàng.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/orders";
    }

    @PostMapping("/orders/{id}/reorder")
    public String reorder(@PathVariable Long id, HttpSession session,
            @ModelAttribute(value = "currentUser", binding = false) UserPrincipal user,
            @ModelAttribute(value = "currentStore", binding = false) Store store,
            RedirectAttributes ra) {
        try {
            String message = commerceService.reorder(id, user, store == null ? null : store.getId(), session);
            ra.addFlashAttribute("message", message);
            return "redirect:/cart";
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
            return "redirect:/orders";
        }
    }

    @PostMapping("/orders/{id}/return")
    public String requestReturn(
            @PathVariable Long id,
            @RequestParam String reason,
            @ModelAttribute("currentUser") UserPrincipal user,
            RedirectAttributes ra
    ) {
        try {
            commerceService.createReturnRequest(id, user, reason);
            ra.addFlashAttribute("message", "Đã gửi yêu cầu đổi trả 7 ngày tới chi nhánh phục vụ.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/orders";
    }

    private String safeRedirectBack(HttpServletRequest req, String fallback) {
        String referer = req.getHeader("Referer");
        if (StringUtils.hasText(referer)) {
            try {
                java.net.URI uri = java.net.URI.create(referer);
                String path = uri.getRawPath();
                if (StringUtils.hasText(path) && path.startsWith("/") && !path.startsWith("//")
                        && !path.contains("\r") && !path.contains("\n")) {
                    String rawQuery = uri.getRawQuery();
                    if (StringUtils.hasText(rawQuery) && !rawQuery.contains("\r") && !rawQuery.contains("\n")) {
                        return "redirect:" + path + "?" + rawQuery;
                    }
                    return "redirect:" + path;
                }
            } catch (IllegalArgumentException ignored) {}
        }
        return "redirect:" + fallback;
    }
}
