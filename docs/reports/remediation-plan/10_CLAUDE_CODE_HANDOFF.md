# 10 – Hướng dẫn bàn giao triển khai cho Claude Code (Claude Code Handoff)

Tài liệu này là quy ước bàn giao chính thức từ **Antigravity (Architect / Lead QA)** sang **Claude Code (Implementation Agent)**.

---

## 1. Quy tắc làm việc bắt buộc

1. **Thực thi tuần tự theo từng Milestone (`M0` -> `M1` -> `M2` -> `M3` -> `M4`)**: Chỉ chuyển sang Milestone tiếp theo khi toàn bộ Task trong Milestone hiện tại đã PASS test tự động và kiểm tra trình duyệt.
2. **Không tự ý mở rộng phạm vi (No Scope Creep)**: Chỉ sửa đúng danh sách tệp và yêu cầu trong từng Task thuộc `06_DETAILED_TASK_BREAKDOWN.md`. Không refactor diện rộng các module không liên quan.
3. **Không thay đổi Database Schema**: Kế hoạch này không tạo hay chỉnh sửa Flyway migration (`V1`..`V11`). Nếu bước điều tra `M0` phát hiện bắt buộc cần migration, PHẢI dừng lại và báo lại Antigravity để cập nhật kế hoạch trước.
4. **Không tự đánh dấu hoàn thành nếu test chưa PASS**: Mọi Task hoàn thành bắt buộc kèm bằng chứng chạy `mvnw.cmd test` và/hoặc kịch bản Playwright tái hiện -> xác nhận sửa lỗi.
5. **Bảo toàn tuyệt đối Business Rules & API Contracts**:
   - Không đổi cấu trúc JSON của `/api/products/suggest`, `/api/notifications`, `/api/reviews`, `/api/health`.
   - Không đổi hành vi xác thực `HttpOnly` JWT cookie, CSRF token và phân quyền `ADMIN` / `STAFF` (lọc theo `storeId`) / `CUSTOMER`.
   - Không đổi cơ chế trừ/hoàn tồn kho và chống đặt trùng đơn hàng.
   - Không chỉnh sửa thư mục `E:\TechCommerce\implementation-plan\` cũ.
6. **Vai trò QA độc lập**: Sau khi Claude Code hoàn tất từng Milestone (hoặc xong `M4`), Antigravity sẽ chạy kiểm thử hồi quy độc lập trên trình duyệt thực tế (`M5`). Antigravity không trực tiếp sửa code do Claude Code viết.

---

## 2. Yêu cầu bắt buộc ở Milestone 0 trước khi viết dòng code đầu tiên

Claude Code PHẢI hoàn thành 4 kiểm tra sau trước khi bắt đầu `M1`:
1. Kiểm tra `.env` cục bộ: đảm bảo `DB_URL` trỏ DB cục bộ/test, không trỏ Supabase production.
2. Tạo nhánh Git mới (ví dụ `fix/remediation-2026-12-24`) từ commit `3bb733d`.
3. Chạy `mvnw.cmd test` và lưu kết quả baseline (35 suite test PASS).
4. Hoàn tất bước điều tra runtime cho 4 mục `NEEDS INVESTIGATION`:
   - `REM-01`: Ghi lại giá trị computed `--h`, `--y`, `offsetHeight`, `height` của `.u443-ring` và `.u443-c` tại `/checkout`.
   - `REM-05`: In danh sách `src`, `loading`, `complete`, `naturalWidth`, HTTP status của 4 ảnh lỗi trên Microsoft Edge tại `/products/macbook-pro-14-m4` (trước và sau khi cuộn trang).
   - `REM-12`: Ghi lại `msg.location()` (URL + số dòng) của lỗi `Permissions policy violation: unload` trên `/admin/dashboard`.
   - `REM-13`: Ghi lại số lượng câu SQL và thời gian thực thi của `/admin/dashboard`, `/admin/catalog`, `/admin/orders`.

---

## 3. Lệnh bàn giao tóm tắt theo từng nhóm Task

### Milestone 1 (P0 — Làm song song được)
- **`TASK-03` (`REM-01`)**: Sửa `.u443-ring` tại `lucian-components.css` / `lucian-components.js` / `order/checkout.jsp` dựa trên kết quả DevTools ở `M0`. Verify bằng Playwright trên `/checkout` (PICKUP/DELIVERY, VNPAY/COD, Light & Dark).
- **`TASK-06` (`REM-02`)**: Thêm `min-w-0` cho cột nội dung chính ở `product/list.jsp` và khóa `max-width: 100%` cho `.tc-cat-strip` trong `main.css`. Verify `scrollWidth <= clientWidth` tại `390x844` và `320x568`.

### Milestone 2 (P1)
- **`TASK-01` (`REM-06`)**: Thêm bộ đếm giới hạn đăng nhập theo `(IP, email)` có TTL 15 phút & bounded capacity trong `AuthController.java` + `LoginAttemptService.java`. Viết test IP A bị khóa sau 5 lần sai, IP B đăng nhập đúng vẫn thành công.
- **`TASK-04` (`REM-04`)**: Pre-select biến thể mặc định trên `product/detail.jsp` (trừ khi có `?chooseVariant=true`), điền sẵn `.js-variant-id` khớp với giá/SKU đang hiển thị. Chạy `QaV5RegressionTest` + E2E mua biến thể 1 và biến thể 2.
- **`TASK-05` (`REM-05`)** *(sau `TASK-04`)*: Vá nguyên nhân 4 ảnh `naturalWidth === 0` trên Microsoft Edge theo kết quả điều tra `M0`. Verify 0 ảnh lỗi trên Edge `1366x768`.
- **`TASK-07` (`REM-03`)**: Thu gọn FAB `.u450-fab` trên mobile và thêm vùng đệm đáy cho `footer`/`main` + tránh `#tc-pdp-sticky-bar`.
- **`TASK-09` (`REM-07`)**: Thay `min-[360px]:inline` / `min-[390px]:inline` bằng CSS chuẩn trong `main.css` + thêm `aria-label="Trang chủ TechCommerce"` ở `web.jsp`. Verify 0 lỗi `link-name` bằng `axe-core`.

