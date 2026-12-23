package com.techcommerce.auth;

import com.techcommerce.commerce.CommerceService;
import com.techcommerce.common.validation.ValidationUtils;
import com.techcommerce.store.StoreRepository;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
public class AdminUserController {

    private final UserService userService;
    private final StoreRepository storeRepository;
    private final CommerceService commerceService;

    public AdminUserController(UserService userService, StoreRepository storeRepository, CommerceService commerceService) {
        this.userService = userService;
        this.storeRepository = storeRepository;
        this.commerceService = commerceService;
    }

    @GetMapping({"/admin", "/admin/dashboard"})
    public String dashboard(@ModelAttribute("currentUser") UserPrincipal currentUser, Model model) {
        var bundle = commerceService.computeDashboardBundle(currentUser);
        model.addAttribute("stores", commerceService.listManageableStores(currentUser));
        model.addAttribute("stats", bundle.stats());
        model.addAttribute("report", bundle.report());
        return "admin/dashboard";
    }

    @GetMapping("/admin/dashboard/export.csv")
    public ResponseEntity<String> exportCsv(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @RequestParam(required = false) Long storeId
    ) {
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=techcommerce-revenue.csv")
                .contentType(MediaType.parseMediaType("text/csv; charset=UTF-8"))
                .body(commerceService.buildRevenueCsv(currentUser, storeId));
    }

    @GetMapping("/admin/users")
    public String listUsers(Model model) {
        model.addAttribute("users", userService.listAllUsers());
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        return "admin/users/list";
    }

    @PostMapping("/admin/users/staff")
    public String createStaff(
            @RequestParam String fullName,
            @RequestParam String email,
            @RequestParam(required = false) String phone,
            @RequestParam String password,
            @RequestParam(required = false) Long storeId,
            RedirectAttributes redirectAttributes
    ) {
        try {
            if (StringUtils.hasText(phone) && !ValidationUtils.isValidVietnamPhone(phone)) {
                throw new IllegalArgumentException("Số điện thoại nhân viên không hợp lệ (gồm 10-11 chữ số bắt đầu bằng 0).");
            }
            String normPhone = StringUtils.hasText(phone) ? ValidationUtils.normalizePhone(phone) : null;
            userService.createStaff(fullName, email, normPhone, password, storeId);
            redirectAttributes.addFlashAttribute("message", "Đã tạo tài khoản nhân viên chi nhánh (STAFF).");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/users";
    }

    @PostMapping("/admin/users/{id}/toggle-status")
    public String toggleStatus(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @PathVariable Long id,
            RedirectAttributes redirectAttributes
    ) {
        try {
            User updated = userService.toggleUserEnabled(currentUser != null ? currentUser.id() : null, id);
            redirectAttributes.addFlashAttribute("message",
                    "Đã " + (updated.isEnabled() ? "mở khóa" : "khóa") + " tài khoản " + updated.getEmail());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/users";
    }
}
