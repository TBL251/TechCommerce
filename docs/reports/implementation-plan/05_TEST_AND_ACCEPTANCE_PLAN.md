# Kế hoạch kiểm thử và nghiệm thu (Test & Acceptance Plan)

## 1. Chiến lược kiểm thử xác minh

Mỗi task sau khi triển khai phải vượt qua đủ 3 lớp kiểm chứng trước khi đóng:
1. **Automated Unit & Integration Tests (`mvnw test`)**: Toàn bộ `33` suite sẵn có cộng thêm test mới cho bug vừa sửa (chạy trên H2 PostgreSQL mode).
2. **Real Browser Verification trên Staging cô lập (`http://localhost:8088` + Mailpit `8025`)**: Kiểm tra tương tác thật trên Desktop (`1920`, `1440`, `1366`), Tablet (`1024`, `768`) và Mobile (`430`, `390`, `375`, `320`), Console = 0 lỗi, Network 4xx/5xx ngoài ý muốn = 0.
3. **Security & Performance Re-measurement**: Kiểm tra `curl -sI` cho `Set-Cookie`, `CSP`, `content-language`, `/sitemap.xml` và chạy lại Lighthouse CLI so sánh trực tiếp với baseline (`LCP 3.5s` ở `/` và `5.0s` ở `/products`).

## 2. Test Case bổ sung (`TC-R01` – `TC-R11`) cho các bug chưa có test case riêng

| Test Case ID | Bug liên quan | Kịch bản kiểm thử | Kết quả kỳ vọng cụ thể |
|---|---|---|---|
| `TC-R01` | `BUG-007` | Kiểm tra vị trí FAB `.u450` ở `1440px` (footer), `1366px`, `1024px`, `390px`, `375px`, `320px`; mở và đóng chat 3 lần | Không che `"Hỗ trợ"`, `"Xem tất cả →"`, giá gốc hay CTA; icon giữ đúng tâm nút tròn sau khi đóng |
| `TC-R02` | `BUG-011` | Xóa sạch giỏ hàng về `0` sản phẩm và kiểm tra thanh bên `/cart` | Không còn 10 thẻ mã giảm giá xếp dọc khi giỏ trống |
| `TC-R03` | `BUG-017` | Tăng/giảm số lượng nhiều lần trên `/cart` và kiểm tra Accessibility Tree của bộ đếm | Số lượng không chớp trắng; DOM accessible name chỉ đọc số thực (ví dụ `"2"`), không chứa `"0123456789"` |
| `TC-R04` | `BUG-018` | Kiểm tra khu vực đánh giá trên PDP `/products/macbook-pro-14-m4` sau khi dọn dữ liệu mẫu | Không hiển thị tài khoản `"Khách Hàng Mẫu"` trên môi trường production |
| `TC-R05` | `BUG-019` | Mở dropdown chọn chi nhánh trên header ở `1440px` | Có khoảng cách ngang rõ ràng (`>= 8px`) giữa tên chi nhánh và mã (`BD-01`, `HUE-01`) |
| `TC-R06` | `BUG-020` | Gõ `"RTX"` vào ô tìm kiếm trên header | Kết quả card đồ họa và nguồn hiển thị đúng biểu tượng linh kiện (không dùng icon laptop) |
| `TC-R07` | `BUG-021` | Mở `/auth/register`, nhập mật khẩu và mật khẩu xác nhận khác nhau | Ô xác nhận có nút hiện/ẩn mật khẩu và hiển thị cảnh báo lệch mật khẩu ngay khi gõ |
| `TC-R08` | `BUG-025` | Chạy Lighthouse Accessibility trên `/` và `/products` | Mục `label-content-name-mismatch` = `0` lỗi; icon Material có `aria-hidden="true"` |
| `TC-R09` | `BUG-022` | Gọi `curl -sI` tới `/` và `GET /sitemap.xml` và `GET /robots.txt` | Header `content-language: vi-VN`; `/sitemap.xml` trả HTTP `200` XML hợp lệ; `robots.txt` có dòng `Sitemap:` |
| `TC-R10` | `BUG-026` | Đăng nhập `ADMIN` và mở trực tiếp `/admin` (không có `/dashboard`) | Hiển thị layout sidebar quản trị (`admin.jsp`), không hiển thị header storefront |
| `TC-R11` | `BUG-027` | Mở `/admin/users` ở `1440px` và truy cập `/staff` bằng tài khoản `STAFF` | Không cắt placeholder hay gãy 2 dòng badge `"Hoạt động"`; `/staff` chuyển hướng tới `/admin/dashboard` |

## 3. Ma trận Nghiệm thu (Task → Bug → Test Case → Expected Result → Evidence → Status)

