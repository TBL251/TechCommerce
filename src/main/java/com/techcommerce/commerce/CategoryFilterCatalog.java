package com.techcommerce.commerce;

import com.techcommerce.common.validation.ValidationUtils;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Category-tailored filter definitions (custom price ranges, usage needs, and 6-8 domain-specific attribute groups per category).
 * Selections within the same group match with OR; selections across different groups match with AND.
 */
public final class CategoryFilterCatalog {

    public record PriceBucket(String key, String label, Long minPrice, Long maxPrice) {
        public boolean matches(long price) {
            if (minPrice != null && price < minPrice) return false;
            if (maxPrice != null && price > maxPrice) return false;
            return true;
        }
    }

    public record FilterOption(String key, String label, List<String> tokens) {}

    public record FilterGroup(String key, String label, List<FilterOption> options) {}

    public record CategoryFilterProfile(List<PriceBucket> priceBuckets, List<FilterGroup> groups) {
        public PriceBucket findPriceBucket(String key) {
            if (!StringUtils.hasText(key)) return null;
            for (PriceBucket b : priceBuckets) {
                if (b.key().equalsIgnoreCase(key.trim())) return b;
            }
            return null;
        }

        public Map<String, FilterOption> optionIndex() {
            Map<String, FilterOption> index = new LinkedHashMap<>();
            for (FilterGroup g : groups) {
                for (FilterOption o : g.options()) {
                    index.put(o.key(), o);
                }
            }
            return index;
        }
    }

    private static final List<PriceBucket> DEFAULT_PRICES = List.of(
            new PriceBucket("under5", "Dưới 5 triệu", null, 4_999_999L),
            new PriceBucket("5to15", "5 – 15 triệu", 5_000_000L, 15_000_000L),
            new PriceBucket("15to30", "15 – 30 triệu", 15_000_000L, 30_000_000L),
            new PriceBucket("30to50", "30 – 50 triệu", 30_000_000L, 50_000_000L),
            new PriceBucket("over50", "Trên 50 triệu", 50_000_001L, null)
    );

    private static final CategoryFilterProfile DEFAULT_PROFILE = new CategoryFilterProfile(DEFAULT_PRICES, List.of());

