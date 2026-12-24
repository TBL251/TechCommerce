# 01 – Kế hoạch tổng thể khắc phục lỗi TechCommerce (Remediation Master Plan)

- **Dự án**: TechCommerce (`E:\TechCommerce`)
- **Commit đối chiếu**: `3bb733d` (`Spring Boot 3.3.5` + `JSP/JSTL 3.0` + `SiteMesh 3.2.2` + `PostgreSQL` + `35` bộ test tự động)
- **Chế độ thực thi**: `PLANNING ONLY` (không chỉnh sửa mã nguồn, cấu hình, cơ sở dữ liệu, dependencies hay Git)
- **Ngày lập kế hoạch**: 24/12/2026
- **Phân vai**:
  - **Antigravity**: Phân tích, lập kế hoạch, rà soát kiến trúc và kiểm thử QA độc lập.
  - **Claude Code**: Triển khai sửa lỗi theo từng Milestone và từng Task trong bộ tài liệu này.

---

## 1. Kết quả đối chiếu toàn bộ báo cáo QA hiện có

Kế hoạch này tổng hợp và đối chiếu đầy đủ 4 nguồn tài liệu kiểm thử của dự án để tránh bỏ sót lỗi còn tồn đọng và tránh sửa lại các lỗi đã được vá ở các commit gần nhất:

| Nguồn báo cáo | Phạm vi gốc | Đã vá trên `3bb733d` | Còn mở / Cần theo dõi |
|---|---|---|---|
| `docs/qa/FULL-WEBSITE-QA-REPORT-V5-2026-12-22.md` | 35 lỗi (`V5-01`..`V5-35`) | 34 lỗi (nhánh `fix/qa-v5`) | 1 lỗi vá một phần (`V5-14` khóa tài khoản theo email) + rủi ro vận hành `.env` |
| `audit-report/BUG_REPORT.md` (23/12/2026) & `implementation-plan/` | 27 lỗi (`BUG-001`..`BUG-027`) + 2 hạng mục (`TC-009`, `TC-017`) | 20 lỗi đã vá (`BUG-001` phần H1/spec, `BUG-002`, `BUG-004`, `BUG-013`, `BUG-022`, `BUG-023`, `BUG-026`, `BUG-027`, phân trang, bộ chọn số lượng...) | 7 lỗi còn mở hoặc vá chưa triệt để (`BUG-003`, `BUG-007`, `BUG-008`, `BUG-011`, `BUG-016`, `BUG-018`, `BUG-024`) |
| Kiểm thử trình duyệt trực tiếp ngày 24/12/2026 (`http://localhost:8080`, Chrome + Edge) | 15 lỗi thực tế (`QA24-01`..`QA24-15`) | 0 (mới xác minh trực tiếp trên `3bb733d`) | 15 lỗi đang mở (trong đó có hồi quy giao diện mới từ các đợt nâng cấp UI gần nhất) |

