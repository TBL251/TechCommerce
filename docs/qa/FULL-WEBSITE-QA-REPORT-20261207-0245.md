# Báo cáo kiểm toán chất lượng website TechCommerce hậu triển khai (Phiên bản v2: 2026-12-07 02:45)

> Lưu ý: Theo quy tắc bảo toàn báo cáo lịch sử, tệp này được tạo mới với dấu thời gian và không ghi đè [FULL-WEBSITE-QA-REPORT.md](file:///E:/TechCommerce/docs/qa/FULL-WEBSITE-QA-REPORT.md) hay [FULL-BUGFIX-REPORT.md](file:///E:/TechCommerce/docs/qa/FULL-BUGFIX-REPORT.md). Phiên kiểm toán thực thi hoàn toàn ở vai trò Tester độc lập, không sửa mã nguồn, không thay đổi dữ liệu production và không commit/push.

## 1. Executive summary

- **Tên dự án:** TechCommerce (`com.techcommerce:techcommerce`)
- **Phiên bản:** `0.0.1-SNAPSHOT` (Spring Boot `3.3.5`, Java `17` bytecode trên OpenJDK `21.0.13.1`)
- **Nhánh & Commit được kiểm toán:** `develop` / `main` tại commit `b404c70` (đã build và triển khai thành công qua CI/CD run `#47692643171` lên image `ghcr.io/tbl251/techcommerce:b404c7050494dcf153503115f60bfeca762028df`)
- **Môi trường kiểm thử:**
  1. Kiểm tra chỉ đọc (read-only, không ghi dữ liệu) qua HTTPS thật trên `https://techcommerce.store` (Cloudflare Tunnel + Nginx `1.27` + Spring Boot container + Supabase PostgreSQL 16).
  2. Kiểm thử tương tác, tạo dữ liệu, biên, bảo mật và đồng thời trên phiên bản chạy cô lập cục bộ cổng `8097` (và đối chiếu kết quả cổng `8096`), hồ sơ `SPRING_PROFILES_ACTIVE=test`, H2 `2.2.224` (`MODE=PostgreSQL`).
- **Thời gian kiểm thử:** `2026-12-07 02:43 - 02:48 (UTC+7)`
- **Tổng số module & chức năng:** `9` module, `49` route, `42` chức năng (`39` đã thực thi, `3` `BLOCKED` do tích hợp ngoài)
- **Tổng số test thực thi:**
  - Bộ test Maven JUnit (`20` lớp): `63/63 PASS` (`0 Failed`, `0 Skipped`)
  - Kiểm tra chỉ đọc trên production `https://techcommerce.store`: `4` nhóm HTTP (`3 PASS`, `1` xác nhận lỗi cookie trực tiếp), `3` trang Web Vitals trên Chrome `158`, `6` mẫu responsive trên Edge `158`
  - Kiểm thử cục bộ cô lập (API, RBAC, `22` kịch bản exploratory vòng 1 + vòng 2, `22` trang Chrome `158`, `48` mẫu `8` khung nhìn responsive, `6` trang Dark Mode, `12` mẫu Edge `158`)
- **Tổng số lỗi xác nhận có bằng chứng:** **`15` lỗi** (`1 Critical`, `4 High`, `7 Medium`, `3 Low`), trong đó đợt kiểm toán sâu v2 phát hiện thêm **`3` lỗi mới nghiêm trọng/trung bình** (`BUG-QA-01` double-submit tạo trùng đơn hàng, `BUG-QA-05` voucher tồn đọng trong session chặn thanh toán, `BUG-QA-15` TTFB production `1,55 - 1,67s`) cùng bằng chứng xác nhận trực tiếp trên `https://techcommerce.store` (`SELECTED_STORE_ID` thiếu `Secure`, header `X-Frame-Options` bị lặp đôi `SAMEORIGIN, SAMEORIGIN`).
- **Đánh giá khả năng phát hành (Release readiness):** **FAIL**

---

## 2. Project discovery

### 2.1. Kiến trúc tổng thể

- **Backend:** Monolith Spring Boot `3.3.5` đóng gói `WAR`, Spring MVC + JSP/JSTL + SiteMesh `3.2.2`, Spring Security `6.3` (JWT trong cookie `HttpOnly` + đối chiếu `token_version` trong DB + CSRF Synchronizer Token), Spring Data JPA / Hibernate `6.5.3` (`ddl-auto: validate`), Flyway `10` (`V1`..`V4`).
- **Frontend:** JSP server-side rendered với `3` decorator (`web.jsp`, `admin.jsp`, `auth.jsp`), CSS tĩnh [tailwind.min.css](file:///E:/TechCommerce/src/main/webapp/assets/css/tailwind.min.css) (`29.248 bytes`), Bootstrap `5.3.3`, Google Fonts Material Symbols Outlined và [lucian-components.js](file:///E:/TechCommerce/src/main/webapp/assets/js/lucian-components.js).
- **Database:** `17` bảng nghiệp vụ (`stores`, `users`, `user_addresses`, `password_reset_tokens`, `refresh_tokens`, `email_verification_otps`, `categories`, `brands`, `products`, `branch_inventories`, `vouchers`, `orders`, `order_items`, `return_requests`, `product_questions`, `support_messages`, `wishlist_items`) + `flyway_schema_history`.
- **Roles:** `Guest`, `CUSTOMER`, `STAFF` (ràng buộc theo `store_id`), `ADMIN`.
- **Hạ tầng triển khai:** Docker Compose (`techcommerce-prod-app`, `techcommerce-prod-nginx`, `techcommerce-prod-tunnel` Cloudflare), PostgreSQL 16 trên Supabase Pooler.

### 2.2. Bản đồ toàn bộ route (`49` tuyến)

| Route | Chức năng | Role cần thiết | HTTP Method | Trạng thái kiểm thử |
|---|---|---|---|---|
| `/` | Trang chủ cửa hàng & sản phẩm nổi bật | Public | `GET` | PASS (Prod + Local; lưu ý TTFB prod `1.554ms`) |
| `/health-jsp` | Trang kiểm tra sống JSP | Public | `GET` | PASS |
| `/api/health` | Kiểm tra sức khỏe dịch vụ JSON | Public | `GET` | PASS (Prod `200` + Local `200`) |
| `/api/products/suggest` | Gợi ý tìm kiếm sản phẩm JSON | Public | `GET` | PASS (Prod `2` kết quả + Local) |
| `/stores` | Danh sách chi nhánh đang hoạt động | Public | `GET` | PASS (Prod `261ms` + Local) |
| `/stores/select` | Chọn chi nhánh phục vụ (đặt cookie) | Public | `GET` | FAIL (`BUG-QA-12`: cookie thiếu `Secure` trên HTTPS thật) |
| `/products` | Danh mục, lọc, tìm kiếm, sắp xếp sản phẩm | Public | `GET` | PASS (Prod + Local; lưu ý TTFB prod `1.668ms`) |
| `/products/{slug}` | Chi tiết sản phẩm, tồn kho 3 miền, hỏi đáp | Public | `GET` | PASS (Prod + Local) |
| `/products/detail` | Tuyến chi tiết thiếu slug (trả `404`) | Public | `GET` | PASS |
| `/products/{slug}/questions` | Gửi câu hỏi kỹ thuật về sản phẩm | Public | `POST` | PASS (đã xác nhận thoát XSS `<script>`, `<img>`) |
| `/compare`, `/compare/toggle` | So sánh cấu hình sản phẩm | Public | `GET`, `POST` | PASS |
| `/wishlist`, `/wishlist/toggle` | Danh sách yêu thích | Public | `GET`, `POST` | FAIL (`BUG-QA-14`: `CLS = 0.1577`) |
| `/cart`, `/cart/update`, `/cart/remove`, `/cart/save-later` | Quản lý giỏ hàng & để dành mua sau | Public | `GET`, `POST` | FAIL (`BUG-QA-05`: không xóa `SESSION_VOUCHER` quá điều kiện khi xóa sản phẩm) |
| `/cart/add` | Thêm vào giỏ hoặc mua ngay | Public | `POST` | FAIL (`BUG-QA-10`: báo thành công giả với ID sai/số âm) |
| `/cart/voucher` | Áp dụng hoặc gỡ mã giảm giá | Public | `POST` | PASS |
| `/checkout` | Trang thanh toán và tạo đơn hàng | Authenticated | `GET`, `POST` | FAIL (`BUG-QA-01`, `BUG-QA-03`, `BUG-QA-05`) |
| `/order/success` | Trang biên nhận đơn hàng | Authenticated | `GET` | FAIL (`BUG-QA-03`; đã xác nhận chặn ẩn danh `302` trên Prod) |
| `/payments/vnpay/return` | Callback xác thực chữ ký VNPay `HmacSHA512` | Public (ký số) | `GET` | PASS trên Prod (`400` khi giả chữ ký) & Local; cổng thật `BLOCKED` |
| `/orders`, `/orders/{id}/return` | Lịch sử đơn cá nhân & gửi đổi trả 7 ngày | Authenticated | `GET`, `POST` | PASS |
| `/auth/login`, `/auth/logout` | Đăng nhập, khóa 5 lần sai, đăng xuất thu hồi JWT | Public | `GET`, `POST` | PASS |
| `/auth/register`, `/send-otp`, `/verify-otp` | Đăng ký tài khoản kèm OTP email | Public | `GET`, `POST` | PASS trên MockMvc; SMTP ngoài `BLOCKED` |
| `/auth/forgot-password`, `/auth/reset-password` | Quên mật khẩu & đặt lại mật khẩu | Public | `GET`, `POST` | FAIL (`BUG-QA-13`) |
| `/oauth2/authorization/google` | Đăng nhập Google OAuth2 | Public | `GET` | `BLOCKED` (chưa kiểm thử khóa OAuth2 thật) |
| `/profile`, `/profile/update`, `/profile/change-password` | Hồ sơ cá nhân và đổi mật khẩu | Authenticated | `GET`, `POST` | FAIL (`BUG-QA-08`: tràn `fullName > 150` gây `500`) |
| `/profile/addresses`, `/{id}/default`, `/{id}/delete` | Sổ địa chỉ nhận hàng | Authenticated | `POST` | FAIL (`BUG-QA-10`: báo thành công giả khi ID không tồn tại) |
| `/admin`, `/admin/dashboard`, `/admin/dashboard/export.csv` | Báo cáo doanh thu & xuất CSV | `ADMIN`, `STAFF` | `GET` | FAIL (`BUG-QA-02`, `BUG-QA-04`) |
| `/admin/users`, `/staff`, `/{id}/toggle-status` | Quản trị người dùng và nhân viên | `ADMIN` | `GET`, `POST` | PASS |
| `/admin/stores`, `/{id}/toggle` | Quản trị chi nhánh showroom | `ADMIN` | `GET`, `POST` | FAIL (`BUG-QA-08`, `BUG-QA-09`) |
| `/admin/catalog`, `/products`, `/{id}/toggle`, `/categories`, `/brands` | Quản trị danh mục, thương hiệu, sản phẩm | `ADMIN` | `GET`, `POST` | FAIL (`BUG-QA-07`, `BUG-QA-08`, `BUG-QA-09`) |
| `/admin/inventory`, `/{id}/adjust` | Quản trị tồn kho chi nhánh | `ADMIN`, `STAFF` | `GET`, `POST` | PASS (đã xác nhận chặn tràn số nguyên `delta=2147483647`) |
| `/admin/vouchers`, `/{id}/toggle` | Quản trị mã giảm giá | `ADMIN` | `GET`, `POST` | FAIL (`BUG-QA-08`: `code > 40` gây HTTP `500`) |
| `/admin/orders`, `/{id}/status` | Quản trị và chuyển trạng thái đơn hàng | `ADMIN`, `STAFF` | `GET`, `POST` | FAIL (`BUG-QA-02`, `BUG-QA-06`) |
| `/admin/returns`, `/{id}/decision` | Thẩm định duyệt/hoàn kho/từ chối đổi trả | `ADMIN`, `STAFF` | `GET`, `POST` | FAIL (`BUG-QA-04`, `BUG-QA-06`, `BUG-QA-11`) |
| `/admin/chat`, `/admin/questions`, `/chat/reply`, `/questions/{id}/answer` | Phản hồi hỗ trợ chi nhánh và hỏi đáp | `ADMIN`, `STAFF` | `GET`, `POST` | PASS |
| `/error/400`, `/403`, `/404`, `/500` | Trang hiển thị lỗi HTTP | Public | `GET` | PASS |

---

## 3. Skills usage

Toàn bộ `20/20` QA Skills yêu cầu đều có sẵn trong Antigravity và đã được đọc đầy đủ `SKILL.md`.

| Skill | Installed | SKILL.md Read | Applied | Evidence |
|---|---|---|---|---|
| `test-strategy` | Có | Có | Có | Kết hợp kiểm tra chỉ đọc trên production HTTPS với bộ kiểm thử cô lập sâu trên cổng `8097` và Maven JUnit. |
| `test-planning` | Có | Có | Có | Kế hoạch kiểm thử đa chiều (`42` chức năng, `8` nhóm test case) tại mục 4 và mục 5. |
| `risk-based-testing` | Có | Có | Có | Ưu tiên kiểm tra đồng thời `double-submit /checkout`, thanh toán `COD`/`VNPay`, hoàn trả và bảo mật cookie HTTPS thật. |
| `exploratory-testing` | Có | Có | Có | Thực thi thêm `10` kịch bản mới vòng 2 (`V2-PROBE-01`..`V2-PROBE-10`), phát hiện `BUG-QA-01`, `BUG-QA-05`, slug tiếng Việt hỏng và tràn `VARCHAR` voucher. |
| `unit-testing` | Có | Có | Có | Chạy và xác minh `63/63` bài test Maven trên commit `b404c70`. |
| `api-testing` | Có | Có | Có | Kiểm tra HTTP semantics, CSRF, phương thức cấm, phản hồi JSON trên cả production và local. |
| `database-testing` | Có | Có | Có | Kiểm tra toàn vẹn `17` bảng, tràn độ dài cột `VARCHAR(32/40/64/150)` và hiệu ứng đua luồng tạo trùng đơn hàng trong bảng `orders`. |
| `contract-testing` | Có | Có | Có | Xác minh cấu trúc JSON `/api/health`, `/api/products/suggest` và lỗi JSON; ghi nhận chưa có hợp đồng OpenAPI/Pact. |
| `agentic-browser-testing` | Có | Có | Có | Chạy kiểm chứng hành trình trên Chrome `158` trên cả `https://techcommerce.store` và bản cục bộ. |
| `cross-browser-testing` | Có | Có | Có | Chạy trực tiếp trên Google Chrome `158.0.8127.108` và Microsoft Edge `158.0.4370.61` (cả Prod và Local); ghi `BLOCKED` cho Firefox/Safari. |
| `accessibility-testing` | Có | Có | Có | Quét WCAG 2.2 AA trên `22` trang Light + `6` trang Dark và kiểm thử bàn phím `Escape`/`Tab`. |
| `ai-system-testing` | Có | Có | Không áp dụng | Đã đọc `SKILL.md`; website không tích hợp tính năng AI/LLM trong sản phẩm. |
| `ai-test-generation` | Có | Có | Có | Sinh kịch bản biên nâng cao: tràn `Integer.MAX_VALUE` cho tồn kho, chuỗi > 40 ký tự cho voucher, tên tiếng Việt có dấu cho slug, double-submit đồng thời. |
| `bug-reproduction` | Có | Có | Có | Tái hiện xác định từng lỗi với mã đơn cụ thể (`TC-20261207-C11BBC7E` & `TC-20261207-5606B97A`), header thật từ `techcommerce.store` và ảnh chụp màn hình. |
| `ai-bug-triage` | Có | Có | Có | Xếp hạng lại mức nghiêm trọng: nâng `BUG-QA-01` (double-submit tạo trùng đơn) lên `Critical / P0`. |
| `test-reliability` | Có | Có | Có | Loại bỏ các dương tính giả do selector hoặc flash tái dùng (`V2-PROBE-04`, `V2-E2E-01/02`), chỉ báo cáo `15` lỗi xác minh chắc chắn 100%. |
| `ai-qa-review` | Có | Có | Có | Đối chiếu khoảng trống giữa bộ test tự động hiện có (`63/63` xanh) và lỗi thực tế vẫn thoát qua (`double-submit`, `stale voucher`, `COD unpaid`). |
| `coverage-analysis` | Có | Có | Có | Báo cáo tách biệt độ phủ chức năng (`92,9%`), tuyến (`98,0%`), vai trò (`100%`), trình duyệt (`50%`) và JaCoCo (`79,8%` dòng / `57,2%` nhánh). |
| `ci-cd-integration` | Có | Có | Có | Xác nhận run `#47692643171` deploy thành công đồng thời kiểm toán điểm yếu cấu hình trong `ci.yml`, `cd.yml`, `pom.xml`, `default.conf`. |
| `release-readiness` | Có | Có | Có | Đưa ra phán quyết `FAIL` dựa trên `1` lỗi `Critical` và `4` lỗi `High` đã tái hiện rõ ràng. |

---

## 4. Feature inventory

| ID | Module | Chức năng | Route | Role | Mức độ quan trọng | Đã kiểm thử |
|---|---|---|---|---|---|---|
| `F-01` | Storefront | Trang chủ & sản phẩm nổi bật | `/` | Public | High | Có (FAIL: `BUG-QA-15` TTFB prod `1.554ms`) |
| `F-02` | Storefront | Gợi ý tìm kiếm trực tiếp | `/api/products/suggest` | Public | High | Có (PASS) |
| `F-03` | Storefront | Danh sách, lọc, tìm kiếm, sắp xếp sản phẩm | `/products` | Public | High | Có (FAIL: `BUG-QA-15` TTFB prod `1.668ms`) |
| `F-04` | Storefront | Chi tiết sản phẩm & tồn kho chi nhánh | `/products/{slug}` | Public | High | Có (PASS) |
| `F-05` | Storefront | Gửi câu hỏi kỹ thuật sản phẩm | `/products/{slug}/questions` | Public | Medium | Có (PASS) |
| `F-06` | Storefront | Danh sách chi nhánh & chọn chi nhánh | `/stores`, `/stores/select` | Public | High | Có (FAIL: `BUG-QA-12` cookie thiếu `Secure`) |
| `F-07` | Storefront | So sánh cấu hình sản phẩm | `/compare`, `/compare/toggle` | Public | Medium | Có (PASS) |
| `F-08` | Storefront | Danh sách yêu thích | `/wishlist`, `/wishlist/toggle` | Public | Medium | Có (FAIL: `BUG-QA-14` `CLS = 0.1577`) |
| `F-09` | Cart & Checkout | Xem giỏ, cập nhật, xóa, mua sau | `/cart`, `/cart/update`, `/remove`, `/save-later` | Public | Critical | Có (FAIL: `BUG-QA-05` không xóa voucher lỗi thời) |
| `F-10` | Cart & Checkout | Thêm sản phẩm vào giỏ / Mua ngay | `/cart/add` | Public | Critical | Có (FAIL: `BUG-QA-10` báo thành công giả) |
| `F-11` | Cart & Checkout | Áp dụng / gỡ mã giảm giá | `/cart/voucher` | Public | High | Có (PASS) |
| `F-12` | Cart & Checkout | Đặt hàng COD & chống gửi trùng | `/checkout` | Authenticated | Critical | Có (FAIL: `BUG-QA-01`, `BUG-QA-05`) |
| `F-13` | Cart & Checkout | Đặt hàng & khởi tạo thanh toán VNPay | `/checkout`, `/order/success` | Authenticated | Critical | Có (FAIL: `BUG-QA-03`) |
| `F-14` | Cart & Checkout | Xác thực callback chữ ký VNPay `HmacSHA512` | `/payments/vnpay/return` | Public (ký số) | Critical | Có (PASS xác thực chữ ký; cổng thật `BLOCKED`) |
| `F-15` | Customer Orders | Lịch sử đơn hàng cá nhân | `/orders` | Authenticated | High | Có (PASS) |
| `F-16` | Customer Orders | Yêu cầu đổi trả 7 ngày | `/orders/{id}/return` | Authenticated | High | Có (PASS) |
| `F-17` | Authentication | Đăng nhập nội bộ & khóa brute-force 5 lần | `/auth/login` | Public | Critical | Có (PASS) |
| `F-18` | Authentication | Đăng ký tài khoản kèm OTP email | `/auth/register/**` | Public | Critical | Có (PASS MockMvc; SMTP thật `BLOCKED`) |
| `F-19` | Authentication | Đăng xuất & thu hồi JWT tức thì | `/auth/logout` | Public | Critical | Có (PASS) |
| `F-20` | Authentication | Quên mật khẩu & đặt lại mật khẩu | `/auth/forgot-password`, `/reset-password` | Public | High | Có (FAIL: `BUG-QA-13`) |
| `F-21` | Authentication | Đăng nhập Google OAuth2 | `/oauth2/authorization/google` | Public | High | `BLOCKED` |
| `F-22` | User Profile | Xem và cập nhật hồ sơ cá nhân | `/profile`, `/profile/update` | Authenticated | Medium | Có (FAIL: `BUG-QA-08`) |
| `F-23` | User Profile | Đổi mật khẩu & xoay vòng cookie | `/profile/change-password` | Authenticated | High | Có (PASS) |
| `F-24` | User Profile | Sổ địa chỉ nhận hàng | `/profile/addresses/**` | Authenticated | Medium | Có (FAIL: `BUG-QA-10`) |
| `F-25` | Admin Dashboard | Thống kê doanh thu & vận hành | `/admin/dashboard` | `ADMIN`, `STAFF` | High | Có (FAIL: `BUG-QA-02`, `BUG-QA-04`) |
| `F-26` | Admin Dashboard | Xuất báo cáo CSV theo chi nhánh | `/admin/dashboard/export.csv` | `ADMIN`, `STAFF` | Medium | Có (PASS) |
| `F-27` | Admin Users | Quản lý tài khoản, tạo `STAFF`, khóa/mở | `/admin/users/**` | `ADMIN` | High | Có (PASS) |
| `F-28` | Admin Stores | Quản lý chi nhánh showroom | `/admin/stores/**` | `ADMIN` | Medium | Có (FAIL: `BUG-QA-08`, `BUG-QA-09`) |
| `F-29` | Admin Catalog | Quản lý sản phẩm | `/admin/catalog/products/**` | `ADMIN` | High | Có (FAIL: `BUG-QA-07`, `BUG-QA-08`, `BUG-QA-09`) |
| `F-30` | Admin Catalog | Tạo danh mục và thương hiệu | `/admin/catalog/categories`, `/brands` | `ADMIN` | Medium | Có (FAIL: `BUG-QA-09`) |
| `F-31` | Admin Inventory | Xem và điều chỉnh tồn kho chi nhánh | `/admin/inventory/**` | `ADMIN`, `STAFF` | High | Có (PASS) |
| `F-32` | Admin Vouchers | Phát hành & bật/tắt mã giảm giá | `/admin/vouchers/**` | `ADMIN` | High | Có (FAIL: `BUG-QA-08`) |
| `F-33` | Admin Orders | Xem chi tiết & chuyển trạng thái đơn hàng | `/admin/orders/**` | `ADMIN`, `STAFF` | Critical | Có (FAIL: `BUG-QA-02`, `BUG-QA-06`) |
| `F-34` | Admin Returns | Thẩm định duyệt/hoàn kho/từ chối đổi trả | `/admin/returns/**` | `ADMIN`, `STAFF` | Critical | Có (FAIL: `BUG-QA-04`, `BUG-QA-06`, `BUG-QA-11`) |
| `F-35` | Admin Support | Phản hồi hội thoại chi nhánh | `/admin/chat`, `/chat/reply` | `ADMIN`, `STAFF` | Medium | Có (PASS) |
| `F-36` | Admin Support | Trả lời câu hỏi kỹ thuật sản phẩm | `/admin/questions`, `/{id}/answer` | `ADMIN`, `STAFF` | Medium | Có (PASS) |
| `F-37` | Platform & UX | Chuyển đổi giao diện Sáng / Tối | Toàn hệ thống | Public | Low | Có (FAIL: `BUG-QA-11`) |
| `F-38` | Platform & UX | Hộp thoại hỗ trợ nhanh `.u450` | Toàn hệ thống | Public | Medium | Có (PASS) |
| `F-39` | Platform & UX | Các trang lỗi HTTP `400/403/404/500` | `/error/**` | Public | Medium | Có (PASS) |
| `F-40` | Platform & API | Healthcheck `/api/health` và `/health-jsp` | `/api/health`, `/health-jsp` | Public | Medium | Có (PASS) |
| `F-41` | Integrations | Upload ảnh Cloudinary | Chưa có route | `ADMIN` | Low | `BLOCKED` |
| `F-42` | Integrations | Chat thời gian thực WebSocket `/ws` | `/ws` | Authenticated | Low | `BLOCKED` |

---

## 5. Test plan

Áp dụng mô hình đánh giá rủi ro `Impact x Probability` (5x5) cho bản đã triển khai `b404c70`:

1. **Vùng CRITICAL (điểm `15-25`):** Gửi trùng đồng thời `POST /checkout` (idempotency), thanh toán `VNPay`, xác nhận thu tiền `COD` và doanh thu, đồng bộ đơn cha sau đổi trả, xác thực/RBAC và tồn kho nguyên tử.
2. **Vùng HIGH (điểm `10-14`):** Trạng thái phiên voucher khi thay đổi giỏ hàng, kiểm tra đầu vào quản trị (URL ảnh, độ dài cột DB, slug tiếng Việt), header/cookie thực tế qua Nginx + Cloudflare HTTPS và độ tương phản WCAG 2.2 AA.
3. **Vùng MEDIUM / LOW (điểm `1-9`):** Tìm kiếm/lọc/sắp xếp, Q&A thoát XSS, giao diện 8 khung nhìn, hiệu năng TTFB/CLS trên production và kiểm toán quy trình CI/CD.

---

## 6. Test execution summary

| Nhóm kiểm thử | Môi trường | Tổng số | PASS | FAIL / BUG | BLOCKED | Ghi chú |
|---|---|---:|---:|---:|---:|---|
| Bộ test tự động Maven (`20` lớp) | H2 Test Profile (`b404c70`) | 63 | 63 | 0 | 0 | CI `#47692643171` cũng vượt qua trên cả H2 và PostgreSQL 16 |
| Kiểm tra chỉ đọc Live Production HTTP | `https://techcommerce.store` | 4 | 3 | 1 | 0 | Xác nhận trực tiếp `SELECTED_STORE_ID` thiếu `Secure` và lặp `X-Frame-Options` |
| Live Production Web Vitals (Chrome `158`) | `https://techcommerce.store` | 3 | 1 | 2 | 0 | `/` (`1.554ms`) và `/products` (`1.668ms`) TTFB cao (`BUG-QA-15`); `0` lỗi Console, `0` ảnh vỡ |
| Live Production Cross-Browser (Edge `158`) | `https://techcommerce.store` | 6 | 6 | 0 | 0 | `320x568`, `1024x768`, `1440x900` trên `/` và `/products`: `0` tràn ngang, `0` ảnh vỡ |
| Kiểm thử API, Headers, CSRF & RBAC (`4` role) | Local cô lập (`8096`/`8097`) | 25 | 25 | 0 | 0 | Toàn bộ `18/18` tuyến RBAC và `7/7` nhóm HTTP/CSRF đạt chuẩn |
| Kịch bản thăm dò Exploratory (vòng 1 + vòng 2) | Local cô lập (`8096`/`8097`) | 22 | 7 | 15 | 0 | Phát hiện tổng cộng `15` lỗi thực tế đã xác nhận |
| Responsive Matrix (`8` khung nhìn x `6` trang) | Chrome `158` | 48 | 48 | 0 | 0 | `0/48` tràn ngang trên cả `320x568`..`1920x1080` |
| Trình duyệt ngoài môi trường (`Firefox`, `Safari`) | Windows Host | 2 | 0 | 0 | 2 | `BLOCKED: Browser not available` |

---

## 7. Functional testing

1. **Double-submit `/checkout` (`V2-PROBE-07`):** Hai yêu cầu `POST /checkout` gửi đồng thời trên cùng `JSESSIONID` đã tạo ra `2` đơn hàng trùng lặp (`TC-20261207-C11BBC7E` và `TC-20261207-5606B97A`) từ cùng `1` sản phẩm trong giỏ (`BUG-QA-01`).
2. **Stale session voucher (`V2-PROBE-05`):** Sau khi xóa bớt sản phẩm làm giỏ giảm xuống dưới `minOrderAmount` (`15.000.000₫`), `SESSION_VOUCHER` vẫn tồn tại trong phiên và chặn khách đặt hàng trên `/checkout` (`BUG-QA-05`).
3. **COD & VNPay & Returns (`PROBE-01`, `PROBE-02`, `PROBE-03`):** Đơn `COD` hoàn tất bị kẹt `UNPAID` không tính doanh thu (`BUG-QA-02`), đơn `VNPAY` không mở cổng thanh toán (`BUG-QA-03`) và duyệt/từ chối đổi trả không đồng bộ trạng thái đơn cha (`BUG-QA-04`).
4. **Inventory overflow, Store toggle, Q&A XSS & Search (`V2-PROBE-01`, `06`, `08`, `09`, `10`):** Điều chỉnh tồn kho với `delta=2147483647` không gây lỗi `500` và bị chặn đúng; đặt hàng vượt tồn kho chi nhánh bị chặn; tắt chi nhánh `DN-01` ẩn ngay khỏi `/stores`; Q&A thoát XSS đầy đủ (`&lt;script&gt;...`); lọc/sắp xếp và tìm kiếm rỗng hoạt động ổn định.

---

## 8. API testing

- `GET https://techcommerce.store/api/health` trả `200 {"status":"UP"}`; `GET https://techcommerce.store/api/products/suggest?q=MacBook` trả mảng JSON `2` phần tử đúng schema (`name`, `meta`, `url`).
- Callback giả mạo `GET https://techcommerce.store/payments/vnpay/return?vnp_TxnRef=TC-20261205-012&vnp_ResponseCode=00&vnp_SecureHash=BAD` bị chặn sạch bằng HTTP `400` trên chính môi trường production.
- `GET /api/does-not-exist` trả `404` JSON, `POST /api/private-probe` ẩn danh trả `401` JSON, `PUT /api/health` trả `403`, `DELETE /cart` và `PATCH /profile` trả `405`.
- Lỗi HTTP semantics xác nhận: `GET /admin/orders?selectedId=999999`, `GET /admin/returns?selectedId=999999` và các biểu mẫu tràn cột DB trả HTTP `500` thay vì `404` / `400` (`BUG-QA-06`, `BUG-QA-08`).

---

## 9. Database testing

- Trên cả Supabase PostgreSQL 16 (production) và H2 test, toàn bộ `17` bảng nghiệp vụ + `4` migration Flyway (`V1..V4`) đều có dữ liệu đầy đủ và qua kiểm tra lược đồ Hibernate `ddl-auto: validate`.
- Kiểm thử đa luồng `CommerceConcurrencyTest` xác nhận trừ kho nguyên tử (`decrementStockIfAvailable`) và giới hạn voucher (`incrementUsageIfAvailable`) hoạt động đúng cho nhiều phiên khác nhau, nhưng **cùng một phiên gửi lặp `/checkout` đồng thời** vẫn tạo `2` bản ghi `orders` và trừ kho `2` lần (`BUG-QA-01`).
- Bốn endpoint không kiểm tra giới hạn độ dài cột (`users.full_name` 150, `stores.code` 32, `products.sku` 64, `vouchers.code` 40) gây lỗi tràn cột DB trả HTTP `500` (`BUG-QA-08`).

---

## 10. Security testing

### 10.1. Ma trận RBAC (xác minh trên local + đối chiếu production)

| Tuyến đường | Guest | Customer | Staff HN | Admin | Kết quả |
|---|---:|---:|---:|---:|---|
| `/`, `/products`, `/stores`, `/cart` | `200` | `200` | `200` | `200` | PASS |
| `/profile`, `/checkout`, `/orders` | `302` | `200` | `200` | `200` | PASS |
| `/order/success` (thiếu mã) | `302` (Prod & Local) | `404` | `404` | `404` | PASS |
| `/admin/dashboard`, `/inventory`, `/orders`, `/returns`, `/chat` | `302` | `403` | `200` | `200` | PASS |
| `/admin/users`, `/stores`, `/catalog`, `/vouchers` | `302` | `403` | `403` | `200` | PASS |
| `/WEB-INF/jsp/health.jsp` | `404` / `403` | `404` / `403` | `404` / `403` | `404` / `403` | PASS |

### 10.2. Kiểm chứng bảo mật trực tiếp trên HTTPS production & local

- **Header trên `https://techcommerce.store/`:** Có `Content-Security-Policy`, `Strict-Transport-Security: max-age=31536000 ; includeSubDomains`, `X-Content-Type-Options: nosniff`, `Permissions-Policy`. Tuy nhiên `X-Frame-Options` bị phát trùng hai lần (`SAMEORIGIN, SAMEORIGIN`) do cả Nginx và Spring Security cùng chèn (`BUG-QA-12`).
- **Cookie trên `https://techcommerce.store/stores/select?code=HN-01`:** `Set-Cookie: SELECTED_STORE_ID=1; Max-Age=7776000; ... Path=/; SameSite=Lax` **thiếu cờ `Secure`** dù đang chạy trên HTTPS production (`BUG-QA-12`).
- **XSS / URI Injection:** Câu hỏi sản phẩm (`<script>alert(1)</script>`, `<img src=x onerror=alert(2)>`) đã được thoát HTML đúng cách; riêng `imageUrl` trong `POST /admin/catalog/products` vẫn cho phép lưu `javascript:alert(1)` (`BUG-QA-07`).
- **CSRF, Brute-force & Open Redirect:** Đều được bảo vệ tốt (`403` khi thiếu CSRF, `423` khóa tài khoản sau 5 lần sai, không chuyển hướng ra tên miền ngoài).

---

## 11. UI/UX testing

- Trên chính `https://techcommerce.store`, Chrome `158` và Edge `158` tải sạch các trang công khai (`/`, `/products`, `/stores`) với `0` lỗi Console, `0` ngoại lệ JS, `0` ảnh vỡ và `0` request tới `cdn.tailwindcss.com`.
- Các lỗi trải nghiệm còn tồn tại: thông báo xanh báo thành công giả trên địa chỉ/giỏ hàng (`BUG-QA-10`), trang đặt lại mật khẩu không kiểm tra token trên `GET` (`BUG-QA-13`), voucher cũ trong phiên làm khách mắc kẹt trên `/checkout` (`BUG-QA-05`) và độ tương phản màu nút chưa đạt WCAG AA (`BUG-QA-11`).

---

## 12. Responsive testing

- **Local (`8` khung nhìn x `6` trang = `48` tổ hợp trên Chrome `158`):** `320x568`, `375x812`, `430x932`, `768x1024`, `1024x768`, `1366x768`, `1440x900`, `1920x1080` đều đạt **`0/48` tràn ngang** (`overflowPx = 0`).
- **Live Production `https://techcommerce.store` (`320x568`, `1024x768`, `1440x900` trên Edge `158` và `1440x900` trên Chrome `158`):** `0` tràn ngang, `0` ảnh vỡ, bố cục `flex` ổn định.

---

## 13. Accessibility testing

- **Đạt chuẩn:** `lang="vi"`, `0` ô nhập thiếu nhãn, `0` nút thiếu tên, `0` mục tiêu chạm `< 24x24px`, `0` nhảy cấp tiêu đề, `0` ảnh thiếu `alt`, hộp thoại `.u450` đóng đúng bằng `Escape` và trả tiêu điểm về nút mở.
- **Vi phạm xác nhận (`BUG-QA-11`):** Tỷ lệ tương phản màu dưới ngưỡng `4.5:1` của WCAG 2.2 AA (`1.4.3`) trên nút `"Duyệt đổi trả / Hoàn kho"` (`2.49:1`), nút CTA xanh dương `#3B82F6` (`3.68:1`), skip-link Dark Mode `#60A5FA` (`2.54:1`) và nút `.u450-open` thiếu đường viền focus lập trình (`outlineStyle: "none"`).

---

## 14. Performance testing

### 14.1. Số liệu thực tế trên production `https://techcommerce.store` (Chrome `158`, `1440x900`)

| URL Production | TTFB (ms) | FCP (ms) | LCP (ms) | CLS | Tổng dung lượng tải | Lỗi Console / Ảnh vỡ |
|---|---:|---:|---:|---:|---:|---|
| `https://techcommerce.store/` | **`1.554`** | `2.072` | `2.072` | `0.0074` | `99,7 KB` (cache phần tĩnh) | `0` / `0` |
| `https://techcommerce.store/products` | **`1.668`** | `1.808` | `1.808` | `0.0000` | **`4,45 MB`** | `0` / `0` |
| `https://techcommerce.store/stores` | `261` | `376` | `376` | `0.0000` | **`4,33 MB`** | `0` / `0` |

### 14.2. Số liệu trên môi trường local (`127.0.0.1:8096`)

- TTFB cục bộ `6 - 14ms` (trừ lần biên dịch JSP đầu tiên `122ms`), nhưng `/wishlist` ghi nhận `CLS = 0.1577` (`> 0.10`, `BUG-QA-14`) và mỗi trang tải `~4,33 - 4,49 MB` (Material Symbols Outlined không subset + ảnh ngoài nguyên khổ).
- Chênh lệch TTFB production giữa `/stores` (`261ms`) với `/` (`1.554ms`) và `/products` (`1.668ms`) cho thấy số vòng truy vấn JPA tới Supabase ở hai trang sản phẩm quá lớn (`BUG-QA-15`).

---

## 15. Cross-browser testing

| Trình duyệt | Phiên bản | Phạm vi kiểm thử | Kết quả | Ghi chú |
|---|---|---|---|---|
| Google Chrome | `158.0.8127.108` | Production (`/` , `/products`, `/stores`) + Local (`22` trang, `8` khung nhìn, Dark Mode) | Đã chạy | `0` lỗi JS/Console trên cả Prod và Local; phát hiện `BUG-QA-07`, `BUG-QA-11`, `BUG-QA-14`, `BUG-QA-15` |
| Microsoft Edge | `158.0.4370.61` | Production (`6` mẫu `320x568`/`1024x768`/`1440x900`) + Local (`12` mẫu) | Đã chạy (`6/6` Prod sạch) | `0` lỗi Console, `0` tràn ngang, `0` ảnh vỡ trên `https://techcommerce.store` |
| Mozilla Firefox | Không cài đặt | Không có | `BLOCKED: Browser not available` | Cần bổ sung trên CI Playwright |
| Apple Safari | Không hỗ trợ Windows | Không có | `BLOCKED: Browser not available` | Cần bổ sung WebKit trên CI Playwright |

---

## 16. Bug report

Tổng hợp toàn bộ **`15` lỗi đã xác nhận có bằng chứng** trên bản đã triển khai `b404c70`.

### BUG-QA-01: Lỗi đua luồng khi gửi lặp `POST /checkout` cùng phiên tạo trùng `2` đơn hàng và trừ kho `2` lần từ cùng một giỏ hàng

- **Module:** Checkout & Concurrency
- **Feature:** `F-12`, `F-13`
- **Route:** `POST /checkout`
- **Severity:** Critical
- **Priority:** P0
- **Environment:** Spring Boot `3.3.5`, H2 `2.2.224` (`MODE=PostgreSQL`), cổng `8097`
- **Browser:** HTTP Client (2 yêu cầu đồng thời dùng chung `JSESSIONID` + `_csrf`)
- **User Role:** `CUSTOMER`
- **Preconditions:** Khách hàng đăng nhập và có `1` sản phẩm (`Samsung T7 Shield 1TB`, ID `12`) trong giỏ hàng.
- **Steps to Reproduce:**
  1. Gửi đồng thời `2` yêu cầu `POST /checkout` (`Promise.all`) sử dụng cùng cookie `JSESSIONID`, `ACCESS_TOKEN` và `_csrf` hợp lệ.
  2. Kiểm tra phản hồi `Location` của cả `2` yêu cầu.
- **Expected Result:** Chỉ có đúng `1` đơn hàng được tạo; yêu cầu trùng thứ hai bị chặn hoặc trả về cùng đơn hàng ban đầu (idempotent), không trừ kho lần hai.
- **Actual Result:** Cả `2` yêu cầu đều trả `302` tạo ra `2` đơn hàng riêng biệt: `TC-20261207-C11BBC7E` và `TC-20261207-5606B97A` (`ordersCreated: 2`), trừ kho `2` lần từ cùng `1` mặt hàng trong giỏ.
- **Reproducibility:** 100% (`V2-PROBE-07`).
- **Evidence:** `scratch/full-website-qa-audit-v2/v2-qa-results.json` (`ordersCreated: 2`, `loc1: .../order/success?orderCode=TC-20261207-C11BBC7E`, `loc2: .../order/success?orderCode=TC-20261207-5606B97A`).
- **Impact:** Khách hàng bấm đúp nút "Đặt hàng" hoặc mạng lag gửi lặp request sẽ bị tạo trùng đơn hàng, trừ sai tồn kho và nguy cơ thanh toán trùng.
- **Suspected Root Cause:** [CommerceService.placeOrder](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java#L435-L556) đọc `SESSION_CART` ở đầu giao dịch và chỉ xóa giỏ ở dòng cuối (`session.setAttribute(SESSION_CART, new LinkedHashMap<>())`) mà không khóa theo session/user và không dùng `idempotencyKey` (token một lần cho form checkout).
- **Suggested Fix:** Sinh `checkoutToken` một lần lưu trong `HttpSession` (hoặc khóa đồng bộ theo `WebUtils.getSessionMutex(session)` kết hợp tiêu thụ nguyên tử `SESSION_CART` / cột `idempotency_key UNIQUE` trên bảng `orders`).
- **Regression Test:** Viết test đa luồng gửi đồng thời `2` request `POST /checkout` dùng chung `MockHttpSession`, khẳng định `orderRepository.count()` chỉ tăng đúng `1`.

---

### BUG-QA-02: Đơn hàng `COD` sau khi giao hoàn tất (`COMPLETED`) bị kẹt mãi ở trạng thái `UNPAID` và không được tính vào doanh thu

- **Module:** Admin Orders & Dashboard Revenue
- **Feature:** `F-12`, `F-25`, `F-33`
- **Route:** `/admin/orders`, `POST /admin/orders/{id}/status`, `/admin/dashboard`
- **Severity:** High
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client + Google Chrome `158`
- **User Role:** `CUSTOMER` -> `ADMIN` / `STAFF`
- **Preconditions:** Khách đặt đơn `COD` `2.290.000₫` (`TC-20261207-F679292F`).
- **Steps to Reproduce:**
  1. Chuyển đơn `COD` qua `PREPARING` -> `SHIPPING` -> `COMPLETED` tại `/admin/orders`.
  2. Kiểm tra `/admin/dashboard` và `/admin/dashboard/export.csv`.
- **Expected Result:** Có tùy chọn xác nhận đã thu tiền mặt `COD` khi hoàn tất để chuyển `paymentStatus = PAID` và cộng doanh thu.
- **Actual Result:** Không có tùy chọn xác nhận thu tiền `COD`; đơn ở trạng thái `"COD","UNPAID","COMPLETED",2290000` và doanh thu giữ nguyên `108.660.000₫`.
- **Reproducibility:** 100% (`repro1_codStuckUnpaid`).
- **Evidence:** `repro-confirmed.json` (`revBefore: "108.660.000₫"`, `revAfter: "108.660.000₫"`).
- **Impact:** Mọi đơn `COD` giao xong đều bị loại khỏi báo cáo doanh thu.
- **Suspected Root Cause:** `AdminUiController.updateOrderStatus` và `CommerceService.updateOrderStatus` thiếu cờ `confirmCodPaid` tường minh cho đơn `COD`.
- **Suggested Fix:** Thêm checkbox xác nhận thu tiền `COD` trên form cập nhật đơn (chỉ cho phép với `paymentMethod == COD` khi chuyển sang `COMPLETED`).
- **Regression Test:** Xác nhận đơn `COD` hoàn tất kèm `confirmCodPaid=true` chuyển `PAID` và cộng doanh thu, còn đơn `VNPAY` vẫn bị từ chối.

---

### BUG-QA-03: Luồng thanh toán `VNPAY` tại `/checkout` không điều hướng sang cổng thanh toán và không hiển thị nút thanh toán lại

- **Module:** Checkout & VNPay Payment Flow
- **Feature:** `F-13`
- **Route:** `POST /checkout`, `GET /order/success`
- **Severity:** High
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client + Google Chrome `158`
- **User Role:** `CUSTOMER`
- **Preconditions:** Khách có sản phẩm trong giỏ và chọn `VNPAY`.
- **Steps to Reproduce:**
  1. Gửi `POST /checkout` với `paymentMethod=VNPAY`.
  2. Kiểm tra chuyển hướng và nội dung trang `/order/success?orderCode=...`.
- **Expected Result:** Tạo URL thanh toán VNPay có chữ ký `HmacSHA512` hoặc hiển thị trạng thái "Chờ thanh toán" kèm nút "Thanh toán ngay qua VNPay".
- **Actual Result:** Chuyển thẳng về `/order/success?orderCode=TC-20261207-ABF54A3C` (`redirectsToVnpay=false`, `hasPayNowBtn=false`, `showsUnpaid=false`).
- **Reproducibility:** 100% (`PROBE-02`).
- **Evidence:** `full-website-qa-results.json` (`PROBE-02`).
- **Impact:** Khách hàng không thể hoàn tất thanh toán trực tuyến VNPay trên website.
- **Suspected Root Cause:** `StorefrontUiController.submitCheckout` chưa nối hàm tạo URL ký số tới `app.vnpay.pay-url`.
- **Suggested Fix:** Tạo URL VNPay ký số qua `VnpaySignatureVerifier` và thêm nút thanh toán lại cho đơn `VNPAY` `UNPAID` trên `/order/success` và `/orders`.
- **Regression Test:** Khẳng định `POST /checkout` với `VNPAY` trả URL ký số chứa `vnp_TxnRef`, `vnp_Amount`, `vnp_SecureHash`.

---

### BUG-QA-04: Duyệt hoặc từ chối đổi trả không đồng bộ trạng thái đơn cha và vẫn tính doanh thu đơn đã hoàn tiền

- **Module:** Admin Returns & Dashboard Revenue
- **Feature:** `F-25`, `F-34`
- **Route:** `POST /admin/returns/{id}/decision`, `/admin/orders`, `/admin/dashboard`
- **Severity:** High
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client
- **User Role:** `ADMIN`, `STAFF`
- **Preconditions:** Có phiếu đổi trả `PENDING` gắn với đơn hàng `RETURN_REQUESTED`.
- **Steps to Reproduce:**
  1. Gửi `POST /admin/returns/4/decision` với `decision=REJECTED` cho đơn `TC-20261207-31E524C6`.
  2. Kiểm tra trạng thái đơn `TC-20261207-31E524C6` và đơn đã `RESTOCKED` `TC-20261129-004` (`27.990.000₫`) trong CSV và doanh thu.
- **Expected Result:** `REJECTED` trả đơn cha về `COMPLETED`; `APPROVED`/`RESTOCKED` chuyển đơn cha sang `RETURNED` + `REFUNDED` và trừ khỏi doanh thu.
- **Actual Result:** Đơn bị từ chối kẹt mãi ở `RETURN_REQUESTED`; đơn `TC-20261129-004` dù đã `RESTOCKED` vẫn là `"PAID","COMPLETED"` và cộng `27.990.000₫` vào doanh thu.
- **Reproducibility:** 100% (`repro2_returnRejectBricksOrder`, `repro3_restockedOrderStillPaidInRevenue`).
- **Evidence:** `repro-confirmed.json`.
- **Impact:** Sai lệch doanh thu và treo vĩnh viễn trạng thái đơn cha.
- **Suspected Root Cause:** `CommerceService.decideReturn` không cập nhật bảng `orders`.
- **Suggested Fix:** Cập nhật đồng bộ `ShopOrder.status` và `ShopOrder.paymentStatus` trong cùng transaction `decideReturn`.
- **Regression Test:** Kiểm tra trạng thái đơn cha và doanh thu sau cả `REJECTED` lẫn `APPROVED`/`RESTOCKED`.

---

### BUG-QA-05: Mã giảm giá tồn đọng ẩn trong session (`SESSION_VOUCHER`) chặn khách hàng đặt hàng trên `/checkout` sau khi xóa bớt sản phẩm

- **Module:** Cart & Checkout Voucher State
- **Feature:** `F-09`, `F-12`
- **Route:** `POST /cart/remove`, `POST /cart/update`, `POST /checkout`
- **Severity:** High
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8097`
- **Browser:** HTTP Client
- **User Role:** `CUSTOMER`
- **Preconditions:** Khách thêm `MacBook Pro 14 M4` (`34,99M`), áp mã `TECH500K` (tối thiểu `15M`), thêm chuột `MX Master 3S` (`2,29M`).
- **Steps to Reproduce:**
  1. Xóa `MacBook Pro 14 M4` khỏi giỏ (`POST /cart/remove`) để tổng giỏ còn `2.290.000₫` (`< 15.000.000₫`).
  2. Sang `/checkout` và bấm đặt hàng (`POST /checkout`).
- **Expected Result:** Khi tổng giỏ giảm xuống dưới ngưỡng tối thiểu, hệ thống tự động gỡ `SESSION_VOUCHER` (hoặc bỏ qua mã không đủ điều kiện khi đặt hàng) để khách thanh toán bình thường cho sản phẩm còn lại.
- **Actual Result:** `SESSION_VOUCHER="TECH500K"` vẫn nằm trong session; khi gửi `POST /checkout`, hệ thống ném lỗi `"chưa đủ giá trị đơn tối thiểu"` và đá khách về lại `/checkout` (`blockedByStaleSessionVoucher: true`) dù trên `/checkout` không còn nút gỡ voucher.
- **Reproducibility:** 100% (`V2-PROBE-05`).
- **Evidence:** `v2-qa-results.json` (`stillDiscounting: true`, `blockedByStaleSessionVoucher: true`, `finalUrl: http://127.0.0.1:8097/checkout`).
- **Impact:** Khách hàng sửa lại giỏ hàng sau khi thử mã giảm giá bị mắc kẹt không thể đặt mua đơn hàng.
- **Suspected Root Cause:** `CommerceService.removeFromCart`, `updateCartQty` và `saveCartItemForLater` không kiểm tra/gỡ `SESSION_VOUCHER`, trong khi `placeOrder` đọc thẳng `getAppliedVoucherCode(session)` và ném ngoại lệ nếu `calculateDiscount(subtotal) <= 0`.
- **Suggested Fix:** Tự động gỡ `SESSION_VOUCHER` khi giỏ thay đổi làm voucher không còn hợp lệ, đồng thời trong `placeOrder` chỉ báo lỗi cứng khi người dùng chủ động gửi tham số `voucherCodeInput` còn mã cũ tự động từ session thì bỏ qua sạch nếu không đủ điều kiện.
- **Regression Test:** Áp `TECH500K`, xóa sản phẩm lớn khiến tổng < `15M`, sau đó gửi `POST /checkout` khẳng định tạo đơn thành công với `discount = 0`.

---

### BUG-QA-06: Truy cập `/admin/orders?selectedId=999999` hoặc `/admin/returns?selectedId=999999` trả lỗi HTTP `500`

- **Module:** Admin Orders & Admin Returns
- **Feature:** `F-33`, `F-34`
- **Route:** `GET /admin/orders?selectedId={id}`, `GET /admin/returns?selectedId={id}`
- **Severity:** Medium
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** Google Chrome `158` & HTTP Client
- **User Role:** `ADMIN`, `STAFF`
- **Preconditions:** Đăng nhập quản trị.
- **Steps to Reproduce:** Mở `/admin/orders?selectedId=999999` và `/admin/returns?selectedId=999999`.
- **Expected Result:** HTTP `404` hoặc chuyển hướng về danh sách kèm flash cảnh báo.
- **Actual Result:** Trả HTTP `500 Internal Server Error` (`500 - Lỗi hệ thống`).
- **Reproducibility:** 100% (`PROBE-04`, `EVID-500`).
- **Evidence:** `bug-admin-orders-selectedId-500.png`, `ordersSelected999999Status=500`, `returnsSelected999999Status=500`.
- **Impact:** Mọi liên kết ID cũ/sai làm sập trang quản trị sang lỗi 500.
- **Suspected Root Cause:** `AdminUiController.orders` và `.returns` không bắt `IllegalArgumentException` từ `selectManageableOrder`/`selectManageableReturn`.
- **Suggested Fix:** Bắt `IllegalArgumentException` và trả `404` (`error/404`) hoặc redirect về danh sách kèm flash `error`.
- **Regression Test:** MockMvc gọi cả hai URL với `selectedId=999999`, khẳng định không trả `500`.

---

### BUG-QA-07: Cho phép lưu URI `javascript:alert(1)` vào `products.image_url` và kết xuất trực tiếp ra thẻ `<img>`

- **Module:** Admin Catalog & Storefront
- **Feature:** `F-03`, `F-04`, `F-29`
- **Route:** `POST /admin/catalog/products`, `GET /products`
- **Severity:** Medium
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** Google Chrome `158` & Microsoft Edge `158`
- **User Role:** `ADMIN`
- **Preconditions:** Đăng nhập `ADMIN`.
- **Steps to Reproduce:** Gửi `POST /admin/catalog/products` với `imageUrl=javascript:alert(1)` rồi mở `/products`.
- **Expected Result:** Chỉ chấp nhận URL `https://`, `http://` hoặc đường dẫn nội bộ `/assets/...`.
- **Actual Result:** Lưu vào DB và kết xuất `<img src="javascript:alert(1)">`, gây vỡ ảnh trên Chrome và Edge.
- **Reproducibility:** 100% (`PROBE-07`).
- **Evidence:** `full-website-qa-results.json` (`jsUriSaved: true`, `rendersJsUri: true`, Edge `brokenImages: 1`).
- **Impact:** Lỗ hổng vệ sinh URL đầu vào (nguy cơ XSS nếu tái sử dụng làm liên kết) và hỏng ảnh sản phẩm.
- **Suspected Root Cause:** `CommerceService.createProduct` không kiểm tra lược đồ URL.
- **Suggested Fix:** Kiểm tra allowlist giao thức `http://`, `https://`, `/` trong `ValidationUtils`.
- **Regression Test:** Từ chối `javascript:` và `data:` trong `createProduct`.

---

### BUG-QA-08: Thiếu kiểm tra độ dài tối đa đầu vào trên 4 biểu mẫu gây tràn cột DB (`VARCHAR`) và lỗi HTTP `500`

- **Module:** User Profile, Admin Stores, Admin Catalog, Admin Vouchers
- **Feature:** `F-22`, `F-28`, `F-29`, `F-32`
- **Route:** `POST /profile/update`, `POST /admin/stores`, `POST /admin/catalog/products`, `POST /admin/vouchers`
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, cổng `8096` & `8097`
- **Browser:** HTTP Client
- **User Role:** `CUSTOMER`, `ADMIN`
- **Preconditions:** Đã đăng nhập vai trò tương ứng.
- **Steps to Reproduce:** Gửi `fullName` 200 ký tự (`VARCHAR(150)`), `store.code` 46 ký tự (`VARCHAR(32)`), `sku` 84 ký tự (`VARCHAR(64)`) và `voucher.code` 53 ký tự (`VARCHAR(40)`).
- **Expected Result:** Từ chối sạch kèm thông báo giới hạn ký tự.
- **Actual Result:** Cả `4` endpoint đều trả HTTP `500 Internal Server Error`.
- **Reproducibility:** 100% (`PROBE-07`, `PROBE-08`, `PROBE-11`, `V2-PROBE-02`).
- **Evidence:** `longNameStatus=500`, `longCodeStoreStatus=500`, `longSkuStatus=500`, `V2-PROBE-02 status=500`.
- **Impact:** Lỗi 500 trên toàn bộ màn hình khi người dùng nhập/dán chuỗi vượt độ dài cột.
- **Suspected Root Cause:** Chưa kiểm tra độ dài chuỗi trước khi gọi `repository.save()`.
- **Suggested Fix:** Thêm ràng buộc độ dài khớp schema SQL tại service/DTO.
- **Regression Test:** Gửi chuỗi vượt giới hạn `+1` ký tự vào cả `4` endpoint và khẳng định không trả `500`.

---

### BUG-QA-09: Tên sản phẩm tiếng Việt sinh slug bị cắt nát ký tự có dấu, danh mục/thương hiệu nhận `"!!!"` và chi nhánh nhận SĐT sai định dạng

- **Module:** Admin Catalog & Admin Stores
- **Feature:** `F-28`, `F-29`, `F-30`
- **Route:** `POST /admin/catalog/products`, `/categories`, `/brands`, `POST /admin/stores`
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, cổng `8096` & `8097`
- **Browser:** HTTP Client
- **User Role:** `ADMIN`
- **Preconditions:** Đăng nhập `ADMIN`.
- **Steps to Reproduce:**
  1. Tạo sản phẩm tên `"Điện Thoại Đẹp"` (SKU `VN-SLUG-01`).
  2. Tạo danh mục `"!!!"` và thương hiệu `"!!!"`.
  3. Tạo chi nhánh với `phone=not-a-phone-abc`.
- **Expected Result:** Slug tiếng Việt chuyển dấu chuẩn (`dien-thoai-dep-vnslug01`); từ chối tên chỉ có dấu câu và SĐT không hợp lệ.
- **Actual Result:** Sản phẩm nhận slug vỡ **`i-n-tho-i-p-vnslug01`**; cả danh mục và thương hiệu `"!!!"` đều tạo thành công với slug `"-"`; chi nhánh lưu `"not-a-phone-abc"`.
- **Reproducibility:** 100% (`PROBE-08`, `PROBE-12`, `V2-PROBE-03`).
- **Evidence:** `v2-qa-results.json` (`createdPunctBrand: true`, `vnProductSlug: "i-n-tho-i-p-vnslug01"`), `full-website-qa-results.json` (`acceptedBadPhone: true`, `createdPunctCat: true`).
- **Impact:** Đường dẫn SEO hỏng cho toàn bộ sản phẩm tiếng Việt tạo mới từ trang quản trị và dữ liệu danh mục/chi nhánh sai định dạng.
- **Suspected Root Cause:** Dùng `.replaceAll("[^a-z0-9]+", "-")` mà không chạy `Normalizer.normalize(..., Form.NFD)` kết hợp đổi `đ/Đ -> d`; `saveStore` chưa kiểm tra SĐT.
- **Suggested Fix:** Viết hàm `ValidationUtils.slugifyVietnamese(input)` chuẩn hóa dấu tiếng Việt, từ chối nếu slug rỗng; kiểm tra SĐT/tổng đài tại `saveStore`.
- **Regression Test:** Kiểm tra `slugifyVietnamese("Điện Thoại Đẹp")` trả `"dien-thoai-dep"` và từ chối `"!!!"`.

---

### BUG-QA-10: Thông báo xanh báo thành công sai sự thật (silent no-op) trên sổ địa chỉ và giỏ hàng

- **Module:** User Profile Addresses & Storefront Cart
- **Feature:** `F-10`, `F-24`
- **Route:** `POST /profile/addresses/{id}/default`, `/{id}/delete`, `POST /cart/add`
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client
- **User Role:** `GUEST`, `CUSTOMER`
- **Preconditions:** Đăng nhập cho sổ địa chỉ; phiên bất kỳ cho `/cart/add`.
- **Steps to Reproduce:** Gửi `POST /profile/addresses/999999/default`, `POST /profile/addresses/999999/delete`, `POST /cart/add` với `productId=999999` hoặc `quantity=-5`.
- **Expected Result:** Hiển thị thông báo lỗi đỏ vì không tìm thấy bản ghi hoặc số lượng sai.
- **Actual Result:** Không thay đổi dữ liệu nhưng vẫn hiển thị thông báo xanh thành công.
- **Reproducibility:** 100% (`PROBE-05`, `PROBE-06`).
- **Evidence:** `full-website-qa-results.json` (`PROBE-05`, `PROBE-06`).
- **Impact:** Gây hiểu nhầm trạng thái thao tác cho người dùng.
- **Suspected Root Cause:** Controller bỏ qua kết quả `boolean` của `AddressService` và `addToCart` trả `void`.
- **Suggested Fix:** Kiểm tra giá trị `boolean` và gắn flash `error` khi thao tác thất bại.
- **Regression Test:** MockMvc xác nhận có flash `error` và không có flash `message`.

---

### BUG-QA-11: Vi phạm độ tương phản màu WCAG 2.2 AA (`1.4.3`) trên nút nền đặc ở cả Light Mode và Dark Mode

- **Module:** UI/UX & Accessibility
- **Feature:** `F-34`, `F-37`
- **Route:** `/`, `/stores`, `/admin/returns`, `/admin/dashboard`
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Google Chrome `158.0.8127.108`, cổng `8096`
- **Browser:** Google Chrome `158`
- **User Role:** `GUEST`, `CUSTOMER`, `ADMIN`
- **Preconditions:** Mở ứng dụng ở Light Mode và Dark Mode.
- **Steps to Reproduce:** Đo `getComputedStyle` tương phản trên nút `"Duyệt đổi trả / Hoàn kho"`, nút CTA `#3B82F6` và skip-link Dark Mode `#60A5FA`.
- **Expected Result:** Đạt tối thiểu `4.5:1` cho văn bản cỡ thường và có đường viền focus rõ ràng trên `.u450-open`.
- **Actual Result:** `#FFFFFF`/`#14B8A6` = `2.49:1`, `#FFFFFF`/`#3B82F6` = `3.68:1`, Dark skip-link `#FFFFFF`/`#60A5FA` = `2.54:1`, `.u450-open` có `outlineStyle: "none"`.
- **Reproducibility:** 100%.
- **Evidence:** `full-website-qa-results.json` (`pageAudits`, `darkModeAudits`).
- **Impact:** Không đạt chuẩn khả năng tiếp cận WCAG 2.2 AA.
- **Suspected Root Cause:** Tông nền nút quá sáng so với chữ trắng.
- **Suggested Fix:** Dùng nền `#0F766E` / `#1D4ED8` cho nút chữ trắng và thêm `:focus-visible` `outline: 2px solid` cho `.u450-open`.
- **Regression Test:** Chạy kiểm toán tương phản DOM khẳng định mọi nút nền đặc đạt `>= 4.5:1`.

---

### BUG-QA-12: Cookie `SELECTED_STORE_ID` thiếu cờ `Secure` trên HTTPS thật, lặp đôi `X-Frame-Options` và lỗ hổng cấu hình Nginx/CI-CD

- **Module:** Production Infrastructure, Security Config & CI/CD
- **Feature:** `F-06` và hạ tầng vận hành
- **Route:** `https://techcommerce.store/stores/select?code=HN-01`, `https://techcommerce.store/`, [default.conf](file:///E:/TechCommerce/docker/nginx/default.conf), [ci.yml](file:///E:/TechCommerce/.github/workflows/ci.yml), [cd.yml](file:///E:/TechCommerce/.github/workflows/cd.yml), [pom.xml](file:///E:/TechCommerce/pom.xml)
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Production thực tế `https://techcommerce.store` (`b404c70`) + tệp cấu hình repository
- **Browser:** HTTP Client (kiểm tra chỉ đọc trên HTTPS production)
- **User Role:** Hạ tầng hệ thống / Public
- **Preconditions:** Gửi `GET https://techcommerce.store/stores/select?code=HN-01` và `GET https://techcommerce.store/`.
- **Steps to Reproduce:**
  1. Kiểm tra header `Set-Cookie` từ `https://techcommerce.store/stores/select?code=HN-01`.
  2. Kiểm tra header `X-Frame-Options` từ `https://techcommerce.store/`.
  3. Kiểm tra [docker/nginx/default.conf](file:///E:/TechCommerce/docker/nginx/default.conf#L11-L48) và [cd.yml](file:///E:/TechCommerce/.github/workflows/cd.yml#L66).
- **Expected Result:** Cookie chi nhánh có cờ `Secure` trên HTTPS; `X-Frame-Options` xuất hiện đúng 1 lần; Nginx production chỉ trỏ `app:8080`, dùng `interaction_limit`; CI có `concurrency` + `jacoco:check`; CD dùng `--password-stdin`.
- **Actual Result:**
  - Xác nhận sống trên production: `SELECTED_STORE_ID=1; Max-Age=7776000; ... Path=/; SameSite=Lax` (**thiếu `Secure`**).
  - Xác nhận sống trên production: `X-Frame-Options: SAMEORIGIN, SAMEORIGIN` (**lặp đôi**).
  - `docker/nginx/default.conf` ưu tiên `host.docker.internal:8080` trước `app:8080 backup` và chưa áp dụng zone `interaction_limit`.
  - `ci.yml`/`pom.xml`/`cd.yml` thiếu `concurrency`, thiếu `jacoco:check`, thiếu upload artifact và `cd.yml` truyền token bằng `-p`.
- **Reproducibility:** 100% (`PROD-02`, `PROD-03`).
- **Evidence:** `v2-qa-results.json` (`PROD-02`: `homeXfo: "SAMEORIGIN, SAMEORIGIN"`; `PROD-03`: `setCookie` không chứa `Secure`).
- **Impact:** Nguy cơ chiếm tuyến lưu lượng production nếu chạy server local cổng `8080`, gửi cookie qua kết nối không mã hóa và thiếu cổng chặn giảm độ phủ trên CI.
- **Suspected Root Cause:** `StoreController` không đọc `app.cookie-secure`; cả Nginx và Spring Security cùng chèn `X-Frame-Options`; cấu hình debug local còn lưu trong `default.conf`.
- **Suggested Fix:** Bật `cookie.setSecure(cookieSecure)` tại `StoreController`, bỏ `add_header X-Frame-Options` trùng hoặc bỏ `host.docker.internal:8080` trong `default.conf`, áp dụng `interaction_limit`, thêm `jacoco:check` và `--password-stdin`.
- **Regression Test:** Kiểm tra lại header/cookie trực tiếp trên `https://techcommerce.store` và trong `DevOpsAndSeederTest`.

---

### BUG-QA-13: Trang `/auth/reset-password` không xác thực token khi mở trang và trộn lỗi mật khẩu ngắn với lỗi hết hạn token

- **Module:** Authentication (Password Reset)
- **Feature:** `F-20`
- **Route:** `GET /auth/reset-password`, `POST /auth/reset-password`
- **Severity:** Low
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client
- **User Role:** `GUEST`
- **Preconditions:** Không cần đăng nhập.
- **Steps to Reproduce:** Mở `GET /auth/reset-password?token=invalid-fake-token-123` và đối chiếu nhánh `newPassword.length() < 8` trong `PasswordResetService.resetPassword`.
- **Expected Result:** Cảnh báo ngay nếu token sai trên `GET`; tách riêng thông báo lỗi mật khẩu ngắn `< 8` ký tự trên `POST`.
- **Actual Result:** `GET` trả `200` hiện form bình thường không cảnh báo; `POST` báo nhầm thành liên kết hết hạn 15 phút khi mật khẩu dưới 8 ký tự.
- **Reproducibility:** 100% (`PROBE-09`).
- **Evidence:** `full-website-qa-results.json` (`PROBE-09`).
- **Impact:** Gây bối rối cho người dùng khi đặt lại mật khẩu.
- **Suspected Root Cause:** Chưa kiểm tra token ở `GET` và chưa tách kiểm tra độ dài mật khẩu ở `UserController.handleResetPassword`.
- **Suggested Fix:** Thêm `isTokenValid(token)` ở `GET` và kiểm tra độ dài mật khẩu trước khi gọi `resetPassword`.
- **Regression Test:** MockMvc kiểm tra `GET` với token sai hiển thị cảnh báo và `POST` mật khẩu ngắn giữ nguyên token chưa dùng.

---

### BUG-QA-14: `CLS = 0.1577` trên `/wishlist` và dung lượng tải trung bình mỗi trang cao (`~4,33 - 4,45 MB`)

- **Module:** Frontend Performance & Core Web Vitals
- **Feature:** `F-08` và các decorator `web.jsp` / `admin.jsp`
- **Route:** `/wishlist`, `/products`, `/stores` (cả Local và Production)
- **Severity:** Low
- **Priority:** P3
- **Environment:** Google Chrome `158` trên cả `https://techcommerce.store` và cổng `8096`
- **Browser:** Google Chrome `158`
- **User Role:** `GUEST`, `CUSTOMER`
- **Preconditions:** Mở `/wishlist` (local) và `/products`, `/stores` (production).
- **Steps to Reproduce:** Theo dõi `layout-shift` và `encodedDataLength` qua CDP.
- **Expected Result:** `CLS <= 0.10` và tối ưu dung lượng tải font/ảnh dưới `1,5 MB`.
- **Actual Result:** `/wishlist` ghi nhận `CLS = 0.1577`; `/products` production tải `4,45 MB` và `/stores` production tải `4,33 MB`.
- **Reproducibility:** 100%.
- **Evidence:** `full-website-qa-results.json` (`cls: 0.1577`), `v2-qa-results.json` (`prodBrowserPerf`: `totalBytes: 4453354`).
- **Impact:** Giật khung hình trên `/wishlist` và tải nặng trên kết nối di động.
- **Suspected Root Cause:** Thiếu `width`/`height` cố định trên thẻ ảnh và nạp toàn bộ font `Material Symbols Outlined` không lọc subset.
- **Suggested Fix:** Cố định `aspect-ratio`/`width`/`height` cho ảnh và lọc `&icon_names=...` (hoặc dùng SVG nội bộ).
- **Regression Test:** Đo lại Chrome CDP khẳng định `CLS < 0.05` và `totalBytes < 1,5 MB`.

---

### BUG-QA-15: Thời gian phản hồi máy chủ (TTFB) cao (`1,55 - 1,67 giây`) trên trang chủ và trang danh mục production `https://techcommerce.store`

- **Module:** Backend & Database Query Performance
- **Feature:** `F-01`, `F-03`
- **Route:** `GET https://techcommerce.store/`, `GET https://techcommerce.store/products`
- **Severity:** Low
- **Priority:** P3
- **Environment:** Production `https://techcommerce.store` (Docker + Supabase PostgreSQL 16 Pooler)
- **Browser:** Google Chrome `158` & HTTP Client
- **User Role:** `GUEST`
- **Preconditions:** Truy cập chỉ đọc các trang công khai trên `https://techcommerce.store`.
- **Steps to Reproduce:**
  1. Đo thời gian phản hồi TTFB của `GET https://techcommerce.store/`, `/products` và `/stores` bằng Chrome CDP và Node HTTP Client.
- **Expected Result:** TTFB trang công khai ổn định quanh mức `<= 500ms` (tương đương `/stores` đang đạt `261ms`).
- **Actual Result:** Trang `/` mất `TTFB = 1.554ms` (`homeMs = 1.809ms`) và `/products` mất `TTFB = 1.668ms` (`productsMs = 2.747ms`), chậm gấp `6` lần trang `/stores` (`261ms`) trên cùng hạ tầng mạng.
- **Reproducibility:** 100% (`PROD-01`, `prodBrowserPerf`).
- **Evidence:** `v2-qa-results.json` (`/` `ttfbMs: 1554`, `/products` `ttfbMs: 1668`, `/stores` `ttfbMs: 261`).
- **Impact:** Gây cảm giác tải chậm khi khách truy cập lần đầu vào trang chủ và danh mục sản phẩm.
- **Suspected Root Cause:** Mỗi request trang `/` và `/products` phát sinh nhiều truy vấn JPA nối tiếp (tải danh sách sản phẩm kèm `@ManyToOne(EAGER)` `Category`/`Brand`, toàn bộ bảng `branch_inventories`, `categories`, `brands`, `stores`) qua đường truyền mạng tới Supabase mà chưa bật `@Cacheable` (dù `spring-boot-starter-cache` đã có trong `pom.xml`) hoặc `JOIN FETCH`.
- **Suggested Fix:** Dùng `JOIN FETCH` trên `ProductRepository` và bật bộ đệm ngắn (`@Cacheable` 30-60 giây, xóa cache khi admin cập nhật) cho danh mục, thương hiệu, chi nhánh và danh sách sản phẩm công khai.
- **Regression Test:** Đo lại TTFB trên `https://techcommerce.store/` và `/products` sau tối ưu, kỳ vọng giảm về `< 500ms`.

---

## 17. Coverage analysis

Công thức: `Functional Coverage = 39 / 42 x 100% = 92,9%`

| Module | Tổng chức năng | Đã kiểm thử | PASS | FAIL | BLOCKED | NOT TESTED |
|---|---:|---:|---:|---:|---:|---:|
| Storefront | 8 | 8 | 4 | 4 | 0 | 0 |
| Cart & Checkout | 6 | 6 | 2 | 4 | 0 | 0 |
| Customer Orders | 2 | 2 | 2 | 0 | 0 | 0 |
| Authentication | 5 | 4 | 3 | 1 | 1 | 0 |
| User Profile | 3 | 3 | 1 | 2 | 0 | 0 |
| Admin Dashboard & Users | 3 | 3 | 2 | 1 | 0 | 0 |
| Admin Stores, Catalog, Inventory & Vouchers | 5 | 5 | 1 | 4 | 0 | 0 |
| Admin Orders, Returns & Support | 4 | 4 | 2 | 2 | 0 | 0 |
| Platform, UX & Integrations | 6 | 4 | 3 | 1 | 2 | 0 |
| **Tổng cộng** | **42** | **39 (92,9%)** | **20** | **19** | **3** | **0** |

- **Route coverage:** `48 / 49` (`98,0%`)
- **Role coverage:** `4 / 4` (`100%`: `Guest`, `CUSTOMER`, `STAFF`, `ADMIN`)
- **Browser coverage:** `2 / 4` (`50%`: `Chrome 158`, `Edge 158`; `Firefox`, `Safari` `BLOCKED`)
- **Code coverage (JaCoCo trên commit `b404c70`):** `2.452 / 3.073` dòng (**`79,8%`**) và `732 / 1.279` nhánh (**`57,2%`**), trong đó điểm yếu nhất vẫn là độ phủ nhánh của `com.techcommerce.common` (`39,0%`) và `com.techcommerce.commerce` (`50,8%`).

---

## 18. Blocked / Not tested

1. **Mozilla Firefox (Gecko) & Apple Safari (WebKit):** `BLOCKED: Browser not available` trên máy chủ kiểm thử Windows.
2. **Google OAuth2 trực tiếp (`F-21`):** `BLOCKED` do chưa kiểm thử luồng xác thực với tài khoản Google thật (mới kiểm chứng lớp handler qua `OAuth2SuccessHandlerTest`).
3. **Cổng thanh toán VNPay Sandbox từ xa (`F-14` phần tích hợp ngoài):** `BLOCKED` vì thiếu bước redirect merchant và khóa test VNPay thật.
4. **SMTP gửi thư ngoài (`F-18`, `F-20` phần vận chuyển):** `BLOCKED` trong profile test cô lập.
5. **Upload Cloudinary (`F-41`) và WebSocket `/ws` (`F-42`):** `BLOCKED` do chưa có controller/route cài đặt trong ứng dụng.

---

## 19. Recommendations

1. **Khắc phục khẩn cấp (`P0`):** Chống double-submit trên `POST /checkout` bằng khóa session hoặc `idempotency_key` (`BUG-QA-01`).
2. **Khắc phục ưu tiên cao (`P1`):** Hoàn thiện xác nhận thu tiền mặt `COD` (`BUG-QA-02`), nối luồng tạo URL thanh toán `VNPay` (`BUG-QA-03`), đồng bộ đơn cha và doanh thu sau duyệt/từ chối đổi trả (`BUG-QA-04`), tự động dọn `SESSION_VOUCHER` khi giỏ giảm dưới hạn mức (`BUG-QA-05`), chặn HTTP `500` trên `selectedId` không tồn tại (`BUG-QA-06`) và chặn `javascript:` ở `imageUrl` (`BUG-QA-07`).
3. **Gia cố chất lượng, bảo mật và vận hành (`P2`):** Kiểm tra độ dài cột DB trên cả 4 biểu mẫu (`BUG-QA-08`), chuẩn hóa slug tiếng Việt và SĐT chi nhánh (`BUG-QA-09`), sửa thông báo thành công giả (`BUG-QA-10`), nâng tương phản nút đạt WCAG 2.2 AA (`BUG-QA-11`), bật cờ `Secure` cho `SELECTED_STORE_ID` + gỡ `host.docker.internal:8080` khỏi Nginx + loại trùng `X-Frame-Options` + hoàn thiện `jacoco:check` trên CI (`BUG-QA-12`) và cải thiện UX `/auth/reset-password` (`BUG-QA-13`).
4. **Tối ưu hiệu năng (`P3`):** Cố định kích thước ảnh giảm `CLS` trên `/wishlist`, lọc subset Material Symbols (`BUG-QA-14`) và bật `JOIN FETCH` + `@Cacheable` ngắn hạn cho trang chủ và danh mục sản phẩm để hạ TTFB production xuống dưới `500ms` (`BUG-QA-15`).

---

## 20. Final QA verdict

- **Kết luận cuối cùng:** **FAIL**
- **Căn cứ phán quyết:** Dù phiên bản `b404c70` đã triển khai thành công lên `https://techcommerce.store`, chạy xanh `63/63` bài test tự động và vượt qua `18/18` tuyến RBAC cùng `48/48` mẫu responsive, đợt kiểm toán hậu triển khai vẫn xác nhận **`1` lỗi `Critical (P0)`** (`BUG-QA-01` gửi lặp `POST /checkout` tạo trùng 2 đơn hàng và trừ kho 2 lần) và **`4` lỗi `High (P1)`** (`BUG-QA-02` đến `BUG-QA-05`) nằm ngay trên mạch thanh toán, mã giảm giá, đổi trả và doanh thu cốt lõi. Hệ thống chưa đạt tiêu chuẩn phát hành thương mại cho đến khi xử lý dứt điểm toàn bộ nhóm lỗi `P0` và `P1` kèm regression test tương ứng.
