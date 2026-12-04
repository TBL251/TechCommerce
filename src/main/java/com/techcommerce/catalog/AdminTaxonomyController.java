package com.techcommerce.catalog;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/admin/catalog")
public class AdminTaxonomyController {

    private final ProductService productService;

    public AdminTaxonomyController(ProductService productService) {
        this.productService = productService;
    }

    // ── Categories ────────────────────────────────────────────────────────────

    @PostMapping("/categories")
    public String createCategory(
            @RequestParam String name,
            @RequestParam(required = false) String slug,
            @RequestParam(required = false) String description,
            RedirectAttributes redirectAttributes
    ) {
        try {
            Category created = productService.createCategory(name, slug, description);
            redirectAttributes.addFlashAttribute("message", "Đã tạo danh mục " + created.getName());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/categories/{id}")
    public String updateCategory(
            @PathVariable Long id,
            @RequestParam String name,
            @RequestParam(required = false) String slug,
            @RequestParam(required = false) String description,
            @RequestParam(defaultValue = "true") boolean active,
            RedirectAttributes redirectAttributes
    ) {
        try {
            Category updated = productService.updateCategory(id, name, slug, description, active);
            redirectAttributes.addFlashAttribute("message", "Đã cập nhật danh mục " + updated.getName());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/categories/{id}/delete")
    public String deleteCategory(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            boolean hardDeleted = productService.deleteOrDeactivateCategory(id);
            redirectAttributes.addFlashAttribute("message",
                    hardDeleted
                            ? "Đã xóa danh mục #" + id
                            : "Danh mục đã có sản phẩm nên được chuyển sang trạng thái Ẩn.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    // ── Brands ────────────────────────────────────────────────────────────────

    @PostMapping("/brands")
    public String createBrand(
            @RequestParam String name,
            @RequestParam(required = false) String slug,
            @RequestParam(required = false) String logoUrl,
            RedirectAttributes redirectAttributes
    ) {
        try {
            Brand created = productService.createBrand(name, slug, logoUrl);
            redirectAttributes.addFlashAttribute("message", "Đã tạo thương hiệu " + created.getName());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/brands/{id}")
    public String updateBrand(
            @PathVariable Long id,
            @RequestParam String name,
            @RequestParam(required = false) String slug,
            @RequestParam(required = false) String logoUrl,
            @RequestParam(defaultValue = "true") boolean active,
            RedirectAttributes redirectAttributes
    ) {
        try {
            Brand updated = productService.updateBrand(id, name, slug, logoUrl, active);
            redirectAttributes.addFlashAttribute("message", "Đã cập nhật thương hiệu " + updated.getName());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/brands/{id}/delete")
    public String deleteBrand(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            boolean hardDeleted = productService.deleteOrDeactivateBrand(id);
            redirectAttributes.addFlashAttribute("message",
                    hardDeleted
                            ? "Đã xóa thương hiệu #" + id
                            : "Thương hiệu đã có sản phẩm nên được chuyển sang trạng thái Ẩn.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }
}
