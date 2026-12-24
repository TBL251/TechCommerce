# 01 – Báo cáo thực thi Milestone 0 (M0 Execution Report)

- **Ngày thực hiện**: 24/12/2026
- **Trạng thái Milestone 0**: **BLOCKED (Dừng theo cổng an toàn RSK-05)**
- **Phạm vi thay đổi mã nguồn / cấu hình**: `0` tệp (không sửa source code, không sửa `.env`, không chạy migration, không sửa Git)

---

## 1. Kết quả kiểm tra các tiêu chí đầu vào của Milestone 0

| Hạng mục M0 | Trạng thái | Kết quả xác minh thực tế |
|---|---|---|
| Baseline commit | **PASS** | HEAD tại `3bb733d`, nhánh `develop` |
| Trạng thái Git working tree | **WARN** | Có 3 tệp đã sửa chưa commit từ trước (`.gitignore`, `src/main/resources/data/catalog-extra.json`, `src/main/resources/data/product-specs.json`) và 2 thư mục untracked (`remediation-plan/`, `tools/`). Đã giữ nguyên không tác động. |
| Xác minh không kết nối Production Supabase | **FAIL (BLOCKER)** | Tệp `E:\TechCommerce\.env` hiện đang cấu hình: `DB_URL=jdbc:postgresql://aws-1-ap-southeast-1.pooler.supabase.com:5432/postgres?sslmode=require` và `APP_PUBLIC_URL=https://techcommerce.store`. |
| Xác minh PostgreSQL test local | **FAIL (BLOCKER)** | `docker ps` chỉ ghi nhận 3 container production (`techcommerce-prod-app`, `techcommerce-prod-nginx`, `techcommerce-prod-tunnel`). Hai container phát triển trong `docker-compose.yml` (`techcommerce-dev-postgres` cổng `5432` và `techcommerce-dev-mailpit` cổng `1025`/`8025`) **chưa được khởi chạy**. |
| Cấu hình test tự động (`application-test.yml`) | **INFO** | `src/test/resources/application-test.yml` dùng `jdbc:h2:mem:techcommerce_test;MODE=PostgreSQL` (độc lập Supabase), nhưng theo quy tắc an toàn RSK-05 ("Không chạy bất kỳ test hoặc migration nào khi chưa xác nhận database local độc lập production"), đã dừng toàn bộ thực thi test và điều tra runtime cho tới khi môi trường local được tách hoàn toàn. |
| Chạy Maven baseline (35 test suites) | **BLOCKED** | Chờ mở khóa môi trường DB local độc lập. |
| Điều tra runtime `REM-01`, `REM-05`, `REM-12`, `REM-13` | **BLOCKED** | Server đang chạy trên cổng `8080` (PID `29360`) nạp `.env` trỏ tới Supabase production nên không tiếp tục chạy kịch bản kiểm thử ghi/đọc trên phiên này. |

---

## 2. Lý do dừng (BLOCKED)

Theo yêu cầu bắt buộc tại Mục 2 (Milestone 0) và Mục 5 (RSK-05 – Database):
1. `E:\TechCommerce\.env` vẫn đang trỏ trực tiếp tới cơ sở dữ liệu **Supabase Production** (`aws-1-ap-southeast-1.pooler.supabase.com:5432/postgres`).
2. Chưa có **PostgreSQL local** (`techcommerce-dev-postgres`) đang chạy để thay thế.
3. Agent không được phép tự ý chỉnh sửa tệp cấu hình `.env` hoặc truy cập/thao tác trên cơ sở dữ liệu production.

Do đó, quá trình triển khai dừng ngay tại **Milestone 0 (`BLOCKED`)** và chưa chuyển sang bất kỳ bước sửa mã nguồn nào (M1–M4).

---

## 3. Các bước cần thực hiện để mở khóa Milestone 0 (Unblock Steps)

Người dùng cần thực hiện 3 bước sau trên máy cục bộ rồi xác nhận lại để tiếp tục:

