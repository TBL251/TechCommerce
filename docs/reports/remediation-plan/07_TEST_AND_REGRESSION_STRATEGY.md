# 07 – Chiến lược kiểm thử và hồi quy (Test & Regression Strategy)

## 1. Chiến lược kiểm thử 10 tầng bắt buộc

| Tầng kiểm thử | Công cụ | Phạm vi áp dụng | Điều kiện đạt |
|---|---|---|---|
| 1. Unit Testing | JUnit 5 + Mockito (`mvnw test`) | `LoginAttemptService` (`REM-06`), logic hoán đổi giá (`REM-18`), thống kê dashboard (`REM-13`) | 100% PASS, không giảm coverage |
| 2. Integration Testing | Spring Boot Test + MockMvc (H2 PostgreSQL mode) | `AuthControllerTest`, `StoreControllerTest`, `QaV5RegressionTest`, header CSP (`REM-14`), Admin RBAC (`REM-13`) | 35+ suite PASS 100% |
| 3. API Testing | Playwright `APIRequestContext` / MockMvc | `/api/health`, `/api/products/suggest`, `/api/notifications`, `/admin/dashboard/export.csv`, CSRF POST | Đúng HTTP status, schema JSON, chặn CSRF 403 |
| 4. Functional Testing | Playwright (Chrome) | Auth, Search, Filter (kể cả `minPrice > maxPrice`), Sort, Cart, Voucher, Showroom, Orders, Admin | 100% kịch bản hợp lệ & biên PASS |
| 5. Security Regression | MockMvc + Playwright | Khóa đăng nhập theo IP (`REM-06`), CSP không còn `'unsafe-inline'` (`REM-14`), XSS search, SQLi login, RBAC Customer/Staff 403, `HttpOnly`/`Secure`/`SameSite` | 0 lỗ hổng tái xuất hiện |
| 6. End-to-End Testing | Playwright (Chrome) | Guest -> PDP (không cần bấm lại biến thể mặc định) -> Cart -> Login Merge -> Checkout (COD & Pickup/Delivery) -> Order Success -> `/orders` Reload -> Cancel | Toàn luồng 100% PASS, dữ liệu nhất quán sau F5 |
| 7. Browser Testing | Playwright trên Chrome + Microsoft Edge | `/`, `/products`, `/products/macbook-pro-14-m4`, `/cart`, `/checkout`, `/auth/login`, `/admin/dashboard` | 0 lỗi Console, 0 `pageerror`, 0 ảnh `naturalWidth === 0` trên cả Chrome và Edge |
| 8. UI Regression | Screenshot comparison + Bounding-box check | `/checkout` radio card (`REM-01`), FAB overlap (`REM-03`), logo header (`REM-07`), badge `_card.jsp` (`REM-17`), Light & Dark Mode | 0 lỗi đè chữ, 0 lỗi cắt hình |
| 9. Responsive Testing | Playwright 5 viewport (`1920`, `1366`, `768`, `390`, `320`) | `/`, `/products`, `/products/{slug}`, `/cart`, `/auth/login`, `/admin/dashboard` | `scrollWidth <= clientWidth` trên 100% trang/viewport; vùng chạm mobile đạt `>= 24x24px` |
| 10. Performance & A11y | Playwright Timing + `axe-core` WCAG 2.2 AA + Lighthouse | Thời gian tải `/admin/dashboard`, `/admin/catalog`, `/admin/orders` (`REM-13`); `axe-core` trên toàn bộ route | 0 lỗi `critical`/`serious` từ `axe-core`; trang Admin `< 1.5s` local |

---

## 2. Kịch bản kiểm thử chi tiết cho từng Bug (Repro -> Verify -> Negative -> Regression)

