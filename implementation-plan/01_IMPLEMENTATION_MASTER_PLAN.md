# Kế hoạch tổng thể khắc phục Audit TechCommerce (Master Implementation Plan)

## 1. Mục tiêu và phạm vi

Kế hoạch này định nghĩa toàn bộ lộ trình kỹ thuật, thứ tự ưu tiên, phân rã tác vụ, phụ thuộc, tiêu chí nghiệm thu, ước lượng nỗ lực và phương án quay lui để khắc phục các lỗi phát hiện trong đợt Full Website Audit của **TechCommerce**.

- **Trạng thái hiện tại của tài liệu này**: `PLANNING ONLY` (không sửa mã nguồn, không chạy migration, không thay đổi cấu hình hay dữ liệu production).
- **Đối tượng sử dụng**: AI Coding Agent, Backend/Frontend Developer và QA Engineer.
- **Điểm chất lượng nền (Baseline)**: `78.70 / 100` (`Needs Improvement`), với `51 / 52` test case đã chạy trực tiếp (`37` PASS, `14` FAIL, `1` NOT TESTED — NVDA/VoiceOver audio).

## 2. Kết quả đối chiếu tài liệu Audit & Bằng chứng (Phase 1 Reconciliation)

Đã đọc và đối chiếu đủ 5 tài liệu tại `E:\TechCommerce\audit-report\` (`FULL_WEBSITE_AUDIT_REPORT.md`, `TEST_CASES.csv`, `BUG_REPORT.md`, `UX_UI_RECOMMENDATIONS.md`, `TEST_EXECUTION_SUMMARY.md`) và toàn bộ ảnh thực tế trong `E:\TechCommerce\audit-report\screenshots\`.

### Sai lệch phạm vi cần lưu ý
- Đề bài nhắc tới mốc **22 lỗi / 28 ảnh**, tương ứng giai đoạn kiểm thử production ban đầu (`BUG-001`–`BUG-022`, `01_homepage_desktop.png`–`26_error_404_page.png` kèm `10b`, `24b`).
- Thực tế thư mục `audit-report/` đã được bổ sung đợt kiểm thử Staging + Lighthouse + `Set-Cookie`, nâng tổng số lên **27 lỗi (`BUG-001`–`BUG-027`)** và **40 ảnh bằng chứng** (`01_homepage_desktop.png`–`36_staging_admin_orders.png`, gồm `10b`, `24b`, `31b`, `35b`).
- Kế hoạch này bao phủ toàn bộ **27 lỗi** để không bỏ sót bất kỳ lỗi S2 bảo mật (`BUG-023`) hay hiệu năng (`BUG-024`) nào.

### Kết quả kiểm tra tính nhất quán giữa các tài liệu
- **Bug trùng lặp**: `0` lỗi trùng lặp trong `BUG_REPORT.md`.
- **Bug chưa có test case riêng trong `TEST_CASES.csv`**: `BUG-007` (FAB che nội dung), `BUG-011` (10 voucher trên giỏ trống), `BUG-017` (odometer chớp trắng / chuỗi `0123456789`), `BUG-018` (`Khách Hàng Mẫu` trên prod), `BUG-019` (dropdown chi nhánh dính chữ), `BUG-020` (autocomplete sai icon), `BUG-021` (ô xác nhận mật khẩu thiếu nút hiện), `BUG-022` (`content-language: en-US` & thiếu `sitemap.xml`), `BUG-025` (`label-content-name-mismatch`), `BUG-026` (`/admin` sai layout), `BUG-027` (`/admin/users` gãy dòng & `/staff` 404). Kế hoạch kiểm thử (`05_TEST_AND_ACCEPTANCE_PLAN.md`) đã bổ sung test case xác nhận (`TC-R01`–`TC-R11`) cho toàn bộ các lỗi này.
- **Test case FAIL chưa có bug**: `TC-009` (thiếu phân trang `/products`) và `TC-017` (PDP thiếu bộ chọn số lượng và sản phẩm liên quan) là 2 trường hợp FAIL về tính năng/UX đã nêu trong báo cáo nhưng chưa đánh mã `BUG-xxx` riêng; kế hoạch gán thành `TASK-015` và `TASK-016` để không bị bỏ sót.
- **Nguyên nhân kỹ thuật đã xác minh lại trên source code**:
  - `BUG-004` thực tế nghiêm trọng hơn mô tả ban đầu: `health.jsp:168-170` mặc định gán `regionKey = "NORTH"` cho mọi chi nhánh trừ `DN` và `HCM`, nên không chỉ `HUE-01` mà cả `NT-01`, `BD-01` và `CT-01` đều rơi vào tab `Miền Bắc`.
  - `BUG-003`: `SecurityConfig.java:47` đã có `img-src 'self' data: https:`, khác với header production lúc audit (`img-src 'self'`), cho thấy image container production đang chạy build cũ hơn nhánh local hoặc cần đồng bộ lại bản deploy.

## 3. Xác minh kiến trúc hệ thống (Phase 2 Read-Only Verification)

| Thành phần | Tài liệu trước đó | Xác minh thực tế từ source code | Ghi chú |
|---|---|---|---|
| Framework & Packaging | Spring Boot 3.3.5 | `pom.xml:10,17` — Spring Boot `3.3.5`, packaging `war` | Khớp |
| Java Bytecode & Runtime | Java 17 / OpenJDK 21 | `pom.xml:22` (`java.version=17`), `start-dev.bat:2` (`jdk-21.0.13`) | Khớp |
| View Layer | JSP/JSTL + SiteMesh | Tomcat Embed Jasper + Jakarta JSTL + SiteMesh `3.2.2` (`SiteMeshConfig.java`) | Khớp |
| Frontend Assets | Tailwind + Bootstrap + Lucian | `tailwind.min.css`, `bootstrap@5.3.3` (CDN), `main.css`, `lucian-components.css/js` | Khớp |
| Database | PostgreSQL 16 + Supabase Prod | `docker-compose.yml` (`postgres:16-alpine`), Flyway 10 migrations, `application-prod.yml` (`DB_URL`) | Khớp |
| Test DB & Suite | H2 PostgreSQL mode | `33` file test trong `src/test/java` (Unit, Integration, Concurrency, RBAC, Regression) | Khớp |
| Auth & Session | JWT HttpOnly + OAuth2 + OTP | `SecurityConfig.java`, `JwtAuthenticationFilter`, `SessionCreationPolicy.IF_REQUIRED` | `JSESSIONID` prod thiếu `Secure`/`SameSite` |
| Edge & Deploy | Nginx 1.27 + Cloudflare Tunnel | `docker-compose.prod.yml` (`nginx:1.27-alpine`, `cloudflared`), `docker/nginx/default.conf` | Có rate-limit `/auth/*`, `/checkout` |

## 4. Chiến lược triển khai theo 6 giai đoạn (Phase 0 – Phase 5)

Các giai đoạn được sắp xếp theo nguyên tắc: bảo vệ bảo mật & dữ liệu hiển thị sai trước, ổn định điều hướng cốt lõi, tối ưu trải nghiệm mua hàng & WCAG, rồi mới tối ưu tài nguyên hiệu năng và chạy hồi quy toàn phần.

1. **PHASE 0 – Preparation & Baseline**: Tạo branch `fix/audit-remediation`, chạy baseline `mvnw test` trên 33 bộ test hiện có, sao lưu trạng thái DB/image production, xác nhận môi trường staging Docker (`postgres:16-alpine` + `mailpit`).
2. **PHASE 1 – Critical & High Priority Fixes (P0 & P1)**: Xử lý ngay `BUG-001` (đồng bộ biến thể PDP), `BUG-002` (mất menu 1024px), `BUG-023` (`JSESSIONID` `Secure`/`SameSite`), `BUG-003` (CSP xung đột Cloudflare Insights), `BUG-004` (phân loại miền chi nhánh), `BUG-005` (tràn ngang 320px), `BUG-008` (ảnh dính watermark & hero ngoài domain).
3. **PHASE 2 – Functional & Reliability Improvements (P1/P2)**: Xử lý `BUG-006` (UX thêm giỏ sản phẩm đa biến thể), `BUG-012` (voucher rỗng), `BUG-013` & `BUG-027` (redirect `/account`, `/staff`), `BUG-026` (SiteMesh `/admin`), `BUG-018` (dọn dữ liệu seed production), `TC-009` (phân trang `/products`), `TC-017` (bộ chọn số lượng & sản phẩm liên quan PDP).
4. **PHASE 3 – UI/UX & Accessibility Improvements (P2/P3)**: Xử lý `BUG-007` (FAB che nội dung), `BUG-009` (Dark mode toggle desync), `BUG-010` (lệch chữ `<select>`), `BUG-011` (10 voucher giỏ trống), `BUG-014`/`015`/`016`/`017`/`025` (WCAG heading, `<nav>`, touch target `>=24px`, odometer a11y, `label-content-name-mismatch`), `BUG-019`/`020`/`021`/`027` (cosmetic UI).
5. **PHASE 4 – Performance & SEO Optimization (P1/P2)**: Xử lý `BUG-024` (LCP `3.5s`/`5.0s` → `<=2.5s`: ảnh WebP/AVIF, `width`/`height`, `fetchpriority="high"`, giảm số file font) và `BUG-022` (`content-language: vi-VN`, tạo `/sitemap.xml` & cập nhật `/robots.txt`).
6. **PHASE 5 – Regression Testing & Release Readiness**: Chạy toàn bộ 33 suite tự động + test mới, chạy lại E2E trên staging (Desktop/Tablet/Mobile, Checkout + VNPay, OTP, RBAC), đo lại Lighthouse CWV so với baseline và xác nhận quy trình rollback trước khi release.
