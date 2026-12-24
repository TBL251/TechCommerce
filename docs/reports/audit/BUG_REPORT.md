# Báo cáo lỗi chi tiết (Bug Report) — TechCommerce

Môi trường kiểm thử: `https://techcommerce.store` (Production live), Chromium desktop & mobile viewport emulation, ngày `23/12/2026`.

Phân loại Severity: `S0` (Blocker), `S1` (Critical), `S2` (Major), `S3` (Minor), `S4` (Cosmetic).  
Phân loại Priority: `P0` (Fix ngay), `P1` (Ưu tiên cao trong sprint), `P2` (Trung bình), `P3` (Thấp).

---

## S1 – Critical (2 lỗi)

### BUG-001: Chuyển biến thể trên trang chi tiết sản phẩm không cập nhật tiêu đề `<h1>` và làm bảng thông số kỹ thuật mâu thuẫn
- **URL**: `https://techcommerce.store/products/macbook-pro-14-m4`
- **Module**: Product Detail Page (PDP)
- **Môi trường / Viewport**: Desktop `1440×900`, Chromium
- **Severity**: `S1 – Critical` | **Priority**: `P0`
- **Các bước tái hiện**:
  1. Mở `https://techcommerce.store/products/macbook-pro-14-m4`.
  2. Quan sát cấu hình mặc định `Space Black · 16GB / 512GB` (`34.990.000₫`).
  3. Bấm chọn biến thể `Silver · 24GB / 1TB` (`42.990.000₫`).
  4. Kiểm tra tiêu đề `<h1>`, bảng `"Thông số kỹ thuật"` và tồn kho 8 chi nhánh.
- **Expected Result**: Tiêu đề `<h1>` cập nhật theo biến thể mới, các dòng RAM/SSD trong bảng thông số cập nhật thành `24GB / 1TB` theo định dạng tiếng Việt nhất quán, tồn kho chi nhánh phản ánh đúng tồn kho của biến thể đã chọn.
- **Actual Result**: Giá (`42.990.000₫`), SKU (`MBP14-M4-SL-1TB`) và ảnh chính có đổi, nhưng `<h1>` vẫn hiển thị `MacBook Pro 14 M4 16GB/512GB`; bảng thông số vẫn giữ `16GB bộ nhớ thống nhất` và `512GB SSD NVMe` đồng thời chèn thêm các khóa tiếng Anh viết thường (`cpu · Apple M4 10-Core · ram · 24GB Unified · ssd · 1TB NVMe · display · 14.2" Liquid Retina XDR 120Hz`) ở bên dưới; tồn kho 8 chi nhánh giữ nguyên y hệt (`12, 18, 7, 13, 16, 5, 8, 11`).
- **Bằng chứng**: [07_product_detail.png](screenshots/07_product_detail.png)
- **Đề xuất xử lý**: Cập nhật handler đổi biến thể để ghi đè đúng từng dòng thông số có sẵn (map khóa `cpu`/`ram`/`ssd`/`display` sang nhãn tiếng Việt), cập nhật `<h1>` và đồng bộ tồn kho theo `variantId`.

### BUG-002: Mất toàn bộ nút menu điều hướng trên header tại chính xác chiều rộng `1024px`
- **URL**: `https://techcommerce.store/` (và các trang dùng chung layout `web.jsp`)
- **Module**: Header / Responsive Navigation
- **Môi trường / Viewport**: Tablet Landscape `1024×768`, Chromium
- **Severity**: `S1 – Critical` | **Priority**: `P0`
- **Các bước tái hiện**:
  1. Mở `https://techcommerce.store/` ở viewport `1024×768`.
  2. Quan sát thanh điều hướng phía trên cùng.