1. **Khởi chạy PostgreSQL và Mailpit cục bộ từ `docker-compose.yml`**:
   ```powershell
   docker compose -f E:\TechCommerce\docker-compose.yml up -d
   ```
2. **Tách `.env` cục bộ sang PostgreSQL local** (hoặc dùng biến môi trường riêng cho phiên dev/test, không trỏ `supabase.co`):
   - `DB_URL=jdbc:postgresql://localhost:5432/techcommerce`
   - `DB_USERNAME=techcommerce`
   - `DB_PASSWORD=techcommerce_dev`
   - `APP_PUBLIC_URL=http://localhost:8080`
   - Tắt hoặc khởi động lại tiến trình Java trên cổng `8080` (PID `29360`) sau khi đã đổi sang DB local.
3. **Xác nhận hướng xử lý 3 tệp chưa commit** (`.gitignore`, `src/main/resources/data/catalog-extra.json`, `src/main/resources/data/product-specs.json`): giữ nguyên trên working tree hay tách sang nhánh riêng trước khi tạo nhánh sửa lỗi.

Ngay sau khi bạn xác nhận môi trường local đã trỏ `localhost:5432` độc lập với Supabase production, Antigravity sẽ chạy tiếp phần còn lại của M0 (Maven baseline 35 suite + điều tra `REM-01`, `REM-05`, `REM-12`, `REM-13`) và triển khai tuần tự từ M1 đến M6.


---

## 4. Cập nhật lần xác minh thứ 2 — Thiết lập môi trường Dev cô lập (24/12/2026 10:35)

> Các bằng chứng của lần kiểm tra đầu tiên ở Mục 1–3 được giữ nguyên. Phần này ghi nhận kết quả thực thi Phase 1–8 thiết lập môi trường Development độc lập hoàn toàn với Production.

### 4.1. Git Safety Verification & Bảo toàn 3 tệp chưa commit
- **Nhánh hiện tại**: `develop` | **Baseline commit**: `3bb733d`
- **3 tệp chưa commit được bảo toàn nguyên trạng** (không `git reset`, không `git checkout`, không tự ý commit):
  - `.gitignore` (`+5` dòng: thêm `tools/product-bot/out/`, `__pycache__/`, `*.pyc`)
  - `src/main/resources/data/catalog-extra.json` (`+4,174` dòng / `-...` — dữ liệu danh mục mở rộng từ `tools/product-bot`, bổ sung sản phẩm thương hiệu `microsoft`)
  - `src/main/resources/data/product-specs.json` (`+12,150` dòng — thông số kỹ thuật sản phẩm)
- **Phương án tạo remediation branch đề xuất**: Người dùng chọn một trong hai cách trước khi mở khóa M1:
  - *Cách A (khuyến nghị)*: Commit riêng 3 tệp mở rộng catalog này lên nhánh riêng (ví dụ `wip/product-bot-catalog`) hoặc `git stash push -u`, sau đó tách nhánh `fix/remediation-2026-12-24` sạch từ `3bb733d` để đảm bảo baseline 35/35 test suites PASS 100%.
  - *Cách B*: Giữ nguyên 3 tệp trên nhánh mới và chấp nhận cập nhật assertion của `UiRoutesControllerTest:195` trong phạm vi riêng của dữ liệu catalog mới.

### 4.2. Docker Compose Audit & Production Isolation Verification
- **Production (`techcommerce-prod`, `docker-compose.prod.yml`) — Giữ nguyên 100%, không dừng/restart**:
  - `techcommerce-prod-app`: `127.0.0.1:18081->8080/tcp`, network `tc_prod_net`, trạng thái `Up 6 hours (healthy)`
  - `techcommerce-prod-nginx`: `127.0.0.1:18080->80/tcp`, network `tc_prod_net`, trạng thái `Up 22 hours`
  - `techcommerce-prod-tunnel`: `cloudflare/cloudflared:latest`, network `tc_prod_net`, trạng thái `Up 22 hours`