| Task ID | Bug ID | Test Case | Điều kiện nghiệm thu đo lường được | Bằng chứng cần thu thập | Acceptance Status |
|---|---|---|---|---|---|
| `TASK-000` | — | `33` suite `src/test/java` | 100% test baseline PASS; tạo branch `fix/audit-remediation` | Log `mvnw test` | PENDING |
| `TASK-001` | `BUG-001` | `TC-016` | Đổi biến thể cập nhật `<h1>`, giá, SKU, thông số tiếng Việt đồng nhất (không khóa thô), tồn kho chính xác | Ảnh chụp PDP trước/sau đổi biến thể | PENDING |
| `TASK-002` | `BUG-002` | `TC-039`, `TC-040` | Ở `1024×768` có đúng 1 nút menu hoạt động được; 0 tràn ngang | Ảnh chụp `1024×768` & `768×1024` | PENDING |
| `TASK-003` | `BUG-023` | `TC-051` | `Set-Cookie: JSESSIONID` có đủ `HttpOnly; Secure; SameSite=Lax`; OAuth2 & VNPay return không lỗi | Output `curl -sI` production/HTTPS | PENDING |
| `TASK-004` | `BUG-003` | `TC-002`, `TC-049` | `0` lỗi Console CSP trên toàn bộ trang; không chặn script/WebSocket | Console/Network log Chromium | PENDING |
| `TASK-005` | `BUG-004` | `TC-005` | `Miền Bắc` = 2 (`HN-01`, `HP-01`), `Miền Trung` = 3 (`DN-01`, `HUE-01`, `NT-01`), `Miền Nam` = 3 (`HCM-01`, `BD-01`, `CT-01`) | Ảnh chụp 3 tab + `StoreControllerTest` | PENDING |
| `TASK-006` | `BUG-005` | `TC-042` | `scrollWidth <= 320` tại `320×568`; tab `"Miền Nam"` & nút hamburger không bị cắt | Ảnh chụp `320×568` | PENDING |
| `TASK-007` | `BUG-008` | `TC-007`, `TC-001` | `0` watermark bên thứ ba trên `Dell U2723QE`/`Corsair RM850e`; `0` request ảnh hero tới `lh3.googleusercontent.com` | Ảnh chụp + Network log | PENDING |
| `TASK-008` | `BUG-007` | `TC-036`, `TC-R01` | FAB không đè CTA/giá/footer; icon căn giữa sau 3 lần mở/đóng | Ảnh chụp desktop footer & mobile | PENDING |
| `TASK-009` | `BUG-006` | `TC-019`, `QaV5RegressionTest` | Thẻ đa biến thể không còn đá sang PDP báo lỗi đỏ; `QaV5RegressionTest` PASS | Video/ảnh thao tác + log test | PENDING |
| `TASK-010` | `BUG-012` | `TC-024`, `TC-025` | Bấm `"Áp dụng"` rỗng hiện cảnh báo lỗi; áp mã sai & đúng (`TECH500K`) PASS | Ảnh chụp `/cart` | PENDING |
| `TASK-011` | `BUG-026`, `BUG-013`, `BUG-027` | `TC-034`, `TC-035`, `TC-R10`, `TC-R11` | `/admin` dùng `admin.jsp`; `/account` → `/profile`; `/staff` → `/admin/dashboard` | Ảnh chụp + `SiteMeshConfigTest` | PENDING |
| `TASK-012` | `TC-009` | `TC-008`, `TC-009` | `/products` phân trang `12` SP/trang, giữ nguyên filter/sort khi chuyển trang | Ảnh chụp trang 1 & trang 2 | PENDING |
| `TASK-013` | `TC-017` | `TC-017`, `TC-018` | PDP chọn được số lượng `>=1` và có `4` sản phẩm liên quan | Ảnh chụp PDP + `/cart` | PENDING |
| `TASK-014` | `BUG-009` | `TC-037` | Bật Dark Mode và chuyển sang `/products`, nút `.u447-b` giữ `aria-checked="true"` (Mặt trăng) | Ảnh chụp Dark Mode `/products` | PENDING |
| `TASK-015` | `BUG-010`, `BUG-011` | `TC-010`, `TC-022`, `TC-R02` | `<select>` căn giữa chiều dọc; giỏ trống ẩn/thu gọn 10 mã giảm giá | Ảnh chụp `/products` & `/cart` trống | PENDING |
| `TASK-016` | `BUG-014..017`, `BUG-025` | `TC-045`, `TC-R03`, `TC-R08` | `h1` trước `h2`; có `<nav>`; 0 lỗi `label-content-name-mismatch`; 0 touch target `<24px` ở `390px`; odometer sạch a11y | Lighthouse A11y + DOM check | PENDING |
| `TASK-017` | `BUG-018..021`, `BUG-027` | `TC-R04..R07`, `TC-R11` | Hết dính chữ dropdown, đúng icon autocomplete, có nút hiện mật khẩu xác nhận, `/admin/users` gọn | Ảnh chụp từng màn hình | PENDING |
| `TASK-018` | `BUG-024` | `TC-047`, `TC-048` | Lighthouse `LCP <= 2.5 s` trên `/` và `/products`, `CLS = 0`, Performance `>= 90` (`/`) & `>= 85` (`/products`) | File JSON Lighthouse mới | PENDING |
| `TASK-019` | `BUG-022` | `TC-052`, `TC-R09` | `content-language: vi-VN`; `/sitemap.xml` HTTP `200` XML hợp lệ; `robots.txt` khai báo `Sitemap:` | Output `curl -sI` & XML | PENDING |
| `TASK-020` | Tất cả | `TC-001..052`, `TC-R01..11` | `0` S0/S1/S2 mở; 100% test tự động PASS; điểm audit lại `>= 90/100`; diễn tập rollback thành công | Báo cáo nghiệm thu phát hành | PENDING |

## 4. Tiêu chí Go / No-Go trước khi phát hành Production

- **GO** khi: `0` lỗi S0/S1/S2 còn mở, 100% `mvnw test` PASS, toàn bộ luồng mua hàng (Checkout COD + VNPay Sandbox + OTP Mailpit + RBAC 403) PASS trên staging, `JSESSIONID` có `Secure; SameSite=Lax`, Lighthouse `LCP <= 2.5 s`, và ảnh Docker production cũ sẵn sàng rollback.
- **NO-GO** nếu bất kỳ tiêu chí P0/P1 nào thất bại hoặc phát sinh lỗi mới trên luồng đăng nhập/giỏ hàng/thanh toán.
