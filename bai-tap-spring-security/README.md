# Bài tập Spring Boot 4.1.1 + Spring Security 7 + MapStruct + Thymeleaf

Thư mục này chứa 3 bài ví dụ theo tài liệu hướng dẫn:

1. **`vidu1-springboot1-8`** (Ví dụ 1 - `springboot1-8`):
   - Đăng nhập bằng **Email** với Spring Security 7 + Spring Boot 4.1.1 + MapStruct 1.6.3.
   - Thymeleaf layout **không dùng** Dialect.
   - Database mặc định: `webst4` (SQL Server).

2. **`vidu2-springboot1-9`** (Ví dụ 2 - `springboot1-9`):
   - Custom Login đăng nhập bằng **Username hoặc Email**.
   - Hiển thị `fullName`, `images` (avatar), `username`, `email`, `role` trên `header.html` thông qua `CustomUserDetails`.
   - Thymeleaf **có dùng** `thymeleaf-layout-dialect`.
   - Database mặc định: `webst9` (SQL Server).

3. **`vidu3-shop-springboot-4-1-1`** (Ví dụ 3 - `shop-springboot-4-1-1`):
   - Đăng ký tài khoản + xác nhận **OTP qua Email** + Resend OTP.
   - Đăng nhập lưu Session (`maximumSessions(1)`), Quên mật khẩu & Đặt lại mật khẩu qua OTP Email.
   - CRUD **User** (phân quyền `ROLE_ADMIN`, tìm kiếm, phân trang, đếm tổng user và số product của từng user).
   - CRUD **Product** (tìm kiếm, phân trang, upload/xóa ảnh lên **Cloudinary**, gắn product với user).
   - MapStruct DTO <-> Entity, Thymeleaf, SQL Server (`webst3`).

## Cách chạy

1. Tạo các database tương ứng trên SQL Server (`webst4`, `webst9`, `webst3`).
2. Sao chép `.env.example` thành `.env` trong từng project và điền thông tin SQL Server / Gmail SMTP / Cloudinary.
3. Chạy project bằng Maven Wrapper từ thư mục gốc hoặc trong từng project:
   ```bash
   ./mvnw -f bai-tap-spring-security/vidu1-springboot1-8/pom.xml spring-boot:run
   ./mvnw -f bai-tap-spring-security/vidu2-springboot1-9/pom.xml spring-boot:run
   ./mvnw -f bai-tap-spring-security/vidu3-shop-springboot-4-1-1/pom.xml spring-boot:run
   ```