- **Expected Result**: Hiển thị hoặc nút `"Danh mục"` (desktop) hoặc nút menu hamburger (mobile/tablet) để người dùng truy cập danh mục và điều hướng.
- **Actual Result**: Nút `"Danh mục"` ẩn dưới `1280px` (`xl`), trong khi nút menu hamburger chỉ hiển thị dưới `1024px` (`lg:hidden`). Kết quả là tại chính xác `1024px` (độ phân giải phổ biến của iPad ngang), cả hai đều biến mất hoàn toàn.
- **Bằng chứng**: [18_responsive_1024.png](screenshots/18_responsive_1024.png)
- **Đề xuất xử lý**: Đồng bộ cùng một breakpoint cho cả hai thành phần trong `src/main/webapp/WEB-INF/decorators/web.jsp` (ví dụ `hidden xl:flex` cho menu desktop đi kèm `xl:hidden` cho nút hamburger, hoặc `hidden lg:flex` đi kèm `lg:hidden`).

---

## S2 – Major (6 lỗi)

### BUG-003: CSP chặn script Cloudflare Insights trên mọi trang và vẫn dùng `'unsafe-inline'`
- **URL**: Toàn bộ website (`https://techcommerce.store/*`)
- **Module**: Security / Console / Network
- **Môi trường / Viewport**: Tất cả viewport, Chromium
- **Severity**: `S2 – Major` | **Priority**: `P1`
- **Các bước tái hiện**:
  1. Mở bất kỳ trang nào trên `https://techcommerce.store/`.
  2. Mở DevTools → Console và Network.
- **Expected Result**: Không có lỗi CSP trong Console và không có yêu cầu mạng thất bại; CSP không phụ thuộc `'unsafe-inline'`.
- **Actual Result**: Mọi lần tải trang đều phát sinh lỗi Console `Loading the script 'https://static.cloudflareinsights.com/beacon.min.js/...' violates CSP directive "script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net/"` và request bị chặn `net::ERR_FAILED (csp)`.
- **Nguyên nhân kỹ thuật**: `src/main/java/com/techcommerce/config/SecurityConfig.java:44` cấu hình `script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net`, chưa cho phép `https://static.cloudflareinsights.com` (trong khi Cloudflare Web Analytics tự chèn beacon) và còn giữ `'unsafe-inline'`.
- **Đề xuất xử lý**: Tắt Cloudflare Web Analytics auto-inject hoặc thêm `https://static.cloudflareinsights.com` vào `script-src` và `connect-src`; đồng thời tách inline script/style sang file tĩnh hoặc dùng nonce để bỏ `'unsafe-inline'`.

### BUG-004: Chi nhánh `TechCommerce Huế (HUE-01)` bị phân loại sai vào tab `"Miền Bắc"`
- **URL**: `https://techcommerce.store/` (mục Hệ thống chi nhánh)
- **Module**: Store Locator / Data
- **Môi trường / Viewport**: Desktop `1440×900`, Chromium
- **Severity**: `S2 – Major` | **Priority**: `P1`
- **Các bước tái hiện**:
  1. Cuộn xuống mục `"Hệ thống chi nhánh"` trên trang chủ.
  2. Bấm tab `"Miền Bắc"` rồi bấm tab `"Miền Trung"`.
- **Expected Result**: `Miền Bắc` chỉ hiển thị Hà Nội và Hải Phòng; `Miền Trung` hiển thị Đà Nẵng, Huế và Nha Trang.
- **Actual Result**: Tab `"Miền Bắc"` hiển thị Hà Nội, Hải Phòng và `TechCommerce Huế (HUE-01)`; tab `"Miền Trung"` chỉ hiển thị Đà Nẵng.
- **Bằng chứng**: [02_homepage_mid.png](screenshots/02_homepage_mid.png)
- **Nguyên nhân kỹ thuật**: Logic lọc miền chi nhánh trong `src/main/webapp/WEB-INF/jsp/health.jsp` (khu vực `u039-tabs` dòng 156) gán sai vùng cho `HUE-01`.
- **Đề xuất xử lý**: Rà soát lại ánh xạ mã chi nhánh/tỉnh thành theo 3 miền Bắc – Trung – Nam và lưu trực tiếp trường `region` trên thực thể `Store`.

