# 02 – Phân tích nguyên nhân gốc (Root Cause Analysis)

Quy ước phân loại bằng chứng nguyên nhân gốc:
- **Confirmed Root Cause**: Đã xác minh trực tiếp trong mã nguồn và/hoặc DOM thực tế trên trình duyệt tại commit `3bb733d`.
- **Probable Root Cause**: Có cơ sở kỹ thuật rõ ràng từ mã nguồn nhưng cần đo lại giá trị runtime để khẳng định hoàn toàn.
- **Root Cause Requires Verification**: Đã tái hiện được triệu chứng trên trình duyệt thực tế nhưng cần kiểm tra DevTools Network/Stack Trace/SQL Profiler trước khi chốt sửa đổi.

---

## REM-01: Khung viền xanh radio card lệch và cắt ngang chữ trên `/checkout`
- **Nguồn**: QA Live 24/12 (`BUG-01`), bằng chứng `e2e_03_checkout.png`.
- **Mức độ**: High | **Trạng thái nguyên nhân**: **Probable Root Cause (Requires DevTools verification)**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/order/checkout.jsp:37-53, 93-109`
  - `src/main/webapp/assets/css/lucian-components.css:635-654`
  - `src/main/webapp/assets/js/lucian-components.js:1292-1314`
- **Phân tích kỹ thuật**:
  - Thành phần `.u443-ring` (`<i class="u443-ring">`) dùng `position: absolute; top: 0; height: var(--h, 64px); transform: translateY(var(--y, 0px))`.
  - Hàm `initRadioCards` tính `--y` bằng `cards[i].offsetTop` và `--h` bằng `cards[i].offsetHeight` sau `120ms`.
  - Trên ảnh chụp `e2e_03_checkout.png`, khung viền xanh ở mục 1 ôm cả 2 thẻ và ở mục 2 cắt ngang thẻ thứ 2 — cho thấy hoặc `offsetHeight` trả về chiều cao sai lúc webfont/CSS chưa ổn định, hoặc có luật CSS đè lên `height`/`bottom` của `.u443-ring` (hoặc thẻ `<label class="u443-c">` chịu ảnh hưởng từ Bootstrap/Tailwind reset).
- **Bước xác minh bắt buộc trước khi sửa**: Kiểm tra computed `--h`, `--y`, `height`, `top`, `bottom` của `.u443-ring` trên Chrome DevTools tại `/checkout`.
- **Database / API / Auth Impact**: Không có.

---

## REM-02: Thanh danh mục `.tc-cat-strip` làm tràn ngang toàn trang `/products` trên Mobile
- **Nguồn**: QA Live 24/12 (`BUG-02`), bằng chứng `resp_mobile_390x844_products.png`.
- **Mức độ**: High | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp:170-183`
  - `src/main/webapp/assets/css/main.css:789-805`
- **Phân tích kỹ thuật**:
  - `.tc-cat-strip` đã có `display: flex; overflow-x: auto;`, nhưng thẻ cha chứa cột nội dung chính trong bố cục CSS Grid không đặt `min-w-0` (`min-width: 0`). Theo đặc tả CSS Grid, một grid item mặc định có `min-width: auto`, nên phần tử con flex ngang dài sẽ đẩy kích thước cột grid giãn ra `572px` trên viewport `390px` (và `537px` trên `320px`) thay vì cuộn bên trong `.tc-cat-strip`.
- **Database / API / Auth Impact**: Không có.

---

