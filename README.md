<div align="center"><a name="readme-top"></a>

<a href="https://techcommerce.store">
  <img src="docs/assets/hero-banner.svg" alt="TechCommerce" width="100%"/>
</a>

<hr/>

**Tiếng Việt** · [Website Chính thức][official-site] · [Kiến trúc Chi tiết][plan-doc] · [Danh sách 21 Tác vụ][todo-doc] · [Nguyên tắc Dùng AI][contributing-doc] · [Báo lỗi / Issues][github-issues-link]

<!-- SHIELD GROUP -->

[![][site-shield]][official-site]
[![][springboot-shield]][springboot-link]
[![][java-shield]][java-link]
[![][postgres-shield]][postgres-link]
[![][docker-shield]][docker-link]<br/>
[![][github-action-ci-shield]][github-action-ci-link]
[![][github-action-cd-shield]][github-action-cd-link]
[![][sitemesh-shield]][official-site]
[![][cloudflare-shield]][official-site]<br/>
[![][github-contributors-shield]][github-contributors-link]
[![][github-forks-shield]][github-forks-link]
[![][github-stars-shield]][github-stars-link]
[![][github-issues-shield]][github-issues-link]
[![][github-license-shield]][github-license-link]

</div>

<br/>

<details>
<summary><kbd>Mục lục (Table of contents)</kbd></summary>

#### TOC

