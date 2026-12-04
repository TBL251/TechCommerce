package com.techcommerce.catalog;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.techcommerce.store.InventoryService;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Controller
public class StorefrontProductController {

    public static final String RECENTLY_VIEWED_COOKIE = "RECENTLY_VIEWED";
    private static final int MAX_RECENTLY_VIEWED = 8;
    private static final int RECENTLY_VIEWED_MAX_AGE = 60 * 60 * 24 * 30; // 30 days

    private final ProductService productService;
    private final ProductRepository productRepository;
    private final InventoryService inventoryService;
    private final StoreRepository storeRepository;
    private final ObjectMapper objectMapper;

    public StorefrontProductController(
            ProductService productService,
            ProductRepository productRepository,
            InventoryService inventoryService,
            StoreRepository storeRepository,
            ObjectMapper objectMapper
    ) {
        this.productService = productService;
        this.productRepository = productRepository;
        this.inventoryService = inventoryService;
        this.storeRepository = storeRepository;
        this.objectMapper = objectMapper;
    }

    public record ProductSuggestItem(
            Long id,
            String name,
            String slug,
            String brandName,
            String categoryName,
            BigDecimal price,
            String thumbnailUrl
    ) {}

    @GetMapping("/api/products/suggest")
    @ResponseBody
    public ResponseEntity<List<ProductSuggestItem>> suggest(@RequestParam(name = "q", defaultValue = "") String query) {
        List<Product> matches = productService.suggestProducts(query, 6);
        List<ProductSuggestItem> items = new ArrayList<>(matches.size());
        for (Product p : matches) {
            ProductVariant def = p.getDefaultVariant();
            items.add(new ProductSuggestItem(
                    p.getId(),
                    p.getName(),
                    p.getSlug(),
                    p.getBrand() != null ? p.getBrand().getName() : "",
                    p.getCategory() != null ? p.getCategory().getName() : "",
                    def != null ? def.getPrice() : BigDecimal.ZERO,
                    p.getThumbnailUrl()
            ));
        }
        return ResponseEntity.ok(items);
    }

    @GetMapping("/products")
    public String listProducts(
            @RequestParam(name = "q", required = false) String query,
            @RequestParam(name = "category", required = false) String categorySlug,
            @RequestParam(name = "brand", required = false) String brandSlug,
            @RequestParam(name = "page", defaultValue = "0") int page,
            @RequestParam(name = "size", defaultValue = "12") int size,
            HttpServletRequest request,
            Model model
    ) {
        int safePage = Math.max(0, page);
        int safeSize = Math.min(48, Math.max(1, size));
        Page<Product> productPage = productService.searchActiveProducts(
                query, categorySlug, brandSlug, PageRequest.of(safePage, safeSize)
        );

        Store selectedStore = resolveSelectedStore(request);
        Map<Long, Integer> productStockMap = new LinkedHashMap<>();
        for (Product p : productPage.getContent()) {
            ProductVariant def = p.getDefaultVariant();
            if (def != null) {
                int stock = selectedStore != null
                        ? inventoryService.getQuantity(selectedStore.getId(), def.getId())
                        : inventoryService.getTotalChainQuantity(def.getId());
                productStockMap.put(p.getId(), stock);
            } else {
                productStockMap.put(p.getId(), 0);
            }
        }

        model.addAttribute("productPage", productPage);
        model.addAttribute("products", productPage.getContent());
        model.addAttribute("productStockMap", productStockMap);
        model.addAttribute("categories", productService.listActiveCategories());
        model.addAttribute("brands", productService.listActiveBrands());
        model.addAttribute("selectedCategory", categorySlug);
        model.addAttribute("selectedBrand", brandSlug);
        model.addAttribute("searchQuery", query);
        model.addAttribute("recentlyViewedProducts", loadRecentlyViewedProducts(request, null));
        return "catalog/list";
    }

