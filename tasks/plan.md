# Kế hoạch triển khai: Website bán hàng TechCommerce (mô hình chuỗi cửa hàng)

## Tổng quan và trạng thái hiện tại (cập nhật 24/12/2026)

TechCommerce là hệ thống thương mại điện tử bán thiết bị công nghệ vận hành theo mô hình chuỗi cửa hàng (`HN-01`, `HCM-01`, `DN-01`), đã triển khai live tại `https://techcommerce.store` và hợp nhất đầy đủ mã nguồn của cả 4 thành viên lên `develop` (đến commit `0419258`).

Trạng thái thực tế sau 5 vòng kiểm thử QA (`docs/qa/FULL-WEBSITE-QA-REPORT-V5-2026-12-22.md`), chuỗi khắc phục lỗi/gia cố production (`docs/reports/`) và tối ưu giao diện/hiệu năng:
- Cơ sở dữ liệu chạy trên **Supabase PostgreSQL 17** (Docker PostgreSQL 16 khi dev local) với **11 bản Flyway migration (`V1` đến `V11`, bật `out-of-order`)** và **21 bảng nghiệp vụ**.
- Bộ kiểm thử tự động đạt **163 tests** trên **37 lớp test**, ngưỡng JaCoCo vượt chuẩn, tích hợp CI/CD GitHub Actions (GHCR + Self-Hosted Runner trên Windows) và Cloudflare Named Tunnel.
- Toàn bộ phân hệ nghiệp vụ đã hoàn thiện mã nguồn và kiểm thử tự động: xác thực JWT HttpOnly + `token_version` + Google OAuth2 + OTP email 6 số (layout `/auth/*` căn giữa), chọn chi nhánh đồng bộ tồn kho, danh mục mở rộng (13 danh mục, 27 thương hiệu, 64+ sản phẩm có `specs_json` chi tiết `V10`, biến thể `product_variants`, bộ lọc accordion theo danh mục) + upload ảnh thật `CloudinaryService`, tồn kho/voucher nguyên tử (hỗ trợ điều kiện thanh toán/nhận hàng/danh mục `V9` và phạm vi vùng/chi nhánh `V11`), tìm kiếm + gợi ý `/api/products/suggest` + recent/hot search, so sánh 4 máy cùng danh mục có khay nổi & lọc khác biệt thông số + yêu thích + `RECENTLY_VIEWED` + `stock_alerts` tự gửi mail, giỏ hàng vãng lai tự gộp + Lưu mua sau + Mua ngay, Checkout có `checkoutToken` và `idempotency_key`, VNPay Sandbox Return URL + IPN `/api/payments/vnpay/ipn` + `@Scheduled` tự hủy đơn quá hạn (`15` phút `VNPAY`, `24` giờ `PICKUP + COD`), khách hủy đơn `PENDING` + Mua lại + lịch sử trạng thái `V8` `status_history_json`, đổi trả 7 ngày, WebSocket STOMP/SockJS `/ws` + JWT + `notifications` realtime, chat hỗ trợ realtime 2 chiều (popup kiểu Messenger chọn chi nhánh), đánh giá `reviews` có ảnh Cloudinary + biểu đồ % sao + Q&A, Dashboard 6 KPI + biểu đồ SVG + xuất CSV chống Formula Injection.
- Phần việc còn lại trước nghiệm thu cuối: kiểm thử thủ công trực tiếp trên production với key VNPay Sandbox thật, `wss://techcommerce.store/ws`, upload ảnh Cloudinary thật và diễn tập bật máy dự phòng TV2.

## Ngăn xếp công nghệ thực tế (giữ nguyên ràng buộc)

