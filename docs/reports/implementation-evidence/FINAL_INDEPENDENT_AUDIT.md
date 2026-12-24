# Final Independent Remediation Audit — TechCommerce (M1–M6)

- **Chế độ kiểm toán**: `AUDIT ONLY` (không sửa mã nguồn, không sửa cấu hình, không commit/push/merge/deploy)
- **Repository kiểm toán**: `E:\TechCommerce-remediation`
- **Nhánh**: `fix/remediation-2026-12-24` | **Baseline commit**: `3bb733d`
- **Ngày kiểm toán**: 24/12/2026

---

## 1. Executive Summary

Đợt kiểm toán độc lập xác nhận toàn bộ thay đổi trên `E:\TechCommerce-remediation` tuân thủ đúng phạm vi Remediation Plan (`18` tệp sửa đổi, `1` lớp Java mới, `0` Flyway migration mới, `0` thay đổi dependencies, `0` tác động tới Production và worktree gốc `E:\TechCommerce`). Bộ test Maven đạt `177/177` PASS (`35/35` suites) và kiểm thử trình duyệt thật xác nhận `0` lỗi `axe-core` critical/serious, `0` lỗi tràn ngang trên 25 tổ hợp viewport × route, `0` lỗi Console `unload` trên Admin và E2E Checkout COD thành công.

Tuy nhiên, quá trình rà soát mã nguồn và đối chiếu log gốc phát hiện **2 điểm yếu kỹ thuật nhỏ trong code mới** (`AuthController` trường hợp 2 IP chia 3+2 lần sai, và `DemoDataSeeder` đọc `System.getenv("DB_URL")` thay vì `@Value`), **2 khoảng trống bằng chứng kiểm thử** (chưa assert `window._tcStompConnected === true` trực tiếp trên trình duyệt sau khi bỏ SockJS, và nhánh `<details>` của `REM-19` chưa kích hoạt vì DB local có `<= 3` voucher), cùng **1 blocker tài nguyên ảnh (`REM-15`)** và **2 hạng mục cố ý xử lý từng phần (`REM-13`, `REM-14`)**.

- **READY FOR COMMIT**: **YES** (sau khi quyết định có đưa thư mục `implementation-evidence/` vào commit hay không)
- **READY FOR MERGE**: **CONDITIONAL GO**
- **READY FOR PRODUCTION**: **NO-GO** (cần quy trình duyệt phát hành riêng, xác minh WebSocket runtime trên trình duyệt và quyết định về `REM-15`)

---

## 2. Git Integrity

| Tiêu chí | Kết quả xác minh trực tiếp | Trạng thái |
|---|---|---|
| Current branch | `fix/remediation-2026-12-24` | PASS |
| HEAD & Ancestry | `3bb733d` (`git merge-base --is-ancestor 3bb733d HEAD` exit `0`) | PASS |
| `git diff --check` | Exit `0` (0 lỗi trailing whitespace / conflict markers) | PASS |
| Số tệp sửa đổi (`M`) | `18` tệp (`+172 / -37` dòng) — khớp 100% dự kiến | PASS |
| Số lớp Java thêm mới (`??`) | `1` tệp (`src/main/java/com/techcommerce/auth/LoginAttemptService.java`) — khớp 100% dự kiến | PASS |
| Thư mục untracked khác | `implementation-evidence/` (11 báo cáo bằng chứng + tệp kiểm toán này) — nằm trong phạm vi tài liệu | PASS |
| Flyway migrations mới | `0` (giữ nguyên `11` tệp `V1`..`V11`) | PASS |
| Tệp `.env` trong worktree | `False` (không tồn tại) | PASS |
| Quét secrets trong `git diff` | `0` credentials/API keys/tokens bị rò rỉ (chỉ có chuỗi kiểm tra tên miền `"supabase.co"` trong câu `if` cảnh báo) | PASS |
| Worktree gốc `E:\TechCommerce` | Giữ nguyên nhánh `develop` cùng 3 tệp chưa commit (`.gitignore`, `catalog-extra.json`, `product-specs.json`) | PASS |

---

## 3. File Change Audit

Toàn bộ `19` tệp mã nguồn (`18` modified + `1` added) đều nằm chặt trong phạm vi `TASK-01`..`TASK-18`:
- **Java Backend (5 tệp)**: `LoginAttemptService.java` (mới), `AuthController.java`, `StorefrontUiController.java`, `DemoDataSeeder.java`, `SecurityConfig.java`.
- **Java Test (1 tệp)**: `AuthControllerTest.java` (`+35` dòng).
- **JSP Decorators & Views (8 tệp)**: `admin.jsp`, `auth.jsp`, `web.jsp`, `admin/support/chat.jsp`, `cart/index.jsp`, `product/_card.jsp`, `product/detail.jsp`, `product/list.jsp`.
- **Static CSS & JS (5 tệp)**: `lucian-components.css`, `main.css`, `lucian-components.js`, `notifications.js`, `tc-motion.js`.
- **Ngoài phạm vi remediation**: `0` tệp. Không có thay đổi trên `pom.xml`, `application*.yml`, `docker-compose*.yml` hay `db/migration/`.

