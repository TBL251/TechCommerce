# Lộ trình triển khai khắc phục từ P0 đến P3 (Implementation Roadmap)

## 1. Tổng quan tiến độ theo 4 Đợt phát hành (Waves)

```mermaid
flowchart LR
    W0["Wave 0 (Ngày 1 sáng)<br/>Baseline & Backup<br/>TASK-000"]
    W1["Wave 1 — Hotfix P0 & P1<br/>(Ngày 1 – Ngày 3)<br/>TASK-001..008"]
    W2["Wave 2 — Functional & UX/A11y P2<br/>(Ngày 4 – Ngày 6)<br/>TASK-009..016"]
    W3["Wave 3 — Performance, SEO & Polish P1/P3<br/>(Ngày 7 – Ngày 8)<br/>TASK-017..019"]
    W4["Wave 4 — Full Regression & Go-Live<br/>(Ngày 9)<br/>TASK-020"]

    W0 --> W1 --> W2 --> W3 --> W4
```

## 2. Chi tiết từng Wave

### Wave 0 – Chuẩn bị & Khóa nền (Ngày 1 — 0.5 ngày)
- **Task**: `TASK-000`
- **Mục tiêu**: Tạo nhánh `fix/audit-remediation`, xác nhận 33 suite test hiện tại PASS 100%, lưu lại digest image production đang chạy để rollback.

### Wave 1 – Bản vá nóng P0 & P1 (Ngày 1 – Ngày 3 — 2 đến 2.5 ngày)
- **Ưu tiên P0**:
  - `TASK-001` (`BUG-001` — Đồng bộ biến thể PDP)
  - `TASK-002` (`BUG-002` — Vá mất menu header `1024px`)
  - `TASK-003` (`BUG-023` — Bật `Secure` + `SameSite=Lax` cho `JSESSIONID`)
- **Ưu tiên P1**:
  - `TASK-004` (`BUG-003` — Chấm dứt lỗi CSP chặn Cloudflare Insights)
  - `TASK-005` (`BUG-004` — Sửa phân loại 8 chi nhánh theo 3 miền Bắc/Trung/Nam)
  - `TASK-006` (`BUG-005` — Hết tràn ngang `320px` & cắt nút hamburger)
  - `TASK-007` (`BUG-008` — Thay ảnh dính watermark & tự host ảnh hero)
  - `TASK-008` (`BUG-007` — FAB không che CTA/giá/footer & không lệch icon)
- **Cột mốc**: Có thể phát hành nhanh **Release v1 (Hotfix)** lên production ngay sau Wave 1 để đóng toàn bộ lỗi S1 và các lỗi bảo mật/uy tín nghiêm trọng nhất.

### Wave 2 – Chức năng, Trải nghiệm mua hàng & WCAG 2.2 AA (Ngày 4 – Ngày 6 — 2.5 đến 3 ngày)
- **Chức năng & Độ tin cậy (P2)**:
  - `TASK-009` (`BUG-006` — UX chọn phiên bản sản phẩm đa biến thể trên `/products`)
  - `TASK-010` (`BUG-012` — Phản hồi khi bấm áp mã giảm giá rỗng)
  - `TASK-011` (`BUG-026`, `BUG-013`, `BUG-027` — SiteMesh `/admin` & redirect `/account`, `/staff`)
  - `TASK-012` (`TC-009` — Phân trang `/products`)
  - `TASK-013` (`TC-017` — Bộ chọn số lượng & sản phẩm liên quan trên PDP)
- **UI/UX & Accessibility (P2)**:
  - `TASK-014` (`BUG-009` — Đồng bộ nút gạt Dark Mode khi chuyển trang)
  - `TASK-015` (`BUG-010`, `BUG-011` — Căn lề `<select>` & thu gọn 10 mã giảm giá khi giỏ trống)
  - `TASK-016` (`BUG-014`, `BUG-015`, `BUG-016`, `BUG-017`, `BUG-025` — Trọn gói WCAG 2.2 AA)

### Wave 3 – Hiệu năng Core Web Vitals, SEO & Hoàn thiện P3 (Ngày 7 – Ngày 8 — 1.5 đến 2 ngày)
- `TASK-018` (`BUG-024` — Tối ưu LCP `/` và `/products` xuống `<= 2.5 s`, nén WebP, preload hero, cắt giảm file font, cache Nginx)
- `TASK-019` (`BUG-022` — `content-language: vi-VN`, `/sitemap.xml`, cập nhật `/robots.txt`)
- `TASK-017` (`BUG-018`, `BUG-019`, `BUG-020`, `BUG-021`, `BUG-027` — Hoàn thiện chi tiết UI & dọn dữ liệu `"Khách Hàng Mẫu"` sau khi có phê duyệt)

### Wave 4 – Kiểm thử hồi quy toàn phần & Phát hành chính thức (Ngày 9 — 1 ngày)
- `TASK-020`: Chạy 100% test tự động + toàn bộ `63` kịch bản (`TC-001`–`TC-052` + `TC-R01`–`TC-R11`) trên staging, đo lại Lighthouse CWV, xác minh `Set-Cookie` & CSP, diễn tập rollback và phát hành **Release v2 (Full Remediation)**.
- **Mục tiêu chất lượng sau Wave 4**: Điểm tổng hợp tăng từ **`78.70 / 100`** lên **`>= 92 / 100` (Very Good)** với `0` lỗi S0/S1/S2 còn mở.
