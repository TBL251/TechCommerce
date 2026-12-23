# Báo cáo kiểm thử toàn diện website TechCommerce

## 1. Tóm tắt điều hành (Executive Summary)

- Website kiểm thử: `https://techcommerce.store`
- Thời gian kiểm thử: `23/12/2026` (00:18 – 00:35 GMT+7)
- Môi trường: Production live (`https://techcommerce.store`), trình duyệt Chromium desktop & mobile viewport emulation
- Phạm vi an toàn: Không tạo đơn hàng thật, không đăng ký tài khoản mới, không gửi email OTP/đặt lại mật khẩu, không thử sai mật khẩu trên tài khoản mẫu, không sửa mã nguồn hay cơ sở dữ liệu
- Tổng số trang và tuyến đã truy cập: `18` URL độc lập (bao gồm trang chủ, danh mục, tìm kiếm, chi tiết sản phẩm, giỏ hàng, so sánh, yêu thích, hệ thống chi nhánh, đăng nhập, đăng ký, quên mật khẩu, các tuyến cần đăng nhập, `robots.txt`, `sitemap.xml` và trang lỗi 404)
- Tổng số nhóm chức năng kiểm thử: `12` nhóm (Điều hướng, Chọn chi nhánh, Danh mục & lọc/sắp xếp, Tìm kiếm, Chi tiết sản phẩm, Giỏ hàng, Mã giảm giá, So sánh & yêu thích, Luồng thanh toán, Xác thực & phân quyền, Trợ lý AI hỗ trợ, Giao diện sáng/tối & Responsive)
- Tổng số test case: `52`
  - **PASS**: `37` (`71.2%`)
  - **FAIL**: `14` (`26.9%`)
  - **BLOCKED**: `0` (`0.0%`)
  - **NOT TESTED**: `1` (`1.9%` — chỉ còn kiểm thử thực tế bằng phần mềm đọc màn hình âm thanh NVDA/VoiceOver)
- Tỷ lệ tiêu chí đã kiểm thử trực tiếp: `98.1%` (`51 / 52` test case, bao gồm cả luồng ghi dữ liệu trên staging cục bộ cô lập `http://localhost:8088` + Mailpit `localhost:8025`, Lighthouse CWV và kiểm tra `Set-Cookie` trên production)

### Bảng chấm điểm theo trọng số

| Nhóm đánh giá | Điểm (/100) | Trọng số | Điểm quy đổi | Trạng thái bằng chứng |
|---|---:|---:|---:|---|
| UI Design | 78 | 15% | 11.70 | Verified |
| UX & Usability | 78 | 20% | 15.60 | Verified (gồm Checkout, OTP, Admin/Staff trên staging) |
| Functionality | 84 | 25% | 21.00 | Verified đầy đủ (gồm COD, VNPay Sandbox, OTP Mailpit, RBAC 403) |
| Responsive | 72 | 10% | 7.20 | Verified đủ 9 kích thước màn hình |
| Accessibility | 80 | 10% | 8.00 | Verified (DOM + Lighthouse `100`, trừ NVDA/VoiceOver) |
| Performance | 74 | 10% | 7.40 | Verified bằng Lighthouse CWV (`LCP 3.5s / 5.0s`, `CLS 0`) |
| Security & Reliability | 78 | 10% | 7.80 | Verified (Headers, `Set-Cookie`, CSRF, RBAC 403, XSS, 404) |
| **Tổng điểm** | | **100%** | **78.70** | **Needs Improvement (70–79)** |

---

## 2. Đánh giá trải nghiệm người dùng thực tế (Real User Experience Review)

### Cảm nhận khi truy cập lần đầu
Trang chủ mở nhanh (~1 giây), bố cục gọn gàng và truyền tải rõ ngay từ màn hình đầu tiên rằng đây là cửa hàng bán lẻ thiết bị phần cứng công nghệ (Laptop, Điện thoại, Màn hình, Linh kiện PC) có hệ thống chi nhánh trên cả nước. Thanh tìm kiếm đặt ở trung tâm header kèm gợi ý phím tắt `Ctrl K`, bộ chọn chi nhánh hiển thị ngay cạnh giúp khách biết mình đang xem tồn kho ở đâu.