| Thành phần | Phiên bản / Thư viện đang dùng | Vai trò |
|---|---|---|
| Runtime & Build | Java 17/21 (LTS), Maven Wrapper, packaging `war` | Biên dịch và đóng gói executable WAR chạy được JSP trong Docker |
| Backend Framework | Spring Boot `3.3.5` (Web, Data JPA, Security, OAuth2 Client, Validation, Mail, Scheduling, Caching, WebSocket starter) | Nghiệp vụ, bảo mật, đăng nhập Google, CSDL, email SMTP bất đồng bộ và tác vụ định kỳ tự hủy đơn treo |
| View & Layout | JSP, Jakarta JSTL 3.0 (`jakarta.servlet.jsp.jstl`), `tomcat-embed-jasper`, SiteMesh `3.2.2` | Render giao diện phía server và ghép 3 layout `web.jsp`, `admin.jsp`, `auth.jsp` |
| Frontend UI | Tailwind static build (`tailwind.min.css`), Bootstrap Icons, Lucian UI components (`lucian-components.js`), Dark/Light mode WCAG 2.2 AA | Giao diện responsive, thao tác mềm không reload trang (`initSoftActions`), biểu đồ báo cáo doanh thu |
| Cơ sở dữ liệu | PostgreSQL 17 (Supabase Prod) / PostgreSQL 16 (Docker Local) / H2 (Test) + Flyway `V1`..`V11` | Lưu trữ quan hệ 21 bảng nghiệp vụ, quản lý migration tự động |
| Xác thực | Spring Security 6 + `jjwt 0.12.6` + Google OAuth2 + OTP Email | Access Token + Refresh Token lưu bản băm trong PostgreSQL (HttpOnly Cookie) + `token_version` thu hồi tức thì |
| Ảnh & Tài nguyên | Cloudinary SDK (`CloudinaryConfig`, `CloudinaryService`, `ReviewImageStorage`) + kiểm tra `ImageIO.read()` | Upload/xóa ảnh thật cho cửa hàng, sản phẩm/biến thể và đánh giá, chặn file giả mạo |
| Email SMTP | Spring Mail (`JavaMailSender`) + `@Async` (`EmailService`, `EmailTemplate`) | Gửi email OTP đăng ký, quên mật khẩu, xác nhận đơn hàng, hoàn trả và báo có hàng bất đồng bộ |
| Thanh toán | COD + VNPay Sandbox (HMAC-SHA512 Return URL + IPN `/api/payments/vnpay/ipn`, `vnp_ExpireDate` 15 phút, `@Scheduled` tự hủy đơn quá hạn) | Thanh toán khi nhận hàng, thanh toán trực tuyến, đối soát IPN và tự hoàn kho/voucher khi quá hạn |
| Đóng gói, Public & CI/CD | Docker (multi-stage non-root), Docker Compose, Nginx (gzip + rate-limit + cache + WS upgrade), Cloudflare Named Tunnel (`https://techcommerce.store`), GitHub Actions + Self-hosted Runner, GHCR | Chạy 163 tests (37 lớp test) + JaCoCo, build/push image, deploy tự động |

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
├── docs/
│   ├── assets/                     # Hình ảnh/banner dùng cho tài liệu
│   ├── qa/                         # Báo cáo kiểm thử QA V1..V5 và kết quả regression
│   └── reports/                    # audit/, implementation-plan/, implementation-evidence/, remediation-plan/, remediation-execution/
├── tasks/
│   ├── plan.md                     # Tài liệu kiến trúc và kế hoạch triển khai
│   └── todo.md                     # Danh sách 21 tác vụ và tiến độ nghiệm thu
├── tools/
│   └── product-bot/                # Công cụ Python thu thập & chuẩn hóa dữ liệu sản phẩm (out/ được gitignore)
├── Dockerfile                      # Multi-stage: maven build -> temurin-17-jre-alpine
├── docker-compose.yml              # Môi trường local (postgres + mailpit)
├── docker-compose.prod.yml         # Môi trường production (nginx + app + cloudflared -> Supabase PostgreSQL)
├── pom.xml
└── src/
    ├── main/
    │   ├── java/com/techcommerce/
    │   │   ├── config/             # Security, SiteMesh, WebSocket, DemoDataSeeder
    │   │   ├── common/             # Exception handler, Domain Events, EmailService, Cloudinary, Storefront/Admin UI Controllers
    │   │   ├── auth/               # AuthController, UserService, AddressService, JwtService, RefreshToken, OAuth2
    │   │   ├── store/              # Store, StoreController, StoreService
    │   │   ├── commerce/           # Product, Variant, Category, Brand, Inventory, Voucher, Cart, Order, Return, VNPay, Review, Q&A
    │   │   └── realtime/           # Notification, RealtimeChat, WebSocketAuthInterceptor, SupportAiService
    │   ├── resources/
    │   │   ├── application.yml
    │   │   ├── application-dev.yml
    │   │   ├── application-prod.yml
    │   │   ├── data/               # catalog-extra.json, product-specs.json
    │   │   └── db/migration/       # Flyway: V1__..V11__
    │   └── webapp/
    │       ├── assets/             # css/, js/, img/
    │       └── WEB-INF/
    │           ├── decorators/     # web.jsp, admin.jsp, auth.jsp
    │           └── jsp/            # auth/, store/, product/, cart/, order/, error/, admin/
    └── test/java/com/techcommerce/ # 37 lớp test (163 unit & integration tests)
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