## REM-03: Nút Chat nổi (FAB) che khuất CTA `"Chọn bản"`, giá và liên kết footer
- **Nguồn**: Audit 23/12 (`BUG-007`) + QA Live 24/12 (`BUG-03`), bằng chứng `resp_mobile_390x844_products.png`.
- **Mức độ**: High | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/decorators/web.jsp` (widget `.u450`)
  - `src/main/webapp/assets/css/lucian-components.css` (quy tắc `.u450-fab`)
- **Phân tích kỹ thuật**:
  - Nút FAB cố định ở góc dưới phải (`position: fixed; right; bottom`) có kích thước lớn và không có khoảng đệm đáy (`padding-bottom`) đủ lớn ở `<main>`/`<footer>`, khiến nút đè trực tiếp lên nút CTA cuối hàng thẻ sản phẩm ở mobile `390px` và link `"Hỗ trợ"` ở footer.

---

## REM-04: Trang chi tiết sản phẩm không chọn sẵn biến thể mặc định dù đã hiển thị giá và SKU
- **Nguồn**: QA Live 24/12 (`BUG-04`), bằng chứng `03_product_detail_desktop.png` và log E2E Playwright.
- **Mức độ**: High | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp:214, 225, 902-955`
- **Phân tích kỹ thuật**:
  - JSP render sẵn `input.js-variant-id` với `value=""` (rỗng) ở dòng 214 và 225.
  - Phần tử fallback `#variant-selector` có đánh dấu `is-active` cho biến thể đầu tiên (`vst.first`), nhưng script tạo giao diện tách 2 hàng `#variant-storage-list` và `#variant-color-list` (dòng 902–955) ẩn `#variant-fallback-wrap` và cố tình để trạng thái chưa chọn cho đến khi người dùng bấm thủ công cả hai hàng. Trong khi đó, tiêu đề `<h1>`, giá (`34.990.000₫`) và SKU (`MBP14-M4-SB-512`) đã hiển thị sẵn bản đầu tiên, dẫn tới hành vi mâu thuẫn khi bấm "Thêm vào giỏ hàng".
- **Lưu ý kiểm tra thêm**: Cần rà soát luôn liệu `QaV5RegressionTest` hoặc test nào có kỳ vọng ban đầu `variantId=""` hay không.

---

## REM-05: 4 ảnh sản phẩm có `naturalWidth === 0` trên Microsoft Edge (`1366x768`) tại PDP
- **Nguồn**: QA Live 24/12 (`BUG-05`), log CrossBrowser-Edge.
- **Mức độ**: High | **Trạng thái nguyên nhân**: **Root Cause Requires Verification**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp` (gallery thumbnails, biến thể thumbs, thẻ sản phẩm tương tự `_card.jsp:13`)
- **Phân tích kỹ thuật**:
  - Trên Chrome `1440x900` có 0 ảnh lỗi, nhưng trên Edge `1366x768` có 4 `<img>` báo `naturalWidth === 0` tại thời điểm `networkidle`.
  - Hai giả thuyết chính cần kiểm tra bằng Edge DevTools Network: (1) thuộc tính `loading="lazy"` trên 4 thẻ sản phẩm tương tự ở cuối trang khiến Edge chưa tải ảnh khi chưa cuộn xuống vùng viewport; hoặc (2) đường dẫn ảnh của 1–4 biến thể/sản phẩm trả về 404/lỗi decode trên Edge.
- **Yêu cầu**: Không đoán; bước đầu của Task là in ra danh sách `src` và HTTP status của đúng 4 ảnh đó trên Edge sau khi cuộn trang.

---

## REM-06: Lỗ hổng khóa tài khoản người khác theo email (Account Lockout DoS — `V5-14`)
- **Nguồn**: QA V5 (`V5-14`), xác minh còn mở trên `3bb733d`.
- **Mức độ**: High | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/java/com/techcommerce/auth/AuthController.java:97-119`
  - `src/main/java/com/techcommerce/auth/User.java` (`failedLoginAttempts`, `lockedUntil`)
- **Phân tích kỹ thuật**:
  - `AuthController.login` cộng dồn `user.failedLoginAttempts` theo email thuần túy, không gắn giới hạn theo IP nguồn hoặc cặp `(IP, email)` ở tầng ứng dụng. Dù phiên đang mở của nạn nhân không còn bị thu hồi, kẻ tấn công chỉ cần gửi 5 lần sai mật khẩu là khóa quyền đăng nhập mới của chủ tài khoản trong 15 phút.
- **Bảo mật / Concurrency**: Cần đảm bảo bộ đếm theo IP có giới hạn kích thước bộ nhớ (tránh OOM khi bị IP spoofing) và chỉ tin tưởng `X-Forwarded-For` khi đứng sau Nginx reverse proxy đã cấu hình `server.forward-headers-strategy`.