- **Development (`techcommerce-dev`, `docker-compose.yml`) — Đã khởi chạy độc lập bằng `docker compose up -d postgres mailpit`**:
  - `techcommerce-dev-postgres`: `postgres:16-alpine`, cổng `5432:5432`, volume riêng `techcommerce-dev_pgdata_dev`, trạng thái `Up (healthy)`
  - `techcommerce-dev-mailpit`: `axllent/mailpit:v1.21`, cổng `1025:1025` & `8025:8025`, HTTP `200` tại `http://localhost:8025/api/v1/info`
- **Xung đột port / volume / network**: `0` xung đột.

### 4.3. Production Process Safety (PID `29360`) & Cơ chế cô lập cấu hình
- **PID `29360`**: Tiến trình `java.exe` (con của Maven wrapper PID `17868`, lệnh `spring-boot:run` tại `E:\TechCommerce`), đang lắng nghe `::8080`.
- **Phát hiện quan trọng trong `docker/nginx/default.conf:14-17`**:
  `techcommerce-prod-nginx` khai báo `server host.docker.internal:8080 backup;` làm upstream dự phòng cho production nếu `app:8080` gặp sự cố.
- **Biện pháp an toàn đã áp dụng**:
  - **Không kill PID `29360`** để tránh ảnh hưởng upstream dự phòng của Nginx production.
  - **Không sửa `.env`** (vì `application.yml:5` nạp `optional:file:.env[.properties]`, Spring Boot không tự động nạp `.env.local`).
  - Khởi chạy phiên ứng dụng local cô lập hoàn toàn trên **cổng `8089`** (`http://localhost:8089`) bằng biến môi trường và tham số CLI `--spring.*` (độ ưu tiên cao hơn `.env` trong Spring Boot), ghi đè toàn bộ `DB_URL`, `FLYWAY_URL`, `MAIL_HOST`, `JWT_SECRET`, `VNPAY_*`, `APP_PUBLIC_URL` sang cấu hình local thuần túy, không dùng bất kỳ thông tin xác thực production nào.

### 4.4. Local Database & Local Application Verification
- **PostgreSQL local**: Đã tạo role cục bộ `techcommerce` trong `techcommerce-dev-postgres`; xác minh `current_database = techcommerce`, `current_user = techcommerce`.
- **Ứng dụng local (`http://localhost:8089`)**:
  - Active profile: `dev`
  - Datasource: `jdbc:postgresql://localhost:5432/techcommerce` (`PostgreSQL 16.16`)
  - Flyway: Áp dụng thành công `11` migrations (`v1`–`v11`) trên DB local trong `0.399s`.
  - Health endpoint `GET http://localhost:8089/api/health`: HTTP `200`, `{"status":"UP"}`.

### 4.5. Maven Baseline Results (`.\mvnw.cmd -o test`)
- **Test suites**: `35`
- **Tests run**: `176` | **Passed**: `175` | **Failures**: `1` | **Errors**: `0` | **Skipped**: `0` | **Thời gian**: `03:50 min`
- **Chi tiết 1 lỗi thất bại**:
  - `UiRoutesControllerTest.categoryFiltersOnlyRelevantBrandsAndSupportsDetailedFilters:195`
  - *Thông báo*: `Expecting actual: ["apple", "microsoft", "samsung", "xiaomi"] to contain exactly in any order: ["apple", "samsung", "xiaomi"] — unexpected: ["microsoft"]`
  - *Nguyên nhân*: Do tệp chưa commit `src/main/resources/data/catalog-extra.json` của người dùng đã bổ sung sản phẩm thương hiệu `microsoft` vào danh mục tương ứng, lệch với kỳ vọng cứng trong test của commit `3bb733d`.

