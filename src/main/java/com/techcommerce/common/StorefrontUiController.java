package com.techcommerce.common;

import com.techcommerce.store.StoreRepository;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;
import java.util.Locale;

/**
 * Storefront UI preview routes for catalog, compare/wishlist, cart, checkout, and customer orders.
 * shortcut: serves static catalog/cart/order view models until TV2-TV4 catalog/cart/order services and tables are implemented.
 */
@Controller
public class StorefrontUiController {

    private final StoreRepository storeRepository;

    public StorefrontUiController(StoreRepository storeRepository) {
        this.storeRepository = storeRepository;
    }

    public record ProductItem(
            String slug, String sku, String name, String category, String brand,
            String priceText, long priceValue, String originalPriceText,
            String rating, int reviewCount, String icon, String badgeText,
            int stockHn, int stockHcm, int stockDn,
            String spec1, String spec2, String spec3, String spec4
    ) {
        public int totalStock() {
            return stockHn + stockHcm + stockDn;
        }
    }

    public record OrderPreview(
            String code, String createdAt, String statusKey, String statusLabel,
            String fulfillment, String branchCode, String paymentMethod,
            String totalText, String itemSummary, int stepIndex, boolean returnEligible
    ) {}

    public static final List<ProductItem> CATALOG = List.of(
            new ProductItem("macbook-pro-14-m4", "MBP14-M4-16-512", "MacBook Pro 14 M4 16GB/512GB",
                    "Laptop", "Apple", "39.990.000đ", 39990000L, "42.990.000đ", "4.9", 48,
                    "laptop_mac", "Sẵn hàng 15'", 14, 19, 7,
                    "Chip Apple M4 10-Core", "RAM 16GB · SSD 512GB", "14.2\" Liquid Retina XDR 120Hz", "Pin 24 giờ · 1.55 kg"),
            new ProductItem("iphone-16-pro-256", "IP16P-256-TI", "iPhone 16 Pro 256GB Titan Tự nhiên",
                    "Điện thoại", "Apple", "31.490.000đ", 31490000L, "32.990.000đ", "4.9", 92,
                    "smartphone", "Bán chạy", 22, 31, 11,
                    "Chip A18 Pro 3nm", "256GB NVMe", "6.3\" Super Retina XDR 120Hz", "Camera 48MP · USB-C 10Gbps"),
            new ProductItem("dell-ultrasharp-u2723qe", "DELL-U2723QE", "Dell UltraSharp U2723QE 27\" 4K IPS Black",
                    "Màn hình", "Dell", "13.890.000đ", 13890000L, "15.200.000đ", "4.8", 35,
                    "desktop_windows", "Sẵn hàng 15'", 9, 12, 4,
                    "27\" 4K UHD (3840×2160)", "IPS Black · 2000:1", "98% DCI-P3 · USB-C 90W PD", "Hub RJ45 · Xoay dọc 90°"),
            new ProductItem("asus-dual-rtx-4070-super", "ASUS-4070S-12G", "ASUS Dual RTX 4070 SUPER OC 12GB",
                    "Linh kiện PC", "ASUS", "17.490.000đ", 17490000L, "18.990.000đ", "4.8", 27,
                    "memory", "Sẵn hàng 15'", 6, 8, 3,
                    "12GB GDDR6X · 192-bit", "Boost Clock 2550 MHz", "2 quạt Axial-tech · 2.56 slot", "Nguồn khuyến nghị 650W"),
            new ProductItem("macbook-air-13-m3", "MBA13-M3-16-256", "MacBook Air 13 M3 16GB/256GB",
                    "Laptop", "Apple", "27.490.000đ", 27490000L, "29.990.000đ", "4.9", 64,
                    "laptop_mac", "Giảm 8%", 18, 25, 9,
                    "Chip Apple M3 8-Core", "RAM 16GB · SSD 256GB", "13.6\" Liquid Retina 500 nit", "Pin 18 giờ · 1.24 kg"),
            new ProductItem("thinkpad-x1-carbon-g12", "TP-X1C12-U7", "ThinkPad X1 Carbon Gen 12 Core Ultra 7",
                    "Laptop", "Lenovo", "44.990.000đ", 44990000L, "47.500.000đ", "4.7", 19,
                    "laptop_mac", "Doanh nghiệp", 5, 7, 2,
                    "Intel Core Ultra 7 155U", "RAM 32GB · SSD 1TB", "14\" 2.8K OLED 120Hz", "Vỏ sợi Carbon · 1.09 kg"),
            new ProductItem("samsung-odyssey-g6-oled", "SAM-G60SD-27", "Samsung Odyssey G6 OLED 27\" 360Hz",
                    "Màn hình", "Samsung", "19.990.000đ", 19990000L, "22.490.000đ", "4.8", 21,
                    "desktop_windows", "Mới về", 4, 6, 2,
                    "27\" QHD QD-OLED", "360Hz · 0.03ms GTG", "Chống chói Glare Free", "HDMI 2.1 · DisplayPort 1.4"),
            new ProductItem("galaxy-s25-ultra-256", "SS-S25U-256", "Samsung Galaxy S25 Ultra 256GB Titan",
                    "Điện thoại", "Samsung", "29.990.000đ", 29990000L, "33.990.000đ", "4.8", 41,
                    "smartphone", "Trả góp 0%", 11, 15, 6,
                    "Snapdragon 8 Elite", "RAM 12GB · 256GB", "6.9\" Dynamic AMOLED 2X", "Camera 200MP · Bút S Pen")
    );

