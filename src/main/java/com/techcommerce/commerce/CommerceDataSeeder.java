package com.techcommerce.commerce;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.io.InputStream;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;

@Component
public class CommerceDataSeeder {

    public static final String HERO_IMAGE_URL =
            "https://lh3.googleusercontent.com/aida-public/AB6AXuD6CLZThpqpu8FWXRQfMbRgOG77HD6pF3PzViQ2ciA-tUmIOEFDrZUjtVmjW4II8Ays6kzE4EHNcUlADU5ef988aSkiibAvJwErM377dMFjl25rNAsUSMx8AuRAVQ9wV5d1xWqBnQlFo8FLOed_fvk44ajw41RTB8jcENeFR2By9gvzQaSTBgug2pKSBHcFJvPeL8ZBWnYBFMr1uC0qgOXvFU6Zz0XrxIqt0vkpBlI95Dhw9RGMK2lVhE5L7Quf2Xc";

    private static final String MBP_GALLERY = String.join("|",
            "https://lh3.googleusercontent.com/aida-public/AB6AXuBEQ8VNQM-lSTV2SqnyJ2scDmYxtN-5KqdTxfyz9N-PCf4Kq9cVgQqTBL_i6egPdAEynkB5wccwGMXD6AlRsRem0X7qomL_JcHL3RlXQ_4fjTVhXZnHT7M0XYwnDOjlzDrm7nUSKQgoCcVmKr6znsOHw36DMOKTnFHReGZyo3zHyU-To0I8kQYs1ApFOfDKBd2Nmm5_Pq9x3wts1pArgC4B3xIFEH36rVbTZuNaJYZyikPwrynDHqZGzDkGg7Wafvw",
            "https://lh3.googleusercontent.com/aida-public/AB6AXuAjA8lIDIj-RxmLD90aJ3s8TXT28Tuhr1Q2I8AGIXjXJjSa1W0Yuet3YzP-ACzIlV2-dKcXF-ghOBEW0ohezboWYHzKqkXi3QqTgdWBav4rkTMwlSr66Lt-b_jiz07LyqR9gwMtFuLqg7Fc2Ei4Do21ZLU49EFeSD7zEpQqkcDRjA0w0XWuwS1GaDbEGWh8NdCwq0MDetMFKEO8WgSXhJb4dOz_3gGI9xHOVZ7MoN48DrnIcI4R4MJs5A_rSlAunSA",
            "https://lh3.googleusercontent.com/aida-public/AB6AXuC8PPIMdacpWzXbA9AFoiHklQz3dOey_i1KdWpLdrdMxhWtWGFlNbToGTX7S6BzBMNUlclM6IBettzdxT6LFlxVcR3PYrQcuE2wlNhvADEYcemtDqV4URPwTczPhhSeV8YiUaiSAvIkKCSmYDs41eLB-nralkrjJdQ5XdU9a3FNAd2PerIKx1D1S9YoSkWOaoXnAfPWitkHpFRF0u7gT4wxrU7z8KPr1kVzxcoADFxGQYiF2Wd4Q2B2v_kP21gdHi8",
            "https://lh3.googleusercontent.com/aida-public/AB6AXuCx6WorRIM55r7wW-mn_OoeMzk9U7cqosuDS6JZVSJIwBR-EtDPq_J6T4BNYEDgpSDtQBLInuMyPuj1AbAQX9OEvYi82NWL84NNIjf3b_TcFKeLZECiek3y6ida15FX9jc7RcEEy_68JxJRkYicNqFPVWOdWr9XqqYAqq7DOH1Mt4t3go65V4hBKwVNf0ZA_EA3ClGemaN6_A3XneEv4-Bs2PUJyZx0HX2DBSoGJlP3eNoyWg0GEYrWaJ44HWHShaY"
    );

    private final CategoryRepository categoryRepository;
    private final BrandRepository brandRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository variantRepository;
    private final BranchInventoryRepository inventoryRepository;
    private final VoucherRepository voucherRepository;
    private final ShopOrderRepository orderRepository;
    private final ReturnRequestRepository returnRequestRepository;
    private final ProductQuestionRepository questionRepository;
    private final SupportMessageRepository supportMessageRepository;
    private final WishlistItemRepository wishlistItemRepository;
    private final StoreRepository storeRepository;
    private final UserRepository userRepository;

    public CommerceDataSeeder(
            CategoryRepository categoryRepository,
            BrandRepository brandRepository,
            ProductRepository productRepository,
            ProductVariantRepository variantRepository,
            BranchInventoryRepository inventoryRepository,
            VoucherRepository voucherRepository,
            ShopOrderRepository orderRepository,
            ReturnRequestRepository returnRequestRepository,
            ProductQuestionRepository questionRepository,
            SupportMessageRepository supportMessageRepository,
            WishlistItemRepository wishlistItemRepository,
            StoreRepository storeRepository,
            UserRepository userRepository
    ) {
        this.categoryRepository = categoryRepository;
        this.brandRepository = brandRepository;
        this.productRepository = productRepository;
        this.variantRepository = variantRepository;
        this.inventoryRepository = inventoryRepository;
        this.voucherRepository = voucherRepository;
        this.orderRepository = orderRepository;
        this.returnRequestRepository = returnRequestRepository;
        this.questionRepository = questionRepository;
        this.supportMessageRepository = supportMessageRepository;
        this.wishlistItemRepository = wishlistItemRepository;
        this.storeRepository = storeRepository;
        this.userRepository = userRepository;
    }

