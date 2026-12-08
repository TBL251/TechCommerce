# Kế hoạch triển khai: Website bán hàng TechCommerce (mô hình chuỗi cửa hàng)

## Tổng quan và trạng thái hiện tại (cập nhật 08/12/2026)

TechCommerce là hệ thống thương mại điện tử bán thiết bị công nghệ vận hành theo mô hình chuỗi cửa hàng (`HN-01`, `HCM-01`, `DN-01`), hiện đã triển khai live tại `https://techcommerce.store` và đồng bộ `develop` / `main` tại commit `95b6251` (đã gỡ khung điền nhanh trên trang đăng nhập, xuất danh sách tài khoản kiểm thử ra `demo-accounts.txt` và bổ sung tài khoản `STAFF` chi nhánh Đà Nẵng `DN-01`).

Trạng thái thực tế sau 4 vòng kiểm thử QA (`FULL-WEBSITE-QA-REPORT-V4-2026-12-07.md`):
- Cơ sở dữ liệu chạy trên **Supabase PostgreSQL 17** (Docker PostgreSQL 16 khi dev local) với **5 bản Flyway migration (`V1` đến `V5`)** và **17 bảng nghiệp vụ** trên `develop`/`main` *(nhánh `origin/feature/tv2-backlog-completion` của TV2 đã có thêm `V6` với `product_variants`, `stock_alerts` và `84/84` tests xanh, đang chờ rebase & merge vào `develop`)*.
- Bộ kiểm thử tự động đạt **78/78 tests xanh** trên **21 lớp test**, ngưỡng JaCoCo vượt chuẩn (`82%+` line, `60%+` branch), tích hợp CI/CD GitHub Actions (GHCR + Self-Hosted Runner trên Windows) và Cloudflare Named Tunnel.
- Các phân hệ lõi đã hoạt động end-to-end: xác thực JWT HttpOnly + `token_version` + Google OAuth2 + OTP email 6 số, chọn chi nhánh đồng bộ tồn kho, danh mục/sản phẩm/tồn kho/voucher, tìm kiếm + gợi ý nhanh `/api/products/suggest`, so sánh 4 máy + yêu thích, giỏ hàng vãng lai tự gộp + Lưu mua sau + Mua ngay, Checkout có `checkoutToken` và `idempotency_key`, VNPay Sandbox Return URL + `@Scheduled` tự hủy đơn quá hạn (`15` phút với `VNPAY`, `24` giờ với `PICKUP + COD`), quản lý đơn hàng + đổi trả 7 ngày, chat hỗ trợ theo chi nhánh, hỏi đáp Q&A, Dashboard doanh thu ròng + xuất CSV chống Formula Injection, cùng cơ chế thao tác mềm không tải lại trang (`initSoftActions()`).
- Các hạng mục nâng cao còn lại (backlog giai đoạn hoàn thiện): upload ảnh thật qua Cloudinary SDK (`CloudinaryService`), bảng biến thể `product_variants` JSONB và `stock_alerts` tự gửi mail, endpoint VNPay IPN server-to-server (`/api/payments/vnpay/ipn`), nút khách tự hủy đơn / "Mua lại" / timeline `status_history_json`, tầng WebSocket STOMP/SockJS realtime (`/ws` + bảng `notifications`), và bảng đánh giá có ảnh (`reviews`).

## Ngăn xếp công nghệ thực tế (giữ nguyên ràng buộc)

| Thành phần | Phiên bản / Thư viện đang dùng | Vai trò |
|---|---|---|
| Runtime & Build | Java 17/21 (LTS), Maven Wrapper, packaging `war` | Biên dịch và đóng gói executable WAR chạy được JSP trong Docker |
| Backend Framework | Spring Boot `3.3.5` (Web, Data JPA, Security, OAuth2 Client, Validation, Mail, Scheduling, Caching, WebSocket starter) | Nghiệp vụ, bảo mật, đăng nhập Google, CSDL, email SMTP bất đồng bộ và tác vụ định kỳ tự hủy đơn treo |
| View & Layout | JSP, Jakarta JSTL 3.0 (`jakarta.servlet.jsp.jstl`), `tomcat-embed-jasper`, SiteMesh `3.2.2` | Render giao diện phía server và ghép 3 layout `web.jsp`, `admin.jsp`, `auth.jsp` |
| Frontend UI | Tailwind static build (`tailwind.min.css`), Bootstrap Icons, Lucian UI components (`lucian-components.js`), Dark/Light mode WCAG 2.2 AA | Giao diện responsive, thao tác mềm không reload trang (`initSoftActions`), biểu đồ báo cáo doanh thu |
| Cơ sở dữ liệu | PostgreSQL 17 (Supabase Prod) / PostgreSQL 16 (Docker Local) / H2 (Test) + Flyway `V1`..`V5` | Lưu trữ quan hệ 17 bảng nghiệp vụ, quản lý migration tự động |
| Xác thực | Spring Security 6 + `jjwt 0.12.6` + Google OAuth2 + OTP Email | Access Token + Refresh Token lưu bản băm trong PostgreSQL (HttpOnly Cookie) + `token_version` thu hồi tức thì |
| Ảnh & Tài nguyên | URL ảnh sản phẩm có kiểm tra allowlist an toàn (Cloudinary SDK upload thật nằm ở backlog TV2) | Hiển thị ảnh tối ưu nhẹ băng thông, chặn URL không hợp lệ |
| Email SMTP | Spring Mail (`JavaMailSender`) + `@Async` (`EmailService`, `EmailTemplate`) | Gửi email OTP đăng ký, quên mật khẩu, xác nhận đơn hàng bất đồng bộ |
| Thanh toán | COD + VNPay Sandbox (HMAC-SHA512 Return URL, `vnp_ExpireDate` 15 phút, `@Scheduled` tự hủy đơn quá hạn) | Thanh toán khi nhận hàng, thanh toán trực tuyến và tự hoàn kho/voucher khi quá hạn |
| Đóng gói, Public & CI/CD | Docker (multi-stage non-root), Docker Compose, Nginx (gzip + rate-limit + cache), Cloudflare Named Tunnel (`https://techcommerce.store`), GitHub Actions + Self-hosted Runner, GHCR | Chạy 78 tests + JaCoCo, build/push image, deploy tự động |

## Kiến trúc hệ thống

