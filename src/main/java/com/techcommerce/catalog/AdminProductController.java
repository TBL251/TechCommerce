package com.techcommerce.catalog;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;

@Controller
@RequestMapping("/admin/catalog")
public class AdminProductController {

    private final ProductService productService;

    public AdminProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping
    public String index(Model model) {
        model.addAttribute("categories", productService.listAllCategories());
        model.addAttribute("brands", productService.listAllBrands());
        model.addAttribute("products", productService.listAllProducts());
        return "admin/catalog/index";
    }

    @GetMapping("/new")
    public String newProductForm(Model model) {
        model.addAttribute("categories", productService.listActiveCategories());
        model.addAttribute("brands", productService.listActiveBrands());
        return "admin/catalog/product-form";
    }

    @PostMapping("/products")
    public String createProduct(
            @RequestParam Long categoryId,
            @RequestParam Long brandId,
            @RequestParam String name,
            @RequestParam(required = false) String slug,
            @RequestParam(required = false) String shortDescription,
            @RequestParam(required = false) String description,
            @RequestParam(required = false) String specsJson,
            @RequestParam(defaultValue = "false") boolean featured,
            @RequestParam(required = false) MultipartFile thumbnailFile,
            @RequestParam(required = false) String defaultSku,
            @RequestParam(required = false) String defaultVariantName,
            @RequestParam(required = false) String defaultColor,
            @RequestParam(required = false) String defaultStorage,
            @RequestParam(required = false) BigDecimal defaultPrice,
            @RequestParam(required = false) BigDecimal defaultOriginalPrice,
            RedirectAttributes redirectAttributes
    ) {
        try {
            Product created = productService.createProduct(
                    categoryId, brandId, name, slug, shortDescription, description, specsJson,
                    featured, thumbnailFile,
                    defaultSku, defaultVariantName, defaultColor, defaultStorage, defaultPrice, defaultOriginalPrice
            );
            redirectAttributes.addFlashAttribute("message", "Đã tạo sản phẩm " + created.getName());
            return "redirect:/admin/catalog/" + created.getId() + "/edit";
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
            return "redirect:/admin/catalog/new";
        }
    }

    @GetMapping("/{id}/edit")
    public String editProductForm(@PathVariable Long id, Model model, RedirectAttributes redirectAttributes) {
        try {
            Product product = productService.getProductById(id);
            model.addAttribute("product", product);
            model.addAttribute("categories", productService.listAllCategories());
            model.addAttribute("brands", productService.listAllBrands());
            return "admin/catalog/product-form";
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
            return "redirect:/admin/catalog";
        }
    }

    @PostMapping("/{id}")
    public String updateProduct(
            @PathVariable Long id,
            @RequestParam Long categoryId,
            @RequestParam Long brandId,
            @RequestParam String name,
            @RequestParam(required = false) String slug,
            @RequestParam(required = false) String shortDescription,
            @RequestParam(required = false) String description,
            @RequestParam(required = false) String specsJson,
            @RequestParam(defaultValue = "false") boolean featured,
            @RequestParam(defaultValue = "true") boolean active,
            @RequestParam(required = false) MultipartFile thumbnailFile,
            RedirectAttributes redirectAttributes
    ) {
        try {
            Product updated = productService.updateProduct(
                    id, categoryId, brandId, name, slug, shortDescription, description, specsJson,
                    featured, active, thumbnailFile
            );
            redirectAttributes.addFlashAttribute("message", "Đã cập nhật sản phẩm " + updated.getName());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog/" + id + "/edit";
    }

    @PostMapping("/{id}/toggle")
    public String toggleProduct(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            Product updated = productService.toggleProductActive(id);
            redirectAttributes.addFlashAttribute("message",
                    "Đã " + (updated.isActive() ? "hiển thị" : "ẩn") + " sản phẩm " + updated.getName());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/{id}/variants")
    public String addVariant(
            @PathVariable Long id,
            @RequestParam String sku,
            @RequestParam String variantName,
            @RequestParam(required = false) String color,
            @RequestParam(required = false) String storage,
            @RequestParam BigDecimal price,
            @RequestParam(required = false) BigDecimal originalPrice,
            @RequestParam(required = false) MultipartFile imageFile,
            RedirectAttributes redirectAttributes
    ) {
        try {
            ProductVariant created = productService.addVariant(
                    id, sku, variantName, color, storage, price, originalPrice, imageFile
            );
            redirectAttributes.addFlashAttribute("message", "Đã thêm biến thể SKU " + created.getSku());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog/" + id + "/edit";
    }

    @PostMapping("/{id}/variants/{variantId}")
    public String updateVariant(
            @PathVariable Long id,
            @PathVariable Long variantId,
            @RequestParam BigDecimal price,
            @RequestParam(required = false) BigDecimal originalPrice,
            @RequestParam(defaultValue = "true") boolean active,
            RedirectAttributes redirectAttributes
    ) {
        try {
            ProductVariant updated = productService.updateVariantPriceAndStatus(variantId, price, originalPrice, active);
            redirectAttributes.addFlashAttribute("message", "Đã cập nhật biến thể SKU " + updated.getSku());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog/" + id + "/edit";
    }
}