    @Transactional
    @CacheEvict(value = {"categories", "brands", "stores", "activeProducts"}, allEntries = true)
    public void seedIfEmpty() {
        List<Store> stores = storeRepository.findByActiveTrueOrderByIdAsc();
        if (stores.isEmpty()) {
            return;
        }
        Store hn = stores.stream().filter(s -> "HN-01".equals(s.getCode())).findFirst().orElse(stores.get(0));
        Store hcm = stores.stream().filter(s -> "HCM-01".equals(s.getCode())).findFirst().orElse(stores.get(0));
        Store dn = stores.stream().filter(s -> "DN-01".equals(s.getCode())).findFirst().orElse(stores.get(0));

        Category catLaptop = ensureCategory("laptop", "Laptop", "MacBook, Ultrabook", "laptop_mac", 1);
        Category catPhone = ensureCategory("dien-thoai", "Điện thoại", "iPhone, Flagship", "smartphone", 2);
        Category catParts = ensureCategory("linh-kien-pc", "Linh kiện PC", "VGA, CPU, RAM, SSD", "memory", 3);
        Category catMonitor = ensureCategory("man-hinh", "Màn hình", "4K, Đồ họa, Gaming", "desktop_windows", 4);
        Category catGear = ensureCategory("phu-kien", "Phụ kiện", "Tai nghe, Phím, Chuột", "headphones", 5);
        Category catTablet = ensureCategory("may-tinh-bang", "Máy tính bảng", "iPad, Galaxy Tab", "tablet_mac", 6);
        Category catWatch = ensureCategory("dong-ho-thong-minh", "Đồng hồ thông minh", "Apple Watch, Garmin", "watch", 7);
        Category catAudio = ensureCategory("am-thanh", "Âm thanh", "Loa, Tai nghe Hi-Fi", "speaker", 8);
        Category catGaming = ensureCategory("gaming-console", "Gaming & Console", "PS5, Switch, Tay cầm", "sports_esports", 9);
        Category catMiniPc = ensureCategory("pc-mini-pc", "PC & Mini PC", "Mac Mini, PC đồng bộ", "computer", 10);
        Category catNetwork = ensureCategory("thiet-bi-mang", "Thiết bị mạng", "Wi-Fi 6E/7, Mesh", "router", 11);
        Category catSmartHome = ensureCategory("nha-thong-minh", "Nhà thông minh", "Camera, Robot hút bụi", "videocam", 12);
        Category catCamera = ensureCategory("may-anh-flycam", "Máy ảnh & Flycam", "Sony Alpha, DJI", "photo_camera", 13);

        Brand apple = ensureBrand("apple", "Apple", "Đại lý ủy quyền chính hãng Apple VN/A");
        Brand dell = ensureBrand("dell", "Dell", "Laptop XPS & màn hình đồ họa UltraSharp");
        Brand asus = ensureBrand("asus", "ASUS", "Zenbook OLED & card đồ họa GeForce RTX");
        Brand lenovo = ensureBrand("lenovo", "Lenovo", "ThinkPad doanh nghiệp & Yoga OLED");
        Brand sony = ensureBrand("sony", "Sony", "Âm thanh chống ồn chuẩn phòng thu");
        Brand logitech = ensureBrand("logitech", "Logitech", "Thiết bị ngoại vi công thái học");
        Brand keychron = ensureBrand("keychron", "Keychron", "Bàn phím cơ không dây QMK/VIA");
        Brand samsung = ensureBrand("samsung", "Samsung", "Ổ cứng di động & bộ nhớ tốc độ cao");

        Product mbp14 = ensureProduct("macbook-pro-14-m4", "MBP14-M4-16-512", "MacBook Pro 14 M4",
                catLaptop, apple, 34990000L, 39990000L, "Sẵn hàng 15'",
                MBP_GALLERY.split("\\|")[0], MBP_GALLERY,
                "Apple M4 10-Core CPU / 10-Core GPU", "RAM 16GB Unified · SSD 512GB",
                "14.2\" Liquid Retina XDR 120Hz", "Pin 24 giờ · MagSafe 3 · 1.55 kg",
                "MacBook Pro 14 inch chip Apple M4 chính hãng VN/A, hiệu năng vượt trội cho lập trình, thiết kế và dựng phim 4K.",
                true);

        Product mba13 = ensureProduct("macbook-air-13-m3", "MBA13-M3-16-256", "MacBook Air 13\" M3 16GB/256GB",
                catLaptop, apple, 27990000L, 29990000L, "Bán chạy",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuCU5wfvQzq1y0nBUTiL33drJ-6ib4o8nBFqpiRTD51grZOShlxrHcsn1peOAVjkT3XK6LK28_6qWlts7AEUPqdsifOdYx2R3miy4liVtSa_UM_H9kBxjNXZ6RvVZwtf3eF22ex2WJ8TN3TmQo49ZE-u3cJI_dNJv8737n1v74ghVZAbui7XGvEUqqMJHqYMxdwiQC3D6kNpuNK4jAylZMdRP5jY_xGx73EsU2bXrQECmfnByHJ5fv5_pxxy4jFJdek", "",
                "Apple M3 8-Core CPU / 8-Core GPU", "RAM 16GB · SSD 256GB NVMe",
                "13.6\" Liquid Retina 500 nit", "Pin 18 giờ · Mỏng 11.3mm · 1.24 kg",
                "Siêu mỏng nhẹ, không quạt tản nhiệt, lý tưởng cho sinh viên CNTT và nhân sự di chuyển nhiều.",
                true);

        Product iphone16 = ensureProduct("iphone-16-pro-256", "IP16P-256-TI", "iPhone 16 Pro 256GB Titan Tự nhiên",
                catPhone, apple, 28490000L, 31990000L, "Bán chạy",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuCA___y3IeOuGFnJlyYojP5AU-QTUL0QOKXiSsVaK_URiyQu9tqsq2lI80WYRzI_gCW3T__4-u72Arc305Ppk84V2NRFIHZMJyBedX8rniE4l2LgVe3YkBIVqR_EVg5ex62thlDCNmSRph967BbXKBiKtav8ZkZKWKDrVfPTF5ne96pbpLRnoAYp6W_RZV9xCCdEfxOTLqdd43T249cwZ1vZtSHDoOaqj_cpNh0fgeTRWVtYKXBk-Vxl0cH1pFevm8", "",
                "Apple A18 Pro 3nm", "Bộ nhớ 256GB NVMe",
                "6.3\" Super Retina XDR 120Hz", "Camera 48MP ProRAW · USB-C 10Gbps",
                "Khung viền Titan chuẩn hàng không, nút Camera Control và khả năng quay 4K 120fps Dolby Vision.",
                true);

        Product dellMon = ensureProduct("dell-ultrasharp-u2723qe", "DELL-U2723QE", "Dell UltraSharp U2723QE 27\" 4K",
                catMonitor, dell, 13490000L, 15200000L, "Sẵn hàng 15'",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuBnD_4ZZKVNVk0KdcV-GE6mGNYul7hW8E_TZtU_yGlS1ULLIiR8Jc1I2jzQuWfrbzCPR6bSV1uzGOTGn0aEnxNCEmyojPaFm1pW9SJNXZrz_ijhp3fdNi9qVwqT_QJEHbCHQa3lm6N520ojEzt9G2nDWUHQ_FghzYxh1h3zym-0zVa-GnOxT79cCzz9ZiZeBVrhTqz7kM8yvLXWeQnK3VxXAJLmmEq3aHj1a73GfU8WKGvcbmQ8MSQEhSI-9xSfwhs", "",
                "Tấm nền IPS Black 2000:1", "Độ phân giải 4K UHD (3840×2160)",
                "98% DCI-P3 · Delta E < 2", "USB-C 90W PD · RJ45 LAN · Hub KVM",
                "Màn hình đồ họa chuẩn màu cao cấp tích hợp hub USB-C 90W sạc một dây duy nhất cho MacBook.",
                true);

        Product rtx4070s = ensureProduct("asus-dual-rtx-4070-super", "ASUS-4070S-12G", "ASUS Dual RTX 4070 SUPER 12GB",
                catParts, asus, 17890000L, 19290000L, "Sẵn hàng 15'",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuDeTexsWQG9PkFy_f6CzKbZLJwOmJX3ZUIDteASljnWcmBG7wqtcFP2gJmLFSWgYBfZ29nq9xqZVec4OePVBEshv_le7U5XuH24xlWTp5zACTjyqlyLqHhkYjumqwhdqEg9TuShjl-JoChj1-WQ5KO6YhDpkStG9G7HSI_ArwEw3hvPHNpdZ4JyfEsaa54yFIKXSaKVKO3MVVR48n-gf2BOHnLQ_d93fx08W67yaTQ0GfLlKkrsVYBMLBAYX1U7524", "",
                "NVIDIA Ada Lovelace · 7168 CUDA", "12GB GDDR6X · 192-bit",
                "2 quạt Axial-tech · 2.56 slot", "DLSS 3.5 · Nguồn khuyến nghị 650W",
                "Card đồ họa chơi game 2K/4K và tăng tốc AI cục bộ mát mẻ, tương thích nhiều vỏ case mATX.",
                true);

        Product xps13 = ensureProduct("dell-xps-13-9340", "DELL-XPS13-9340", "Dell XPS 13 9340 Core Ultra 5 16GB",
                catLaptop, dell, 29490000L, 32990000L, "Sẵn hàng 15'",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuAR_XYwmjiLqbxDxsSLJGEkB751j8CewoS2KT8xTznYRjm5i2g8_rBaL_BCY087HK-srA3LTJOTl03u_k8ieq9n57w75xiN6glU0z1DXEyjxfl_i9FcquKNcaHCKaDnKS9H826v-SksdSuD4DYynJpbZWlOdrzx1PfXy_0SbIxacOknwIxUmLOYgRqegg___aeIdxtwGXcwsN1POX-iPdkGk73boJoJXg2N24xRYDg7afMI52Suq6xLY9ODDGEhB_I", "",
                "Intel Core Ultra 5 125H", "RAM 16GB LPDDR5x · SSD 512GB",
                "13.4\" FHD+ InfinityEdge 120Hz", "Nhôm CNC nguyên khối · 1.19 kg",
                "Thiết kế tối giản mang tính biểu tượng của dòng XPS, viền màn hình siêu mỏng 4 cạnh.",
                false);

        Product zenbook = ensureProduct("asus-zenbook-14-oled", "ASUS-UX3405MA", "ASUS Zenbook 14 OLED UX3405MA",
                catLaptop, asus, 24990000L, 27490000L, "Giảm 9%",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuBIOJYaD53r6uoQhw6kgX08Wy01RDY20DqDqySuBFDE1PP4Qm-LvysKB2yPC1oq6OypAdAZ7jJ-4PrglaA1_tsquvpz7EjPYuEvP0rHUATKbDftI_UctTxtLSFBhMOYh2CKpa5KPeiI9mqmNWvaGILitHevTfzORf9Ercvj0j3jYa0VFllcLHngEZYPtLbArToJA_9v_85_O4jHQ93Jgg2iq9sfXbmAnbyAaElpESIxOi2TTVp4SS9f7fXIQnzuFsI", "",
                "Intel Core Ultra 5 125H", "RAM 16GB · SSD 512GB PCIe 4.0",
                "14\" 3K OLED 120Hz 100% DCI-P3", "Pin 75Wh · 1.2 kg · Chuẩn MIL-STD",
                "Màn hình Lumina OLED 3K rực rỡ, đạt chuẩn Intel Evo cho thời lượng pin cả ngày làm việc.",
                false);

        Product thinkpad = ensureProduct("thinkpad-x1-carbon-g11", "TP-X1C11-I7", "Lenovo ThinkPad X1 Carbon Gen 11",
                catLaptop, lenovo, 28900000L, 31900000L, "Doanh nghiệp",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuBERh5AmXB0LoIkXUn5CPR2z3BiLDq72HtkTEDfC7QrBChiBbTnyLCEDlqCXTEFStuMvfBasTuGLeScq-FMMeft6fPuNzEXPxmqRho9pNXVir0JlZ-izmlHLPoVOTTwoB7mfuLcrmmJ5jmFVd9UjrebA8N7Wn6hN8r99ebPcV3qQoVHS4tuUNjLKkow2sMejzWz6qDHiP0UcM-z2ezHTNGWbMq2Wo-2S4UC_IsGUHpM5j7Wy90RjFd3DYJeXxHVwXk", "",
                "Intel Core i7-1355U vPro", "RAM 16GB · SSD 512GB",
                "14\" WUXGA 400 nit chống chói", "Vỏ sợi Carbon · 1.12 kg · TrackPoint",
                "Bàn phím gõ êm hàng đầu phân khúc doanh nghiệp, bảo mật vân tay và màn trập webcam vật lý.",
                false);

        Product sonyXm5 = ensureProduct("sony-wh-1000xm5", "SONY-XM5-SLV", "Sony WH-1000XM5",
                catGear, sony, 6490000L, 7990000L, "Sẵn hàng 15'",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuBfTM4Cj-GTvGCG6BgW9umSixNz9rOleH716qpCP8GjZP0U9yhDMlPFpirf0kiZPTRP9kEcK5NQMhkAyqmfxtuLk7hTCsVqeGjmiMCeRjjQHkGwoYnsNvP35gm_X00ZpeevQVDgSpY2ZTDXvWD4R5_liZ1qrAW02uiDi2vwl2aNv7xqBIJdGnW2XcFE9KHzQ9wQVgDTCcS4bwyLIYotQpUjQvYk4SNJmhAPuLlGAVtZbw4QOlsxPznTSJDjb5BTyTk", "",
                "8 micro chống ồn chủ động ANC", "Codec LDAC Hi-Res Wireless",
                "Driver Carbon 30mm", "Pin 30 giờ · Sạc nhanh 3 phút nghe 3 giờ",
                "Tai nghe chụp tai chống ồn hàng đầu, tối ưu cho môi trường văn phòng mở và di chuyển máy bay.",
                false);

        Product keychronK2 = ensureProduct("keychron-k2-pro-qmk", "KEY-K2P-QMK", "Keychron K2 Pro QMK",
                catGear, keychron, 2390000L, 2690000L, "Sẵn hàng 15'",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuCxngLEholPwlYkFGeHB9uQtmdpi1n-eMaxHl_-nvGXxE3-dlJJglukhQlEq7GMX4uMVVjdqWODI6c1bpaT2ySf-UBWbOZJc1uAsC_lAWL9gI8zIArtv17GTcNXOUcOegD8z6RcdK_usNjUO6SNbuGpAjMBVNfpKpiMTi8Xgz-xQYgjOjZN2fk6-Ia2AkzCHNIT5VmcKb_StU1aHL3NkRcm7PIdip8fzSGJUXXN-Sf1QPlJwxQgh3utiYnVuYpefQc", "",
                "Layout 75% · Hot-swap 5-pin", "Keycap PBT Double-shot OSA",
                "Bluetooth 5.1 (3 thiết bị) & USB-C", "Hỗ trợ remap phím QMK/VIA macOS/Win",
                "Bàn phím cơ không dây gọn gàng, hỗ trợ đầy đủ phím tắt macOS và Windows.",
                false);

        Product mxMaster = ensureProduct("logitech-mx-master-3s", "LOGI-MX3S", "Chuột Logitech MX Master 3S",
                catGear, logitech, 2290000L, 2490000L, "Bán chạy",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuAj0FKfdjwE7Jqh28RD6tXwYbnKCDJu-yPiUWFekJDzb1p0x42RitJls7qMfasaaExOO09FEDVVeaFb3BsiEETFv8HP9-34AUgYrBQadRohCPeSkHgYabbDDidR4KhB7pjHLuKOAtdxyaQaeHE9Cf3MogvlTI3u7_u-1uM9RMLh_lDCi07WPHXYPNEJ2TRdmp5RcA4i12wP8mfSjrRcdwha4q5Ju1PhPnPEapr211zotPOEuw7QvkQumPxqxl2ZscA", "",
                "Cảm biến Darkfield 8000 DPI", "Con lăn điện từ MagSpeed 1000 dòng/s",
                "Quiet Clicks giảm 90% tiếng ồn", "Pin 70 ngày · Sạc USB-C · Kết nối 3 máy",
                "Chuột công thái học chuẩn mực cho lập trình viên, thiết kế và xử lý bảng tính lớn.",
                false);

        Product ssdT7 = ensureProduct("samsung-t7-shield-1tb", "SAM-T7S-1TB", "Samsung T7 Shield 1TB",
                catParts, samsung, 2590000L, 2990000L, "Sẵn hàng 15'",
                "https://lh3.googleusercontent.com/aida-public/AB6AXuBFmD1Y66HyZmkjfn47K7OiwTKHlnJRsR61kJsIZyqZmGOh5KhdvZEQgKvbo2fnLHo5TNGFCF0thQzZz6Oy19fzTpzTVpWumValKo3SUAoLaF78Cr-9kBFQuPcQCceucEt_kaCNoRCB1pUh498j4Y1G_zvtM3jQ-sw0uDCn4UXPNIlQYSWFzz2ozZzrH5OnfUJppnc3iJtZB1BaI9despaN3C3JXNOZRstKIUzPTIs5faPgyyZBxBUu_cx15jgiHfE", "",
                "Chuẩn USB 3.2 Gen 2 (10Gbps)", "Đọc 1.050 MB/s · Ghi 1.000 MB/s",
                "Chống nước bụi IP65 · Chống rơi 3m", "Mã hóa AES 256-bit · Kèm cáp C-to-C",
                "Ổ cứng SSD di động bọc cao su siêu bền, ghi trực tiếp Apple ProRes từ iPhone 16 Pro.",
                false);

        // Seed multi-SKU product variants with structured JSON specs (idempotent)
        ensureVariant(mbp14, "MBP14-M4-SB-512", "Space Black", "16GB / 512GB", 34990000L, mbp14.getImageUrl(),
                "{\"cpu\":\"Apple M4 10-Core\",\"ram\":\"16GB Unified\",\"ssd\":\"512GB NVMe\",\"display\":\"14.2\\\" Liquid Retina XDR 120Hz\"}");
        ensureVariant(mbp14, "MBP14-M4-SL-1TB", "Silver", "24GB / 1TB", 42990000L, mbp14.getImageUrl(),
                "{\"cpu\":\"Apple M4 10-Core\",\"ram\":\"24GB Unified\",\"ssd\":\"1TB NVMe\",\"display\":\"14.2\\\" Liquid Retina XDR 120Hz\"}");
        ensureVariant(mba13, "MBA13-M3-MN-256", "Midnight", "16GB / 256GB", 27990000L, mba13.getImageUrl(),
                "{\"cpu\":\"Apple M3 8-Core\",\"ram\":\"16GB Unified\",\"ssd\":\"256GB NVMe\",\"weight\":\"1.24 kg\"}");
        ensureVariant(mba13, "MBA13-M3-SL-512", "Starlight", "16GB / 512GB", 31990000L, mba13.getImageUrl(),
                "{\"cpu\":\"Apple M3 8-Core\",\"ram\":\"16GB Unified\",\"ssd\":\"512GB NVMe\",\"weight\":\"1.24 kg\"}");
        ensureVariant(iphone16, "IP16P-TI-256", "Titan Sa Mạc", "256GB", 28490000L, iphone16.getImageUrl(),
                "{\"chip\":\"Apple A18 Pro\",\"storage\":\"256GB\",\"camera\":\"48MP Fusion + 5x Tele\",\"display\":\"6.3\\\" OLED 120Hz\"}");
        ensureVariant(iphone16, "IP16P-BK-512", "Titan Đen", "512GB", 34490000L, iphone16.getImageUrl(),
                "{\"chip\":\"Apple A18 Pro\",\"storage\":\"512GB\",\"camera\":\"48MP Fusion + 5x Tele\",\"display\":\"6.3\\\" OLED 120Hz\"}");
        ensureVariant(xps13, "XPS13-9340-SL-512", "Platinum Silver", "16GB / 512GB", 36990000L, xps13.getImageUrl(),
                "{\"cpu\":\"Intel Core Ultra 7 155H\",\"ram\":\"16GB LPDDR5x\",\"ssd\":\"512GB PCIe Gen4\"}");
        ensureVariant(xps13, "XPS13-9340-GR-1TB", "Graphite", "32GB / 1TB", 43990000L, xps13.getImageUrl(),
                "{\"cpu\":\"Intel Core Ultra 7 155H\",\"ram\":\"32GB LPDDR5x\",\"ssd\":\"1TB PCIe Gen4\"}");
        ensureVariant(sonyXm5, "WH1000XM5-BK", "Đen nhám", "Bản tiêu chuẩn", 7490000L, sonyXm5.getImageUrl(),
                "{\"anc\":\"Chống ồn chủ động 8 micro\",\"battery\":\"30 giờ ANC\",\"codec\":\"LDAC / Hi-Res\"}");
        ensureVariant(sonyXm5, "WH1000XM5-SL", "Bạc Platinum", "Bản tiêu chuẩn", 7690000L, sonyXm5.getImageUrl(),
                "{\"anc\":\"Chống ồn chủ động 8 micro\",\"battery\":\"30 giờ ANC\",\"codec\":\"LDAC / Hi-Res\"}");

        // Seed realistic branch stock levels across HN-01, HCM-01, DN-01
        ensureInventory(hn, mbp14, 14, 2); ensureInventory(hcm, mbp14, 19, 1); ensureInventory(dn, mbp14, 7, 0);
        ensureInventory(hn, mba13, 18, 1); ensureInventory(hcm, mba13, 25, 2); ensureInventory(dn, mba13, 9, 0);
        ensureInventory(hn, iphone16, 22, 3); ensureInventory(hcm, iphone16, 31, 2); ensureInventory(dn, iphone16, 11, 1);
        ensureInventory(hn, dellMon, 9, 0); ensureInventory(hcm, dellMon, 12, 1); ensureInventory(dn, dellMon, 4, 0);
        ensureInventory(hn, rtx4070s, 6, 1); ensureInventory(hcm, rtx4070s, 8, 0); ensureInventory(dn, rtx4070s, 3, 0);
        ensureInventory(hn, xps13, 7, 0); ensureInventory(hcm, xps13, 10, 0); ensureInventory(dn, xps13, 4, 0);
        ensureInventory(hn, zenbook, 8, 0); ensureInventory(hcm, zenbook, 11, 1); ensureInventory(dn, zenbook, 4, 0);
        ensureInventory(hn, thinkpad, 5, 0); ensureInventory(hcm, thinkpad, 7, 0); ensureInventory(dn, thinkpad, 2, 0);
        ensureInventory(hn, sonyXm5, 16, 0); ensureInventory(hcm, sonyXm5, 20, 1); ensureInventory(dn, sonyXm5, 8, 0);
        ensureInventory(hn, keychronK2, 12, 0); ensureInventory(hcm, keychronK2, 15, 0); ensureInventory(dn, keychronK2, 6, 0);
        ensureInventory(hn, mxMaster, 24, 1); ensureInventory(hcm, mxMaster, 28, 0); ensureInventory(dn, mxMaster, 10, 0);
        ensureInventory(hn, ssdT7, 15, 0); ensureInventory(hcm, ssdT7, 18, 0); ensureInventory(dn, ssdT7, 9, 0);

        // Ensure extra real hardware catalog and stock across all 8 active stores
        Map<String, Category> catMap = Map.ofEntries(
                Map.entry("laptop", catLaptop),
                Map.entry("dien-thoai", catPhone),
                Map.entry("linh-kien-pc", catParts),
                Map.entry("man-hinh", catMonitor),
                Map.entry("phu-kien", catGear),
                Map.entry("may-tinh-bang", catTablet),
                Map.entry("dong-ho-thong-minh", catWatch),
                Map.entry("am-thanh", catAudio),
                Map.entry("gaming-console", catGaming),
                Map.entry("pc-mini-pc", catMiniPc),
                Map.entry("thiet-bi-mang", catNetwork),
                Map.entry("nha-thong-minh", catSmartHome),
                Map.entry("may-anh-flycam", catCamera)
        );
        Map<String, String> fallbackImages = Map.ofEntries(
                Map.entry("laptop", xps13.getImageUrl()),
                Map.entry("dien-thoai", iphone16.getImageUrl()),
                Map.entry("linh-kien-pc", rtx4070s.getImageUrl()),
                Map.entry("man-hinh", dellMon.getImageUrl()),
                Map.entry("phu-kien", mxMaster.getImageUrl()),
                Map.entry("may-tinh-bang", mba13.getImageUrl()),
                Map.entry("dong-ho-thong-minh", iphone16.getImageUrl()),
                Map.entry("am-thanh", sonyXm5.getImageUrl()),
                Map.entry("gaming-console", rtx4070s.getImageUrl()),
                Map.entry("pc-mini-pc", dellMon.getImageUrl()),
                Map.entry("thiet-bi-mang", ssdT7.getImageUrl()),
                Map.entry("nha-thong-minh", mxMaster.getImageUrl()),
                Map.entry("may-anh-flycam", HERO_IMAGE_URL)
        );
        seedExtraCatalog(stores, catMap, fallbackImages);
        seedDetailedSpecs();
        List<Product> allProducts = productRepository.findAllByOrderByIdAsc();
        for (int sIdx = 0; sIdx < stores.size(); sIdx++) {
            Store st = stores.get(sIdx);
            for (int pIdx = 0; pIdx < allProducts.size(); pIdx++) {
                int qty = 4 + ((sIdx * 3 + pIdx * 5) % 14);
                ensureInventory(st, allProducts.get(pIdx), qty, 0);
            }
        }

        // Vouchers
        ensureVoucher("TECH500K", "Giảm trực tiếp 500.000₫ cho đơn Laptop & Màn hình", "FIXED", 500000L, 500000L, 15000000L, 300, 142, "31/12/2026", true, null, null, "laptop,man-hinh");
        ensureVoucher("PICKUP15", "Ưu đãi nhận máy tại quầy sau 15 phút", "FIXED", 200000L, 200000L, 5000000L, 200, 89, "31/12/2026", true, null, "PICKUP", null);
        ensureVoucher("VNPAY5", "Giảm 5% (tối đa 1.000.000₫) khi thanh toán VNPay QR", "PERCENT", 5L, 1000000L, 10000000L, 150, 64, "31/12/2026", true, "VNPAY", null, null);
        ensureVoucher("OPENINGDN", "Mừng khai trương chi nhánh Đà Nẵng", "FIXED", 300000L, 300000L, 8000000L, 100, 100, "15/11/2026", false, null, null, null);

        User customer = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElse(null);
        Long customerId = customer != null ? customer.getId() : null;

        // Seed Orders
        ShopOrder ord1 = ensureOrder("TC-20261206-018", customerId, hn, "Lê Hoàng Nam", "0912345678",
                "customer@techcommerce.store", "Nhận tại quầy HN-01", "PICKUP", "VNPAY", "PAID", "READY_PICKUP",
                34990000L, 500000L, "TECH500K", "C02M4X9L8Q1P", Instant.now().minus(2, ChronoUnit.HOURS),
                mbp14, 1);
        ensureOrder("TC-20261206-017", customerId, hn, "Nguyễn Thị Mai", "0987654321",
                "mai.nguyen@example.com", "Nhận tại quầy HN-01", "PICKUP", "VNPAY", "PAID", "PENDING",
                17890000L, 0L, null, "", Instant.now().minus(5, ChronoUnit.HOURS),
                rtx4070s, 1);
        ensureOrder("TC-20261205-012", customerId, hcm, "Phạm Quang Huy", "0904112233",
                "huy.pham@example.com", "45 Lê Lợi, Quận 1, TP.HCM", "DELIVERY", "COD", "UNPAID", "SHIPPING",
                13490000L, 0L, null, "", Instant.now().minus(1, ChronoUnit.DAYS),
                dellMon, 1);
        ShopOrder ordCompleted = ensureOrder("TC-20261201-009", customerId, hn, "Khách Hàng Mẫu", "0901000004",
                "customer@techcommerce.store", "120 Cầu Giấy, Hà Nội", "PICKUP", "VNPAY", "PAID", "COMPLETED",
                28490000L, 200000L, "PICKUP15", "F2L9981234VN", Instant.now().minus(3, ChronoUnit.DAYS),
                iphone16, 1);
        ShopOrder ordReturnedApproved = ensureOrder("TC-20261130-006", customerId, hn, "Trần Thu Hà", "0913224466",
                "ha.tran@example.com", "18 Thái Hà, Hà Nội", "PICKUP", "VNPAY", "REFUNDED", "RETURNED",
                13490000L, 0L, null, "D27U23Q889VN", Instant.now().minus(4, ChronoUnit.DAYS),
                dellMon, 1);
        ShopOrder ord5 = ensureOrder("TC-20261129-004", customerId, dn, "Trần Anh Tuấn", "0936778899",
                "tuan.tran@example.com", "88 Nguyễn Văn Linh, Đà Nẵng", "PICKUP", "VNPAY", "REFUNDED", "RETURNED",
                27990000L, 0L, null, "C02M3A7712VN", Instant.now().minus(5, ChronoUnit.DAYS),
                mba13, 1);

        // Return Requests
        ensureReturn("RT-2026-019", ord1, dn, "Nguyễn Minh Quân", "ASUS Dual RTX 4070 SUPER 12GB",
                "Quạt số 2 kêu nhẹ ở tải cao, yêu cầu thẩm định đổi mới trong 7 ngày.", 17890000L, "PENDING",
                "Chờ kỹ thuật viên kiểm tra stress test 15 phút tại quầy DN-01.", false);
        ensureReturn("RT-2026-017", ordReturnedApproved, hn, "Trần Thu Hà", "Dell UltraSharp U2723QE 27\" 4K",
                "Phát hiện 1 điểm sáng góc phải màn hình khi test tại nhà.", 13490000L, "APPROVED",
                "Đã xác nhận lỗi tấm nền, duyệt đổi mới nguyên seal.", false);
        ensureReturn("RT-2026-014", ord5, hcm, "Lê Hoàng Nam", "MacBook Air 13\" M3 16GB/256GB",
                "Khách đổi nâng cấp sang MacBook Pro 14 M4 trong hạn 7 ngày.", 27990000L, "RESTOCKED",
                "Máy còn mới 100%, đã nhập lại kho HCM-01.", true);

        // Product Questions
        if (questionRepository.count() == 0) {
            saveQuestion(mbp14, "Hoàng Tuấn", "Bản MacBook Pro 14 M4 có xuất hóa đơn VAT công ty ngay khi nhận tại quầy HN-01 không?",
                    "Có ạ, hệ thống phát hành hóa đơn VAT điện tử ngay sau khi xuất máy tại quầy.", true);
            saveQuestion(mbp14, "Thu Trang", "Đặt giữ máy trên web có được giữ nguyên giá khuyến mãi trong 24 giờ không?",
                    "Đơn giữ máy tại chi nhánh được giữ nguyên giá và tồn kho tối đa 24 giờ miễn phí.", true);
            saveQuestion(rtx4070s, "Minh Châu", "Nguồn máy tính 650W chuẩn 80+ Gold có kéo ổn ASUS Dual RTX 4070 SUPER không shop?",
                    "", false);
            saveQuestion(dellMon, "Quốc Bảo", "Cổng USB-C 90W trên Dell U2723QE có sạc trực tiếp cho MacBook Pro 14 không?",
                    "", false);
        }

        // Branch Support Chat Messages
        if (supportMessageRepository.count() == 0) {
            saveChat("CH-101", hn, "Phạm Gia Huy", "MacBook Pro 14 M4", "CUSTOMER",
                    "Chi nhánh Cầu Giấy còn máy nguyên seal màu Space Black không ạ?", false);
            saveChat("CH-101", hn, "Phạm Gia Huy", "MacBook Pro 14 M4", "STAFF",
                    "Chào anh Huy, HN-01 đang sẵn 12 máy nguyên seal ạ. Anh đặt giữ trên web là 15 phút nữa nhận ngay tại quầy.", true);
            saveChat("CH-102", hcm, "Vũ Thảo Linh", "iPhone 16 Pro 256GB", "CUSTOMER",
                    "Mình thanh toán VNPay xong qua Quận 1 lấy liền sau 15 phút được chứ shop?", false);
            saveChat("CH-103", dn, "Đỗ Đức Anh", "Dell UltraSharp U2723QE", "CUSTOMER",
                    "Cảm ơn kỹ thuật viên DN-01 hỗ trợ test điểm chết màn hình rất kỹ!", true);
        }

        // Customer Wishlist
        if (customerId != null && wishlistItemRepository.findByUserIdOrderByCreatedAtDesc(customerId).isEmpty()) {
            saveWishlist(customerId, mbp14);
            saveWishlist(customerId, iphone16);
            saveWishlist(customerId, dellMon);
        }
    }