    public static final List<OrderPreview> SAMPLE_ORDERS = List.of(
            new OrderPreview("TC-2026-0842", "Hôm nay, 09:42", "PROCESSING", "Sẵn sàng nhận quầy",
                    "Nhận tại quầy (15')", "HN-01", "VNPay QR · Đã thanh toán",
                    "39.490.000đ", "MacBook Pro 14 M4 16GB/512GB × 1", 2, false),
            new OrderPreview("TC-2026-0819", "02/12/2026", "SHIPPING", "Đang giao hàng",
                    "Giao tận nơi nội thành", "HCM-01", "COD · Thanh toán khi nhận",
                    "13.890.000đ", "Dell UltraSharp U2723QE 27\" 4K × 1", 3, false),
            new OrderPreview("TC-2026-0765", "28/11/2026", "COMPLETED", "Hoàn tất",
                    "Nhận tại quầy", "HN-01", "VNPay QR · Đã thanh toán",
                    "31.490.000đ", "iPhone 16 Pro 256GB Titan × 1", 4, true),
            new OrderPreview("TC-2026-0710", "21/11/2026", "RETURN", "Đang xử lý đổi trả",
                    "Gửi kiểm định tại quầy", "DN-01", "VNPay · Hoàn tiền dự kiến",
                    "17.490.000đ", "ASUS Dual RTX 4070 SUPER OC × 1", 4, false)
    );

    @GetMapping("/products")
    public String products(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String brand,
            @RequestParam(required = false) Boolean inStock,
            Model model
    ) {
        String keyword = StringUtils.hasText(q) ? q.trim().toLowerCase(Locale.ROOT) : "";
        List<ProductItem> filtered = CATALOG.stream()
                .filter(p -> !StringUtils.hasText(category) || p.category().equalsIgnoreCase(category))
                .filter(p -> !StringUtils.hasText(brand) || p.brand().equalsIgnoreCase(brand))
                .filter(p -> inStock == null || !inStock || p.totalStock() > 0)
                .filter(p -> keyword.isEmpty()
                        || p.name().toLowerCase(Locale.ROOT).contains(keyword)
                        || p.sku().toLowerCase(Locale.ROOT).contains(keyword)
                        || p.category().toLowerCase(Locale.ROOT).contains(keyword)
                        || p.brand().toLowerCase(Locale.ROOT).contains(keyword)
                        || matchesVietnameseAlias(p.category(), keyword))
                .toList();

        model.addAttribute("products", filtered);
        model.addAttribute("query", q == null ? "" : q);
        model.addAttribute("selectedCategory", category == null ? "" : category);
        model.addAttribute("selectedBrand", brand == null ? "" : brand);
        model.addAttribute("inStockOnly", Boolean.TRUE.equals(inStock));
        model.addAttribute("categories", List.of("Laptop", "Điện thoại", "Màn hình", "Linh kiện PC"));
        model.addAttribute("brands", List.of("Apple", "Dell", "ASUS", "Lenovo", "Samsung"));
        return "product/list";
    }

    @GetMapping({"/products/detail", "/products/{slug}"})
    public String productDetail(@PathVariable(required = false) String slug, Model model) {
        ProductItem product = CATALOG.stream()
                .filter(p -> slug != null && p.slug().equalsIgnoreCase(slug))
                .findFirst()
                .orElse(CATALOG.get(0));
        model.addAttribute("product", product);
        model.addAttribute("relatedProducts", CATALOG.stream().filter(p -> !p.slug().equals(product.slug())).limit(4).toList());
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        return "product/detail";
    }

    @GetMapping("/compare")
    public String compare(Model model) {
        model.addAttribute("activeTab", "COMPARE");
        model.addAttribute("compareItems", CATALOG.subList(0, 3));
        model.addAttribute("wishlistItems", CATALOG.subList(0, 4));
        return "product/compare-wishlist";
    }

    @GetMapping("/wishlist")
    public String wishlist(Model model) {
        model.addAttribute("activeTab", "WISHLIST");
        model.addAttribute("compareItems", CATALOG.subList(0, 3));
        model.addAttribute("wishlistItems", CATALOG.subList(0, 4));
        return "product/compare-wishlist";
    }

    @GetMapping("/cart")
    public String cart(Model model) {
        model.addAttribute("cartItems", List.of(CATALOG.get(0), CATALOG.get(2)));
        model.addAttribute("savedItems", List.of(CATALOG.get(1), CATALOG.get(3)));
        return "cart/index";
    }

    @GetMapping("/checkout")
    public String checkout(Model model) {
        model.addAttribute("checkoutItems", List.of(CATALOG.get(0), CATALOG.get(2)));
        model.addAttribute("stores", storeRepository.findByActiveTrueOrderByIdAsc());
        return "order/checkout";
    }

    @GetMapping({"/order/success", "/payments/vnpay/return"})
    public String orderSuccess(@RequestParam(required = false, defaultValue = "TC-2026-0842") String orderCode, Model model) {
        model.addAttribute("orderCode", orderCode);
        model.addAttribute("orderItems", List.of(CATALOG.get(0)));
        return "order/success";
    }

    @GetMapping("/orders")
    public String orders(Model model) {
        model.addAttribute("orders", SAMPLE_ORDERS);
        return "order/list";
    }

    private boolean matchesVietnameseAlias(String category, String keyword) {
        if ("Điện thoại".equals(category) && (keyword.contains("dien thoai") || keyword.contains("phone"))) return true;
        if ("Màn hình".equals(category) && (keyword.contains("man hinh") || keyword.contains("monitor"))) return true;
        return "Linh kiện PC".equals(category) && (keyword.contains("linh kien") || keyword.contains("pc"));
    }
}