### BUG-005: Tràn ngang tại `320px` (tab `"Miền Nam"`) và cắt mép nút hamburger
- **URL**: `https://techcommerce.store/`
- **Module**: Responsive Mobile (`320×568`)
- **Môi trường / Viewport**: Mobile XS `320×568`, Chromium
- **Severity**: `S2 – Major` | **Priority**: `P1`
- **Các bước tái hiện**:
  1. Mở `https://techcommerce.store/` ở viewport `320×568`.
  2. Quan sát thanh header và thanh tab `"Lọc chi nhánh theo miền"`.
- **Expected Result**: Toàn bộ phần tử nằm gọn trong `320px`, không tràn ngang, nút hamburger hiển thị đầy đủ viền.
- **Actual Result**: Tab `"Miền Nam"` kéo dài tới `right = 329px` (vượt khung `9px`), và viền phải nút hamburger bị cắt sát mép scrollbar.
- **Bằng chứng**: [23_responsive_320_home.png](screenshots/23_responsive_320_home.png)
- **Đề xuất xử lý**: Thêm `overflow-x-auto` (hoặc `flex-wrap`) cho container `.u039-tabs` và giảm padding ngang/khoảng cách trên header dưới `375px`.

### BUG-006: Bấm "Thêm vào giỏ hàng" trên danh mục với sản phẩm nhiều biến thể bị chuyển hướng kèm thông báo lỗi đỏ
- **URL**: `https://techcommerce.store/products` → `https://techcommerce.store/products/<slug>?chooseVariant=true`
- **Module**: Catalog / Cart UX
- **Môi trường / Viewport**: Desktop `1440×900`, Chromium
- **Severity**: `S2 – Major` | **Priority**: `P2`
- **Các bước tái hiện**:
  1. Mở `/products`.
  2. Bấm nút giỏ hàng trên thẻ `MacBook Air 13" M3`, `Dell UltraSharp U2723QE` hoặc `ASUS Dual RTX 4070 SUPER`.
- **Expected Result**: Mở hộp chọn nhanh biến thể ngay tại danh mục, hoặc thêm phiên bản mặc định đang hiển thị giá vào giỏ.
- **Actual Result**: Trang chuyển hướng sang `/products/<slug>?chooseVariant=true` kèm khung cảnh báo lỗi màu đỏ `"Hãy chọn phiên bản trước khi thêm vào giỏ hàng."`, gây cảm giác thao tác thất bại dù người dùng bấm đúng nút.
- **Nguyên nhân kỹ thuật**: `src/main/java/com/techcommerce/common/StorefrontUiController.java:351` chủ động redirect về `?chooseVariant=true`.
- **Đề xuất xử lý**: Đổi nhãn nút trên thẻ đa biến thể thành `"Chọn phiên bản"` (hoặc mở quick-view modal chọn biến thể) và đổi banner trên PDP từ kiểu lỗi đỏ sang thông báo hướng dẫn trung tính màu xanh.

### BUG-007: Nút chat nổi che khuất nội dung tương tác và giá sản phẩm trên nhiều kích thước màn hình
- **URL**: `/`, `/products/macbook-pro-14-m4`
- **Module**: Support Floating Widget / Layout
- **Môi trường / Viewport**: `1366×768`, `1024×768`, `390×844`, `375×812`, `320×568`, `1440×900` (footer)
- **Severity**: `S2 – Major` | **Priority**: `P1`
- **Các bước tái hiện**:
  1. Mở `/` ở `1366×768`, `1024×768`, `390×844`, `320×568` hoặc cuộn xuống cuối trang ở `1440×900`.
  2. Mở PDP ở `375×812`.