### Những điểm làm tốt
- Tốc độ tải trang SSR nhanh và ổn định (`463 ms` đến `1,301 ms`), không có hình ảnh vỡ (`0` broken image trên toàn bộ các trang đã kiểm tra).
- Bộ chọn chi nhánh (`Toàn hệ thống` → `HN-01` → `HCM-01`) cập nhật ngay lập tức tiêu đề khu vực sản phẩm và số lượng tồn kho từng máy, đồng thời giữ trạng thái sau khi tải lại trang.
- Trải nghiệm tìm kiếm tốt: autocomplete phản hồi nhanh, trạng thái không tìm thấy (`xyznotfound999888`) có sẵn nút gỡ từ khóa và chip gợi ý (`MacBook`, `iPhone`, `Xem toàn bộ danh mục`).
- Luồng bảo vệ chống bấm đúp nút thêm vào giỏ hoạt động đúng, tính toán tổng tiền chính xác, giữ giỏ hàng khi reload và hỗ trợ Back/Forward.
- Trợ lý AI hỗ trợ khách hàng trả lời trực tiếp câu hỏi về mã giảm giá đang áp dụng mà không cần rời trang.

### Những điểm gây khó khăn và thiếu hợp lý
- Khi đang xem danh sách `/products` và bấm nút thêm vào giỏ hàng trên sản phẩm nhiều phiên bản (`MacBook Air 13" M3`, `Dell UltraSharp U2723QE`, `ASUS Dual RTX 4070 SUPER`), trang bị chuyển hướng đột ngột sang trang chi tiết kèm thông báo lỗi đỏ `"Hãy chọn phiên bản trước khi thêm vào giỏ hàng."` thay vì mở hộp chọn nhanh biến thể.
- Trên trang chi tiết `MacBook Pro 14 M4`, khi đổi sang biến thể `Silver · 24GB / 1TB`, giá và SKU đổi đúng nhưng tiêu đề `<h1>` vẫn ghi `16GB/512GB` và bảng thông số vừa giữ dòng `16GB / 512GB` cũ vừa chèn thêm các khóa tiếng Anh viết thường (`cpu`, `ram`, `ssd`, `display`) gây mâu thuẫn thông tin nghiêm trọng.
- Trên trang chi tiết sản phẩm không có bộ chọn số lượng trước khi thêm giỏ và không có khu vực sản phẩm liên quan.
- Ở đúng kích thước `1024px` (iPad ngang / màn hình nhỏ), nút `"Danh mục"` bị ẩn trong khi nút menu hamburger chưa xuất hiện, khiến người dùng mất hoàn toàn menu điều hướng chính trên header.
- Nút chat nổi màu xanh ở góc phải dưới thường xuyên đè lên chữ hoặc nút bấm quan trọng ở các độ phân giải `1366px`, `1024px`, `390px`, `375px`, `320px` và đè lên liên kết `"Hỗ trợ"` ở chân trang.

### Các điểm dễ khiến khách rời trang
1. Thông số sản phẩm mâu thuẫn sau khi chọn biến thể (gây mất niềm tin khi mua hàng giá trị cao trên 30–40 triệu đồng).
2. Bắt buộc đăng nhập để vào `/checkout` mà không có tùy chọn mua nhanh không cần tài khoản (guest checkout), đồng thời không hiển thị rõ sẽ quay lại giỏ thanh toán sau khi đăng nhập.
3. Ảnh sản phẩm có dính watermark của cửa hàng khác (`SWIFT WARE` trên màn hình Dell UltraSharp U2723QE, logo lạ trên nguồn Corsair RM850e) làm giảm độ tin cậy thương hiệu.

---

## 3. UI/UX Audit chi tiết theo từng trang

### Trang chủ (`/`)
- **Bằng chứng**: [01_homepage_desktop.png](screenshots/01_homepage_desktop.png), [02_homepage_mid.png](screenshots/02_homepage_mid.png), [03_homepage_footer.png](screenshots/03_homepage_footer.png)
- **Tích cực**: Hệ thống chữ rõ ràng, tỷ lệ tương phản cao (`17.93:1` cho chữ chính), thẻ danh mục và sản phẩm đồng đều.
- **Vấn đề**:
  - Tab `"Miền Bắc"` trong mục Hệ thống chi nhánh lại liệt kê `TechCommerce Huế (HUE-01)` (sai địa lý, phải thuộc Miền Trung).
  - Dropdown chọn chi nhánh trên header không có khoảng cách ngang giữa tên cửa hàng và mã chi nhánh (`Bình Dương (TechCommerce Bình Dương)BD-01`).
  - Lưới 8 chi nhánh chia 3 cột trên desktop để trống 1 ô ở hàng cuối.
  - Ảnh hero banner tải từ link ngoài `lh3.googleusercontent.com` thay vì lưu nội bộ trên domain.