    private Category ensureCategory(String slug, String name, String subtitle, String icon, int order) {
        return categoryRepository.findBySlug(slug).orElseGet(() -> {
            Category c = new Category();
            c.setSlug(slug);
            c.setName(name);
            c.setSubtitle(subtitle);
            c.setIcon(icon);
            c.setDisplayOrder(order);
            return categoryRepository.save(c);
        });
    }

    private Brand ensureBrand(String slug, String name, String desc) {
        return brandRepository.findBySlug(slug).orElseGet(() -> {
            Brand b = new Brand();
            b.setSlug(slug);
            b.setName(name);
            b.setDescription(desc);
            return brandRepository.save(b);
        });
    }

    private Product ensureProduct(
            String slug, String sku, String name, Category cat, Brand brand,
            long price, long originalPrice, String badge, String img, String gallery,
            String cpu, String ram, String display, String extra, String desc,
            boolean featured
    ) {
        return productRepository.findBySlug(slug).orElseGet(() -> {
            Product p = new Product();
            p.setSlug(slug);
            p.setSku(sku);
            p.setName(name);
            p.setCategory(cat);
            p.setBrand(brand);
            p.setPrice(price);
            p.setOriginalPrice(originalPrice);
            p.setBadgeText(badge);
            p.setImageUrl(img);
            p.setGalleryUrls(gallery);
            p.setSpecCpu(cpu);
            p.setSpecRamStorage(ram);
            p.setSpecDisplay(display);
            p.setSpecExtra(extra);
            p.setDescription(desc);
            p.setFeatured(featured);
            p.setActive(true);
            return productRepository.save(p);
        });
    }