- **Expected Result**: Nút hỗ trợ nổi không đè lên CTA, giá sản phẩm hay liên kết footer.
- **Actual Result**: Nút tròn xanh đè trực tiếp lên `"Xem tất cả →"` (`1366px`, `1024px`), thẻ `"7 Ngày Đổi trả"` (`390px`), giá gốc gạch ngang (`375px`), nút `"Hệ thống chi nhánh"` (`320px`) và liên kết `"Hỗ trợ"` ở footer. Ngoài ra, sau khi đóng hộp chat, biểu tượng bên trong nút tròn hơi lệch lên góc trên phải.
- **Bằng chứng**: [03_homepage_footer.png](screenshots/03_homepage_footer.png), [17_responsive_1366.png](screenshots/17_responsive_1366.png), [20_responsive_390_home.png](screenshots/20_responsive_390_home.png), [22_responsive_375_pdp.png](screenshots/22_responsive_375_pdp.png)
- **Đề xuất xử lý**: Thu gọn kích thước nút trên mobile, thêm `padding-bottom` cho footer để không bị che, và căn giữa lại icon bên trong nút FAB sau trạng thái đóng.

### BUG-008: Ảnh sản phẩm trên production dính watermark cửa hàng khác và ảnh hero tải từ link ngoài
- **URL**: `/`, `/products`
- **Module**: Media / Brand Trust
- **Môi trường / Viewport**: Desktop `1440×900` (Light & Dark Mode)
- **Severity**: `S2 – Major` | **Priority**: `P1`
- **Các bước tái hiện**:
  1. Mở `/` và `/products`.
  2. Quan sát ảnh của `Dell UltraSharp U2723QE 27" 4K`, `Nguồn Corsair RM850e 850W` và ảnh hero banner.
- **Expected Result**: Toàn bộ ảnh sản phẩm sạch bản quyền, không dính logo bên thứ ba và ảnh hero lưu nội bộ trên domain `techcommerce.store`.
- **Actual Result**: Ảnh `Dell UltraSharp U2723QE` có watermark `"SWIFT WARE"` phía trên và tem `"3 YEARS WARRANTY"` bị cắt ở đáy; ảnh `Corsair RM850e` có logo cửa hàng khác; ảnh hero tải từ `lh3.googleusercontent.com/aida-public/...` (cũng không nằm trong `img-src 'self'` của CSP).
- **Bằng chứng**: [01_homepage_desktop.png](screenshots/01_homepage_desktop.png), [24b_dark_mode_products.png](screenshots/24b_dark_mode_products.png)
- **Đề xuất xử lý**: Thay bằng ảnh sản phẩm chính hãng sạch watermark (định dạng WebP, nền trong suốt hoặc đồng nhất) và tải ảnh hero về thư mục `/assets/images/`.

---

## S3 – Minor (10 lỗi)

### BUG-009: Nút gạt Dark Mode bị lệch trạng thái hiển thị khi chuyển sang trang `/products`
- **URL**: `/` → `/products`
- **Module**: Theme Switcher
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Tái hiện**: Bật Dark Mode tại `/` (nút hiện mặt trăng), sau đó chuyển sang `/products`.
- **Expected vs Actual**: Giao diện `/products` vẫn ở nền tối (`<html class="dark" data-theme="dark">`), nhưng nút gạt `.u447-b` hiển thị lại hình mặt trời/mây của Light Mode do `web.jsp:185` render tĩnh `aria-checked="false"` và script chưa đồng bộ lại UI nút khi load trang mới.
- **Bằng chứng**: [24_dark_mode.png](screenshots/24_dark_mode.png), [24b_dark_mode_products.png](screenshots/24b_dark_mode_products.png)

### BUG-010: Chữ trong ô `<select>` bộ lọc bị đẩy sát viền trên trên `/products`
- **URL**: `https://techcommerce.store/products`
- **Module**: Catalog UI
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Expected vs Actual**: Văn bản trong `"Thương hiệu"` và `"Sắp xếp sản phẩm"` phải căn giữa theo chiều dọc giống biểu tượng mũi tên, nhưng thực tế bị đẩy sát viền trên ở cả Light Mode và Dark Mode.
- **Bằng chứng**: [04_catalog_filtered.png](screenshots/04_catalog_filtered.png), [24b_dark_mode_products.png](screenshots/24b_dark_mode_products.png)

