package com.techcommerce.common;

import com.techcommerce.commerce.CommerceDataSeeder;
import com.techcommerce.commerce.CommerceService;
import com.techcommerce.store.Store;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Map;

@Controller
public class HealthController {

    private final CommerceService commerceService;

    public HealthController(CommerceService commerceService) {
        this.commerceService = commerceService;
    }

    @GetMapping("/")
    public String home(Model model, @ModelAttribute("currentStore") Store currentStore, HttpServletRequest request) {
        Long storeId = currentStore != null ? currentStore.getId() : null;
        var activeProducts = commerceService.listActiveProducts();
        model.addAttribute("appName", "TechCommerce");
        model.addAttribute("heroImageUrl", CommerceDataSeeder.HERO_IMAGE_URL);
        model.addAttribute("featuredProducts", commerceService.selectFeaturedProducts(activeProducts));
        model.addAttribute("recentProducts", commerceService.selectRecentProducts(activeProducts));
        model.addAttribute("recentlyViewedProducts",
                commerceService.getRecentlyViewedProducts(StorefrontUiController.parseRecentlyViewedCookie(request), null));
        model.addAttribute("stockByProduct", commerceService.getStockByProduct(storeId));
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