---

## REM-07: Tên thương hiệu `TechCommerce.` bị ẩn ở mọi viewport & lỗi WCAG `link-name` toàn trang
- **Nguồn**: QA Live 24/12 (`BUG-07`), bằng chứng `01_home_desktop.png` và `axe-core`.
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/decorators/web.jsp:51-57`
  - `src/main/webapp/assets/css/tailwind.min.css`
- **Phân tích kỹ thuật**:
  - Dòng 56 dùng `class="hidden min-[360px]:inline ..."`. Tệp `tailwind.min.css` được build tĩnh không chứa utility tùy biến `min-[360px]:inline` (và tương tự cần kiểm tra `min-[390px]:inline` ở dòng 110). Do đó lớp `hidden` luôn thắng ở mọi kích thước màn hình kể cả `1920px`.
  - Khi chữ thương hiệu bị ẩn và icon `memory` có `aria-hidden="true"`, thẻ `<a href="/">` trở thành liên kết rỗng không có accessible name, gây ra lỗi `link-name` (Serious) trên toàn bộ 13 trang Storefront.

---

## REM-08: Tràn ngang Small Mobile (`320x568`) trên `/auth/login`, `/` và PDP
- **Nguồn**: QA Live 24/12 (`BUG-06`), bằng chứng `resp_small_mobile_320x568_login.png`.
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/decorators/auth.jsp:42-68`
  - `src/main/webapp/WEB-INF/decorators/web.jsp:48-147`
- **Phân tích kỹ thuật**:
  - Trên `auth.jsp`, thanh header đặt đồng thời chữ `TechCommerce.`, công tắc giao diện `.u447` (chiều rộng cố định lớn) và nút `"← Trang chủ"` (`whitespace-nowrap shrink-0`), tổng bề rộng vượt `320px` (`scrollWidth = 356px`), làm cắt cụt nút `"← Trang chủ"`.
  - Trên `web.jsp`, cụm hành động header trên PDP và trang chủ vượt `320px` (`336px` và `341px`).

---

## REM-09: Vi phạm tương phản màu WCAG AA trên `/admin/chat` (34 nút), PDP (`5★`) và Form mật khẩu
- **Nguồn**: QA Live 24/12 (`BUG-08`), bằng chứng `26_admin_chat.png` và `axe-core`.
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/admin/support/chat.jsp:127` (`bg-error-container text-error text-[11px]`)
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp` (`style="color: #F59E0B;"` cho nhãn `5★`)
  - `src/main/webapp/assets/css/lucian-components.css` (`.u036-word` trên `/auth/register` và `/profile`)
- **Phân tích kỹ thuật**:
  - Tỷ lệ tương phản giữa chữ và nền dưới ngưỡng 4.5:1 đối với chữ thường `< 18px` (`#F59E0B` trên `#FFFFFF` chỉ đạt ~2.1:1; `text-error` trên `bg-error-container` ở `11px` không đạt chuẩn).

---

## REM-10: Thanh mua nhanh `#tc-pdp-sticky-bar` vi phạm `aria-hidden-focus`
- **Nguồn**: QA Live 24/12 (`BUG-09`), bằng chứng `axe-core`.
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp:1072-1090`
- **Phân tích kỹ thuật**:
  - Thanh `#tc-pdp-sticky-bar` mặc định có `aria-hidden="true"` nhưng bên trong vẫn có nút `<button>` có thể nhận tiêu điểm bàn phím (focusable), vi phạm WCAG 4.1.2 / quy tắc `aria-hidden-focus` của `axe-core`. Cần đồng bộ thuộc tính `inert` (hoặc `tabindex="-1"` cho phần tử con) khi thanh đang ẩn.

---

## REM-11: Hai ô nhập khoảng giá `minPrice`, `maxPrice` trên `/products` thiếu `<label>` / `aria-label`
- **Nguồn**: QA Live 24/12 (`BUG-12`).
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp:151-155`
- **Phân tích kỹ thuật**:
  - Cả `#filter-min-price` và `#filter-max-price` chỉ có thuộc tính `placeholder`, không có thẻ `<label for="...">` hoặc `aria-label`, gây khó khăn cho người dùng trình đọc màn hình.

