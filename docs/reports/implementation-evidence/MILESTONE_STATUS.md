# Milestone Status Tracker (`M0` – `M6`)

| Milestone | Mục tiêu | Tasks | Trạng thái | Bằng chứng nghiệm thu |
|---|---|---|---|---|
| **M0** | Preparation, DB Isolation, Git Worktree & 4 Investigations | Baseline + Worktree + `REM-01/05/12/13` | **COMPLETE** | `01_M0_EXECUTION_REPORT.md` (`176/176` PASS, PostgreSQL local `5432`, Mailpit `8025`) |
| **M1** | P0 Bug Remediation | `TASK-03`, `TASK-06` | **COMPLETE** | `/checkout` viền `.u443-c.is-sel` chuẩn (`after_04_checkout.png`), `/products` 0px tràn ngang (`390x844`, `320x568`) |
| **M2** | P1 Bug Remediation | `TASK-01`, `TASK-04`, `TASK-05`, `TASK-07`, `TASK-09` | **COMPLETE** | `AuthControllerTest` 6/6 PASS (gồm test IP lockout mới), PDP pre-select `variantId=1`, Edge 0 ảnh lỗi, FAB gọn không che CTA, logo `TechCommerce.` hiển thị + 0 `link-name` |
| **M3** | P2 Bug Remediation | `TASK-08`, `TASK-10`, `TASK-11`, `TASK-12`, `TASK-13`, `TASK-14`, `TASK-15`, `TASK-16`, `TASK-02` | **COMPLETE (có 3 disposition rõ)** | 0 lỗi `axe-core` critical/serious toàn trang, 0 tràn ngang `320x568`, 0 lỗi Console `unload`, CSP Report-Only bật đúng RSK-01; `TASK-16` (`REM-15`) ghi nhận `BLOCKED` chờ ảnh gốc sạch watermark |
| **M4** | P3 Bug Remediation | `TASK-17`, `TASK-18` | **COMPLETE** | 0 badge trùng `Giảm X%`, khoảng giá ngược tự hoán đổi có thông báo, voucher `/cart` thu gọn `> 3`, trust strip mobile 2x2, cảnh báo `supabase.co` trong `DemoDataSeeder` |
| **M5** | Full Regression Testing | Maven + Playwright Chrome & Edge + `axe-core` + 5 Viewports | **COMPLETE** | Maven **177/177 PASS (35 suites)**; Chrome & Edge **0 lỗi `axe-core`**, **0 tràn ngang (25/25)**, **0 `unload` errors**, **E2E COD Checkout PASS** |
| **M6** | Final Release Readiness & Evidence | 11 báo cáo tại `implementation-evidence/` | **COMPLETE** | Đầy đủ 11 tệp báo cáo, `git diff` đã kiểm toán sạch phạm vi |