### BUG-011: Thanh bên giỏ hàng hiển thị 10 thẻ mã giảm giá kể cả khi giỏ trống
- **URL**: `https://techcommerce.store/cart`
- **Module**: Cart UI
- **Severity**: `S3 – Minor` | **Priority**: `P3`
- **Expected vs Actual**: Khi giỏ trống và ô nhập voucher bị vô hiệu hóa, danh sách gợi ý 10 mã giảm giá nên được ẩn hoặc thu gọn vào accordion để tránh dài trang và gây hiểu nhầm.
- **Bằng chứng**: [08_cart_page.png](screenshots/08_cart_page.png), [09_cart_empty.png](screenshots/09_cart_empty.png)

### BUG-012: Bấm `"Áp dụng"` khi ô mã giảm giá trống không có phản hồi
- **URL**: `https://techcommerce.store/cart`
- **Module**: Cart / Voucher Validation
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Expected vs Actual**: Khi để trống ô mã giảm giá và bấm `"Áp dụng"`, cần hiển thị thông báo `"Vui lòng nhập mã giảm giá"` thay vì im lặng tải lại trang.

### BUG-013: Tuyến `/account` trả về HTTP 404 thay vì chuyển hướng tới `/profile` hoặc `/auth/login`
- **URL**: `https://techcommerce.store/account`
- **Module**: Routing / Account
- **Severity**: `S3 – Minor` | **Priority**: `P3`
- **Expected vs Actual**: Các tuyến bảo vệ khác (`/orders`, `/profile`, `/admin`, `/staff`) đều chuyển hướng gọn về `/auth/login`, riêng `/account` (đường dẫn phổ biến người dùng hay gõ) trả về trang 404.

### BUG-014: Sai thứ tự cấp độ tiêu đề (Heading Hierarchy) trên `/products`
- **URL**: `https://techcommerce.store/products`
- **Module**: Accessibility (WCAG 1.3.1 / 2.4.6)
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Expected vs Actual**: `<h1>` (`Hiển thị 35 sản phẩm`) phải xuất hiện trước `<h2>`, nhưng hai thẻ `<h2>` (`Danh mục`, `Mức giá`) trong `<aside>` xuất hiện trước `<h1>` trong cây DOM.

### BUG-015: Thiếu landmark `<nav>` trên 4/5 trang chính
- **URL**: `/`, `/products`, `/cart`, `/auth/login`
- **Module**: Accessibility (WCAG 1.3.1)
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Expected vs Actual**: Thanh điều hướng chính và nhóm liên kết footer cần bọc trong `<nav aria-label="...">` để người dùng trình đọc màn hình nhảy nhanh giữa các vùng.

### BUG-016: 20% phần tử tương tác trên mobile (`390px`) nhỏ hơn mức tối thiểu `24×24px` (WCAG 2.2 AA 2.5.8)
- **URL**: `https://techcommerce.store/`
- **Module**: Accessibility / Mobile Usability
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Expected vs Actual**: Có `10/50` liên kết/nút cao chỉ `16px`–`20px` (`"Xem tất cả →"` `81×16`, liên kết footer `37×16`) và `23/50` (`46%`) nhỏ hơn `44×44px` (nút hamburger `32×32`, nút thêm giỏ `32×32`). Cần tăng padding vùng chạm tối thiểu `24×24px` (khuyến nghị `44×44px` cho nút bấm chính trên mobile).

### BUG-017: Bộ đếm số lượng (odometer) trên giỏ hàng chớp trắng khi cập nhật và lộ chuỗi `"0123456789"` cho trình đọc màn hình
- **URL**: `https://techcommerce.store/cart`
- **Module**: Cart UI / Accessibility
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Expected vs Actual**: Số lượng cần hiển thị ổn định trong quá trình cập nhật và gắn `aria-hidden="true"` cho dải chữ số cuộn kèm `aria-live="polite"` cho giá trị thật, đồng thời nên cho phép nhập số trực tiếp.

