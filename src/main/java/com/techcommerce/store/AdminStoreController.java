package com.techcommerce.store;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/admin/stores")
public class AdminStoreController {

    private final StoreService storeService;

    public AdminStoreController(StoreService storeService) {
        this.storeService = storeService;
    }

    @GetMapping
    public String list(Model model) {
        model.addAttribute("stores", storeService.findAllStores());
        return "admin/stores/list";
    }

    @PostMapping
    public String create(
            @RequestParam String code,
            @RequestParam String name,
            @RequestParam String address,
            @RequestParam String city,
            @RequestParam String phone,
            @RequestParam(defaultValue = "08:00 - 21:30") String openingHours,
            @RequestParam(required = false) MultipartFile imageFile,
            RedirectAttributes redirectAttributes
    ) {
        try {
            storeService.createStore(code, name, address, city, phone, openingHours, imageFile);
            redirectAttributes.addFlashAttribute("successMessage", "Đã thêm chi nhánh mới thành công.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/admin/stores";
    }

    @PostMapping("/{id}/update")
    public String update(
            @PathVariable Long id,
            @RequestParam String name,
            @RequestParam String address,
            @RequestParam String city,
            @RequestParam String phone,
            @RequestParam(defaultValue = "08:00 - 21:30") String openingHours,
            @RequestParam(defaultValue = "true") boolean active,
            @RequestParam(required = false) MultipartFile imageFile,
            RedirectAttributes redirectAttributes
    ) {
        try {
            storeService.updateStore(id, name, address, city, phone, openingHours, active, imageFile);
            redirectAttributes.addFlashAttribute("successMessage", "Đã cập nhật chi nhánh thành công.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/admin/stores";
    }

    @PostMapping("/{id}/toggle")
    public String toggle(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            Store updated = storeService.toggleActive(id);
            redirectAttributes.addFlashAttribute("successMessage",
                    "Đã đổi trạng thái chi nhánh " + updated.getCode() + ".");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/admin/stores";
    }
}