    @GetMapping("/products/{slug}")
    public String productDetail(
            @PathVariable String slug,
            @RequestParam(name = "variantId", required = false) Long variantId,
            HttpServletRequest request,
            HttpServletResponse response,
            Model model
    ) {
        Product product = productService.getActiveProductBySlug(slug);
        ProductVariant selectedVariant = product.getDefaultVariant();
        if (variantId != null && product.getVariants() != null) {
            for (ProductVariant v : product.getVariants()) {
                if (v.getId().equals(variantId)) {
                    selectedVariant = v;
                    break;
                }
            }
        }

        Store selectedStore = resolveSelectedStore(request);
        Map<Store, Integer> branchStockMap = selectedVariant != null
                ? inventoryService.getBranchStockMap(selectedVariant.getId())
                : Map.of();

        int currentBranchStock = 0;
        if (selectedVariant != null) {
            currentBranchStock = selectedStore != null
                    ? inventoryService.getQuantity(selectedStore.getId(), selectedVariant.getId())
                    : inventoryService.getTotalChainQuantity(selectedVariant.getId());
        }

        List<Long> updatedRecentIds = recordRecentlyViewedCookie(request, response, product.getId());
        List<Product> recentlyViewed = loadRecentlyViewedFromIds(updatedRecentIds, product.getId());
        List<Product> relatedProducts = productRepository
                .findTop4ByCategoryIdAndIdNotAndActiveTrueOrderByCreatedAtDesc(product.getCategory().getId(), product.getId());

        model.addAttribute("product", product);
        model.addAttribute("selectedVariant", selectedVariant);
        model.addAttribute("specsMap", parseSpecsJson(product.getSpecsJson()));
        model.addAttribute("branchStockMap", branchStockMap);
        model.addAttribute("currentBranchStock", currentBranchStock);
        model.addAttribute("lowStockWarning", currentBranchStock >= 1 && currentBranchStock <= 5);
        model.addAttribute("relatedProducts", relatedProducts);
        model.addAttribute("recentlyViewedProducts", recentlyViewed);
        return "catalog/detail";
    }

    public Map<String, String> parseSpecsJson(String specsJson) {
        if (!StringUtils.hasText(specsJson)) {
            return Map.of();
        }
        try {
            return objectMapper.readValue(specsJson, new TypeReference<LinkedHashMap<String, String>>() {});
        } catch (Exception ignored) {
            return Map.of();
        }
    }

    private Store resolveSelectedStore(HttpServletRequest request) {
        String storeIdStr = readCookie(request, "SELECTED_STORE_ID");
        if (!StringUtils.hasText(storeIdStr)) {
            return null;
        }
        try {
            return storeRepository.findById(Long.parseLong(storeIdStr.trim()))
                    .filter(Store::isActive)
                    .orElse(null);
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    private List<Long> recordRecentlyViewedCookie(HttpServletRequest request, HttpServletResponse response, Long productId) {
        List<Long> ids = parseIdListCookie(readCookie(request, RECENTLY_VIEWED_COOKIE));
        ids.remove(productId);
        ids.add(0, productId);
        if (ids.size() > MAX_RECENTLY_VIEWED) {
            ids = new ArrayList<>(ids.subList(0, MAX_RECENTLY_VIEWED));
        }

        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) sb.append('-');
            sb.append(ids.get(i));
        }
        Cookie cookie = new Cookie(RECENTLY_VIEWED_COOKIE, sb.toString());
        cookie.setPath("/");
        cookie.setMaxAge(RECENTLY_VIEWED_MAX_AGE);
        cookie.setHttpOnly(true);
        cookie.setAttribute("SameSite", "Lax");
        response.addCookie(cookie);
        return ids;
    }

    private List<Product> loadRecentlyViewedProducts(HttpServletRequest request, Long excludeId) {
        List<Long> ids = parseIdListCookie(readCookie(request, RECENTLY_VIEWED_COOKIE));
        return loadRecentlyViewedFromIds(ids, excludeId);
    }

    private List<Product> loadRecentlyViewedFromIds(List<Long> ids, Long excludeId) {
        if (ids.isEmpty()) {
            return List.of();
        }
        List<Product> result = new ArrayList<>();
        for (Long id : ids) {
            if (excludeId != null && excludeId.equals(id)) {
                continue;
            }
            productRepository.findById(id)
                    .filter(Product::isActive)
                    .ifPresent(result::add);
        }
        return result;
    }

    public static List<Long> parseIdListCookie(String raw) {
        List<Long> result = new ArrayList<>();
        if (!StringUtils.hasText(raw)) {
            return result;
        }
        for (String part : raw.split("[-,]")) {
            try {
                Long id = Long.parseLong(part.trim());
                if (!result.contains(id)) {
                    result.add(id);
                }
            } catch (NumberFormatException ignored) {
            }
        }
        return result;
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