    private void ensureInventory(Store store, Product product, int qty, int reserved) {
        if (inventoryRepository.findByStoreIdAndProductId(store.getId(), product.getId()).isPresent()) return;
        BranchInventory inv = new BranchInventory();
        inv.setStore(store);
        inv.setProduct(product);
        inv.setQuantity(qty);
        inv.setReservedQuantity(reserved);
        inventoryRepository.save(inv);
    }

    private void ensureVoucher(String code, String desc, String type, long val, long max, long min, int limit, int used, String validUntil, boolean active,
                               String paymentMethod, String fulfillmentType, String categorySlugs) {
        if (voucherRepository.findByCodeIgnoreCase(code).isPresent()) return;
        Voucher v = new Voucher();
        v.setCode(code);
        v.setDescription(desc);
        v.setDiscountType(type);
        v.setDiscountValue(val);
        v.setMaxDiscount(max);
        v.setMinOrderAmount(min);
        v.setUsageLimit(limit);
        v.setUsedCount(used);
        v.setValidUntil(validUntil);
        v.setActive(active);
        v.setPaymentMethod(paymentMethod);
        v.setFulfillmentType(fulfillmentType);
        v.setCategorySlugs(categorySlugs);
        voucherRepository.save(v);
    }

    private ShopOrder ensureOrder(
            String code, Long userId, Store store, String customerName, String phone, String email,
            String address, String fulfillment, String paymentMethod, String paymentStatus, String status,
            long subtotal, long discount, String voucherCode, String serial, Instant createdAt,
            Product product, int qty
    ) {
        return orderRepository.findByOrderCode(code).orElseGet(() -> {
            ShopOrder o = new ShopOrder();
            o.setOrderCode(code);
            o.setUserId(userId);
            o.setStoreId(store.getId());
            o.setStoreCode(store.getCode());
            o.setCustomerName(customerName);
            o.setCustomerPhone(phone);
            o.setCustomerEmail(email);
            o.setShippingAddress(address);
            o.setFulfillmentType(fulfillment);
            o.setPaymentMethod(paymentMethod);
            o.setPaymentStatus(paymentStatus);
            o.setStatus(status);
            o.setSubtotal(subtotal);
            o.setDiscountAmount(discount);
            o.setVoucherCode(voucherCode);
            o.setTotalAmount(Math.max(0, subtotal - discount));
            o.setSerialNote(serial);
            o.setCreatedAt(createdAt);

            OrderItem item = new OrderItem();
            item.setOrder(o);
            item.setProductId(product.getId());
            item.setSku(product.getSku());
            item.setProductName(product.getName());
            item.setImageUrl(product.getImageUrl());
            item.setUnitPrice(product.getPrice());
            item.setQuantity(qty);
            o.getItems().add(item);
            return orderRepository.save(o);
        });
    }