    private static final Map<String, CategoryFilterProfile> PROFILES = Map.ofEntries(
            Map.entry("dien-thoai", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("ph_under25", "Dưới 25 triệu", null, 24_999_999L),
                            new PriceBucket("ph_25to28", "25 – 28 triệu", 25_000_000L, 28_000_000L),
                            new PriceBucket("ph_over28", "Trên 28 triệu", 28_000_001L, null)
                    ),
                    List.of(
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:camera", "Chụp ảnh & Quay phim Pro", "leica", "200mp", "proraw", "zoom quang", "48mp"),
                                    opt("need:gaming", "Chơi game & Hiệu năng cao", "a18 pro", "a17 pro", "snapdragon 8 gen 3"),
                                    opt("need:bigscreen", "Màn hình lớn giải trí", "6.7", "6.8"),
                                    opt("need:compact", "Nhỏ gọn cầm tay", "6.1", "6.3")
                            ),
                            group("os", "Hệ điều hành",
                                    opt("os:ios", "iOS (iPhone)", "iphone", "ios", "apple a18", "apple a17"),
                                    opt("os:android", "Android", "android", "samsung", "xiaomi", "snapdragon")
                            ),
                            group("size", "Kích thước màn hình",
                                    opt("size:compact", "Nhỏ gọn (6.1\" – 6.3\")", "6.1", "6.3"),
                                    opt("size:large", "Màn hình lớn (6.7\" – 6.8\")", "6.7", "6.8")
                            ),
                            group("ram", "RAM",
                                    opt("ram:8gb", "8GB", "8gb", "iphone 16", "iphone 15 pro"),
                                    opt("ram:12gb", "12GB", "12gb"),
                                    opt("ram:16gb", "16GB", "16gb")
                            ),
                            group("storage", "Bộ nhớ trong",
                                    opt("storage:128", "128GB", "128gb"),
                                    opt("storage:256", "256GB", "256gb"),
                                    opt("storage:512", "512GB", "512gb")
                            ),
                            group("refresh", "Tần số quét",
                                    opt("refresh:60", "60Hz tiêu chuẩn", "iphone 16 128gb", "60hz"),
                                    opt("refresh:120", "120Hz ProMotion / LTPO", "120hz")
                            ),
                            group("chip", "Chipset",
                                    opt("chip:a18", "Apple A18 / A18 Pro", "a18"),
                                    opt("chip:a17", "Apple A17 Pro", "a17 pro"),
                                    opt("chip:sd8g3", "Snapdragon 8 Gen 3", "snapdragon 8 gen 3")
                            ),
                            group("feature", "Tính năng đặc biệt",
                                    opt("feature:titan", "Khung viền Titan", "titan"),
                                    opt("feature:spen", "Kèm bút S Pen", "s pen"),
                                    opt("feature:leica", "Camera Leica / 200MP", "leica", "200mp"),
                                    opt("feature:charge90", "Sạc nhanh 90W", "90w"),
                                    opt("feature:4k120", "Quay 4K 120fps / USB 10Gbps", "4k 120fps", "10gbps")
                            )
                    )
            )),
            Map.entry("laptop", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("lap_under25", "Dưới 25 triệu", null, 24_999_999L),
                            new PriceBucket("lap_25to35", "25 – 35 triệu", 25_000_000L, 35_000_000L),
                            new PriceBucket("lap_over35", "Trên 35 triệu", 35_000_001L, null)
                    ),
                    List.of(
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:thin", "Mỏng nhẹ di động", "air", "gram", "carbon", "1.19 kg", "1.2 kg", "1.24 kg", "1.32 kg"),
                                    opt("need:creator", "Đồ họa & Sáng tạo", "oled", "xdr", "creator", "studio", "rtx"),
                                    opt("need:office", "Văn phòng & Doanh nghiệp", "thinkpad", "vpro", "yoga", "swift", "air"),
                                    opt("need:gaming", "Gaming & AI", "rtx", "gaming", "240hz"),
                                    opt("need:2in1", "Xoay gập 360° cảm ứng", "x360", "360", "cam ung")
                            ),
                            group("os", "Hệ điều hành",
                                    opt("os:macos", "macOS", "macos", "macbook"),
                                    opt("os:windows", "Windows 11", "windows", "intel core")
                            ),
                            group("cpu", "Vi xử lý (CPU)",
                                    opt("cpu:m4", "Apple M4", "apple m4"),
                                    opt("cpu:m3", "Apple M3", "apple m3"),
                                    opt("cpu:u7", "Intel Core Ultra 7", "core ultra 7"),
                                    opt("cpu:u5", "Intel Core Ultra 5", "core ultra 5"),
                                    opt("cpu:i7", "Intel Core i7", "core i7")
                            ),
                            group("gpu", "Card đồ họa (GPU)",
                                    opt("gpu:rtx", "NVIDIA GeForce RTX", "rtx"),
                                    opt("gpu:apple", "Apple GPU tích hợp", "apple m3", "apple m4"),
                                    opt("gpu:intel", "Intel Arc / Iris Xe", "core ultra", "core i7")
                            ),
                            group("ram", "RAM",
                                    opt("ram:16", "16GB", "16gb"),
                                    opt("ram:24plus", "24GB – 32GB", "24gb", "32gb")
                            ),
                            group("ssd", "Ổ cứng SSD",
                                    opt("ssd:256", "256GB", "256gb"),
                                    opt("ssd:512", "512GB", "512gb"),
                                    opt("ssd:1tb", "1TB", "1tb")
                            ),
                            group("screen", "Kích thước & Tấm nền",
                                    opt("screen:13-14", "13 – 14 inch", "13.4", "13.6", "14\"", "14.2"),
                                    opt("screen:15-16", "15 – 16 inch", "15.3", "16\""),
                                    opt("screen:oled", "Màn hình OLED", "oled"),
                                    opt("screen:retina", "Liquid Retina / XDR", "liquid retina", "xdr")
                            ),
                            group("feature", "Tần số quét & Tính năng",
                                    opt("feature:120hz", "120Hz – 240Hz", "120hz", "240hz"),
                                    opt("feature:ultralight", "Siêu nhẹ dưới 1.3 kg", "1.12", "1.19", "1.2", "1.24"),
                                    opt("feature:tb4", "Thunderbolt 4", "thunderbolt 4"),
                                    opt("feature:milstd", "Độ bền chuẩn quân đội", "mil-std")
                            )
                    )
            )),
            Map.entry("may-tinh-bang", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("tab_under15", "Dưới 15 triệu", null, 14_999_999L),
                            new PriceBucket("tab_15to25", "15 – 25 triệu", 15_000_000L, 25_000_000L),
                            new PriceBucket("tab_over25", "Trên 25 triệu", 25_000_001L, null)
                    ),
                    List.of(
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:study", "Học tập & Ghi chú", "pencil", "s pen", "air"),
                                    opt("need:design", "Vẽ & Thiết kế chuyên sâu", "oled", "amoled", "m4"),
                                    opt("need:work", "Làm việc thay Laptop", "14.6", "12.4", "dex"),
                                    opt("need:media", "Giải trí màn hình lớn", "14.6", "12.4", "atmos")
                            ),
                            group("os", "Hệ điều hành",
                                    opt("os:ipados", "iPadOS", "ipad"),
                                    opt("os:android", "Android (One UI / HyperOS)", "galaxy tab", "xiaomi pad")
                            ),
                            group("size", "Kích thước màn hình",
                                    opt("size:11", "11 inch gọn nhẹ", "11\""),
                                    opt("size:12", "12.4 inch tỉ lệ 3:2", "12.4"),
                                    opt("size:14", "14.6 inch siêu lớn", "14.6")
                            ),
                            group("ram", "RAM",
                                    opt("ram:8", "8GB", "8gb"),
                                    opt("ram:12", "12GB", "12gb")
                            ),
                            group("storage", "Bộ nhớ trong",
                                    opt("storage:128", "128GB", "128gb"),
                                    opt("storage:256", "256GB", "256gb"),
                                    opt("storage:512", "512GB", "512gb")
                            ),
                            group("screen", "Tần số quét & Tấm nền",
                                    opt("screen:oled", "Tấm nền OLED / AMOLED", "oled", "amoled"),
                                    opt("screen:ips", "Liquid Retina / IPS", "liquid retina", "3k"),
                                    opt("screen:highhz", "120Hz – 144Hz", "120hz", "144hz")
                            ),
                            group("feature", "Tính năng đặc biệt",
                                    opt("feature:5g", "Hỗ trợ 5G", "5g"),
                                    opt("feature:pen", "Kèm bút / Hỗ trợ bút", "pencil", "s pen"),
                                    opt("feature:ip68", "Kháng nước IP68", "ip68"),
                                    opt("feature:charge120", "Sạc siêu nhanh 120W", "120w")
                            )
                    )
            )),
            Map.entry("linh-kien-pc", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("pc_under5", "Dưới 5 triệu", null, 4_999_999L),
                            new PriceBucket("pc_5to15", "5 – 15 triệu", 5_000_000L, 15_000_000L),
                            new PriceBucket("pc_over15", "Trên 15 triệu", 15_000_001L, null)
                    ),
                    List.of(
                            group("type", "Loại linh kiện",
                                    opt("type:vga", "Card đồ họa (VGA)", "rtx", "cuda"),
                                    opt("type:cpu", "Vi xử lý (CPU)", "ryzen", "core i7", "socket"),
                                    opt("type:ram", "RAM DDR5", "ddr5"),
                                    opt("type:ssd", "Ổ cứng SSD", "ssd", "nvme"),
                                    opt("type:psu", "Nguồn máy tính (PSU)", "nguon", "850w", "atx 3.0")
                            ),
                            group("need", "Nhu cầu Build PC",
                                    opt("need:gaming", "Gaming 2K / 4K FPS cao", "rtx", "7800x3d", "3d v-cache"),
                                    opt("need:ai", "Render 3D & AI cục bộ", "rtx", "14700k", "990 pro", "32gb"),
                                    opt("need:storage", "Lưu trữ tốc độ cao / Di động", "990 pro", "t7 shield")
                            ),
                            group("platform", "Nền tảng & Socket",
                                    opt("platform:am5", "AMD AM5", "am5", "ryzen"),
                                    opt("platform:lga1700", "Intel LGA 1700", "lga 1700", "14700k"),
                                    opt("platform:nvidia", "NVIDIA Ada Lovelace", "ada lovelace", "rtx")
                            ),
                            group("capacity", "Dung lượng VRAM / RAM / SSD",
                                    opt("capacity:vram", "12GB – 16GB VRAM", "12gb gddr6x", "16gb gddr6x"),
                                    opt("capacity:ram32", "32GB DDR5 (2×16GB)", "32gb ddr5"),
                                    opt("capacity:ssd12", "1TB – 2TB SSD", "1tb", "2tb")
                            ),
                            group("interface", "Chuẩn giao tiếp",
                                    opt("interface:pcie", "PCIe 4.0 / PCIe 5.0", "pcie 4.0", "pcie gen 4.0", "pcie 5.0"),
                                    opt("interface:m2", "NVMe M.2 2280", "m.2 2280"),
                                    opt("interface:usb", "USB 3.2 Gen 2 (10Gbps)", "usb 3.2")
                            ),
                            group("power", "Công suất & Chuẩn nguồn",
                                    opt("power:850w", "850W Full Modular", "850w"),
                                    opt("power:gold", "Chứng nhận 80 PLUS Gold", "80 plus gold"),
                                    opt("power:atx3", "Cáp 12VHPWR ATX 3.0", "12vhpwr", "atx 3.0")
                            ),
                            group("feature", "Tính năng đặc biệt",
                                    opt("feature:3dvcache", "AMD 3D V-Cache", "3d v-cache"),
                                    opt("feature:dlss", "DLSS 3.5 & Ray Tracing", "dlss 3.5"),
                                    opt("feature:ip65", "Chống nước bụi IP65", "ip65")
                            )
                    )
            )),
            Map.entry("man-hinh", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("mon_under14", "Dưới 14 triệu", null, 13_999_999L),
                            new PriceBucket("mon_14to18", "14 – 18 triệu", 14_000_000L, 18_000_000L),
                            new PriceBucket("mon_over18", "Trên 18 triệu", 18_000_001L, null)
                    ),
                    List.of(
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:color", "Đồ họa & Chỉnh màu chuẩn", "delta e", "proart", "ultrasharp"),
                                    opt("need:gaming", "Gaming eSports tốc độ cao", "240hz", "0.03ms", "g-sync"),
                                    opt("need:dev", "Lập trình & Văn phòng", "usb-c 90w", "usb-c 96w", "kvm")
                            ),
                            group("size", "Kích thước màn hình",
                                    opt("size:27", "27 inch", "27\""),
                                    opt("size:32", "32 inch", "32\"")
                            ),
                            group("res", "Độ phân giải",
                                    opt("res:4k", "4K UHD (3840×2160)", "4k", "3840"),
                                    opt("res:2k", "2K QHD (2560×1440)", "qhd", "2560")
                            ),
                            group("panel", "Tấm nền",
                                    opt("panel:oled", "OLED / WOLED", "oled", "woled"),
                                    opt("panel:ipsblack", "IPS Black (2000:1)", "ips black"),
                                    opt("panel:ips", "IPS chuẩn màu", "ips")
                            ),
                            group("refresh", "Tần số quét & Phản hồi",
                                    opt("refresh:60", "60Hz chuẩn đồ họa", "u2723qe", "u3223qe", "pa279crv"),
                                    opt("refresh:240", "240Hz · 0.03ms", "240hz", "0.03ms")
                            ),
                            group("color", "Độ phủ màu",
                                    opt("color:p3", "98% – 99% DCI-P3", "dci-p3"),
                                    opt("color:adobe", "99% Adobe RGB", "adobe rgb"),
                                    opt("color:deltae", "Delta E < 2 (Calman)", "delta e")
                            ),
                            group("port", "Cổng kết nối & Tiện ích",
                                    opt("port:usbc", "USB-C sạc 90W – 96W", "usb-c 90w", "usb-c 96w"),
                                    opt("port:kvm", "Hub KVM & LAN RJ45", "kvm", "rj45"),
                                    opt("port:hdmi21", "HDMI 2.1 / DisplayPort", "hdmi 2.1", "displayport")
                            )
                    )
            )),
            Map.entry("phu-kien", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("acc_under25", "Dưới 2.5 triệu", null, 2_499_999L),
                            new PriceBucket("acc_25to40", "2.5 – 4 triệu", 2_500_000L, 4_000_000L),
                            new PriceBucket("acc_over40", "Trên 4 triệu", 4_000_001L, null)
                    ),
                    List.of(
                            group("type", "Loại phụ kiện",
                                    opt("type:keyboard", "Bàn phím cơ / Văn phòng", "ban phim", "keychron", "mx keys"),
                                    opt("type:mouse", "Chuột công thái học", "chuot", "mx master"),
                                    opt("type:headphone", "Tai nghe chụp tai", "tai nghe", "wh-1000xm5"),
                                    opt("type:charger", "Sạc nhanh GaN", "sac nhanh", "gan"),
                                    opt("type:powerbank", "Pin sạc dự phòng", "pin du phong", "24.000")
                            ),
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:code", "Lập trình & Gõ phím lâu", "keychron", "mx keys", "mx master"),
                                    opt("need:quiet", "Văn phòng yên tĩnh", "quiet clicks", "go em", "anc"),
                                    opt("need:travel", "Công tác & Du lịch", "chan gap", "may bay", "30 gio")
                            ),
                            group("conn", "Kết nối",
                                    opt("conn:bt3", "Bluetooth đa thiết bị (3 máy)", "3 thiet bi", "3 may"),
                                    opt("conn:usbc", "USB-C", "usb-c"),
                                    opt("conn:bolt", "Logi Bolt / Không dây", "logi bolt", "wireless")
                            ),
                            group("power", "Công suất sạc",
                                    opt("power:100w", "100W GaNPrime", "100w"),
                                    opt("power:140w", "140W PD 3.1 (Sạc Laptop)", "140w")
                            ),
                            group("peri", "Tính năng bàn phím / chuột",
                                    opt("peri:75", "Layout 75% nhỏ gọn", "75%"),
                                    opt("peri:qmk", "Hot-swap & QMK/VIA", "qmk", "hot-swap"),
                                    opt("peri:cnc", "Khung nhôm CNC", "nhom nguyen khoi", "cnc"),
                                    opt("peri:dpi", "Cảm biến 8000 DPI · MagSpeed", "8000 dpi", "magspeed")
                            ),
                            group("feature", "Tiện ích đặc biệt",
                                    opt("feature:tft", "Màn hình TFT hiển thị công suất", "tft"),
                                    opt("feature:flight", "An toàn mang lên máy bay", "may bay"),
                                    opt("feature:anc", "Chống ồn chủ động ANC 8 micro", "8 micro", "anc")
                            )
                    )
            )),
            Map.entry("dong-ho-thong-minh", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("w_under13", "Dưới 13 triệu", null, 12_999_999L),
                            new PriceBucket("w_13to18", "13 – 18 triệu", 13_000_000L, 18_000_000L),
                            new PriceBucket("w_over18", "Trên 18 triệu", 18_000_001L, null)
                    ),
                    List.of(
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:sport", "Chạy bộ & 3 môn phối hợp", "garmin", "forerunner", "ultra"),
                                    opt("need:outdoor", "Bơi lặn & Thể thao mạo hiểm", "100m", "10atm", "lan"),
                                    opt("need:health", "Theo dõi sức khỏe & Thời trang", "series 10", "ecg", "mong 9.7")
                            ),
                            group("os", "Hệ điều hành",
                                    opt("os:watchos", "watchOS (Apple)", "apple watch", "watchos"),
                                    opt("os:wearos", "Wear OS (Samsung)", "wear os", "galaxy watch"),
                                    opt("os:garmin", "Garmin OS", "garmin")
                            ),
                            group("size", "Kích thước mặt",
                                    opt("size:46", "46 mm", "46mm", "46 mm"),
                                    opt("size:47", "47 mm", "47mm", "47 mm", "47.2"),
                                    opt("size:49", "49 mm", "49mm", "49 mm")
                            ),
                            group("material", "Chất liệu vỏ & kính",
                                    opt("material:titan", "Vỏ / Viền Titan", "titan"),
                                    opt("material:alu", "Vỏ nhôm mỏng nhẹ", "vo nhom"),
                                    opt("material:sapphire", "Mặt kính Sapphire", "sapphire")
                            ),
                            group("conn", "Kết nối & Định vị",
                                    opt("conn:lte", "Hỗ trợ eSIM / LTE", "cellular", "lte"),
                                    opt("conn:gps", "GPS đa băng tần (L1+L5 / SatIQ)", "l1+l5", "satiq", "gps kep"),
                                    opt("conn:map", "Bản đồ màu offline", "ban do mau")
                            ),
                            group("battery", "Thời lượng pin",
                                    opt("battery:1-2d", "18 – 36 giờ", "18 gio", "36 gio"),
                                    opt("battery:3-4d", "3 – 4 ngày (590mAh)", "590mah", "590 mah", "100 gio"),
                                    opt("battery:23d", "Siêu bền 23 ngày", "23 ngay")
                            ),
                            group("water", "Kháng nước & Cảm biến",
                                    opt("water:5atm", "Chống nước 50m (5ATM)", "50m", "5atm"),
                                    opt("water:10atm", "Chống nước 100m (10ATM / Lặn)", "100m", "10atm"),
                                    opt("water:ecg", "Đo ECG & SpO2", "ecg", "spo2")
                            )
                    )
            )),
            Map.entry("am-thanh", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("aud_under55", "Dưới 5.5 triệu", null, 5_499_999L),
                            new PriceBucket("aud_55to70", "5.5 – 7 triệu", 5_500_000L, 7_000_000L),
                            new PriceBucket("aud_over70", "Trên 7 triệu", 7_000_001L, null)
                    ),
                    List.of(
                            group("type", "Loại thiết bị",
                                    opt("type:tws", "Tai nghe True Wireless (In-ear)", "airpods", "wf-1000xm5"),
                                    opt("type:home", "Loa Bluetooth tại nhà", "marshall", "stanmore"),
                                    opt("type:portable", "Loa di động dã ngoại", "jbl", "charge 5")
                            ),
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:anc", "Chống ồn văn phòng & Máy bay", "anc"),
                                    opt("need:decor", "Nghe nhạc gia đình & Decor", "marshall", "gia dinh"),
                                    opt("need:outdoor", "Dã ngoại & Tiệc ngoài trời", "da ngoai", "ip67")
                            ),
                            group("tech", "Công nghệ âm thanh",
                                    opt("tech:anc", "Chống ồn chủ động ANC", "anc"),
                                    opt("tech:ldac", "Hi-Res LDAC", "ldac"),
                                    opt("tech:adaptive", "Âm thanh thích ứng (Adaptive)", "thich ung", "adaptive")
                            ),
                            group("conn", "Kết nối",
                                    opt("conn:bt", "Bluetooth 5.2 / 5.3", "bluetooth 5.2", "bluetooth 5.3"),
                                    opt("conn:wifi", "Wi-Fi 6 / AirPlay 2 / Chromecast", "wi-fi 6", "airplay", "chromecast"),
                                    opt("conn:aux", "Cổng RCA & AUX 3.5mm", "rca", "aux")
                            ),
                            group("power", "Công suất & Pin",
                                    opt("power:watt", "Loa công suất lớn 40W – 80W", "40w", "80w"),
                                    opt("power:long", "Pin 20 – 30 giờ", "20 gio", "30 gio", "16 gio"),
                                    opt("power:wireless", "Sạc không dây Qi / MagSafe", "magsafe", "qi")
                            ),
                            group("durability", "Độ bền & Tiện ích",
                                    opt("durability:ip67", "Kháng nước bụi IP67", "ip67"),
                                    opt("durability:ip54", "Kháng nước IP54 / IPX4", "ip54", "ipx4"),
                                    opt("durability:chargeout", "Sạc ngược điện thoại", "sac nguoc", "sac du phong")
                            )
                    )
            )),
            Map.entry("gaming-console", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("gm_under10", "Dưới 10 triệu", null, 9_999_999L),
                            new PriceBucket("gm_10to18", "10 – 18 triệu", 10_000_000L, 18_000_000L),
                            new PriceBucket("gm_over18", "Trên 18 triệu", 18_000_001L, null)
                    ),
                    List.of(
                            group("form", "Hình thức chơi",
                                    opt("form:tv", "Console gắn TV 4K", "ps5", "4k 120hz"),
                                    opt("form:handheld", "Máy chơi game cầm tay", "switch", "steam deck", "rog ally")
                            ),
                            group("platform", "Nền tảng / Hệ điều hành",
                                    opt("platform:ps5", "PlayStation 5", "playstation"),
                                    opt("platform:nintendo", "Nintendo Switch", "nintendo"),
                                    opt("platform:steamos", "SteamOS (Steam Deck)", "steamos"),
                                    opt("platform:win11", "Windows 11 (ROG Ally)", "windows 11")
                            ),
                            group("display", "Màn hình / Xuất hình",
                                    opt("display:4ktv", "Xuất TV 4K 120Hz HDR", "4k 120hz"),
                                    opt("display:oled", "Màn hình OLED (7\" – 7.4\")", "oled"),
                                    opt("display:120hz", "Màn hình 120Hz FreeSync", "120hz freesync", "freesync")
                            ),
                            group("storage", "Bộ nhớ lưu trữ",
                                    opt("storage:64", "64GB + khe microSD", "64gb"),
                                    opt("storage:512", "SSD 512GB NVMe", "512gb"),
                                    opt("storage:1tb", "SSD 1TB siêu tốc", "1tb")
                            ),
                            group("hw", "RAM & Phần cứng",
                                    opt("hw:16gb", "16GB RAM", "16gb"),
                                    opt("hw:24gb", "24GB LPDDR5X", "24gb"),
                                    opt("hw:rdna", "AMD RDNA / Ray Tracing", "rdna", "ray tracing")
                            ),
                            group("feature", "Tính năng đặc biệt",
                                    opt("feature:disc", "Ổ đĩa Ultra HD Blu-ray", "blu-ray", "o dia"),
                                    opt("feature:bat80", "Pin lớn 80Wh", "80wh"),
                                    opt("feature:3mode", "3 chế độ chơi (TV / Cầm tay)", "3 che do")
                            )
                    )
            )),
            Map.entry("pc-mini-pc", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("mpc_under20", "Dưới 20 triệu", null, 19_999_999L),
                            new PriceBucket("mpc_20to40", "20 – 40 triệu", 20_000_000L, 40_000_000L),
                            new PriceBucket("mpc_over40", "Trên 40 triệu", 40_000_001L, null)
                    ),
                    List.of(
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:compact", "Lập trình & Văn phòng siêu gọn", "mac mini", "nuc"),
                                    opt("need:video", "Dựng phim 8K & Render 3D", "mac studio", "prores", "m2 max"),
                                    opt("need:247", "Doanh nghiệp & Vận hành 24/7", "24/7", "nuc")
                            ),
                            group("os", "Hệ điều hành / Nền tảng",
                                    opt("os:mac", "macOS (Apple Silicon)", "apple m4", "apple m2"),
                                    opt("os:win", "Windows / Linux (Intel)", "core ultra", "nuc")
                            ),
                            group("cpu", "Vi xử lý (CPU)",
                                    opt("cpu:m4", "Apple M4", "apple m4"),
                                    opt("cpu:m2max", "Apple M2 Max", "m2 max"),
                                    opt("cpu:u7", "Intel Core Ultra 7", "core ultra 7")
                            ),
                            group("ram", "RAM & Khả năng nâng cấp",
                                    opt("ram:16", "16GB Unified", "16gb"),
                                    opt("ram:32", "32GB (400GB/s)", "32gb"),
                                    opt("ram:upgrade", "Nâng cấp DDR5 đến 96GB", "96gb")
                            ),
                            group("display", "Hỗ trợ xuất màn hình",
                                    opt("display:3mon", "Xuất 3 màn hình 6K/5K", "3 man hinh"),
                                    opt("display:4plus", "Xuất 4 – 5 màn hình 4K/8K", "4 man hinh", "5 man hinh")
                            ),
                            group("port", "Cổng kết nối",
                                    opt("port:tb4", "Thunderbolt 4", "thunderbolt 4"),
                                    opt("port:lan", "Mạng LAN 2.5Gbps / 10Gbps", "2.5gbps", "10gb"),
                                    opt("port:vesa", "Ngàm VESA gắn sau màn", "vesa")
                            )
                    )
            )),
            Map.entry("thiet-bi-mang", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("net_under6", "Dưới 6 triệu", null, 5_999_999L),
                            new PriceBucket("net_6to8", "6 – 8 triệu", 6_000_000L, 8_000_000L),
                            new PriceBucket("net_over8", "Trên 8 triệu", 8_000_001L, null)
                    ),
                    List.of(
                            group("type", "Loại thiết bị",
                                    opt("type:wifi7", "Router Wi-Fi 7", "wi-fi 7"),
                                    opt("type:mesh", "Hệ thống Wi-Fi Mesh (2-Pack)", "mesh", "deco")
                            ),
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:home", "Nhà nhiều tầng / Phủ rộng 500m²", "500m", "nhieu tang"),
                                    opt("need:speed", "Gaming & Cáp quang tốc độ cao", "cap quang", "10g", "mlo"),
                                    opt("need:iot", "Smart Home nhiều thiết bị (200+)", "200 thiet bi", "iot")
                            ),
                            group("std", "Chuẩn Wi-Fi",
                                    opt("std:wifi7", "Wi-Fi 7 (802.11be)", "wi-fi 7"),
                                    opt("std:wifi6e", "Wi-Fi 6E (3 băng tần 6GHz)", "wi-fi 6e")
                            ),
                            group("band", "Băng tần & Tốc độ",
                                    opt("band:be7200", "Dual-Band BE7200", "be7200"),
                                    opt("band:be9300", "Tri-Band BE9300", "be9300"),
                                    opt("band:axe5400", "Tri-Band AXE5400", "axe5400")
                            ),
                            group("port", "Cổng mạng LAN/WAN",
                                    opt("port:10g", "Cổng 10Gbps (SFP+ / RJ45)", "10g"),
                                    opt("port:25g", "Cổng 2.5Gbps", "2.5g")
                            ),
                            group("feature", "Công nghệ & Bảo mật",
                                    opt("feature:mlo", "MLO & 4K-QAM (320MHz)", "mlo", "4k-qam"),
                                    opt("feature:mesh", "Hỗ trợ AiMesh / EasyMesh", "aimesh", "easymesh"),
                                    opt("feature:sec", "VPN & AiProtection / HomeShield", "aiprotection", "homeshield", "vpn")
                            )
                    )
            )),
            Map.entry("nha-thong-minh", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("sh_under2", "Dưới 2 triệu", null, 1_999_999L),
                            new PriceBucket("sh_2to6", "2 – 6 triệu", 2_000_000L, 6_000_000L),
                            new PriceBucket("sh_over6", "Trên 6 triệu", 6_000_001L, null)
                    ),
                    List.of(
                            group("type", "Loại thiết bị",
                                    opt("type:robot", "Robot hút bụi lau nhà", "robot", "roborock"),
                                    opt("type:air", "Máy lọc không khí", "loc khong khi", "hepa"),
                                    opt("type:cam", "Camera an ninh Wi-Fi", "camera", "tapo")
                            ),
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:clean", "Tự động dọn dẹp nhà cửa", "hut bui", "lau nha"),
                                    opt("need:air", "Lọc bụi mịn phòng 35 – 60m²", "60m", "bui min"),
                                    opt("need:sec", "Giám sát gia đình & Trẻ nhỏ", "an ninh", "tre em", "dam thoai")
                            ),
                            group("eco", "Hệ sinh thái điều khiển",
                                    opt("eco:roborock", "App Roborock", "roborock"),
                                    opt("eco:mihome", "Mi Home / Google / Alexa", "mi home", "google assistant"),
                                    opt("eco:tapo", "App Tapo", "tapo")
                            ),
                            group("sensor", "Cảm biến & AI",
                                    opt("sensor:lidar", "Điều hướng LiDAR 3D", "lidar"),
                                    opt("sensor:ai", "AI nhận diện người / thú cưng", "nhan dien nguoi", "thu cung"),
                                    opt("sensor:pm25", "Cảm biến laser PM2.5 / PM10", "pm2.5")
                            ),
                            group("perf", "Hiệu năng vận hành",
                                    opt("perf:7000pa", "Lực hút 7000Pa · Giẻ xoay", "7000pa"),
                                    opt("perf:cadr", "CADR 500 m³/h · Lọc HEPA", "cadr 500", "hepa"),
                                    opt("perf:2k360", "Quay 2K QHD · Xoay 360°", "2k qhd", "360")
                            ),
                            group("feature", "Tiện ích nổi bật",
                                    opt("feature:dock", "Trạm tự giặt sấy & đổ rác", "tram sac", "say khi nong"),
                                    opt("feature:privacy", "Chế độ riêng tư ẩn ống kính", "an ong kinh", "rieng tu"),
                                    opt("feature:night", "Ban đêm có màu Starlight", "starlight")
                            )
                    )
            )),
            Map.entry("may-anh-flycam", new CategoryFilterProfile(
                    List.of(
                            new PriceBucket("cam_under20", "Dưới 20 triệu", null, 19_999_999L),
                            new PriceBucket("cam_20to30", "20 – 30 triệu", 20_000_000L, 30_000_000L),
                            new PriceBucket("cam_over30", "Trên 30 triệu", 30_000_001L, null)
                    ),
                    List.of(
                            group("type", "Loại thiết bị",
                                    opt("type:mirrorless", "Máy ảnh Mirrorless", "mirrorless", "alpha"),
                                    opt("type:drone", "Flycam / Drone", "flycam", "mini 4 pro"),
                                    opt("type:vlog", "Camera Vlog Gimbal", "gimbal", "osmo pocket")
                            ),
                            group("need", "Nhu cầu sử dụng",
                                    opt("need:pro", "Chụp ảnh & Quay phim chuyên nghiệp", "mirrorless", "s-log3"),
                                    opt("need:vlog", "Quay Vlog bỏ túi & Du lịch", "vlog", "bo tui"),
                                    opt("need:aerial", "Quay phim từ trên cao (Aerial)", "flycam", "20km", "20 km")
                            ),
                            group("sensor", "Kích thước cảm biến",
                                    opt("sensor:apsc", "APS-C 26MP", "aps-c"),
                                    opt("sensor:1inch", "CMOS 1 inch", "1 inch"),
                                    opt("sensor:113", "CMOS 1/1.3\" 48MP", "1/1.3")
                            ),
                            group("video", "Chất lượng quay video",
                                    opt("video:4k120", "4K 120fps Slow-mo", "4k 120", "4k/120"),
                                    opt("video:4k60", "4K 60fps HDR", "4k/60", "4k 60"),
                                    opt("video:10bit", "10-bit S-Log3 / D-Log M", "10-bit", "s-log3", "d-log")
                            ),
                            group("stab", "Chống rung & Lấy nét",
                                    opt("stab:ibis", "Chống rung 5 trục + AI lấy nét", "5 truc", "ai"),
                                    opt("stab:gimbal", "Gimbal cơ học 3 trục", "3 truc"),
                                    opt("stab:obstacle", "Tránh chướng ngại vật 360°", "tranh chuong ngai vat", "tranh vat can")
                            ),
                            group("combo", "Thiết kế & Bộ phụ kiện",
                                    opt("combo:249g", "Siêu nhẹ dưới 249g", "249g"),
                                    opt("combo:mic2", "Kèm DJI Mic 2 (Creator Combo)", "mic 2", "creator combo"),
                                    opt("combo:rc2", "Kèm tay cầm RC 2 & 3 pin", "rc 2", "fly more")
                            )
                    )
            ))
    );

    private CategoryFilterCatalog() {}

    public static CategoryFilterProfile profileFor(String categorySlug) {
        if (!StringUtils.hasText(categorySlug)) {
            return DEFAULT_PROFILE;
        }
        return PROFILES.getOrDefault(categorySlug.trim().toLowerCase(Locale.ROOT), DEFAULT_PROFILE);
    }

    public static boolean matchesPriceBucket(long price, String categorySlug, String bucketKey) {
        if (!StringUtils.hasText(bucketKey)) return true;
        PriceBucket bucket = profileFor(categorySlug).findPriceBucket(bucketKey);
        if (bucket != null) {
            return bucket.matches(price);
        }
        return switch (bucketKey.trim()) {
            case "under5" -> price < 5_000_000L;
            case "5to15" -> price >= 5_000_000L && price <= 15_000_000L;
            case "under15" -> price < 15_000_000L;
            case "15to30" -> price >= 15_000_000L && price <= 30_000_000L;
            case "30to50" -> price > 30_000_000L && price <= 50_000_000L;
            case "over30" -> price > 30_000_000L;
            case "over50" -> price > 50_000_000L;
            default -> true;
        };
    }

    /**
     * Evaluates grouped attribute filters: OR within the same group, AND across different groups.
     * Supports both structured option keys (e.g. "chip:a18") and legacy raw spec keywords (e.g. "OLED").
     */
    public static boolean matchesFilterKeys(Product p, CategoryFilterProfile profile, List<String> selectedKeys) {
        if (selectedKeys == null || selectedKeys.isEmpty()) {
            return true;
        }
        String haystack = ValidationUtils.slugify(String.join(" ",
                p.getName(), p.getSpecCpu(), p.getSpecRamStorage(),
                p.getSpecDisplay(), p.getSpecExtra(), p.getDescription(), p.getSpecsJson()));

        Map<String, List<FilterOption>> selectedByGroup = new LinkedHashMap<>();
        List<String> rawFallbackTokens = new ArrayList<>();
        Map<String, FilterOption> index = profile.optionIndex();

        for (String key : selectedKeys) {
            if (!StringUtils.hasText(key)) continue;
            FilterOption opt = index.get(key.trim());
            if (opt != null) {
                String groupKey = opt.key().contains(":") ? opt.key().substring(0, opt.key().indexOf(':')) : "misc";
                selectedByGroup.computeIfAbsent(groupKey, k -> new ArrayList<>()).add(opt);
            } else {
                String normalized = ValidationUtils.slugify(key);
                if (!normalized.isEmpty()) rawFallbackTokens.add(normalized);
            }
        }

        for (List<FilterOption> groupOptions : selectedByGroup.values()) {
            boolean groupMatched = groupOptions.stream().anyMatch(opt ->
                    opt.tokens().stream().anyMatch(haystack::contains));
            if (!groupMatched) return false;
        }
        for (String token : rawFallbackTokens) {
            if (!haystack.contains(token)) return false;
        }
        return true;
    }

    private static FilterGroup group(String key, String label, FilterOption... options) {
        return new FilterGroup(key, label, List.of(options));
    }

    private static FilterOption opt(String key, String label, String... rawTokens) {
        List<String> normalized = new ArrayList<>(rawTokens.length);
        for (String t : rawTokens) {
            String slug = ValidationUtils.slugify(t);
            if (!slug.isEmpty()) normalized.add(slug);
        }
        return new FilterOption(key, label, List.copyOf(normalized));
    }
}