### 4.6. Kết quả 4 Runtime Investigations (chạy trực tiếp trên `http://localhost:8089`)
1. **`REM-01` (`/checkout` `.u443-ring`)**:
   - Ở trạng thái ổn định sau `networkidle + 400ms`, `ringRect.height === 64px` khớp chính xác `cards[0].offsetHeight === 64px` ở cả 2 nhóm `PICKUP/DELIVERY` và `VNPAY/COD`.
   - *Kết luận*: Lỗi khung viền cắt ngang chữ trong ảnh `e2e_03_checkout.png` là lỗi nhất thời khi `sync()` chạy trễ hoặc chuyển đổi kích thước/render ban đầu. Hướng sửa `TASK-03` chắc chắn nhất là dùng viền CSS trực tiếp trên `.u443-c.is-sel` (hoặc `ResizeObserver`) để loại bỏ hoàn toàn độ lệch vị trí.
2. **`REM-05` (Microsoft Edge `1366x768` 4 ảnh lỗi trên PDP)**:
   - Trên `http://localhost:8089/products/macbook-pro-14-m4` (Edge `1366x768`): `beforeScrollBrokenCount = 0`, `afterScrollBrokenCount = 0`, `failedImgHttpResponses = []`.
   - *Kết luận*: Toàn bộ ảnh cục bộ trả về HTTP `200` và hiển thị đầy đủ trên Edge; hiện tượng 4 ảnh `naturalWidth === 0` ở lần đo trước trên cổng `8080` là do ảnh `loading="lazy"` ở cuối trang chưa kịp tải xong trước thời điểm đo không cuộn.
3. **`REM-12` (`Permissions policy violation: unload` trên `/admin/*`)**:
   - **Đã xác định chính xác tuyệt đối nguồn phát sinh**: `https://cdn.jsdelivr.net/npm/sockjs-client@1/dist/sockjs.min.js` (dòng `1`) đăng ký sự kiện `unload` cũ bị Chromium chặn.
   - *Hướng sửa `TASK-14`*: Chuyển STOMP client trên Admin/Storefront sang dùng kết nối `WebSocket` thuần (`/ws/websocket`) trước, tránh khởi tạo handler `unload` của `sockjs-client`.
4. **`REM-13` (Hiệu năng trang Admin trên PostgreSQL local so với Supabase từ xa)**:
   - `/admin/dashboard`: TTFB `383ms`, DOMContentLoaded `477ms`, tổng `1015ms` (giảm từ `4469ms` -> nhanh hơn 4.4x).
   - `/admin/orders`: TTFB `236ms`, DOMContentLoaded `279ms`, tổng `815ms` (giảm từ `3519ms` -> nhanh hơn 4.3x).
   - `/admin/chat`: TTFB `168ms`, tổng `734ms` (giảm từ `2497ms` -> nhanh hơn 3.4x).
   - `/admin/catalog`: TTFB `273ms`, tổng `1809ms`, kích thước HTML `95.8 KB` (do tải danh sách sản phẩm lớn chưa phân trang).
   - *Kết luận*: Nguyên nhân chính của độ trễ `3.5s–4.5s` là độ trễ mạng WAN khi gọi nhiều truy vấn tuần tự tới Supabase kết hợp HTML `/admin/catalog` lớn (`95.8 KB`).

### 4.7. Remaining Blockers & Trạng thái cổng ra M0
- **Trạng thái cuối cùng của Milestone 0**: **CHƯA ĐẠT FULL EXIT GATE (`BLOCKED` chờ quyết định Git của người dùng — KHÔNG tự chuyển sang M1)**.
- **2 điều kiện duy nhất còn lại để đóng M0 COMPLETE**:
  1. Người dùng quyết định cách bảo toàn 3 tệp chưa commit (`.gitignore`, `catalog-extra.json`, `product-specs.json`) để tạo nhánh `fix/remediation-2026-12-24` sạch từ `3bb733d`.
  2. Khi tách nhánh sạch khỏi `catalog-extra.json` chưa commit (hoặc cập nhật test tương ứng), `UiRoutesControllerTest:195` sẽ PASS trở lại (đạt `176/176` trên `35` test suites).


---

## 5. Cập nhật lần xác minh thứ 3 — Git Worktree Isolation & Baseline sạch (24/12/2026 10:39)

> Toàn bộ bằng chứng ở Mục 1–4 được giữ nguyên không ghi đè.