## Phân chia công việc và tiến độ thực tế cho 4 thành viên (cập nhật 24/12/2026)

| Thành viên | Vai trò chính | Package & Thư mục thực tế | Đã hoàn thành (đã gộp lên `develop`) | Hạng mục còn lại | Tiến độ |
|---|---|---|---|---|---|
| TV1 (`Tam`) | Tech Lead, Auth, Layout & DevOps | `config/`, `auth/`, `common/` (`EmailService`, `DomainEvents`, `GlobalExceptionHandler`, `ValidationUtils`), `decorators/`, `docker/`, `.github/` | Khởi tạo WAR + Flyway nền tảng (`V1`..`V11`); SiteMesh 3 + 3 decorator (`auth.jsp` căn giữa) + Tailwind/Lucian UI + Dark/Light WCAG 2.2 AA + `initSoftActions()`; Spring Security 6 + JWT HttpOnly + `token_version` + Google OAuth2 + OTP 6 số + CSRF + khóa 15 phút khi sai 5 lần; hồ sơ, sổ địa chỉ, quên mật khẩu SMTP, quản lý `STAFF` gắn 3 chi nhánh; Docker non-root, Nginx, Cloudflare Tunnel `techcommerce.store`, Supabase PostgreSQL, CI/CD GHCR + Self-Hosted Runner, QA V1–V5 + remediation/hardening + tối ưu N+1/cache *(129 commit)* | Duy trì vận hành và diễn tập chuyển máy dự phòng TV2 | 100% (Task 1, 2, 3, 4, 19, 20, 21 phần nền tảng) |
| TV2 (`KhoaMai25`) | Chuỗi cửa hàng, Catalog, Tồn kho, Voucher & Tiện ích chọn mua | `store/`, `common/media/` (`CloudinaryConfig`, `CloudinaryService`), `commerce/` (`Category`, `Brand`, `Product`, `ProductVariant`, `BranchInventory`, `Voucher`, `WishlistItem`, `StockAlert`, `StockAlertEventListener`, `CommerceService`), `jsp/store/`, `jsp/product/`, `jsp/admin/stores/`, `catalog/`, `inventory/`, `vouchers/` | Hoàn tất toàn bộ Task 5–9: CRUD chi nhánh + `/stores` + `/stores/select` giữ bộ lọc; `CloudinaryService` upload ảnh thật xác thực `ImageIO.read()` + xóa ảnh cũ; Flyway `V6`/`V10`/`V11` (`product_variants`, `specs_json`, `stock_alerts`, voucher theo vùng/chi nhánh); mở rộng catalog (13 danh mục, 27 thương hiệu, 64+ sản phẩm), bộ lọc accordion; tồn kho chi nhánh tách quyền `STAFF` + phát `StockRestockedEvent`; tìm kiếm/lọc/gợi ý `/api/products/suggest`; Voucher nguyên tử; so sánh 4 máy cùng danh mục + khay nổi + lọc khác biệt, yêu thích và dải `RECENTLY_VIEWED` *(21 commit, `CloudinaryServiceTest`, `Tv2BacklogIntegrationTest`)* | Không còn backlog code | 100% (Task 5–9) |
| TV3 (`baohuy110506`) | Giỏ hàng, Đặt hàng, Quản lý đơn, Hoàn trả & VNPay | `commerce/` (`ShopOrder`, `OrderItem`, `ReturnRequest`, `CommerceGuestCartMerger`, `VnpayIpnController`, `VnpaySignatureVerifier`, `CommerceService`), `jsp/cart/`, `jsp/order/`, `jsp/admin/orders/`, `jsp/admin/returns/` | Hoàn tất toàn bộ code & test Task 10–14: giỏ vãng lai tự gộp + Lưu mua sau; Checkout hỗ trợ Mua ngay, sổ địa chỉ, `checkoutToken` + `idempotency_key`, trừ kho/voucher nguyên tử; VNPay Sandbox outbound + Return URL + IPN server-to-server (`GET /api/payments/vnpay/ipn`, miễn CSRF) + `@Scheduled` tự hủy đơn quá hạn (`15` phút `VNPAY`, `24` giờ `PICKUP + COD`); khách tự hủy đơn `PENDING`, nút "Mua lại", lịch sử trạng thái `V8` `status_history_json`; quản lý đơn `STAFF`/`ADMIN` + thu COD; đổi trả 7 ngày hoàn kho *(10 commit, `Tv3OrdersTest`)* | Đăng ký IPN URL và kiểm thử giao dịch VNPay Sandbox thật trên production với key thật trong GitHub Secrets | ~95% (xong toàn bộ code & test Task 10–14, còn kiểm thử live VNPay Sandbox) |
| TV4 (`huynhvietchung` / `Chun`) | Realtime, Chat, Đánh giá, Q&A & Báo cáo | `config/WebSocketConfig`, `realtime/` (`WebSocketAuthInterceptor`, `Notification*`, `OrderNotificationListener`, `RealtimeChat*`), `commerce/` (`SupportMessage`, `ProductQuestion`, `Review*`, `ReviewImageStorage`), `auth/AdminUserController`, `assets/js/notifications.js`, `chat-realtime.js` | Hoàn tất toàn bộ Task 15–18: Flyway `V7` (`notifications`, `reviews`, liên kết `support_messages.customer_user_id`); WebSocket STOMP/SockJS `/ws` + JWT `HandshakeInterceptor` + kiểm tra quyền subscribe theo chi nhánh + thông báo realtime; chat hỗ trợ realtime 2 chiều (popup kiểu Messenger chọn chi nhánh) chống XSS; đánh giá sản phẩm `reviews` cho đơn `COMPLETED` có nhãn "Đã mua hàng", ảnh Cloudinary và biểu đồ % 1–5 sao + Q&A công khai; Dashboard 6 KPI + biểu đồ SVG + xuất CSV UTF-8 BOM chống Formula Injection *(25 commit, `WebSocketAuthTest`, `NotificationListenerTest`, `RealtimeChatTest`, `ReviewServiceTest`)* | Kiểm thử thủ công `wss://` và đánh giá kèm ảnh trên production sau khi deploy | 100% (Task 15–18) |