---

## 4. Code Review Findings

Đánh giá độc lập toàn bộ `git diff` phát hiện 4 nhận xét kỹ thuật cần ghi nhận rõ (không tự sửa do chế độ `AUDIT ONLY`):

### CR-01 (Medium — Security Edge Case): Trường hợp tấn công 2 IP (3 + 2 = 5 lần sai) tại `AuthController.java:108, 124`
- **Vị trí**: `AuthController.java:108` (`if (user.isCurrentlyLocked(now) && !loginAttemptService.hasActiveIpLockForEmail(cleanEmail, now))`) và dòng `124` (`if (ipLocked || attempts >= MAX_FAILED_ATTEMPTS)`).
- **Phân tích**: Kịch bản 1 IP tấn công 5 lần đã được chặn đúng (nạn nhân ở IP khác vẫn đăng nhập được). Tuy nhiên, nếu kẻ tấn công dùng 2 IP gửi 3 lần sai từ IP A và 2 lần sai từ IP B, `user.failedLoginAttempts` đạt `5` khiến `user.lockedUntil` được đặt, trong khi cả IP A lẫn IP B đều chưa đạt 5 lần riêng lẻ (`hasActiveIpLockForEmail == false`), dẫn tới nạn nhân vẫn bị khóa 15 phút. Ngoài ra, khi IP A đang bị khóa (`hasActiveIpLockForEmail == true`), khóa toàn cục `user.isCurrentlyLocked` bị bỏ qua đối với các IP mới khác trong 15 phút đó.
- **Đề xuất**: Ở lần cập nhật sau, tách hoàn toàn khóa brute-force theo `(IP, email)` khỏi khóa hành chính của Admin, và chỉ khóa toàn cục khi có ngưỡng bất thường đa IP (ví dụ `>= 20` lần trong 15 phút).

### CR-02 (Low — Reliability): `DemoDataSeeder.java:70` chỉ kiểm tra `System.getenv("DB_URL")`
- **Vị trí**: `DemoDataSeeder.java:70`.
- **Phân tích**: Khi `DB_URL` được nạp qua cơ chế `spring.config.import: optional:file:.env[.properties]` (không export ra biến môi trường hệ điều hành), `System.getenv("DB_URL")` có thể trả về `null`, khiến cảnh báo `supabase.co` không kích hoạt.
- **Đề xuất**: Inject `@Value("${spring.datasource.url:}") String datasourceUrl` thay cho `System.getenv("DB_URL")`.

### CR-03 (Low — Verification Gap): Kết nối STOMP qua WebSocket thuần sau khi bỏ SockJS (`notifications.js:140`)
- **Vị trí**: `notifications.js:140`, `admin.jsp:264`, `web.jsp:431`.
- **Phân tích**: Bỏ `sockjs-client@1` đã xóa sạch lỗi Console `Permissions policy violation: unload`, và backend `WebSocketAuthTest` (4/4) PASS trên `/ws/websocket`. Tuy nhiên, log Playwright M5 mới chỉ xác nhận `unloadErrors=0` mà chưa assert trực tiếp `window._tcStompConnected === true` và nhận sự kiện realtime trên trình duyệt thật.
- **Đề xuất**: Bổ sung 1 bước smoke test trên trình duyệt xác nhận `window._tcStompConnected === true` sau khi đăng nhập Admin/Customer.

### CR-04 (Low — CSS Observation): Sử dụng `html, body { overflow-x: clip; }` trong `main.css`
- **Vị trí**: `main.css:800`.
- **Phân tích**: `min-w-0` trong `product/list.jsp` giải quyết đúng gốc tràn ngang của `.tc-cat-strip` trên grid. Lớp `overflow-x: clip` bảo vệ bổ sung an toàn (không làm hỏng `position: sticky`), nhưng có thể che phần mép phải của phần tử nhỏ nếu còn tràn nhẹ trên `320px`. Không ảnh hưởng chức năng chính nhưng nên theo dõi khi thêm thành phần mới vào header.

---

## 5. Test Evidence Verification

Đối chiếu giữa các báo cáo trong `implementation-evidence/` với log thực thi thô (`task-342.log`, `task-350.log`, `task-362.log`):

