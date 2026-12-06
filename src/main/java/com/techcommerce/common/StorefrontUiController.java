package com.techcommerce.common;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.commerce.CommerceService;
import com.techcommerce.commerce.Product;
import com.techcommerce.commerce.ShopOrder;
import com.techcommerce.commerce.Voucher;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@Controller
public class StorefrontUiController {

    private final CommerceService commerceService;
    private final StoreRepository storeRepository;

    public StorefrontUiController(CommerceService commerceService, StoreRepository storeRepository) {
        this.commerceService = commerceService;
        this.storeRepository = storeRepository;
    }

    @GetMapping("/api/products/suggest")
    @ResponseBody
    public List<Map<String, String>> suggestProducts(@RequestParam(required = false) String q) {
        return commerceService.filterProducts(q, null, null, null, false, null, null).stream()
                .limit(5)
                .map(p -> Map.of(
                        "name", p.getName(),
                        "meta", p.getCategory().getName() + " · " + p.getPriceFormatted(),
                        "url", "/products/" + p.getSlug()
                ))
                .toList();
    }

    @GetMapping("/products")
    public String products(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String brand,
            @RequestParam(required = false) String priceRange,
            @RequestParam(required = false) Boolean inStock,
            @RequestParam(required = false) String sort,
            @ModelAttribute("currentStore") Store currentStore,
            Model model
    ) {
        Long storeId = currentStore != null ? currentStore.getId() : null;
        List<Product> filtered = commerceService.filterProducts(
                q, category, brand, priceRange, Boolean.TRUE.equals(inStock), sort, storeId);

        model.addAttribute("products", filtered);
        model.addAttribute("stockByProduct", commerceService.getStockByProduct(storeId));
        model.addAttribute("query", q == null ? "" : q);
        model.addAttribute("selectedCategory", category == null ? "" : category);
        model.addAttribute("selectedBrand", brand == null ? "" : brand);
        model.addAttribute("selectedPriceRange", priceRange == null ? "" : priceRange);
        model.addAttribute("selectedSort", sort == null ? "" : sort);
        model.addAttribute("inStockOnly", Boolean.TRUE.equals(inStock));
        model.addAttribute("categories", commerceService.listCategories());
        model.addAttribute("brands", commerceService.listBrands());
        return "product/list";
    }

    @GetMapping({"/products/detail", "/products/{slug}"})
    public String productDetail(
            @PathVariable(required = false) String slug,
            @ModelAttribute("currentStore") Store currentStore,
            Model model
    ) {
        Product product = commerceService.findProductBySlug(slug).orElse(null);
        model.addAttribute("product", product);
        if (product != null) {
            model.addAttribute("branchStocks", commerceService.getProductBranchStocks(product.getId()));
            model.addAttribute("questions", commerceService.getProductQuestions(product.getId()));
            model.addAttribute("relatedProducts", commerceService.listActiveProducts().stream()
                    .filter(p -> !p.getId().equals(product.getId())).limit(4).toList());
        }
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        return "product/detail";
    }

