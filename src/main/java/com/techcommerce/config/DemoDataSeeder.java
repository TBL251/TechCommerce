package com.techcommerce.config;

import com.techcommerce.auth.User;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.catalog.Brand;
import com.techcommerce.catalog.BrandRepository;
import com.techcommerce.catalog.Category;
import com.techcommerce.catalog.CategoryRepository;
import com.techcommerce.catalog.Product;
import com.techcommerce.catalog.ProductRepository;
import com.techcommerce.catalog.ProductService;
import com.techcommerce.catalog.ProductVariant;
import com.techcommerce.catalog.ProductVariantRepository;
import com.techcommerce.catalog.Voucher;
import com.techcommerce.catalog.VoucherRepository;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreInventory;
import com.techcommerce.store.StoreInventoryRepository;
import com.techcommerce.store.StoreRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;

@Component
public class DemoDataSeeder implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(DemoDataSeeder.class);

    private final StoreRepository storeRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final BrandRepository brandRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository variantRepository;
    private final StoreInventoryRepository inventoryRepository;
    private final VoucherRepository voucherRepository;
    private final PasswordEncoder passwordEncoder;
    private final boolean seedOnStartup;

    public DemoDataSeeder(
            StoreRepository storeRepository,
            UserRepository userRepository,
            CategoryRepository categoryRepository,
            BrandRepository brandRepository,
            ProductRepository productRepository,
            ProductVariantRepository variantRepository,
            StoreInventoryRepository inventoryRepository,
            VoucherRepository voucherRepository,
            PasswordEncoder passwordEncoder,
            @Value("${app.seed-demo-data:false}") boolean seedOnStartup
    ) {
        this.storeRepository = storeRepository;
        this.userRepository = userRepository;
        this.categoryRepository = categoryRepository;
        this.brandRepository = brandRepository;
        this.productRepository = productRepository;
        this.variantRepository = variantRepository;
        this.inventoryRepository = inventoryRepository;
        this.voucherRepository = voucherRepository;
        this.passwordEncoder = passwordEncoder;
        this.seedOnStartup = seedOnStartup;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (seedOnStartup) {
            checkLocalEnvFileSync();
            seedIfEmpty();
        }
    }

    private void checkLocalEnvFileSync() {
        try {
            java.nio.file.Path examplePath = java.nio.file.Path.of(".env.example");
            java.nio.file.Path envPath = java.nio.file.Path.of(".env");
            if (!java.nio.file.Files.exists(examplePath)) {
                return;
            }
            if (!java.nio.file.Files.exists(envPath)) {
                log.warn("[CANH BAO .env] Chua tìm thấy file .env trên máy cá nhân. Hãy sao chép từ .env.example sang .env!");
                return;
            }
            java.util.Set<String> exampleKeys = parseEnvKeys(examplePath);
            java.util.Set<String> localKeys = parseEnvKeys(envPath);
            exampleKeys.removeAll(localKeys);
            if (!exampleKeys.isEmpty()) {
                log.warn("[CANH BAO .env] File .env của bạn đang thiếu {} biến mới so với .env.example: {}. Hãy bổ sung vào .env!",
                        exampleKeys.size(), exampleKeys);
            }
        } catch (Exception ignored) {
            // Không chặn khởi động ứng dụng nếu không đọc được file
        }
    }

    private static java.util.Set<String> parseEnvKeys(java.nio.file.Path path) throws java.io.IOException {
        java.util.Set<String> keys = new java.util.LinkedHashSet<>();
        for (String line : java.nio.file.Files.readAllLines(path)) {
            String trimmed = line.trim();
            if (!trimmed.isEmpty() && !trimmed.startsWith("#") && trimmed.contains("=")) {
                keys.add(trimmed.substring(0, trimmed.indexOf('=')).trim());
            }
        }
        return keys;
    }

    @Transactional
    public void seedIfEmpty() {
        Store hn = ensureStore("HN-01", "TechCommerce Hà Nội", "120 Cầu Giấy, Quận Cầu Giấy", "Hà Nội", "02438889999");
        Store hcm = ensureStore("HCM-01", "TechCommerce TP.HCM", "245 Nguyễn Thị Minh Khai, Quận 1", "TP.HCM", "02838889999");
        Store dn = ensureStore("DN-01", "TechCommerce Đà Nẵng", "88 Nguyễn Văn Linh, Quận Hải Châu", "Đà Nẵng", "02363888999");

        String defaultHash = passwordEncoder.encode("Password123!");
        ensureUser("admin@techcommerce.store", "Quản Trị Tổng", "0901000001", defaultHash, "ADMIN", null);
        ensureUser("staff.hn@techcommerce.store", "Nhân Viên Chi Nhánh Hà Nội", "0901000002", defaultHash, "STAFF", hn.getId());
        ensureUser("staff.hcm@techcommerce.store", "Nhân Viên Chi Nhánh TP.HCM", "0901000003", defaultHash, "STAFF", hcm.getId());
        ensureUser("customer@techcommerce.store", "Khách Hàng Mẫu", "0901000004", defaultHash, "CUSTOMER", null);

        seedCatalogAndInventory(hn, hcm, dn);
        log.info("Ensured demo stores (HN-01, HCM-01, DN-01), default accounts, catalog, inventory, and vouchers are seeded.");
    }

    private void seedCatalogAndInventory(Store hn, Store hcm, Store dn) {
        Category catLaptop = ensureCategory("laptop-workstation", "Laptop & Workstation", "ThinkPad, MacBook Pro, Dell Precision, ROG");
        Category catPhone = ensureCategory("dien-thoai-tablet", "Điện thoại & Tablet", "iPhone, Galaxy Ultra, iPad Pro chính hãng");
        Category catPart = ensureCategory("linh-kien-pc", "Linh kiện & PC Custom", "CPU, GPU RTX, Mainboard, RAM DDR5, SSD NVMe");
        Category catMonitor = ensureCategory("man-hinh-phu-kien", "Màn hình & Phụ kiện", "Màn hình 4K OLED, bàn phím cơ, chuột không dây");

        Brand brApple = ensureBrand("apple", "Apple");
        Brand brLenovo = ensureBrand("lenovo", "Lenovo");
        Brand brSamsung = ensureBrand("samsung", "Samsung");
        Brand brAsus = ensureBrand("asus", "ASUS");

        Product mbp = ensureProduct(
                catLaptop, brApple, "macbook-pro-14-m3-pro", "MacBook Pro 14 M3 Pro 18GB 512GB",
                "Chip Apple M3 Pro 11-core CPU, 14-core GPU, màn hình Liquid Retina XDR 120Hz",
                "MacBook Pro 14 inch M3 Pro chính hãng Apple Việt Nam (VN/A), bảo hành 12 tháng tại toàn bộ hệ thống.",
                "{\"CPU\":\"Apple M3 Pro 11-core\",\"RAM\":\"18GB Unified\",\"SSD\":\"512GB NVMe\",\"Màn hình\":\"14.2 inch Liquid Retina XDR 120Hz\",\"Pin\":\"70Wh (Lên đến 18 giờ)\"}",
                true
        );
        ProductVariant mbpVar = ensureVariant(mbp, "MBP14-M3P-18-512", "18GB / 512GB / Space Black", "Space Black", "18GB/512GB",
                new BigDecimal("49990000"), new BigDecimal("52990000"));
        ensureStock(hn, mbpVar, 10);
        ensureStock(hcm, mbpVar, 14);
        ensureStock(dn, mbpVar, 3);

        Product thinkpad = ensureProduct(
                catLaptop, brLenovo, "thinkpad-x1-carbon-gen-12", "ThinkPad X1 Carbon Gen 12 Ultra 7 32GB 1TB",
                "Intel Core Ultra 7 155H, 32GB LPDDR5x, 1TB PCIe Gen4, màn hình 2.8K OLED 120Hz siêu nhẹ 1.09kg",
                "Dòng laptop doanh nhân cao cấp chuẩn quân đội MIL-STD-810H với bàn phím ThinkPad trứ danh.",
                "{\"CPU\":\"Intel Core Ultra 7 155H\",\"RAM\":\"32GB LPDDR5x 6400MHz\",\"SSD\":\"1TB PCIe Gen4\",\"Màn hình\":\"14 inch 2.8K OLED 120Hz\",\"Trọng lượng\":\"1.09 kg\"}",
                true
        );
        ProductVariant tpVar = ensureVariant(thinkpad, "TP-X1C12-U7-32-1T", "Ultra 7 / 32GB / 1TB / Black", "Carbon Black", "32GB/1TB",
                new BigDecimal("46900000"), new BigDecimal("49500000"));
        ensureStock(hn, tpVar, 8);
        ensureStock(hcm, tpVar, 6);
        ensureStock(dn, tpVar, 2);

        Product iphone = ensureProduct(
                catPhone, brApple, "iphone-16-pro-max-256gb", "Điện thoại iPhone 16 Pro Max 256GB Chính hãng VN/A",
                "Chip A18 Pro 3nm, khung Titan cấp độ 5, màn hình 6.9 inch Super Retina XDR, quay 4K 120fps Dolby Vision",
                "iPhone 16 Pro Max chính hãng VN/A nguyên seal, sẵn hàng nhận ngay tại quầy sau 15 phút.",
                "{\"CPU\":\"Apple A18 Pro\",\"RAM\":\"8GB\",\"Bộ nhớ\":\"256GB\",\"Màn hình\":\"6.9 inch Super Retina XDR 120Hz\",\"Camera\":\"48MP Fusion + 48MP Ultra Wide + 12MP 5x\"}",
                true
        );
        ProductVariant ipVar = ensureVariant(iphone, "IP16PM-256-TITAN", "256GB / Titan Tự Nhiên", "Titan Tự Nhiên", "256GB",
                new BigDecimal("33990000"), new BigDecimal("34990000"));
        ensureStock(hn, ipVar, 15);
        ensureStock(hcm, ipVar, 20);
        ensureStock(dn, ipVar, 4);

        Product rtx = ensureProduct(
                catPart, brAsus, "asus-rog-strix-rtx-4080-super", "Card màn hình ASUS ROG Strix GeForce RTX 4080 SUPER 16GB",
                "Kiến trúc NVIDIA Ada Lovelace, 16GB GDDR6X, 3 quạt Axial-tech tản nhiệt buồng hơi",
                "Linh kiện đồ họa cao cấp cho dàn PC Workstation, AI và Gaming 4K.",
                "{\"GPU\":\"NVIDIA GeForce RTX 4080 SUPER\",\"VRAM\":\"16GB GDDR6X 256-bit\",\"Xung nhịp\":\"2670 MHz (OC Mode)\",\"Nguồn khuyến nghị\":\"850W ATX 3.0\"}",
                false
        );
        ProductVariant rtxVar = ensureVariant(rtx, "ROG-RTX4080S-16G", "16GB GDDR6X OC Edition", "Black", "16GB",
                new BigDecimal("31500000"), new BigDecimal("33900000"));
        ensureStock(hn, rtxVar, 5);
        ensureStock(hcm, rtxVar, 7);
        ensureStock(dn, rtxVar, 1);

        Product monitor = ensureProduct(
                catMonitor, brSamsung, "man-hinh-samsung-odyssey-oled-g8", "Màn hình Samsung Odyssey OLED G8 32 inch 4K 240Hz",
                "Tấm nền QD-OLED 4K UHD, tần số quét 240Hz, phản hồi 0.03ms, chống chói Glare Free",
                "Màn hình đồ họa & giải trí 4K QD-OLED thế hệ mới tích hợp tản nhiệt Pulsating Heat Pipe.",
                "{\"Kích thước\":\"32 inch\",\"Độ phân giải\":\"4K UHD (3840 x 2160)\",\"Tấm nền\":\"QD-OLED 240Hz\",\"Thời gian phản hồi\":\"0.03ms (GtG)\"}",
                false
        );
        ProductVariant monVar = ensureVariant(monitor, "SS-OLED-G8-32-4K", "32 inch / 4K / 240Hz Silver", "Silver", "32 inch 4K",
                new BigDecimal("25990000"), new BigDecimal("28990000"));
        ensureStock(hn, monVar, 6);
        ensureStock(hcm, monVar, 8);
        ensureStock(dn, monVar, 2);

        ensureVoucher("TECH500K", "Giảm 500.000đ cho đơn hàng từ 15.000.000đ trên toàn hệ thống",
                "FIXED", new BigDecimal("500000"), new BigDecimal("15000000"), null, null, 200);
        ensureVoucher("TECH10", "Giảm 10% (tối đa 1.500.000đ) cho đơn từ 10.000.000đ",
                "PERCENT", new BigDecimal("10"), new BigDecimal("10000000"), new BigDecimal("1500000"), null, 100);
    }

    private Category ensureCategory(String slug, String name, String description) {
        return categoryRepository.findBySlug(slug).orElseGet(() -> {
            Category c = new Category();
            c.setSlug(slug);
            c.setName(name);
            c.setDescription(description);
            c.setActive(true);
            return categoryRepository.save(c);
        });
    }

    private Brand ensureBrand(String slug, String name) {
        return brandRepository.findBySlug(slug).orElseGet(() -> {
            Brand b = new Brand();
            b.setSlug(slug);
            b.setName(name);
            b.setActive(true);
            return brandRepository.save(b);
        });
    }

    private Product ensureProduct(
            Category category,
            Brand brand,
            String slug,
            String name,
            String shortDesc,
            String desc,
            String specsJson,
            boolean featured
    ) {
        return productRepository.findBySlug(slug).orElseGet(() -> {
            Product p = new Product();
            p.setCategory(category);
            p.setBrand(brand);
            p.setSlug(slug);
            p.setName(name);
            p.setShortDescription(shortDesc);
            p.setDescription(desc);
            p.setSpecsJson(specsJson);
            p.setFeatured(featured);
            p.setActive(true);
            p.setSearchNorm(ProductService.buildSearchNorm(name, brand.getName(), category.getName(), shortDesc));
            return productRepository.save(p);
        });
    }

    private ProductVariant ensureVariant(
            Product product,
            String sku,
            String variantName,
            String color,
            String storage,
            BigDecimal price,
            BigDecimal originalPrice
    ) {
        return variantRepository.findBySku(sku).orElseGet(() -> {
            ProductVariant v = new ProductVariant();
            v.setProduct(product);
            v.setSku(sku);
            v.setVariantName(variantName);
            v.setColor(color);
            v.setStorage(storage);
            v.setPrice(price);
            v.setOriginalPrice(originalPrice);
            v.setActive(true);
            ProductVariant saved = variantRepository.save(v);
            product.getVariants().add(saved);
            return saved;
        });
    }

    private void ensureStock(Store store, ProductVariant variant, int quantity) {
        if (store == null || variant == null) {
            return;
        }
        inventoryRepository.findByStoreIdAndVariantId(store.getId(), variant.getId()).orElseGet(() -> {
            StoreInventory si = new StoreInventory();
            si.setStore(store);
            si.setVariant(variant);
            si.setQuantity(quantity);
            return inventoryRepository.save(si);
        });
    }

    private void ensureVoucher(
            String code,
            String description,
            String discountType,
            BigDecimal discountValue,
            BigDecimal minOrderAmount,
            BigDecimal maxDiscountAmount,
            Long storeId,
            int usageLimit
    ) {
        if (voucherRepository.existsByCodeIgnoreCase(code)) {
            return;
        }
        Voucher v = new Voucher();
        v.setCode(code);
        v.setDescription(description);
        v.setDiscountType(discountType);
        v.setDiscountValue(discountValue);
        v.setMinOrderAmount(minOrderAmount);
        v.setMaxDiscountAmount(maxDiscountAmount);
        v.setStoreId(storeId);
        v.setUsageLimit(usageLimit);
        v.setUsedCount(0);
        v.setStartsAt(Instant.now().minus(1, ChronoUnit.DAYS));
        v.setEndsAt(Instant.now().plus(90, ChronoUnit.DAYS));
        v.setActive(true);
        voucherRepository.save(v);
    }

    private Store ensureStore(String code, String name, String address, String city, String phone) {
        return storeRepository.findByCode(code).orElseGet(() -> {
            Store st = new Store();
            st.setCode(code);
            st.setName(name);
            st.setAddress(address);
            st.setCity(city);
            st.setPhone(phone);
            st.setOpeningHours("08:00 - 21:30");
            st.setActive(true);
            return storeRepository.save(st);
        });
    }

    private void ensureUser(String email, String fullName, String phone, String passwordHash, String role, Long storeId) {
        if (userRepository.existsByEmailIgnoreCase(email)) {
            return;
        }
        User u = new User();
        u.setEmail(email);
        u.setFullName(fullName);
        u.setPhone(phone);
        u.setPasswordHash(passwordHash);
        u.setRole(role);
        u.setStoreId(storeId);
        u.setAuthProvider("LOCAL");
        u.setEnabled(true);
        userRepository.save(u);
    }
}