- [👋🏻 Giới thiệu & Trải nghiệm Nhanh](#-giới-thiệu--trải-nghiệm-nhanh)
- [✨ Tính năng Cốt lõi & Kiến trúc](#-tính-năng-cốt-lõi--kiến-trúc)
  - [Từ khách vãng lai đến điều hành chuỗi đa chi nhánh](#từ-khách-vãng-lai-đến-điều-hành-chuỗi-đa-chi-nhánh)
  - [`Tầng 1` Chọn Showroom & Đồng bộ tồn kho 3 miền](#tầng-1-chọn-showroom--đồng-bộ-tồn-kho-3-miền)
  - [`Tầng 2` Xác thực JWT HttpOnly, Google OAuth2 & OTP Email](#tầng-2-xác-thực-jwt-httponly-google-oauth2--otp-email)
  - [`Tầng 3` Đặt hàng, Thanh toán VNPay & Tự hủy đơn quá hạn](#tầng-3-đặt-hàng-thanh-toán-vnpay--tự-hủy-đơn-quá-hạn)
  - [`Tầng 4` Luồng Triển khai Cloudflare Tunnel & Cơ sở dữ liệu](#tầng-4-luồng-triển-khai-cloudflare-tunnel--cơ-sở-dữ-liệu)
- [🧩 Ngăn xếp Công nghệ](#-ngăn-xếp-công-nghệ)
- [📖 Tài liệu, Đường dẫn & Tài khoản Kiểm thử](#-tài-liệu-đường-dẫn--tài-khoản-kiểm-thử)
- [🛳 Triển khai Production & CI/CD (Self-Hosting)](#-triển-khai-production--cicd-self-hosting)
  - [`A` Docker Compose + Cloudflare Named Tunnel](#a-docker-compose--cloudflare-named-tunnel)
  - [`B` GitHub Actions CI/CD & Self-Hosted Runner](#b-github-actions-cicd--self-hosted-runner)
- [⌨️ Cài đặt & Phát triển trên Máy Cá nhân (Local Dev)](#️-cài-đặt--phát-triển-trên-máy-cá-nhân-local-dev)
- [🤝 Phân công Nhóm & Nguyên tắc Đóng góp](#-phân-công-nhóm--nguyên-tắc-đóng-góp)

####

<br/>

</details>

<br/>

## 👋🏻 Giới thiệu & Trải nghiệm Nhanh

**TechCommerce** là nền tảng bán lẻ thiết bị phần cứng (Laptop, Workstation, Điện thoại, Linh kiện PC) xây dựng theo kiến trúc **Modular Monolith** trên nền **Spring Boot 3.3.5 (Executable WAR) + JSP/JSTL 3.0 + SiteMesh 3.2.2 + PostgreSQL 17**.

| [![][live-demo-badge]][official-site] | Hệ thống đang vận hành trực tuyến tại **https://techcommerce.store** qua Cloudflare Named Tunnel, Nginx Reverse Proxy và cơ sở dữ liệu Supabase PostgreSQL. |
| :----------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [![][ai-guide-badge]][contributing-doc] | Sử dụng AI (ChatGPT, Claude, Gemini, Cursor) để viết code? Đọc ngay **[CONTRIBUTING.md](./CONTRIBUTING.md)** để tuân thủ chuẩn Jakarta EE 10, Flyway và CSRF. |

> [!IMPORTANT]
>
> **Kiểm thử nhanh trên trang đăng nhập**: Truy cập [`/auth/login`](https://techcommerce.store/auth/login) và nhấn các nút **Điền nhanh tài khoản mẫu (Demo)** (`Admin chuỗi`, `Staff Hà Nội`, `Staff TP.HCM`, `Khách hàng`) với mật khẩu chung `Password123!`.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

## ✨ Tính năng Cốt lõi & Kiến trúc

<div align="center">

### Từ khách vãng lai đến điều hành chuỗi đa chi nhánh

Thiết kế đồng bộ bằng **Google Stitch Design System v3.0**, tách biệt rõ giao diện Khách hàng, Khung xác thực và Trung tâm vận hành.

<sub>4 TRỤ CỘT KỸ THUẬT CỦA TECHCOMMERCE</sub>

</div>

<table>
  <tr>
    <td width="50%" valign="top">
      <b>🏬 Đồng bộ tồn kho 3 miền</b><br/>
      Chuyển đổi tức thì giữa <code>Toàn hệ thống</code>, <code>HN-01</code> (Hà Nội), <code>HCM-01</code> (TP.HCM) và <code>DN-01</code> (Đà Nẵng) qua cookie <code>SELECTED_STORE_ID</code>.
    </td>
    <td width="50%" valign="top">
      <b>🔐 Bảo mật JWT + OAuth2 + OTP Email</b><br/>
      Access Token &amp; Refresh Token xoay vòng trong HttpOnly Cookie, đăng nhập Google OAuth2, đăng ký xác thực mã OTP 6 chữ số qua email HTML và khóa chống dò mật khẩu.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <b>⚡ Nhận tại quầy &amp; VNPay tự hủy quá hạn</b><br/>
      Hợp nhất giỏ hàng khách vãng lai khi đăng nhập, áp dụng mã giảm giá theo chuỗi/chi nhánh, thanh toán COD hoặc VNPay Sandbox (HMAC-SHA512) và tự hủy đơn quá hạn (15 phút VNPay / 24 giờ nhận tại quầy).
    </td>
    <td width="50%" valign="top">
      <b>💬 Hỗ trợ theo chi nhánh, Q&amp;A &amp; Đổi trả 7 ngày</b><br/>
      Chat hỗ trợ tách theo từng showroom, hỏi đáp công khai trên trang sản phẩm, đổi trả 7 ngày hoàn kho tự động và Dashboard doanh thu ròng xuất CSV *(WebSocket realtime và đánh giá có ảnh nằm ở backlog)*.
    </td>
  </tr>
</table>

### `Tầng 1` Chọn Showroom & Đồng bộ tồn kho 3 miền

Khách hàng chọn chi nhánh ngay trên thanh điều hướng Dark Obsidian hoặc tại danh bạ [`/stores`](https://techcommerce.store/stores). Mọi truy vấn tồn kho biến thể SKU, cảnh báo sắp hết hàng và đăng ký nhận email khi có hàng lại đều bám theo showroom đang chọn.

```mermaid
flowchart LR
    User["Khách hàng"] -->|"GET /stores/select?storeId=1"| StoreCtrl["StoreController"]
    StoreCtrl -->|"Set-Cookie: SELECTED_STORE_ID=1"| Browser["Trình duyệt"]
    Browser -->|"Mọi request tiếp theo"| Advice["CurrentUserAdvice (@ControllerAdvice)"]
    Advice -->|"Inject ${currentStore} & ${activeStores}"| Decorator["SiteMesh web.jsp & Các trang JSP"]
```

<div align="right">

[![][back-to-top]](#readme-top)

</div>

### `Tầng 2` Xác thực JWT HttpOnly, Google OAuth2 & OTP Email

Không lưu JWT trong `localStorage`. Hệ thống cấp cặp `ACCESS_TOKEN` (15 phút) và `REFRESH_TOKEN` (7 ngày, lưu bản băm SHA-256 trong bảng `refresh_tokens`) qua `HttpOnly Cookie`. Khi Admin khóa tài khoản hoặc người dùng đổi mật khẩu, toàn bộ phiên hoạt động bị thu hồi ngay mà không cần Redis.

```mermaid
sequenceDiagram
    participant C as Khách hàng
    participant A as AuthController / RegistrationService
    participant DB as PostgreSQL (Flyway V1 & V2)
    participant M as EmailService (HTML Template)

    C->>A: 1. POST /auth/register/send-otp (Họ tên, Email, SĐT, Mật khẩu)
    A->>DB: Lưu bản ghi tạm email_verification_otps (BCrypt password + OTP 6 số, hạn 10 phút)
    A->>M: Gửi email HTML chứa mã OTP 6 chữ số (@Async)
    C->>A: 2. POST /auth/register/verify-otp (Email + OTP 6 số)
    A->>DB: Kiểm tra OTP (tối đa 5 lần thử) -> Tạo User chính thức & xóa OTP
    A-->>C: Set-Cookie ACCESS_TOKEN + REFRESH_TOKEN & hợp nhất giỏ hàng
```

<div align="right">

[![][back-to-top]](#readme-top)

</div>

### `Tầng 3` Đặt hàng, Thanh toán VNPay & Tự hủy đơn quá hạn

Tồn kho từng chi nhánh được bảo vệ ở mức cơ sở dữ liệu bằng ràng buộc `UNIQUE(store_id, product_id)` và `CHECK (quantity >= 0)` cùng khóa chống gửi trùng `orders.idempotency_key`. Tác vụ `@Scheduled` tự hủy đơn `VNPAY` chưa thanh toán sau 15 phút và đơn `PICKUP + COD` quá 24 giờ, hoàn trả tồn kho và lượt voucher đúng một lần.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

### `Tầng 4` Luồng Triển khai Cloudflare Tunnel & Cơ sở dữ liệu

```mermaid
flowchart LR
    Client["Trình duyệt (JSP + Bootstrap 5.3 + STOMP.js)"] -->|"HTTPS / TLS 1.3"| CF["Cloudflare Edge (techcommerce.store)"]
    CF -->|"Outbound QUIC Tunnel"| Tunnel["Container: cloudflared"]
    Tunnel -->|"Docker Network"| Nginx["Container: Nginx Reverse Proxy"]
    Nginx -->|"HTTP + WS Upgrade :8080"| App["Container: Spring Boot 3.3.5 WAR"]
    App --> DB["Supabase PostgreSQL 17 (Flyway)"]
    App --> Cloud["Cloudinary CDN"]
    App --> VNPay["VNPay Sandbox"]
    App --> SMTP["SMTP Mail Server"]
    App --> Google["Google OAuth2"]
```

<div align="right">

[![][back-to-top]](#readme-top)

</div>

## 🧩 Ngăn xếp Công nghệ

Toàn bộ thư viện được khóa chặt trong [`pom.xml`](./pom.xml) để đảm bảo tính ổn định giữa môi trường máy cá nhân, CI container và máy chủ production:

| Thành phần | Công nghệ & Phiên bản | Vai trò trong hệ thống |
| :--- | :--- | :--- |
| **Runtime & Packaging** | Java 17 / 21 · Maven Wrapper · `war` | Đóng gói Executable WAR hỗ trợ biên dịch JSP qua Embedded Tomcat Jasper |
| **Backend Framework** | Spring Boot `3.3.5` (Web, Data JPA, Security, OAuth2, Validation, Mail, WebSocket) | Xử lý nghiệp vụ, bảo mật phân quyền, gửi mail bất đồng bộ và tác vụ nền |
| **Giao diện & Layout** | JSP · Jakarta JSTL `3.0` · SiteMesh `3.2.2` | Render HTML phía server, tách biệt 3 khung layout `web.jsp`, `auth.jsp`, `admin.jsp` |
| **Design System** | Tailwind CSS (static build `tailwind.min.css`) · Bootstrap Icons · Lucian UI (`lucian-components.js`) | Giao diện Dark/Light đạt chuẩn WCAG 2.2 AA, thao tác mềm không tải lại trang (`initSoftActions`), font `Be Vietnam Pro` & `JetBrains Mono` |
| **Cơ sở dữ liệu** | PostgreSQL `17` (Supabase) · Flyway (`V1`–`V5`, 17 bảng) · H2 (Test) | Quản lý phiên bản schema tự động, kiểm thử tự động trên H2 in-memory và PostgreSQL 16 trên CI |
| **Xác thực & Phiên** | `jjwt 0.12.6` · Google OAuth2 Client · BCrypt · `token_version` | Xác thực không trạng thái kết hợp xoay vòng Refresh Token và thu hồi phiên tức thì trong PostgreSQL |
| **Hạ tầng & DevOps** | Docker Compose · Nginx · Cloudflare Named Tunnel · GitHub Actions | Tự động chạy 78 tests + JaCoCo, build image đẩy lên GHCR và cập nhật container qua Self-Hosted Runner |

<div align="right">

[![][back-to-top]](#readme-top)

</div>

## 📖 Tài liệu, Đường dẫn & Tài khoản Kiểm thử

### 1. Tài liệu kỹ thuật trong kho mã nguồn

| Tài liệu | Nội dung chi tiết |
| :--- | :--- |
| [**`tasks/plan.md`**](./tasks/plan.md) | Kiến trúc hệ thống, sơ đồ ER cơ sở dữ liệu, quy ước bảng và thiết kế module |
| [**`tasks/todo.md`**](./tasks/todo.md) | Danh sách 21 hạng mục công việc chia theo 5 giai đoạn kèm tiêu chí nghiệm thu |
| [**`CONTRIBUTING.md`**](./CONTRIBUTING.md) | Nguyên tắc bắt buộc khi dùng AI viết code, checklist trước khi mở Pull Request |
| [**`.env.example`**](./.env.example) | Danh mục đầy đủ các biến môi trường cần thiết cho Local Dev và Production |

### 2. Danh sách đường dẫn (Routes) đang hoạt động

| Đường dẫn | Quyền truy cập | Mô tả chức năng |
| :--- | :--- | :--- |
| `/` hoặc `/health-jsp` | Công khai | Trang chủ Storefront, thanh tìm kiếm trung tâm, danh mục phần cứng và lưới chọn nhanh 3 chi nhánh |
| `/stores` | Công khai | Danh bạ chi tiết 3 showroom (`HN-01`, `HCM-01`, `DN-01`), giờ mở cửa và hotline |
| `/stores/select?storeId={id}` | Công khai | Đặt cookie chi nhánh đang chọn (`code=ALL` để quay về Toàn hệ thống), giữ nguyên bộ lọc đang xem |
| `/products`, `/products/{slug}` | Công khai | Danh sách sản phẩm, tìm kiếm, lọc theo danh mục/thương hiệu/giá, gợi ý nhanh `/api/products/suggest`, chi tiết sản phẩm và hỏi đáp Q&A |
| `/compare`, `/wishlist` | Công khai / Đăng nhập | So sánh tối đa 4 sản phẩm cạnh nhau và danh sách yêu thích (đồng bộ session/DB) |
| `/cart`, `/checkout`, `/orders` | Công khai / Đăng nhập | Giỏ hàng vãng lai (tự gộp khi đăng nhập), Lưu mua sau, Mua ngay, đặt hàng COD/VNPay Sandbox, tự hủy đơn quá hạn và đổi trả 7 ngày |
| `/auth/login` | Công khai | Đăng nhập Email/Mật khẩu, Google OAuth2 (`prompt=select_account consent`) và hộp **Điền nhanh tài khoản mẫu** |
| `/auth/register` | Công khai | Bước 1 đăng ký tài khoản khách hàng (`CUSTOMER`) và gửi mã OTP 6 số qua email |
| `/auth/register/verify-otp` | Công khai | Bước 2 xác thực mã OTP 6 chữ số để kích hoạt tài khoản `CUSTOMER` |
| `/auth/forgot-password` | Công khai | Yêu cầu gửi liên kết đặt lại mật khẩu dùng 1 lần (hiệu lực 15 phút) |
| `/profile` | Đã đăng nhập | Cập nhật hồ sơ, đổi mật khẩu/đặt mật khẩu cho tài khoản Google, quản lý sổ địa chỉ (tối đa 5) |
| `/admin/dashboard` | `ADMIN`, `STAFF` | Báo cáo doanh thu ròng theo chi nhánh, xuất CSV (`/admin/dashboard/export.csv`) và điều hướng nghiệp vụ |
| `/admin/stores`, `/admin/catalog`, `/admin/inventory`, `/admin/vouchers` | `ADMIN`, `STAFF` (tồn kho) | Quản trị chi nhánh, danh mục/thương hiệu/sản phẩm, tồn kho theo chi nhánh và mã giảm giá |
| `/admin/orders`, `/admin/returns`, `/admin/chat`, `/admin/questions` | `ADMIN`, `STAFF` | Xử lý đơn hàng, thu COD, duyệt đổi trả 7 ngày, chat hỗ trợ khách và trả lời Q&A |
| `/admin/users` | Chỉ `ADMIN` | Quản trị nhân sự toàn chuỗi: thống kê tài khoản, **cấp tài khoản `STAFF` mới gán theo chi nhánh**, khóa/mở khóa tài khoản |
| `/api/health` | Công khai | Endpoint JSON kiểm tra trạng thái sống của container (`{"status":"UP"}`) |

> [!NOTE]
>
> **Quy định cấp tài khoản nhân viên (`STAFF`)**: Trang đăng ký công khai (`/auth/register`) và Google OAuth2 chỉ khởi tạo tài khoản Khách hàng (`CUSTOMER`). Tài khoản Nhân viên chi nhánh (`STAFF`) bắt buộc gắn với một showroom hợp lệ (`chk_users_staff_store`) và **chỉ được tạo trực tiếp bởi `ADMIN`** tại `/admin/users`.

### 3. Tài khoản mẫu phục vụ chấm điểm & kiểm thử

Mật khẩu dùng chung cho cả 5 tài khoản mẫu: **`Password123!`**

| Email đăng nhập | Vai trò | Chi nhánh gắn kèm | Quyền hạn chính |
| :--- | :--- | :--- | :--- |
| `admin@techcommerce.store` | `ADMIN` | Toàn hệ thống | Toàn quyền quản trị chuỗi, cấp tài khoản Staff, khóa tài khoản |
| `staff.hn@techcommerce.store` | `STAFF` | `HN-01` (Hà Nội) | Vận hành đơn hàng, tồn kho và hỗ trợ khách tại showroom Hà Nội |
| `staff.hcm@techcommerce.store` | `STAFF` | `HCM-01` (TP.HCM) | Vận hành đơn hàng, tồn kho và hỗ trợ khách tại showroom TP.HCM |
| `staff.dn@techcommerce.store` | `STAFF` | `DN-01` (Đà Nẵng) | Vận hành đơn hàng, tồn kho và hỗ trợ khách tại showroom Đà Nẵng |
| `customer@techcommerce.store` | `CUSTOMER` | Khách mua lẻ | Quản lý sổ địa chỉ, đặt hàng, đánh giá và gửi yêu cầu đổi trả |

<div align="right">

[![][back-to-top]](#readme-top)

</div>

## 🛳 Triển khai Production & CI/CD (Self-Hosting)

### `A` Docker Compose + Cloudflare Named Tunnel

[![][docker-shield]][docker-link]
[![][cloudflare-shield]][official-site]

Môi trường production được định nghĩa trong [`docker-compose.prod.yml`](./docker-compose.prod.yml), bao gồm 3 container: `app` (Spring Boot WAR), `nginx` (Reverse Proxy hỗ trợ WebSocket Upgrade) và `cloudflared` (đường hầm kết nối ra Cloudflare Edge, không cần mở port modem/router).

```bash
# Khởi động toàn bộ cụm container production
docker compose -p techcommerce-prod -f docker-compose.prod.yml --env-file .env.prod up -d --remove-orphans

# Theo dõi nhật ký ứng dụng theo thời gian thực
docker compose -p techcommerce-prod -f docker-compose.prod.yml logs -f app
```

### `B` GitHub Actions CI/CD & Self-Hosted Runner

- **Luồng CI ([`.github/workflows/ci.yml`](./.github/workflows/ci.yml))**: Tự động kích hoạt khi đẩy code lên `develop` hoặc mở Pull Request vào `main`/`develop`. Chạy toàn bộ unit & integration tests và kiểm tra đóng gói Docker image.
- **Luồng CD ([`.github/workflows/cd.yml`](./.github/workflows/cd.yml))**: Tự động kích hoạt khi đẩy code lên `main`. Sau khi vượt qua bộ test, GitHub Actions build image đẩy lên `ghcr.io/tbl251/techcommerce` và giao cho **Self-Hosted Runner** trên máy chủ kéo image mới về khởi động lại container.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

## ⌨️ Cài đặt & Phát triển trên Máy Cá nhân (Local Dev)

**Yêu cầu cài đặt sẵn:** JDK 17 hoặc 21 · Docker Desktop · Git.

```bash
# 1. Sao chép kho mã nguồn
git clone https://github.com/TBL251/TechCommerce.git
cd TechCommerce

# 2. Tạo tệp biến môi trường từ bản mẫu
cp .env.example .env

# 3. Khởi động PostgreSQL 16 local (cổng 5432) và Mailpit SMTP test (cổng 1025 / giao diện web 8025)
docker compose up -d

# 4. Chạy bộ kiểm thử tự động (78 tests trên H2 in-memory, bao gồm kiểm tra đồng bộ .env.example)
./mvnw test

# 5. Khởi động ứng dụng ở cổng 8080 (tự động cảnh báo nếu .env thiếu biến mới và hỗ trợ hot-reload JSP)
./mvnw spring-boot:run
```

- Trang chủ ứng dụng: <http://localhost:8080>
- Hộp thư Mailpit (xem email OTP và khôi phục mật khẩu khi dev offline): <http://localhost:8025>

<div align="right">

[![][back-to-top]](#readme-top)

</div>

## 🤝 Phân công Nhóm & Nguyên tắc Đóng góp

> [!TIP]
>
> Trước khi dùng công cụ AI để sinh mã hoặc mở Pull Request mới, hãy đọc kỹ **[CONTRIBUTING.md](./CONTRIBUTING.md)**.
> Mọi thay đổi bắt buộc vượt qua `./mvnw test` (**78/78 xanh**), dùng gói `jakarta.*` (không dùng `javax.*`), đính kèm CSRF token trong mọi biểu mẫu `POST` và tuyệt đối không sửa nội dung các tệp Flyway migration cũ (`V1`..`V5`).

### 1. Bảng phân công và tiến độ 4 thành viên (cập nhật 07/12/2026)

| Mã TV | Vai trò & Phân hệ phụ trách | Đã hoàn thành (live trên `techcommerce.store`) | Hạng mục còn lại (Backlog) | Tiến độ |
| :--- | :--- | :--- | :--- | :--- |
| **`TV1`** | **Tech Lead · Auth · Layout · DevOps** | Spring Boot WAR, Flyway `V1`..`V5`, SiteMesh 3 + Lucian UI + `initSoftActions()`, JWT + `token_version` + Google OAuth2 + OTP Email, Sổ địa chỉ, Quản trị User/Staff, Docker, Nginx, Cloudflare Tunnel, CI/CD (`78/78` tests, QA V1-V4) | Diễn tập bật máy dự phòng TV2 | **100%** |
| **`TV2`** | **Chi nhánh · Catalog · Tồn kho · Voucher** | CRUD chi nhánh + chọn chi nhánh giữ bộ lọc, CRUD danh mục/thương hiệu/sản phẩm, tồn kho theo chi nhánh tách quyền `STAFF`, tìm kiếm/gợi ý nhanh, Voucher nguyên tử, So sánh 4 máy, Yêu thích | Upload ảnh thật Cloudinary, bảng `product_variants` JSONB, dải vừa xem, `stock_alerts` báo có hàng | **~75%** |
| **`TV3`** | **Giỏ hàng · Đặt hàng · Quản lý đơn · VNPay** | Giỏ hàng khách (tự gộp khi đăng nhập) + Lưu mua sau + Mua ngay, Checkout có `idempotency_key`, VNPay Sandbox Return URL, `@Scheduled` tự hủy đơn quá hạn (`15` phút VNPay / `24` giờ nhận quầy), xử lý đơn + thu COD, Đổi trả 7 ngày hoàn kho | VNPay IPN server-to-server (`/api/payments/vnpay/ipn`), nút khách tự hủy / Mua lại / timeline tiến trình, test key VNPay Sandbox thật | **~85%** |
| **`TV4`** | **Realtime · Chat · Đánh giá · Q&A · Báo cáo** | Chat hỗ trợ theo chi nhánh (widget nổi + `/admin/chat`), Hỏi đáp công khai Q&A (`/admin/questions`), Dashboard doanh thu ròng loại trừ đơn hoàn/hủy + xuất CSV chống Formula Injection | WebSocket STOMP/SockJS (`/ws`) + bảng `notifications` đẩy thông báo/chat realtime, bảng `reviews` đánh giá có ảnh và % sao | **~60%** |

### 2. Quy ước nhánh và Commit Git

- **`main`**: Nhánh sản phẩm ổn định (tự động kích hoạt pipeline CD deploy lên `https://techcommerce.store`).
- **`develop`**: Nhánh tích hợp chung của nhóm 4 thành viên.
- **`feature/<ten-tinh-nang>`** / **`fix/<ten-loi>`**: Nhánh làm việc cá nhân tách từ `develop`.
- Định dạng commit theo chuẩn **Conventional Commits** bằng tiếng Việt: `feat(auth): ...`, `fix(store): ...`, `docs: ...`, `test(store): ...`.

[![][pr-welcome-shield]][pr-welcome-link]
[![][ai-rules-shield]][contributing-doc]

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/TBL251">
        <img src="https://avatars.githubusercontent.com/u/257138450?s=80&v=4" width="64" alt="TBL251" /><br/>
        <sub><b>TBL251</b></sub>
      </a><br/>
      <sub>TV1 · Auth &amp; DevOps</sub>
    </td>
    <td align="center">
      <a href="https://github.com/KhoaMai25">
        <img src="https://avatars.githubusercontent.com/u/228283979?s=80&v=4" width="64" alt="KhoaMai25" /><br/>
        <sub><b>KhoaMai25</b></sub>
      </a><br/>
      <sub>TV2 · Catalog &amp; Store</sub>
    </td>
    <td align="center">
      <a href="https://github.com/baohuy110506">
        <img src="https://avatars.githubusercontent.com/u/212018875?s=80&v=4" width="64" alt="baohuy110506" /><br/>
        <sub><b>baohuy110506</b></sub>
      </a><br/>
      <sub>TV3 · Order &amp; VNPay</sub>
    </td>
    <td align="center">
      <a href="https://github.com/huynhvietchung">
        <img src="https://avatars.githubusercontent.com/u/167406502?s=80&v=4" width="64" alt="huynhvietchung" /><br/>
        <sub><b>huynhvietchung</b></sub>
      </a><br/>
      <sub>TV4 · Chat, Q&amp;A &amp; Report</sub>
    </td>
  </tr>
</table>

<div align="right">

[![][back-to-top]](#readme-top)

</div>

---

Copyright © 2026 **TechCommerce Team** ([TBL251/TechCommerce][repo-link]).

<!-- LINK GROUP -->

[ai-guide-badge]: https://img.shields.io/badge/AI_CODING_RULES-CONTRIBUTING.MD-0f52ba?labelColor=black&style=for-the-badge&logo=bookstack&logoColor=white
[ai-rules-shield]: https://img.shields.io/badge/🤖_nguyên_tắc_dùng_AI-%E2%86%92-95f3d9?labelColor=black&style=for-the-badge
[back-to-top]: https://img.shields.io/badge/-LÊN_ĐẦU_TRANG-151515?style=flat-square
[cloudflare-shield]: https://img.shields.io/badge/cloudflare_tunnel-techcommerce.store-F38020?labelColor=black&logo=cloudflare&logoColor=white&style=flat-square
[contributing-doc]: ./CONTRIBUTING.md
[docker-link]: https://www.docker.com/
[docker-shield]: https://img.shields.io/badge/docker-ready-369eff?labelColor=black&logo=docker&logoColor=white&style=flat-square
[github-action-cd-link]: https://github.com/TBL251/TechCommerce/actions/workflows/cd.yml
[github-action-cd-shield]: https://img.shields.io/github/actions/workflow/status/TBL251/TechCommerce/cd.yml?label=deploy&labelColor=black&logo=githubactions&logoColor=white&style=flat-square
[github-action-ci-link]: https://github.com/TBL251/TechCommerce/actions/workflows/ci.yml
[github-action-ci-shield]: https://img.shields.io/github/actions/workflow/status/TBL251/TechCommerce/ci.yml?label=test&labelColor=black&logo=githubactions&logoColor=white&style=flat-square
[github-contributors-link]: https://github.com/TBL251/TechCommerce/graphs/contributors
[github-contributors-shield]: https://img.shields.io/github/contributors/TBL251/TechCommerce?color=c4f042&labelColor=black&style=flat-square
[github-forks-link]: https://github.com/TBL251/TechCommerce/network/members
[github-forks-shield]: https://img.shields.io/github/forks/TBL251/TechCommerce?color=8ae8ff&labelColor=black&style=flat-square
[github-issues-link]: https://github.com/TBL251/TechCommerce/issues
[github-issues-shield]: https://img.shields.io/github/issues/TBL251/TechCommerce?color=ff80eb&labelColor=black&style=flat-square
[github-license-link]: https://github.com/TBL251/TechCommerce
[github-license-shield]: https://img.shields.io/badge/stack-locked-white?labelColor=black&style=flat-square
[github-stars-link]: https://github.com/TBL251/TechCommerce/stargazers
[github-stars-shield]: https://img.shields.io/github/stars/TBL251/TechCommerce?color=ffcb47&labelColor=black&style=flat-square
[java-link]: https://adoptium.net/
[java-shield]: https://img.shields.io/badge/java-17%20%7C%2021-f89820?labelColor=black&logo=openjdk&logoColor=white&style=flat-square
[live-demo-badge]: https://img.shields.io/badge/LIVE_PRODUCTION-TECHCOMMERCE.STORE-059669?labelColor=black&style=for-the-badge&logo=cloudflare&logoColor=white
[official-site]: https://techcommerce.store
[plan-doc]: ./tasks/plan.md
[postgres-link]: https://www.postgresql.org/
[postgres-shield]: https://img.shields.io/badge/postgresql-17%20(supabase)-336791?labelColor=black&logo=postgresql&logoColor=white&style=flat-square
[pr-welcome-link]: https://github.com/TBL251/TechCommerce/pulls
[pr-welcome-shield]: https://img.shields.io/badge/🤯_pr_welcome-%E2%86%92-ffcb47?labelColor=black&style=for-the-badge
[repo-link]: https://github.com/TBL251/TechCommerce
[site-shield]: https://img.shields.io/badge/website-online-55b467?labelColor=black&logo=googlechrome&logoColor=white&style=flat-square
[sitemesh-shield]: https://img.shields.io/badge/view-JSP%20%2B%20SiteMesh%203-0f52ba?labelColor=black&style=flat-square
[springboot-link]: https://spring.io/projects/spring-boot
[springboot-shield]: https://img.shields.io/badge/spring_boot-3.3.5-6db33f?labelColor=black&logo=springboot&logoColor=white&style=flat-square
[todo-doc]: ./tasks/todo.md
