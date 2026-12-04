package com.techcommerce.catalog;

import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;

@Controller
public class AdminVoucherController {

    private final VoucherService voucherService;
    private final StoreRepository storeRepository;

    public AdminVoucherController(VoucherService voucherService, StoreRepository storeRepository) {
        this.voucherService = voucherService;
        this.storeRepository = storeRepository;
    }

    @GetMapping("/admin/vouchers")
    public String list(Model model) {
        model.addAttribute("vouchers", voucherService.listAllVouchers());
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        return "admin/vouchers/list";
    }

    @PostMapping("/admin/vouchers")
    public String create(
            @RequestParam String code,
            @RequestParam String description,
            @RequestParam String discountType,
            @RequestParam BigDecimal discountValue,
            @RequestParam(defaultValue = "0") BigDecimal minOrderAmount,
            @RequestParam(required = false) BigDecimal maxDiscountAmount,
            @RequestParam(required = false) Long storeId,
            @RequestParam(defaultValue = "100") int usageLimit,
            @RequestParam(required = false) String endsAtDate,
            RedirectAttributes redirectAttributes
    ) {
        try {
            Instant startsAt = Instant.now().minus(1, ChronoUnit.MINUTES);
            Instant endsAt = parseEndsAt(endsAtDate);
            Voucher created = voucherService.createVoucher(
                    code, description, discountType, discountValue, minOrderAmount,
                    maxDiscountAmount, storeId, usageLimit, startsAt, endsAt
            );
            redirectAttributes.addFlashAttribute("message", "Đã tạo mã giảm giá " + created.getCode());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/vouchers";
    }

    @PostMapping("/admin/vouchers/{id}/toggle")
    public String toggle(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            Voucher updated = voucherService.toggleVoucherActive(id);
            redirectAttributes.addFlashAttribute("message",
                    "Đã " + (updated.isActive() ? "kích hoạt" : "tạm khóa") + " mã giảm giá " + updated.getCode());
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/vouchers";
    }

    @GetMapping("/api/vouchers/preview")
    @ResponseBody
    public ResponseEntity<VoucherService.VoucherPreviewResult> preview(
            @RequestParam String code,
            @RequestParam(defaultValue = "0") BigDecimal subtotal,
            @RequestParam(required = false) Long storeId,
            HttpServletRequest request
    ) {
        Long effectiveStoreId = storeId != null ? storeId : readSelectedStoreCookie(request);
        VoucherService.VoucherPreviewResult result = voucherService.previewDiscount(code, effectiveStoreId, subtotal);
        return ResponseEntity.ok(result);
    }

    private static Instant parseEndsAt(String endsAtDate) {
        if (!StringUtils.hasText(endsAtDate)) {
            return Instant.now().plus(30, ChronoUnit.DAYS);
        }
        try {
            LocalDate date = LocalDate.parse(endsAtDate.trim());
            return date.plusDays(1).atStartOfDay().toInstant(ZoneOffset.UTC);
        } catch (Exception ex) {
            return Instant.now().plus(30, ChronoUnit.DAYS);
        }
    }

    private static Long readSelectedStoreCookie(HttpServletRequest request) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) return null;
        for (Cookie c : cookies) {
            if ("SELECTED_STORE_ID".equals(c.getName()) && StringUtils.hasText(c.getValue())) {
                try {
                    return Long.parseLong(c.getValue().trim());
                } catch (NumberFormatException ignored) {
                }
            }
        }
        return null;
    }
}