```mermaid
flowchart LR
    Client["Trình duyệt (JSP + Bootstrap 5 + STOMP.js)"] --> CF["Cloudflare Named Tunnel (https://techcommerce.store)"]
    CF --> Nginx["Nginx Reverse Proxy (HTTP + WS Upgrade)"]
    Nginx --> App["Spring Boot 3 (Executable WAR)"]
    App --> DB["PostgreSQL 16 (Neon.tech Prod / Docker Local)"]
    App --> Cloud["Cloudinary API"]
    App --> VNPay["VNPay Sandbox"]
    App --> SMTP["SMTP Server (Email)"]
    App --> Google["Google OAuth2"]
```

### Cấu trúc thư mục dự án

```text
TechCommerce/
├── .github/workflows/
│   ├── ci.yml                      # Chạy Maven test & kiểm tra build khi tạo PR
│   └── cd.yml                      # Build/push Docker image -> deploy bằng Self-hosted Runner trên máy TV1
├── docker/
│   ├── nginx/default.conf          # Reverse proxy HTTP + WebSocket upgrade + X-Forwarded-*
│   └── postgres/init.sql           # (Tùy chọn) cấu hình extension nếu cần
├── Dockerfile                      # Multi-stage: maven build -> temurin-17-jre-alpine
├── docker-compose.yml              # Môi trường local (app + postgres + mailpit)
├── docker-compose.prod.yml         # Môi trường demo public (nginx + app + cloudflared -> Neon.tech PostgreSQL)
├── pom.xml
└── src/
    ├── main/
    │   ├── java/com/techcommerce/
    │   │   ├── config/             # Security, SiteMesh, WebSocket, Cloudinary, VNPay
    │   │   ├── common/             # Exception handler, Domain Events, EmailService
    │   │   ├── auth/               # AuthController, UserService, AddressService, JwtService, RefreshToken, OAuth2
    │   │   ├── store/              # StoreController, InventoryService, StockAlertService, StoreContext
    │   │   ├── catalog/            # Product, Variant, Category, Brand, Voucher, Wishlist, Compare, CloudinaryService
    │   │   ├── order/              # Cart (Guest+User+SaveForLater), Checkout (BuyNow), Order, ReturnRequest, VNPay, OrderExpiryJob
    │   │   ├── realtime/           # Notification, Chat, EventListener đẩy STOMP
    │   │   └── report/             # Review (ảnh + % sao), ProductQuestion (Q&A), RevenueReport
    │   ├── resources/
    │   │   ├── application.yml
    │   │   ├── application-dev.yml
    │   │   ├── application-prod.yml
    │   │   └── db/migration/       # Flyway: V1__..., V2__...
    │   └── webapp/
    │       ├── assets/             # css/, js/, img/
    │       └── WEB-INF/
    │           ├── decorators/     # web.jsp, admin.jsp, auth.jsp
    │           └── jsp/            # auth/, store/, catalog/, order/, chat/, admin/
    └── test/java/com/techcommerce/ # Unit tests & integration tests
```

## Thiết kế cơ sở dữ liệu cốt lõi

```mermaid
erDiagram
    STORES ||--o{ USERS : "gắn nhân viên"
    STORES ||--o{ STORE_INVENTORY : "tồn kho"
    STORES ||--o{ VOUCHERS : "áp dụng riêng"
    STORES ||--o{ STOCK_ALERTS : "báo có hàng"
    USERS ||--o{ REFRESH_TOKENS : "phiên đăng nhập"
    USERS ||--o{ USER_ADDRESSES : "sổ địa chỉ"
    USERS ||--o{ PASSWORD_RESET_TOKENS : "đặt lại mật khẩu"
    USERS ||--o{ WISHLIST_ITEMS : "yêu thích"
    CATEGORIES ||--o{ PRODUCTS : "phân loại"
    BRANDS ||--o{ PRODUCTS : "thương hiệu"
    PRODUCTS ||--o{ PRODUCT_VARIANTS : "biến thể SKU"
    PRODUCTS ||--o{ WISHLIST_ITEMS : "được lưu"
    PRODUCTS ||--o{ PRODUCT_QUESTIONS : "hỏi đáp"
    PRODUCT_VARIANTS ||--o{ STORE_INVENTORY : "số lượng"
    PRODUCT_VARIANTS ||--o{ STOCK_ALERTS : "theo dõi"
    USERS ||--o{ CART_ITEMS : "giỏ & mua sau"
    STORES ||--o{ CART_ITEMS : "chi nhánh chọn"
    PRODUCT_VARIANTS ||--o{ CART_ITEMS : "sản phẩm"
    USERS ||--o{ ORDERS : "đặt hàng"
    STORES ||--o{ ORDERS : "xử lý đơn"
    VOUCHERS ||--o{ ORDERS : "giảm giá"
    ORDERS ||--o{ ORDER_ITEMS : "chi tiết"
    ORDERS ||--o| RETURN_REQUESTS : "hoàn trả"
    USERS ||--o{ NOTIFICATIONS : "nhận thông báo"
    USERS ||--o{ CHAT_ROOMS : "khách hàng"
    STORES ||--o{ CHAT_ROOMS : "chi nhánh hỗ trợ"
    CHAT_ROOMS ||--o{ CHAT_MESSAGES : "tin nhắn"
    PRODUCTS ||--o{ REVIEWS : "đánh giá"
    USERS ||--o{ REVIEWS : "người viết"
    USERS ||--o{ PRODUCT_QUESTIONS : "đặt câu hỏi"
```

### Quy ước bảng và ràng buộc quan trọng

