package com.techcommerce.common;

import com.techcommerce.commerce.CommerceService;
import com.techcommerce.store.StoreRepository;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/admin")
public class AdminUiController {

    private final StoreRepository storeRepository;
    private final CommerceService commerceService;

    public AdminUiController(StoreRepository storeRepository, CommerceService commerceService) {
        this.storeRepository = storeRepository;
        this.commerceService = commerceService;
    }

    @GetMapping("/stores")
    public String stores(Model model) {
        model.addAttribute("stores", storeRepository.findAll());
        return "admin/stores/list";
    }

    @PostMapping("/stores")
    public String saveStore(
            @RequestParam String code,
            @RequestParam String name,
            @RequestParam(required = false) String city,
            @RequestParam(required = false) String address,
            @RequestParam(required = false) String phone,
            @RequestParam(required = false) String openingHours,
            RedirectAttributes ra
    ) {
        try {
            commerceService.saveStore(code, name, city, address, phone, openingHours);
            ra.addFlashAttribute("message", "Đã lưu thông tin chi nhánh " + code.toUpperCase() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/stores";
    }

    @PostMapping("/stores/{id}/toggle")
    public String toggleStore(@PathVariable Long id, RedirectAttributes ra) {
        try {
            var st = commerceService.toggleStore(id);
            ra.addFlashAttribute("message", "Đã cập nhật trạng thái chi nhánh " + st.getCode() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/stores";
    }

    @GetMapping("/catalog")
    public String catalog(Model model) {
        model.addAttribute("products", commerceService.listAllProducts());
        model.addAttribute("stockByProduct", commerceService.getStockByProduct(null));
        model.addAttribute("categories", commerceService.listCategories());
        model.addAttribute("brands", commerceService.listBrands());
        return "admin/catalog/list";
    }

    @PostMapping("/catalog/products")
    public String createProduct(
            @RequestParam String sku,
            @RequestParam String name,
            @RequestParam Long categoryId,
            @RequestParam Long brandId,
            @RequestParam long price,
            @RequestParam(required = false) String imageUrl,
            @RequestParam(required = false) String specCpu,
            RedirectAttributes ra
    ) {
        try {
            commerceService.createProduct(sku, name, categoryId, brandId, price, imageUrl, specCpu);
            ra.addFlashAttribute("message", "Đã thêm sản phẩm " + name + " và khởi tạo tồn kho tại các chi nhánh.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/catalog/products/{id}/toggle")
    public String toggleProduct(@PathVariable Long id, RedirectAttributes ra) {
        try {
            var p = commerceService.toggleProduct(id);
            ra.addFlashAttribute("message", "Đã " + (p.isActive() ? "mở bán" : "tạm ẩn") + " sản phẩm " + p.getSku() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/catalog/categories")
    public String createCategory(@RequestParam String name, @RequestParam(required = false) String subtitle,
                                 @RequestParam(required = false) String icon, RedirectAttributes ra) {
        try {
            commerceService.createCategory(name, subtitle, icon);
            ra.addFlashAttribute("message", "Đã thêm danh mục " + name + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/catalog/brands")
    public String createBrand(@RequestParam String name, @RequestParam(required = false) String description, RedirectAttributes ra) {
        try {
            commerceService.createBrand(name, description);
            ra.addFlashAttribute("message", "Đã thêm thương hiệu " + name + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @GetMapping("/inventory")
    public String inventory(@RequestParam(required = false) Long storeId, Model model) {
        var stores = storeRepository.findByActiveTrueOrderByIdAsc();
        Long activeStoreId = storeId != null ? storeId : (stores.isEmpty() ? null : stores.get(0).getId());
        model.addAttribute("stores", stores);
        model.addAttribute("selectedStoreId", activeStoreId);
        model.addAttribute("inventories", commerceService.listBranchInventories(activeStoreId));
        return "admin/inventory/list";
    }

    @PostMapping("/inventory/{id}/adjust")
    public String adjustInventory(
            @PathVariable Long id,
            @RequestParam(defaultValue = "0") int delta,
            @RequestParam(required = false) Integer exactQty,
            @RequestParam(required = false) Long storeId,
            RedirectAttributes ra
    ) {
        try {
            var inv = commerceService.adjustInventory(id, delta, exactQty);
            ra.addFlashAttribute("message", "Đã cập nhật tồn kho " + inv.getProduct().getSku() + " tại " + inv.getStore().getCode() + ": " + inv.getQuantity() + " máy.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return storeId != null ? "redirect:/admin/inventory?storeId=" + storeId : "redirect:/admin/inventory";
    }

    @GetMapping("/vouchers")
    public String vouchers(Model model) {
        model.addAttribute("vouchers", commerceService.listVouchers());
        return "admin/vouchers/list";
    }

    @PostMapping("/vouchers")
    public String createVoucher(
            @RequestParam String code,
            @RequestParam(required = false) String description,
            @RequestParam(defaultValue = "FIXED") String discountType,
            @RequestParam long discountValue,
            @RequestParam(defaultValue = "0") long minOrderAmount,
            @RequestParam(defaultValue = "100") int usageLimit,
            @RequestParam(required = false) String validUntil,
            RedirectAttributes ra
    ) {
        try {
            var v = commerceService.createVoucher(code, description, discountType, discountValue, minOrderAmount, usageLimit, validUntil);
            ra.addFlashAttribute("message", "Đã phát hành mã giảm giá " + v.getCode() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/vouchers";
    }

    @PostMapping("/vouchers/{id}/toggle")
    public String toggleVoucher(@PathVariable Long id, RedirectAttributes ra) {
        try {
            var v = commerceService.toggleVoucher(id);
            ra.addFlashAttribute("message", "Đã " + (v.isActive() ? "kích hoạt" : "tạm dừng") + " mã " + v.getCode() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/vouchers";
    }

    @GetMapping("/orders")
    public String orders(@RequestParam(required = false) Long selectedId, Model model) {
        var all = commerceService.listAllOrders();
        var active = all.stream().filter(o -> selectedId != null && o.getId().equals(selectedId))
                .findFirst().orElse(all.isEmpty() ? null : all.get(0));
        model.addAttribute("orders", all);
        model.addAttribute("selectedOrder", active);
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        return "admin/orders/list";
    }

    @PostMapping("/orders/{id}/status")
    public String updateOrderStatus(
            @PathVariable Long id,
            @RequestParam String status,
            @RequestParam(required = false) String serialNote,
            RedirectAttributes ra
    ) {
        try {
            var o = commerceService.updateOrderStatus(id, status, serialNote);
            ra.addFlashAttribute("message", "Đã cập nhật đơn " + o.getOrderCode() + " sang trạng thái: " + o.getStatusLabel() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/orders?selectedId=" + id;
    }

    @GetMapping("/returns")
    public String returns(@RequestParam(required = false) Long selectedId, Model model) {
        var all = commerceService.listReturnRequests();
        var active = all.stream().filter(r -> selectedId != null && r.getId().equals(selectedId))
                .findFirst().orElse(all.isEmpty() ? null : all.get(0));
        model.addAttribute("returns", all);
        model.addAttribute("selectedReturn", active);
        return "admin/returns/list";
    }

    @PostMapping("/returns/{id}/decision")
    public String decideReturn(
            @PathVariable Long id,
            @RequestParam String decision,
            @RequestParam(required = false) String technicianNote,
            @RequestParam(defaultValue = "false") boolean restock,
            RedirectAttributes ra
    ) {
        try {
            var r = commerceService.decideReturn(id, decision, technicianNote, restock);
            ra.addFlashAttribute("message", "Đã xử lý phiếu " + r.getReturnCode() + " (" + r.getStatusLabel() + ").");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/returns?selectedId=" + id;
    }

    @GetMapping({"/chat", "/questions"})
    public String support(Model model) {
        model.addAttribute("messages", commerceService.listAllSupportMessages());
        model.addAttribute("questions", commerceService.listAllQuestions());
        return "admin/support/chat";
    }

    @PostMapping("/chat/reply")
    public String replyChat(
            @RequestParam String threadCode,
            @RequestParam(defaultValue = "HN-01") String storeCode,
            @RequestParam(defaultValue = "Khách hàng") String customerName,
            @RequestParam(defaultValue = "Tư vấn sản phẩm") String productRef,
            @RequestParam String message,
            RedirectAttributes ra
    ) {
        try {
            commerceService.replySupportThread(threadCode, storeCode, customerName, productRef, message);
            ra.addFlashAttribute("message", "Đã gửi phản hồi tới hội thoại " + threadCode + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/chat";
    }

    @PostMapping("/questions/{id}/answer")
    public String answerQuestion(@PathVariable Long id, @RequestParam String answer, RedirectAttributes ra) {
        try {
            commerceService.answerQuestion(id, answer);
            ra.addFlashAttribute("message", "Đã đăng câu trả lời lên trang sản phẩm.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/chat";
    }
}
