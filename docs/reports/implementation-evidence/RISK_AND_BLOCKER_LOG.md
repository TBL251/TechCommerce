# Risk & Blocker Log

## 1. Trạng thái kiểm soát rủi ro trọng yếu

| Risk ID | Mô tả rủi ro | Biện pháp đã áp dụng | Kết quả |
|---|---|---|---|
| **RSK-01** | Bỏ `'unsafe-inline'` đột ngột làm hỏng JS | Kiểm kê 29 `on*=` handlers + 12 inline `<script>`; triển khai `Content-Security-Policy-Report-Only` trước tại `SecurityConfig.java`, chưa bỏ `'unsafe-inline'` ở header enforce. | **Kiểm soát hoàn toàn** (0 nút bị hỏng) |
| **RSK-03** | Tối ưu Admin làm sai KPI/CSV hoặc lộ dữ liệu `STAFF` | Giữ nguyên truy vấn và bộ lọc `storeId` của `STAFF`; xác minh `/admin/dashboard/export.csv` HTTP 200 và toàn bộ test Admin PASS. | **Kiểm soát hoàn toàn** |
| **RSK-05** | Chạm nhầm DB Supabase Production | Cô lập bằng worktree `E:\TechCommerce-remediation` (không có `.env`), chạy PostgreSQL Docker `localhost:5432/techcommerce` và Mailpit `1025`/`8025` trên cổng app `8089`; thêm cảnh báo `supabase.co` trong `DemoDataSeeder`. | **Kiểm soát hoàn toàn** |
| **RSK-06** | Xung đột CSS giữa 5 viewport và Light/Dark | Kiểm thử 25 tổ hợp viewport × route trên Chrome thật sau khi sửa CSS (`OVERFLOWS: 0`). | **Kiểm soát hoàn toàn** |

## 2. Điểm chặn / Hạng mục cần xử lý tiếp ngoài phạm vi code

| Mã | Hạng mục | Trạng thái | Nguyên nhân & Hành động đề xuất |
|---|---|---|---|
| **BLK-01** | `REM-15` (`TASK-16`): Ảnh `dell-u2723qe-front.jpg` có watermark `"SWIFT WARE"` | **BLOCKED** | Tệp dự phòng `dell-u2723qe-arm.jpg` có chữ `"2025 Desk Setup"`. Cần chủ dự án cung cấp ảnh sản phẩm Dell U2723QE sạch bản quyền để thay thế. |
| **FOLLOW-UP-01** | `REM-14` (`TASK-02`): Chuyển 29 `on*=` handlers & 12 inline `<script>` sang JS tĩnh / CSP Nonce | **PARTIALLY FIXED (Stage 1)** | Sau khi thu thập dữ liệu từ `Content-Security-Policy-Report-Only` trên staging, thực hiện đợt tách inline handlers và bật enforce bỏ `'unsafe-inline'`. |
| **FOLLOW-UP-02** | `REM-13` (`TASK-15`): Phân trang `/admin/catalog` (`95.8 KB` HTML) & đo lại Lighthouse CWV production | **PARTIALLY FIXED** | Đo lại Lighthouse trên production sau khi triển khai bản build mới. |