- `users`: chứa `role` (`ADMIN`, `STAFF`, `CUSTOMER`), `store_id` (NULL với khách và admin tổng, bắt buộc có giá trị với `STAFF`), `password_hash` (cho phép `NULL` với tài khoản tạo bằng Google), `auth_provider` (`LOCAL`, `GOOGLE`), `provider_id`, `failed_login_attempts` và `locked_until` (khóa tạm 15 phút sau 5 lần sai mật khẩu liên tiếp).
- `refresh_tokens`: lưu `token_hash` (SHA-256), `user_id`, `expires_at` (7 ngày), `revoked_at` để xoay vòng Refresh Token và thu hồi phiên ngay khi đổi mật khẩu, đăng xuất hoặc bị `ADMIN` khóa tài khoản mà không cần Redis.
- `password_reset_tokens`: lưu `token_hash` (SHA-256), `user_id`, `expires_at` (15 phút), `used_at` (dùng 1 lần).
- `user_addresses`: lưu sổ địa chỉ giao hàng của khách (`recipient_name`, `phone`, `address_line`, `city`, `is_default`).
- `store_inventory`: có ràng buộc `UNIQUE(store_id, variant_id)` và `CHECK (quantity >= 0)` ở mức PostgreSQL để ngăn bán âm kho.
- `vouchers`: lưu `code` duy nhất, `discount_type` (`PERCENT`, `FIXED`), `discount_value`, `min_order_amount`, `max_discount_amount`, `store_id` (NULL là áp dụng toàn chuỗi), `usage_limit`, `used_count`, `starts_at`, `ends_at`, `active` cùng ràng buộc `CHECK (used_count <= usage_limit)`.
- `wishlist_items`: lưu `UNIQUE(user_id, product_id)` để khách lưu sản phẩm yêu thích.
- `stock_alerts`: lưu `store_id`, `variant_id`, `email`, `user_id`, `notified_at`, `created_at` để gửi email tự động khi chi nhánh nhập lại hàng từ `0` lên `> 0`.
- `products`: lưu thông số kỹ thuật động (RAM, CPU, màn hình) bằng `specs_json` kiểu `JSONB` (dùng cho trang chi tiết và bảng so sánh 2–3 máy); bật extension `unaccent` để tìm kiếm tiếng Việt không dấu.
- `cart_items`: có thêm cột boolean `saved_for_later DEFAULT false` để tách mục "Lưu mua sau" ngay trên giỏ hàng mà không cần bảng riêng.
- `orders`: lưu `fulfillment_type` (`DELIVERY`, `PICKUP`), `payment_method` (`COD`, `VNPAY`), `payment_status` (`UNPAID`, `PAID`, `FAILED`, `REFUNDED`), `order_status` (`PENDING`, `CONFIRMED`, `PROCESSING`, `SHIPPING`, `READY_FOR_PICKUP`, `COMPLETED`, `CANCELLED`), `status_history_json` (`JSONB` lưu mốc thời gian từng bước cho thanh tiến trình), `voucher_id`, `voucher_code_snapshot`, `subtotal_amount`, `discount_amount`, `total_amount`, và `vnpay_txn_ref` duy nhất để đối soát IPN.
- `order_items`: lưu snapshot tên sản phẩm, tên biến thể và đơn giá tại thời điểm đặt hàng.
- `return_requests`: lưu yêu cầu hoàn trả nguyên đơn với `order_id` (`UNIQUE`), `user_id`, `store_id`, `reason`, `evidence_image_url`/`evidence_public_id` (Cloudinary), `status` (`REQUESTED`, `APPROVED`, `REJECTED`, `COMPLETED`), `restock_inventory`, `refund_amount`, `staff_note`, `created_at`, `processed_at`.
- `reviews`: có `UNIQUE(user_id, product_id, order_id)`, kèm `image_url`/`image_public_id` (Cloudinary tùy chọn) và chỉ cho phép tạo khi đơn hàng ở trạng thái `COMPLETED` (gắn nhãn "Đã mua hàng").
- `product_questions`: lưu câu hỏi công khai của khách dưới trang sản phẩm (`product_id`, `user_id`, `question`, `answer`, `answered_by`, `answered_at`, `created_at`).

## Các quyết định kiến trúc và điểm kỹ thuật cần lưu ý

1. Đóng gói `war` thay vì `jar`: Spring Boot không resolve được file trong `src/main/webapp/WEB-INF/jsp` khi đóng gói JAR thông thường. Đặt `<packaging>war</packaging>` và giữ `tomcat-embed-jasper` ở scope `compile` để vẫn chạy trực tiếp bằng lệnh `java -jar app.war` bên trong Docker container.
2. SiteMesh 3 tương thích Jakarta EE: dùng `org.sitemesh:sitemesh:3.2.2`, đăng ký bằng `FilterRegistrationBean<ConfigurableSiteMeshFilter>` chạy sau Spring Security filter. Áp dụng `web.jsp` cho giao diện khách, `admin.jsp` cho `/admin/*` và `/staff/*`, loại trừ hoàn toàn `/api/*`, `/ws/*`, `/assets/*`.
3. JWT (Access + Refresh Token), Google OAuth2, CSRF và chống thử sai mật khẩu: trình duyệt không tự đính kèm header `Authorization` khi điều hướng trang JSP. Khi đăng nhập (form thường hoặc `OAuth2AuthenticationSuccessHandler` sau khi xác nhận `email_verified = true` và `enabled = true`), server cấp Access Token 20 phút (`ACCESS_TOKEN`) và Refresh Token 7 ngày (`REFRESH_TOKEN`), cả hai đều `HttpOnly; SameSite=Lax` (bật `Secure` ở profile `prod`). `JwtAuthenticationFilter` đọc cookie trước, fallback header `Bearer`, tự xoay vòng khi `ACCESS_TOKEN` hết hạn nếu `REFRESH_TOKEN` chưa bị thu hồi trong PostgreSQL. Bật Spring Security CSRF cho mọi form JSP/AJAX và chỉ miễn trừ `/api/payments/vnpay/ipn`. Sai mật khẩu 5 lần liên tiếp khóa tạm 15 phút; xử lý an toàn trường hợp `password_hash = NULL` của tài khoản Google.
4. Trừ tồn kho, trừ lượt voucher nguyên tử và tự hủy đơn VNPay quá hạn: dùng câu lệnh SQL nguyên tử trong `@Transactional` cho cả `store_inventory` (`quantity >= :qty`) và `vouchers` (`used_count < usage_limit`). Bổ sung `@Scheduled` chạy mỗi 5 phút để tự hủy đơn `VNPAY` ở trạng thái `PENDING + UNPAID` quá 15 phút và hoàn tồn kho + lượt voucher.
5. Tiện ích mua sắm gọn nhẹ không thêm hạ tầng ngoài: giỏ hàng vãng lai (`GUEST_CART`, tối đa 20 món), sản phẩm vừa xem (`RECENTLY_VIEWED`, tối đa 8 ID) và danh sách so sánh (`COMPARE_IDS`, tối đa 3 ID đọc `specs_json`) lưu ở Cookie/HttpSession; "Lưu mua sau" dùng cột `saved_for_later` trên `cart_items`; thanh tiến trình đơn hàng dùng `status_history_json` trên `orders`; tìm kiếm không dấu dùng `unaccent` sẵn có trong PostgreSQL 16.
6. Tách rời module bằng Spring Domain Events: dùng `ApplicationEventPublisher` cho `OrderCreatedEvent`, `OrderStatusChangedEvent`, `ReturnRequestEvent` và `StockRestockedEvent`. TV2/TV3 phát event sau commit; TV1 (`EmailService`) và TV4 (`OrderNotificationListener`) lắng nghe bằng `@TransactionalEventListener(phase = AFTER_COMMIT)` để tránh phụ thuộc vòng và tránh lỗi SMTP làm rollback giao dịch.
7. WebSocket và HTTPS qua Cloudflare Tunnel + Nginx: `HandshakeInterceptor` xác thực JWT từ cookie `ACCESS_TOKEN`; kiểm tra quyền subscribe `/topic/store/{storeId}/orders` để nhân viên chi nhánh A không đọc được đơn chi nhánh B. File `nginx/default.conf` cấu hình `proxy_http_version 1.1`, `Upgrade $http_upgrade`, `Connection "upgrade"` cho `/ws` và truyền `X-Forwarded-Proto` / `X-Forwarded-Host`; bật `server.forward-headers-strategy=framework` trong `application-prod.yml`.
8. Duy trì server trên máy cá nhân TV1 với tên miền cố định `https://techcommerce.store` và dự phòng khi tắt máy:
   - Môi trường dev (`docker-compose.yml`, project `techcommerce-dev`) chạy PostgreSQL 16 + Mailpit cục bộ trên máy từng thành viên để lập trình và chạy `mvn test` độc lập, không tiêu tốn hạn mức compute của Neon.
   - Môi trường server duy trì (`docker-compose.prod.yml`, project `techcommerce-prod`) gồm `nginx` + `app` + `cloudflared` (Named Tunnel bằng `CLOUDFLARE_TUNNEL_TOKEN`), trỏ CSDL tới **Neon.tech PostgreSQL 16 (miễn phí, `sslmode=require`)** dùng chung. Không chiếm cổng `8080`/`5432` của máy dev và không cần mở port router.
   - Cấu hình HikariCP cho `prod` với `minimum-idle=0`, `idle-timeout=60000`, `max-lifetime=300000` (và tách direct URL cho Flyway nếu dùng pooled endpoint của Neon). Endpoint `/health-jsp` không truy vấn DB để UptimeRobot ping mỗi 5 phút không làm thức DB liên tục.
   - Đặt `restart: unless-stopped` cho container prod, cài GitHub Actions Self-hosted Runner dạng Windows Service trên máy TV1 (job `deploy` đặt `timeout-minutes: 5`). Khi máy TV1 lỡ tắt, thành viên dự phòng (TV2) chạy `docker compose -p techcommerce-prod -f docker-compose.prod.yml pull && docker compose -p techcommerce-prod -f docker-compose.prod.yml up -d` với cùng `.env` để tên miền hoạt động lại ngay với nguyên vẹn dữ liệu trên Neon.
