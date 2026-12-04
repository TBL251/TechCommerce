package com.techcommerce.common;

import com.techcommerce.auth.JwtService;
import com.techcommerce.catalog.Product;
import com.techcommerce.catalog.ProductRepository;
import com.techcommerce.catalog.ProductVariant;
import com.techcommerce.catalog.StorefrontProductController;
import com.techcommerce.store.InventoryService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Controller
public class HealthController {

    private final ProductRepository productRepository;
    private final InventoryService inventoryService;

    public HealthController(ProductRepository productRepository, InventoryService inventoryService) {
        this.productRepository = productRepository;
        this.inventoryService = inventoryService;
    }

    @GetMapping("/")
    public String home(HttpServletRequest request, Model model) {
        model.addAttribute("appName", "TechCommerce");

        Long selectedStoreId = JwtService.readCookie(request, "SELECTED_STORE_ID")
                .map(val -> {
                    try {
                        return Long.parseLong(val.trim());
                    } catch (NumberFormatException ignored) {
                        return null;
                    }
                })
                .orElse(null);

        List<Product> featuredProducts = productRepository.findTop8ByActiveTrueOrderByFeaturedDescCreatedAtDesc();
        Map<Long, Integer> productStockMap = new LinkedHashMap<>();
        for (Product p : featuredProducts) {
            ProductVariant def = p.getDefaultVariant();
            if (def != null) {
                int stock = selectedStoreId != null
                        ? inventoryService.getQuantity(selectedStoreId, def.getId())
                        : inventoryService.getTotalChainQuantity(def.getId());
                productStockMap.put(p.getId(), stock);
            } else {
                productStockMap.put(p.getId(), 0);
            }
        }

        List<Product> recentlyViewed = new ArrayList<>();
        String recentCookie = JwtService.readCookie(request, StorefrontProductController.RECENTLY_VIEWED_COOKIE).orElse(null);
        for (Long id : StorefrontProductController.parseIdListCookie(recentCookie)) {
            productRepository.findById(id)
                    .filter(Product::isActive)
                    .ifPresent(recentlyViewed::add);
        }

        model.addAttribute("featuredProducts", featuredProducts);
        model.addAttribute("productStockMap", productStockMap);
        model.addAttribute("recentlyViewedProducts", recentlyViewed);
        return "health";
    }

    @GetMapping("/health-jsp")
    public String healthJsp(Model model) {
        model.addAttribute("appName", "TechCommerce");
        return "health";
    }

    @GetMapping("/api/health")
    @ResponseBody
    public ResponseEntity<Map<String, String>> apiHealth() {
        return ResponseEntity.ok(Map.of("status", "UP"));
    }
}