---

## REM-12: Lỗi Console `Permissions policy violation: unload is not allowed in this document.` trên `/admin/*`
- **Nguồn**: QA Live 24/12 (`BUG-10`), xác minh trên Chrome sạch không nạp `axe-core`.
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Root Cause Requires Verification**
- **Vị trí phát sinh**: Trang dùng decorator `src/main/webapp/WEB-INF/decorators/admin.jsp` và các thư viện JS nạp kèm (Bootstrap 5 / SockJS / STOMP hoặc script nhúng).
- **Phân tích kỹ thuật**:
  - Grep mã JS tự viết trong `assets/js/` không thấy `unload`, cho thấy lời gọi `addEventListener('unload', ...)` nhiều khả năng xuất phát từ thư viện ngoài (như `sockjs-client` trên trang Admin dùng WebSocket) trong khi trình duyệt Chromium mới áp dụng chính sách chặn sự kiện `unload`.
- **Bước xác minh bắt buộc**: Chạy Playwright lắng nghe `page.on('console')` kèm `location()` trên `/admin/dashboard` để xác định chính xác file và dòng phát sinh trước khi vá/nâng cấp thư viện.

---

## REM-13: Tốc độ tải trang Admin chậm (`3.5s – 4.5s` local) và xác minh lại LCP production (`BUG-024`)
- **Nguồn**: QA Live 24/12 (`BUG-11`) + Audit 23/12 (`BUG-024`).
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Probable Root Cause (Requires SQL/Timing Profiling)**
- **Vị trí phát sinh**:
  - `src/main/java/com/techcommerce/auth/AdminUserController.java:32-40` (`/admin/dashboard`)
  - `src/main/java/com/techcommerce/common/AdminUiController.java:70-82, 277-306` (`/admin/catalog`, `/admin/orders`)
  - `src/main/java/com/techcommerce/commerce/CommerceService.java` (các phương thức tổng hợp dashboard/đơn hàng)
- **Phân tích kỹ thuật**:
  - Dù commit `8a71418` đã tối ưu N+1 cho storefront, `/admin/dashboard` vẫn mất `4.47s`, `/admin/catalog` `3.72s`, `/admin/orders` `3.52s` khi mở thực tế (nghi ngờ tải toàn bộ bảng không phân trang hoặc nhiều truy vấn tổng hợp tuần tự qua kết nối DB từ xa). Cần bật log timing / Hibernate statistics ở bước điều tra để xác định truy vấn chậm nhất.

---

## REM-14: Chính sách CSP vẫn còn `'unsafe-inline'` (tồn đọng từ `BUG-003`)
- **Nguồn**: Audit 23/12 (`BUG-003`), xác minh trên `SecurityConfig.java:44-45`.
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/java/com/techcommerce/config/SecurityConfig.java:43-51`
  - Các tệp JSP sử dụng inline `<script>` và inline event handler (`onclick=`, `onchange=`, `style=`).
- **Phân tích kỹ thuật**:
  - Lỗi chặn Cloudflare Insights đã được sửa, nhưng `'unsafe-inline'` vẫn còn trong `script-src` và `style-src` vì nhiều trang JSP dùng script nội tuyến và thuộc tính `onclick`/`onchange`. Bỏ `'unsafe-inline'` đột ngột sẽ làm hỏng toàn bộ sự kiện giao diện; cần chuyển dần sang CSP nonce (tạo theo từng request qua Filter) hoặc tách JS sang tệp tĩnh.

---

## REM-15: Ảnh sản phẩm `Dell UltraSharp U2723QE` còn dính watermark `"SWIFT WARE"` (`BUG-008`)
- **Nguồn**: Audit 23/12 (`BUG-008`) + xác minh live trong `01_home_desktop.png`.
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/assets/images/products/dell-u2723qe-front.jpg` (và kiểm tra lại `corsair-rm850e-850w.jpg`)
- **Phân tích kỹ thuật**:
  - Tệp ảnh cục bộ chứa watermark cửa hàng bên thứ ba và tem bảo hành bị cắt mép, làm giảm uy tín thương hiệu bán lẻ chính hãng.

