# 13 – Báo cáo kiểm tra tính đầy đủ và nhất quán của kế hoạch (Plan Validation Report)

Tài liệu này thực hiện bước tự kiểm tra cuối cùng (Phase 14 – Final Validation) cho toàn bộ 12 tài liệu kế hoạch trong `E:\TechCommerce\remediation-plan\`.

---

## 1. Bảng kiểm tra tuân thủ yêu cầu

| Hạng mục kiểm tra | Trạng thái | Ghi chú xác minh |
|---|---|---|
| Đã đọc và đối chiếu toàn bộ báo cáo QA hiện có? | **PASS** | Đã đọc `docs/qa/FULL-WEBSITE-QA-REPORT-V5-2026-12-22.md`, `audit-report/BUG_REPORT.md`, `audit-report/TEST_EXECUTION_SUMMARY.md`, và báo cáo QA Live 24/12/2026 (`qa_audit_report.md`). |
| Đã đối chiếu với `E:\TechCommerce\implementation-plan\` cũ? | **PASS** | Đã đọc `01_IMPLEMENTATION_MASTER_PLAN.md` và `02_BUG_PRIORITIZATION.md`; ghi nhận đầy đủ các lỗi đã vá ở `3bb733d` và các lỗi mới phát sinh; không sửa file cũ. |
| Mọi BUG còn mở đều có Root Cause Analysis? | **PASS** | 20/20 lỗi (`REM-01`..`REM-20`) có phân tích trong `02_ROOT_CAUSE_ANALYSIS.md`, phân biệt rõ `Confirmed` (16), `Probable (Verify)` (2) và `Requires Verification` (2). |
| Mọi BUG đều có phương án khắc phục cụ thể? | **PASS** | 20/20 lỗi được ánh xạ đầy đủ trong `03_BUG_REMEDIATION_MATRIX.md`. |
| Mọi BUG đều có test case (Repro, Verify, Negative, Regression)? | **PASS** | 20/20 lỗi có đủ 4 loại test case và bằng chứng cần thu thập trong `07_TEST_AND_REGRESSION_STRATEGY.md`. |
| Mọi Task đều có Acceptance Criteria và Rollback Strategy? | **PASS** | 18/18 Task trong `06_DETAILED_TASK_BREAKDOWN.md` có đủ Files, Steps, Tests, AC và Rollback; tổng hợp AC toàn hệ thống tại `11_ACCEPTANCE_CRITERIA.md`. |
| Thứ tự phụ thuộc và khả năng chạy song song có xung đột không? | **PASS** | Đã tách tuần tự toàn bộ task chạm chung file (`web.jsp`: `TASK-09 -> TASK-08 -> TASK-10`; `detail.jsp`: `TASK-04 -> TASK-05/TASK-12`; `list.jsp`: `TASK-06 -> TASK-13 -> TASK-17`; `TASK-02` CSP chạy cuối cùng trước `M5`). |
| Có Task nào bị trùng lặp hoặc bỏ sót Bug không? | **PASS** | 0 task trùng lặp; 20/20 bug được phủ kín bởi 18 task (`TASK-17` gom 3 lỗi P3 UX liên quan `REM-17`, `REM-18`, `REM-19`). |
| Tuân thủ tuyệt đối chế độ `PLANNING ONLY`? | **PASS** | 0 tệp mã nguồn Java/JSP/CSS/JS, cấu hình, DB, dependency hay Git bị chỉnh sửa. |

---

## 2. Danh sách các mục `NEEDS INVESTIGATION` (không suy đoán)

Có **4 điểm kỹ thuật** cần Claude Code xác minh runtime ngay tại **Milestone 0** trước khi viết code sửa lỗi:

1. **`REM-01` (`TASK-03`) — Nguyên nhân chính xác chiều cao sai của `.u443-ring` trên `/checkout`**:
   - *Đã biết*: `lucian-components.js:1304-1305` gán `--h` từ `cards[i].offsetHeight` sau `120ms`, nhưng ảnh chụp `e2e_03_checkout.png` cho thấy viền xanh kéo dài qua 2 thẻ.
   - *Cần xác minh*: Đọc computed styles (`--h`, `--y`, `height`, `offsetHeight`, `box-sizing`) trực tiếp trong Chrome DevTools tại `/checkout`.
2. **`REM-05` (`TASK-05`) — Nguồn gốc 4 ảnh `naturalWidth === 0` trên Microsoft Edge tại PDP**:
   - *Đã biết*: Edge `1366x768` báo 4 ảnh `naturalWidth === 0` tại `networkidle` trên `/products/macbook-pro-14-m4`, trong khi Chrome `1440x900` báo 0.
   - *Cần xác minh*: Chạy Playwright trên Edge in `src`, `loading`, HTTP status trước và sau khi cuộn toàn trang để phân biệt ảnh lazy-load chưa tải với ảnh lỗi thật.
3. **`REM-12` (`TASK-14`) — Tệp JS nguồn gây `Permissions policy violation: unload` trên `/admin/*`**:
   - *Đã biết*: Grep `assets/js/` tự viết không thấy `unload`; lỗi xuất hiện 2 lần mỗi khi mở `/admin/dashboard` và `/admin/orders` trên Chrome sạch.
   - *Cần xác minh*: Ghi `consoleMessage.location()` từ Playwright để xác định chính xác thư viện/dòng mã gọi `unload` (nghi ngờ `sockjs-client` hoặc Bootstrap).
4. **`REM-13` (`TASK-15`) — Truy vấn SQL gây chậm (`3.5s–4.5s`) trên 3 trang Admin và đo lại LCP production (`BUG-024`)**:
   - *Đã biết*: `/admin/dashboard` (`4.47s`), `/admin/catalog` (`3.72s`), `/admin/orders` (`3.52s`) chậm gấp 2–4 lần trang storefront.
   - *Cần xác minh*: Bật đo thời gian từng query / Hibernate statistics trên local trước khi tối ưu để sửa đúng điểm nghẽn, và đo lại Lighthouse trên staging/production ở `M6`.

---

## 3. Kiểm tra chéo số liệu toàn bộ tài liệu

- **Tổng số BUG đang mở**: `20` (`REM-01` đến `REM-20`)
  - Critical: `0` | High: `6` | Medium: `10` | Low: `4`
  - P0: `2` | P1: `5` | P2: `9` | P3: `4`
- **Số BUG có phương án khắc phục**: `20 / 20`
- **Số BUG cần bước điều tra xác minh runtime ở M0**: `4` (`REM-01`, `REM-05`, `REM-12`, `REM-13`)
- **Tổng số Epic**: `6` (`EPIC-01` đến `EPIC-06`)
- **Tổng số Milestone**: `7` (`M0` đến `M6`)
- **Tổng số Task**: `18` (`TASK-01` đến `TASK-18`)
- **Số Task có thể thực hiện song song** (ở các nhóm file độc lập): `10` (`TASK-01`, `TASK-03`, `TASK-04`, `TASK-06`, `TASK-07`, `TASK-09`, `TASK-11`, `TASK-14`, `TASK-15`, `TASK-16`, cộng `TASK-18` ở M4 — tổng `11` task độc lập về file nếu tính cả M4, `10` trong M1–M3).
- **Trạng thái bộ tài liệu**: Đủ 13/13 tệp tại `E:\TechCommerce\remediation-plan\`, nhất quán về mã lỗi, mã task và thứ tự phụ thuộc.