### BUG-018: Dữ liệu đánh giá mẫu `"Khách Hàng Mẫu"` hiển thị công khai trên trang sản phẩm production
- **URL**: `https://techcommerce.store/products/macbook-pro-14-m4`
- **Module**: Content / Production Hygiene
- **Severity**: `S3 – Minor` | **Priority**: `P3`
- **Expected vs Actual**: Đánh giá ghi tên `"Khách Hàng Mẫu · 5★ · 11/11/2026 · Đã mua tại HN-01"` cho thấy dữ liệu seed vẫn còn trên môi trường live.

---

## S4 – Cosmetic (4 lỗi)

### BUG-019: Dropdown chọn chi nhánh không có khoảng cách giữa tên cửa hàng và mã chi nhánh
- **URL**: `https://techcommerce.store/`
- **Module**: Header UI
- **Severity**: `S4 – Cosmetic` | **Priority**: `P3`
- **Actual Result**: Hiển thị dính sát `"Bình Dương (TechCommerce Bình Dương)BD-01"` và `"Thừa Thiên Huế (TechCommerce Huế)HUE-01"`.

### BUG-020: Gợi ý autocomplete tìm kiếm hiển thị sai biểu tượng cho GPU và nguồn máy tính
- **URL**: `https://techcommerce.store/` (tìm `"RTX"`)
- **Module**: Search Autocomplete UI
- **Severity**: `S4 – Cosmetic` | **Priority**: `P3`
- **Actual Result**: Cả 3 gợi ý (card đồ họa RTX và nguồn Corsair) đều dùng chung icon laptop.

### BUG-021: Ô `"Nhập lại mật khẩu"` trên trang đăng ký thiếu nút hiện/ẩn mật khẩu
- **URL**: `https://techcommerce.store/auth/register`
- **Module**: Auth UI
- **Severity**: `S4 – Cosmetic` | **Priority**: `P3`
- **Actual Result**: Ô `Mật khẩu` có nút con mắt hiện/ẩn, nhưng `Nhập lại mật khẩu` chỉ có icon khóa tĩnh và không báo khớp/lệch ngay khi người dùng nhập.
- **Bằng chứng**: [13_register_page.png](screenshots/13_register_page.png)

### BUG-022: Header `content-language: en-US` lệch ngôn ngữ tiếng Việt và thiếu `/sitemap.xml` (404)
- **URL**: `https://techcommerce.store/`, `https://techcommerce.store/sitemap.xml`
- **Module**: SEO / HTTP Configuration
- **Severity**: `S4 – Cosmetic` | **Priority**: `P3`
- **Actual Result**: HTTP trả về `content-language: en-US` dù `<html lang="vi">`; `/sitemap.xml` trả về `404` và `/robots.txt` không khai báo dòng `Sitemap:`.

---

## Lỗi bổ sung phát hiện trong đợt kiểm thử Staging, Lighthouse & Set-Cookie (5 lỗi)

### BUG-023: Cookie `JSESSIONID` trên HTTPS production thiếu cờ `Secure` và `SameSite`
- **URL**: `https://techcommerce.store/`, `https://techcommerce.store/auth/login`
- **Module**: Security / Session Cookie
- **Môi trường**: Production live (`curl -sI`)
- **Severity**: `S2 – Major` | **Priority**: `P1`
- **Expected Result**: Trên môi trường HTTPS production, `JSESSIONID` bắt buộc có `HttpOnly; Secure; SameSite=Lax` (tương tự `SELECTED_STORE_ID`).
- **Actual Result**: Server trả về `Set-Cookie: JSESSIONID=...; Path=/; HttpOnly` — thiếu hoàn toàn cả `Secure` lẫn `SameSite`.
- **Đề xuất xử lý**: Bổ sung `server.servlet.session.cookie.secure: true` và `server.servlet.session.cookie.same-site: lax` trong `application-prod.yml`.