9. Gửi email SMTP bất đồng bộ: cài đặt `EmailService` dùng chung trong `common/` với `@Async` (`@EnableAsync`) phục vụ quên mật khẩu, xác nhận đơn hàng, thông báo hoàn trả và báo khi có hàng lại.
10. Tiêu chuẩn bảo mật xuyên suốt (thuần stack): bật HTTP Security Headers (`X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN`, `Referrer-Policy`) qua Spring Security/Nginx; chống IDOR bằng điều kiện `user_id`/`store_id` trực tiếp trong Repository; mọi dữ liệu người dùng trên JSP xuất qua `<c:out>`; kiểm tra nội dung ảnh thực tế bằng `ImageIO.read()` trong `CloudinaryService`; Checkout luôn tính lại đơn giá từ `product_variants` và giảm giá từ `VoucherService` ở phía server; cấu hình `limit_req_zone` trong `nginx/default.conf` chống spam `/auth/forgot-password`, đăng ký và gửi Q&A/chat.
11. Tiêu chuẩn hiệu năng và chống giật lag (không thêm hạ tầng ngoài): chọn region **Singapore (`ap-southeast-1`)** trên Neon.tech; đặt `spring.jpa.open-in-view=false`; tạo đầy đủ Index PostgreSQL trong `V1`–`V4` và dùng `@EntityGraph`/`JOIN FETCH`/DTO projection triệt tiêu lỗi N+1; bật `@EnableCaching` (Spring Cache in-memory có sẵn) cho `stores`, `categories`, `brands` kèm `@CacheEvict` khi quản trị chỉnh sửa; dùng URL transform Cloudinary (`f_auto,q_auto,w_600,c_limit` cho danh sách, `w_1200` cho chi tiết) + `loading="lazy"`; bật `gzip on` và `Cache-Control` cho `/assets/**` trên Nginx; bắt buộc phân trang `Pageable`, debounce 300ms cho autocomplete và giới hạn JVM `-Xms256m -Xmx512m` trong `Dockerfile`.

## Phân chia công việc và tiến độ thực tế cho 4 thành viên (cập nhật 08/12/2026)