### Danh mục & Tìm kiếm (`/products`)
- **Bằng chứng**: [04_catalog_filtered.png](screenshots/04_catalog_filtered.png), [05_search_valid.png](screenshots/05_search_valid.png), [06_search_empty.png](screenshots/06_search_empty.png)
- **Tích cực**: Lọc kết hợp nhiều điều kiện (`category`, `brand`, `priceRange`, `sort`) giữ nguyên trên URL, dễ chia sẻ và quay lại.
- **Vấn đề**:
  - Cả hai ô `<select>` (`Thương hiệu` và `Sắp xếp sản phẩm`) bị lệch chữ lên sát mép trên trong khi mũi tên căn giữa.
  - Nút so sánh (`compare_arrows`) trên thẻ sản phẩm nhỏ và chật hơn so với nút tim và nút giỏ hàng bên cạnh.
  - Gợi ý autocomplete khi tìm `RTX` hiển thị toàn bộ biểu tượng laptop dù kết quả là card đồ họa và nguồn máy tính.
  - Toàn bộ 35 sản phẩm tải trên một trang, chưa có phân trang.

### Trang chi tiết sản phẩm (`/products/macbook-pro-14-m4`)
- **Bằng chứng**: [07_product_detail.png](screenshots/07_product_detail.png), [22_responsive_375_pdp.png](screenshots/22_responsive_375_pdp.png)
- **Tích cực**: Breadcrumb đầy đủ, SKU bấm sao chép được, bảng tồn kho 8 chi nhánh rõ ràng, modal `"Xem cấu hình chi tiết"` trình bày sạch 22 dòng thông số.
- **Vấn đề**:
  - Lỗi đồng bộ biến thể (`<h1>` và bảng thông số giữ nguyên bản `16GB/512GB`, chèn thêm khóa thô tiếng Anh).
  - Tồn kho 8 chi nhánh không thay đổi khi đổi biến thể.
  - Thiếu bộ chọn số lượng, thiếu sản phẩm liên quan, thiếu huy hiệu `%` giảm giá.
  - Đánh giá hiển thị tên `"Khách Hàng Mẫu"` (dữ liệu seed trên môi trường production).

### Giỏ hàng (`/cart`), So sánh (`/compare`) và Yêu thích (`/wishlist`)
- **Bằng chứng**: [08_cart_page.png](screenshots/08_cart_page.png), [09_cart_empty.png](screenshots/09_cart_empty.png), [10_compare_wishlist.png](screenshots/10_compare_wishlist.png), [10b_wishlist.png](screenshots/10b_wishlist.png)
- **Tích cực**: Giao diện gộp So sánh & Yêu thích trực quan, chuyển tab nhanh; trạng thái giỏ trống có CTA rõ ràng.
- **Vấn đề**:
  - Thanh bên giỏ hàng xếp dọc 10 thẻ mã giảm giá kể cả khi giỏ đang trống và nút áp dụng bị khóa.
  - Bấm `"Áp dụng"` khi ô mã giảm giá trống không báo lỗi hay phản hồi.
  - Hiệu ứng số lượng dạng đồng hồ (odometer) đôi lúc chớp trắng khi đang cập nhật và để lộ chuỗi `"0123456789"` trong DOM.
  - Không có ô nhập số lượng trực tiếp cho khách mua số lượng lớn.