    @PostMapping("/products/{slug}/questions")
    public String askQuestion(
            @PathVariable String slug,
            @RequestParam(required = false) String customerName,
            @RequestParam String question,
            @ModelAttribute("currentUser") UserPrincipal user,
            RedirectAttributes ra
    ) {
        try {
            String author = StringUtils.hasText(customerName) ? customerName : (user != null ? user.getFullName() : "Khách hàng");
            commerceService.askProductQuestion(slug, author, question);
            ra.addFlashAttribute("message", "Đã gửi câu hỏi tới kỹ thuật viên chi nhánh.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/products/" + slug;
    }

    @GetMapping("/compare")
    public String compare(HttpSession session, @ModelAttribute("currentUser") UserPrincipal user,
                          @ModelAttribute("currentStore") Store currentStore, Model model) {
        populateCompareWishlist(session, user, currentStore, model, "COMPARE");
        return "product/compare-wishlist";
    }

    @GetMapping("/wishlist")
    public String wishlist(HttpSession session, @ModelAttribute("currentUser") UserPrincipal user,
                           @ModelAttribute("currentStore") Store currentStore, Model model) {
        populateCompareWishlist(session, user, currentStore, model, "WISHLIST");
        return "product/compare-wishlist";
    }

    private void populateCompareWishlist(HttpSession session, UserPrincipal user, Store currentStore, Model model, String tab) {
        Long storeId = currentStore != null ? currentStore.getId() : null;
        model.addAttribute("activeTab", tab);
        model.addAttribute("compareItems", commerceService.getCompareProducts(session));
        model.addAttribute("wishlistItems", commerceService.getWishlistProducts(session, user));
        model.addAttribute("stockByProduct", commerceService.getStockByProduct(storeId));
    }

    @PostMapping("/compare/toggle")
    public String toggleCompare(@RequestParam Long productId, HttpSession session, HttpServletRequest req, RedirectAttributes ra) {
        commerceService.toggleCompare(session, productId);
        ra.addFlashAttribute("message", "Đã cập nhật danh sách so sánh cấu hình.");
        return safeRedirectBack(req, "/compare");
    }

    @PostMapping("/wishlist/toggle")
    public String toggleWishlist(@RequestParam Long productId, HttpSession session,
                                 @ModelAttribute("currentUser") UserPrincipal user, HttpServletRequest req, RedirectAttributes ra) {
        boolean added = commerceService.toggleWishlist(session, user, productId);
        ra.addFlashAttribute("message", added ? "Đã lưu sản phẩm vào danh sách yêu thích." : "Đã bỏ khỏi danh sách yêu thích.");
        return safeRedirectBack(req, "/wishlist");
    }

    @GetMapping("/cart")
    public String cart(HttpSession session, @ModelAttribute("currentStore") Store currentStore, Model model) {
        Long storeId = currentStore != null ? currentStore.getId() : null;
        List<CommerceService.CartLine> lines = commerceService.getCartLines(session, storeId);
        long subtotal = lines.stream().mapToLong(CommerceService.CartLine::lineTotal).sum();
        String voucherCode = commerceService.getAppliedVoucherCode(session);
        long discount = 0;
        if (StringUtils.hasText(voucherCode)) {
            Optional<Voucher> v = commerceService.applyVoucherToSession(session, voucherCode, subtotal);
            if (v.isPresent()) discount = v.get().calculateDiscount(subtotal);
            else voucherCode = "";
        }
        model.addAttribute("cartLines", lines);
        model.addAttribute("savedItems", commerceService.getSavedForLater(session));
        model.addAttribute("subtotalFormatted", Product.formatVnd(subtotal));
        model.addAttribute("discountAmount", discount);
        model.addAttribute("discountFormatted", Product.formatVnd(discount));
        model.addAttribute("totalFormatted", Product.formatVnd(Math.max(0, subtotal - discount)));
        model.addAttribute("appliedVoucher", voucherCode);
        model.addAttribute("availableVouchers", commerceService.listVouchers().stream().filter(v -> v.isActive() && !v.isExhausted()).toList());
        return "cart/index";
    }

    @PostMapping("/cart/add")
    public String addToCart(@RequestParam Long productId, @RequestParam(defaultValue = "1") int quantity,
                            @RequestParam(defaultValue = "false") boolean buyNow,
                            HttpSession session, HttpServletRequest req, RedirectAttributes ra) {
        commerceService.addToCart(session, productId, quantity);
        if (buyNow) return "redirect:/checkout";
        ra.addFlashAttribute("message", "Đã thêm sản phẩm vào giỏ hàng.");
        return safeRedirectBack(req, "/cart");
    }

    @PostMapping("/cart/update")
    public String updateCart(@RequestParam Long productId, @RequestParam int quantity, HttpSession session) {
        commerceService.updateCartQty(session, productId, quantity);
        return "redirect:/cart";
    }

    @PostMapping("/cart/remove")
    public String removeFromCart(@RequestParam Long productId, HttpSession session) {
        commerceService.removeFromCart(session, productId);
        return "redirect:/cart";
    }

    @PostMapping("/cart/save-later")
    public String saveForLater(@RequestParam Long productId, HttpSession session, RedirectAttributes ra) {
        commerceService.saveCartItemForLater(session, productId);
        ra.addFlashAttribute("message", "Đã chuyển sản phẩm sang mục Để dành mua sau.");
        return "redirect:/cart";
    }

    @PostMapping("/cart/voucher")
    public String applyVoucher(@RequestParam(required = false) String code, HttpSession session,
                               @ModelAttribute("currentStore") Store currentStore, RedirectAttributes ra) {
        long subtotal = commerceService.getCartLines(session, currentStore != null ? currentStore.getId() : null)
                .stream().mapToLong(CommerceService.CartLine::lineTotal).sum();
        if (!StringUtils.hasText(code)) {
            commerceService.applyVoucherToSession(session, "", subtotal);
            ra.addFlashAttribute("message", "Đã gỡ mã giảm giá.");
            return "redirect:/cart";
        }
        Optional<Voucher> applied = commerceService.applyVoucherToSession(session, code, subtotal);
        if (applied.isPresent()) {
            ra.addFlashAttribute("message", "Đã áp dụng mã " + applied.get().getCode() + " (" + applied.get().getDiscountLabel() + ").");
        } else {
            ra.addFlashAttribute("error", "Mã giảm giá không hợp lệ, đã hết lượt hoặc chưa đủ giá trị tối thiểu.");
        }
        return "redirect:/cart";
    }

    @GetMapping("/checkout")
    public String checkout(HttpSession session, @ModelAttribute("currentStore") Store currentStore, Model model) {
        Long storeId = currentStore != null ? currentStore.getId() : null;
        List<CommerceService.CartLine> lines = commerceService.getCartLines(session, storeId);
        long subtotal = lines.stream().mapToLong(CommerceService.CartLine::lineTotal).sum();
        String voucherCode = commerceService.getAppliedVoucherCode(session);
        long discount = StringUtils.hasText(voucherCode)
                ? commerceService.applyVoucherToSession(session, voucherCode, subtotal).map(v -> v.calculateDiscount(subtotal)).orElse(0L)
                : 0L;
        model.addAttribute("cartLines", lines);
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        model.addAttribute("subtotalFormatted", Product.formatVnd(subtotal));
        model.addAttribute("discountAmount", discount);
        model.addAttribute("discountFormatted", Product.formatVnd(discount));
        model.addAttribute("totalFormatted", Product.formatVnd(Math.max(0, subtotal - discount)));
        model.addAttribute("appliedVoucher", voucherCode);
        return "order/checkout";
    }

    @PostMapping("/checkout")
    public String submitCheckout(
            @RequestParam(required = false) Long storeId,
            @RequestParam(required = false) String customerName,
            @RequestParam(required = false) String customerPhone,
            @RequestParam(required = false) String customerEmail,
            @RequestParam(required = false) String shippingAddress,
            @RequestParam(defaultValue = "PICKUP") String fulfillmentType,
            @RequestParam(defaultValue = "VNPAY") String paymentMethod,
            @RequestParam(required = false) String voucherCode,
            HttpSession session,
            @ModelAttribute("currentUser") UserPrincipal user,
            RedirectAttributes ra
    ) {
        try {
            ShopOrder order = commerceService.placeOrder(
                    session, user, storeId, customerName, customerPhone, customerEmail,
                    shippingAddress, fulfillmentType, paymentMethod, voucherCode);
            return "redirect:/order/success?orderCode=" + order.getOrderCode();
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
            return "redirect:/cart";
        }
    }

    @GetMapping({"/order/success", "/payments/vnpay/return"})
    public String orderSuccess(@RequestParam(required = false) String orderCode, Model model) {
        ShopOrder order = commerceService.findOrderByCode(orderCode).orElse(null);
        model.addAttribute("order", order);
        model.addAttribute("orderCode", order != null ? order.getOrderCode() : (orderCode != null ? orderCode : "TC-20261206-018"));
        return "order/success";
    }

    @GetMapping("/orders")
    public String orders(@ModelAttribute("currentUser") UserPrincipal user, Model model) {
        model.addAttribute("orders", commerceService.listCustomerOrders(user));
        return "order/list";
    }

    @PostMapping("/orders/{id}/return")
    public String requestReturn(
            @PathVariable Long id,
            @RequestParam String reason,
            @ModelAttribute("currentUser") UserPrincipal user,
            RedirectAttributes ra
    ) {
        try {
            commerceService.createReturnRequest(id, user, reason);
            ra.addFlashAttribute("message", "Đã gửi yêu cầu đổi trả 7 ngày tới chi nhánh phục vụ.");
        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/orders";
    }

    private String safeRedirectBack(HttpServletRequest req, String fallback) {
        String referer = req.getHeader("Referer");
        if (StringUtils.hasText(referer)) {
            try {
                String path = java.net.URI.create(referer).getPath();
                if (StringUtils.hasText(path) && path.startsWith("/") && !path.startsWith("//")) {
                    return "redirect:" + path;
                }
            } catch (IllegalArgumentException ignored) {}
        }
        return "redirect:" + fallback;
    }
}