| Thành viên | Vai trò chính | Package & Thư mục thực tế | Đã hoàn thành (đang chạy live) | Hạng mục còn lại (Backlog) | Tiến độ |
|---|---|---|---|---|---|
| TV1 (`Tam`) | Tech Lead, Auth, Layout & DevOps | `config/`, `auth/`, `common/` (`EmailService`, `DomainEvents`, `GlobalExceptionHandler`, `ValidationUtils`), `decorators/`, `docker/`, `.github/` | Khởi tạo WAR + Flyway `V1`..`V5`; SiteMesh 3 + 3 decorator + Tailwind/Lucian UI + Dark/Light WCAG 2.2 AA + `initSoftActions()` chống reload; Spring Security 6 + JWT HttpOnly + `token_version` + Google OAuth2 + OTP 6 số + CSRF + khóa 15 phút khi sai 5 lần; hồ sơ, sổ địa chỉ, quên mật khẩu SMTP, quản lý `STAFF` gắn 3 chi nhánh (`HN-01`, `HCM-01`, `DN-01`); Docker non-root, Nginx, Cloudflare Tunnel `techcommerce.store`, Supabase PostgreSQL, CI/CD GHCR + Self-Hosted Runner, QA V1 đến V4 (`78/78` tests, 81 commit) | Duy trì vận hành, duyệt PR và diễn tập chuyển máy dự phòng TV2 | 100% (Task 1, 2, 3, 4, 19, 20, 21 phần nền tảng) |
| TV2 (`KhoaMai25`) | Chuỗi cửa hàng, Catalog, Tồn kho, Voucher & Tiện ích chọn mua | `store/`, `commerce/` (`Category`, `Brand`, `Product`, `BranchInventory`, `Voucher`, `WishlistItem`, `CommerceService`), `common/StorefrontUiController`, `common/AdminUiController`, `jsp/store/`, `jsp/product/`, `jsp/admin/stores/`, `catalog/`, `inventory/`, `vouchers/` | CRUD chi nhánh + `/stores` + `/stores/select` giữ nguyên bộ lọc query; CRUD danh mục, thương hiệu, sản phẩm (slug tiếng Việt, kiểm tra URL ảnh an toàn, `@Cacheable`/`@CacheEvict`, `JOIN FETCH`); quản lý tồn kho theo chi nhánh tách quyền `STAFF` và trừ kho nguyên tử; tìm kiếm/lọc/sắp xếp + gợi ý `/api/products/suggest`; quản trị và trừ/hoàn lượt voucher nguyên tử; so sánh tối đa 4 sản phẩm (`/compare`) và yêu thích (`/wishlist`, đồng bộ DB + session) *(15 commit trên `develop`)* | **Đã code xong 5 commit trên `origin/feature/tv2-backlog-completion` (`bcfee2b..258bfde`, `84/84` tests xanh)** gồm `CloudinaryService`, Flyway `V6` (`product_variants`, `stock_alerts`), `RECENTLY_VIEWED` — cần **rebase/cherry-pick và merge vào `develop`** | ~75% trên `develop` (100% sau khi merge nhánh TV2) |
| TV3 (`baohuy110506`) | Giỏ hàng, Đặt hàng, Quản lý đơn, Hoàn trả & VNPay | `commerce/` (`ShopOrder`, `OrderItem`, `ReturnRequest`, `CommerceGuestCartMerger`, `VnpaySignatureVerifier`, `CommerceService`), `jsp/cart/`, `jsp/order/`, `jsp/admin/orders/`, `jsp/admin/returns/` | Giỏ hàng vãng lai (`HttpSession`) tự gộp khi đăng nhập thường/OTP/Google + Lưu mua sau; Checkout hỗ trợ Mua ngay, giao tận nơi / nhận tại quầy, điền sẵn địa chỉ thật, chống gửi trùng (`checkoutToken` + `orders.idempotency_key`), tự xóa voucher cũ không hợp lệ, trừ kho & voucher nguyên tử + gửi mail xác nhận; VNPay Sandbox outbound HMAC-SHA512 (`/orders/{code}/pay`, `vnp_ExpireDate` 15 phút) + Return URL (`/payments/vnpay/return`) + nút thanh toán lại; `@Scheduled` tự hủy đơn quá hạn (`15` phút `VNPAY`, `24` giờ `PICKUP + COD`) và hoàn kho/voucher đúng 1 lần; quản lý đơn theo máy trạng thái + xác nhận thu tiền COD + tách quyền `STAFF`; đổi trả 7 ngày (`/orders/{id}/return`, `/admin/returns`) chống IDOR/trùng lặp, hoàn kho đúng 1 lần và đồng bộ `RETURNED`/`REFUNDED` *(8 commit trên `develop`)* | **Thiếu commit backlog**: Endpoint VNPay IPN server-to-server (`/api/payments/vnpay/ipn`, Task 12), nút khách tự hủy đơn `PENDING` + "Mua lại" + thanh tiến trình `status_history_json` (Task 13), và kiểm thử giao dịch VNPay thật khi nạp `VNPAY_TMN_CODE`/`VNPAY_HASH_SECRET` lên GitHub Secrets | ~85% (xong lõi Task 10-14, còn IPN và tiện ích phụ) |
| TV4 (`huynhvietchung`) | Realtime, Chat, Đánh giá, Q&A & Báo cáo | `commerce/` (`SupportMessage`, `ProductQuestion`, `CommerceService`), `auth/AdminUserController` (dashboard + CSV), `jsp/admin/support/chat.jsp`, `jsp/admin/dashboard.jsp` | Chat hỗ trợ theo chi nhánh (`support_messages`, widget nổi `.u450` trên storefront và `/admin/chat` + `/admin/chat/reply`, escape XSS); Hỏi đáp công khai dưới trang sản phẩm (`product_questions`, `POST /products/{slug}/questions`, `/admin/questions` + trả lời công khai, escape XSS); Dashboard báo cáo doanh thu ròng (`/admin/dashboard`, loại trừ đơn `CANCELLED`/`RETURNED`/`REFUNDED`, chỉ tính đơn `PAID`, `STAFF` chỉ xem chi nhánh mình, biểu đồ Lucian) + xuất CSV UTF-8 BOM (`/admin/dashboard/export.csv`) chống CSV Formula Injection *(7 commit trên `develop`)* | **Thiếu commit backlog**: Tầng WebSocket STOMP/SockJS (`/ws`) + `HandshakeInterceptor` JWT + bảng `notifications`/`chat_rooms` đẩy thông báo và chat không cần reload (Task 15 và phần realtime Task 16); bảng `reviews` đánh giá có nhãn "Đã mua hàng", ảnh Cloudinary và biểu đồ % 1-5 sao (Task 17; tạo migration từ `V7__...` sau khi merge `V6` của TV2) | ~60% (xong Task 18 + Q&A + Chat HTTP, còn WebSocket và Reviews) |

### Flyway migrations thực tế đã áp dụng (`src/main/resources/db/migration/`)

- `V1__init_stores_and_users.sql`: `stores`, `users`, `user_addresses`, `password_reset_tokens`, `refresh_tokens`.
- `V2__add_email_verification_otps.sql`: `email_verification_otps` (xác thực OTP 6 chữ số khi đăng ký).
- `V3__init_commerce_modules.sql`: `categories`, `brands`, `products`, `branch_inventories`, `vouchers`, `orders`, `order_items`, `return_requests`, `product_questions`, `support_messages`, `wishlist_items` (tổng 17 bảng nghiệp vụ).
- `V4__security_and_commerce_constraints.sql`: `users.token_version`, `orders.stock_restored`, `orders.payment_txn_ref` và các index kiểm soát toàn vẹn.
- `V5__v3_checkout_idempotency_and_indexes.sql`: `orders.idempotency_key` (`UNIQUE`) và index tối ưu truy vấn.
- Ghi chú: trên nhánh `origin/feature/tv2-backlog-completion`, TV2 đã tạo `V6` (`product_variants`, `stock_alerts`). Sau khi rebase/merge nhánh TV2 vào `develop`, TV4 tạo migration tiếp theo từ `V7__...` cho `notifications`, `chat_rooms`, `reviews`; tuyệt đối không chỉnh sửa `V1`..`V5`.