    private void ensureReturn(String code, ShopOrder order, Store store, String customerName, String productName,
                              String reason, long amount, String status, String techNote, boolean restocked) {
        if (returnRequestRepository.findByReturnCode(code).isPresent()) return;
        ReturnRequest r = new ReturnRequest();
        r.setReturnCode(code);
        r.setOrderId(order.getId());
        r.setOrderCode(order.getOrderCode());
        r.setStoreId(store.getId());
        r.setStoreCode(store.getCode());
        r.setCustomerName(customerName);
        r.setProductName(productName);
        r.setReason(reason);
        r.setRefundAmount(amount);
        r.setStatus(status);
        r.setTechnicianNote(techNote);
        r.setRestockItem(restocked);
        returnRequestRepository.save(r);
    }

    private void saveQuestion(Product p, String customer, String q, String a, boolean answered) {
        ProductQuestion pq = new ProductQuestion();
        pq.setProduct(p);
        pq.setCustomerName(customer);
        pq.setQuestion(q);
        pq.setAnswer(a);
        pq.setAnswered(answered);
        questionRepository.save(pq);
    }

    private void saveChat(String thread, Store store, String customer, String productRef, String role, String msg, boolean read) {
        SupportMessage m = new SupportMessage();
        m.setThreadCode(thread);
        m.setStoreId(store.getId());
        m.setStoreCode(store.getCode());
        m.setCustomerName(customer);
        m.setProductRef(productRef);
        m.setSenderRole(role);
        m.setMessage(msg);
        m.setRead(read);
        supportMessageRepository.save(m);
    }