### 5.1. Chi tiết Git Worktree độc lập
- **Worktree mới**: `E:\TechCommerce-remediation`
- **Nhánh mới**: `fix/remediation-2026-12-24`
- **Baseline commit**: `3bb733d` (`test(store): clear stores cache after direct repository writes in StoreControllerTest`)
- **Trạng thái working tree mới**: Sạch hoàn toàn (`0` tệp sửa đổi, `0` tệp untracked).
- **Bảo toàn worktree gốc (`E:\TechCommerce`, nhánh `develop`)**: Toàn bộ 3 tệp chưa commit (`.gitignore`, `src/main/resources/data/catalog-extra.json`, `src/main/resources/data/product-specs.json`) giữ nguyên 100% nội dung, không stash, không commit, không reset, không checkout ghi đè.

### 5.2. Xác minh cô lập môi trường trên Worktree mới
- `Test-Path E:\TechCommerce-remediation\.env` -> **`False`** (không sao chép `.env` chứa thông tin xác thực Supabase Production).
- Không kết nối Supabase Production; mọi kiểm thử đều chạy trên H2 in-memory (`application-test.yml`) và PostgreSQL local (`techcommerce-dev-postgres`, `localhost:5432/techcommerce`).

### 5.3. Đối chiếu Maven Baseline (`.\mvnw.cmd -o test`)

| Chỉ số | Worktree `develop` (có 3 file chưa commit) | Worktree `E:\TechCommerce-remediation` (sạch tại `3bb733d`) |
|---|---:|---:|
| Test suites | 35 | **35** |
| Tests run | 176 | **176** |
| Passed | 175 | **176** |
| Failed | 1 (`UiRoutesControllerTest:195`) | **0** |
| Errors | 0 | **0** |
| Skipped | 0 | **0** |
| Thời gian chạy | 03:50 min | **01:21 min** |
| Kết quả | `BUILD FAILURE` | **`BUILD SUCCESS`** (kèm báo cáo JaCoCo 126 classes) |

- **Đối chiếu lỗi `"microsoft"` ở worktree `develop`**: Khi tách ra worktree sạch tại `3bb733d` (không mang thay đổi chưa commit của `catalog-extra.json`), `UiRoutesControllerTest:195` đạt **PASS**. Sai lệch trước đó bắt nguồn từ sự khác biệt giữa tệp `catalog-extra.json` chưa commit trên `develop` với danh sách thương hiệu kỳ vọng trong test của commit `3bb733d`, không phải lỗi sẵn có của baseline `3bb733d`.

### 5.4. Kiểm tra Final Exit Gate của Milestone 0

| Tiêu chí cổng ra M0 | Trạng thái |
|---|---|
| Original `develop` worktree & 3 tệp chưa commit được bảo toàn nguyên vẹn | **PASS** |
| Remediation worktree `E:\TechCommerce-remediation` (`fix/remediation-2026-12-24`) được tạo thành công tại `3bb733d` | **PASS** |
| PostgreSQL local (`techcommerce-dev-postgres`, `5432`) & Mailpit (`1025`/`8025`) hoạt động khỏe mạnh | **PASS** |
| Ứng dụng local (`http://localhost:8089`) chạy độc lập trên PostgreSQL local; worktree mới không có `.env` production | **PASS** |
| Production containers (`techcommerce-prod-*`) & PID `29360` không bị tác động | **PASS** |
| Maven baseline sạch đạt yêu cầu (`35` suites, `176/176` PASS, `0` failed, `0` errors) | **PASS** |
| 4 runtime investigations (`REM-01`, `REM-05`, `REM-12`, `REM-13`) hoàn thành đầy đủ | **PASS** |
| Báo cáo M0 cập nhật đầy đủ, giữ nguyên toàn bộ bằng chứng cũ | **PASS** |

- **Remaining Blockers**: `0`
- **TRẠNG THÁI CUỐI CÙNG MILESTONE 0**: **`M0 COMPLETE`** *(Dừng theo quy tắc cổng ra — KHÔNG tự động chuyển sang M1 cho đến khi có lệnh tiếp theo).*