| Bằng chứng | Log gốc đối chiếu | Khớp báo cáo? | Ghi chú khoảng trống |
|---|---|---|---|
| Maven `177/177` PASS, `35/35` suites, JaCoCo `128` classes | `task-342.log` (`BUILD SUCCESS`, `01:24 min`) | **Khớp 100%** | Không có |
| Chrome `axe-core` 0 critical/serious (Home, Products, PDP, Register, Profile, Admin Chat) | `task-350.log` + `task-362.log` (`REGISTER_AXE: 0 []`, `PROFILE_AXE: 0 []`) | **Khớp 100%** | Không có |
| Responsive 25/25 tổ hợp (5 viewport × 5 routes) | `task-362.log` (`OVERFLOWS: 0`) | **Khớp 100%** | Không có |
| Checkout E2E COD + Cleanup | `task-350.log` (`TC-20261224-3D64C5FD`, cancel `/orders`) | **Khớp 100%** | Không có |
| Admin Console `0` `unload` errors & CSV HTTP `200` | `task-350.log` (`unloadErrors=0`, `HTTP 200`) | **Khớp 100%** | Chưa assert `window._tcStompConnected === true` (xem `CR-03`) |
| Microsoft Edge `1366x768` PDP `0` broken images | `task-350.log` (`brokenImgs=0`) | **Khớp 100%** | Không có |
| Cart `<details>` voucher (`REM-19`) | `task-350.log` (`detailsSummaryCount=0`) | **Cần lưu ý** | DB local seed `<= 3` voucher nên nhánh `fn:length > 3` chưa hiển thị trực quan khi test local; mã JSP hợp lệ nhưng cần xác nhận trên DB có `> 3` voucher. |
| Local DB Isolation | `task-220.log` (`jdbc:postgresql://localhost:5432/techcommerce`, Flyway v11) | **Khớp 100%** | Không có |

---

## 6. Bug Disposition Verification (20/20 Bugs)

| Nhóm trạng thái | Số lượng | Mã lỗi | Kết quả kiểm toán |
|---|---:|---|---|
| **FIXED & VERIFIED** | `17` | `REM-01`..`REM-12`, `REM-16`..`REM-20` | Đều có bằng chứng thực thi thật khớp log gốc (lưu ý nhỏ `CR-01` ở `REM-06`, `CR-02` ở `REM-20`, `CR-03` ở `REM-12`, và điều kiện `> 3` voucher ở `REM-19`). |
| **PARTIALLY FIXED** | `2` | `REM-13`, `REM-14` | **Trung thực, không tô hồng**: `REM-14` ghi rõ chỉ mới bật `Content-Security-Policy-Report-Only` (Stage 1 `RSK-01`, chưa bật enforce bỏ `'unsafe-inline'`); `REM-13` ghi rõ kết quả profiling local (`1.01s`/`0.81s`) và phạm vi chưa phân trang `/admin/catalog` (`95.8 KB` HTML). |
| **BLOCKED** | `1` | `REM-15` | **Trung thực, giữ đúng tiêu chuẩn**: Xác minh không đưa ảnh watermark hay ảnh `dell-u2723qe-arm.jpg` (`"2025 Desk Setup"`) vào thay thế. Chờ ảnh chính hãng sạch từ chủ dự án. |

---

## 7. Security Assessment

- **Cải thiện thực chất**: Lỗ hổng `V5-14` (1 IP lạ khóa tài khoản nạn nhân) đã giảm thiểu rõ rệt; CSP Report-Only đã bật đúng lộ trình `RSK-01`; gỡ `sockjs-client@1` giảm 1 phụ thuộc CDN ngoài.
- **Điểm cần gia cố ở vòng tiếp theo**: Xử lý edge case 2-IP (`CR-01`) trong `AuthController`, chuyển `DemoDataSeeder` sang `@Value` (`CR-02`), và lập kế hoạch tách 29 `on*=` handlers + 12 inline `<script>` để tiến tới bật CSP enforce bỏ `'unsafe-inline'`.
- **Không phát sinh lỗ hổng mới**: CSRF, `HttpOnly` JWT cookies, RBAC `ADMIN`/`STAFF`/`CUSTOMER`, và `storeId` isolation không bị suy yếu.

---

## 8. Production Safety

