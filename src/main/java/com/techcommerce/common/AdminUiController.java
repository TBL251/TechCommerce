package com.techcommerce.common;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.commerce.CommerceService;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;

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
            @RequestParam(required = false) String imageUrl,
            @RequestParam(required = false) MultipartFile imageFile,
            RedirectAttributes ra
    ) {
        try {
            commerceService.saveStore(code, name, city, address, phone, openingHours, imageUrl, imageFile);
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
    public String catalog(
            @RequestParam(required = false, defaultValue = "SKU") String tab,
            @RequestParam(defaultValue = "1") int page,
            Model model
    ) {
        String safeTab = java.util.Set.of("SKU", "VARIANT", "CATEGORY", "BRAND").contains(tab.toUpperCase())
                ? tab.toUpperCase() : "SKU";
        var allProducts = commerceService.listAllProducts();
        int pageSize = 15;
        int totalProducts = allProducts.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalProducts / pageSize));
        int currentPage = Math.max(1, Math.min(page, totalPages));
        int fromIdx = (currentPage - 1) * pageSize;
        int toIdx = Math.min(fromIdx + pageSize, totalProducts);
        var pagedProducts = fromIdx < totalProducts ? allProducts.subList(fromIdx, toIdx) : java.util.List.of();

        model.addAttribute("activeTab", safeTab);
        model.addAttribute("products", allProducts);
        model.addAttribute("pagedProducts", pagedProducts);
        model.addAttribute("totalProducts", totalProducts);
        model.addAttribute("catalogPage", currentPage);
        model.addAttribute("catalogTotalPages", totalPages);
        model.addAttribute("variants", commerceService.listAllProductVariants());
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
            @RequestParam(required = false) String specsJson,
            @RequestParam(required = false) MultipartFile imageFile,
            RedirectAttributes ra
    ) {
        try {
            commerceService.createProduct(sku, name, categoryId, brandId, price, imageUrl, specCpu, imageFile, specsJson);
            ra.addFlashAttribute("message", "Đã thêm sản phẩm " + name + ". Tồn kho ban đầu bằng 0, hãy nhập số thật ở mục Tồn kho.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/catalog/products/{id}/specs")
    public String updateProductSpecs(
            @PathVariable Long id,
            @RequestParam(required = false) String specsJson,
            RedirectAttributes ra
    ) {
        try {
            var p = commerceService.updateProductSpecs(id, specsJson);
            ra.addFlashAttribute("message", "Đã cập nhật thông số kỹ thuật cho " + p.getSku() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog";
    }

    @PostMapping("/catalog/variants")
    public String createVariant(
            @RequestParam Long productId,
            @RequestParam String sku,
            @RequestParam(required = false) String color,
            @RequestParam(required = false) String storage,
            @RequestParam long price,
            @RequestParam(required = false) String specsJson,
            @RequestParam(required = false) String imageUrl,
            @RequestParam(required = false) MultipartFile imageFile,
            RedirectAttributes ra
    ) {
        try {
            var v = commerceService.createProductVariant(productId, sku, color, storage, price, specsJson, imageUrl, imageFile);
            ra.addFlashAttribute("message", "Đã thêm biến thể SKU " + v.getSku() + " (" + v.getVariantLabel() + ").");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog?tab=VARIANT";
    }

    @PostMapping("/catalog/variants/{id}/toggle")
    public String toggleVariant(@PathVariable Long id, RedirectAttributes ra) {
        try {
            var v = commerceService.toggleProductVariant(id);
            ra.addFlashAttribute("message", "Đã " + (v.isActive() ? "mở bán" : "tạm ẩn") + " biến thể " + v.getSku() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog?tab=VARIANT";
    }

    @PostMapping("/catalog/variants/{id}/delete")
    public String deleteVariant(@PathVariable Long id, RedirectAttributes ra) {
        try {
            commerceService.deleteProductVariant(id);
            ra.addFlashAttribute("message", "Đã xóa biến thể sản phẩm.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog?tab=VARIANT";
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
        return "redirect:/admin/catalog?tab=CATEGORY";
    }

    @PostMapping("/catalog/brands")
    public String createBrand(@RequestParam String name, @RequestParam(required = false) String description, RedirectAttributes ra) {
        try {
            commerceService.createBrand(name, description);
            ra.addFlashAttribute("message", "Đã thêm thương hiệu " + name + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/catalog?tab=BRAND";
    }

    @GetMapping("/inventory")
    public String inventory(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @RequestParam(required = false) Long storeId,
            Model model
    ) {
        Long scopedStoreId = commerceService.resolveScopedStoreId(currentUser, storeId);
        var stores = commerceService.listManageableStores(currentUser);
        Long activeStoreId = scopedStoreId != null ? scopedStoreId : (stores.isEmpty() ? null : stores.get(0).getId());
        model.addAttribute("stores", stores);
        model.addAttribute("selectedStoreId", activeStoreId);
        model.addAttribute("inventories", commerceService.listBranchInventories(currentUser, activeStoreId));
        return "admin/inventory/list";
    }

    @PostMapping("/inventory/{id}/adjust")
    public String adjustInventory(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @PathVariable Long id,
            @RequestParam(defaultValue = "0") int delta,
            @RequestParam(required = false) Integer exactQty,
            @RequestParam(required = false) Long storeId,
            RedirectAttributes ra
    ) {
        Long scopedStoreId = commerceService.resolveScopedStoreId(currentUser, storeId);
        try {
            var inv = commerceService.adjustInventory(currentUser, id, delta, exactQty);
            scopedStoreId = inv.getStore().getId();
            ra.addFlashAttribute("message", "Đã cập nhật tồn kho " + inv.getProduct().getSku() + " tại " + inv.getStore().getCode() + ": " + inv.getQuantity() + " máy.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return scopedStoreId != null ? "redirect:/admin/inventory?storeId=" + scopedStoreId : "redirect:/admin/inventory";
    }

    @GetMapping("/vouchers")
    public String vouchers(@ModelAttribute("currentUser") UserPrincipal currentUser, Model model) {
        model.addAttribute("vouchers", commerceService.listVouchers());
        model.addAttribute("categories", commerceService.listCategories());
        model.addAttribute("stores", commerceService.listManageableStores(currentUser));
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
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String fulfillmentType,
            @RequestParam(required = false) List<String> categorySlugs,
            @RequestParam(required = false) String region,
            @RequestParam(required = false) String storeCode,
            RedirectAttributes ra
    ) {
        try {
            var v = commerceService.createVoucher(code, description, discountType, discountValue, minOrderAmount, usageLimit, validUntil,
                    paymentMethod, fulfillmentType, categorySlugs, region, storeCode);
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
    public String orders(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @RequestParam(required = false) Long selectedId,
            @RequestParam(required = false) String storeCode,
            HttpServletResponse response,
            Model model
    ) {
        var scopedOrders = commerceService.listManageableOrders(currentUser);
        String activeStoreCode = "";
        if (currentUser != null && "ADMIN".equals(currentUser.role()) && storeCode != null && !storeCode.isBlank() && !"ALL".equalsIgnoreCase(storeCode.trim())) {
            activeStoreCode = storeCode.trim().toUpperCase();
            String filterCode = activeStoreCode;
            scopedOrders = scopedOrders.stream()
                    .filter(o -> filterCode.equalsIgnoreCase(o.getStoreCode()))
                    .toList();
        }
        var active = commerceService.selectManageableOrder(currentUser, scopedOrders, selectedId);
        if (selectedId != null && active == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("errorMessage", "Không tìm thấy đơn hàng yêu cầu.");
            return "error/404";
        }
        model.addAttribute("orders", scopedOrders);
        model.addAttribute("selectedOrder", active);
        model.addAttribute("selectedStoreCode", activeStoreCode);
        model.addAttribute("stores", commerceService.listManageableStores(currentUser));
        return "admin/orders/list";
    }

    @PostMapping("/orders/{id}/status")
    public String updateOrderStatus(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @PathVariable Long id,
            @RequestParam String status,
            @RequestParam(required = false) String serialNote,
            @RequestParam(defaultValue = "false") boolean confirmCodPaid,
            RedirectAttributes ra
    ) {
        try {
            var o = commerceService.updateOrderStatus(currentUser, id, status, serialNote, confirmCodPaid);
            ra.addFlashAttribute("message", "Đã cập nhật đơn " + o.getOrderCode() + " sang trạng thái: " + o.getStatusLabel() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/orders?selectedId=" + id;
    }

    @PostMapping("/orders/{id}/refunded")
    public String markOrderRefunded(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @PathVariable Long id,
            RedirectAttributes ra
    ) {
        try {
            var o = commerceService.markRefunded(currentUser, id);
            ra.addFlashAttribute("message", "Đã ghi nhận hoàn tiền đơn " + o.getOrderCode() + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/orders?selectedId=" + id;
    }

    @GetMapping("/returns")
    public String returns(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @RequestParam(required = false) Long selectedId,
            HttpServletResponse response,
            Model model
    ) {
        var scopedReturns = commerceService.listManageableReturns(currentUser);
        var active = commerceService.selectManageableReturn(currentUser, scopedReturns, selectedId);
        if (selectedId != null && active == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            model.addAttribute("errorMessage", "Không tìm thấy phiếu đổi trả yêu cầu.");
            return "error/404";
        }
        model.addAttribute("returns", scopedReturns);
        model.addAttribute("selectedReturn", active);
        return "admin/returns/list";
    }

    @PostMapping("/returns/{id}/decision")
    public String decideReturn(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @PathVariable Long id,
            @RequestParam String decision,
            @RequestParam(required = false) String technicianNote,
            @RequestParam(defaultValue = "false") boolean restock,
            RedirectAttributes ra
    ) {
        try {
            var r = commerceService.decideReturn(currentUser, id, decision, technicianNote, restock);
            ra.addFlashAttribute("message", "Đã xử lý phiếu " + r.getReturnCode() + " (" + r.getStatusLabel() + ").");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/returns?selectedId=" + id;
    }

    @GetMapping({"/chat", "/questions"})
    public String support(@ModelAttribute("currentUser") UserPrincipal currentUser, Model model) {
        var messages = commerceService.listManageableSupportMessages(currentUser);
        model.addAttribute("messages", messages);
        model.addAttribute("threads", commerceService.buildSupportThreads(messages));
        model.addAttribute("questions", commerceService.listAllQuestions());
        return "admin/support/chat";
    }

    @PostMapping("/chat/reply")
    public String replyChat(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @RequestParam String threadCode,
            @RequestParam String message,
            RedirectAttributes ra
    ) {
        try {
            commerceService.replySupportThread(currentUser, threadCode, message);
            ra.addFlashAttribute("message", "Đã gửi phản hồi tới hội thoại " + threadCode + ".");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/chat";
    }

    @PostMapping("/questions/{id}/answer")
    public String answerQuestion(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @PathVariable Long id,
            @RequestParam String answer,
            RedirectAttributes ra
    ) {
        try {
            commerceService.answerQuestion(currentUser, id, answer);
            ra.addFlashAttribute("message", "Đã đăng câu trả lời lên trang sản phẩm.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/chat";
    }

    @PostMapping("/questions/{id}/delete")
    public String deleteQuestion(
            @ModelAttribute("currentUser") UserPrincipal currentUser,
            @PathVariable Long id,
            RedirectAttributes ra
    ) {
        try {
            commerceService.deleteQuestion(currentUser, id);
            ra.addFlashAttribute("message", "Đã xóa câu hỏi Q&A vi phạm.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/chat";
    }
}
