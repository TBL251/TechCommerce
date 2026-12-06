# Báo cáo kiểm toán chất lượng website TechCommerce (QA Audit Report)

## 1. Executive summary

- **Tên dự án:** TechCommerce (`com.techcommerce:techcommerce`)
- **Phiên bản:** `0.0.1-SNAPSHOT` (Spring Boot `3.3.5`, Java `17` bytecode trên OpenJDK `21.0.13.1`)
- **Nhánh Git kiểm thử:** `fix/full-qa-bugfix` (commit gốc `a90d945`, kèm các bản sửa lỗi chưa commit tại thời điểm kiểm toán; không chỉnh sửa mã nguồn trong phiên kiểm thử này)
- **Môi trường kiểm thử:** Phiên bản chạy cô lập cục bộ trên cổng `8096` (`SPRING_PROFILES_ACTIVE=test`, `APP_SEED_DEMO_DATA=true`, cơ sở dữ liệu H2 `2.2.224` chế độ `MODE=PostgreSQL`), tách biệt hoàn toàn với Supabase và container production
- **Thời gian kiểm thử:** `2026-12-07 02:22 - 02:32 (UTC+7)`
- **Tổng số module:** `9` module (`49` route khám phá, `42` chức năng trong Feature Inventory)
- **Tổng số test thực thi:**
  - Bộ test tự động Maven (`.\mvnw.cmd test jacoco:report`): `63` test (`63 Passed`, `0 Failed`, `0 Skipped`)
  - Kiểm thử trực tiếp HTTP/API/RBAC/Exploratory trên cổng `8096`: `38` kịch bản (`26 Passed`, `12` phát hiện lỗi hoặc hành vi lệch kỳ vọng, `0 Blocked`)
  - Kiểm thử trình duyệt trực tiếp (Google Chrome `158.0.8127.108` + Microsoft Edge `158.0.4370.61`): `22` trang DOM/A11y/Web Vitals, `48` mẫu responsive (`8` khung nhìn), `6` trang Dark Mode contrast, `12` mẫu Edge cross-browser
  - Hạng mục bị chặn bởi môi trường ngoài: `5` chức năng tích hợp ngoài (`Google OAuth2` thật, cổng thanh toán `VNPay` từ xa, gửi thư `SMTP` ngoài, tải ảnh `Cloudinary`, kênh `WebSocket /ws`) và `2` trình duyệt (`Firefox`, `Safari`)
- **Tổng số bug xác nhận:** `12` lỗi đã tái hiện với bằng chứng thực thi (`0 Critical`, `3 High`, `7 Medium`, `2 Low`)
- **Đánh giá khả năng phát hành (Release readiness):** **FAIL** (còn `3` lỗi mức `High / P1` ảnh hưởng trực tiếp tới thanh toán `VNPay`, ghi nhận doanh thu đơn `COD` hoàn tất và đồng bộ trạng thái đơn hàng sau khi duyệt/từ chối đổi trả)

---

## 2. Project discovery

### 2.1. Kiến trúc hệ thống