| Kiểm tra an toàn Production | Kết quả |
|---|---|
| Không có Flyway migration mới / migration Production | **XÁC NHẬN** (`11` tệp migration gốc giữ nguyên) |
| Không có kết nối / thay đổi Supabase Production | **XÁC NHẬN** (worktree không có `.env`, kiểm thử chạy trên H2 + `localhost:5432`) |
| Không có Production deployment | **XÁC NHẬN** |
| Không có Production container bị tác động | **XÁC NHẬN** (`techcommerce-prod-app`, `techcommerce-prod-nginx`, `techcommerce-prod-tunnel` giữ nguyên trạng thái `Up`) |
| Không có secrets đưa vào Git | **XÁC NHẬN** |
| Worktree gốc `E:\TechCommerce` không bị thay đổi | **XÁC NHẬN** (`develop` giữ nguyên 3 tệp chưa commit) |

---

## 9. Remaining Blockers

1. **`REM-15` (`BLOCKED`)**: Thiếu tệp ảnh chính hãng sạch watermark cho `Dell UltraSharp U2723QE` (`dell-u2723qe-front.jpg`).
2. **`CR-03` (Verification Gap)**: Cần xác nhận 1 bước trực tiếp trên trình duyệt rằng `window._tcStompConnected === true` sau khi chuyển từ SockJS sang native WebSocket `/ws/websocket`.
3. **`REM-14` Stage 2 & `REM-13` Catalog Pagination**: Hai hạng mục cố ý để ở trạng thái `PARTIALLY FIXED` cần chủ dự án chấp nhận tách sang đợt sau nếu muốn phát hành ngay đợt này.

---

## 10. Commit Readiness — **READY FOR COMMIT**

- **Đánh giá**: **YES (READY FOR COMMIT)** trên nhánh `fix/remediation-2026-12-24` tại `E:\TechCommerce-remediation`.
- **Cơ sở**: `git diff --check` sạch, `18` tệp sửa + `1` lớp mới đúng phạm vi, `0` secrets, `177/177` Maven PASS.
- **Lưu ý trước khi chạy `git commit`**: Chủ dự án quyết định có đưa thư mục `implementation-evidence/` vào commit hay giữ ngoài Git / lưu riêng.

---

## 11. Merge Readiness — **CONDITIONAL GO**

- **Đánh giá**: **CONDITIONAL GO** (chưa tự động merge vào `develop`).
- **Điều kiện để chuyển sang GO Merge**:
  1. Xác nhận `window._tcStompConnected === true` trên trình duyệt thật (`CR-03`).
  2. Chủ dự án quyết định sửa ngay hay đưa sang backlog 2 nhận xét nhỏ `CR-01` (2-IP edge case) và `CR-02` (`DemoDataSeeder` `@Value`).
  3. Chấp nhận disposition hiện tại của `REM-13`, `REM-14` và `REM-15`.

---

## 12. Production Deployment Readiness — **NO-GO**

- **Đánh giá**: **NO-GO (Chưa được phép deploy trực tiếp lên `https://techcommerce.store`)**.
- **Điều kiện bắt buộc để mở khóa Production Deployment**:
  1. Hoàn tất Commit + Merge vào nhánh phát hành theo phê duyệt riêng.
  2. Xác nhận kết nối realtime WebSocket hoạt động qua Production Nginx (`location /ws` -> `/ws/websocket`).
  3. Quyết định phương án cho `REM-15` (bổ sung ảnh sạch `Dell U2723QE` hoặc chấp nhận phát hành trước).
  4. Build Docker image mới (tag dự phòng `techcommerce:pre-remediation` trước khi deploy), chạy smoke test và đo lại Lighthouse CWV (`BUG-024`) sau khi lên môi trường staging/production.

---

## Danh sách quyết định cần chủ dự án phê duyệt

1. **Commit**: Có phê duyệt commit `18` tệp sửa + `LoginAttemptService.java` trên nhánh `fix/remediation-2026-12-24` không, và có commit kèm thư mục `implementation-evidence/` không?
2. **Code Review Findings (`CR-01`, `CR-02`, `CR-03`)**: Muốn sửa ngay 2 điểm nhỏ `CR-01`/`CR-02` và chạy xác minh `window._tcStompConnected === true` trước khi merge, hay đưa `CR-01`/`CR-02` sang backlog?
3. **Disposition `REM-15` (ảnh watermark)**: Cung cấp ảnh chính hãng sạch để thay trước khi release hay chấp nhận hoãn sang đợt cập nhật media sau?
4. **Disposition `REM-14` & `REM-13`**: Xác nhận chấp nhận phát hành đợt này với CSP Report-Only (Stage 1) và chưa phân trang `/admin/catalog`, tách Stage 2 CSP enforcement sang sprint tiếp theo?
5. **Quy trình Merge & Deploy Production**: Thời điểm và phê duyệt riêng để merge nhánh và build/deploy image Docker mới.