### Xác thực (`/auth/login`, `/auth/register`, `/auth/forgot-password`) và Dark Mode
- **Bằng chứng**: [12_login_page.png](screenshots/12_login_page.png), [13_register_page.png](screenshots/13_register_page.png), [14_forgot_password.png](screenshots/14_forgot_password.png), [24_dark_mode.png](screenshots/24_dark_mode.png), [24b_dark_mode_products.png](screenshots/24b_dark_mode_products.png)
- **Tích cực**: Form đăng ký có thanh đo độ mạnh mật khẩu theo 4 tiêu chí rõ ràng, hỗ trợ Google OAuth2 và đầy đủ `autocomplete`.
- **Vấn đề**:
  - Ô `"Nhập lại mật khẩu"` không có nút hiện/ẩn mật khẩu và không cảnh báo lệch mật khẩu ngay khi gõ.
  - Khi bật Dark Mode ở `/` rồi chuyển sang `/products`, giao diện giữ nền tối nhưng nút gạt trên header tự reset về hình mặt trời (Light Mode).
  - Trong Dark Mode, ảnh sản phẩm nền trắng tạo thành khối sáng gắt trên nền thẻ tối.

---

## 4. Functional Testing

Tổng hợp 52 test case chi tiết nằm tại [TEST_CASES.csv](TEST_CASES.csv). Các kết quả chính:

- **Điều hướng & Chi nhánh**: Chuyển đổi chi nhánh (`HN-01`, `HCM-01`, `ALL`) PASS; phân loại miền chi nhánh FAIL (`HUE-01` nằm trong Miền Bắc).
- **Tìm kiếm & Danh mục**: Tìm từ khóa hợp lệ (`RTX`), không có kết quả (`xyznotfound999888`), rỗng (`""`) và kiểm tra XSS (`<script>alert(1)</script>`) đều PASS; lọc kết hợp & sắp xếp PASS; phân trang FAIL (không tồn tại).
- **Chi tiết sản phẩm**: Xem ảnh, modal thông số, tồn kho chi nhánh PASS; đổi biến thể FAIL (không cập nhật `<h1>`, bảng thông số mâu thuẫn).
- **Giỏ hàng & Mã giảm giá**: Thêm/tăng/giảm/xóa/tính tổng/chống bấm đúp/giữ trạng thái sau reload/Back-Forward đều PASS; áp mã sai báo lỗi đúng PASS; áp mã rỗng FAIL (im lặng không phản hồi); thêm từ danh mục với sản phẩm đa biến thể gây chuyển hướng lỗi.
- **So sánh & Yêu thích**: Thêm/xem/xóa trên `/compare` và `/wishlist` PASS.
- **Thanh toán & Xác thực**: `/checkout`, `/orders`, `/profile`, `/admin`, `/staff` đều chuyển hướng về `/auth/login` (PASS); `/account` trả về 404 (FAIL); đăng nhập sai trả về HTTP `401` với thông báo chung chống dò tài khoản (PASS); validation phía client trên Đăng nhập/Đăng ký/Quên mật khẩu PASS.
- **Bổ sung kiểm thử trên Staging cục bộ cô lập (`http://localhost:8088` + Mailpit `localhost:8025`)**:
  - **Checkout sau đăng nhập, Voucher hợp lệ & Hủy đơn**: Đăng nhập `customer@techcommerce.store`, áp mã `TECH500K` (`-500.000₫` → `34.490.000₫`), kiểm tra validation form checkout, tạo đơn COD `#TC-20261223-DD4823C4` thành công (gửi email xác nhận vào Mailpit), và hủy đơn từ `/orders` đều **PASS** ([28_staging_cart_voucher_applied.png](screenshots/28_staging_cart_voucher_applied.png), [30_staging_order_success.png](screenshots/30_staging_order_success.png)).
  - **VNPay Sandbox**: Tạo đơn `#TC-20261223-C64930F7` và bấm `"Thanh toán ngay qua VNPay"` ký URL hợp lệ và chuyển hướng thành công tới `https://sandbox.vnpayment.vn/paymentv2/Transaction/PaymentMethod.html` (HTTP `200`) — **PASS** ([31b_staging_vnpay_pay_click.png](screenshots/31b_staging_vnpay_pay_click.png)).
  - **Đăng ký OTP Email (Mailpit)**: Đăng ký `qa.staging.audit@techcommerce.test`, nhận ngay mã `715801` trên Mailpit; nhập sai `000000` trả HTTP `401` báo lỗi rõ ràng; nhập đúng `715801` tạo tài khoản và tự đăng nhập thành công — **PASS** ([32_staging_register_otp_step.png](screenshots/32_staging_register_otp_step.png), [33_staging_mailpit_otp.png](screenshots/33_staging_mailpit_otp.png)).
  - **Phân quyền & Quản trị (`/admin` & `STAFF`)**: `staff.hn@techcommerce.store` bị chặn **HTTP `403`** đúng quyền khi truy cập `/admin/users`, `/admin/vouchers`, `/admin/stores`; `admin@techcommerce.store` truy cập đủ 9 module và cập nhật serial `QA-MBP14-STAGING-01` cho đơn hàng thành công — **PASS** (ghi nhận lỗi nhỏ `BUG-026` ở `/admin` hiển thị header storefront thay vì sidebar quản trị và `BUG-027` thiếu redirect `/staff`).