### Quy tắc phối hợp Git, biến môi trường và tránh xung đột

- Nhánh mặc định: `main` (chỉ merge khi release ổn định, kích hoạt CD deploy qua Self-hosted Runner), `develop` (nhánh tích hợp hàng ngày), nhánh tính năng đặt tên `feat/m1-auth`, `feat/m2-inventory`, `feat/m3-vnpay`, `feat/m4-chat`.
- Mọi thay đổi ở `pom.xml`, `SecurityConfig`, `decorators/`, và `db/migration/` phải được TV1 duyệt PR trước khi merge vào `develop`.
- Trước khi sang Giai đoạn 2, chốt sớm các hợp đồng dùng chung trong `common/`: `EmailService`, `DomainEvents` (`OrderCreatedEvent`, `OrderStatusChangedEvent`, `ReturnRequestEvent`, `StockRestockedEvent`), `GuestCartMerger` (interface để TV1 gọi sau đăng nhập thường/Google và TV3 cài đặt ở Task 10 không sửa vào `auth/`), `AddressService` (TV1), `CloudinaryService` và `VoucherService` (TV2).
- Quy tắc đồng bộ `.env` và bí mật: tuyệt đối không commit `.env` hay `.env.prod` lên Git; khi thêm biến mới (như VNPay, Cloudinary, Google, SMTP), thành viên commit tên biến rỗng vào `.env.example` và đặt giá trị mặc định rỗng trong `application-dev.yml` để không làm lỗi máy thành viên khác; chia sẻ bộ key sandbox dev trong kênh nội bộ nhóm; TV1 nạp giá trị thật production vào **GitHub Repository Secrets** để `cd.yml` tự sinh `.env.prod` khi deploy.
- Dải số Flyway dự kiến để tránh đụng độ:
  - `V1`: `stores`, `users`, `password_reset_tokens`, `refresh_tokens`, `user_addresses` (TV1)
  - `V2`: extension `unaccent`, `categories`, `brands`, `products`, `product_variants`, `store_inventory`, `vouchers`, `wishlist_items`, `stock_alerts` (TV2)
  - `V3`: `cart_items` (kèm `saved_for_later`), `orders` (kèm `status_history_json`), `order_items`, `return_requests` (TV3)
  - `V4`: `notifications`, `chat_rooms`, `chat_messages`, `reviews` (kèm ảnh Cloudinary), `product_questions` (TV4)
  - `V5`: seed dữ liệu mẫu 3 chi nhánh, tài khoản admin/staff/customer, sản phẩm, tồn kho và 2 mã giảm giá mẫu (TV1 + TV2 phối hợp)

#### Bảng quy ước đường dẫn URL thực tế theo thành viên (khớp `SecurityConfig` và `SiteMeshConfig`)

| Thành viên | Đường dẫn công khai / Khách hàng đang chạy | Đường dẫn quản trị / API đang chạy (và backlog) |
|---|---|---|
| TV1 | `/`, `/health-jsp`, `/auth/**`, `/profile/**`, trang lỗi `/error` (`400`/`403`/`404`/`500`) | `/api/health`, `/admin/users/**` |
| TV2 | `/stores`, `/stores/select`, `/products`, `/products/{slug}`, `/compare`, `/compare/toggle`, `/wishlist`, `/wishlist/toggle` | `/api/products/suggest`, `/admin/stores/**`, `/admin/catalog/**`, `/admin/inventory/**`, `/admin/vouchers/**` *(backlog: `/api/stock-alerts/**`, upload Cloudinary)* |
| TV3 | `/cart/**`, `/checkout`, `/order/success`, `/orders`, `/orders/{orderCode}/pay`, `/orders/{id}/return`, `/payments/vnpay/return` | `/admin/orders/**`, `/admin/returns/**` *(backlog: `/api/payments/vnpay/ipn` miễn CSRF)* |
| TV4 | `/products/{slug}/questions`, widget chat storefront | `/admin/dashboard`, `/admin/dashboard/export.csv`, `/admin/chat/**`, `/admin/questions/**` *(backlog: `/ws/**`, `/api/notifications/**`, `/api/reviews/**`)* |

## Lộ trình thực hiện theo 5 giai đoạn

| Giai đoạn | Mục tiêu chặng (Checkpoint) | TV1 | TV2 | TV3 | TV4 |
|---|---|---|---|---|---|
| Giai đoạn 1 | Nền tảng, Layout & Xác thực JWT + Refresh + Google trên Docker local | Task 1, 2, 3, 4 (Bootstrap, SiteMesh, Auth/JWT/Refresh/Google, Hồ sơ/Địa chỉ/SMTP/Staff, V1) | Task 5 (CloudinaryService & CRUD chi nhánh) | Chuẩn bị schema V3, dựng entity & unit test tính tiền/giỏ | Chuẩn bị schema V4, dựng WebSocketConfig & kiểm tra STOMP |
| Giai đoạn 2 | Chuỗi cửa hàng, Catalog, Tồn kho, Voucher & Tiện ích chọn mua | Task 19 (GitHub Actions CI) + hỗ trợ duyệt PR migration & Security | Task 6, 7, 8, 9 (Catalog, Tồn kho + Tìm kiếm `unaccent`/Autocomplete/Liên quan/Dự kiến giao, Voucher, So sánh + Vừa xem + Wishlist + Báo có hàng) | Task 10 (Giỏ hàng vãng lai + thành viên + Lưu mua sau) | Task 15 (WebSocket JWT & thông báo realtime nghe event mẫu) |
| Giai đoạn 3 | Giỏ hàng, Đặt hàng (Mua ngay), Thanh toán VNPay & Hoàn trả hàng | Hỗ trợ Security/CSRF cho checkout, guest-cart merge & WS auth | Tối ưu query JPA (tránh N+1), hỗ trợ tích hợp tồn kho & voucher | Task 11, 12, 13, 14 (Checkout địa chỉ/voucher/Mua ngay/COD/email, VNPay + job 15 phút, Quản lý đơn + Stepper + Mua lại, Hoàn trả hàng) | Task 16 (Chat khách hàng – nhân viên chi nhánh) |
| Giai đoạn 4 | WebSocket hoàn chỉnh, Đánh giá/Q&A, Báo cáo & Docker Production | Task 20 (Dockerfile prod, Nginx WS, Cloudflare Named Tunnel `techcommerce.store` + Neon, CD Self-hosted Runner) | Hỗ trợ kiểm thử tích hợp tồn kho, voucher, báo có hàng & hoàn trả | Hỗ trợ đồng bộ event hoàn trả và dữ liệu đơn `REFUNDED` cho báo cáo | Task 17, 18 (Đánh giá có ảnh/phân bố sao/Đã mua + Hỏi đáp Q&A, Dashboard doanh thu trừ `REFUNDED`, Chart.js + CSV) |
| Giai đoạn 5 | Kiểm thử end-to-end, Diễn tập dự phòng & Bàn giao | Task 21 (Kiểm thử bảo mật, diễn tập chuyển máy dự phòng + rollback) | Task 21 (Seed data `V5` gồm cả voucher, kiểm thử tồn kho đa chi nhánh) | Task 21 (Kiểm thử VNPay trên `techcommerce.store`, hoàn trả, job hủy treo, đặt đồng thời) | Task 21 (Kiểm thử WebSocket WSS qua Cloudflare Tunnel + Nginx, viết `README.md`) |

