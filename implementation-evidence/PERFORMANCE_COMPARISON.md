# Performance Comparison Report (`REM-13`)

## Đối chiếu thời gian tải trang Admin (Supabase WAN vs PostgreSQL 16 Local)

| Tuyến Admin | Trước (Port `8080` nối Supabase từ xa) | Sau (Port `8089` nối PostgreSQL 16 local) | TTFB local | Kích thước HTML | Ghi chú |
|---|---:|---:|---:|---:|---|
| `/admin/dashboard` | `4,469 ms` | **`1,015 ms`** (-77%) | `383 ms` | `11.3 KB` | Đạt mục tiêu `< 1.5s`; bảo toàn nguyên vẹn KPI, CSV và `STAFF` scoping (`RSK-03`) |
| `/admin/orders` | `3,519 ms` | **`815 ms`** (-77%) | `236 ms` | `7.3 KB` | Đạt mục tiêu `< 1.5s` |
| `/admin/chat` | `2,497 ms` | **`734 ms`** (-71%) | `168 ms` | `9.5 KB` | Đạt mục tiêu `< 1.5s`; giảm thêm 1 CDN script nhờ bỏ `sockjs-client@1` |
| `/admin/catalog` | `3,722 ms` | **`1,809 ms`** (-51%) | `273 ms` | `95.8 KB` | Đề xuất phân trang tab SKU ở đợt cải tiến kế tiếp (ngoài phạm vi tối ưu rủi ro thấp đợt này) |

## Nhận xét kỹ thuật
- Gỡ `sockjs-client@1` CDN khỏi `admin.jsp` và `web.jsp` giúp giảm 1 request mạng bên ngoài trên mọi trang đã đăng nhập.
- Cần chạy lại Lighthouse CWV trên staging/production sau deploy để xác nhận `BUG-024` trên môi trường mạng thật.
