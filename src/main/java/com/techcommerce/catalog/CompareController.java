package com.techcommerce.catalog;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Controller
@RequestMapping("/compare")
public class CompareController {

    public static final String COMPARE_COOKIE = "COMPARE_IDS";
    public static final int MAX_COMPARE_ITEMS = 3;
    private static final int COOKIE_MAX_AGE = 60 * 60 * 24 * 14; // 14 days

    private final ProductRepository productRepository;
    private final ObjectMapper objectMapper;

    public CompareController(ProductRepository productRepository, ObjectMapper objectMapper) {
        this.productRepository = productRepository;
        this.objectMapper = objectMapper;
    }

    @GetMapping
    public String comparePage(
            @RequestParam(name = "ids", required = false) String queryIds,
            HttpServletRequest request,
            Model model
    ) {
        List<Long> ids = (queryIds != null && !queryIds.isBlank())
                ? StorefrontProductController.parseIdListCookie(queryIds)
                : StorefrontProductController.parseIdListCookie(readCookie(request, COMPARE_COOKIE));

        if (ids.size() > MAX_COMPARE_ITEMS) {
            ids = ids.subList(0, MAX_COMPARE_ITEMS);
        }

        List<Product> products = new ArrayList<>();
        Map<Long, Map<String, String>> specsByProductId = new LinkedHashMap<>();
        Set<String> allSpecKeys = new LinkedHashSet<>();

        for (Long id : ids) {
            productRepository.findById(id)
                    .filter(Product::isActive)
                    .ifPresent(p -> {
                        products.add(p);
                        Map<String, String> specs = parseSpecs(p.getSpecsJson());
                        specsByProductId.put(p.getId(), specs);
                        allSpecKeys.addAll(specs.keySet());
                    });
        }

        model.addAttribute("compareProducts", products);
        model.addAttribute("specsByProductId", specsByProductId);
        model.addAttribute("allSpecKeys", allSpecKeys);
        return "catalog/compare";
    }

    @PostMapping("/add")
    public String addToCompare(
            @RequestParam Long productId,
            HttpServletRequest request,
            HttpServletResponse response,
            RedirectAttributes redirectAttributes
    ) {
        List<Long> ids = StorefrontProductController.parseIdListCookie(readCookie(request, COMPARE_COOKIE));
        if (!ids.contains(productId)) {
            if (ids.size() >= MAX_COMPARE_ITEMS) {
                redirectAttributes.addFlashAttribute("error", "Bảng so sánh hỗ trợ tối đa 3 sản phẩm cùng lúc.");
                return "redirect:/compare";
            }
            ids.add(productId);
        }
        writeCompareCookie(response, ids);
        redirectAttributes.addFlashAttribute("message", "Đã thêm sản phẩm vào bảng so sánh cấu hình.");
        return "redirect:/compare";
    }

    @PostMapping("/remove")
    public String removeFromCompare(
            @RequestParam Long productId,
            HttpServletRequest request,
            HttpServletResponse response
    ) {
        List<Long> ids = StorefrontProductController.parseIdListCookie(readCookie(request, COMPARE_COOKIE));
        ids.remove(productId);
        writeCompareCookie(response, ids);
        return "redirect:/compare";
    }

    @PostMapping("/clear")
    public String clearCompare(HttpServletResponse response) {
        writeCompareCookie(response, List.of());
        return "redirect:/compare";
    }

    private Map<String, String> parseSpecs(String specsJson) {
        if (specsJson == null || specsJson.isBlank()) {
            return Map.of();
        }
        try {
            return objectMapper.readValue(specsJson, new TypeReference<LinkedHashMap<String, String>>() {});
        } catch (Exception ignored) {
            return Map.of();
        }
    }

    private static void writeCompareCookie(HttpServletResponse response, List<Long> ids) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) sb.append('-');
            sb.append(ids.get(i));
        }
        Cookie cookie = new Cookie(COMPARE_COOKIE, sb.toString());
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