## Danh sách task tổng quan

Chi tiết từng task kèm tiêu chí nghiệm thu, lệnh kiểm chứng và danh sách file nằm trong [todo.md](file:///e:/TechCommerce/tasks/todo.md).

### Giai đoạn 1: Nền tảng, Layout & Xác thực (Hoàn thành 100%)
- `[x]` Task 1: Khởi tạo dự án Spring Boot 3 (WAR), PostgreSQL, Flyway `V1`..`V5` và Docker Compose local `[TV1]`
- `[x]` Task 2: Cấu hình SiteMesh 3.2 và khung giao diện (`web.jsp`, `admin.jsp`, `auth.jsp`, Tailwind/Lucian UI, `initSoftActions`) `[TV1]`
- `[x]` Task 3: Xác thực Spring Security 6 + JWT (Access + Refresh Token + `token_version`), Google OAuth2, OTP email 6 số, CSRF và chống thử sai mật khẩu `[TV1]`
- `[x]` Task 4: Hồ sơ, sổ địa chỉ giao hàng, quên mật khẩu (SMTP) và phân quyền nhân viên theo chi nhánh `[TV1]`

### Giai đoạn 2: Chuỗi cửa hàng, Sản phẩm, Tồn kho, Mã giảm giá & Tiện ích chọn mua (Xong lõi, còn backlog nâng cao)
- `[~]` Task 5: Quản lý chuỗi chi nhánh + chọn chi nhánh giữ bộ lọc trên storefront *(đã xong CRUD + cookie; còn `CloudinaryService` upload thật)* `[TV2]`
- `[~]` Task 6: Quản trị danh mục, thương hiệu, sản phẩm *(đã xong CRUD + `@Cacheable` + kiểm tra URL ảnh; còn bảng `product_variants` JSONB + upload Cloudinary)* `[TV2]`
- `[~]` Task 7: Quản lý tồn kho theo chi nhánh, tìm kiếm/lọc, gợi ý `/api/products/suggest` *(đã xong lõi; còn `RECENTLY_VIEWED` cookie và `StockRestockedEvent`)* `[TV2]`
- `[x]` Task 8: Quản lý và xác thực nguyên tử mã giảm giá (`vouchers`) toàn chuỗi hoặc theo chi nhánh `[TV2]`
- `[~]` Task 9: So sánh cấu hình sản phẩm và Wishlist *(đã xong `/compare` tối đa 4 máy và `/wishlist`; còn `stock_alerts` báo khi có hàng)* `[TV2]`

### Giai đoạn 3: Giỏ hàng, Đặt hàng, Thanh toán & Hoàn trả (Xong lõi, còn IPN và tiện ích phụ)
- `[x]` Task 10: Giỏ hàng khách vãng lai (tự gộp khi đăng nhập thường/OTP/Google), thành viên gắn chi nhánh và "Lưu mua sau" `[TV3]`
- `[x]` Task 11: Đặt hàng (sổ địa chỉ, voucher, nút "Mua ngay", giao tận nơi/nhận tại chi nhánh, chống gửi trùng `idempotency_key`, trừ kho & voucher nguyên tử, COD + email xác nhận) `[TV3]`
- `[~]` Task 12: Tích hợp VNPay Sandbox (Return URL + `vnp_ExpireDate` 15 phút) và `@Scheduled` tự hủy đơn quá hạn (`15` phút `VNPAY`, `24` giờ `PICKUP + COD`) *(đã xong Return URL + job tự hủy; còn endpoint IPN `/api/payments/vnpay/ipn` và nạp key Sandbox production)* `[TV3]`
- `[~]` Task 13: Quản lý đơn hàng cho khách, nhân viên chi nhánh (tách quyền `store_id`, xác nhận thu COD) và quản trị tổng *(đã xong vòng đời đơn; còn nút khách tự hủy, "Mua lại" và `status_history_json` stepper)* `[TV3]`
- `[x]` Task 14: Quản lý yêu cầu hoàn trả hàng 7 ngày theo chi nhánh (`return_requests`, chống IDOR/trùng lặp, hoàn kho đúng 1 lần, đồng bộ `RETURNED`/`REFUNDED`) `[TV3]`

### Giai đoạn 4: Realtime, Chat, Đánh giá, Q&A & Báo cáo (Xong Dashboard, Q&A và Chat HTTP; còn WebSocket và Reviews)
- `[ ]` Task 15: Cấu hình WebSocket STOMP/SockJS kèm xác thực JWT và thông báo đơn hàng/hoàn trả realtime (`notifications`) `[TV4]`
- `[~]` Task 16: Chat hỗ trợ giữa khách hàng và nhân viên theo chi nhánh *(đã xong luồng DB `support_messages` + widget nổi + `/admin/chat`; còn nâng cấp đẩy tin nhắn realtime qua STOMP)* `[TV4]`
- `[~]` Task 17: Hỏi đáp công khai (`product_questions`) và Đánh giá sản phẩm *(đã xong Q&A trên trang sản phẩm + `/admin/questions`; còn bảng `reviews` kèm ảnh Cloudinary và biểu đồ % sao)* `[TV4]`
- `[x]` Task 18: Dashboard báo cáo doanh thu ròng (loại trừ `CANCELLED`/`RETURNED`/`REFUNDED`, chỉ tính `PAID`), đơn hàng theo chi nhánh và xuất CSV chống Formula Injection `[TV4]`

### Giai đoạn 5: CI/CD, Docker Production, Cloudflare Tunnel & Kiểm thử hoàn thiện (CI/CD và Production đã xong)
- `[x]` Task 19: Thiết lập GitHub Actions CI (`78/78` tests H2 + PostgreSQL 16 + `jacoco:check` + Docker build) `[TV1]`
- `[x]` Task 20: Đóng gói Docker Production, Nginx, Cloudflare Named Tunnel (`https://techcommerce.store` + Supabase PostgreSQL) và CD Self-hosted Runner `[TV1]`
- `[~]` Task 21: Seed dữ liệu mẫu (`DemoDataSeeder` + `CommerceDataSeeder`), kiểm thử end-to-end 4 vòng QA (V1-V4) và rà soát bảo mật *(đã hoàn thành QA V4 live trên `techcommerce.store`; còn diễn tập máy dự phòng TV2 và kiểm thử lại sau khi hoàn tất backlog TV2/TV3/TV4)* `[Cả nhóm]`

## Rủi ro và biện pháp giảm thiểu

| Rủi ro | Mức độ | Biện pháp giảm thiểu |
|---|---|---|
| JSP không render được khi đóng gói Docker (404 Whitelabel) | Cao | Chốt sớm `<packaging>war</packaging>` và test chạy `java -jar target/*.war` trong Docker ngay tại Task 1 |
| Xung đột SiteMesh 3 cũ (`javax.servlet`) với Spring Boot 3 (`jakarta.servlet`) | Cao | Ghim cố định `org.sitemesh:sitemesh:3.2.2`, kiểm chứng ghép decorator ở Task 2 trước khi chia nhánh |
| Lỗ hổng CSRF khi lưu JWT/Refresh Token trong Cookie | Cao | Bật CSRF cho mọi form JSP và AJAX POST/PUT/DELETE, đặt `SameSite=Lax`, chỉ miễn trừ endpoint VNPay IPN |
| Bán vượt tồn kho hoặc vượt lượt mã giảm giá khi đặt đồng thời | Cao | Ràng buộc `CHECK` ở PostgreSQL kết hợp câu lệnh SQL `UPDATE ... WHERE` nguyên tử cho cả `store_inventory` và `vouchers` |
| Phạm vi 21 task khá dày cho nhóm 4 người | Cao | Tái sử dụng triệt để bảng và dịch vụ có sẵn (Cookie cho Compare/Recently Viewed, cột `saved_for_later` trên `cart_items`, `status_history_json` trên `orders`); ưu tiên chốt xong đường chạy chính ở Giai đoạn 1–3 trước khi đánh bóng các tiện ích phụ |
| Lỗi gửi SMTP (Gmail App Password) làm chậm/lỗi đặt hàng hoặc báo có hàng | Trung bình | Gửi email bằng `@Async` sau `AFTER_COMMIT`, ghi log lỗi và không rollback giao dịch; dùng Mailpit trên Docker local khi dev |
| UptimeRobot ping liên tục làm DB Neon Free hết giờ compute | Trung bình | Endpoint `/health-jsp` chỉ trả về trạng thái app, không gọi truy vấn DB; cấu hình HikariCP `minimum-idle=0` |
| Self-hosted Runner ngừng chạy khi tắt máy TV1 làm CD treo chờ | Trung bình | Tách job `build-and-push` (`ubuntu-latest`) và `deploy` (`self-hosted`, `timeout-minutes: 5`); hỗ trợ bật máy dự phòng TV2 với cùng `CLOUDFLARE_TUNNEL_TOKEN` |
| WebSocket ngắt kết nối hoặc lỗi redirect HTTP/HTTPS qua Cloudflare Tunnel + Nginx | Trung bình | Cấu hình `proxy_http_version 1.1`, `Upgrade`, `Connection "upgrade"`, `X-Forwarded-Proto` trong `nginx/default.conf` và bật `server.forward-headers-strategy=framework` |

## Các yêu cầu đã chốt

- Giữ nguyên 100% ràng buộc công nghệ: Spring Boot 3, JSP/JSTL, Bootstrap 5, JPA, PostgreSQL 16, SiteMesh 3, JWT, WebSocket, Cloudinary (không thêm Redis, Elasticsearch hay Message Queue).
- Public tên miền cố định `https://techcommerce.store` bằng Cloudflare Named Tunnel (`CLOUDFLARE_TUNNEL_TOKEN`) chạy Docker Compose trên máy cá nhân TV1, kết hợp UptimeRobot ping `https://techcommerce.store/health-jsp` và khả năng bật máy dự phòng TV2 tức thì.
  - Google OAuth2 Redirect URI: `https://techcommerce.store/login/oauth2/code/google` (prod) và `http://localhost:8080/login/oauth2/code/google` (dev).
  - VNPay Sandbox URL: Return `https://techcommerce.store/payments/vnpay/return`, IPN `https://techcommerce.store/api/payments/vnpay/ipn`.
  - WebSocket endpoint: `wss://techcommerce.store/ws`.
- PostgreSQL 16 chạy Docker local khi dev/test và dùng Neon.tech miễn phí cho môi trường demo chung để chuyển máy dự phòng không mất dữ liệu.
- Đã có tài khoản Cloudinary và VNPay Sandbox (nạp qua `.env` và GitHub Secrets).
- Phân quyền `STAFF`: chỉ cập nhật tồn kho, hỗ trợ chat và xử lý đơn/hoàn trả tại đúng chi nhánh được gán (`store_id`); riêng Hỏi đáp công khai sản phẩm (`product_questions` dùng chung toàn chuỗi), cả `STAFF` và `ADMIN` đều được trả lời (hiển thị nhãn "Nhân viên TechCommerce"), còn `ADMIN` có quyền xóa nội dung vi phạm.
- Đầy đủ trải nghiệm mua sắm (so sánh cấu hình, vừa xem gần đây, Wishlist, Lưu mua sau, Mua ngay, báo khi có hàng, dự kiến giao/nhận, thanh tiến trình đơn hàng, đánh giá kèm ảnh + phân bố sao + Đã mua hàng, Q&A công khai, hoàn trả hàng 7 ngày, Google OAuth2, email SMTP bất đồng bộ) trong 21 task.
