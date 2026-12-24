# 11 – Tiêu chí nghiệm thu (Acceptance Criteria)

## 1. Tiêu chí nghiệm thu toàn hệ thống (Global AC)

Một bản sửa lỗi chỉ được nghiệm thu khi đồng thời thỏa mãn 100% các điều kiện sau:
1. **Build & Automated Test**: `mvnw.cmd test` đạt 100% PASS trên toàn bộ 35 bộ test cũ và tất cả bộ test mới được bổ sung.
2. **Zero Console & JS Errors**: 0 lỗi `console.error` và 0 lỗi `pageerror` trên toàn bộ trang Storefront, Auth và Admin khi mở bằng Chrome sạch (không nạp `axe-core`).
3. **Zero Broken Images**: 0 thẻ `<img>` có `naturalWidth === 0` sau khi tải và cuộn trang trên cả Chrome và Microsoft Edge.
4. **Zero Horizontal Overflow**: `document.documentElement.scrollWidth <= document.documentElement.clientWidth` trên toàn bộ 5 viewport (`1920x1080`, `1366x768`, `768x1024`, `390x844`, `320x568`) cho `/`, `/products`, `/products/{slug}`, `/cart`, `/auth/login`, `/checkout` và `/admin/dashboard` (tablet/mobile).
5. **Accessibility WCAG 2.2 AA**: `axe-core` trả về **0 lỗi `critical`** và **0 lỗi `serious`** trên tất cả các trang Storefront, Auth và Admin.
6. **Security Integrity**: Không làm yếu CSRF, RBAC (`403` cho Customer vào `/admin/*` và Staff vào `/admin/users`, `/admin/stores`), `HttpOnly`/`Secure`/`SameSite` cookie, hoặc lọc dữ liệu theo `storeId` của `STAFF`.
7. **E2E Checkout Consistency**: Luồng Guest -> PDP (mua ngay cấu hình mặc định và mua biến thể thứ 2) -> Cart -> Login Merge -> Checkout COD -> `/order/success` -> `/orders` (sau F5) -> Cancel PASS 100%.

---

## 2. Tiêu chí nghiệm thu chi tiết theo từng Bug

| Bug ID | Điều kiện nghiệm thu cụ thể (PASS Criteria) |
|---|---|
| `REM-01` | Trên `/checkout`, viền chọn màu xanh chỉ ôm đúng 1 thẻ radio đang chọn (không cắt chữ COD/Delivery), tự cập nhật chính xác khi đổi lựa chọn hoặc resize ở cả Light Mode và Dark Mode. |
| `REM-02` | Trên `/products` tại `390x844` và `320x568`, `scrollWidth === clientWidth`; thanh danh mục `.tc-cat-strip` cuộn ngang gọn trong khung. |
| `REM-03` | Nút Chat FAB không giao cắt với nút `"Chọn bản"`, giá sản phẩm hay liên kết footer trên `390x844`, `320x568`, `1366x768`, `1440x900`. |
| `REM-04` | Mở `/products/macbook-pro-14-m4` (không có `?chooseVariant=true`), biến thể mặc định được chọn sẵn (`variantId=1`); bấm "Thêm vào giỏ hàng" thành công ngay vào `/cart` đúng giá `34.990.000₫`; đổi sang bản 2 (`24GB/1TB`) thêm vào giỏ đúng `42.990.000₫`. |
| `REM-05` | Mở `/products/macbook-pro-14-m4` trên Microsoft Edge `1366x768`, cuộn hết trang: 0 ảnh có `naturalWidth === 0`. |
| `REM-06` | Nhập sai mật khẩu 5 lần từ IP A chỉ chặn IP A (`423`/`429`), không chặn IP B đăng nhập đúng mật khẩu; phiên đang hoạt động của chủ tài khoản không bị đăng xuất; test tự động mới PASS. |
| `REM-07` | Chữ `TechCommerce.` hiển thị trên header từ `380px` trở lên (kể cả `1440px`/`1920px`); logo `<a href="/">` có `aria-label`; `axe-core` báo 0 lỗi `link-name` trên toàn bộ 13 trang storefront. |
| `REM-08` | Tại `320x568`, `/auth/login`, `/` và `/products/{slug}` có `scrollWidth <= 320`; nút `"← Trang chủ"` trên `/auth/login` hiển thị đầy đủ không bị cắt. |
| `REM-09` | `axe-core` báo 0 lỗi `color-contrast` trên `/admin/chat`, `/products/{slug}`, `/auth/register`, `/profile` ở cả Light Mode và Dark Mode. |
| `REM-10` | `axe-core` báo 0 lỗi `aria-hidden-focus` trên PDP; nhấn `Tab` ở đầu trang không focus vào nút trong `#tc-pdp-sticky-bar`; khi cuộn xuống thanh hiện ra vẫn focus và bấm được bình thường. |
| `REM-11` | Hai ô `minPrice` và `maxPrice` trên `/products` có accessible label; 0 input thiếu nhãn trên toàn trang. |
| `REM-12` | Mở `/admin/dashboard`, `/admin/orders`, `/admin/chat` bằng Chrome sạch: 0 lỗi `Permissions policy violation: unload` trong Console; chat realtime và thông báo vẫn hoạt động. |
| `REM-13` | Thời gian tải local `/admin/dashboard`, `/admin/catalog`, `/admin/orders` giảm xuống `< 1.5s` (hoặc giảm >= 50% số lượng câu truy vấn SQL); số liệu KPI và xuất CSV khớp 100%; `STAFF` chỉ xem được chi nhánh của mình. |
| `REM-14` | Header `Content-Security-Policy` không còn `'unsafe-inline'` trong `script-src`; toàn bộ nút tương tác trên Storefront và Admin hoạt động bình thường với 0 lỗi CSP Console. |
| `REM-15` | Ảnh `Dell UltraSharp U2723QE` (và `Corsair RM850e` nếu có) không còn watermark cửa hàng bên thứ ba. |
| `REM-16` | Trên Mobile `390x844`, các nút thao tác chính và liên kết footer đạt kích thước vùng chạm `>= 24x24px` (WCAG 2.2 AA 2.5.8) và không gây tràn ngang. |
| `REM-17` | Thẻ `ASUS Zenbook 14 OLED` chỉ hiển thị 1 badge `Giảm 9%`, không lặp lại ở góc phải. |
| `REM-18` | Truy cập `/products?minPrice=90000000&maxPrice=10000000` tự động hoán đổi sang `10.000.000–90.000.000` và hiển thị thông báo rõ ràng. |
| `REM-19` | Trên `/cart`, giỏ trống ẩn danh sách 10 mã giảm giá; giỏ có hàng hiện gọn 3 mã + nút mở rộng. Trên `/` ở `320x568`, tiêu đề Hero nằm trong màn hình đầu tiên. |
| `REM-20` | `application-prod.yml` giữ `app.seed-demo-data: false`; có cảnh báo rõ khi chạy local bằng `.env` trỏ DB production; quy trình dọn đánh giá mẫu trên production được ghi nhận rõ ràng. |