- **Chưa kiểm thử (NOT TESTED)**: Chỉ còn kiểm thử nghe thực tế bằng screen reader hệ điều hành NVDA / VoiceOver (`TC-046`).

---

## 5. User Journey Analysis

| Hành trình | Tỷ lệ hoàn thành | Số bước | Thời gian ước tính | Điểm ma sát / Lỗi phát sinh | Mức độ hài lòng dự kiến |
|---|---:|---:|---:|---|---|
| **Journey 1: Người dùng mới khám phá & tìm sản phẩm** (`/` → chọn chi nhánh → tìm `RTX` → lọc `/products` → mở PDP) | 100% | 6 | ~45 giây | Huế nằm sai miền; autocomplete sai icon cho GPU; đổi biến thể trên PDP làm thông số mâu thuẫn | 3.5 / 5 |
| **Journey 2: Mua hàng** (Thêm từ catalog → PDP → `/cart` → tăng/giảm số lượng → thử voucher → `/checkout`) | 75% (dừng ở cổng đăng nhập) | 8 | ~60 giây | Bấm thêm giỏ từ catalog bị đá sang PDP báo lỗi đỏ; bấm áp voucher rỗng không phản hồi; không có guest checkout | 3.0 / 5 |
| **Journey 3: Tài khoản & Xác thực** (`/auth/login` → `/auth/register` → `/auth/forgot-password` → tuyến bảo vệ) | 60% (chỉ kiểm tra UI & validation, không tạo user thật) | 5 | ~40 giây | Ô nhập lại mật khẩu thiếu nút hiện mật khẩu; `/account` trả về 404 | 3.8 / 5 |
| **Journey 4: Tình huống lỗi & Biên** (Search rỗng, XSS, login sai, xóa hết giỏ, Reload, Back/Forward, URL 404) | 100% | 7 | ~35 giây | Bấm áp voucher rỗng không báo lỗi; lỗi CSP trong Console trên mọi trang | 4.0 / 5 |

---

## 6. Responsive Audit

Đã kiểm tra đầy đủ 9 kích thước màn hình bắt buộc ([16_responsive_1920.png](screenshots/16_responsive_1920.png) đến [23_responsive_320_home.png](screenshots/23_responsive_320_home.png)):

| Kích thước | Loại | Tràn ngang | Trạng thái | Ghi nhận thực tế |
|---|---|---:|---|---|
| `1920×1080` | Desktop | Không | PASS | Hiển thị cân đối, đủ toàn bộ thành phần header |
| `1440×900` | Desktop | Không | PASS | Bố cục chuẩn; dropdown chi nhánh dính chữ mã chi nhánh |
| `1366×768` | Desktop | Không | PASS (Nhẹ) | Nút chat nổi đè lên chữ `"Xem tất cả →"` |
| `1024×768` | Tablet ngang | Không | **FAIL** | **Mất hoàn toàn nút điều hướng**: `"Danh mục"` ẩn dưới 1280px, hamburger chỉ hiện dưới 1024px; 2 nhãn danh mục bị cắt chữ |
| `768×1024` | Tablet dọc | Không | PASS (Nhẹ) | Menu hamburger hoạt động tốt; thẻ danh mục xuống dòng 3+2 hơi lệch |
| `430×932` | Mobile L | Không | PASS | Xếp cột gọn, không tràn ngang |
| `390×844` | Mobile M | Không | PASS (Nhẹ) | Drawer menu, drawer bộ lọc và modal thông số mượt; nút hamburger sát mép scrollbar; 46% vùng chạm `<44px`, 20% `<24px`; nút chat đè thẻ `"7 Ngày Đổi trả"` |
| `375×812` | Mobile S | Không | PASS (Nhẹ) | Trang chủ & PDP hiển thị tốt; nút chat đè lên giá gốc gạch ngang |
| `320×568` | Mobile XS | **Có (+9px)** | **FAIL** | Tab `"Miền Nam"` tràn ra `329px` vượt khung `320px`; nút hamburger bị cắt mép phải; nút chat đè lên CTA `"Hệ thống chi nhánh"` |