### Flyway migrations thực tế đã áp dụng (`src/main/resources/db/migration/`)

- `V1__init_stores_and_users.sql`: `stores`, `users`, `user_addresses`, `password_reset_tokens`, `refresh_tokens`.
- `V2__add_email_verification_otps.sql`: `email_verification_otps` (xác thực OTP 6 chữ số khi đăng ký).
- `V3__init_commerce_modules.sql`: `categories`, `brands`, `products`, `branch_inventories`, `vouchers`, `orders`, `order_items`, `return_requests`, `product_questions`, `support_messages`, `wishlist_items`.
- `V4__security_and_commerce_constraints.sql`: `users.token_version`, `orders.stock_restored`, `orders.payment_txn_ref` và các index kiểm soát toàn vẹn.
- `V5__v3_checkout_idempotency_and_indexes.sql`: `orders.idempotency_key` (`UNIQUE`) và index tối ưu truy vấn.
- `V6__tv2_variants_and_stock_alerts.sql`: `products.image_public_id`, bảng `product_variants` (đa SKU, `specs_json`) và `stock_alerts` (báo có hàng lại).
- `V7__init_realtime_and_reviews.sql`: bảng `notifications`, `reviews` (đánh giá sản phẩm đã mua hàng kèm ảnh Cloudinary) và cột `support_messages.customer_user_id`.
- `V8__order_status_history.sql`: cột `orders.status_history_json` lưu lịch sử mốc thời gian chuyển trạng thái đơn hàng.
- `V9__qa_v5_fixes.sql`: lưu biến thể trên `order_items` (`variant_id`, `variant_label`) và điều kiện áp dụng voucher (`payment_method`, `fulfillment_type`, `category_slugs`).
- `V10__product_detailed_specs.sql`: cột `products.specs_json` lưu bảng thông số kỹ thuật nhóm chi tiết phục vụ PDP và so sánh sản phẩm.
- `V11__voucher_region_store_scope.sql`: cột `vouchers.region` và `vouchers.store_code` giới hạn phạm vi áp dụng voucher theo miền hoặc chi nhánh.
- Tổng cộng **21 bảng nghiệp vụ** (bật `spring.flyway.out-of-order=true` trong `application.yml`; tuyệt đối không sửa nội dung các file `V1`..`V11` đã phát hành).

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