    private void saveWishlist(Long userId, Product p) {
        WishlistItem w = new WishlistItem();
        w.setUserId(userId);
        w.setProduct(p);
        wishlistItemRepository.save(w);
    }

    private void seedExtraCatalog(List<Store> stores, Map<String, Category> catMap, Map<String, String> fallbackImages) {
        try (InputStream is = new ClassPathResource("data/catalog-extra.json").getInputStream()) {
            JsonNode root = new ObjectMapper().readTree(is);
            for (JsonNode b : root.path("brands")) {
                ensureBrand(b.path("slug").asText(), b.path("name").asText(), b.path("description").asText());
            }
            for (JsonNode p : root.path("products")) {
                String catSlug = p.path("category").asText();
                Category cat = catMap.get(catSlug);
                Brand brand = brandRepository.findBySlug(p.path("brand").asText()).orElse(null);
                if (cat == null || brand == null) continue;
                String img = fallbackImages.getOrDefault(catSlug, HERO_IMAGE_URL);
                Product prod = ensureProduct(
                        p.path("slug").asText(),
                        p.path("sku").asText(),
                        p.path("name").asText(),
                        cat, brand,
                        p.path("price").asLong(),
                        p.path("originalPrice").asLong(),
                        p.path("badge").asText("Sẵn hàng 15'"),
                        img, "",
                        p.path("cpu").asText(),
                        p.path("ram").asText(),
                        p.path("display").asText(),
                        p.path("extra").asText(),
                        p.path("description").asText(),
                        p.path("featured").asBoolean(false)
                );
                for (JsonNode v : p.path("variants")) {
                    ensureVariant(
                            prod,
                            v.path("sku").asText(),
                            v.path("color").asText(),
                            v.path("storage").asText(),
                            v.path("price").asLong(),
                            img,
                            "{}"
                    );
                }
            }
        } catch (Exception ex) {
            throw new IllegalStateException("Failed to seed data/catalog-extra.json", ex);
        }
    }

