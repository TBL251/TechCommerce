package com.techcommerce.store;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
public class StockAlertController {

    private final StockAlertService stockAlertService;

    public StockAlertController(StockAlertService stockAlertService) {
        this.stockAlertService = stockAlertService;
    }

    @PostMapping("/api/stock-alerts")
    public String registerStockAlert(
            @RequestParam String email,
            @RequestParam Long storeId,
            @RequestParam Long variantId,
            RedirectAttributes redirectAttributes
    ) {
        try {
            StockAlert alert = stockAlertService.registerAlert(email, storeId, variantId);
            redirectAttributes.addFlashAttribute("message",
                    "Đã đăng ký nhận email thông báo khi " + alert.getStore().getName() + " có hàng trở lại.");
            if (alert.getVariant() != null && alert.getVariant().getProduct() != null) {
                return "redirect:/products/" + alert.getVariant().getProduct().getSlug() + "?variantId=" + variantId;
            }
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/products";
    }
}
