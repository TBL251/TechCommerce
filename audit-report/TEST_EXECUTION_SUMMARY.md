# Tóm tắt thực thi kiểm thử (Test Execution Summary)

- **Hệ thống**: TechCommerce (`https://techcommerce.store` + Staging cục bộ cô lập `http://localhost:8088` kèm PostgreSQL 16 & Mailpit `localhost:8025`)
- **Ngày thực thi**: `23/12/2026`
- **Phương pháp**: Kiểm thử trải nghiệm người dùng thật trực tiếp trên trình duyệt Chromium đủ 9 kích thước màn hình, kết hợp kiểm thử luồng ghi dữ liệu (Checkout COD/VNPay Sandbox, OTP Mailpit, `/admin`, `STAFF` RBAC) trên staging cục bộ, đo Core Web Vitals bằng Lighthouse CLI và kiểm tra header `Set-Cookie` thực tế.

## 1. Thống kê kết quả Test Case

| Trạng thái | Số lượng | Tỷ lệ |
|---|---:|---:|
| PASS | 37 | 71.2% |
| FAIL | 14 | 26.9% |
| BLOCKED | 0 | 0.0% |
| NOT TESTED | 1 | 1.9% |
| **Tổng cộng** | **52** | **100%** |

## 2. Thống kê Bug theo mức độ nghiêm trọng

| Severity | Số lượng | Mã lỗi |
|---|---:|---|
| S0 – Blocker | 0 | — |
| S1 – Critical | 2 | `BUG-001`, `BUG-002` |
| S2 – Major | 8 | `BUG-003` .. `BUG-008`, `BUG-023` (`JSESSIONID` thiếu `Secure`/`SameSite`), `BUG-024` (LCP `3.5s`/`5.0s`) |
| S3 – Minor | 12 | `BUG-009` .. `BUG-018`, `BUG-025` (`label-content-name-mismatch`), `BUG-026` (`/admin` sai layout) |
| S4 – Cosmetic | 5 | `BUG-019` .. `BUG-022`, `BUG-027` (`/admin/users` gãy dòng & `/staff` 404) |
| **Tổng cộng** | **27** | |

## 3. Điểm chất lượng tổng thể

| Nhóm | Điểm | Trọng số | Quy đổi |
|---|---:|---:|---:|
| UI Design | 78 | 15% | 11.70 |
| UX & Usability | 78 | 20% | 15.60 |
| Functionality | 84 | 25% | 21.00 |
| Responsive | 72 | 10% | 7.20 |
| Accessibility | 80 | 10% | 8.00 |
| Performance | 74 | 10% | 7.40 |
| Security & Reliability | 78 | 10% | 7.80 |
| **Tổng điểm** | | **100%** | **78.70 / 100 (Needs Improvement)** |

## 4. Phạm vi duy nhất chưa kiểm thử

- Kiểm thử nghe thực tế bằng phần mềm đọc màn hình hệ điều hành NVDA / VoiceOver (`TC-046`), do giới hạn môi trường tự động không có đầu ra âm thanh của screen reader (các tiêu chí Accessibility Tree, bàn phím, contrast và Lighthouse Accessibility `100` đã được kiểm tra trực tiếp).

## 5. Danh mục sản phẩm bàn giao

1. [FULL_WEBSITE_AUDIT_REPORT.md](FULL_WEBSITE_AUDIT_REPORT.md) — Báo cáo kiểm thử toàn diện 12 mục (đã cập nhật Staging, Lighthouse CWV và `Set-Cookie`)
2. [TEST_CASES.csv](TEST_CASES.csv) — Bảng 52 test case (51/52 đã kiểm thử trực tiếp)
3. [BUG_REPORT.md](BUG_REPORT.md) — Danh sách 27 lỗi kèm bằng chứng và hướng xử lý
4. [UX_UI_RECOMMENDATIONS.md](UX_UI_RECOMMENDATIONS.md) — Lộ trình đề xuất cải thiện theo mức độ ưu tiên
5. `screenshots/` — Thư mục chứa `40` ảnh chụp màn hình bằng chứng (`01_homepage_desktop.png` đến `36_staging_admin_orders.png`)
6. [TEST_EXECUTION_SUMMARY.md](TEST_EXECUTION_SUMMARY.md) — Tóm tắt thực thi kiểm thử này
