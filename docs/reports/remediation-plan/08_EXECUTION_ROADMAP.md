# 08 – Lộ trình thực hiện (Execution Roadmap)

> **Lưu ý về ước lượng**: Mọi ước lượng nỗ lực (effort) dưới đây chỉ là ước tính kỹ thuật dựa trên độ phức tạp của từng Task, không phải cam kết tiến độ hay phân bổ nhân lực.

---

## Milestone 0: Preparation and Baseline Verification
- **Objective**: Thiết lập nhánh làm việc an toàn, xác nhận trạng thái xanh của 35 bộ test hiện có và hoàn tất 3 bước điều tra ngắn (`REM-01`, `REM-05`, `REM-12`) + profiling SQL (`REM-13`) trước khi sửa code.
- **Tasks**:
  - Tạo nhánh làm việc riêng từ `3bb733d` (ví dụ `fix/remediation-2026-12-24`).
  - Xác nhận `.env` cục bộ trỏ tới PostgreSQL Docker cục bộ (KHÔNG dùng chung Supabase production).
  - Chạy `mvnw.cmd test` ghi nhận baseline (35 suite test PASS).
  - Chạy điều tra runtime cho `REM-01` (computed `--h`/`--y` của `.u443-ring`), `REM-05` (4 ảnh `naturalWidth === 0` trên Edge), `REM-12` (`msg.location()` của lỗi `unload` trên Admin) và `REM-13` (timing SQL `/admin/dashboard`).
- **Dependencies**: Không.
- **Expected Deliverables**: Log baseline `mvnw test` xanh + ghi chú kết quả 4 điểm điều tra.
- **Exit Criteria**: 35/35 suite PASS; xác định xong nguyên nhân gốc cho `REM-01`, `REM-05`, `REM-12`, `REM-13`.
- **Risks**: Chạy nhầm lên DB production nếu chưa kiểm tra `.env`.
- **Verification Method**: Kiểm tra kết nối `DB_URL` và log Maven/Playwright.
- **Estimated Effort**: 1–2 giờ (ước tính).

---

## Milestone 1: Critical & P0 Bug Remediation
- **Objective**: Khắc phục ngay 2 lỗi P0 ảnh hưởng trực tiếp trải nghiệm thanh toán và duyệt danh mục trên điện thoại.
- **Tasks**:
  - `TASK-03` (`REM-01`: Viền xanh `.u443-ring` trên `/checkout`) — *Parallelizable*
  - `TASK-06` (`REM-02`: Tràn ngang `.tc-cat-strip` trên `/products`) — *Parallelizable*
- **Dependencies**: Milestone 0.
- **Expected Deliverables**: Commit riêng cho từng task + ảnh chụp `/checkout` và `/products` (`390x844`, `320x568`).
- **Exit Criteria**: Viền radio `/checkout` ôm khít 1 thẻ; `/products` đạt `scrollWidth <= clientWidth` trên cả 5 viewport.
- **Risks**: Thay đổi CSS ảnh hưởng Dark Mode hoặc thanh cuộn ngang trên Safari/Chrome.
- **Verification Method**: Playwright visual check + `mvnw test`.
- **Estimated Effort**: 2–3 giờ (ước tính).

---

## Milestone 2: High Priority (P1) Bug Remediation
- **Objective**: Vá lỗ hổng khóa tài khoản theo email, khôi phục trải nghiệm mua ngay trên PDP, xử lý lỗi ảnh trên Edge, FAB che nút và khôi phục tên thương hiệu + `link-name`.
- **Tasks**:
  - `TASK-01` (`REM-06` / `V5-14`: IP-scoped login throttle) — *Parallelizable*
  - `TASK-04` (`REM-04`: Tự chọn biến thể mặc định PDP) — *Parallelizable*
  - `TASK-05` (`REM-05`: 4 ảnh lỗi trên Edge tại PDP) — *Sequential sau `TASK-04`*
  - `TASK-07` (`REM-03`: FAB che CTA & footer) — *Parallelizable*
  - `TASK-09` (`REM-07`: Tên `TechCommerce.` & `link-name` trên `web.jsp`) — *Parallelizable*
- **Dependencies**: Milestone 1.
- **Expected Deliverables**: Bộ test mới cho `LoginAttemptService`/`AuthControllerTest`, báo cáo Playwright Chrome + Edge và `axe-core` sạch `link-name`.
- **Exit Criteria**: IP khác không khóa được tài khoản nạn nhân; bấm mua ngay trên PDP không lỗi; Edge 0 ảnh lỗi; FAB không che CTA; 0 lỗi `link-name`.
- **Risks**: Sửa `detail.jsp` làm ảnh hưởng `QaV5RegressionTest`; sửa `web.jsp` làm thay đổi độ rộng header `320px`.
- **Verification Method**: `mvnw test` + Playwright E2E trên Chrome & Edge + `axe-core`.
- **Estimated Effort**: 6–8 giờ (ước tính).

---