| Thành viên | Đường dẫn công khai / Khách hàng đang chạy | Đường dẫn quản trị / API đang chạy |
|---|---|---|
| TV1 | `/`, `/health-jsp`, `/auth/**`, `/profile/**`, trang lỗi `/error` (`400`/`403`/`404`/`500`) | `/api/health`, `/admin/users/**` |
| TV2 | `/stores`, `/stores/select`, `/products`, `/products/{slug}`, `/products/{slug}/stock-alert`, `/compare`, `/compare/toggle`, `/wishlist`, `/wishlist/toggle` | `/api/products/suggest`, `/admin/stores/**`, `/admin/catalog/**`, `/admin/inventory/**`, `/admin/vouchers/**` |
| TV3 | `/cart/**`, `/checkout`, `/order/success`, `/orders`, `/orders/{orderCode}/pay`, `/orders/{id}/cancel`, `/orders/{id}/reorder`, `/orders/{id}/return`, `/payments/vnpay/return` | `/admin/orders/**`, `/admin/returns/**`, `/api/payments/vnpay/ipn` (miễn CSRF) |
| TV4 | `/products/{slug}/questions`, `/products/{slug}/reviews`, widget chat realtime storefront | `/admin/dashboard`, `/admin/dashboard/export.csv`, `/admin/chat/**`, `/admin/questions/**`, `/ws/**`, `/api/notifications/**`, `/api/chat/**`, `/api/reviews/**` |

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

### Giai đoạn 2: Chuỗi cửa hàng, Sản phẩm, Tồn kho, Mã giảm giá & Tiện ích chọn mua (Hoàn thành 100%)
- `[x]` Task 5: Dịch vụ `CloudinaryService` (upload xác thực `ImageIO`, xóa ảnh cũ) và quản lý chuỗi chi nhánh + chọn chi nhánh giữ bộ lọc `[TV2]`
- `[x]` Task 6: Quản trị danh mục, thương hiệu, sản phẩm và biến thể SKU (`V6` `product_variants` kèm `specs_json` + ảnh Cloudinary) `[TV2]`
- `[x]` Task 7: Quản lý tồn kho theo chi nhánh (`StockRestockedEvent`), tìm kiếm/lọc, gợi ý `/api/products/suggest` và cookie `RECENTLY_VIEWED` `[TV2]`
- `[x]` Task 8: Quản lý và xác thực nguyên tử mã giảm giá (`vouchers`) toàn chuỗi hoặc theo chi nhánh `[TV2]`
- `[x]` Task 9: So sánh cấu hình 4 sản phẩm, Wishlist, dải vừa xem và `stock_alerts` tự gửi email khi có hàng `[TV2]`