| Bug ID | Tái hiện lỗi cũ (Repro) | Xác nhận đã sửa (Verify) | Negative Test | Regression Test | Bằng chứng cần thu thập |
|---|---|---|---|---|---|
| **REM-01** | Mở `/checkout` -> thấy viền xanh ôm 2 thẻ & cắt chữ COD | Mở `/checkout` -> viền xanh chỉ ôm thẻ `PICKUP` và `VNPAY`; bấm đổi sang `DELIVERY` và `COD` -> viền dịch chuyển khớp 100% | Resize cửa sổ từ `1440px` xuống `390px` ngay trên `/checkout` | Kiểm tra cả Light Mode & Dark Mode | Screenshot `/checkout` trước/sau + bounding-box log |
| **REM-02** | Mở `/products` ở `390x844` -> `scrollWidth = 572` | `scrollWidth === 390` (mobile) và `320` (small mobile) | Vuốt ngang thanh `.tc-cat-strip` chọn danh mục cuối cùng | Kiểm tra lọc bộ lọc sidebar trên Desktop `1440px` | Screenshot `390x844` & `320x568` + DOM metrics |
| **REM-03** | Mở `/products` ở `390x844` -> FAB đè nút `"Chọn bản"` | FAB không giao cắt bounding box với nút CTA và link footer | Mở/đóng hộp chat nhiều lần liên tục | Kiểm tra nút chat vẫn mở được trên mọi trang | Screenshot + báo cáo kiểm tra giao cắt tọa độ |
| **REM-04** | Mở `/products/macbook-pro-14-m4` -> bấm "Thêm vào giỏ" -> bị báo lỗi | Mở PDP -> bấm "Thêm vào giỏ" ngay -> vào `/cart` có đúng `MBP14-M4-SB-512` (`34.990.000₫`) | Mở PDP kèm `?chooseVariant=true` kiểm tra hành vi nhắc chọn | Chọn biến thể 2 (`24GB/1TB`, `Silver`) -> kiểm tra giỏ đúng `42.990.000₫` + `QaV5RegressionTest` | Log Playwright E2E + screenshot `/cart` |
| **REM-05** | Mở PDP trên Edge `1366x768` -> 4 ảnh `naturalWidth === 0` | Mở PDP trên Edge `1366x768`, cuộn toàn trang -> `brokenImgs === 0` | Chuyển đổi qua lại ảnh thumbnail biến thể trên Edge | Kiểm tra lại trên Chrome `1440x900` | Log Playwright Edge + screenshot |
| **REM-06** | Nhập sai 5 lần email khách từ IP A -> IP B cũng bị khóa 15 phút | IP A sai 5 lần bị chặn `423`/`429`; IP B đúng mật khẩu đăng nhập 302 thành công | IP A tiếp tục thử lần 6 vẫn bị chặn; gửi 100 IP giả không gây lỗi bộ nhớ | Chạy `AuthControllerTest` toàn phần | Output `mvnw test -Dtest=AuthControllerTest` |
| **REM-07** | Mở `/` trên `1440px` -> mất chữ `TechCommerce.`, `axe-core` báo `link-name` | Chữ `TechCommerce.` hiển thị; `axe-core` 0 lỗi `link-name` trên 13 trang | Kiểm tra ở `320px` (khi chữ ẩn có `aria-label` giữ accessible name) | Kiểm tra toàn bộ header links | Báo cáo `axe-core` JSON + screenshot Desktop |
| **REM-08** | Mở `/auth/login` ở `320x568` -> `scrollWidth = 356`, cắt nút `"← Trang chủ"` | `scrollWidth <= 320` trên `/auth/login`, `/`, PDP | Bật Dark Mode trên `320x568` | Kiểm tra `/auth/register`, `/auth/forgot-password` ở `320x568` | Screenshot `320x568` cho 3 trang |
| **REM-09** | `axe-core` báo 34 lỗi `color-contrast` trên `/admin/chat` | `axe-core` báo 0 lỗi `color-contrast` trên `/admin/chat`, PDP, `/auth/register`, `/profile` | Kiểm tra ở cả Dark Mode | Kiểm tra nút xóa vẫn bấm mở modal xác nhận | Báo cáo `axe-core` JSON |
| **REM-10** | `axe-core` báo `aria-hidden-focus` tại `#tc-pdp-sticky-bar` | `axe-core` 0 lỗi; nhấn Tab ở đầu trang không lọt vào sticky bar | Cuộn xuống hiện sticky bar -> nhấn Tab vào nút "Chọn mua ngay" -> hoạt động | Kiểm tra bấm nút "Chọn mua ngay" cuộn lên form mua | Báo cáo `axe-core` + log Tab sequence |
| **REM-11** | 2 input `minPrice`/`maxPrice` thiếu label | 0 input thiếu label trên `/products` | Nhập giá bằng bàn phím & nhấn Enter | Lọc giá hoạt động bình thường | Báo cáo DOM audit |
| **REM-12** | `/admin/dashboard` có 2 lỗi `Permissions policy violation: unload` | 0 lỗi Console trên `/admin/dashboard`, `/admin/orders`, `/admin/chat` | Reload và chuyển trang liên tiếp trong Admin | Chat realtime & chuông thông báo vẫn hoạt động | Log Playwright Console sạch |
| **REM-13** | `/admin/dashboard` tải `4.47s`, `/admin/orders` `3.52s` | Thời gian tải giảm `< 1.5s` local (hoặc giảm >= 50% SQL) | Đăng nhập bằng `STAFF` kiểm tra chỉ thấy đơn chi nhánh của mình | Xuất `/admin/dashboard/export.csv` khớp số liệu KPI | Log timing trước/sau + `mvnw test` |
| **REM-14** | CSP `script-src` còn `'unsafe-inline'` | Header CSP không còn `'unsafe-inline'` ở `script-src`, 0 lỗi CSP Console | Thử chèn `<script>alert(1)</script>` vào tham số URL bị chặn | Chạy toàn bộ E2E nút tương tác Storefront + Admin | Header HTTP + log Playwright Console |
| **REM-15** | Ảnh `Dell U2723QE` có watermark `"SWIFT WARE"` | Ảnh sạch watermark trên `/` và `/products` | Mở trang chi tiết `Dell U2723QE` kiểm tra ảnh chính | Không lỗi 404 ảnh trên Chrome & Edge | Screenshot `/` và `/products` |
| **REM-16** | Nhiều nút mobile `< 24x24px` | 0 nút tương tác chính `< 24x24px` trên `390x844` | Kiểm tra không gây tràn ngang ở `320x568` | Kiểm tra giao diện Desktop không bị phình to | Script đo kích thước bounding box |
| **REM-17** | Thẻ `ASUS Zenbook 14 OLED` hiện 2 badge `Giảm 9%` | Chỉ hiện 1 badge `Giảm 9%` góc trái | Thẻ có badge `"Bán chạy"` + `Giảm 7%` vẫn hiện đủ 2 badge khác nhau | Kiểm tra toàn bộ lưới `/products` | Screenshot sản phẩm tương tự PDP |
| **REM-18** | `/products?minPrice=90000000&maxPrice=10000000` trả rỗng im lặng | Tự hoán đổi `10tr–90tr`, hiển thị sản phẩm kèm thông báo | Nhập số âm `-1000` hoặc chữ `abc` vẫn không lỗi 500 | Lọc khoảng giá xuôi bình thường | Log Playwright + MockMvc test |
| **REM-19** | 10 voucher xếp dọc trên `/cart`; Hero dưới fold ở `320px` | Giỏ trống ẩn voucher; có hàng hiện 3 mã + nút mở rộng; Hero thấy rõ trên `320x568` | Bấm mở rộng xem đủ 10 mã và áp mã hợp lệ | Đặt hàng từ `/cart` vẫn hoạt động | Screenshot `/cart` và `/` `320x568` |
| **REM-20** | Seed review trên prod & rủi ro `.env` | Xác nhận `app.seed-demo-data=false` ở `application-prod.yml` và có cảnh báo khi dev dùng DB prod | Khởi động profile `prod` không gọi `seedIfEmpty()` | Chạy `mvnw test` không bị ảnh hưởng | Log kiểm tra config & test |