---

## 7. Accessibility Audit (WCAG 2.2 AA)

*(Lưu ý: Chưa kiểm tra trực tiếp bằng phần mềm đọc màn hình NVDA/VoiceOver, vì vậy không tuyên bố đạt chuẩn WCAG 2.2 AA toàn phần.)*

### Tiêu chí đạt
- Có `<html lang="vi">` và `<title>` duy nhất trên cả 5 trang kiểm thử.
- Có liên kết `"Chuyển tới nội dung chính"` (skip-link) hiện rõ khi nhấn `Tab` lần đầu.
- Viền focus bàn phím (`:focus-visible`) rõ nét `2px solid` ([25_a11y_keyboard_focus.png](screenshots/25_a11y_keyboard_focus.png)).
- Phím tắt `Ctrl+K` đưa con trỏ vào ô tìm kiếm; phím `Escape` đóng modal thông số trên PDP và trả focus về nút mở modal.
- `0` hình ảnh thiếu `alt`, `0` nút/liên kết thiếu tên truy cập, `0` ô nhập liệu thiếu nhãn.
- Độ tương phản màu sắc tốt ở phần lớn giao diện sáng: chữ chính `17.93:1`, chữ phụ `7.58:1`, nút chính `6.70:1`, thông báo lỗi `4.83:1` – `5.69:1`.

### Tiêu chí chưa đạt
- **Thứ tự Heading sai trên `/products`**: `<h2>` (`Danh mục`, `Mức giá`) trong `<aside>` xuất hiện trước `<h1>` (`Hiển thị 35 sản phẩm`).
- **Thiếu landmark `<nav>`** trên 4/5 trang (`/`, `/products`, `/cart`, `/auth/login` có `nav: 0`).
- **WCAG 2.2 AA 2.5.8 (Target Size Minimum 24×24px)**: `10/50` (`20%`) phần tử tương tác tại `390px` nhỏ hơn `24×24px` (`81×16`, `37×16`, v.v.); `23/50` (`46%`) nhỏ hơn chuẩn chạm thoải mái `44×44px`.
- **Odometer số lượng giỏ hàng** để lộ chuỗi `"0123456789"` trong DOM văn bản, gây nhiễu cho trình đọc màn hình.
- **Độ tương phản chưa đạt ở chi tiết nhỏ**: Placeholder mặc định Tailwind (`#9CA3AF` trên `#FFFFFF` = `2.51:1`) và icon sao vàng `.text-amber-500` (`#F59E0B` trên `#FFFFFF` = `2.14:1`).
- **Modal thông số chưa có vòng lặp focus trap**: Nhấn `Tab` trong modal đẩy focus thoát khỏi nút Đóng.

---

## 8. Performance Audit (Lighthouse Core Web Vitals thực tế)

Kết quả đo trực tiếp bằng Lighthouse CLI (Chrome Headless) trên `https://techcommerce.store`:

| Trang | Performance Score | TTFB | FCP | LCP | CLS | TBT | Speed Index | Tổng dung lượng |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `/` (Trang chủ) | **85** | `438 ms` | `2.2 s` | **`3.5 s`** *(Needs Improvement)* | **`0`** | `110 ms` | `4.4 s` | `1,925 KiB` |
| `/products` (Danh mục) | **77** | `441 ms` | `2.7 s` | **`5.0 s`** *(Poor)* | **`0`** | `0 ms` | `2.7 s` | `2,024 KiB` |

*(Ngoài ra, thời gian tải sự kiện `load` đo trực tiếp trên trình duyệt desktop dao động `463 ms` – `1,301 ms`, phản hồi click lọc `324–436 ms`; `CLS = 0` và `TTFB ~440 ms` đạt tốt, nhưng `LCP` vượt ngưỡng chuẩn `2.5 s` do dung lượng trang ~`2 MB` và ảnh chưa tối ưu.)*