### Phát hiện mâu thuẫn giữa tài liệu cũ và mã nguồn hiện tại (`3bb733d`)
1. `implementation-plan/01_IMPLEMENTATION_MASTER_PLAN.md` xếp `BUG-002` (mất menu 1024px), `BUG-004` (sai miền `HUE-01`), `BUG-023` (`JSESSIONID` thiếu `Secure`/`SameSite`), `BUG-026` (`/admin` sai layout) và `BUG-022` (thiếu `/sitemap.xml`) vào danh sách cần sửa. Khi đối chiếu trực tiếp mã nguồn tại `3bb733d`, toàn bộ 5 lỗi này **đã được sửa trong code** (`web.jsp:60`, `health.jsp:254`, `application-prod.yml`, `SiteMeshConfig.java`, `SeoController.java`).
2. Ngược lại, các đợt bổ sung UI gần đây (`f2caa3b`, `a3760d2`, `749810e`) đã làm phát sinh các lỗi mới chưa có trong `implementation-plan/` cũ: khung viền radio `.u443-ring` cắt ngang chữ trên `/checkout`, tràn ngang `.tc-cat-strip` (`572px/390px`) trên `/products`, chữ thương hiệu `TechCommerce.` biến mất trên mọi kích thước màn hình do lớp `min-[360px]:inline` không có trong `tailwind.min.css`, `#tc-pdp-sticky-bar` vi phạm `aria-hidden-focus`, và biến thể PDP không được chọn sẵn dù đã hiển thị giá và SKU.
3. Không chỉnh sửa `E:\TechCommerce\implementation-plan\` cũ; toàn bộ kế hoạch hợp nhất và cập nhật theo trạng thái thực tế `3bb733d` được đặt tại `E:\TechCommerce\remediation-plan\`.

---

## 2. Tổng quan danh mục 20 lỗi đang mở (`REM-01` – `REM-20`)

| Mức độ (Severity) | Số lượng | Danh sách mã lỗi |
|---|---:|---|
| Critical | 0 | — *(2 lỗi Critical từ V5 và 2 lỗi S1 từ Audit 23/12 đã được vá trong code; riêng đồng bộ tồn kho biến thể trên PDP cần xác minh thêm)* |
| High | 6 | `REM-01`, `REM-02`, `REM-03`, `REM-04`, `REM-05`, `REM-06` |
| Medium | 10 | `REM-07`, `REM-08`, `REM-09`, `REM-10`, `REM-11`, `REM-12`, `REM-13`, `REM-14`, `REM-15`, `REM-16` |
| Low | 4 | `REM-17`, `REM-18`, `REM-19`, `REM-20` |
| **Tổng cộng** | **20** | **20/20 có phương án khắc phục; 3 lỗi cần bước điều tra ngắn trước khi sửa (`REM-01`, `REM-05`, `REM-12`)** |

---

## 3. Cấu trúc Epic, Milestone và Task

- **Tổng số Epic**: 6 (`EPIC-01` đến `EPIC-06`)
- **Tổng số Milestone**: 7 (`M0` đến `M6`)
- **Tổng số Task**: 18 (`TASK-01` đến `TASK-18`)
- **Task có thể chạy song song**: 10 task (thuộc các nhóm file độc lập, đã kiểm tra không trùng file chỉnh sửa)

| Epic | Tên Epic | Bug liên quan | Số Task |
|---|---|---|---|
| `EPIC-01` | Bảo mật phiên đăng nhập & CSP | `REM-06`, `REM-14` | 2 |
| `EPIC-02` | Sửa lỗi luồng mua hàng & giao diện chuyển đổi (Checkout, PDP) | `REM-01`, `REM-04`, `REM-05` | 3 |
| `EPIC-03` | Sửa lỗi Responsive Mobile/XS & FAB chồng lấn | `REM-02`, `REM-03`, `REM-08`, `REM-16` | 4 |
| `EPIC-04` | Tuân thủ Accessibility WCAG 2.2 AA | `REM-07`, `REM-09`, `REM-10`, `REM-11` | 4 |
| `EPIC-05` | Ổn định Console, hiệu năng Admin & hình ảnh thương hiệu | `REM-12`, `REM-13`, `REM-15` | 3 |
| `EPIC-06` | Hoàn thiện UX, dữ liệu hiển thị & vệ sinh môi trường | `REM-17`, `REM-18`, `REM-19`, `REM-20` | 2 |

---

## 4. Danh mục bộ tài liệu Remediation Plan (`E:\TechCommerce\remediation-plan\`)

1. `01_REMEDIATION_MASTER_PLAN.md` — Tổng quan kế hoạch và đối chiếu báo cáo QA.
2. `02_ROOT_CAUSE_ANALYSIS.md` — Phân tích nguyên nhân gốc có bằng chứng cho từng lỗi `REM-01`..`REM-20`.
3. `03_BUG_REMEDIATION_MATRIX.md` — Bảng ánh xạ `BUG -> Root Cause -> Solution -> Files -> Tests -> AC`.
4. `04_IMPACT_AND_DEPENDENCY_ANALYSIS.md` — Phân tích phạm vi ảnh hưởng và sơ đồ phụ thuộc.
5. `05_REMEDIATION_PRIORITY.md` — Phân loại ưu tiên `P0–P3` theo đa tiêu chí.
6. `06_DETAILED_TASK_BREAKDOWN.md` — Chi tiết 6 Epic và 18 Task cho Claude Code.
7. `07_TEST_AND_REGRESSION_STRATEGY.md` — Chiến lược kiểm thử 10 tầng và test case cho từng lỗi.
8. `08_EXECUTION_ROADMAP.md` — Lộ trình thực thi theo 7 Milestone (`M0`–`M6`).
9. `09_RISK_REGISTER.md` — Sổ quản lý rủi ro, phương án phòng ngừa và ứng phó.
10. `10_CLAUDE_CODE_HANDOFF.md` — Hướng dẫn bàn giao chuẩn hóa và kỷ luật triển khai cho Claude Code.
11. `11_ACCEPTANCE_CRITERIA.md` — Tiêu chí nghiệm thu theo từng Bug và toàn hệ thống.
12. `12_RELEASE_READINESS_PLAN.md` — Điều kiện Go/No-Go trước khi phát hành.
13. `13_PLAN_VALIDATION_REPORT.md` — Báo cáo tự kiểm tra tính đầy đủ, nhất quán và các mục cần điều tra thêm.