---

## REM-16: Vùng chạm (touch target) trên Mobile nhỏ hơn chuẩn WCAG 2.2 AA 2.5.8 (`BUG-016`)
- **Nguồn**: Audit 23/12 (`BUG-016`) + QA Live 24/12 (`15` phần tử trên `/`, `41` trên `/products`, `22` trên PDP dưới `32x32px`).
- **Mức độ**: Medium | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/decorators/web.jsp` (nút header, link footer)
  - `src/main/webapp/WEB-INF/jsp/product/_card.jsp` (nút so sánh, yêu thích)
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp` (chip lọc)
- **Phân tích kỹ thuật**:
  - Nhiều liên kết và nút icon đặt kích thước `h-6`/`h-7` hoặc padding nhỏ trên mobile, khiến vùng chạm nhỏ hơn `24x24px` (WCAG 2.2 AA tối thiểu) và `40–44px` (khuyến nghị thao tác ngón tay).

---

## REM-17: Trùng lặp 2 badge `"Giảm 9%"` trên thẻ sản phẩm `ASUS Zenbook 14 OLED`
- **Nguồn**: QA Live 24/12 (`BUG-13`), bằng chứng `03_product_detail_desktop.png`.
- **Mức độ**: Low | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/product/_card.jsp:7-12`
- **Phân tích kỹ thuật**:
  - Thẻ render độc lập cả `tc-discount-badge` (`Giảm ${cardProduct.discountPercent}%`) và `tc-installment-badge` (`${cardProduct.badgeText}`) mà không kiểm tra trường hợp `badgeText` trong DB cũng chứa chuỗi `"Giảm X%"`.

---

## REM-18: Bộ lọc khoảng giá ngược (`minPrice > maxPrice`) trả về trang rỗng không cảnh báo
- **Nguồn**: QA Live 24/12 (`BUG-14`).
- **Mức độ**: Low | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/java/com/techcommerce/common/StorefrontUiController.java:97-197`
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp:150-160`
- **Phân tích kỹ thuật**:
  - Không có bước hoán đổi hoặc thông báo nhắc người dùng khi `minPrice > maxPrice`, khiến truy vấn SQL `price >= min AND price <= max` trả về 0 sản phẩm một cách âm thầm.

---

## REM-19: Bố cục phụ trên `/cart` (10 voucher xếp dọc) và `/` Mobile 320px (4 trust badge đẩy Hero xuống)
- **Nguồn**: Audit 23/12 (`BUG-011`) + QA Live 24/12 (`BUG-15`), bằng chứng `e2e_01_guest_cart_filled.png`, `resp_small_mobile_320x568_home.png`.
- **Mức độ**: Low | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/webapp/WEB-INF/jsp/cart/index.jsp` (danh sách voucher gợi ý)
  - `src/main/webapp/WEB-INF/jsp/health.jsp` (vị trí và grid của trust strip trên mobile)

---

## REM-20: Vệ sinh dữ liệu mẫu (`Khách Hàng Mẫu`) & rào chắn bảo vệ môi trường `.env` (`BUG-018`)
- **Nguồn**: Audit 23/12 (`BUG-018`) + QA V5 (Mục 6).
- **Mức độ**: Low | **Trạng thái nguyên nhân**: **Confirmed Root Cause**
- **Vị trí phát sinh**:
  - `src/main/java/com/techcommerce/config/DemoDataSeeder.java`
  - Tài liệu cấu hình môi trường cục bộ (`.env.example`, quy trình vận hành)
- **Phân tích kỹ thuật**:
  - Đánh giá mẫu `"Khách Hàng Mẫu"` đang hiển thị công khai trên môi trường chạy thật; đồng thời máy phát triển cần tách biệt rõ `.env` trỏ Docker PostgreSQL cục bộ thay vì chung Supabase production.
