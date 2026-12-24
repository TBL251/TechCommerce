# Danh sách tác vụ triển khai: TechCommerce

Tài liệu kiến trúc và phân công chi tiết: [plan.md](file:///e:/TechCommerce/tasks/plan.md)

Quy ước người phụ trách:
- `[TV1]` (`Tam`) Tech Lead, Auth, Layout & DevOps
- `[TV2]` (`KhoaMai25`) Chuỗi cửa hàng, Catalog, Tồn kho, Voucher & Tiện ích chọn mua
- `[TV3]` (`baohuy110506`) Giỏ hàng, Đặt hàng, Quản lý đơn, Hoàn trả & VNPay
- `[TV4]` (`huynhvietchung`) WebSocket Realtime, Chat, Đánh giá, Q&A & Báo cáo

## Bảng tổng hợp tiến độ theo từng thành viên (cập nhật 24/12/2026, commit `0419258`)

- Hạ tầng live: `https://techcommerce.store` (Cloudflare Named Tunnel + Nginx + Supabase PostgreSQL 17, Flyway `V1`..`V11`, 21 bảng nghiệp vụ).
- Kiểm thử & QA: `163` tests trên `37` lớp test (đủ TV1, TV2, TV3, TV4 + QA V5 & remediation hardening), JaCoCo vượt ngưỡng kiểm tra, hoàn thành 5 vòng kiểm thử QA (`docs/qa/FULL-WEBSITE-QA-REPORT-V5-2026-12-22.md`) và lưu trữ toàn bộ báo cáo kiểm toán/triển khai tại `docs/reports/`.

| Thành viên | Commit trên `develop` | Task đã xong | Task xong lõi / còn backlog | Công việc còn lại cần hoàn tất | Tiến độ |
|---|---|---|---|---|---|
| `[TV1]` `Tam` | 129 | Task 1, 2, 3, 4, 19, 20 | Task 21 (xong nền tảng + QA V1–V5 + hardening) | Diễn tập bật máy dự phòng TV2 | 100% |
| `[TV2]` `KhoaMai25` | 21 | Task 5, 6, 7, 8, 9 | — | Đã hoàn tất toàn bộ (`CloudinaryService`, Flyway `V6`/`V10`/`V11`, bộ lọc accordion, so sánh cùng danh mục + khay nổi, `RECENTLY_VIEWED`, `StockRestockedEvent`) | 100% |
| `[TV3]` `baohuy110506` | 10 | Task 10, 11, 13, 14 | Task 12 | Đã hoàn tất code & test IPN `/api/payments/vnpay/ipn`, hủy đơn, mua lại và `V8` `status_history_json`. Còn đăng ký IPN URL & kiểm thử VNPay Sandbox thật trên production | ~95% |
| `[TV4]` `huynhvietchung` / `Chun` | 25 | Task 15, 16, 17, 18 | — | Đã hoàn tất toàn bộ (WebSocket STOMP `/ws` + JWT + `V7` `notifications`, chat realtime 2 chiều, `reviews` kèm ảnh Cloudinary & biểu đồ % sao, Q&A, Dashboard 6 KPI + SVG + CSV) | 100% |

---

## Giai đoạn 1: Nền tảng, Layout & Xác thực

### Task 1: Khởi tạo dự án Spring Boot 3 (WAR), PostgreSQL 16, Flyway `V1` và Docker Compose local `[TV1]`

**Mô tả:** Tạo khung dự án Maven đóng gói `war` chạy được JSP trên Embedded Tomcat, bật `@EnableAsync`, `@EnableScheduling`, `@EnableCaching`, đặt `spring.jpa.open-in-view=false`, cấu hình kết nối PostgreSQL 16 và Mailpit (test SMTP local) qua Docker Compose, tạo Flyway migration `V1` (`stores`, `users` kèm cột `auth_provider`/`provider_id`, `password_hash` nullable và cột chống thử sai mật khẩu, `password_reset_tokens`, `refresh_tokens`, `user_addresses` cùng các Index tra cứu chính), cùng các hợp đồng dùng chung trong `common/` (`DomainEvents` và interface `GuestCartMerger`).

**Tiêu chí nghiệm thu:**
- [x] Chạy `docker compose up -d` khởi động được PostgreSQL 16 + Mailpit và ứng dụng áp dụng `V1__init_stores_and_users.sql` không lỗi.
- [x] Trang kiểm thử `/health-jsp` trả về HTTP 200, không truy vấn DB và render đúng thẻ JSTL `<c:out>` khi chạy cả `mvn spring-boot:run` lẫn `java -jar target/*.war`.
- [x] Có sẵn `.env.example` (đủ khóa mẫu DB, JWT, Cloudinary, VNPay, SMTP, Google OAuth2, Cloudflare Tunnel), `application-dev.yml`, `application-prod.yml` (HikariCP `minimum-idle=0` cho Neon, không commit bí mật thật).

**Kiểm chứng:**
- [x] Tests pass: `mvn test`
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: chạy `java -jar target/techcommerce-*.war` và mở `http://localhost:8080/health-jsp`.

**Phụ thuộc:** Không có.

**File dự kiến chạm tới:**
- `pom.xml`
- `docker-compose.yml`
- `src/main/resources/application.yml`
- `src/main/resources/db/migration/V1__init_stores_and_users.sql`
- `src/main/java/com/techcommerce/common/event/DomainEvents.java`

**Quy mô ước tính:** Medium (5 files)

---

### Task 2: Cấu hình SiteMesh 3.2 và khung giao diện Bootstrap 5 `[TV1]`

**Mô tả:** Đăng ký `ConfigurableSiteMeshFilter` tương thích Jakarta EE cho Spring Boot 3, xây dựng 3 layout decorator bằng Bootstrap 5: `web.jsp` (header có ô chọn chi nhánh, ô tìm kiếm kèm vùng dropdown gợi ý, nút So sánh/Yêu thích/Giỏ hàng, menu tài khoản, footer), `admin.jsp` (sidebar quản trị phân vùng theo quyền), `auth.jsp` (khung đăng nhập/đăng ký/quên mật khẩu), cùng `GlobalExceptionHandler` và trang lỗi chuẩn (`403.jsp`, `404.jsp`, `500.jsp`).

**Tiêu chí nghiệm thu:**
- [x] Trang khách (`/`, `/products/**`) tự động ghép layout `web.jsp`; trang quản trị (`/admin/**`, `/staff/**`) ghép `admin.jsp`; `/auth/**` ghép `auth.jsp`.
- [x] Đường dẫn `/api/**`, `/ws/**`, `/assets/**` được loại trừ khỏi SiteMesh và trả về JSON/tài nguyên nguyên bản; lỗi `403`/`404`/`500` hiển thị trang lỗi tiếng Việt gọn thay vì Whitelabel Error Page (riêng `/api/**` trả JSON lỗi).
- [x] Giao diện hiển thị gọn trên cả desktop và màn hình di động (Bootstrap navbar collapse).

**Kiểm chứng:**
- [x] Tests pass: `mvn test -Dtest=SiteMeshConfigTest`
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: kiểm tra view-source trang `/` và `/admin` xác nhận `<sitemesh:write property='body'/>` hoạt động đúng, gọi `/api/health` trả JSON không dính HTML.

**Phụ thuộc:** Task 1

**File dự kiến chạm tới:**
- `src/main/java/com/techcommerce/config/SiteMeshConfig.java`
- `src/main/webapp/WEB-INF/decorators/web.jsp`
- `src/main/webapp/WEB-INF/decorators/admin.jsp`
- `src/main/webapp/WEB-INF/decorators/auth.jsp`
- `src/main/webapp/assets/css/main.css`

**Quy mô ước tính:** Medium (5 files)

---

### Task 3: Xác thực Spring Security 6 + JWT (Access + Refresh Token), Google OAuth2, CSRF và chống thử sai mật khẩu `[TV1]`

**Mô tả:** Cài đặt `JwtService` (Access Token 20 phút + Refresh Token 7 ngày lưu bản băm SHA-256 trong `refresh_tokens`), `JwtAuthenticationFilter` đọc cookie `ACCESS_TOKEN` (fallback header `Bearer`) và tự xoay vòng khi có `REFRESH_TOKEN` hợp lệ chưa bị thu hồi. Tích hợp đăng nhập nhanh bằng Google qua `spring-boot-starter-oauth2-client` + `OAuth2AuthenticationSuccessHandler` (xác nhận `email_verified = true`, tự tạo hoặc liên kết tài khoản, cấp cùng cặp cookie JWT). Bật CSRF cho form JSP/AJAX, cài khóa tạm 15 phút sau 5 lần nhập sai mật khẩu liên tiếp, và xây dựng trang đăng ký/đăng nhập/đăng xuất.

**Tiêu chí nghiệm thu:**
- [x] Đăng ký mã hóa mật khẩu bằng `BCryptPasswordEncoder`, kiểm tra trùng email và validation đầu vào; đăng nhập form thường xử lý an toàn tài khoản tạo từ Google (`password_hash = NULL`).
- [x] Đăng nhập thành công (cả form thường lẫn Google OAuth2) đặt 2 cookie `ACCESS_TOKEN` và `REFRESH_TOKEN` có cờ `HttpOnly; SameSite=Lax`, tự xoay vòng khi `ACCESS_TOKEN` hết hạn, gọi `Optional<GuestCartMerger>` (nếu có bean), chặn tài khoản bị khóa (`enabled = false`) và thu hồi `refresh_tokens` khi đăng xuất.
- [x] Nhập sai mật khẩu 5 lần liên tiếp khóa tạm tài khoản 15 phút; tài khoản `CUSTOMER` vào `/admin/**` bị 403; POST thiếu CSRF bị 403; phản hồi HTTP có đủ Security Headers (`X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN`, `Referrer-Policy`).

**Kiểm chứng:**
- [x] Tests pass: `mvn test -Dtest=JwtServiceTest,AuthControllerTest,OAuth2SuccessHandlerTest`
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: thử đăng nhập thường, thử nút "Đăng nhập bằng Google" trên `localhost:8080`, kiểm tra DevTools thấy cookie `HttpOnly`, thử sai mật khẩu 5 lần thấy khóa tạm, đăng xuất xác nhận `refresh_tokens.revoked_at` được cập nhật.

**Phụ thuộc:** Task 2

**File dự kiến chạm tới:**
- `src/main/java/com/techcommerce/config/SecurityConfig.java`
- `src/main/java/com/techcommerce/auth/JwtService.java`
- `src/main/java/com/techcommerce/auth/JwtAuthenticationFilter.java`
- `src/main/java/com/techcommerce/auth/OAuth2AuthenticationSuccessHandler.java`
- `src/main/java/com/techcommerce/auth/AuthController.java`
- `src/main/webapp/WEB-INF/jsp/auth/login.jsp`

**Quy mô ước tính:** Medium (6 files)

---

### Task 4: Hồ sơ, sổ địa chỉ giao hàng, quên mật khẩu (SMTP) và phân quyền nhân viên theo chi nhánh `[TV1]`

**Mô tả:** Xây dựng `EmailService` dùng chung gửi mail SMTP bất đồng bộ (`@Async` cho quên mật khẩu, xác nhận đơn hàng, kết quả hoàn trả và thông báo có hàng lại), luồng quên/đặt lại mật khẩu (token băm SHA-256 hạn 15 phút, dùng 1 lần, thu hồi toàn bộ `refresh_tokens` sau khi đổi mật khẩu), trang hồ sơ tích hợp CRUD sổ địa chỉ giao hàng (`user_addresses`, chọn địa chỉ mặc định), và màn hình `ADMIN` tạo/sửa/khóa `STAFF` gắn `store_id` cố định.

**Tiêu chí nghiệm thu:**
- [x] Yêu cầu quên mật khẩu luôn trả về thông báo chung (không lộ email có tồn tại), gửi link qua SMTP, đặt lại mật khẩu thành công sẽ vô hiệu hóa token cũ và thu hồi toàn bộ phiên đăng nhập cũ.
- [x] Khách thêm/sửa/xóa và chọn địa chỉ mặc định trong sổ địa chỉ `user_addresses`; đổi mật khẩu bắt buộc khớp mật khẩu cũ (hoặc cho phép thiết lập mật khẩu lần đầu nếu tài khoản tạo qua Google có `password_hash = NULL`).
- [x] `ADMIN` tạo `STAFF` bắt buộc gắn `store_id` hợp lệ; khi khóa tài khoản (`enabled = false`) lập tức thu hồi toàn bộ `refresh_tokens` và chặn phiên hiện tại.

**Kiểm chứng:**
- [x] Tests pass: `mvn test -Dtest=UserManagementServiceTest,PasswordResetServiceTest,AddressServiceTest`
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: test quên mật khẩu qua Mailpit/SMTP, lưu 2 địa chỉ giao hàng, tạo 1 `STAFF` thuộc chi nhánh Hà Nội và thử khóa tài khoản.

**Phụ thuộc:** Task 3

**File dự kiến chạm tới:**
- `src/main/java/com/techcommerce/common/mail/EmailService.java`
- `src/main/java/com/techcommerce/auth/PasswordResetService.java`
- `src/main/java/com/techcommerce/auth/AddressService.java`
- `src/main/java/com/techcommerce/auth/UserController.java`
- `src/main/java/com/techcommerce/auth/AdminUserController.java`
- `src/main/webapp/WEB-INF/jsp/auth/profile.jsp`

**Quy mô ước tính:** Medium (6 files)

---

### Checkpoint Giai đoạn 1: Nền tảng, Layout & Xác thực (Sau Task 1–4)
- [x] `mvn test` và `mvn clean package` xanh 100%.
- [x] Docker Compose local chạy ổn định ứng dụng + PostgreSQL + Mailpit.
- [x] Đăng ký, đăng nhập (Access + Refresh Token, Google OAuth2, khóa tạm sai mật khẩu), quên mật khẩu SMTP, sổ địa chỉ, phân quyền `ADMIN`/`STAFF`/`CUSTOMER`, SiteMesh layout hoạt động trọn vẹn.
- [x] Merge nhánh `develop` để TV2, TV3, TV4 kéo code làm nền chung.

---

## Giai đoạn 2: Chuỗi cửa hàng, Sản phẩm, Tồn kho, Mã giảm giá & Tiện ích chọn mua

### Task 5: Dịch vụ Cloudinary dùng chung và quản lý chuỗi chi nhánh `[TV2]`

**Trạng thái thực tế:** Hoàn thành 100% (đã hoàn tất CRUD chi nhánh, trang `/stores`, cookie `SELECTED_STORE_ID`, cache `@Cacheable`/`@CacheEvict`, và tích hợp `CloudinaryConfig` + `CloudinaryService` upload ảnh thật xác thực `ImageIO.read()` + xóa ảnh cũ theo `public_id`).

**Mô tả:** Tích hợp Cloudinary SDK (`CloudinaryService` hỗ trợ upload kiểm tra định dạng/dung lượng ảnh và xóa theo `public_id`), tạo CRUD quản lý các chi nhánh cửa hàng, trang công khai `/stores` hiển thị danh sách cửa hàng (địa chỉ, giờ mở cửa, ảnh) cho khách, và cơ chế chọn chi nhánh đang mua sắm trên storefront (lưu `SELECTED_STORE_ID` trong cookie + nạp vào model chung qua `@ControllerAdvice`).

**Tiêu chí nghiệm thu:**
- [x] Upload ảnh hợp lệ (`jpg`, `png`, `webp`, tối đa 5MB, xác thực nội dung ảnh bằng `ImageIO.read()`) trả về `url` (hỗ trợ URL transform `f_auto,q_auto`) và `publicId`; file giả mạo đuôi bị chặn ở server (`CloudinaryServiceTest`).
- [x] `ADMIN` thêm/sửa/ẩn-hiện được chi nhánh tại `/admin/stores`; danh sách chi nhánh đang hoạt động được cache bằng `@Cacheable` và tự xóa cache bằng `@CacheEvict` khi thay đổi, tự xóa ảnh Cloudinary cũ khi thay ảnh.
- [x] Trang `/stores` hiển thị đầy đủ chi nhánh đang hoạt động; khách đổi chi nhánh trên header hoặc tại `/stores`, cookie `SELECTED_STORE_ID` cập nhật nhất quán và giữ nguyên bộ lọc trên mọi trang JSP.

**Kiểm chứng:**
- [x] Tests pass: `CloudinaryServiceTest`, `StoreControllerTest`, `UiRoutesControllerTest` (xanh trong `84/84` tests).
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: tạo/ẩn chi nhánh tại `/admin/stores`, chuyển đổi chi nhánh ở header và giữ nguyên query lọc sản phẩm.

**Phụ thuộc:** Task 2, Task 3

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/common/media/CloudinaryConfig.java`, `CloudinaryService.java`
- `src/main/java/com/techcommerce/store/Store.java`
- `src/main/java/com/techcommerce/store/StoreController.java`
- `src/main/java/com/techcommerce/auth/CurrentUserAdvice.java`
- `src/main/java/com/techcommerce/common/AdminUiController.java`
- `src/main/webapp/WEB-INF/jsp/store/list.jsp`
- `src/main/webapp/WEB-INF/jsp/admin/stores/list.jsp`

**Quy mô ước tính:** Medium (5 files)

---

### Task 6: Quản trị danh mục, thương hiệu, sản phẩm và biến thể `[TV2]`

**Trạng thái thực tế:** Hoàn thành 100% (đã hoàn tất schema `V3`..`V6`, bảng `product_variants` đa SKU kèm `specs_json`, CRUD danh mục/thương hiệu/sản phẩm/biến thể tại `/admin/catalog`, upload ảnh thật bằng `CloudinaryService`, slugify tiếng Việt, `@Cacheable`/`@CacheEvict`).

**Mô tả:** Tạo Flyway migration cho các bảng danh mục, thương hiệu, sản phẩm, tồn kho, voucher, yêu thích và xây dựng màn hình quản trị CRUD danh mục, thương hiệu, sản phẩm (kèm thông số kỹ thuật) và biến thể SKU kèm ảnh Cloudinary.

**Tiêu chí nghiệm thu:**
- [x] Migration `V3__init_commerce_modules.sql`, `V4`, `V5`, `V6__tv2_variants_and_stock_alerts.sql` chạy sạch trên PostgreSQL 16/17 và H2 với đầy đủ khóa ngoại, Index, `CHECK (quantity >= 0)` và `CHECK (used_count <= usage_limit)`.
- [x] `ADMIN` quản lý được danh mục, thương hiệu, sản phẩm (giá, slug duy nhất, kiểm tra URL ảnh an toàn, bật/tắt `active`) và dùng `@Cacheable`/`@CacheEvict`.
- [x] Tách bảng `product_variants` (màu sắc, dung lượng, SKU riêng, `specs_json` JSON chuẩn) và upload ảnh trực tiếp bằng `CloudinaryService` (`V6__tv2_variants_and_stock_alerts.sql`, `Tv2BacklogIntegrationTest`).

**Kiểm chứng:**
- [x] Tests pass: `CommerceServiceTest`, `AdminUiControllerTest`, `UiRoutesControllerTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: thêm/bật/tắt sản phẩm, danh mục, thương hiệu tại `/admin/catalog` và kiểm tra hiển thị ngoài storefront.

**Phụ thuộc:** Task 5

**File thực tế đã tạo/sửa:**
- `src/main/resources/db/migration/V3__init_commerce_modules.sql`
- `src/main/java/com/techcommerce/commerce/Category.java`, `Brand.java`, `Product.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/AdminUiController.java`
- `src/main/webapp/WEB-INF/jsp/admin/catalog/list.jsp`

**Quy mô ước tính:** Medium (5 files)

---

### Task 7: Tồn kho theo chi nhánh, tìm kiếm, autocomplete, dự kiến nhận hàng, sắp hết hàng và chuyển nhanh chi nhánh `[TV2]`

**Trạng thái thực tế:** Hoàn thành 100% (tồn kho chi nhánh `/admin/inventory` phân quyền `STAFF` đúng `store_id`, phát `StockRestockedEvent` khi tồn kho tăng từ `0` lên `> 0`, trang chủ/danh sách/gợi ý nhanh `/api/products/suggest`, cookie `RECENTLY_VIEWED` hiển thị dải "Sản phẩm bạn vừa xem").

**Mô tả:** Xây dựng màn hình cập nhật tồn kho theo chi nhánh (`ADMIN` xem mọi chi nhánh, `STAFF` chỉ sửa chi nhánh `store_id` mình; khi tồn kho chuyển từ `0` lên `> 0` phát `StockRestockedEvent`). Xây dựng trang chủ `/`, trang danh sách `/products`, API gợi ý nhanh `/api/products/suggest` và trang chi tiết sản phẩm.

**Tiêu chí nghiệm thu:**
- [x] `STAFF` gửi request sửa tồn kho chi nhánh khác bị chặn 403 (`SecurityAndRbacRegressionTest`).
- [x] Tìm kiếm/lọc/sắp xếp hoạt động mượt không reload toàn trang; thanh tìm kiếm gọi `/api/products/suggest` có debounce; truy vấn danh sách dùng `JOIN FETCH` không phát sinh N+1 query.
- [x] Trang chi tiết `/products/{slug}` hiển thị tồn kho theo từng chi nhánh, chọn biến thể SKU, cảnh báo sắp hết hàng và nút chuyển nhanh chi nhánh còn hàng.
- [x] Phát `StockRestockedEvent` khi nhập kho từ `0` lên `> 0` và lưu cookie `RECENTLY_VIEWED` (dải "Sản phẩm bạn vừa xem" trên `/`, `/products`, `/products/{slug}`). (`Tv2BacklogIntegrationTest`)

**Kiểm chứng:**
- [x] Tests pass: `CommerceServiceTest`, `SecurityAndRbacRegressionTest`, `StorefrontUiControllerTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã xác minh trên live `https://techcommerce.store` qua QA V4 (tìm kiếm, lọc, gợi ý nhanh, đổi chi nhánh).

**Phụ thuộc:** Task 6

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/commerce/BranchInventory.java`, `BranchInventoryRepository.java`, `ProductRepository.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/AdminUiController.java`, `StorefrontUiController.java`
- `src/main/webapp/WEB-INF/jsp/admin/inventory/list.jsp`
- `src/main/webapp/WEB-INF/jsp/product/list.jsp`, `detail.jsp`

**Quy mô ước tính:** Medium (5 files)

---

### Task 8: Quản lý và xác thực nguyên tử mã giảm giá (`vouchers`) `[TV2]`

**Trạng thái thực tế:** Hoàn thành 100%.

**Mô tả:** Xây dựng màn hình `ADMIN` CRUD mã giảm giá toàn chuỗi hoặc giới hạn theo 1 chi nhánh (`store_id`), hỗ trợ giảm theo `%` hoặc số tiền cố định `FIXED`, đơn tối thiểu `min_order_amount`, hạn sử dụng và số lượt dùng tối đa. Cung cấp hàm kiểm tra hợp lệ, trừ lượt nguyên tử `incrementUsageIfAvailable` và hoàn lượt `decrementUsageIfPositive`.

**Tiêu chí nghiệm thu:**
- [x] Mã hết hạn, chưa tới ngày bắt đầu, không khớp chi nhánh, chưa đạt đơn tối thiểu hoặc hết lượt đều bị từ chối kèm lý do rõ ràng; checkout tự xóa voucher session nếu không còn hợp lệ.
- [x] Tính đúng số tiền giảm cho cả loại `PERCENT` (kiểm soát biên `1..100%`, không vượt tổng tiền hàng) lẫn `FIXED`.
- [x] Trừ lượt dùng câu lệnh SQL nguyên tử `UPDATE vouchers SET used_count = used_count + 1 WHERE id = :id AND used_count < usage_limit`, ngăn vượt quá `usage_limit` khi dùng đồng thời.

**Kiểm chứng:**
- [x] Tests pass: `CommerceServiceTest`, `V3BugfixRegressionTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử tạo/bật/tắt voucher tại `/admin/vouchers` và áp dụng trên `/cart`, `/checkout`.

**Phụ thuộc:** Task 6

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/commerce/Voucher.java`, `VoucherRepository.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/AdminUiController.java`, `StorefrontUiController.java`
- `src/main/webapp/WEB-INF/jsp/admin/vouchers/list.jsp`

**Quy mô ước tính:** Medium (4 files)

---

### Task 9: So sánh cấu hình sản phẩm, sản phẩm vừa xem, Wishlist và báo khi có hàng lại `[TV2]`

**Trạng thái thực tế:** Hoàn thành 100% (So sánh cấu hình `/compare`, Danh sách yêu thích `/wishlist`, dải `RECENTLY_VIEWED` và `stock_alerts` + `StockAlertEventListener` tự gửi email qua `EmailService` khi tồn kho tăng từ `0` lên `> 0`).

**Mô tả:** Xây dựng bảng so sánh cấu hình sản phẩm cạnh nhau + giá/tồn kho tại chi nhánh hiện tại, dải "Bạn vừa xem", trang Danh sách yêu thích (`wishlist_items`) và chức năng "Báo tôi khi có hàng" (`stock_alerts`).

**Tiêu chí nghiệm thu:**
- [x] Thêm tối đa 4 sản phẩm vào danh sách so sánh (`/compare/toggle`), trang `/compare` hiển thị bảng thông số kỹ thuật song song rõ ràng.
- [x] Wishlist (`/wishlist`, `/wishlist/toggle`) cho phép lưu/bỏ lưu cho cả khách và thành viên, đồng bộ DB, thao tác mềm không tải lại trang và giữ nguyên bộ lọc hiện tại.
- [x] Dải "Sản phẩm bạn vừa xem" (`RECENTLY_VIEWED`) và đăng ký `stock_alerts` (`POST /products/{slug}/stock-alert`) tự gửi email qua `EmailService` (`StockAlertEventListener`) khi tồn kho tăng từ `0` lên `> 0` (`Tv2BacklogIntegrationTest`).

**Kiểm chứng:**
- [x] Tests pass: `StorefrontUiControllerTest`, `V3BugfixRegressionTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử toggle so sánh, yêu thích từ mọi mục lọc và kiểm tra trang `/compare`, `/wishlist` trên live.

**Phụ thuộc:** Task 4, Task 7

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/commerce/WishlistItem.java`, `WishlistItemRepository.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/StorefrontUiController.java`
- `src/main/webapp/WEB-INF/jsp/product/compare-wishlist.jsp`

**Quy mô ước tính:** Medium (5 files)

---

### Checkpoint Giai đoạn 2: Chuỗi cửa hàng, Sản phẩm, Tồn kho, Mã giảm giá & Tiện ích chọn mua (Sau Task 5–9)
- [x] Toàn bộ quản trị chi nhánh, danh mục, thương hiệu, sản phẩm, tồn kho theo chi nhánh và voucher chạy ổn định trên production.
- [x] Tìm kiếm, lọc, gợi ý nhanh `/api/products/suggest`, chọn chi nhánh giữ bộ lọc, so sánh và yêu thích hoạt động ổn định, không lỗi lazy initialization trên JSP.
- [x] Hoàn tất các hạng mục nâng cao của TV2 (`CloudinaryService` upload thật, Flyway `V6` `product_variants` JSON specs, `RECENTLY_VIEWED`, `stock_alerts` + `StockRestockedEvent`).

---

## Giai đoạn 3: Giỏ hàng, Đặt hàng, Thanh toán & Hoàn trả

### Task 10: Giỏ hàng khách vãng lai (tự gộp khi đăng nhập), thành viên gắn chi nhánh và "Lưu mua sau" `[TV3]`

**Trạng thái thực tế:** Hoàn thành 100%.

**Mô tả:** Xây dựng giỏ hàng hoạt động cho cả khách vãng lai (`HttpSession`) lẫn thành viên, cài đặt `CommerceGuestCartMerger` tự gộp khi đăng nhập form thường, đăng ký OTP hoặc Google OAuth2 mà không sửa logic giỏ hàng trong `auth/`, hỗ trợ "Lưu mua sau" (`/cart/save-later`) và áp mã giảm giá (`/cart/voucher`).

**Tiêu chí nghiệm thu:**
- [x] Khách chưa đăng nhập thêm/sửa/xóa sản phẩm vào giỏ, kiểm tra tồn kho tại chi nhánh đang chọn và giữ nguyên bộ lọc khi thêm từ danh sách sản phẩm.
- [x] Khi khách đăng nhập (form thường, OTP hoặc Google OAuth2), `CommerceGuestCartMerger` tự gộp toàn bộ giỏ vãng lai và cắt trần theo tồn kho hiện tại.
- [x] Hỗ trợ nút "Lưu mua sau" tách khỏi tổng tiền thanh toán và đưa lại vào giỏ; mọi thao tác POST đều có CSRF token và chạy mềm qua `initSoftActions()`.

**Kiểm chứng:**
- [x] Tests pass: `CommerceGuestCartMergerTest`, `StorefrontUiControllerTest`, `V3BugfixRegressionTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử thêm giỏ ẩn danh, đăng nhập tự gộp, lưu mua sau và áp voucher trên `https://techcommerce.store`.

**Phụ thuộc:** Task 3, Task 7

**File thực tế đã tạo/sửa:**
- `src/main/resources/db/migration/V3__init_commerce_modules.sql`
- `src/main/java/com/techcommerce/commerce/CommerceGuestCartMerger.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/StorefrontUiController.java`
- `src/main/webapp/WEB-INF/jsp/cart/index.jsp`

**Quy mô ước tính:** Medium (5 files)

---

### Task 11: Đặt hàng (sổ địa chỉ, voucher, nút "Mua ngay", COD, chống gửi trùng, trừ kho nguyên tử và email xác nhận) `[TV3]`

**Trạng thái thực tế:** Hoàn thành 100%.

**Mô tả:** Xây dựng trang Checkout (`/checkout`) hỗ trợ 2 chế độ: từ giỏ hàng hoặc từ nút "Mua ngay" (`Buy Now`), chọn `DELIVERY` (điền sẵn từ sổ địa chỉ thật `user_addresses`) hoặc `PICKUP` (nhận tại chi nhánh), áp dụng mã giảm giá, bảo vệ chống gửi trùng bằng `checkoutToken` + `orders.idempotency_key` (`UNIQUE` ở `V5`), trừ tồn kho và trừ lượt voucher nguyên tử trong `@Transactional`, phát sự kiện và gửi email xác nhận đơn bất đồng bộ.

**Tiêu chí nghiệm thu:**
- [x] Nút "Mua ngay" mở thẳng Checkout với đúng sản phẩm/số lượng mà không mất giỏ hiện tại; server tự tính lại đơn giá và giảm giá, tự xóa voucher session nếu không còn hợp lệ.
- [x] Bảo vệ chống double-submit bằng `checkoutToken` và `orders.idempotency_key`; trừ tồn kho (`quantity >= :qty`) và trừ lượt voucher (`used_count < usage_limit`) nguyên tử không âm kho/vượt lượt.
- [x] Gửi email xác nhận đơn bất đồng bộ qua `EmailService`; lỗi SMTP không rollback đơn hàng.

**Kiểm chứng:**
- [x] Tests pass: `CommerceServiceTest`, `V3BugfixRegressionTest`, `SecurityAndRbacRegressionTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử đặt đơn COD giao tận nơi, nhận tại quầy và Mua ngay trên production (QA V4).

**Phụ thuộc:** Task 4, Task 8, Task 10

**File thực tế đã tạo/sửa:**
- `src/main/resources/db/migration/V4__security_and_commerce_constraints.sql`
- `src/main/resources/db/migration/V5__v3_checkout_idempotency_and_indexes.sql`
- `src/main/java/com/techcommerce/commerce/ShopOrder.java`, `OrderItem.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/StorefrontUiController.java`
- `src/main/webapp/WEB-INF/jsp/order/checkout.jsp`, `success.jsp`

**Quy mô ước tính:** Medium (5 files)

---

### Task 12: Tích hợp VNPay Sandbox và `@Scheduled` tự hủy đơn chưa thanh toán quá hạn `[TV3]`

**Trạng thái thực tế:** Đã hoàn thành toàn bộ phần code & kiểm thử tự động: tạo URL VNPay Sandbox ký HMAC-SHA512 kèm `vnp_ExpireDate` 15 phút (`/orders/{orderCode}/pay`), xử lý Return URL (`/payments/vnpay/return`), endpoint IPN server-to-server (`GET /api/payments/vnpay/ipn` qua `VnpayIpnController`, miễn CSRF), và `@Scheduled` `cancelExpiredUnpaidOrders` tự hủy đơn `VNPAY` quá `15` phút / `PICKUP + COD` quá `24` giờ (hoàn kho + voucher đúng 1 lần nhờ `stock_restored`). Còn lại: đăng ký IPN URL và kiểm thử giao dịch thật trên cổng VNPay Sandbox.

**Mô tả:** Tích hợp VNPay Sandbox ký HMAC-SHA512, xử lý Return URL, bổ sung IPN callback và tác vụ `@Scheduled` tự động hủy đơn chưa thanh toán quá hạn để giải phóng tồn kho chi nhánh và lượt dùng voucher.

**Tiêu chí nghiệm thu:**
- [x] Ký và xác thực `vnp_SecureHash` HMAC-SHA512 đúng chuẩn VNPay (`VnpaySignatureVerifier`), đối chiếu số tiền và kiểm tra quyền sở hữu đơn; chữ ký sai bị từ chối.
- [x] Tác vụ `@Scheduled` (`CommerceService.cancelExpiredUnpaidOrders`, cấu hình qua `ORDER_VNPAY_EXPIRE_MINUTES=15`, `ORDER_PICKUP_HOLD_EXPIRE_HOURS=24`, `ORDER_EXPIRE_CHECK_MS=60000`) tự hủy đơn quá hạn, đánh dấu `CANCELLED` + `FAILED`, hoàn tồn kho và lượt voucher đúng 1 lần (`stock_restored = true`).
- [x] IPN qua `GET /api/payments/vnpay/ipn` xác minh chữ ký, mã website, số tiền và khóa đơn khi cập nhật. Return và IPN dùng chung sự kiện gửi email sau commit. Kiểm thử bằng `Tv3OrdersTest`.
- [ ] Đăng ký IPN URL với VNPay Sandbox, cấu hình `VNPAY_TMN_CODE` và `VNPAY_HASH_SECRET` trong GitHub Secrets, kiểm thử giao dịch thành công và hủy.

**Kiểm chứng:**
- [x] Tests pass: `Tv3OrdersTest`, `V3BugfixRegressionTest` (IPN VNPay, quá hạn 15 phút VNPay, quá hạn 24 giờ Pickup COD, chưa quá hạn, hoàn kho 1 lần).
- [x] Build succeeds: `mvn clean package -DskipTests`
- [ ] Manual check: kiểm thử giao dịch thành công/hủy trực tiếp trên cổng VNPay Sandbox sau khi nạp `VNPAY_TMN_CODE` và `VNPAY_HASH_SECRET` vào GitHub Secrets.

**Phụ thuộc:** Task 11

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/commerce/VnpayIpnController.java`, `VnpaySignatureVerifier.java`
- `src/main/java/com/techcommerce/commerce/CommerceService.java`, `ShopOrderRepository.java`
- `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `config/SecurityConfig.java`
- `src/main/resources/application.yml`, `.env.example`
- `src/main/webapp/WEB-INF/jsp/order/success.jsp`
- `src/test/java/com/techcommerce/commerce/Tv3OrdersTest.java`

**Quy mô ước tính:** Medium (5 files)

---

### Task 13: Quản lý đơn hàng cho khách, nhân viên chi nhánh và quản trị tổng `[TV3]`

**Trạng thái thực tế:** Đã hoàn thành trang lịch sử đơn hàng khách (`/orders`), quản lý và chuyển trạng thái đơn cho `STAFF`/`ADMIN` (`/admin/orders`, `/admin/orders/{id}/status`) theo máy trạng thái hợp lệ, tách quyền chặt theo `store_id`, xác nhận thu tiền COD (`confirmCodPaid`), hoàn kho + voucher đúng 1 lần khi hủy. Khách có thể tự hủy đơn PENDING chưa thanh toán, mua lại theo tồn kho chi nhánh đang chọn và xem lịch sử trên /orders.

**Mô tả:** Xây dựng trang lịch sử đơn hàng của khách và màn hình xử lý đơn cho `STAFF` (chỉ thấy và xử lý đơn thuộc `store_id` mình) và `ADMIN`, kèm máy trạng thái chặt chẽ và xác nhận thu tiền COD.

**Tiêu chí nghiệm thu:**
- [x] Khách xem được lịch sử đơn, trạng thái đơn, trạng thái thanh toán và thanh toán lại VNPay nếu còn hạn.
- [x] `STAFF` truy cập hoặc cập nhật đơn chi nhánh khác bị chặn 403; luồng chuyển trạng thái chặn bước nhảy không hợp lệ; hỗ trợ xác nhận thu tiền COD độc lập và hoàn kho + voucher đúng 1 lần khi hủy.
- [x] Flyway V8 lưu thời điểm đổi trạng thái. Đơn cũ chỉ hiện thời gian có dữ liệu. POST `/orders/{id}/cancel` và `/orders/{id}/reorder` kiểm tra chủ đơn và CSRF.

**Kiểm chứng:**
- [x] Tests pass: `Tv3OrdersTest`, `SecurityAndRbacRegressionTest`, `V3BugfixRegressionTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử toàn bộ vòng đời đơn `STAFF`/`ADMIN` và kiểm tra chặn chéo chi nhánh trên live.

**Phụ thuộc:** Task 11

**File thực tế đã tạo/sửa:**
- `src/main/resources/db/migration/V8__order_status_history.sql`
- `src/main/java/com/techcommerce/commerce/ShopOrder.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `AdminUiController.java`
- `src/main/webapp/WEB-INF/jsp/order/list.jsp`
- `src/main/webapp/WEB-INF/jsp/admin/orders/list.jsp`
- `src/test/java/com/techcommerce/commerce/Tv3OrdersTest.java`

**Quy mô ước tính:** Medium (5 files)

---

### Task 14: Quản lý yêu cầu hoàn trả hàng theo chi nhánh (`return_requests`) `[TV3]`

**Trạng thái thực tế:** Hoàn thành 100% luồng nghiệp vụ cốt lõi (phần đính kèm ảnh minh chứng Cloudinary đi cùng `CloudinaryService` của TV2).

**Mô tả:** Xây dựng luồng hoàn trả nguyên đơn hàng cho đơn `COMPLETED` trong vòng 7 ngày (`/orders/{id}/return`), màn hình duyệt cho `STAFF`/`ADMIN` tại `/admin/returns` theo đúng chi nhánh `store_id`, chống gửi trùng và chống IDOR, cộng lại tồn kho đúng 1 lần khi chọn `restockInventory`, cập nhật đơn gốc sang `RETURNED`/`REFUNDED` để đồng bộ doanh thu ròng.

**Tiêu chí nghiệm thu:**
- [x] Chỉ cho phép gửi tối đa 1 yêu cầu hoàn trả cho đơn `COMPLETED` trong vòng 7 ngày; đơn quá hạn, chưa hoàn thành hoặc của người khác bị từ chối.
- [x] `STAFF` chỉ xem và duyệt được yêu cầu hoàn trả của chi nhánh mình (`store_id`); truy cập chi nhánh khác bị chặn.
- [x] Khi hoàn tất hoàn trả trong `@Transactional`: hỗ trợ tùy chọn nhập lại kho (chống hoàn kho 2 lần), luôn cập nhật đơn gốc sang `RETURNED` và `REFUNDED`, đồng bộ giảm doanh thu ròng trên Dashboard.

**Kiểm chứng:**
- [x] Tests pass: `CommerceServiceTest`, `V3BugfixRegressionTest`, `SecurityAndRbacRegressionTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử gửi yêu cầu đổi trả, duyệt, hoàn kho và đối chiếu doanh thu ròng trên production.

**Phụ thuộc:** Task 4, Task 13

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/commerce/ReturnRequest.java`, `ReturnRequestRepository.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `AdminUiController.java`
- `src/main/webapp/WEB-INF/jsp/order/list.jsp`
- `src/main/webapp/WEB-INF/jsp/admin/returns/list.jsp`

**Quy mô ước tính:** Medium (5 files)

---

### Checkpoint Giai đoạn 3: Giỏ hàng, Đặt hàng, Thanh toán & Hoàn trả (Sau Task 10–14)
- [x] Toàn bộ luồng mua hàng, IPN VNPay, tự hủy đơn quá hạn, khách hủy đơn `PENDING`, mua lại, lịch sử `V8` `status_history_json` và đổi trả 7 ngày đã hợp nhất lên `develop`.
- [x] Các bộ test cạnh tranh tồn kho/voucher, IPN/chữ ký VNPay, hủy đơn/mua lại, tự hủy đơn quá hạn và đổi trả đều pass (`163` tests trên `37` lớp test).
- [ ] Kiểm thử giao dịch VNPay Sandbox thật với key production và rà soát giao diện `/orders` trên live.

---

## Giai đoạn 4: WebSocket Realtime, Đánh giá, Q&A & Báo cáo

### Task 15: Cấu hình WebSocket STOMP/SockJS kèm xác thực JWT và thông báo đơn hàng/hoàn trả realtime `[TV4]`

**Trạng thái thực tế:** Hoàn thành 100% (đã tạo Flyway `V7__init_realtime_and_reviews.sql` với bảng `notifications`, cấu hình `WebSocketConfig` STOMP/SockJS `/ws`, `WebSocketAuthInterceptor` xác thực JWT cookie & kiểm tra quyền subscribe topic chi nhánh, `OrderNotificationListener` + `NotificationService` + `NotificationController` và frontend `notifications.js`).

**Mô tả:** Tạo Flyway migration (`V7__init_realtime_and_reviews.sql`) cho bảng `notifications` kèm Index `(recipient_user_id, is_read)`. Cấu hình Spring WebSocket STOMP (`/ws`) có `HandshakeInterceptor` đọc JWT từ cookie `ACCESS_TOKEN` và `ChannelInterceptor` kiểm tra quyền subscribe topic chi nhánh. Lắng nghe `OrderCreatedEvent`, `OrderStatusChangedEvent` và `ReturnRequestEvent` để lưu bảng `notifications` và đẩy realtime tới đúng chi nhánh / khách hàng.

**Tiêu chí nghiệm thu:**
- [x] Kết nối WebSocket không có JWT hợp lệ bị từ chối; `STAFF` chi nhánh A bị chặn subscribe `/topic/store/{storeB}/orders` (`WebSocketAuthTest`).
- [x] Khi khách đặt đơn mới hoặc gửi yêu cầu hoàn trả tại chi nhánh A, thông báo được lưu bảng `notifications` và đẩy realtime tới `STAFF` chi nhánh A và `ADMIN` (`NotificationListenerTest`).
- [x] Khi nhân viên đổi trạng thái đơn hoặc duyệt yêu cầu hoàn trả, khách nhận thông báo realtime và xem/đánh dấu đã đọc qua `/api/notifications/**` và `notifications.js`.

**Kiểm chứng:**
- [x] Tests pass: `NotificationListenerTest`, `WebSocketAuthTest` (xanh trong `97/97` tests).
- [x] Build succeeds: `mvn clean package -DskipTests`
- [ ] Manual check: kiểm thử trực tiếp 2 trình duyệt (khách + nhân viên) qua `wss://techcommerce.store/ws` trên production.

**Phụ thuộc:** Task 1, Task 3 (tích hợp sự kiện thực với Task 11, 13, 14)

**File thực tế đã tạo/sửa:**
- `src/main/resources/db/migration/V7__init_realtime_and_reviews.sql`
- `src/main/java/com/techcommerce/config/WebSocketConfig.java`
- `src/main/java/com/techcommerce/realtime/WebSocketAuthInterceptor.java`
- `src/main/java/com/techcommerce/realtime/Notification.java`, `NotificationDto.java`, `NotificationRepository.java`, `NotificationService.java`, `NotificationController.java`, `OrderNotificationListener.java`
- `src/main/webapp/assets/js/notifications.js`
- `src/test/java/com/techcommerce/realtime/NotificationListenerTest.java`, `WebSocketAuthTest.java`

**Quy mô ước tính:** Medium (5 files)

---

### Task 16: Chat hỗ trợ trực tuyến giữa khách hàng và nhân viên theo chi nhánh `[TV4]`

**Trạng thái thực tế:** Hoàn thành 100% (đã hoàn tất lưu DB `support_messages` có liên kết `customer_user_id` ở `V7`, widget chat nổi `.u450`, hộp thoại `/admin/chat` tách quyền `STAFF` đúng chi nhánh, escape XSS, và nâng cấp đẩy tin nhắn realtime 2 chiều qua STOMP `RealtimeChatController`, `RealtimeChatService`, `chat-realtime.js`).

**Mô tả:** Xây dựng widget chat nổi trên storefront cho phép khách nhắn tin trực tiếp với chi nhánh đang chọn, và màn hình hộp thoại chat cho `STAFF` chi nhánh đó (cũng như `ADMIN`). Mọi tin nhắn được lưu vào DB, chống XSS khi hiển thị, đẩy realtime 2 chiều qua WebSocket STOMP và nạp lại lịch sử khi mở lại trang.

**Tiêu chí nghiệm thu:**
- [x] Khách nhắn tin với chi nhánh đang chọn qua widget nổi; `STAFF` chỉ xem/trả lời luồng chat của chi nhánh mình tại `/admin/chat` và nạp lại lịch sử từ `support_messages`.
- [x] Nội dung tin nhắn chứa thẻ `<script>` được escape an toàn khi render trên giao diện.
- [x] Đẩy tin nhắn realtime 2 chiều qua WebSocket STOMP (`RealtimeChatController`, `RealtimeChatService`, `chat-realtime.js`, `RealtimeChatTest`) không cần tải lại hộp thoại.

**Kiểm chứng:**
- [x] Tests pass: `RealtimeChatTest`, `SecurityAndRbacRegressionTest`, `UiRoutesControllerTest` (xanh trong `97/97` tests).
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử luồng chat động theo chi nhánh và chống XSS trên `/admin/chat` (QA V4).

**Phụ thuộc:** Task 15

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/commerce/SupportMessage.java`, `SupportMessageRepository.java`, `CommerceService.java`
- `src/main/java/com/techcommerce/realtime/RealtimeChatController.java`, `RealtimeChatService.java`
- `src/main/java/com/techcommerce/common/AdminUiController.java`
- `src/main/webapp/WEB-INF/jsp/admin/support/chat.jsp`
- `src/main/webapp/assets/js/chat-realtime.js`, `lucian-components.js`
- `src/test/java/com/techcommerce/realtime/RealtimeChatTest.java`

**Quy mô ước tính:** Medium (5 files)

---

### Task 17: Đánh giá sản phẩm có ảnh Cloudinary (biểu đồ % sao, "Đã mua hàng") và Hỏi đáp công khai Q&A `[TV4]`

**Trạng thái thực tế:** Hoàn thành 100% (đã hoàn tất cả phần **Hỏi đáp công khai `product_questions`** lẫn phần **Đánh giá sản phẩm `reviews`** ở `V7` cho đơn `COMPLETED`, nhãn "Đã mua hàng", upload/xóa ảnh Cloudinary qua `ReviewImageStorage`, biểu đồ phân bố % 1–5 sao và bộ lọc trên trang chi tiết sản phẩm).

**Mô tả:** Xây dựng mục Hỏi đáp công khai (`product_questions`) ngay dưới trang chi tiết sản phẩm để khách đặt câu hỏi và `STAFF`/`ADMIN` trả lời công khai; đồng thời bổ sung đánh giá sản phẩm (`reviews`) cho khách đã có đơn `COMPLETED` kèm ảnh thực tế và biểu đồ phân bố % 1–5 sao.

**Tiêu chí nghiệm thu:**
- [x] Khách đăng nhập đặt được câu hỏi công khai trên trang sản phẩm (`POST /products/{slug}/questions`); `STAFF` và `ADMIN` xem và trả lời công khai tại `/admin/questions` (`POST /admin/questions/{id}/answer`); mọi nội dung đều escape an toàn chống XSS.
- [x] Bảng `reviews` (`V7__init_realtime_and_reviews.sql`) chặn gửi đánh giá nếu chưa có đơn `COMPLETED` chứa sản phẩm hoặc đã đánh giá cho cặp `(user, product, order)`; ảnh đánh giá được kiểm tra định dạng và xóa trên Cloudinary khi `ADMIN` xóa (`ReviewServiceTest`).
- [x] Hiển thị đúng điểm trung bình, thanh phân bố % từng mức 1–5 sao, nhãn "Đã mua hàng" và bộ lọc theo số sao / "Có hình ảnh" trên `/products/{slug}`.

**Kiểm chứng:**
- [x] Tests pass: `ReviewServiceTest`, `UiRoutesControllerTest` (xanh trong `97/97` tests).
- [x] Build succeeds: `mvn clean package -DskipTests`
- [ ] Manual check: kiểm thử gửi đánh giá kèm ảnh thật trên production sau khi deploy `V7`.

**Phụ thuộc:** Task 5 (Cloudinary), Task 7, Task 13

**File thực tế đã tạo/sửa:**
- `src/main/resources/db/migration/V7__init_realtime_and_reviews.sql`
- `src/main/java/com/techcommerce/commerce/ProductQuestion.java`, `ProductQuestionRepository.java`
- `src/main/java/com/techcommerce/commerce/Review.java`, `ReviewRepository.java`, `ReviewService.java`, `ReviewController.java`, `ReviewImageStorage.java`
- `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `AdminUiController.java`
- `src/main/webapp/WEB-INF/jsp/product/detail.jsp`, `WEB-INF/jsp/admin/support/chat.jsp`
- `src/test/java/com/techcommerce/commerce/ReviewServiceTest.java`

**Quy mô ước tính:** Medium (5 files)

---

### Task 18: Dashboard báo cáo doanh thu, đơn hàng và sản phẩm bán chạy theo chi nhánh `[TV4]`

**Trạng thái thực tế:** Hoàn thành 100%.

**Mô tả:** Xây dựng trang Dashboard thống kê (`/admin/dashboard`) cho `ADMIN` (so sánh doanh thu toàn chuỗi và từng chi nhánh) và `STAFF` (chỉ xem số liệu chi nhánh mình): tổng doanh thu ròng từ đơn `PAID` đã loại trừ các đơn `CANCELLED`/`RETURNED`/`REFUNDED`, số đơn, biểu đồ cột doanh thu và nút xuất báo cáo CSV (`/admin/dashboard/export.csv`).

**Tiêu chí nghiệm thu:**
- [x] Số liệu tổng hợp chỉ tính doanh thu thực nhận (`PAID`) và loại trừ đơn `CANCELLED`, `RETURNED`, `REFUNDED`.
- [x] `STAFF` bị khóa chặt phạm vi chi nhánh mình (`store_id`), không thể xem doanh thu chi nhánh khác.
- [x] File CSV xuất ra có UTF-8 BOM mở chuẩn trên Excel và vô hiệu hóa CSV Formula Injection (`=`, `+`, `-`, `@`).

**Kiểm chứng:**
- [x] Tests pass: `CommerceServiceTest`, `V3BugfixRegressionTest`, `SecurityAndRbacRegressionTest`.
- [x] Build succeeds: `mvn clean package -DskipTests`
- [x] Manual check: đã kiểm thử đối chiếu doanh thu ròng trước/sau hoàn trả và xuất file CSV trực tiếp trên `https://techcommerce.store/admin/dashboard`.

**Phụ thuộc:** Task 13, Task 14

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/commerce/CommerceService.java`, `ShopOrderRepository.java`
- `src/main/java/com/techcommerce/auth/AdminUserController.java`
- `src/main/webapp/WEB-INF/jsp/admin/dashboard.jsp`

**Quy mô ước tính:** Medium (4 files)

---

### Checkpoint Giai đoạn 4: Realtime, Đánh giá, Q&A & Báo cáo (Sau Task 15–18)
- [x] Dashboard doanh thu ròng + xuất CSV chống Formula Injection, Hỏi đáp Q&A và Chat hỗ trợ theo chi nhánh hoạt động ổn định.
- [x] Toàn bộ `163` unit và integration tests trên `37` lớp test, JaCoCo vượt ngưỡng.
- [x] Hoàn tất toàn bộ backlog TV4: WebSocket STOMP `/ws` + `notifications` realtime (Task 15–16) và `reviews` kèm ảnh Cloudinary + % sao (Task 17).

---

## Giai đoạn 5: CI/CD, Docker Production, Cloudflare Tunnel & Kiểm thử hoàn thiện

### Task 19: Thiết lập GitHub Actions CI `[TV1]`

**Mô tả:** Tạo workflow `.github/workflows/ci.yml` tự động chạy trên mọi Pull Request vào `develop` và `main`: cài Java 17, cache Maven, chạy dịch vụ PostgreSQL 16 (service container) để chạy toàn bộ `mvn verify` và kiểm tra build Docker image không lỗi.

**Tiêu chí nghiệm thu:**
- [x] Mở PR vào `develop` tự động kích hoạt workflow CI và báo trạng thái Pass/Fail ngay trên GitHub.
- [x] Build thất bại nếu có bất kỳ unit/integration test nào fail hoặc `Dockerfile` build lỗi.

**Kiểm chứng:**
- [x] Tests pass: workflow CI xanh trên GitHub Actions với 1 PR thử nghiệm.
- [x] Build succeeds: bước `docker build` trong CI hoàn tất không cảnh báo lỗi.
- [x] Manual check: thử tạo commit cố tình làm fail 1 test, xác nhận CI báo đỏ và chặn merge.

**Phụ thuộc:** Task 1 (nên dựng sớm ngay sau Checkpoint Giai đoạn 1)

**File dự kiến chạm tới:**
- `.github/workflows/ci.yml`

**Quy mô ước tính:** Small (1 file)

---

### Task 20: Đóng gói Docker Production, Nginx WebSocket, Cloudflare Named Tunnel (`techcommerce.store` + Neon DB) và CD Self-hosted Runner `[TV1]`

**Mô tả:** Tạo `Dockerfile` multi-stage (stage 1 build WAR bằng Maven, stage 2 chạy trên `eclipse-temurin:17-jre-alpine` với user non-root và healthcheck), `docker-compose.prod.yml` (Nginx + App + `cloudflared` chạy Named Tunnel bằng `CLOUDFLARE_TUNNEL_TOKEN` gắn tên miền cố định `https://techcommerce.store`, kết nối PostgreSQL 16 dùng chung trên Neon.tech với HikariCP phù hợp scale-to-zero), cấu hình `server.forward-headers-strategy=framework` và `.github/workflows/cd.yml` gồm 2 job tách biệt: `build-and-push` lên GHCR (`ubuntu-latest`) và `deploy` (`self-hosted` trên máy TV1 có `timeout-minutes: 5`, hỗ trợ `workflow_dispatch`).

**Tiêu chí nghiệm thu:**
- [x] Image Docker hoàn chỉnh chạy ứng dụng bằng user non-root với giới hạn JVM `-Xms256m -Xmx512m`, không chứa mã nguồn hay Maven cache thừa, khởi động sạch và render được JSP.
- [x] `docker-compose.prod.yml` chạy tách biệt hoàn toàn với `docker-compose.yml` (không chiếm cổng `8080`/`5432` của máy dev, đặt `restart: unless-stopped`), kết nối ổn định tới Neon.tech PostgreSQL 16 vùng Singapore (`ap-southeast-1`, `sslmode=require`) và chạy được trên cả máy TV1 lẫn máy dự phòng với cùng dữ liệu.
- [x] Truy cập qua tên miền cố định `https://techcommerce.store` của Cloudflare Named Tunnel tải được JSP, tài nguyên tĩnh (đã bật `gzip on`, `Cache-Control` cho `/assets/**`, `limit_req_zone` chống spam trên `/auth/forgot-password` và đăng ký), upload ảnh Cloudinary (`client_max_body_size 10M`), nhận diện đúng HTTPS header và kết nối WebSocket (`wss://techcommerce.store/ws`) ổn định không bị 400/502.
- [x] Push/merge lên `main` tự động build, gắn tag theo commit SHA + `latest`, push lên GHCR; Self-hosted Runner (Windows Service trên máy TV1) tự động kéo image mới và cập nhật container bằng `docker compose -p techcommerce-prod -f docker-compose.prod.yml up -d`; có hướng dẫn cài UptimeRobot ping `https://techcommerce.store/health-jsp`.

**Kiểm chứng:**
- [x] Tests pass: kiểm tra container healthcheck `healthy` và endpoint `/health-jsp` trả 200 qua `https://techcommerce.store`.
- [x] Build succeeds: `docker build -t techcommerce:local .` và `docker compose -p techcommerce-prod -f docker-compose.prod.yml up -d`.
- [x] Manual check: bật Self-hosted Runner trên máy TV1, đẩy 1 thay đổi nhỏ lên `main`, xác nhận `cd.yml` chạy xanh và thay đổi hiển thị trên `https://techcommerce.store`; thử tắt máy TV1 và bật container trên máy TV2 xác nhận tên miền sống lại với nguyên vẹn dữ liệu Neon.

**Phụ thuộc:** Task 15, Task 19

**File dự kiến chạm tới:**
- `Dockerfile`
- `docker-compose.prod.yml`
- `docker/nginx/default.conf`
- `.github/workflows/cd.yml`

**Quy mô ước tính:** Medium (4 files)

---

### Task 21: Seed dữ liệu mẫu, kiểm thử end-to-end (QA V1–V5), diễn tập dự phòng và rà soát bảo mật `[Cả nhóm]`

**Trạng thái thực tế:** Đã hoàn thành seed dữ liệu tự động qua `DemoDataSeeder` + `CommerceDataSeeder` (3 chi nhánh, 5 tài khoản mẫu, 13 danh mục, 27 thương hiệu, 64+ sản phẩm có thông số chi tiết `V10`, biến thể, tồn kho và voucher), cập nhật `README.md`, sắp xếp báo cáo vào `docs/reports/`, chạy 5 vòng kiểm thử QA toàn trang trên `https://techcommerce.store` (`docs/qa/FULL-WEBSITE-QA-REPORT-V5-2026-12-22.md`) kèm chuỗi remediation/hardening, `163` Maven tests trên `37` lớp test + `jacoco:check` (đủ toàn bộ tính năng TV1–TV4 với Flyway `V1`..`V11`). Còn lại: kiểm thử live sau khi deploy (VNPay Sandbox thật, WebSocket WSS, Reviews có ảnh) và diễn tập chuyển máy dự phòng TV2.

**Mô tả:** Khởi tạo dữ liệu mẫu đầy đủ cho chuỗi 3 cửa hàng, chạy kiểm thử toàn trình và rà soát bảo mật trên `https://techcommerce.store`, cập nhật `README.md` và diễn tập chuyển máy dự phòng.

**Tiêu chí nghiệm thu:**
- [x] Khởi động mới hoàn toàn tự động có ngay dữ liệu mẫu đầy đủ (`DemoDataSeeder`, `CommerceDataSeeder`) để trình diễn các tính năng chuỗi cửa hàng, so sánh cấu hình, voucher, đơn hàng và đổi trả.
- [x] Toàn bộ kịch bản kiểm thử chéo và 5 vòng QA (V1–V5) + remediation đạt yêu cầu, chặn IDOR/truy cập chéo chi nhánh, không âm tồn kho/voucher, bảo vệ `checkoutToken` + `idempotency_key`.
- [x] `README.md` mô tả rõ cách cấu hình biến môi trường, chạy local, kết nối Supabase PostgreSQL, Cloudflare Named Tunnel, Self-Hosted Runner và tài khoản demo.
- [ ] Diễn tập bật máy dự phòng (TV2) và chạy lại bộ kiểm thử live (VNPay Sandbox thật, WebSocket WSS, Reviews có ảnh).

**Kiểm chứng:**
- [x] Tests pass: `./mvnw verify` (`163` tests trên `37` lớp test + `jacoco:check`).
- [x] Build succeeds: `docker compose -p techcommerce-prod -f docker-compose.prod.yml build` và chạy live trên `https://techcommerce.store`.
- [x] Manual check: hoàn thành 5 vòng kiểm thử live (QA V1 đến V5); còn phần diễn tập failover TV2.

**Phụ thuộc:** Task 17, Task 18, Task 20

**File thực tế đã tạo/sửa:**
- `src/main/java/com/techcommerce/config/DemoDataSeeder.java`
- `src/main/java/com/techcommerce/commerce/CommerceDataSeeder.java`
- `docs/qa/FULL-WEBSITE-QA-REPORT-V5-2026-12-22.md`
- `docs/reports/`
- `README.md`

**Quy mô ước tính:** Small (5 files)

---

### Checkpoint Giai đoạn 5: CI/CD, Docker Production & Bàn giao (Sau Task 19–21)
- [x] CI và CD trên GitHub Actions hoạt động ổn định, hệ thống public mượt trên `https://techcommerce.store` qua Cloudflare Named Tunnel + Supabase PostgreSQL (`163` tests trên `37` lớp test).
- [x] Hoàn tất toàn bộ phần mã nguồn và kiểm thử tự động các mục backlog của TV2, TV3, TV4 (`CloudinaryService`, `V6`..`V11`, WebSocket `/ws`/`notifications`/`reviews`, VNPay IPN/`status_history_json`, remediation & hardening).
- [ ] Kiểm thử live các tính năng mới trên `https://techcommerce.store` (VNPay Sandbox thật, `wss://`, upload Cloudinary), diễn tập bật máy dự phòng (TV2) và rollback bằng image tag SHA trước đó.