### Vấn đề hiệu năng và tài nguyên
1. **Lỗi mạng lặp lại trên mọi trang**: `GET https://static.cloudflareinsights.com/beacon.min.js/...` bị chặn bởi CSP (`net::ERR_FAILED`) trong mỗi lần tải trang.
2. **Quá nhiều yêu cầu font ngoài**: `28` yêu cầu tới `fonts.gstatic.com` trên trang chủ và `15` trên `/products`.
3. **Định dạng ảnh chưa tối ưu**: Phần lớn ảnh sản phẩm vẫn dùng `.jpg` (`28` ảnh ở `/products`) và `.png` (`5` ảnh), chỉ có `6` ảnh `.webp` và `0` ảnh `.avif`.
4. **Thiếu `width` và `height` trên thẻ `<img>`**: `4/13` ảnh trên trang chủ, `4/39` ảnh trên `/products`, `3/6` ảnh trên PDP và `1/1` ảnh trên `/cart` thiếu thuộc tính kích thước cố định, tiềm ẩn rủi ro CLS.
5. **Tài nguyên hero ngoài domain**: Ảnh banner chính tải từ `lh3.googleusercontent.com` làm tăng phụ thuộc bên thứ ba.

---

## 9. Security & Reliability

### Điểm đạt được
- Chạy hoàn toàn trên HTTPS với `Strict-Transport-Security: max-age=31536000 ; includeSubDomains`.
- Đầy đủ các header bảo vệ cơ bản: `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()`.
- Không lộ phiên bản máy chủ hay framework (`server: cloudflare`, không có `x-powered-by`).
- Toàn bộ form đã kiểm tra (`/auth/login`, `/auth/register`, `/cart`) đều có trường ẩn `_csrf` mang token hợp lệ.
- Đăng nhập sai trả về HTTP `401` kèm thông báo trung tính `"Email hoặc mật khẩu không chính xác"` (không lộ tài khoản có tồn tại hay không).
- Payload `<script>alert(1)</script>` ở thanh tìm kiếm được escape an toàn.
- Trang lỗi 404 ([26_error_404_page.png](screenshots/26_error_404_page.png)) thân thiện, không lộ stack trace.

### Vấn đề cần khắc phục
1. **CSP cấu hình xung đột và kém chặt chẽ**: `SecurityConfig.java:44` cho phép `'unsafe-inline'` trong `script-src` và `style-src` (giảm hiệu quả chống XSS), đồng thời chặn luôn script Cloudflare Insights (`static.cloudflareinsights.com`) trên mọi trang.
2. **Sai lệch header ngôn ngữ**: Header HTTP trả về `content-language: en-US` trong khi toàn bộ trang là tiếng Việt (`<html lang="vi">`).
3. **Thiếu `/sitemap.xml`** (HTTP `404`), ảnh hưởng khả năng thu thập dữ liệu tìm kiếm.
4. **Thiếu cờ `Secure` và `SameSite` trên cookie `JSESSIONID` (`BUG-023`)**: Kiểm tra trực tiếp phản hồi HTTP của `https://techcommerce.store/` và `/auth/login` cho thấy `Set-Cookie: JSESSIONID=...; Path=/; HttpOnly` thiếu hoàn toàn `Secure` và `SameSite` (trong khi `SELECTED_STORE_ID` đã có `Secure; SameSite=Lax`). Cần bật ngay `server.servlet.session.cookie.secure: true` và `same-site: lax` trong `application-prod.yml`.

---

## 10. Tổng hợp Bug Report

Ghi nhận tổng cộng **27 lỗi** (`0` S0, `2` S1, `8` S2, `12` S3, `5` S4) sau khi hoàn tất cả đợt kiểm thử production, staging cục bộ và Lighthouse. Xem chi tiết đầy đủ từng lỗi tại [BUG_REPORT.md](BUG_REPORT.md).