### Giai đoạn 3: Giỏ hàng, Đặt hàng, Thanh toán & Hoàn trả (Hoàn thành code & test; còn kiểm thử live VNPay Sandbox)
- `[x]` Task 10: Giỏ hàng khách vãng lai (tự gộp khi đăng nhập thường/OTP/Google), thành viên gắn chi nhánh và "Lưu mua sau" `[TV3]`
- `[x]` Task 11: Đặt hàng (sổ địa chỉ, voucher, nút "Mua ngay", giao tận nơi/nhận tại chi nhánh, chống gửi trùng `idempotency_key`, trừ kho & voucher nguyên tử, COD + email xác nhận) `[TV3]`
- `[~]` Task 12: Tích hợp VNPay Sandbox (Return URL + IPN `/api/payments/vnpay/ipn` + `vnp_ExpireDate` 15 phút) và `@Scheduled` tự hủy đơn quá hạn (`15` phút `VNPAY`, `24` giờ `PICKUP + COD`) *(đã xong toàn bộ code & `Tv3OrdersTest`; còn kiểm thử giao dịch thật với key Sandbox production)* `[TV3]`
- `[x]` Task 13: Quản lý đơn hàng cho khách (tự hủy đơn `PENDING`, "Mua lại", lịch sử `V8` `status_history_json`), nhân viên chi nhánh (tách quyền `store_id`, thu COD) và quản trị tổng `[TV3]`
- `[x]` Task 14: Quản lý yêu cầu hoàn trả hàng 7 ngày theo chi nhánh (`return_requests`, chống IDOR/trùng lặp, hoàn kho đúng 1 lần, đồng bộ `RETURNED`/`REFUNDED`) `[TV3]`

### Giai đoạn 4: Realtime, Chat, Đánh giá, Q&A & Báo cáo (Hoàn thành 100%)
- `[x]` Task 15: Cấu hình WebSocket STOMP/SockJS `/ws` kèm xác thực JWT và thông báo đơn hàng/hoàn trả realtime (`V7` `notifications`) `[TV4]`
- `[x]` Task 16: Chat hỗ trợ realtime 2 chiều giữa khách hàng và nhân viên theo chi nhánh (`support_messages`, STOMP, chống XSS) `[TV4]`
- `[x]` Task 17: Hỏi đáp công khai (`product_questions`) và Đánh giá sản phẩm (`V7` `reviews` có ảnh Cloudinary, nhãn "Đã mua hàng" và biểu đồ % sao) `[TV4]`
- `[x]` Task 18: Dashboard báo cáo doanh thu ròng (loại trừ `CANCELLED`/`RETURNED`/`REFUNDED`, chỉ tính `PAID`), đơn hàng theo chi nhánh và xuất CSV chống Formula Injection `[TV4]`

### Giai đoạn 5: CI/CD, Docker Production, Cloudflare Tunnel & Kiểm thử hoàn thiện (CI/CD và Production đã xong)
- `[x]` Task 19: Thiết lập GitHub Actions CI (`163` tests trên `37` lớp test H2 + PostgreSQL 16 + `jacoco:check` + Docker build) `[TV1]`
- `[x]` Task 20: Đóng gói Docker Production, Nginx, Cloudflare Named Tunnel (`https://techcommerce.store` + Supabase PostgreSQL) và CD Self-hosted Runner `[TV1]`
- `[~]` Task 21: Seed dữ liệu mẫu (`DemoDataSeeder` + `CommerceDataSeeder`), kiểm thử end-to-end 5 vòng QA (V1–V5), remediation & hardening bảo mật *(đã đạt `163` tests trên `37` lớp test; còn kiểm thử live VNPay Sandbox/`wss://`/Cloudinary và diễn tập máy dự phòng TV2)* `[Cả nhóm]`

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