## Milestone 3: Medium Priority (P2) Bug Remediation
- **Objective**: Đạt sạch lỗi WCAG 2.2 AA (`axe-core`), sạch tràn ngang `320x568`, sạch lỗi Console trên Admin, tối ưu tốc độ tải Admin, thay ảnh watermark và loại bỏ `'unsafe-inline'` khỏi CSP `script-src`.
- **Tasks**:
  - Đợt 3A (có thể song song):
    - `TASK-08` (`REM-08`: Header `320x568` trên `/auth/login`, `/`, PDP) — *sau `TASK-09`*
    - `TASK-11` (`REM-09`: Tương phản màu `/admin/chat`, PDP `5★`, `.u036-word`)
    - `TASK-12` (`REM-10`: `#tc-pdp-sticky-bar` `inert`) — *sau `TASK-04`*
    - `TASK-13` (`REM-11`: Label cho `minPrice`/`maxPrice`) — *sau `TASK-06`*
    - `TASK-14` (`REM-12`: Sửa `Permissions policy violation: unload` trên Admin)
    - `TASK-15` (`REM-13`: Tối ưu hiệu năng `/admin/dashboard`, `/catalog`, `/orders`)
    - `TASK-16` (`REM-15`: Thay ảnh watermark `Dell U2723QE`)
  - Đợt 3B (tuần tự sau 3A):
    - `TASK-10` (`REM-16`: Vùng chạm mobile `>= 24x24px`) — *sau `TASK-07`, `TASK-08`*
    - `TASK-02` (`REM-14`: Loại bỏ `'unsafe-inline'` khỏi CSP `script-src`) — *chạy CUỐI CÙNG trong M3*
- **Dependencies**: Milestone 2.
- **Expected Deliverables**: Báo cáo `axe-core` 0 lỗi serious/critical; báo cáo timing Admin `< 1.5s`; CSP header đạt chuẩn không lỗi Console.
- **Exit Criteria**: Toàn bộ 9 lỗi P2 đều PASS kiểm tra xác nhận tương ứng; không có chức năng JS nào bị CSP chặn.
- **Risks**: `TASK-02` (CSP nonce) có rủi ro cao nhất làm liệt nút có inline `onclick`/`onchange` nếu bỏ sót.
- **Verification Method**: `mvnw test` + Playwright toàn bộ tương tác + `axe-core` + Timing check.
- **Estimated Effort**: 10–14 giờ (ước tính).

---

## Milestone 4: Low Priority (P3) Bug Remediation
- **Objective**: Hoàn thiện các lỗi UX/UI nhỏ và rào chắn vận hành môi trường.
- **Tasks**:
  - `TASK-17` (`REM-17`, `REM-18`, `REM-19`: Trùng badge, khoảng giá ngược, voucher `/cart`, trust strip mobile) — *sau `TASK-13`*
  - `TASK-18` (`REM-20`: Vệ sinh cấu hình dữ liệu mẫu & cảnh báo `.env`) — *Parallelizable*
- **Dependencies**: Milestone 3 (trừ `TASK-18` độc lập).
- **Expected Deliverables**: Commit hoàn thiện UX + tài liệu/rào chắn `.env`.
- **Exit Criteria**: 0 badge trùng lặp; khoảng giá ngược tự hoán đổi; Hero trang chủ thấy rõ ở `320x568`.
- **Risks**: Thấp.
- **Verification Method**: Playwright functional + visual check.
- **Estimated Effort**: 2–3 giờ (ước tính).

---

## Milestone 5: Full Regression Testing
- **Objective**: Kiểm thử hồi quy toàn hệ thống sau khi gộp toàn bộ thay đổi từ M1–M4.
- **Tasks**:
  - Chạy toàn bộ `mvnw.cmd test` (35+ suite unit/integration/concurrency/RBAC).
  - Chạy lại bộ Playwright E2E đầy đủ trên Chrome (Guest -> PDP -> Cart -> Login Merge -> Checkout COD -> `/orders` -> Cancel; Admin CRUD & CSV export; Staff RBAC; Auth).
  - Chạy lại ma trận Responsive 5 viewport (`1920`, `1366`, `768`, `390`, `320`) ở cả Light & Dark Mode.
  - Chạy lại Cross-Browser trên Microsoft Edge.
  - Chạy lại `axe-core` WCAG 2.2 AA trên tất cả 30 route.
- **Dependencies**: Milestone 1, 2, 3, 4 hoàn tất.
- **Expected Deliverables**: Báo cáo Regression mới (0 lỗi P0/P1/P2 mở).
- **Exit Criteria**: 100% test tự động PASS, 0 lỗi Console/PageError, 0 tràn ngang, 0 lỗi `axe-core` critical/serious.
- **Risks**: Phát sinh lỗi tương tác chéo giữa CSP nonce (`TASK-02`) và các tính năng phụ.
- **Verification Method**: Thực thi độc lập bởi Antigravity QA.
- **Estimated Effort**: 3–4 giờ (ước tính).

---

## Milestone 6: Final QA and Release Readiness
- **Objective**: Đánh giá Go/No-Go theo `12_RELEASE_READINESS_PLAN.md`, kiểm tra cấu hình production (`application-prod.yml`, Nginx, Cloudflare) và ký duyệt phát hành.
- **Tasks**:
  - Rà soát checklist phát hành, phương án rollback và smoke test sau deploy.
  - Đo lại Lighthouse Core Web Vitals trên staging/production sau deploy để xác nhận `BUG-024`.
- **Dependencies**: Milestone 5 PASS.
- **Expected Deliverables**: Báo cáo Release Readiness & quyết định Go/No-Go.
- **Exit Criteria**: Đáp ứng 100% điều kiện Go trong `12_RELEASE_READINESS_PLAN.md`.
- **Risks**: Sai lệch cấu hình giữa local và container production (như đã từng gặp với `BUG-003`).
- **Verification Method**: Antigravity QA + Technical Lead duyệt.
- **Estimated Effort**: 1–2 giờ (ước tính).