    private void seedDetailedSpecs() {
        try (InputStream is = new ClassPathResource("data/product-specs.json").getInputStream()) {
            ObjectMapper mapper = new ObjectMapper();
            JsonNode root = mapper.readTree(is);
            root.fields().forEachRemaining(entry -> {
                String slug = entry.getKey();
                productRepository.findBySlug(slug).ifPresent(product -> {
                    String current = product.getSpecsJson();
                    if (current == null || current.isBlank() || "[]".equals(current.trim())) {
                        product.setSpecsJson(entry.getValue().toString());
                        productRepository.save(product);
                    }
                });
            });
        } catch (Exception ex) {
            throw new IllegalStateException("Failed to seed data/product-specs.json", ex);
        }
    }

    private void ensureVariant(Product product, String sku, String color, String storage, long price,
                               String imageUrl, String specsJson) {
        if (variantRepository.findBySkuIgnoreCase(sku).isPresent()) {
            return;
        }
        ProductVariant v = new ProductVariant();
        v.setProduct(product);
        v.setSku(sku);
        v.setColor(color);
        v.setStorage(storage);
        v.setPrice(price);
        v.setImageUrl(imageUrl != null ? imageUrl : "");
        v.setSpecsJson(specsJson != null ? specsJson : "{}");
        v.setActive(true);
        variantRepository.save(v);
    }
}
