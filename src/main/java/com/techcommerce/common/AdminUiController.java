package com.techcommerce.common;

import com.techcommerce.store.StoreRepository;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;

import java.util.List;

/**
 * Admin & Staff workspace UI routes for stores, catalog, branch inventory, vouchers, orders, returns, and support.
 * shortcut: /admin/stores and /admin/inventory load live Store rows from PostgreSQL/H2, while catalog/voucher/order/return/chat rows use static preview models until TV2-TV4 persistence lands.
 */
@Controller
@RequestMapping("/admin")
public class AdminUiController {

    private final StoreRepository storeRepository;

    public AdminUiController(StoreRepository storeRepository) {
        this.storeRepository = storeRepository;
    }

    public record VoucherRow(
            String code, String description, String discountText, String minOrderText,
            String usageText, String validUntil, String statusKey, String statusLabel
    ) {}

    public record ReturnRow(
            String code, String orderCode, String customerName, String productName,
            String branchCode, String reason, String amountText, String statusKey, String statusLabel
    ) {}

    public record ChatThread(
            String id, String customerName, String branchCode, String productRef,
            String lastMessage, String timeAgo, boolean unread
    ) {}

    public record QuestionRow(
            String id, String customerName, String productName, String question, String createdAt, boolean answered
    ) {}

    @GetMapping("/stores")
    public String stores(Model model) {
        model.addAttribute("stores", storeRepository.findAll());
        return "admin/stores/list";
    }

    @GetMapping("/catalog")
    public String catalog(Model model) {
        model.addAttribute("products", StorefrontUiController.CATALOG);
        model.addAttribute("categories", List.of("Laptop", "Điện thoại", "Màn hình", "Linh kiện PC"));
        model.addAttribute("brands", List.of("Apple", "Dell", "ASUS", "Lenovo", "Samsung"));
        return "admin/catalog/list";
    }

    @GetMapping("/inventory")
    public String inventory(Model model) {
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        model.addAttribute("products", StorefrontUiController.CATALOG);
        return "admin/inventory/list";
    }

    @GetMapping("/vouchers")
    public String vouchers(Model model) {
        model.addAttribute("vouchers", List.of(
                new VoucherRow("TECH500", "Giảm trực tiếp cho đơn Laptop & Màn hình", "-500.000đ", "Từ 15.000.000đ", "142 / 300", "31/12/2026", "ACTIVE", "Đang chạy"),
                new VoucherRow("PICKUP15", "Ưu đãi nhận máy tại quầy sau 15 phút", "-200.000đ", "Từ 5.000.000đ", "89 / 200", "31/12/2026", "ACTIVE", "Đang chạy"),
                new VoucherRow("VNPAY5", "Giảm 5% thanh toán qua VNPay QR", "-5% (tối đa 1tr)", "Từ 10.000.000đ", "64 / 150", "20/12/2026", "ACTIVE", "Đang chạy"),
                new VoucherRow("OPENING-DN", "Mừng khai trương chi nhánh Đà Nẵng", "-300.000đ", "Từ 8.000.000đ", "100 / 100", "15/11/2026", "EXPIRED", "Đã hết lượt")
        ));
        return "admin/vouchers/list";
    }

    @GetMapping("/orders")
    public String orders(Model model) {
        model.addAttribute("orders", StorefrontUiController.SAMPLE_ORDERS);
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        return "admin/orders/list";
    }

    @GetMapping("/returns")
    public String returns(Model model) {
        model.addAttribute("returns", List.of(
                new ReturnRow("RT-2026-019", "TC-2026-0710", "Nguyễn Minh Quân", "ASUS Dual RTX 4070 SUPER OC 12GB",
                        "DN-01", "Quạt kêu nhẹ ở tải cao, yêu cầu đổi máy mới trong 7 ngày", "17.490.000đ", "PENDING", "Chờ thẩm định"),
                new ReturnRow("RT-2026-017", "TC-2026-0694", "Trần Thu Hà", "Dell UltraSharp U2723QE 27\" 4K",
                        "HN-01", "Có 1 điểm sáng góc phải màn hình", "13.890.000đ", "APPROVED", "Đã duyệt đổi mới"),
                new ReturnRow("RT-2026-014", "TC-2026-0651", "Lê Hoàng Nam", "MacBook Air 13 M3 16GB/256GB",
                        "HCM-01", "Đổi lên bản MacBook Pro 14 M4", "27.490.000đ", "RESTOCKED", "Đã nhập lại kho")
        ));
        return "admin/returns/list";
    }

    @GetMapping({"/chat", "/questions"})
    public String support(Model model) {
        model.addAttribute("threads", List.of(
                new ChatThread("CH-101", "Phạm Gia Huy", "HN-01", "MacBook Pro 14 M4",
                        "Chi nhánh Cầu Giấy còn máy nguyên seal màu Đen không ạ?", "2 phút trước", true),
                new ChatThread("CH-102", "Vũ Thảo Linh", "HCM-01", "iPhone 16 Pro 256GB",
                        "Mình đặt VNPay xong qua Quận 1 lấy trong 15 phút được chứ?", "11 phút trước", true),
                new ChatThread("CH-103", "Đỗ Đức Anh", "DN-01", "Dell UltraSharp U2723QE",
                        "Cảm ơn shop, mình đã nhận màn hình và test rất ổn.", "1 giờ trước", false)
        ));
        model.addAttribute("questions", List.of(
                new QuestionRow("QA-401", "Hoàng Tuấn", "MacBook Pro 14 M4 16GB/512GB",
                        "Bản này có xuất hóa đơn VAT công ty ngay khi nhận tại quầy không?", "18 phút trước", false),
                new QuestionRow("QA-402", "Minh Châu", "ASUS Dual RTX 4070 SUPER OC",
                        "Nguồn 650W chuẩn 80+ Gold có kéo ổn card này không shop?", "45 phút trước", false),
                new QuestionRow("QA-403", "Quốc Bảo", "Dell UltraSharp U2723QE 27\" 4K",
                        "Cổng USB-C 90W có sạc trực tiếp cho MacBook Pro 14 không?", "Hôm qua", true)
        ));
        return "admin/support/chat";
    }
}