- **Backend:** Monolith Spring Boot `3.3.5` đóng gói `WAR`, Spring MVC + JSP/JSTL + SiteMesh `3.2.2`, Spring Security `6.3` (xác thực cookie `ACCESS_TOKEN`/`REFRESH_TOKEN` JWT kết hợp `token_version` trong DB và CSRF Synchronizer Token), Spring Data JPA / Hibernate `6.5.3` (`ddl-auto: validate`), Flyway `10` (`V1` đến `V4`).
- **Frontend:** Server-side rendered JSP trong `src/main/webapp/WEB-INF/jsp/**`, `3` decorator SiteMesh (`web.jsp`, `admin.jsp`, `auth.jsp`), CSS tĩnh [tailwind.min.css](file:///E:/TechCommerce/src/main/webapp/assets/css/tailwind.min.css) (`29.248 bytes`), Bootstrap `5.3.3` CDN, Material Symbols Outlined Google Fonts, thư viện thành phần tùy biến [lucian-components.js](file:///E:/TechCommerce/src/main/webapp/assets/js/lucian-components.js).
- **Cơ sở dữ liệu:** `17` bảng nghiệp vụ (`stores`, `users`, `user_addresses`, `password_reset_tokens`, `refresh_tokens`, `email_verification_otps`, `categories`, `brands`, `products`, `branch_inventories`, `vouchers`, `orders`, `order_items`, `return_requests`, `product_questions`, `support_messages`, `wishlist_items`) cùng bảng lịch sử `flyway_schema_history`.
- **Vai trò (Roles):** `Guest` (chưa đăng nhập), `CUSTOMER`, `STAFF` (gắn bắt buộc `store_id` theo chi nhánh), `ADMIN`.
- **Dịch vụ tích hợp ngoài:** Google OAuth2, cổng thanh toán VNPay (`HmacSHA512`), SMTP Mail, Cloudinary SDK (đã khai báo dependency trong `pom.xml`, chưa nối endpoint upload), WebSocket `/ws` (khai báo dependency và Nginx proxy, chưa có controller STOMP thực tế).

### 2.2. Danh sách route khám phá toàn hệ thống (`49` tuyến)

| Route | Chức năng | Role cần thiết | HTTP Method | Trạng thái kiểm thử |
|---|---|---|---|---|
| `/` | Trang chủ cửa hàng & sản phẩm nổi bật | Public | `GET` | Đã kiểm thử (PASS) |
| `/health-jsp` | Trang kiểm tra sống JSP cho Docker healthcheck | Public | `GET` | Đã kiểm thử (PASS) |
| `/api/health` | Endpoint JSON kiểm tra trạng thái dịch vụ | Public | `GET` | Đã kiểm thử (PASS) |
| `/api/products/suggest` | API gợi ý tìm kiếm sản phẩm trực tiếp | Public | `GET` | Đã kiểm thử (PASS) |
| `/stores` | Danh sách chi nhánh hoạt động | Public | `GET` | Đã kiểm thử (PASS) |
| `/stores/select` | Chọn chi nhánh phục vụ (đặt cookie `SELECTED_STORE_ID`) | Public | `GET` | Đã kiểm thử (PASS, thiếu `Secure` trên prod) |
| `/products` | Danh sách sản phẩm, tìm kiếm, lọc và sắp xếp | Public | `GET` | Đã kiểm thử (PASS) |
| `/products/{slug}` | Trang chi tiết sản phẩm, tồn kho 3 miền, hỏi đáp | Public | `GET` | Đã kiểm thử (PASS) |
| `/products/detail` | Tuyến chi tiết không có slug (trả `404`) | Public | `GET` | Đã kiểm thử (PASS) |
| `/products/{slug}/questions` | Gửi câu hỏi kỹ thuật về sản phẩm | Public | `POST` | Đã kiểm thử (PASS) |
| `/compare` | Trang so sánh cấu hình sản phẩm | Public | `GET` | Đã kiểm thử (PASS) |
| `/compare/toggle` | Thêm hoặc bỏ sản phẩm khỏi danh sách so sánh | Public | `POST` | Đã kiểm thử (PASS) |
| `/wishlist` | Trang danh sách yêu thích | Public | `GET` | Đã kiểm thử (PASS, CLS `0.1577`) |
| `/wishlist/toggle` | Thêm hoặc bỏ sản phẩm yêu thích | Public | `POST` | Đã kiểm thử (PASS) |
| `/cart` | Trang giỏ hàng, để dành mua sau và áp dụng voucher | Public | `GET` | Đã kiểm thử (PASS) |
| `/cart/add` | Thêm sản phẩm vào giỏ hoặc mua ngay | Public | `POST` | Đã kiểm thử (FAIL: `BUG-QA-08`) |
| `/cart/update` | Cập nhật số lượng sản phẩm trong giỏ | Public | `POST` | Đã kiểm thử (PASS) |
| `/cart/remove` | Xóa sản phẩm khỏi giỏ | Public | `POST` | Đã kiểm thử (PASS) |
| `/cart/save-later` | Chuyển sản phẩm sang mục để dành mua sau | Public | `POST` | Đã kiểm thử (PASS) |
| `/cart/voucher` | Áp dụng hoặc gỡ mã giảm giá trên giỏ | Public | `POST` | Đã kiểm thử (PASS) |
| `/checkout` | Trang thanh toán và đặt hàng | Authenticated | `GET`, `POST` | Đã kiểm thử (FAIL: `BUG-QA-02`) |
| `/order/success` | Trang biên nhận đơn hàng sau đặt mua | Authenticated | `GET` | Đã kiểm thử (FAIL: `BUG-QA-02`) |
| `/payments/vnpay/return` | Callback xác thực chữ ký VNPay `HmacSHA512` | Public (ký số) | `GET` | Đã kiểm thử (PASS ở mức xác thực cục bộ) |
| `/orders` | Lịch sử đơn hàng cá nhân của người dùng | Authenticated | `GET` | Đã kiểm thử (PASS) |
| `/orders/{id}/return` | Gửi yêu cầu đổi trả 7 ngày cho đơn hoàn tất | Authenticated | `POST` | Đã kiểm thử (PASS) |
| `/auth/login` | Đăng nhập tài khoản nội bộ | Public | `GET`, `POST` | Đã kiểm thử (PASS) |
| `/auth/register` | Trang đăng ký tài khoản mới | Public | `GET` | Đã kiểm thử (PASS) |
| `/auth/register/send-otp` | Gửi mã OTP xác thực email đăng ký | Public | `POST` | Đã kiểm thử (PASS qua MockMvc) |
| `/auth/register/verify-otp` | Xác thực OTP và khởi tạo tài khoản | Public | `POST` | Đã kiểm thử (PASS qua MockMvc) |
| `/auth/logout` | Đăng xuất, thu hồi JWT và hủy phiên | Public | `POST` | Đã kiểm thử (PASS) |
| `/auth/forgot-password` | Yêu cầu gửi liên kết đặt lại mật khẩu | Public | `GET`, `POST` | Đã kiểm thử (PASS) |
| `/auth/reset-password` | Đặt lại mật khẩu bằng token 15 phút | Public | `GET`, `POST` | Đã kiểm thử (FAIL: `BUG-QA-09`) |
| `/oauth2/authorization/google` | Đăng nhập qua Google OAuth2 | Public | `GET` | `BLOCKED` (thiếu khóa Google OAuth2 thật) |
| `/profile` | Xem hồ sơ cá nhân và sổ địa chỉ | Authenticated | `GET` | Đã kiểm thử (PASS) |
| `/profile/update` | Cập nhật họ tên và số điện thoại | Authenticated | `POST` | Đã kiểm thử (FAIL: `BUG-QA-06`) |
| `/profile/change-password` | Đổi mật khẩu và xoay vòng phiên JWT | Authenticated | `POST` | Đã kiểm thử (PASS qua MockMvc) |
| `/profile/addresses` | Thêm địa chỉ nhận hàng (tối đa 5) | Authenticated | `POST` | Đã kiểm thử (PASS) |
| `/profile/addresses/{id}/default` | Đặt địa chỉ nhận hàng mặc định | Authenticated | `POST` | Đã kiểm thử (FAIL: `BUG-QA-08`) |
| `/profile/addresses/{id}/delete` | Xóa địa chỉ nhận hàng | Authenticated | `POST` | Đã kiểm thử (FAIL: `BUG-QA-08`) |
| `/admin`, `/admin/dashboard` | Bảng điều khiển doanh thu và chỉ số vận hành | `ADMIN`, `STAFF` | `GET` | Đã kiểm thử (FAIL: `BUG-QA-01`, `BUG-QA-03`) |
| `/admin/dashboard/export.csv` | Xuất báo cáo doanh thu định dạng CSV | `ADMIN`, `STAFF` | `GET` | Đã kiểm thử (PASS) |
| `/admin/users`, `/admin/users/staff`, `/admin/users/{id}/toggle-status` | Quản lý người dùng, tạo nhân viên và khóa/mở tài khoản | `ADMIN` | `GET`, `POST` | Đã kiểm thử (PASS) |
| `/admin/stores`, `/admin/stores/{id}/toggle` | Quản lý chi nhánh showroom | `ADMIN` | `GET`, `POST` | Đã kiểm thử (FAIL: `BUG-QA-06`, `BUG-QA-07`) |
| `/admin/catalog`, `/admin/catalog/products`, `/products/{id}/toggle`, `/categories`, `/brands` | Quản lý danh mục, thương hiệu và sản phẩm | `ADMIN` | `GET`, `POST` | Đã kiểm thử (FAIL: `BUG-QA-05`, `BUG-QA-06`, `BUG-QA-07`) |
| `/admin/inventory`, `/admin/inventory/{id}/adjust` | Quản lý và điều chỉnh tồn kho theo chi nhánh | `ADMIN`, `STAFF` | `GET`, `POST` | Đã kiểm thử (PASS) |
| `/admin/vouchers`, `/admin/vouchers/{id}/toggle` | Quản lý và phát hành mã giảm giá | `ADMIN` | `GET`, `POST` | Đã kiểm thử (PASS) |
| `/admin/orders`, `/admin/orders/{id}/status` | Quản lý và cập nhật trạng thái đơn hàng chi nhánh | `ADMIN`, `STAFF` | `GET`, `POST` | Đã kiểm thử (FAIL: `BUG-QA-01`, `BUG-QA-04`) |
| `/admin/returns`, `/admin/returns/{id}/decision` | Thẩm định duyệt, hoàn kho hoặc từ chối đổi trả | `ADMIN`, `STAFF` | `GET`, `POST` | Đã kiểm thử (FAIL: `BUG-QA-03`, `BUG-QA-04`, `BUG-QA-10`) |
| `/admin/chat`, `/admin/questions`, `/admin/chat/reply`, `/admin/questions/{id}/answer` | Phản hồi hội thoại hỗ trợ chi nhánh và hỏi đáp sản phẩm | `ADMIN`, `STAFF` | `GET`, `POST` | Đã kiểm thử (PASS) |
| `/error/400`, `/error/403`, `/error/404`, `/error/500` | Các trang hiển thị lỗi HTTP tùy biến | Public | `GET` | Đã kiểm thử (PASS) |

---

## 3. Skills usage

Cả `20/20` kỹ năng QA được yêu cầu đều đã cài đặt sẵn trong Antigravity và đã được đọc đầy đủ tệp `SKILL.md` trước khi thực thi kiểm thử.

| Skill | Installed | SKILL.md Read | Applied | Evidence |
|---|---|---|---|---|
| `test-strategy` | Có | Có | Có | Xác định chiến lược kiểm thử đa tầng (Unit, MockMvc, Concurrency, Live HTTP, CDP Chrome/Edge) tại mục 5. |
| `test-planning` | Có | Có | Có | Lập Feature Inventory `42` chức năng và ma trận kiểm thử Positive/Negative/Boundary/State/Session/Concurrency. |
| `risk-based-testing` | Có | Có | Có | Chấm điểm rủi ro `Impact x Probability` theo 5x5 matrix tập trung vào thanh toán, doanh thu COD, đổi trả và phân quyền. |
| `exploratory-testing` | Có | Có | Có | Thiết kế và chạy `12` kịch bản thăm dò chủ động (`PROBE-01` đến `PROBE-12`), phát hiện `9` lỗi thực tế mới. |
| `unit-testing` | Có | Có | Có | Chạy toàn bộ bộ test đơn vị Maven sẵn có (`63/63 PASS`), kiểm tra độc lập từng quy tắc nghiệp vụ. |
| `api-testing` | Có | Có | Có | Kiểm thử `/api/health`, `/api/products/suggest`, mã HTTP `200/400/401/403/404/405/500`, CSRF và payload XSS/wildcard. |
| `database-testing` | Có | Có | Có | Kiểm tra toàn vẹn `17` bảng, khóa ngoại, khóa duy nhất, cập nhật nguyên tử và phát hiện lỗi tràn độ dài `VARCHAR` gây `500`. |
| `contract-testing` | Có | Có | Có | Đối chiếu hợp đồng JSON của `/api/health`, `/api/products/suggest` và cấu trúc JSON lỗi `GlobalExceptionHandler`; ghi nhận dự án chưa có OpenAPI/Pact broker. |
| `agentic-browser-testing` | Có | Có | Có | Tự động hóa hành trình người dùng trên Chrome thật (tìm kiếm, chi tiết, thêm giỏ, đăng nhập giữ giỏ, duyệt quản trị, hộp hỗ trợ). |
| `cross-browser-testing` | Có | Có | Có | Chạy đối chiếu thực tế trên Google Chrome `158.0.8127.108` và Microsoft Edge `158.0.4370.61`; ghi `BLOCKED` cho Firefox/Safari. |
| `accessibility-testing` | Có | Có | Có | Quét tự động WCAG 2.2 AA trên `22` trang và kiểm thử bàn phím `Escape`/`Tab`, phát hiện vi phạm tương phản màu `1.4.3` trên cả Light và Dark mode. |
| `ai-system-testing` | Có | Có | Không áp dụng | Đã đọc `SKILL.md`; ứng dụng không tích hợp tính năng LLM/RAG trong sản phẩm nên không áp dụng bài test AI. |
| `ai-test-generation` | Có | Có | Có | Sinh các ca biên từ đặc tả controller/schema (`SKU > 64`, `store.code > 32`, `fullName > 150`, `javascript:` URI, `selectedId=999999`). |
| `bug-reproduction` | Có | Có | Có | Tái hiện lặp lại các lỗi trọng yếu (`repro-cod-return-and-assets.mjs`) và chụp ảnh màn hình lỗi `500` tại `/admin/orders?selectedId=999999`. |
| `ai-bug-triage` | Có | Có | Có | Phân loại độc lập `Severity` (`High`/`Medium`/`Low`) và `Priority` (`P1`/`P2`/`P3`) cho cả `12` lỗi tại mục 16. |
| `test-reliability` | Có | Có | Có | Tách hoàn toàn server test cổng `8096` với H2 sạch, dùng tài khoản dùng một lần (`qa.brute@techcommerce.store`) khi test khóa đăng nhập để không ảnh hưởng ca khác. |
| `ai-qa-review` | Có | Có | Có | Đánh giá độ sâu assertion của bộ test hiện có, phát hiện khoảng trống chưa phủ luồng COD hoàn tất, hoàn tiền đổi trả và tràn cột DB. |
| `coverage-analysis` | Có | Có | Có | Tính toán độ phủ chức năng, độ phủ tuyến và độ phủ dòng/nhánh JaCoCo theo từng package (`79,8%` dòng, `57,2%` nhánh) tại mục 17. |
| `ci-cd-integration` | Có | Có | Có | Kiểm toán `.github/workflows/ci.yml`, `cd.yml`, `pom.xml` và `docker/nginx/default.conf`, phát hiện `BUG-QA-12`. |
| `release-readiness` | Có | Có | Có | Đánh giá tổng thể theo tiêu chí phát hành thực tế và đưa ra kết luận `FAIL` tại mục 20. |

---

## 4. Feature inventory

| ID | Module | Chức năng | Route | Role | Mức độ quan trọng | Đã kiểm thử |
|---|---|---|---|---|---|---|
| `F-01` | Storefront | Hiển thị trang chủ & sản phẩm nổi bật | `/` | Public | High | Có (PASS) |
| `F-02` | Storefront | Gợi ý tìm kiếm sản phẩm trực tiếp | `/api/products/suggest` | Public | High | Có (PASS) |
| `F-03` | Storefront | Danh sách sản phẩm, lọc, tìm kiếm, sắp xếp | `/products` | Public | High | Có (PASS) |
| `F-04` | Storefront | Chi tiết sản phẩm, ảnh thu nhỏ & tồn kho chi nhánh | `/products/{slug}` | Public | High | Có (PASS) |
| `F-05` | Storefront | Gửi câu hỏi kỹ thuật sản phẩm | `/products/{slug}/questions` | Public | Medium | Có (PASS) |
| `F-06` | Storefront | Danh sách chi nhánh & chọn chi nhánh phục vụ | `/stores`, `/stores/select` | Public | High | Có (PASS) |
| `F-07` | Storefront | So sánh cấu hình sản phẩm (tối đa 4) | `/compare`, `/compare/toggle` | Public | Medium | Có (PASS) |
| `F-08` | Storefront | Danh sách yêu thích (khách & đã đăng nhập) | `/wishlist`, `/wishlist/toggle` | Public | Medium | Có (FAIL: `BUG-QA-11`) |
| `F-09` | Cart & Checkout | Xem giỏ hàng, cập nhật, xóa, để dành mua sau | `/cart`, `/cart/update`, `/cart/remove`, `/cart/save-later` | Public | Critical | Có (PASS) |
| `F-10` | Cart & Checkout | Thêm sản phẩm vào giỏ / Mua ngay | `/cart/add` | Public | Critical | Có (FAIL: `BUG-QA-08`) |
| `F-11` | Cart & Checkout | Áp dụng / gỡ mã giảm giá trên giỏ hàng | `/cart/voucher` | Public | High | Có (PASS) |
| `F-12` | Cart & Checkout | Đặt hàng COD (nhận quầy / giao tận nơi) | `/checkout` | Authenticated | Critical | Có (PASS phần tạo đơn) |
| `F-13` | Cart & Checkout | Đặt hàng và thanh toán VNPay | `/checkout`, `/order/success` | Authenticated | Critical | Có (FAIL: `BUG-QA-02`) |
| `F-14` | Cart & Checkout | Xác thực callback chữ ký VNPay `HmacSHA512` | `/payments/vnpay/return` | Public (ký số) | Critical | Có (PASS phần xác thực chữ ký; cổng thật `BLOCKED`) |
| `F-15` | Customer Orders | Xem lịch sử đơn hàng cá nhân | `/orders` | Authenticated | High | Có (PASS) |
| `F-16` | Customer Orders | Gửi yêu cầu đổi trả 7 ngày cho đơn hoàn tất | `/orders/{id}/return` | Authenticated | High | Có (PASS) |
| `F-17` | Authentication | Đăng nhập nội bộ & khóa tạm sau 5 lần sai | `/auth/login` | Public | Critical | Có (PASS) |
| `F-18` | Authentication | Đăng ký tài khoản với OTP email | `/auth/register`, `/send-otp`, `/verify-otp` | Public | Critical | Có (PASS trên MockMvc; SMTP thật `BLOCKED`) |
| `F-19` | Authentication | Đăng xuất & thu hồi ngay JWT qua `token_version` | `/auth/logout` | Public | Critical | Có (PASS) |
| `F-20` | Authentication | Quên mật khẩu & đặt lại mật khẩu bằng token | `/auth/forgot-password`, `/auth/reset-password` | Public | High | Có (FAIL: `BUG-QA-09`) |
| `F-21` | Authentication | Đăng nhập Google OAuth2 | `/oauth2/authorization/google` | Public | High | `BLOCKED` (chưa có khóa OAuth2 thật) |
| `F-22` | User Profile | Xem và cập nhật hồ sơ cá nhân | `/profile`, `/profile/update` | Authenticated | Medium | Có (FAIL: `BUG-QA-06`) |
| `F-23` | User Profile | Đổi mật khẩu & xoay vòng cookie xác thực | `/profile/change-password` | Authenticated | High | Có (PASS) |
| `F-24` | User Profile | Quản lý sổ địa chỉ (thêm, đặt mặc định, xóa) | `/profile/addresses/**` | Authenticated | Medium | Có (FAIL: `BUG-QA-08`) |
| `F-25` | Admin Dashboard | Thống kê doanh thu, đơn hàng, tồn kho thấp | `/admin/dashboard` | `ADMIN`, `STAFF` | High | Có (FAIL: `BUG-QA-01`, `BUG-QA-03`) |
| `F-26` | Admin Dashboard | Xuất báo cáo CSV theo phạm vi chi nhánh | `/admin/dashboard/export.csv` | `ADMIN`, `STAFF` | Medium | Có (PASS) |
| `F-27` | Admin Users | Danh sách tài khoản, tạo `STAFF`, khóa/mở tài khoản | `/admin/users/**` | `ADMIN` | High | Có (PASS) |
| `F-28` | Admin Stores | Xem, thêm/cập nhật và bật/tắt chi nhánh | `/admin/stores/**` | `ADMIN` | Medium | Có (FAIL: `BUG-QA-06`, `BUG-QA-07`) |
| `F-29` | Admin Catalog | Xem, thêm và bật/tắt sản phẩm | `/admin/catalog/products/**` | `ADMIN` | High | Có (FAIL: `BUG-QA-05`, `BUG-QA-06`) |
| `F-30` | Admin Catalog | Tạo danh mục và thương hiệu mới | `/admin/catalog/categories`, `/brands` | `ADMIN` | Medium | Có (FAIL: `BUG-QA-07`) |
| `F-31` | Admin Inventory | Xem và điều chỉnh tồn kho chi nhánh | `/admin/inventory/**` | `ADMIN`, `STAFF` | High | Có (PASS) |
| `F-32` | Admin Vouchers | Xem, phát hành và bật/tắt mã giảm giá | `/admin/vouchers/**` | `ADMIN` | High | Có (PASS) |
| `F-33` | Admin Orders | Xem chi tiết & chuyển trạng thái đơn hàng | `/admin/orders/**` | `ADMIN`, `STAFF` | Critical | Có (FAIL: `BUG-QA-01`, `BUG-QA-04`) |
| `F-34` | Admin Returns | Xem chi tiết & duyệt/hoàn kho/từ chối đổi trả | `/admin/returns/**` | `ADMIN`, `STAFF` | Critical | Có (FAIL: `BUG-QA-03`, `BUG-QA-04`, `BUG-QA-10`) |
| `F-35` | Admin Support | Phản hồi hội thoại hỗ trợ chi nhánh | `/admin/chat`, `/admin/chat/reply` | `ADMIN`, `STAFF` | Medium | Có (PASS) |
| `F-36` | Admin Support | Trả lời câu hỏi kỹ thuật sản phẩm | `/admin/questions`, `/admin/questions/{id}/answer` | `ADMIN`, `STAFF` | Medium | Có (PASS) |
| `F-37` | Platform & UX | Chuyển đổi giao diện Sáng / Tối & lưu trạng thái | Toàn hệ thống | Public | Low | Có (FAIL: `BUG-QA-10`) |
| `F-38` | Platform & UX | Hộp thoại hỗ trợ nhanh `.u450` & bàn phím | Toàn hệ thống | Public | Medium | Có (PASS) |
| `F-39` | Platform & UX | Các trang lỗi chuẩn HTTP `400`, `403`, `404`, `500` | `/error/**` | Public | Medium | Có (PASS) |
| `F-40` | Platform & API | Endpoint sống `/api/health` và `/health-jsp` | `/api/health`, `/health-jsp` | Public | Medium | Có (PASS) |
| `F-41` | Integrations | Tải ảnh sản phẩm/chi nhánh lên Cloudinary | Chưa có endpoint | `ADMIN` | Low | `BLOCKED` (chưa cài đặt route/khóa thật) |
| `F-42` | Integrations | Chat thời gian thực qua WebSocket STOMP | `/ws` | Authenticated | Low | `BLOCKED` (chưa cài đặt broker/controller `/ws`) |

---

## 5. Test plan

Áp dụng `risk-based-testing`, `test-strategy` và `test-planning`:

| Khu vực rủi ro | Impact (1-5) | Probability (1-5) | Điểm rủi ro | Vùng ưu tiên | Nhóm bài kiểm thử áp dụng |
|---|---:|---:|---:|---|---|
| Thanh toán VNPay, ghi nhận `PAID` đơn COD & doanh thu | 5 | 4 | `20` | CRITICAL | Positive, State, API, Exploratory, Concurrency |
| Quy trình đổi trả 7 ngày, hoàn kho và đồng bộ đơn cha | 5 | 4 | `20` | CRITICAL | Positive, Negative, State, Concurrency, Browser E2E |
| Xác thực, RBAC chéo chi nhánh, khóa brute-force, thu hồi JWT | 5 | 3 | `15` | CRITICAL | Negative, Security, Session, RBAC Matrix |
| Tồn kho đồng thời & giới hạn lượt mã giảm giá | 4 | 4 | `16` | CRITICAL | Boundary, Concurrency (`CountDownLatch`), DB Integrity |
| Quản trị danh mục, chi nhánh, hồ sơ (URL, độ dài cột DB) | 4 | 4 | `16` | CRITICAL | Negative, Boundary, XSS/URI Injection, DB Overflow |
| Giỏ hàng, so sánh, yêu thích, tìm kiếm và hỏi đáp | 3 | 3 | `9` | MEDIUM | Positive, Negative, Boundary, Browser E2E |
| Giao diện, 8 kích thước màn hình, Dark/Light, WCAG 2.2 AA | 3 | 4 | `12` | HIGH | Chrome/Edge CDP, Contrast Audit, Keyboard, Responsive |
| Hiệu năng tải trang, tài nguyên và cấu hình CI/CD + Nginx | 3 | 3 | `9` | MEDIUM | Web Vitals, Network Audit, Config Review |

---

## 6. Test execution summary

| Nhóm thực thi | Môi trường | Tổng số | PASS | FAIL / BUG | BLOCKED | Ghi chú |
|---|---|---:|---:|---:|---:|---|
| Bộ test Maven JUnit (`20` lớp) | H2 Test Profile | 63 | 63 | 0 | 0 | `.\mvnw.cmd test jacoco:report` (`36,2s`) |
| API, HTTP Semantics, Headers & CSRF | Live Tomcat `8096` | 7 | 7 | 0 | 0 | Ghi nhận `DELETE /cart` và `PATCH /profile` trả `405` hợp lệ |
| Ma trận phân quyền RBAC (`4` role x `18` route) | Live Tomcat `8096` | 18 | 18 | 0 | 0 | `/WEB-INF/**` bị Tomcat chặn `404` và Security chặn `403` |
| Kịch bản thăm dò chủ động (`PROBE-01`..`PROBE-12`) | Live Tomcat `8096` | 12 | 1 | 11 | 0 | `PROBE-10` khóa 5 lần sai đạt `PASS`; `11` probe còn lại xác nhận lỗi thực tế (gồm `repro1` và `repro2/3`) |
| Hành trình E2E & A11y bàn phím trên Chrome `158` | Live Tomcat `8096` | 5 | 4 | 1 | 0 | `EVID-500` chụp bằng chứng HTTP `500` trên `/admin/orders?selectedId=999999` |
| Kiểm toán `22` trang (Console, JS, Network, A11y, Perf) | Chrome `158` | 22 | 17 | 5 | 0 | Vi phạm tương phản màu trên nút đặc, ảnh vỡ từ `BUG-QA-05`, `CLS=0.1577` trên `/wishlist` |
| Kiểm toán Dark Mode (`6` trang) | Chrome `158` | 6 | 0 | 6 | 0 | Vi phạm tương phản màu trên skip-link `#60A5FA` (`2.54:1`) và badge/nút |
| Ma trận Responsive (`8` khung nhìn x `6` trang) | Chrome `158` | 48 | 48 | 0 | 0 | `0/48` tràn ngang trên cả `320x568`..`1920x1080` (gồm `1024x768`) |
| Tương thích trình duyệt chéo | Edge `158` | 12 | 9 | 3 | 0 | `3` mẫu `/products` báo `1` ảnh vỡ do sản phẩm `javascript:alert(1)` tạo bởi `PROBE-07`; bố cục và JS sạch `0` lỗi |
| Trình duyệt ngoài môi trường (`Firefox`, `Safari`) | Windows Host | 2 | 0 | 0 | 2 | `BLOCKED: Browser not available` |

---

## 7. Functional testing

1. **Storefront & Search:** Trang chủ `/`, danh mục `/products`, chi tiết `/products/{slug}`, chọn chi nhánh `/stores/select` và hỏi đáp hoạt động ổn định. Ô tìm kiếm trên thanh điều hướng (`input#search-input.u429-in`) kết nối đúng với `/api/products/suggest`.
2. **Cart, Compare & Wishlist:** Phiên ẩn danh mới bắt đầu sạch (`0` sản phẩm), thêm sản phẩm ở trạng thái khách rồi đăng nhập giữ nguyên giỏ hàng qua `CommerceGuestCartMerger`, áp mã `TECH500K` tính đúng chiết khấu. Tuy nhiên, gửi `productId` không tồn tại hoặc `quantity <= 0` vào `/cart/add` vẫn báo thông báo xanh thành công (`BUG-QA-08`).
3. **Checkout & Payment:** Đặt hàng trừ kho nguyên tử và ghi đơn vào DB đúng số tiền, nhưng luồng thanh toán `VNPAY` bị cụt sau bước tạo đơn (`BUG-QA-02`) và luồng đơn `COD` sau khi giao xong không thể đánh dấu `PAID` (`BUG-QA-01`).
4. **Orders & Returns:** Khách hàng gửi đổi trả bị ràng buộc đúng chủ sở hữu, trạng thái `COMPLETED`, hạn 7 ngày và chống trùng lặp. Tuy nhiên, khi quản trị viên bấm `REJECTED` hoặc `APPROVED`/`RESTOCKED` tại `/admin/returns`, trạng thái và trạng thái thanh toán của đơn cha trong `orders` không được cập nhật tương ứng (`BUG-QA-03`).
5. **Authentication & Profile:** Khóa tạm tài khoản sau `5` lần đăng nhập sai (`423 Locked`), thu hồi JWT ngay khi đăng xuất và kiểm tra số điện thoại Việt Nam hoạt động đúng. Còn lỗi hiển thị sai ngữ cảnh ở `/auth/reset-password` (`BUG-QA-09`), lỗi `500` khi tên hồ sơ vượt `150` ký tự (`BUG-QA-06`) và báo thành công giả khi đặt mặc định/xóa địa chỉ không tồn tại (`BUG-QA-08`).
6. **Admin Operations:** Quản lý nhân sự, tồn kho, mã giảm giá và chat chi nhánh hoạt động tốt. Còn lỗi `500` khi truyền `selectedId` không tồn tại trên `/admin/orders` và `/admin/returns` (`BUG-QA-04`), thiếu kiểm tra giao thức URL ảnh sản phẩm (`BUG-QA-05`), thiếu kiểm tra độ dài cột DB (`BUG-QA-06`) và thiếu kiểm tra SĐT chi nhánh / tên danh mục toàn dấu câu (`BUG-QA-07`).

---

## 8. API testing

| Endpoint | Method | Kịch bản kiểm thử | Kết quả mong đợi | Kết quả thực tế | Đánh giá |
|---|---|---|---|---|---|
| `/api/health` | `GET` | Gọi bình thường | `200`, `{"status":"UP"}` | `200`, `9ms`, `{"status":"UP"}` | PASS |
| `/api/products/suggest?q=MacBook` | `GET` | Tìm hợp lệ | `200`, mảng JSON `<= 5` gồm `name, meta, url` | `200`, `43ms`, `2` phần tử đúng schema | PASS |
| `/api/products/suggest` | `GET` | Payload XSS, ký tự `%`, chuỗi `600` ký tự | `200`, không lỗi, không leak toàn bộ bảng | `200`, `wildcardCount=0`, `longStatus=200` | PASS |
| `/api/does-not-exist` | `GET` | Endpoint không tồn tại (`Accept: application/json`) | `404` JSON có `status` và `error` | `404` JSON chuẩn | PASS |
| `/api/private-probe` | `POST` | Gửi POST ẩn danh có CSRF | `401` JSON | `401` JSON | PASS |
| `/api/health` | `PUT` | Phương thức không được phép | `403` | `403` | PASS |
| `/cart`, `/profile` | `DELETE`, `PATCH` | Phương thức không hỗ trợ trên route có controller | `403` hoặc `405` | `405 Method Not Allowed` | PASS |
| `/cart/add` | `POST` | `productId=abc` (sai kiểu `Long`) | `400 Bad Request` | `400` | PASS |
| `/admin/orders?selectedId=999999` | `GET` | Tham số ID không tồn tại | `404` hoặc chuyển hướng kèm cảnh báo | `500 Internal Server Error` | FAIL (`BUG-QA-04`) |

---

## 9. Database testing

1. **Toàn vẹn lược đồ (`17` bảng + Flyway `V1..V4`):** Toàn bộ khóa chính, khóa ngoại (`ON DELETE CASCADE`/`SET NULL`), ràng buộc duy nhất (`stores.code`, `users.email`, `products.slug`, `products.sku`, `vouchers.code`, `orders.order_code`, `return_requests.return_code`, `branch_inventories(store_id, product_id)`, `wishlist_items(user_id, product_id)`) và `CHECK` constraint (`users.role`, `users.auth_provider`, `chk_users_staff_store`) khởi tạo và xác thực sạch qua Hibernate `ddl-auto: validate`.
2. **Giao dịch & Đồng thời (`CommerceConcurrencyTest`):**
   - `4` luồng đặt mua chiếc cuối cùng trong kho: đúng `1` đơn thành công, tồn kho về `0` nhờ `decrementStockIfAvailable`.
   - `5` luồng dùng chung mã giảm giá giới hạn `1` lượt: đúng `1` đơn thành công, `used_count = 1`.
   - `4` luồng gửi trùng yêu cầu đổi trả cùng lúc: đúng `1` phiếu được tạo.
   - Khóa `ADMIN` đồng thời: luôn giữ tối thiểu `1` quản trị viên đang hoạt động.
3. **Lỗi tính nhất quán dữ liệu nghiệp vụ phát hiện trong phiên kiểm toán:**
   - Dữ liệu cột `orders.payment_status` luôn ở mức `UNPAID` đối với đơn `COD` dù `orders.status = COMPLETED` (`BUG-QA-01`).
   - Dữ liệu `orders.status` và `orders.payment_status` lệch pha với `return_requests.status` sau khi thẩm định đổi trả (`BUG-QA-03`).
   - Thiếu kiểm tra độ dài chuỗi khớp định nghĩa cột (`VARCHAR(32)`, `VARCHAR(64)`, `VARCHAR(150)`) khiến lỗi `DataIntegrityViolationException` bật thẳng ra HTTP `500` (`BUG-QA-06`).

---

## 10. Security testing

### 10.1. Ma trận kiểm thử phân quyền thực tế (RBAC Matrix)

| Tuyến đường | Guest | Customer | Staff HN | Admin | Kết quả |
|---|---:|---:|---:|---:|---|
| `/`, `/products`, `/stores`, `/cart` | `200` | `200` | `200` | `200` | PASS |
| `/profile`, `/checkout`, `/orders` | `302` | `200` | `200` | `200` | PASS |
| `/order/success` (không truyền mã) | `302` | `404` | `404` | `404` | PASS |
| `/admin/dashboard`, `/inventory`, `/orders`, `/returns`, `/chat` | `302` | `403` | `200` | `200` | PASS |
| `/admin/users`, `/stores`, `/catalog`, `/vouchers` | `302` | `403` | `403` | `200` | PASS |
| `/WEB-INF/jsp/health.jsp` | `404` (Tomcat) / `403` (MockMvc) | `404` / `403` | `404` / `403` | `404` / `403` | PASS |

### 10.2. Các hạng mục bảo mật đã kiểm chứng

- **CSRF:** Gửi `POST /profile/update` không có `_csrf` bị chặn ngay với HTTP `403`.
- **Open Redirect:** Gửi `Referer: https://evil.com/phish` và `Referer: https://evil.com//evil.com/steal` tới `/stores/select?code=HN-01` chỉ chuyển hướng nội bộ (`http://127.0.0.1:8096/phish` và `http://127.0.0.1:8096/`), không thoát sang tên miền ngoài.
- **Brute-force Login:** Tài khoản `qa.brute@techcommerce.store` bị khóa ở lần nhập sai thứ `5`; đăng nhập lại bằng mật khẩu đúng trong thời gian khóa trả HTTP `423 Locked`.
- **Security Headers:** Đầy đủ `Content-Security-Policy`, `Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()`, `X-Frame-Options: SAMEORIGIN`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`. Lưu ý `CSP` vẫn còn `'unsafe-inline'` cho `script-src`/`style-src` để tương thích script nội tuyến trong JSP; không có `HSTS` trên HTTP cục bộ (cần cấu hình ở tầng Cloudflare/Nginx HTTPS).
- **Cookies:** `ACCESS_TOKEN` và `REFRESH_TOKEN` có đủ `HttpOnly; SameSite=Lax` (và `Secure` khi `app.cookie-secure=true`). Riêng cookie `SELECTED_STORE_ID` tại [StoreController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/store/StoreController.java#L44-L49) không bao giờ gắn cờ `Secure` kể cả trên production (`BUG-QA-12`).
- **Lỗ hổng phát hiện mới:** Cho phép lưu URI nguy hiểm `javascript:alert(1)` vào `products.image_url` (`BUG-QA-05`), cùng rủi ro định tuyến sai lưu lượng sản phẩm sang `host.docker.internal:8080` và thiếu rate-limit trên `/auth/login` trong [default.conf](file:///E:/TechCommerce/docker/nginx/default.conf) (`BUG-QA-12`).

---

## 11. UI/UX testing

- Toàn bộ `22` trang công khai, khách hàng và quản trị tải sạch trên Google Chrome `158` với `0` lỗi Console (`consoleErrors = 0`) và `0` ngoại lệ JavaScript (`jsExceptions = 0`).
- Các trạng thái trống (`/cart`, `/compare`, `/orders` của nhân viên) hiển thị rõ ràng, không còn tự nhồi dữ liệu mẫu.
- **Vấn đề UX xác nhận:**
  1. Thông báo xanh báo thành công sai sự thật khi xóa/đặt mặc định địa chỉ ID không tồn tại hoặc thêm `productId` không tồn tại / số lượng âm vào giỏ (`BUG-QA-08`).
  2. Trang `/auth/reset-password` không cảnh báo token không hợp lệ ngay lúc mở trang và trộn chung lỗi mật khẩu ngắn dưới 8 ký tự vào thông báo hết hạn 15 phút (`BUG-QA-09`).
  3. Độ tương phản màu chữ trên nút nền xanh dương `#3B82F6`, nút nền xanh ngọc `#14B8A6` và liên kết bỏ qua nội dung ở Dark Mode `#60A5FA` thấp hơn ngưỡng đọc thoải mái WCAG AA (`BUG-QA-10`).

---

## 12. Responsive testing

Đã chạy kiểm tra tự động trên đầy đủ `8` kích thước khung nhìn yêu cầu (`320x568`, `375x812`, `430x932`, `768x1024`, `1024x768`, `1366x768`, `1440x900`, `1920x1080`) trên `6` trang đại diện (`/`, `/products`, `/cart`, `/admin/dashboard`, `/admin/orders`, `/admin/returns`), tổng cộng `48` tổ hợp:

| Khung nhìn | Số trang kiểm tra | Tràn ngang (`overflowPx > 0`) | Bố cục `bodyDisplay` | Kết quả |
|---|---:|---:|---|---|
| `320 x 568` (Mobile nhỏ) | 6 | 0 | `flex` | PASS |
| `375 x 812` (Mobile tiêu chuẩn) | 6 | 0 | `flex` | PASS |
| `430 x 932` (Mobile lớn) | 6 | 0 | `flex` | PASS |
| `768 x 1024` (Tablet dọc) | 6 | 0 | `flex` | PASS |
| `1024 x 768` (Tablet ngang / Laptop nhỏ) | 6 | 0 | `flex` | PASS |
| `1366 x 768` (Laptop phổ biến) | 6 | 0 | `flex` | PASS |
| `1440 x 900` (Desktop tiêu chuẩn) | 6 | 0 | `flex` | PASS |
| `1920 x 1080` (Full HD) | 6 | 0 | `flex` | PASS |

---

## 13. Accessibility testing

Kiểm toán theo chuẩn WCAG 2.2 AA trên `22` trang (Light Mode) + `6` trang (Dark Mode) + kiểm thử bàn phím thực tế:

- **Đạt yêu cầu:** `lang="vi"` khai báo đầy đủ; `0` trường nhập liệu thiếu nhãn (`unlabeledInputs = 0`); `0` nút/liên kết thiếu tên truy cập (`unnamedInteractive = 0`); `0` mục tiêu chạm nhỏ hơn `24x24px` (`undersizedTargets = 0`); `0` bước nhảy cấp tiêu đề (`headingOrderSkips = 0`); `0` thẻ `<img>` thiếu thuộc tính `alt`; hộp thoại hỗ trợ `.u450` mở/đóng chuẩn bằng phím `Escape` và trả tiêu điểm về nút `.u450-open`.
- **Vi phạm phát hiện mới (`BUG-QA-10`):**
  - **WCAG 2.2 AA `1.4.3 Contrast (Minimum)`:**
    - Nút `"Duyệt đổi trả / Hoàn kho"` tại `/admin/returns`: chữ `#FFFFFF` trên nền `#14B8A6` (`rgb(20, 184, 166)`) chỉ đạt tỷ lệ tương phản **`2.49:1`** (yêu cầu `>= 4.5:1`).
    - Các nút CTA chính và liên kết `"Chuyển tới nội dung chính"` ở Light Mode: chữ `#FFFFFF` trên nền `#3B82F6` (`rgb(59, 130, 246)`) chỉ đạt **`3.68:1`** (yêu cầu `>= 4.5:1`).
    - Liên kết `"Chuyển tới nội dung chính"` ở Dark Mode: chữ `#FFFFFF` trên nền `#60A5FA` (`rgb(96, 165, 250)`) chỉ đạt **`2.54:1`**.
  - **WCAG 2.2 AA `2.4.7 Focus Visible`:** Nút `.u450-open` trả về `outlineStyle: "none"` khi nhận tiêu điểm lập trình, thiếu đường viền focus rõ ràng trên mọi trạng thái bàn phím.

---

## 14. Performance testing

Số liệu đo thực tế bằng Chrome DevTools Protocol và `PerformanceObserver` trên server cục bộ (`127.0.0.1:8096`):

| Trang | TTFB (ms) | FCP (ms) | LCP (ms) | CLS | Tổng dung lượng tải | Nhận xét |
|---|---:|---:|---:|---:|---:|---|
| `/` | 9 | 56 | 56 | `0.0000` | `4,49 MB` | Tốc độ phản hồi backend rất nhanh, nhưng tổng dung lượng tài nguyên lớn |
| `/products` | 12 | 68 | 68 | `0.0000` | `4,47 MB` | `1` request lỗi lặp `javascript:alert(1)` do `BUG-QA-05` |
| `/products/macbook-pro-14-m4` | 10 | 56 | 56 | `0.0000` | `4,41 MB` | Ổn định |
| `/stores` | 7 | 52 | 52 | `0.0000` | `4,33 MB` | Ổn định |
| `/compare` | 122 | 164 | 164 | `0.0210` | `4,38 MB` | Lần biên dịch JSP đầu tiên |
| `/wishlist` | 9 | 52 | 52 | **`0.1577`** | `4,38 MB` | **Vượt ngưỡng Good CLS `0.10`** (`BUG-QA-11`) |
| `/cart` | 9 | 48 | 48 | `0.0192` | `4,35 MB` | Ổn định |
| `/checkout` | 8 | 64 | 64 | `0.0286` | `4,33 MB` | Ổn định |
| `/admin/dashboard` | 8 | 50 | 50 | `0.0000` | `4,39 MB` | Ổn định |
| `/admin/orders` | 9 | 52 | 52 | `0.0000` | `4,39 MB` | Ổn định |
| `/admin/returns` | 6 | 48 | 48 | `0.0000` | `4,39 MB` | Ổn định |

- **API latency:** `GET /api/health` đạt `9ms`, `GET /api/products/suggest?q=MacBook` đạt `43ms`.
- **Điểm nghẽn hiệu năng (`BUG-QA-11`):** Mỗi trang đều kéo `~4,33 - 4,49 MB` tài nguyên (phần lớn từ tệp font biến thiên `Material Symbols Outlined` toàn bộ bộ ký tự qua Google Fonts không subset cùng ảnh sản phẩm ngoài kích thước gốc) và `/wishlist` bị dịch chuyển bố cục `CLS = 0.1577`.

---

## 15. Cross-browser testing

| Trình duyệt | Phiên bản | Khung nhìn kiểm thử | Trang kiểm thử | Trạng thái | Ghi chú thực tế |
|---|---|---|---|---|---|
| Google Chrome | `158.0.8127.108` | `8` khung nhìn (`320x568`..`1920x1080`) | `22` trang (Public, Customer, Admin) | Đã chạy (phát hiện lỗi ứng dụng, không lỗi trình duyệt) | `0` lỗi Console/JS, `0/48` tràn ngang; phát hiện `BUG-QA-05`, `BUG-QA-10`, `BUG-QA-11` |
| Microsoft Edge | `158.0.4370.61` | `320x568`, `1024x768`, `1440x900` | `/`, `/products`, `/cart`, `/auth/login` (`12` mẫu) | Đã chạy (`9/12` sạch, `3` mẫu `/products` vỡ 1 ảnh do `BUG-QA-05`) | `0` lỗi Console, `0` tràn ngang, `bodyDisplay = flex` trên cả `12/12` mẫu |
| Mozilla Firefox | Không cài đặt | Không có | Không có | `BLOCKED: Browser not available` | Máy kiểm thử Windows hiện tại không cài Firefox |
| Apple Safari | Không hỗ trợ trên Windows | Không có | Không có | `BLOCKED: Browser not available` | Yêu cầu môi trường macOS / Playwright WebKit trên CI |

---

## 16. Bug report

Tổng cộng `12` lỗi đã được tái hiện thực tế trên môi trường test cô lập (không sửa mã nguồn).

### BUG-QA-01: Đơn hàng `COD` sau khi giao hoàn tất (`COMPLETED`) bị kẹt mãi ở trạng thái `UNPAID` và không được tính vào doanh thu

- **Module:** Admin Orders & Dashboard Revenue
- **Feature:** `F-12`, `F-25`, `F-33`
- **Route:** `/admin/orders`, `POST /admin/orders/{id}/status`, `/admin/dashboard`
- **Severity:** High
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, H2 `2.2.224` (`MODE=PostgreSQL`), cổng `8096`
- **Browser:** HTTP Client + Google Chrome `158.0.8127.108`
- **User Role:** `CUSTOMER` -> `ADMIN` / `STAFF`
- **Preconditions:** Có sản phẩm tồn kho tại `HN-01` và tài khoản khách hàng đăng nhập.
- **Steps to Reproduce:**
  1. Đăng nhập `customer@techcommerce.store`, thêm sản phẩm mã `11` (`Logitech MX Master 3S`, `2.290.000₫`) vào giỏ và đặt đơn `DELIVERY` với phương thức `COD` (tạo đơn `TC-20261207-F679292F`, ID `6`).
  2. Đăng nhập `admin@techcommerce.store`, ghi nhận doanh thu tại `/admin/dashboard` (`108.660.000₫`).
  3. Chuyển đơn `TC-20261207-F679292F` lần lượt qua `PREPARING` -> `SHIPPING` -> `COMPLETED` tại `/admin/orders`.
  4. Kiểm tra lại doanh thu tại `/admin/dashboard` và tệp `/admin/dashboard/export.csv`.
- **Expected Result:** Khi nhân viên hoặc quản trị viên bàn giao thành công đơn `COD`, giao diện cho phép xác nhận đã thu tiền mặt (`paymentStatus = PAID`) để doanh thu dashboard tăng thêm `2.290.000₫`.
- **Actual Result:** Không có bất kỳ ô chọn hay hành động nào xác nhận đã thu tiền `COD` trên `/admin/orders` (`hasConfirmPaidControl = false`). Dòng CSV ghi nhận `"TC-20261207-F679292F","HN-01","QA Repro COD","DELIVERY","COD","UNPAID","COMPLETED",2290000`, và doanh thu trên dashboard giữ nguyên `108.660.000₫`.
- **Reproducibility:** 100% (tái hiện 2/2 lần trong `PROBE-01` và `repro1_codStuckUnpaid`).
- **Evidence:** Tệp bằng chứng `scratch/full-website-qa-audit/repro-confirmed.json` (`revBefore: "108.660.000₫"`, `revAfter: "108.660.000₫"`, `csvCod: ...,"COD","UNPAID","COMPLETED",2290000`).
- **Impact:** Toàn bộ đơn hàng thanh toán khi nhận hàng (`COD`) hoàn tất bị hạch toán sai là chưa thanh toán và bị loại khỏi báo cáo doanh thu thực tế.
- **Suspected Root Cause:** [AdminUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/AdminUiController.java#L213-L228) và [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java#L1037-L1093) đã gỡ nhánh tự gán `UNPAID -> PAID` nhưng chưa bổ sung tham số `confirmCodPaid` (chỉ áp dụng cho `COD`) trên form `/admin/orders`.
- **Suggested Fix:** Bổ sung checkbox xác nhận "Đã thu tiền mặt COD" trên `admin/orders/list.jsp` và tham số tường minh `confirmCodPaid` trong `AdminUiController.updateOrderStatus` / `CommerceService.updateOrderStatus` (chỉ cho phép chuyển `UNPAID -> PAID` khi `paymentMethod == COD` và trạng thái đích là `COMPLETED`).
- **Regression Test:** Đặt đơn `COD`, chuyển tới `COMPLETED` với `confirmCodPaid=true`, khẳng định `paymentStatus == PAID` và doanh thu dashboard tăng đúng `totalAmount`; đồng thời khẳng định đơn `VNPAY` vẫn bị từ chối đánh dấu `PAID` thủ công.

---

### BUG-QA-02: Luồng thanh toán `VNPAY` tại `/checkout` không điều hướng sang cổng thanh toán và hiển thị trang thành công mà không có nút thanh toán

- **Module:** Checkout & VNPay Payment Flow
- **Feature:** `F-13`
- **Route:** `POST /checkout`, `GET /order/success`
- **Severity:** High
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client + Google Chrome `158.0.8127.108`
- **User Role:** `CUSTOMER`
- **Preconditions:** Khách hàng đăng nhập và có ít nhất `1` sản phẩm trong giỏ.
- **Steps to Reproduce:**
  1. Thêm sản phẩm `Keychron K2 Pro QMK` vào giỏ hàng.
  2. Mở `/checkout`, chọn phương thức thanh toán `VNPAY` và gửi đơn hàng.
  3. Theo dõi mã chuyển hướng `Location` và nội dung trang đích `/order/success?orderCode=...`.
- **Expected Result:** Hệ thống tạo URL thanh toán VNPay có chữ ký `vnp_SecureHash` điều hướng sang `app.vnpay.pay-url` (hoặc hiển thị nút "Thanh toán ngay qua VNPay" kèm trạng thái rõ ràng "Chưa thanh toán" nếu đang ở chế độ chờ thanh toán).
- **Actual Result:** `POST /checkout` trả `302` thẳng về `/order/success?orderCode=TC-20261207-ABF54A3C` (`redirectsToVnpay = false`), trang `/order/success` không có nút/liên kết thanh toán (`hasPayNowBtn = false`) và cũng không hiển thị cảnh báo đơn đang `UNPAID` (`showsUnpaid = false`), khiến khách hàng lầm tưởng đã thanh toán xong trong khi đơn bị treo `UNPAID` vĩnh viễn.
- **Reproducibility:** 100% (`PROBE-02`).
- **Evidence:** `full-website-qa-results.json` (`PROBE-02`: `redirectLocation: http://127.0.0.1:8096/order/success?orderCode=TC-20261207-ABF54A3C`, `redirectsToVnpay: false`, `hasPayNowBtn: false`, `showsUnpaid: false`).
- **Impact:** Khách hàng chọn thanh toán trực tuyến `VNPAY` không thể hoàn tất việc trả tiền qua giao diện website.
- **Suspected Root Cause:** [StorefrontUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java#L293-L297) luôn chuyển thẳng về `redirect:/order/success?orderCode=...` cho cả `COD` lẫn `VNPAY`, và `order/success.jsp` không phân biệt rõ trạng thái `UNPAID` của đơn `VNPAY`.
- **Suggested Fix:** Tạo URL thanh toán VNPay ký số bằng `VnpaySignatureVerifier` trong `submitCheckout` khi `paymentMethod == VNPAY` (khi đã cấu hình `tmn-code` và `hash-secret`), đồng thời hiển thị badge "Chờ thanh toán VNPay" kèm nút thanh toán lại trên `/order/success` và `/orders`.
- **Regression Test:** Kiểm tra `POST /checkout` với `paymentMethod=VNPAY` trả URL ký số hợp lệ tới `vnpay.pay-url` chứa `vnp_TxnRef`, `vnp_Amount`, `vnp_SecureHash`.

---

### BUG-QA-03: Duyệt hoặc từ chối yêu cầu đổi trả không đồng bộ trạng thái đơn cha và vẫn tính doanh thu cho đơn đã hoàn tiền/nhập kho

- **Module:** Admin Returns & Revenue Accounting
- **Feature:** `F-25`, `F-34`
- **Route:** `POST /admin/returns/{id}/decision`, `/admin/orders`, `/admin/dashboard`
- **Severity:** High
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client
- **User Role:** `CUSTOMER` -> `ADMIN` / `STAFF`
- **Preconditions:** Có đơn hàng `COMPLETED` trong hạn 7 ngày đã gửi yêu cầu đổi trả (`orders.status = RETURN_REQUESTED`).
- **Steps to Reproduce:**
  1. Tạo đơn `TC-20261207-31E524C6` (`2.590.000₫`), chuyển tới `COMPLETED`, khách gửi đổi trả (tạo phiếu ID `4`, đơn cha chuyển sang `RETURN_REQUESTED`).
  2. Quản trị viên gửi `POST /admin/returns/4/decision` với `decision=REJECTED`.
  3. Kiểm tra trạng thái đơn `TC-20261207-31E524C6` tại `/admin/dashboard/export.csv` và kiểm tra đơn mẫu `TC-20261129-004` (`27.990.000₫`, đã có phiếu `RT-2026-014` trạng thái `RESTOCKED`).
- **Expected Result:** Khi phiếu đổi trả bị `REJECTED`, đơn cha quay về `COMPLETED`; khi phiếu đổi trả được `APPROVED`/`RESTOCKED`, đơn cha chuyển sang trạng thái đã hoàn trả (`RETURNED` hoặc `REFUNDED`) và không còn tính vào doanh thu ròng.
- **Actual Result:** Sau khi `REJECTED`, đơn `TC-20261207-31E524C6` vẫn bị kẹt mãi ở trạng thái `"RETURN_REQUESTED"`. Đồng thời, đơn `TC-20261129-004` (`27.990.000₫`) dù đã `RESTOCKED` qua `RT-2026-014` vẫn ở `"PAID","COMPLETED"` và vẫn được cộng đủ `27.990.000₫` vào doanh thu dashboard (`108.660.000₫`).
- **Reproducibility:** 100% (`repro2_returnRejectBricksOrder`, `repro3_restockedOrderStillPaidInRevenue`).
- **Evidence:** `repro-confirmed.json` (`csvRetOrder: "TC-20261207-31E524C6",...,"RETURN_REQUESTED"`, `ord5Csv: "TC-20261129-004",...,"PAID","COMPLETED",27990000`).
- **Impact:** Sai lệch báo cáo tài chính (thổi phồng doanh thu bằng các đơn đã hoàn tiền) và làm treo trạng thái đơn hàng khi từ chối yêu cầu đổi trả.
- **Suspected Root Cause:** [CommerceService.decideReturn](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java#L1115-L1180) chỉ cập nhật bản ghi `ReturnRequest` mà không cập nhật `ShopOrder.status` và `ShopOrder.paymentStatus`.
- **Suggested Fix:** Trong `decideReturn`, cập nhật đồng bộ đơn cha: chuyển về `COMPLETED` nếu `REJECTED`, chuyển sang `RETURNED` và `paymentStatus = REFUNDED` nếu `APPROVED`/`RESTOCKED`; cập nhật `computeDashboardStats` loại trừ đơn `RETURNED`/`REFUNDED`.
- **Regression Test:** Bổ sung test xác nhận sau `REJECTED` đơn cha quay về `COMPLETED`, và sau `APPROVED`/`RESTOCKED` đơn cha đổi thành `RETURNED`/`REFUNDED` cùng doanh thu giảm đúng số tiền hoàn.

---

### BUG-QA-04: Truy cập `/admin/orders?selectedId=999999` hoặc `/admin/returns?selectedId=999999` trả lỗi HTTP `500 Internal Server Error`

- **Module:** Admin Orders & Admin Returns
- **Feature:** `F-33`, `F-34`
- **Route:** `GET /admin/orders?selectedId={id}`, `GET /admin/returns?selectedId={id}`
- **Severity:** Medium
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** Google Chrome `158.0.8127.108` & HTTP Client
- **User Role:** `ADMIN`, `STAFF`
- **Preconditions:** Đăng nhập tài khoản `ADMIN` hoặc `STAFF`.
- **Steps to Reproduce:**
  1. Mở trực tiếp URL `http://127.0.0.1:8096/admin/orders?selectedId=999999`.
  2. Mở trực tiếp URL `http://127.0.0.1:8096/admin/returns?selectedId=999999`.
- **Expected Result:** Hệ thống trả mã HTTP `404 Not Found` hoặc chuyển hướng về danh sách kèm thông báo không tìm thấy bản ghi.
- **Actual Result:** Cả hai route đều trả về HTTP `500 Internal Server Error` với trang `500 - Lỗi hệ thống`.
- **Reproducibility:** 100% (`PROBE-04`, `EVID-500`).
- **Evidence:** `ordersSelected999999Status=500`, `returnsSelected999999Status=500`; ảnh chụp màn hình tại `scratch/full-website-qa-audit/screenshots/bug-admin-orders-selectedId-500.png`.
- **Impact:** Mọi liên kết bookmark cũ hoặc tham số ID bị sai lệch đều đánh sập trang quản trị sang màn hình lỗi 500 và làm rác log lỗi server.
- **Suspected Root Cause:** [AdminUiController.orders](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/AdminUiController.java#L200-L211) và [AdminUiController.returns](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/AdminUiController.java#L230-L241) không bắt `IllegalArgumentException` ném ra từ `selectManageableOrder`/`selectManageableReturn`, để ngoại lệ rơi thẳng vào `GlobalExceptionHandler.handleGenericException` (`500`).
- **Suggested Fix:** Bắt `IllegalArgumentException` (hoặc trả về `404` chuẩn với `error/404`) khi `selectedId` không tồn tại.
- **Regression Test:** MockMvc gọi `GET /admin/orders?selectedId=999999` và `GET /admin/returns?selectedId=999999` khẳng định trạng thái là `404` hoặc `302`, không bao giờ là `500`.

---

### BUG-QA-05: Tạo sản phẩm cho phép lưu URI nguy hiểm `javascript:alert(1)` vào `imageUrl` và kết xuất trực tiếp vào thẻ `<img>`

- **Module:** Admin Catalog & Storefront Rendering
- **Feature:** `F-03`, `F-04`, `F-29`
- **Route:** `POST /admin/catalog/products`, `GET /products`, `GET /products/{slug}`
- **Severity:** Medium
- **Priority:** P1
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** Google Chrome `158.0.8127.108` & Microsoft Edge `158.0.4370.61`
- **User Role:** `ADMIN`
- **Preconditions:** Đăng nhập tài khoản `ADMIN`.
- **Steps to Reproduce:**
  1. Gửi `POST /admin/catalog/products` với `sku=QA-JSURI-01`, `name=QA Unsafe URL Product`, `price=1000000`, `imageUrl=javascript:alert(1)`.
  2. Mở `/products` và `/products/qa-unsafe-url-product-qajsuri01` trên Chrome và Edge.
- **Expected Result:** Backend chỉ chấp nhận URL ảnh có lược đồ `https://`, `http://` hoặc đường dẫn nội bộ `/assets/...`; từ chối ngay lược đồ `javascript:`, `data:` hoặc `vbscript:`.
- **Actual Result:** Hệ thống lưu nguyên văn `javascript:alert(1)` vào `products.image_url` (`jsUriSaved = true`), kết xuất thẻ `<img src="javascript:alert(1)">` (`rendersJsUri = true`), gây lỗi ảnh vỡ (`naturalWidth === 0`) trên cả Chrome và Edge (cùng cảnh báo lặp tài nguyên trong Network).
- **Reproducibility:** 100% (`PROBE-07`).
- **Evidence:** `full-website-qa-results.json` (`jsUriSaved: true`, `rendersJsUri: true`; Edge `brokenImages: 1` trên `/products`; Chrome `brokenImg: [{"src":"javascript:alert(1)","alt":"QA Unsafe URL Product"}]`).
- **Impact:** Vi phạm nguyên tắc vệ sinh URL đầu vào (rủi ro XSS nếu trường `imageUrl` sau này được tái sử dụng trong thuộc tính `href` hoặc sự kiện click) và gây vỡ hình ảnh sản phẩm trên toàn cửa hàng.
- **Suspected Root Cause:** [CommerceService.createProduct](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java#L877) chỉ kiểm tra `StringUtils.hasText(imageUrl)` mà không kiểm tra giao thức URL hợp lệ.
- **Suggested Fix:** Bổ sung hàm kiểm tra URL ảnh cho phép duy nhất `https://`, `http://` hoặc `/` trong `ValidationUtils` và áp dụng tại `createProduct`.
- **Regression Test:** Unit/MockMvc test gửi `imageUrl="javascript:alert(1)"` và `imageUrl="data:text/html,..."` vào `POST /admin/catalog/products`, khẳng định bị từ chối với flash error và không lưu vào DB.

---

### BUG-QA-06: Thiếu kiểm tra độ dài tối đa đầu vào trên nhiều biểu mẫu gây tràn cột DB (`VARCHAR`) và lỗi HTTP `500`

- **Module:** User Profile, Admin Stores, Admin Catalog
- **Feature:** `F-22`, `F-28`, `F-29`
- **Route:** `POST /profile/update`, `POST /admin/stores`, `POST /admin/catalog/products`
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, H2 `2.2.224` (`MODE=PostgreSQL`), cổng `8096`
- **Browser:** HTTP Client
- **User Role:** `CUSTOMER`, `ADMIN`
- **Preconditions:** Người dùng đã đăng nhập với vai trò tương ứng.
- **Steps to Reproduce:**
  1. Gửi `POST /profile/update` với `fullName` dài `200` ký tự (cột `users.full_name` giới hạn `VARCHAR(150)`).
  2. Gửi `POST /admin/stores` với `code` dài `46` ký tự (cột `stores.code` giới hạn `VARCHAR(32)`).
  3. Gửi `POST /admin/catalog/products` với `sku` dài `84` ký tự (cột `products.sku` giới hạn `VARCHAR(64)`).
- **Expected Result:** Backend từ chối sạch với thông báo lỗi định dạng/độ dài (redirect kèm flash `error` hoặc HTTP `400`).
- **Actual Result:** Cả ba thao tác đều làm phát sinh ngoại lệ cơ sở dữ liệu chưa được bắt và trả về HTTP `500 Internal Server Error` (`longNameStatus=500`, `longCodeStoreStatus=500`, `longSkuStatus=500`).
- **Reproducibility:** 100% (`PROBE-07`, `PROBE-08`, `PROBE-11`).
- **Evidence:** `full-website-qa-results.json` (`longSkuStatus: 500`, `longCodeStoreStatus: 500`, `longNameStatus: 500`).
- **Impact:** Người dùng hoặc quản trị viên dán nhầm chuỗi dài nhận màn hình lỗi 500 thay vì thông báo sửa lại dữ liệu.
- **Suspected Root Cause:** Các controller nhận `@RequestParam` thô không có `@Size` và tầng service không kiểm tra giới hạn ký tự khớp với schema SQL trước khi gọi `repository.save()`.
- **Suggested Fix:** Bổ sung kiểm tra độ dài chuỗi khớp schema (`fullName <= 150`, `store.code <= 32`, `sku <= 64`, `name <= 200`, `addressLine <= 255`) trong tầng service hoặc DTO `@Valid` + `@Size`.
- **Regression Test:** Gửi chuỗi dài vượt 1 ký tự so với giới hạn cột vào cả 3 endpoint, khẳng định trả về thông báo lỗi hợp lệ và không trả HTTP `500`.

---

### BUG-QA-07: Quản trị chi nhánh chấp nhận số điện thoại sai định dạng và tạo danh mục chấp nhận tên chỉ gồm dấu câu (`"!!!"`) sinh slug hỏng

- **Module:** Admin Stores & Admin Catalog
- **Feature:** `F-28`, `F-30`
- **Route:** `POST /admin/stores`, `POST /admin/catalog/categories`
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client
- **User Role:** `ADMIN`
- **Preconditions:** Đăng nhập tài khoản `ADMIN`.
- **Steps to Reproduce:**
  1. Gửi `POST /admin/stores` với `code=QA-ST1`, `name=Showroom QA Phone`, `phone=not-a-phone-abc`.
  2. Gửi `POST /admin/catalog/categories` với `name=!!!`.
- **Expected Result:** Từ chối số điện thoại không đúng định dạng ở chi nhánh và từ chối tên danh mục không có ký tự chữ/số hợp lệ.
- **Actual Result:** Chi nhánh lưu thành công chuỗi `"not-a-phone-abc"` vào DB và hiển thị ra `/admin/stores` (`acceptedBadPhone = true`); danh mục `"!!!"` được tạo thành công (`createdPunctCat = true`) với slug bị rút gọn thành `"-"`.
- **Reproducibility:** 100% (`PROBE-08`, `PROBE-12`).
- **Evidence:** `full-website-qa-results.json` (`acceptedBadPhone: true`, `createdPunctCat: true`).
- **Impact:** Dữ liệu liên hệ showroom sai định dạng hiển thị trực tiếp tới khách hàng và phát sinh đường dẫn lọc `/products?category=-` khó hiểu/dễ đụng độ slug.
- **Suspected Root Cause:** [CommerceService.saveStore](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java#L821-L835) chưa gọi `ValidationUtils` kiểm tra SĐT/tổng đài; [CommerceService.createCategory](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java#L900-L911) không chuẩn hóa dấu tiếng Việt và không kiểm tra slug rỗng/toàn dấu gạch ngang.
- **Suggested Fix:** Áp dụng kiểm tra SĐT/tổng đài Việt Nam (`^0\d{9,10}$` hoặc `^1[89]00\d{4,6}$`) tại `saveStore`; chuẩn hóa Unicode `NFD` bỏ dấu tiếng Việt khi sinh slug và từ chối nếu phần chữ-số rỗng.
- **Regression Test:** Kiểm tra `saveStore` từ chối `"not-a-phone-abc"` và `createCategory` từ chối `"!!!"` cũng như sinh slug sạch cho `"Đồ chơi công nghệ"`.

---

### BUG-QA-08: Thông báo thành công sai sự thật (silent no-op) khi thao tác ID không tồn tại trên sổ địa chỉ và giỏ hàng

- **Module:** User Profile Addresses & Storefront Cart
- **Feature:** `F-10`, `F-24`
- **Route:** `POST /profile/addresses/{id}/default`, `POST /profile/addresses/{id}/delete`, `POST /cart/add`
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client
- **User Role:** `GUEST`, `CUSTOMER`
- **Preconditions:** Đăng nhập `customer@techcommerce.store` cho sổ địa chỉ; phiên bất kỳ cho giỏ hàng.
- **Steps to Reproduce:**
  1. Gửi `POST /profile/addresses/999999/default` và `POST /profile/addresses/999999/delete` với CSRF hợp lệ.
  2. Gửi `POST /cart/add` với `productId=999999&quantity=1` và với `productId=1&quantity=-5`.
- **Expected Result:** Không thay đổi dữ liệu và hiển thị thông báo lỗi đỏ cho người dùng biết bản ghi không tồn tại hoặc số lượng không hợp lệ.
- **Actual Result:** Cả bốn yêu cầu đều không làm gì trong DB/session nhưng vẫn hiển thị thông báo thành công màu xanh (`"Đã cập nhật địa chỉ mặc định."`, `"Đã xóa địa chỉ."`, `"Đã thêm sản phẩm vào giỏ hàng."`).
- **Reproducibility:** 100% (`PROBE-05`, `PROBE-06`).
- **Evidence:** `full-website-qa-results.json` (`PROBE-05`: `defShowsSuccess: true, delShowsSuccess: true`; `PROBE-06`: `fakeShowsSuccess: true, negShowsSuccess: true`).
- **Impact:** Gây nhầm lẫn cho người dùng khi bấm vào sản phẩm vừa bị ẩn hoặc thao tác trên địa chỉ đã xóa ở tab khác.
- **Suspected Root Cause:** [UserController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserController.java#L142-L162) bỏ qua giá trị `boolean` trả về từ `addressService`; [StorefrontUiController.addToCart](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java#L190-L198) gọi `commerceService.addToCart` kiểu `void` rồi luôn gắn flash `message` thành công.
- **Suggested Fix:** Kiểm tra giá trị trả về `boolean` ở cả hai controller và gắn `ra.addFlashAttribute("error", ...)` khi thao tác không tìm thấy mục tiêu hoặc số lượng `<= 0`.
- **Regression Test:** MockMvc gọi `/profile/addresses/999999/delete` và `/cart/add` với `productId=999999`, khẳng định flash attribute `error` tồn tại và không có flash `message`.

---

### BUG-QA-09: Trang `/auth/reset-password` không kiểm tra hiệu lực token khi mở trang và trộn chung lỗi mật khẩu ngắn với lỗi hết hạn token

- **Module:** Authentication (Password Reset)
- **Feature:** `F-20`
- **Route:** `GET /auth/reset-password`, `POST /auth/reset-password`
- **Severity:** Low
- **Priority:** P2
- **Environment:** Spring Boot `3.3.5`, cổng `8096`
- **Browser:** HTTP Client + Google Chrome `158`
- **User Role:** `GUEST`
- **Preconditions:** Không cần đăng nhập.
- **Steps to Reproduce:**
  1. Mở `GET /auth/reset-password?token=invalid-fake-token-123`.
  2. Xem xử lý tại [PasswordResetService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/PasswordResetService.java#L72) và [UserController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserController.java#L64-L69): gửi mật khẩu mới `< 8` ký tự kèm một token hợp lệ.
- **Expected Result:** Khi mở `GET /auth/reset-password` bằng token sai hoặc đã hết hạn, giao diện cảnh báo ngay thay vì bắt người dùng nhập mật khẩu mới; khi gửi mật khẩu `< 8` ký tự, báo lỗi riêng `"Mật khẩu mới phải từ 8 ký tự trở lên."`.
- **Actual Result:** `GET /auth/reset-password?token=invalid-fake-token-123` trả `200` và hiển thị đầy đủ form đổi mật khẩu không có cảnh báo (`showsFormNoWarning = true`); trên `POST`, nhánh `newPassword.length() < 8` trả về cùng giá trị `false` như token hết hạn nên `UserController` báo sai nguyên nhân (`"Liên kết đặt lại mật khẩu không hợp lệ hoặc đã hết hạn 15 phút."`).
- **Reproducibility:** 100% (`PROBE-09` + đối chiếu mã nguồn `UserController.java#L59-L69` và `PasswordResetService.java#L72`).
- **Evidence:** `full-website-qa-results.json` (`PROBE-09`: `getStatus: 200`, `showsFormNoWarning: true`).
- **Impact:** Gây khó hiểu cho người dùng khi nhập mật khẩu ngắn (tưởng link email vừa nhận bị hỏng nên phải xin gửi lại email mới).
- **Suspected Root Cause:** `UserController.resetPasswordPage` không kiểm tra `token` trước khi render view, và `handleResetPassword` không kiểm tra `newPassword.length() < 8` trước khi gọi `passwordResetService.resetPassword`.
- **Suggested Fix:** Bổ sung hàm `isTokenValid(token)` trên `PasswordResetService` để kiểm tra ngay ở `GET`, và kiểm tra `newPassword.length() < 8` tách biệt ngay trong `UserController.handleResetPassword`.
- **Regression Test:** MockMvc gửi token hợp lệ kèm mật khẩu `"12345"` tới `POST /auth/reset-password`, khẳng định model chứa thông báo yêu cầu tối thiểu 8 ký tự và token chưa bị đánh dấu `usedAt`.

---

### BUG-QA-10: Vi phạm độ tương phản màu WCAG 2.2 AA (`1.4.3`) trên nút nền đặc ở cả Light Mode và Dark Mode

- **Module:** UI/UX & Accessibility
- **Feature:** `F-34`, `F-37`
- **Route:** `/`, `/stores`, `/admin/returns`, `/admin/dashboard` (và các trang dùng nút `.bg-primary` / `.bg-teal-500`)
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Google Chrome `158.0.8127.108`, cổng `8096`
- **Browser:** Google Chrome `158.0.8127.108`
- **User Role:** `GUEST`, `CUSTOMER`, `ADMIN`
- **Preconditions:** Mở ứng dụng ở Light Mode và chuyển sang Dark Mode qua nút `.u447-b`.
- **Steps to Reproduce:**
  1. Mở `/admin/returns` ở Light Mode, đo độ tương phản nút `"Duyệt đổi trả / Hoàn kho"` (`#FFFFFF` trên `#14B8A6`).
  2. Mở `/stores` ở Light Mode, đo độ tương phản nút `"Xem sản phẩm"` và liên kết `"Chuyển tới nội dung chính"` (`#FFFFFF` trên `#3B82F6`).
  3. Bật Dark Mode trên `/` và đo liên kết `"Chuyển tới nội dung chính"` (`#FFFFFF` trên `#60A5FA`), đồng thời đo `outlineStyle` trên nút `.u450-open` khi focus.
- **Expected Result:** Toàn bộ văn bản nút và liên kết cỡ thường đạt tỷ lệ tương phản tối thiểu `4.5:1` theo WCAG 2.2 AA (`1.4.3`), và mọi phần tử nhận focus có chỉ báo đường viền rõ ràng (`2.4.7`).
- **Actual Result:**
  - Nút `"Duyệt đổi trả / Hoàn kho"` (`#FFFFFF` / `#14B8A6`): **`2.49:1`** (không đạt `4.5:1`).
  - Nút xanh dương chính & skip-link ở Light Mode (`#FFFFFF` / `#3B82F6`): **`3.68:1`** (không đạt `4.5:1`).
  - Skip-link ở Dark Mode (`#FFFFFF` / `#60A5FA`): **`2.54:1`** (không đạt `4.5:1`).
  - Nút `.u450-open`: `outlineStyle: "none"` khi focus lập trình.
- **Reproducibility:** 100% trên toàn bộ `22` trang Light Mode và `6` trang Dark Mode.
- **Evidence:** `full-website-qa-results.json` (`pageAudits` và `darkModeAudits` trích xuất trực tiếp từ `getComputedStyle`).
- **Impact:** Giảm khả năng đọc rõ nhãn nút đối với người dùng thị lực kém hoặc xem màn hình dưới ánh sáng mạnh.
- **Suspected Root Cause:** Chọn tông màu sáng (`#14B8A6` teal-500, `#3B82F6` blue-500, `#60A5FA` blue-400) làm nền cho chữ trắng thay vì tông đậm hơn (`#0F766E` teal-700 = `5.4:1`, `#1D4ED8` blue-700 = `6.7:1`).
- **Suggested Fix:** Đổi màu nền nút chữ trắng sang `#1D4ED8` / `#0F766E` (hoặc dùng chữ tối `#0F172A` trên nền xanh sáng ở Dark Mode) và thêm quy tắc `:focus-visible` có `outline: 2px solid` cho `.u450-open`.
- **Regression Test:** Chạy lại kiểm toán độ tương phản DOM trên cả Light và Dark Mode khẳng định mọi nút nền đặc đạt `>= 4.5:1`.

---

### BUG-QA-11: Dịch chuyển bố cục vượt ngưỡng tốt (`CLS = 0.1577`) trên `/wishlist` và dung lượng tải mỗi trang cao (`~4,4 MB`)

- **Module:** Performance & Core Web Vitals
- **Feature:** `F-08` và các trang sử dụng `web.jsp` / `admin.jsp`
- **Route:** `/wishlist` và toàn bộ trang giao diện
- **Severity:** Low
- **Priority:** P3
- **Environment:** Google Chrome `158.0.8127.108`, cổng `8096`
- **Browser:** Google Chrome `158.0.8127.108`
- **User Role:** `CUSTOMER`, `GUEST`
- **Preconditions:** Đăng nhập `customer@techcommerce.store` (có `3` sản phẩm trong danh sách yêu thích).
- **Steps to Reproduce:**
  1. Truy cập `/wishlist` trên Chrome với `PerformanceObserver` theo dõi `layout-shift` và `Network.responseReceived`.
  2. Ghi nhận chỉ số `CLS` và tổng `encodedDataLength` của các tài nguyên tải về.
- **Expected Result:** `CLS <= 0.10` theo chuẩn Core Web Vitals mức Good và dung lượng tải trung bình mỗi trang tối ưu (không tải nguyên bộ phông biểu tượng hàng megabyte).
- **Actual Result:** Trang `/wishlist` ghi nhận `CLS = 0.1577` (mức Needs Improvement), và mọi trang đều tải khoảng `4,33 - 4,49 MB` (chủ yếu do font biến thiên `Material Symbols Outlined` chưa lọc icon cùng ảnh sản phẩm ngoài chưa khai báo `width`/`height` cố định).
- **Reproducibility:** 100% (`pageAudits`).
- **Evidence:** `full-website-qa-results.json` (`/wishlist`: `cls: 0.1577, totalBytes: 4382444`; `/`: `totalBytes: 4495020`).
- **Impact:** Tăng thời gian tải trên mạng di động 4G và gây giật khung hình khi tải ảnh/phông chữ trên trang yêu thích.
- **Suspected Root Cause:** Thẻ `<img>` chưa đặt `width`/`height` cố định theo tỷ lệ khung ảnh và liên kết Google Fonts tải toàn bộ dải glyph `Material Symbols Outlined` thay vì chỉ lọc các tên icon dự án dùng (`&icon_names=...`).
- **Suggested Fix:** Bổ sung `width`/`height` hoặc `aspect-ratio` cố định cho thẻ ảnh trong `compare-wishlist.jsp`, đồng thời thêm tham số `&icon_names=...` (hoặc chuyển sang SVG inline) cho Material Symbols để giảm dung lượng font từ vài MB xuống `< 30 KB`.
- **Regression Test:** Đo lại Chrome CDP trên `/wishlist` khẳng định `CLS < 0.05` và tổng dung lượng tải trang giảm xuống `< 1,5 MB`.

---

### BUG-QA-12: Lỗi cấu hình Nginx production, thiếu cờ `Secure` trên cookie chi nhánh và thiếu cổng chất lượng CI/CD

- **Module:** DevOps, Nginx Reverse Proxy & CI/CD Security
- **Feature:** `F-06` và hạ tầng triển khai
- **Route:** [default.conf](file:///E:/TechCommerce/docker/nginx/default.conf), [StoreController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/store/StoreController.java), [ci.yml](file:///E:/TechCommerce/.github/workflows/ci.yml), [cd.yml](file:///E:/TechCommerce/.github/workflows/cd.yml), [pom.xml](file:///E:/TechCommerce/pom.xml)
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Cấu hình repository tại nhánh `fix/full-qa-bugfix`
- **Browser:** Không áp dụng (kiểm toán cấu hình hạ tầng & header cookie trên cổng `8096`)
- **User Role:** Hạ tầng hệ thống
- **Preconditions:** Đọc trực tiếp tệp cấu hình production và phản hồi `Set-Cookie` của `/stores/select`.
- **Steps to Reproduce:**
  1. Kiểm tra dòng `14-17`, dòng `12` và dòng `43-48` trong [docker/nginx/default.conf](file:///E:/TechCommerce/docker/nginx/default.conf).
  2. Kiểm tra phản hồi `Set-Cookie` từ `GET /stores/select?code=HN-01` và mã nguồn [StoreController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/store/StoreController.java#L44-L49).
  3. Kiểm tra [ci.yml](file:///E:/TechCommerce/.github/workflows/ci.yml), [cd.yml](file:///E:/TechCommerce/.github/workflows/cd.yml#L66) và [pom.xml](file:///E:/TechCommerce/pom.xml#L155-L174).
- **Expected Result:** Nginx production chỉ trỏ vào container `app:8080`, áp dụng đầy đủ rate-limit cho `/auth/login`, giữ nguyên header bảo mật trên `/assets/`, cookie tôn trọng `app.cookie-secure`, CI có `concurrency` + cổng ngưỡng JaCoCo + upload artifact và CD dùng `--password-stdin`.
- **Actual Result:**
  1. `upstream techcommerce_app` trong Nginx production ưu tiên `host.docker.internal:8080` trước `app:8080 backup`, khiến bất kỳ tiến trình local nào mở cổng `8080` trên máy chủ Windows sẽ chiếm quyền xử lý lưu lượng thật của `techcommerce.store`.
  2. Vùng giới hạn tốc độ `interaction_limit` khai báo ở dòng `12` nhưng không gắn vào `location` nào; khối `location /assets/` đặt `add_header Cache-Control` làm Nginx ghi đè mất các header `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`.
  3. Cookie `SELECTED_STORE_ID` không đọc cấu hình `app.cookie-secure` để bật cờ `Secure` trên HTTPS production.
  4. `ci.yml` thiếu khối `concurrency`, thiếu upload artifact báo cáo test/JaCoCo, cấp quyền `write` ở mức toàn workflow thay vì từng job; `pom.xml` chưa cấu hình goal `jacoco:check`; `cd.yml` dòng `66` truyền token qua tham số `-p` thay vì `--password-stdin`.
- **Reproducibility:** 100% (xác minh trực tiếp trong mã cấu hình và `SEC-02` `storeCookieFlags`).
- **Evidence:** [default.conf](file:///E:/TechCommerce/docker/nginx/default.conf#L11-L48), [StoreController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/store/StoreController.java#L44-L49), [cd.yml](file:///E:/TechCommerce/.github/workflows/cd.yml#L66).
- **Impact:** Nguy cơ định tuyến nhầm lưu lượng production sang server phát triển cục bộ trên cùng máy chủ, mất bảo vệ rate-limit cho endpoint đăng nhập và thiếu chốt chặn tự động nếu độ phủ test tụt giảm trên PR.
- **Suspected Root Cause:** Giữ lại cấu hình debug local (`host.docker.internal:8080`) trong tệp Nginx production và chưa hoàn thiện cấu hình quality gate trong Maven/GitHub Actions.
- **Suggested Fix:** Đổi `upstream techcommerce_app` trong Nginx production chỉ giữ `server app:8080;`, gắn `interaction_limit` cho `/auth/login` và `/products/.*/questions`, lặp lại header bảo mật trong `location /assets/`, tiêm `@Value("${app.cookie-secure:false}")` vào `StoreController`, thêm `jacoco:check` + `concurrency` + `upload-artifact` vào CI và dùng `--password-stdin` trong `cd.yml`.
- **Regression Test:** Kiểm tra lại trong `DevOpsAndSeederTest` khẳng định `default.conf` không ưu tiên `host.docker.internal:8080` và `cd.yml` không dùng `docker login -p`.

---

## 17. Coverage analysis

### 17.1. Thống kê độ phủ chức năng theo module

Công thức: `Functional Coverage = Số chức năng đã thực thi kiểm thử / Tổng số chức năng đã khám phá x 100%`

- **Tổng số chức năng khám phá:** `42`
- **Đã thực thi kiểm thử thực tế:** `39` (`39 / 42 = 92,9%`)
- **Đạt (`PASS`):** `26`
- **Không đạt (`FAIL`):** `13`
- **Bị chặn bởi môi trường ngoài (`BLOCKED`):** `3` (`F-21` Google OAuth2 thật, `F-41` Cloudinary, `F-42` WebSocket `/ws`; lưu ý `F-14` và `F-18` đã kiểm thử thành công trên môi trường nội bộ nhưng phần cổng VNPay/SMTP thật bị chặn ngoài)
- **Chưa kiểm thử (`NOT TESTED`):** `0`

| Module | Tổng chức năng | Đã kiểm thử | PASS | FAIL | BLOCKED | NOT TESTED |
|---|---:|---:|---:|---:|---:|---:|
| Storefront | 8 | 8 | 7 | 1 | 0 | 0 |
| Cart & Checkout | 6 | 6 | 4 | 2 | 0 | 0 |
| Customer Orders | 2 | 2 | 2 | 0 | 0 | 0 |
| Authentication | 5 | 4 | 3 | 1 | 1 | 0 |
| User Profile | 3 | 3 | 1 | 2 | 0 | 0 |
| Admin Dashboard & Users | 3 | 3 | 2 | 1 | 0 | 0 |
| Admin Stores, Catalog, Inventory & Vouchers | 5 | 5 | 2 | 3 | 0 | 0 |
| Admin Orders, Returns & Support | 4 | 4 | 2 | 2 | 0 | 0 |
| Platform, UX & Integrations | 6 | 4 | 3 | 1 | 2 | 0 |
| **Tổng cộng** | **42** | **39 (92,9%)** | **26** | **13** | **3** | **0** |

### 17.2. Phân tách các chiều độ phủ (Coverage dimensions)

- **Route coverage:** `48 / 49` tuyến đã thực thi (`98,0%`; chỉ còn `/oauth2/authorization/google` bị `BLOCKED`).
- **Feature coverage:** `39 / 42` (`92,9%`).
- **Role coverage:** `4 / 4` vai trò (`Guest`, `CUSTOMER`, `STAFF`, `ADMIN` = `100%`).
- **Browser coverage:** `2 / 4` trình duyệt (`Chrome 158`, `Edge 158` = `50%`; `Firefox` và `Safari` bị `BLOCKED`).
- **Code coverage (JaCoCo đo trực tiếp từ `target/site/jacoco/jacoco.csv`):**

| Package | Line Coverage | Branch Coverage | Đánh giá khoảng trống |
|---|---|---|---|
| `com.techcommerce.auth` | `748 / 847` (`88,3%`) | `263 / 359` (`73,3%`) | Mức tốt |
| `com.techcommerce.config` | `194 / 225` (`86,2%`) | `32 / 58` (`55,2%`) | Thiếu nhánh cấu hình OAuth2 thật |
| `com.techcommerce.common.error` | `39 / 46` (`84,8%`) | `8 / 14` (`57,1%`) | Tốt, cần thêm test nhánh `selectedId` 404 |
| `com.techcommerce.common.validation` | `9 / 11` (`81,8%`) | `5 / 8` (`62,5%`) | Cần mở rộng kiểm tra URL và độ dài |
| `com.techcommerce.store` | `48 / 60` (`80,0%`) | `16 / 22` (`72,7%`) | Tốt |
| `com.techcommerce.commerce` | `1.100 / 1.458` (`75,4%`) | `369 / 726` (`50,8%`) | Độ phủ nhánh còn thấp (`50,8%`) trên vùng rủi ro CRITICAL |
| `com.techcommerce.common` | `199 / 301` (`66,1%`) | `32 / 82` (`39,0%`) | Thấp nhất ở `AdminUiController` (`39,0%` nhánh) |
| `com.techcommerce.common.mail` | `114 / 116` (`98,3%`) | `7 / 10` (`70,0%`) | Cao |
| `com.techcommerce.common.event` | `0 / 4` (`0,0%`) | `N/A` | Các lớp sự kiện chưa được sử dụng |
| **Toàn dự án** | **`2.452 / 3.073` (`79,8%`)** | **`732 / 1.279` (`57,2%`)** | Cần nâng độ phủ nhánh ở `commerce` và `common` lên `>= 75%` |

---

## 18. Blocked / Not tested

Các hạng mục dưới đây không được tính vào `PASS` do thiếu môi trường hoặc chưa được cài đặt hoàn chỉnh trong hệ thống:

1. **Mozilla Firefox (Gecko) & Apple Safari (WebKit):** `BLOCKED: Browser not available` trên máy chủ kiểm thử Windows hiện tại.
2. **Đăng nhập Google OAuth2 với máy chủ Google thật (`F-21`):** `BLOCKED` do chạy trên hồ sơ test cô lập không nạp khóa OAuth2 thật (luồng xử lý token nội bộ đã kiểm chứng qua `OAuth2SuccessHandlerTest`).
3. **Giao dịch thực tế qua cổng VNPay Sandbox từ xa (`F-14` phần tích hợp ngoài):** `BLOCKED` do chưa nối bước chuyển hướng merchant sang `sandbox.vnpayment.vn` và chưa có khóa merchant test thật.
4. **Gửi thư qua máy chủ SMTP bên ngoài (`F-18`, `F-20` phần vận chuyển thư):** `BLOCKED` trong profile `test` (thư được kiểm chứng qua bộ đệm `EmailService`).
5. **Tải ảnh lên Cloudinary (`F-41`) và Chat thời gian thực WebSocket `/ws` (`F-42`):** `BLOCKED` vì ứng dụng mới khai báo dependency trong `pom.xml` / route proxy trong Nginx nhưng chưa có controller hay giao diện thực thi.

---

## 19. Recommendations

Thứ tự ưu tiên khuyến nghị bàn giao cho đội Developer:

1. **Ưu tiên `P1` (Chặn phát hành, cần xử lý ngay):**
   - Hoàn thiện luồng xác nhận thu tiền mặt `COD` trên `/admin/orders` để đơn `COD` hoàn tất chuyển sang `PAID` và hạch toán đúng doanh thu (`BUG-QA-01`).
   - Hoàn thiện bước tạo URL thanh toán VNPay ký số hoặc nút thanh toán lại cùng cảnh báo trạng thái `UNPAID` rõ ràng cho đơn `VNPAY` (`BUG-QA-02`).
   - Đồng bộ `ShopOrder.status` và `ShopOrder.paymentStatus` trong `CommerceService.decideReturn`, đồng thời loại đơn đã hoàn tiền khỏi doanh thu (`BUG-QA-03`).
   - Xử lý sạch `selectedId` không tồn tại trên `/admin/orders` và `/admin/returns` để trả `404` thay vì `500` (`BUG-QA-04`).
   - Chặn các lược đồ URL không an toàn (`javascript:`, `data:`) tại `CommerceService.createProduct` (`BUG-QA-05`).
2. **Ưu tiên `P2` (Ổn định dữ liệu, UX, Accessibility & Hạ tầng):**
   - Bổ sung kiểm tra độ dài tối đa khớp cột DB trên mọi form nhập liệu (`BUG-QA-06`), kiểm tra SĐT chi nhánh và chuẩn hóa slug danh mục tiếng Việt (`BUG-QA-07`).
   - Kiểm tra kết quả `boolean` khi xóa/đặt mặc định địa chỉ và thêm giỏ hàng để không hiện thông báo xanh sai sự thật (`BUG-QA-08`), tách rõ kiểm tra token và độ dài mật khẩu ở `/auth/reset-password` (`BUG-QA-09`).
   - Điều chỉnh màu nền nút đặc sang tông đậm đạt tương phản `>= 4.5:1` ở cả Light và Dark Mode (`BUG-QA-10`).
   - Gỡ `host.docker.internal:8080` khỏi `docker/nginx/default.conf`, áp dụng `interaction_limit`, gắn `Secure` cho cookie chi nhánh trên production và thêm `jacoco:check` + `concurrency` + `--password-stdin` vào CI/CD (`BUG-QA-12`).
3. **Ưu tiên `P3` (Tối ưu hiệu năng & mở rộng bao phủ):**
   - Khai báo `width`/`height` cho ảnh sản phẩm trên `/wishlist` để đưa `CLS` về `< 0.05` và lọc subset `icon_names` cho Material Symbols nhằm giảm tải trang từ `~4,4 MB` xuống `< 1,5 MB` (`BUG-QA-11`).
   - Bổ sung job Playwright chạy 3 engine `chromium`, `firefox`, `webkit` trên GitHub Actions CI để khép kín độ phủ trình duyệt.

---

## 20. Final QA verdict

- **Kết luận cuối cùng:** **FAIL**
- **Lý do:** Dù bộ test tự động (`63/63 PASS`), phân quyền RBAC (`18/18 PASS`) và bố cục responsive trên `8` khung nhìn (`48/48 PASS`) đều đạt kết quả tốt, phiên kiểm toán độc lập vẫn phát hiện và tái hiện được **`3` lỗi mức `High (P1)`** nằm ngay tại các luồng cốt lõi của website thương mại điện tử:
  1. Đơn `COD` giao thành công không thể đánh dấu `PAID` và bị loại khỏi báo cáo doanh thu (`BUG-QA-01`).
  2. Khách hàng chọn `VNPAY` bị đưa thẳng sang trang đặt hàng thành công mà không có bước thanh toán (`BUG-QA-02`).
  3. Duyệt hoặc từ chối đổi trả làm lệch trạng thái đơn cha và vẫn tính doanh thu cho đơn đã hoàn tiền (`BUG-QA-03`).
- Hệ thống cần khắc phục ít nhất nhóm lỗi `P1` (`BUG-QA-01` đến `BUG-QA-05`) cùng lỗi định tuyến Nginx production (`BUG-QA-12`), bổ sung regression test tương ứng rồi thực hiện tái kiểm thử trước khi nâng đánh giá lên `PASS` hoặc `PASS WITH WARNINGS`.
