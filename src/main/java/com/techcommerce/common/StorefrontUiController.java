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
            String rating, int reviewCount, String icon, String imageUrl, String badgeText,
            int stockHn, int stockHcm, int stockDn,
            String spec1, String spec2, String spec3, String spec4
    ) {
        public int totalStock() {
            return stockHn + stockHcm + stockDn;
        }
    }

    public static final String HERO_IMAGE_URL =
            "https://lh3.googleusercontent.com/aida-public/AB6AXuD6CLZThpqpu8FWXRQfMbRgOG77HD6pF3PzViQ2ciA-tUmIOEFDrZUjtVmjW4II8Ays6kzE4EHNcUlADU5ef988aSkiibAvJwErM377dMFjl25rNAsUSMx8AuRAVQ9wV5d1xWqBnQlFo8FLOed_fvk44ajw41RTB8jcENeFR2By9gvzQaSTBgug2pKSBHcFJvPeL8ZBWnYBFMr1uC0qgOXvFU6Zz0XrxIqt0vkpBlI95Dhw9RGMK2lVhE5L7Quf2Xc";

    public static final List<String> DETAIL_GALLERY = List.of(
            "https://lh3.googleusercontent.com/aida-public/AB6AXuBEQ8VNQM-lSTV2SqnyJ2scDmYxtN-5KqdTxfyz9N-PCf4Kq9cVgQqTBL_i6egPdAEynkB5wccwGMXD6AlRsRem0X7qomL_JcHL3RlXQ_4fjTVhXZnHT7M0XYwnDOjlzDrm7nUSKQgoCcVmKr6znsOHw36DMOKTnFHReGZyo3zHyU-To0I8kQYs1ApFOfDKBd2Nmm5_Pq9x3wts1pArgC4B3xIFEH36rVbTZuNaJYZyikPwrynDHqZGzDkGg7Wafvw",
            "https://lh3.googleusercontent.com/aida-public/AB6AXuAjA8lIDIj-RxmLD90aJ3s8TXT28Tuhr1Q2I8AGIXjXJjSa1W0Yuet3YzP-ACzIlV2-dKcXF-ghOBEW0ohezboWYHzKqkXi3QqTgdWBav4rkTMwlSr66Lt-b_jiz07LyqR9gwMtFuLqg7Fc2Ei4Do21ZLU49EFeSD7zEpQqkcDRjA0w0XWuwS1GaDbEGWh8NdCwq0MDetMFKEO8WgSXhJb4dOz_3gGI9xHOVZ7MoN48DrnIcI4R4MJs5A_rSlAunSA",
            "https://lh3.googleusercontent.com/aida-public/AB6AXuC8PPIMdacpWzXbA9AFoiHklQz3dOey_i1KdWpLdrdMxhWtWGFlNbToGTX7S6BzBMNUlclM6IBettzdxT6LFlxVcR3PYrQcuE2wlNhvADEYcemtDqV4URPwTczPhhSeV8YiUaiSAvIkKCSmYDs41eLB-nralkrjJdQ5XdU9a3FNAd2PerIKx1D1S9YoSkWOaoXnAfPWitkHpFRF0u7gT4wxrU7z8KPr1kVzxcoADFxGQYiF2Wd4Q2B2v_kP21gdHi8",
            "https://lh3.googleusercontent.com/aida-public/AB6AXuCx6WorRIM55r7wW-mn_OoeMzk9U7cqosuDS6JZVSJIwBR-EtDPq_J6T4BNYEDgpSDtQBLInuMyPuj1AbAQX9OEvYi82NWL84NNIjf3b_TcFKeLZECiek3y6ida15FX9jc7RcEEy_68JxJRkYicNqFPVWOdWr9XqqYAqq7DOH1Mt4t3go65V4hBKwVNf0ZA_EA3ClGemaN6_A3XneEv4-Bs2PUJyZx0HX2DBSoGJlP3eNoyWg0GEYrWaJ44HWHShaY"
    );

    public record OrderPreview(
            String code, String createdAt, String statusKey, String statusLabel,
            String fulfillment, String branchCode, String paymentMethod,
            String totalText, String itemSummary, int stepIndex, boolean returnEligible
    ) {}

    public static final List<ProductItem> CATALOG = List.of(
            new ProductItem("macbook-pro-14-m4", "MBP14-M4-16-512", "MacBook Pro 14 M4 16GB/512GB",
                    "Laptop", "Apple", "39.990.000đ", 39990000L, "42.990.000đ", "4.9", 48,
                    "laptop_mac",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuBEQ8VNQM-lSTV2SqnyJ2scDmYxtN-5KqdTxfyz9N-PCf4Kq9cVgQqTBL_i6egPdAEynkB5wccwGMXD6AlRsRem0X7qomL_JcHL3RlXQ_4fjTVhXZnHT7M0XYwnDOjlzDrm7nUSKQgoCcVmKr6znsOHw36DMOKTnFHReGZyo3zHyU-To0I8kQYs1ApFOfDKBd2Nmm5_Pq9x3wts1pArgC4B3xIFEH36rVbTZuNaJYZyikPwrynDHqZGzDkGg7Wafvw",
                    "Sẵn hàng 15'", 14, 19, 7,
                    "Chip Apple M4 10-Core", "RAM 16GB · SSD 512GB", "14.2\" Liquid Retina XDR 120Hz", "Pin 24 giờ · 1.55 kg"),
            new ProductItem("iphone-16-pro-256", "IP16P-256-TI", "iPhone 16 Pro 256GB Titan Tự nhiên",
                    "Điện thoại", "Apple", "31.490.000đ", 31490000L, "32.990.000đ", "4.9", 92,
                    "smartphone",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuCA___y3IeOuGFnJlyYojP5AU-QTUL0QOKXiSsVaK_URiyQu9tqsq2lI80WYRzI_gCW3T__4-u72Arc305Ppk84V2NRFIHZMJyBedX8rniE4l2LgVe3YkBIVqR_EVg5ex62thlDCNmSRph967BbXKBiKtav8ZkZKWKDrVfPTF5ne96pbpLRnoAYp6W_RZV9xCCdEfxOTLqdd43T249cwZ1vZtSHDoOaqj_cpNh0fgeTRWVtYKXBk-Vxl0cH1pFevm8",
                    "Bán chạy", 22, 31, 11,
                    "Chip A18 Pro 3nm", "256GB NVMe", "6.3\" Super Retina XDR 120Hz", "Camera 48MP · USB-C 10Gbps"),
            new ProductItem("dell-ultrasharp-u2723qe", "DELL-U2723QE", "Dell UltraSharp U2723QE 27\" 4K IPS Black",
                    "Màn hình", "Dell", "13.890.000đ", 13890000L, "15.200.000đ", "4.8", 35,
                    "desktop_windows",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuBnD_4ZZKVNVk0KdcV-GE6mGNYul7hW8E_TZtU_yGlS1ULLIiR8Jc1I2jzQuWfrbzCPR6bSV1uzGOTGn0aEnxNCEmyojPaFm1pW9SJNXZrz_ijhp3fdNi9qVwqT_QJEHbCHQa3lm6N520ojEzt9G2nDWUHQ_FghzYxh1h3zym-0zVa-GnOxT79cCzz9ZiZeBVrhTqz7kM8yvLXWeQnK3VxXAJLmmEq3aHj1a73GfU8WKGvcbmQ8MSQEhSI-9xSfwhs",
                    "Sẵn hàng 15'", 9, 12, 4,
                    "27\" 4K UHD (3840×2160)", "IPS Black · 2000:1", "98% DCI-P3 · USB-C 90W PD", "Hub RJ45 · Xoay dọc 90°"),
            new ProductItem("asus-dual-rtx-4070-super", "ASUS-4070S-12G", "ASUS Dual RTX 4070 SUPER OC 12GB",
                    "Linh kiện PC", "ASUS", "17.490.000đ", 17490000L, "18.990.000đ", "4.8", 27,
                    "memory",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuDeTexsWQG9PkFy_f6CzKbZLJwOmJX3ZUIDteASljnWcmBG7wqtcFP2gJmLFSWgYBfZ29nq9xqZVec4OePVBEshv_le7U5XuH24xlWTp5zACTjyqlyLqHhkYjumqwhdqEg9TuShjl-JoChj1-WQ5KO6YhDpkStG9G7HSI_ArwEw3hvPHNpdZ4JyfEsaa54yFIKXSaKVKO3MVVR48n-gf2BOHnLQ_d93fx08W67yaTQ0GfLlKkrsVYBMLBAYX1U7524",
                    "Sẵn hàng 15'", 6, 8, 3,
                    "12GB GDDR6X · 192-bit", "Boost Clock 2550 MHz", "2 quạt Axial-tech · 2.56 slot", "Nguồn khuyến nghị 650W"),
            new ProductItem("macbook-air-13-m3", "MBA13-M3-16-256", "MacBook Air 13 M3 16GB/256GB",
                    "Laptop", "Apple", "27.490.000đ", 27490000L, "29.990.000đ", "4.9", 64,
                    "laptop_mac",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuCU5wfvQzq1y0nBUTiL33drJ-6ib4o8nBFqpiRTD51grZOShlxrHcsn1peOAVjkT3XK6LK28_6qWlts7AEUPqdsifOdYx2R3miy4liVtSa_UM_H9kBxjNXZ6RvVZwtf3eF22ex2WJ8TN3TmQo49ZE-u3cJI_dNJv8737n1v74ghVZAbui7XGvEUqqMJHqYMxdwiQC3D6kNpuNK4jAylZMdRP5jY_xGx73EsU2bXrQECmfnByHJ5fv5_pxxy4jFJdek",
                    "Giảm 8%", 18, 25, 9,
                    "Chip Apple M3 8-Core", "RAM 16GB · SSD 256GB", "13.6\" Liquid Retina 500 nit", "Pin 18 giờ · 1.24 kg"),
            new ProductItem("thinkpad-x1-carbon-g12", "TP-X1C12-U7", "ThinkPad X1 Carbon Gen 12 Core Ultra 7",
                    "Laptop", "Lenovo", "44.990.000đ", 44990000L, "47.500.000đ", "4.7", 19,
                    "laptop_mac",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuBERh5AmXB0LoIkXUn5CPR2z3BiLDq72HtkTEDfC7QrBChiBbTnyLCEDlqCXTEFStuMvfBasTuGLeScq-FMMeft6fPuNzEXPxmqRho9pNXVir0JlZ-izmlHLPoVOTTwoB7mfuLcrmmJ5jmFVd9UjrebA8N7Wn6hN8r99ebPcV3qQoVHS4tuUNjLKkow2sMejzWz6qDHiP0UcM-z2ezHTNGWbMq2Wo-2S4UC_IsGUHpM5j7Wy90RjFd3DYJeXxHVwXk",
                    "Doanh nghiệp", 5, 7, 2,
                    "Intel Core Ultra 7 155U", "RAM 32GB · SSD 1TB", "14\" 2.8K OLED 120Hz", "Vỏ sợi Carbon · 1.09 kg"),
            new ProductItem("asus-zenbook-14-oled", "ASUS-UX3405-U7", "ASUS Zenbook 14 OLED Core Ultra 7",
                    "Laptop", "ASUS", "28.990.000đ", 28990000L, "31.490.000đ", "4.8", 21,
                    "laptop_mac",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuBIOJYaD53r6uoQhw6kgX08Wy01RDY20DqDqySuBFDE1PP4Qm-LvysKB2yPC1oq6OypAdAZ7jJ-4PrglaA1_tsquvpz7EjPYuEvP0rHUATKbDftI_UctTxtLSFBhMOYh2CKpa5KPeiI9mqmNWvaGILitHevTfzORf9Ercvj0j3jYa0VFllcLHngEZYPtLbArToJA_9v_85_O4jHQ93Jgg2iq9sfXbmAnbyAaElpESIxOi2TTVp4SS9f7fXIQnzuFsI",
                    "Mới về", 8, 11, 4,
                    "Intel Core Ultra 7 155H", "RAM 16GB · SSD 1TB", "14\" 3K OLED 120Hz", "Mỏng 14.9mm · 1.2 kg"),
            new ProductItem("dell-xps-13-9340", "DELL-XPS13-9340", "Dell XPS 13 9340 Core Ultra 7 Platinum",
                    "Laptop", "Dell", "37.990.000đ", 37990000L, "40.500.000đ", "4.8", 41,
                    "laptop_mac",
                    "https://lh3.googleusercontent.com/aida-public/AB6AXuAR_XYwmjiLqbxDxsSLJGEkB751j8CewoS2KT8xTznYRjm5i2g8_rBaL_BCY087HK-srA3LTJOTl03u_k8ieq9n57w75xiN6glU0z1DXEyjxfl_i9FcquKNcaHCKaDnKS9H826v-SksdSuD4DYynJpbZWlOdrzx1PfXy_0SbIxacOknwIxUmLOYgRqegg___aeIdxtwGXcwsN1POX-iPdkGk73boJoJXg2N24xRYDg7afMI52Suq6xLY9ODDGEhB_I",
                    "Trả góp 0%", 7, 10, 4,
                    "Intel Core Ultra 7 155H", "RAM 16GB · SSD 512GB", "13.4\" FHD+ InfinityEdge 120Hz", "Nhôm CNC · 1.19 kg")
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
        model.addAttribute("galleryImages", DETAIL_GALLERY);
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
