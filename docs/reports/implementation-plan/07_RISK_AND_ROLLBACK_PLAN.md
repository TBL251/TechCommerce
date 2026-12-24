# Quản trị rủi ro và kế hoạch quay lui (Risk & Rollback Plan)

## 1. Danh mục rủi ro kỹ thuật & vận hành lớn nhất

| Mã rủi ro | Mức độ | Mô tả rủi ro | Task liên quan | Biện pháp phòng ngừa |
|---|---|---|---|---|
| **RSK-01** | Cao | Sửa CSP trong `SecurityConfig.java` quá chặt làm chặn Bootstrap CDN, Google Fonts, SockJS/STOMP WebSocket hoặc inline script hiện có | `TASK-004` | Giữ `'unsafe-inline'` ở đợt vá nóng P1, chỉ mở thêm nguồn Cloudflare Insights (hoặc tắt auto-inject trên Cloudflare); chạy đủ test trình duyệt trên 6 trang chính + chat realtime trước khi merge |
| **RSK-02** | Cao | Bật `SameSite=Lax` + `Secure` trên `JSESSIONID` ảnh hưởng callback Google OAuth2 hoặc VNPay Return nếu chuyển hướng dùng POST chéo domain | `TASK-003` | Xác minh Google OAuth2 và VNPay Return đều dùng top-level GET redirect (tương thích `SameSite=Lax`); chỉ bật `secure: true` trong `application-prod.yml` (giữ `false` trên `localhost` HTTP dev) |
| **RSK-03** | Trung bình | Đồng bộ biến thể PDP (`TASK-001`) nếu DB hiện chỉ lưu tồn kho theo `productId` thay vì `variantId` sẽ phát sinh yêu cầu đổi schema | `TASK-001` | Kiểm tra trước entity `Inventory` trong giai đoạn phân tích; nếu tồn kho ở mức `productId`, giữ nguyên schema không migration và hiển thị nhãn rõ `"Tồn kho dòng sản phẩm"` thay vì bịa số theo biến thể |
| **RSK-04** | Trung bình | Thêm phân trang `/products` (`TASK-012`) hoặc đổi hành vi `?chooseVariant=true` (`TASK-009`) làm vỡ test hồi quy hiện có (`QaV5RegressionTest`, `QaV6RegressionTest`) | `TASK-009`, `TASK-012` | Chạy `./mvnw.cmd test` ngay sau mỗi task; chỉ cập nhật assertion test khi hành vi mới đã được chủ sản phẩm duyệt |
| **RSK-05** | Trung bình | Tăng `Cache-Control` cho `/assets/` trong `docker/nginx/default.conf` (`TASK-018`) khiến trình duyệt người dùng giữ CSS/JS cũ sau khi phát hành | `TASK-018` | Bắt buộc tăng chuỗi phiên bản `?v=...` trên mọi thẻ `<link>` và `<script>` trong `web.jsp`, `admin.jsp`, `auth.jsp` mỗi lần sửa file tĩnh |
| **RSK-06** | Trung bình | Xóa dữ liệu đánh giá `"Khách Hàng Mẫu"` (`BUG-018`) trực tiếp trên Supabase PostgreSQL production có nguy cơ xóa nhầm dữ liệu thật | `TASK-017` | Không chạy lệnh xóa tự động trong migration; chuẩn bị câu lệnh `SELECT` kiểm tra trước, sao lưu bảng `reviews`, và chỉ thực thi `DELETE` theo đúng ID khi có phê duyệt của chủ hệ thống |
| **RSK-07** | Thấp | Xung đột merge khi nhiều agent/dev sửa chung `web.jsp`, `lucian-components.css`, `StorefrontUiController.java` | Lane B & C | Tuân thủ chặt bảng Conflict Matrix trong `04_DEPENDENCY_GRAPH.md`; merge tuần tự từng PR nhỏ theo đúng thứ tự phụ thuộc |

## 2. Kế hoạch quay lui (Rollback Plan)

### 2.1 Quay lui cấp độ mã nguồn (Trong giai đoạn phát triển / Staging)
- Mỗi task (`TASK-001`..`TASK-019`) triển khai trên 1 commit hoặc PR độc lập, gọn theo từng nhóm lỗi.
- Khi phát hiện regression ở staging: thực hiện `git revert <commit-sha>` cho riêng task gây lỗi và chạy lại `mvnw test`.

### 2.2 Quay lui cấp độ Production (Docker Compose + Nginx + Cloudflare Tunnel)
Hệ thống production chạy bằng `docker-compose.prod.yml` với image `ghcr.io/tbl251/techcommerce:<tag>` và Nginx `docker/nginx/default.conf`:

1. **Trước khi deploy bản mới**:
   - Ghi lại digest/tag image đang chạy ổn định (`docker inspect --format='{{index .RepoDigests 0}}' techcommerce-prod-app`).
   - Sao lưu file `docker/nginx/default.conf` nếu có thay đổi cấu hình Nginx ở `TASK-018`.
   - Do toàn bộ kế hoạch **không có Flyway DB migration phá vỡ cấu trúc**, việc quay lui ứng dụng không cần rollback schema cơ sở dữ liệu.
2. **Khi xảy ra sự cố trên Production** (HTTP 5xx tăng đột biến, lỗi đăng nhập/checkout, lỗi CSP chặn tính năng):
   - Bước 1: Trỏ `APP_IMAGE` về tag/digest image ổn định trước đó.
   - Bước 2: Chạy `docker compose -f docker-compose.prod.yml up -d app` (và khôi phục `default.conf` + reload Nginx nếu `TASK-018` đã triển khai).
   - Bước 3: Xác minh `healthcheck` (`http://127.0.0.1:18081/health-jsp` healthy) và kiểm tra nhanh `/`, `/products`, `/cart`, `/auth/login` trong vòng `< 5 phút`.
3. **Ngưỡng kích hoạt Rollback tự động/khẩn cấp**:
   - Container `techcommerce-prod-app` không đạt trạng thái `healthy` sau 60 giây.
   - Luồng đăng nhập, thêm giỏ hàng, tạo đơn hàng hoặc redirect VNPay trả về HTTP 500/403 bất thường.
   - Lỗi Console JS nghiêm trọng chặn thao tác mua hàng trên trang chủ hoặc PDP.