| Severity | Số lượng | Các mã lỗi tiêu biểu |
|---|---:|---|
| S0 – Blocker | 0 | — |
| S1 – Critical | 2 | `BUG-001` (Đổi biến thể trên PDP không cập nhật `<h1>` & làm bảng thông số mâu thuẫn), `BUG-002` (Mất toàn bộ nút điều hướng header ở `1024px`) |
| S2 – Major | 6 | `BUG-003` (Lỗi CSP chặn Cloudflare Insights trên mọi trang & dùng `'unsafe-inline'`), `BUG-004` (Huế bị phân vào Miền Bắc), `BUG-005` (Tràn ngang 320px ở tab Miền Nam & cắt nút hamburger), `BUG-006` (Thêm giỏ hàng từ catalog sản phẩm đa biến thể bị đá sang PDP báo lỗi đỏ), `BUG-007` (Nút chat nổi che khuất nút/giá/liên kết trên nhiều màn hình), `BUG-008` (Ảnh sản phẩm dính watermark bên thứ ba `SWIFT WARE`) |
| S3 – Minor | 10 | `BUG-009` đến `BUG-018` (Dark mode toggle lệch trạng thái, lệch chữ `<select>`, giỏ trống vẫn hiện 10 voucher, áp voucher rỗng không phản hồi, `/account` 404, sai thứ tự heading `/products`, thiếu `<nav>`, touch target `<24px`, odometer lỗi hiển thị/a11y, dữ liệu `"Khách Hàng Mẫu"` trên production) |
| S4 – Cosmetic | 4 | `BUG-019` đến `BUG-022` (Dropdown chi nhánh dính mã, icon autocomplete sai loại, thiếu nút hiện mật khẩu ở ô xác nhận, `content-language: en-US` & thiếu `sitemap.xml`) |

---

## 11. Đề xuất cải thiện

Xem lộ trình chi tiết theo mức độ ưu tiên (Khắc phục ngay, Ngắn hạn, Trung hạn) tại [UX_UI_RECOMMENDATIONS.md](UX_UI_RECOMMENDATIONS.md).

---

## 12. Kết luận cuối cùng (Final Verdict)

- **Có nên release / giữ trên production ở trạng thái hiện tại không?**: **Có điều kiện (Conditional Pass — Cần bản vá nóng trước khi chạy chiến dịch bán hàng lớn)**. Hệ thống không có lỗi S0 sập trang, các luồng cốt lõi hoạt động nhanh và ổn định, bảo mật nền tảng tốt, nhưng còn 2 lỗi S1 và 6 lỗi S2 ảnh hưởng trực tiếp tới niềm tin mua hàng và khả năng điều hướng trên tablet/mobile.
- **Các lỗi bắt buộc phải sửa ngay trước khi đẩy lưu lượng lớn**:
  1. `BUG-001`: Đồng bộ đầy đủ `<h1>`, bảng thông số kỹ thuật (định dạng tiếng Việt chuẩn) và tồn kho chi nhánh khi người dùng chuyển biến thể trên PDP.
  2. `BUG-002`: Khắc phục khoảng trống breakpoint tại `1024px` để nút `"Danh mục"` hoặc menu hamburger luôn hiển thị liên tục.
  3. `BUG-003`: Sửa cấu hình CSP trong `SecurityConfig.java` để chấm dứt lỗi console trên mọi trang và lên kế hoạch loại bỏ `'unsafe-inline'`.
  4. `BUG-004`: Chuyển `TechCommerce Huế (HUE-01)` từ tab `Miền Bắc` sang `Miền Trung`.
  5. `BUG-005`: Xử lý tràn ngang `320px` trên thanh tab chi nhánh và chống cắt mép nút hamburger.
  6. `BUG-008`: Thay toàn bộ ảnh sản phẩm có watermark bên thứ ba (`SWIFT WARE`, logo cửa hàng khác) và tự host ảnh hero banner.
- **Các hạng mục có thể xử lý sau bản vá nóng**: Nâng cấp nút thêm giỏ nhanh (quick-select biến thể) trên `/products`, bổ sung bộ chọn số lượng và sản phẩm liên quan trên PDP, tối ưu nút chat nổi không che nội dung, đồng bộ trạng thái nút Dark Mode, sửa các vấn đề WCAG (`h1`/`h2`, `<nav>`, kích thước vùng chạm `>=24px`), chuyển ảnh sang WebP/AVIF và bổ sung `/sitemap.xml`.
- **Kiểm thử bổ sung bắt buộc trên môi trường staging**: Cần chạy tiếp 6 test case chưa kiểm thử (checkout sau đăng nhập, thanh toán VNPay sandbox, đăng ký OTP email, quản trị `/admin`/`/staff`, đo CWV thực tế và kiểm tra cờ `HttpOnly`/`Secure`/`SameSite` của cookie) trước khi chốt nghiệm thu toàn diện.