### BUG-024: Chỉ số Core Web Vitals `LCP` vượt ngưỡng chuẩn (`3.5 s` ở trang chủ và `5.0 s` ở `/products`)
- **URL**: `https://techcommerce.store/`, `https://techcommerce.store/products`
- **Module**: Performance / Core Web Vitals
- **Môi trường**: Lighthouse CLI (Chrome Headless)
- **Severity**: `S2 – Major` | **Priority**: `P1`
- **Expected Result**: `LCP <= 2.5 s` (Good) theo chuẩn Core Web Vitals.
- **Actual Result**: Trang chủ đạt `LCP 3.5 s` (`3,538 ms`, Performance `85`, tổng tải `1,925 KiB`); trang `/products` đạt `LCP 5.0 s` (`5,044 ms` — Poor, Performance `77`, tổng tải `2,024 KiB`).
- **Đề xuất xử lý**: Chuyển ảnh sang WebP/AVIF, tự host ảnh hero kèm `<link rel="preload" as="image" fetchpriority="high">`, bật phân trang cho `/products` và giảm số lượng biến thể Google Fonts đang tải.

### BUG-025: Lỗi WCAG 2.5.3 `label-content-name-mismatch` trên nút chọn chi nhánh và liên kết giỏ hàng
- **URL**: `https://techcommerce.store/`, `https://techcommerce.store/products`
- **Module**: Accessibility (WCAG 2.5.3 Label in Name)
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Actual Result**: Lighthouse báo `label-content-name-mismatch` ở nút chọn chi nhánh (`aria-label="Chọn chi nhánh mua sắm"` không chứa chữ hiển thị `"Toàn hệ thống"`) và liên kết giỏ hàng (`aria-label="Giỏ hàng"` không khớp nhãn hiển thị `"shopping_cart 0"`, đồng thời icon Material chưa gắn `aria-hidden="true"`).
- **Đề xuất xử lý**: Gắn `aria-hidden="true"` cho các thẻ icon Material và để `aria-label` bắt đầu bằng hoặc chứa văn bản hiển thị.

### BUG-026: Truy cập trực tiếp `/admin` hiển thị header storefront công khai thay vì sidebar quản trị
- **URL**: `http://localhost:8088/admin` (so với `/admin/dashboard`)
- **Module**: Admin Portal Layout / SiteMesh Decorator
- **Severity**: `S3 – Minor` | **Priority**: `P2`
- **Actual Result**: `/admin/dashboard` và các trang `/admin/*` khác dùng layout quản trị có thanh bên trái (`admin.jsp`), nhưng truy cập đúng `/admin` lại render header bán hàng công khai (`Danh mục`, `Toàn hệ thống`, tìm kiếm, `Giỏ hàng`).
- **Bằng chứng**: [35b_staging_admin_dashboard_kpi.png](screenshots/35b_staging_admin_dashboard_kpi.png)
- **Đề xuất xử lý**: Khớp cấu hình SiteMesh decorator cho cả `/admin` (hoặc redirect `/admin` sang `/admin/dashboard`).

### BUG-027: Cắt chữ placeholder / xuống dòng bảng trên `/admin/users` và thiếu chuyển hướng `/staff`
- **URL**: `http://localhost:8088/admin/users`, `http://localhost:8088/staff`
- **Module**: Admin UI / Routing
- **Severity**: `S4 – Cosmetic` | **Priority**: `P3`
- **Actual Result**: Trên `/admin/users`, placeholder `staff.dn@techcommerce.sto...` bị cắt, nhãn chọn chi nhánh và badge `Hoạt động` / `Đang đăng nhập` bị gãy xuống 2 dòng; truy cập `/staff` trả về HTTP `404` thay vì chuyển hướng nhân viên tới `/admin/dashboard`.
- **Bằng chứng**: [35_staging_admin_dashboard.png](screenshots/35_staging_admin_dashboard.png)