### Milestone 3 (P2)
- **`TASK-08` (`REM-08`)** *(sau `TASK-09`)*: Chống tràn ngang `320x568` trên `auth.jsp` và `web.jsp`.
- **`TASK-11` (`REM-09`)**: Sửa độ tương phản >= 4.5:1 ở `admin/support/chat.jsp:127`, `detail.jsp` (`#F59E0B` -> `#B45309`), và `.u036-word`.
- **`TASK-12` (`REM-10`)** *(sau `TASK-04`)*: Gắn và đồng bộ thuộc tính `inert` cho `#tc-pdp-sticky-bar`.
- **`TASK-13` (`REM-11`)** *(sau `TASK-06`)*: Thêm `aria-label` cho `#filter-min-price` và `#filter-max-price` ở `product/list.jsp`.
- **`TASK-14` (`REM-12`)**: Loại bỏ nguồn gọi `unload` trên trang Admin theo kết quả điều tra `M0`.
- **`TASK-15` (`REM-13`)**: Tối ưu truy vấn `/admin/dashboard`, `/admin/catalog`, `/admin/orders` giảm xuống `< 1.5s` local; giữ nguyên số liệu KPI, CSV và phân quyền `STAFF`.
- **`TASK-16` (`REM-15`)**: Thay ảnh watermark `dell-u2723qe-front.jpg` (và kiểm tra `corsair-rm850e-850w.jpg`).
- **`TASK-10` (`REM-16`)** *(sau `TASK-07`, `TASK-08`)*: Nâng vùng chạm mobile `>= 24x24px`.
- **`TASK-02` (`REM-14`)** *(CUỐI CÙNG trong M3)*: Triển khai CSP Nonce + tách inline JS handlers, bỏ `'unsafe-inline'` khỏi `script-src` trong `SecurityConfig.java`.

### Milestone 4 (P3)
- **`TASK-17` (`REM-17`, `REM-18`, `REM-19`)** *(sau `TASK-13`)*: Chống trùng badge `_card.jsp`, hoán đổi `minPrice > maxPrice`, thu gọn voucher `/cart`, chỉnh trust strip mobile `health.jsp`.
- **`TASK-18` (`REM-20`)**: Xác nhận `app.seed-demo-data=false` ở `prod` và bổ sung cảnh báo `.env`.

---

## 4. Mẫu báo cáo bắt buộc của Claude Code sau mỗi Milestone

Sau khi hoàn thành mỗi Milestone, Claude Code phải báo cáo đầy đủ 5 mục sau:
1. **Danh sách Task & Bug ID đã xử lý**.
2. **Danh sách chính xác các tệp đã tạo/chỉnh sửa** (kèm `git diff --stat`).
3. **Giải thích các quyết định kỹ thuật** (đặc biệt với các mục cần điều tra ở `M0` và `TASK-02` CSP).
4. **Kết quả chạy test thực tế**: output `mvnw.cmd test`, kết quả Playwright (Chrome/Edge), kết quả `axe-core` và screenshot đối chứng.
5. **Các vấn đề phát sinh hoặc giới hạn còn lại** (nếu có).
