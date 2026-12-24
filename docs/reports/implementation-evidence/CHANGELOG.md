# Changelog — Branch `fix/remediation-2026-12-24`

Tổng thay đổi trên `E:\TechCommerce-remediation`: **18 tệp chỉnh sửa (`+172 / -37` dòng)** và **1 lớp mới** (`LoginAttemptService.java`).

## Security
- Thêm `com.techcommerce.auth.LoginAttemptService` và cập nhật `AuthController` để khóa đăng nhập theo cặp `(IP, email)` thay vì cho phép IP lạ khóa tài khoản nạn nhân toàn cục (`REM-06`).
- Bổ sung test `AuthControllerTest.failedLoginsFromAttackerIpDoNotLockOutVictimOnDifferentIp`.
- Bổ sung header `Content-Security-Policy-Report-Only` (không có `'unsafe-inline'` ở `script-src`) trong `SecurityConfig.java` theo lộ trình an toàn `RSK-01` (`REM-14`).
- Bổ sung cảnh báo log trong `DemoDataSeeder.java` nếu `DB_URL` chứa `supabase.co` khi bật `seed-demo-data` (`REM-20`).

## Checkout, PDP & Catalog UX
- Thay lớp phủ `.u443-ring` bằng viền CSS trực tiếp trên `.u443-c.is-sel` trong `lucian-components.css` (`REM-01`).
- Tự động chọn sẵn biến thể mặc định trên `product/detail.jsp` (khi không có `?chooseVariant=true`) và đổi thumbnail biến thể sang `loading="eager"` (`REM-04`, `REM-05`).
- Loại bỏ badge `Giảm X%` trùng lặp trên `product/_card.jsp` (`REM-17`).
- Tự động hoán đổi `minPrice > maxPrice` trong `StorefrontUiController.java` và hiển thị thông báo trạng thái trên `product/list.jsp` (`REM-18`).
- Thu gọn danh sách voucher `> 3` mã bằng `<details>` trên `cart/index.jsp` (`REM-19`).

## Responsive & Accessibility (WCAG 2.2 AA)
- Khôi phục hiển thị tên thương hiệu `TechCommerce.` và thêm `aria-label="Trang chủ TechCommerce"` trên `decorators/web.jsp` + `main.css` (`REM-07`).
- Sửa tràn ngang 5 viewport bằng `min-w-0` trên `product/list.jsp`, `overflow-x: clip` trong `main.css`, tinh chỉnh `decorators/auth.jsp` và thu gọn `.u447` dưới `380px` (`REM-02`, `REM-08`).
- Thu gọn `.u450-fab` mobile, dịch lên khi hiện sticky bar và tăng vùng đệm `footer` (`REM-03`, `REM-16`), thu gọn `.tc-trust-strip` mobile thành 2x2 (`REM-19`).
- Khắc phục 100% lỗi tương phản màu trên `admin/support/chat.jsp`, `product/detail.jsp` (`#B45309`) và `lucian-components.js`/`.css` (`.u036-word`) (`REM-09`).
- Gắn và đồng bộ `inert` cho `#tc-pdp-sticky-bar` trong `product/detail.jsp` và `tc-motion.js` (`REM-10`).
- Bổ sung `aria-label` cho `#filter-min-price` và `#filter-max-price` trong `product/list.jsp` (`REM-11`).

## Realtime & Console Stability
- Chuyển `notifications.js` sang kết nối `WebSocket` thuần (`/ws/websocket`) và gỡ `sockjs-client@1` CDN khỏi `decorators/admin.jsp` và `decorators/web.jsp` để loại bỏ hoàn toàn lỗi `Permissions policy violation: unload` (`REM-12`).
