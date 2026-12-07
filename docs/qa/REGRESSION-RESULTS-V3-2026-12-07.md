# Kết quả kiểm thử hồi quy V3 (2026-12-07)

## 1. Môi trường kiểm thử cô lập

- Máy chủ ứng dụng: Apache Tomcat 10.1.31 nhúng trên Spring Boot 3.3.5, cổng cô lập `127.0.0.1:8098`
- Cơ sở dữ liệu kiểm thử: H2 2.2.224 in-memory (`MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DEFAULT_NULL_ORDERING=HIGH`), chạy đủ 5 tệp Flyway migration `V1`..`V5` và dữ liệu mẫu 17 bảng
- Cô lập dữ liệu production: Cấu hình khởi chạy ghi đè trực tiếp `SPRING_DATASOURCE_URL` và `SPRING_FLYWAY_URL` sang H2 bộ nhớ trong, không mở bất kỳ kết nối nào tới Supabase PostgreSQL hay container `techcommerce-prod-*`
- Trình duyệt thực thi:
  - Google Chrome `158.0.8127.108` (Windows x64, CDP headless)
  - Microsoft Edge `158.0.4370.61` (Windows x64, CDP headless)
  - Mozilla Firefox: `BLOCKED: Browser not available` (chưa cài đặt trên máy trạm)
  - Apple Safari: `BLOCKED: Browser not available` (không hỗ trợ trực tiếp trên Windows)

## 2. Kết quả bộ kiểm thử tự động Maven JUnit 5 và độ ổn định

Lệnh thực thi cuối cùng: `.\mvnw.cmd verify` (sau `.\mvnw.cmd clean verify` và 3 lượt chạy lặp liên tiếp cho nhóm test mới và test đồng thời).

| Bộ kiểm thử (Test class) | Số test | Đạt | Lỗi | Bỏ qua | Ghi chú phạm vi |
|---|---:|---:|---:|---:|---|
| [V3BugfixRegressionTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/commerce/V3BugfixRegressionTest.java) | 13 | 13 | 0 | 0 | Kiểm chứng trực tiếp `BUG-QA-01`..`BUG-QA-15` (RED trước khi sửa: `13/13` fail; GREEN sau khi sửa: `13/13` pass) |
| [CommerceConcurrencyTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/commerce/CommerceConcurrencyTest.java) | 4 | 4 | 0 | 0 | Tranh chấp mua viên tồn kho cuối, giới hạn voucher, hủy đơn kép, duyệt hoàn kho kép |
| [SecurityAndRbacRegressionTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/common/SecurityAndRbacRegressionTest.java) | 7 | 7 | 0 | 0 | Quyền sở hữu đơn, chữ ký VNPay, cô lập chi nhánh `STAFF`, CSRF, khóa quản trị viên cuối cùng |
| [UiRoutesControllerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/common/UiRoutesControllerTest.java) | 6 | 6 | 0 | 0 | Luồng cửa hàng công khai, gợi ý trực tiếp, giỏ hàng, đặt đơn, kho chi nhánh, xuất CSV |
| [DevOpsAndSeederTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/config/DevOpsAndSeederTest.java) | 3 | 3 | 0 | 0 | Tính lũy đẳng khi tạo dữ liệu 17 bảng, cấu hình CI/CD, Dockerfile, Nginx, biến `.env.example` |
| [UserControllerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/UserControllerTest.java) | 2 | 2 | 0 | 0 | Quên/đặt lại mật khẩu, hồ sơ cá nhân, đổi mật khẩu xoay vòng JWT, sổ địa chỉ |
| [UserManagementServiceTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/UserManagementServiceTest.java) | 3 | 3 | 0 | 0 | Tạo nhân viên chi nhánh, mật khẩu tài khoản Google, thu hồi token khi khóa tài khoản |
| [AdminUserControllerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/AdminUserControllerTest.java) | 3 | 3 | 0 | 0 | Phân quyền quản lý nhân sự `/admin/users` |
| [AuthControllerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/AuthControllerTest.java) | 6 | 6 | 0 | 0 | Đăng nhập, khóa tạm sau 5 lần sai, OTP đăng ký, đăng xuất thu hồi phiên |
| [RegistrationServiceTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/RegistrationServiceTest.java) | 5 | 5 | 0 | 0 | Hạn OTP, giới hạn thử sai OTP, chống trùng email |
| [PasswordResetServiceTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/PasswordResetServiceTest.java) | 4 | 4 | 0 | 0 | Băm SHA-256 token đặt lại mật khẩu, hiệu lực 15 phút, dùng một lần |
| [OAuth2SuccessHandlerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/OAuth2SuccessHandlerTest.java) | 3 | 3 | 0 | 0 | Đăng nhập Google OAuth2 và hợp nhất giỏ hàng khách |
| [JwtServiceTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/JwtServiceTest.java) & [JwtAuthenticationFilterTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/JwtAuthenticationFilterTest.java) | 6 | 6 | 0 | 0 | Xác thực JWT, tự động làm mới bằng refresh token, kiểm tra `tokenVersion` |
| [StoreControllerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/store/StoreControllerTest.java) | 4 | 4 | 0 | 0 | Chọn chi nhánh, xóa cookie `ALL`, chống open redirect qua `Referer` |
| Các bộ test nền tảng khác (`AddressServiceTest`, `CommerceBugfixUnitAndValidationTest`, `HealthControllerTest`, `JspRenderingTest`, `EmailServiceTest`, `SiteMeshConfigTest`) | 7 | 7 | 0 | 0 | Kiểm tra đơn vị cho voucher, chống CSV formula injection, hiển thị JSP/SiteMesh |
| **Tổng cộng** | **76** | **76** | **0** | **0** | **Tỷ lệ vượt qua: `100%` (3/3 lượt chạy lặp lại không chập chờn)** |

## 3. Phân tích độ bao phủ mã nguồn JaCoCo

Báo cáo trích xuất từ `target/site/jacoco/jacoco.csv` và kiểm định tự động qua cổng `jacoco:check` trong `pom.xml`:

| Chỉ số JaCoCo | Đã bao phủ / Tổng số | Tỷ lệ đạt được | Ngưỡng cổng CI (`pom.xml`) | Kết quả |
|---|---:|---:|---:|---|
| Instruction coverage | `13,323 / 16,371` | `81.38%` | Theo dõi | Đạt |
| Line coverage | `2,816 / 3,431` | `82.08%` | `>= 70.00%` | Đạt (`+12.08%`) |
| Branch coverage | `918 / 1,530` | `60.00%` | `>= 50.00%` | Đạt (`+10.00%`) |
| Method coverage | `605 / 800` | `75.63%` | Theo dõi | Đạt |
| Class coverage | `61 / 61` | `100.00%` | Theo dõi | Đạt |

## 4. Ma trận kiểm thử định tuyến HTTP, phân quyền RBAC và bảo mật

Tất cả `45/45` phép thử tuyến `GET` trực tiếp trên cổng `8098` cùng toàn bộ tuyến `POST` có kiểm tra CSRF/RBAC trong `MockMvc` đều trả đúng mã HTTP kỳ vọng (`0` lỗi `500`):

| Vai trò | Nhóm tuyến kiểm tra | Mã HTTP thực tế | Kết quả |
|---|---|---|---|
| `GUEST` | `/`, `/health-jsp`, `/api/health`, `/api/products/suggest?q=Mac`, `/stores`, `/products`, `/products/macbook-pro-14-m4`, `/compare`, `/wishlist`, `/cart`, `/auth/login`, `/auth/register`, `/auth/forgot-password`, `/auth/reset-password?token=invalid-tok` | `200` | Đạt |
| `GUEST` | `/products/khong-ton-tai-slug` | `404` (`error/404`) | Đạt |
| `GUEST` | `/stores/select?code=HN-01`, `/checkout`, `/orders`, `/admin/dashboard` | `302` (chuyển hướng hợp lệ) | Đạt |
| `CUSTOMER` | `/profile`, `/checkout`, `/orders`, `/order/success?orderCode=...`, `/orders/{code}/pay` | `200` / `302` (VNPay) | Đạt |
| `CUSTOMER` | `/admin/dashboard`, xem đơn hàng của tài khoản khác | `403` (`error/403`) | Đạt |
| `STAFF` (`HN-01`) | `/admin/dashboard`, `/admin/inventory`, `/admin/orders`, `/admin/returns`, `/admin/chat`, `/admin/questions` | `200` (cô lập đúng chi nhánh `HN-01`) | Đạt |
| `STAFF` (`HN-01`) | `/admin/users`, `/admin/stores`, `/admin/catalog`, `/admin/vouchers`, thao tác đơn/đổi trả của `HCM-01` hoặc `DN-01` | `403` (`error/403`) | Đạt |
| `ADMIN` | `/admin/dashboard`, `/admin/dashboard/export.csv`, `/admin/users`, `/admin/stores`, `/admin/catalog`, `/admin/inventory`, `/admin/vouchers`, `/admin/orders`, `/admin/returns`, `/admin/chat` | `200` | Đạt |
| `ADMIN` | `/admin/orders?selectedId=99999999`, `/admin/returns?selectedId=99999999` | `404` (`error/404`, đã triệt tiêu lỗi `500`) | Đạt |
| Mọi vai trò | `POST` thiếu CSRF token, phương thức `PUT` / `DELETE` / `PATCH`, truy cập `/WEB-INF/**` | `403` | Đạt |

## 5. Kết quả đa trình duyệt và đáp ứng 8 kích thước màn hình (Responsive)

Kiểm thử thực tế bằng giao thức Chrome DevTools Protocol (CDP) trên cả **Google Chrome `158.0.8127.108`** và **Microsoft Edge `158.0.4370.61`**:

| Khung hình (Viewport) | Các tuyến kiểm tra | Chrome `158` (`scrollWidth <= innerWidth`) | Edge `158` (`scrollWidth <= innerWidth`) | Ghi chú |
|---|---|---|---|---|
| `320x568` | `/products`, `/wishlist`, `/orders` | Đạt (`320px / 320px`) | Đạt (`320px / 320px`) | `0px` tràn ngang |
| `320x568` | `/` | Chênh nhẹ `9px` (`329px / 320px`) | Chênh nhẹ `9px` (`329px / 320px`) | Thanh lọc miền `.u039-tabs` trên khung 320px cũ; không che chữ |
| `375x812` | `/`, `/products`, `/wishlist`, `/orders`, `/admin/dashboard`, `/admin/orders`, `/admin/returns` | Đạt (`375px / 375px`) | Đạt (`375px / 375px`) | `0px` tràn ngang |
| `390x844` | `/`, `/products`, `/wishlist`, `/orders` | Đạt (`390px / 390px`) | Đạt (`390px / 390px`) | `0px` tràn ngang |
| `414x896` | `/`, `/products`, `/wishlist`, `/orders` | Đạt (`414px / 414px`) | Đạt (`414px / 414px`) | `0px` tràn ngang |
| `768x1024` | `/`, `/products`, `/wishlist`, `/orders`, `/admin/dashboard`, `/admin/orders`, `/admin/returns` | Đạt (`768px / 768px`) | Đạt (`768px / 768px`) | Đã sửa tràn `30px` trên thanh tiêu đề tablet |
| `1024x768` | `/`, `/products`, `/wishlist`, `/orders` | Đạt (`<= 1024px`) | Đạt (`<= 1024px`) | `0px` tràn ngang |
| `1280x800` | `/`, `/products`, `/wishlist`, `/orders` | Đạt (`<= 1280px`) | Đạt (`<= 1280px`) | `0px` tràn ngang |
| `1440x900` | `/`, `/products`, `/wishlist`, `/orders`, `/admin/dashboard`, `/admin/orders`, `/admin/returns` | Đạt (`<= 1440px`) | Đạt (`<= 1440px`) | `0px` tràn ngang |

Lỗi `console.error` trên cả hai trình duyệt: `0`.

## 6. Kiểm tra khả năng tiếp cận (WCAG 2.2 AA Sáng/Tối và điều hướng bàn phím)

| Hạng mục kiểm tra | Trước khi sửa (QA V2) | Sau khi sửa (V3 trên Chrome `158` & Edge `158`) | Kết quả |
|---|---|---|---|
| Nút chính `bg-primary text-white` & `.u438-b` | `3.68:1` (`#FFFFFF` trên `#3B82F6`) | `6.70:1` (`#FFFFFF` trên `#1D4ED8` ở Light; `#0B1220` trên `#60A5FA` = `7.53:1` ở Dark) | Đạt AA |
| Nút duyệt đổi trả `/admin/returns` & nhãn `secondary` | `2.49:1` (`#FFFFFF` trên `#14B8A6`) | `5.36:1` (`#FFFFFF` trên `#0F766E` ở Light; `#5EEAD4` trên nền tối `>= 10.8:1` ở Dark) | Đạt AA |
| Liên kết bỏ qua điều hướng `.skip-link` (Chế độ Tối) | `2.54:1` (`#FFFFFF` trên `#60A5FA`) | `6.70:1` (`#FFFFFF` trên `#1D4ED8` cố định cho cả Sáng và Tối) | Đạt AA |
| Quét tự động tương phản trên 7 tuyến × 2 chế độ (`14` trạng thái/trình duyệt) | Phát hiện nhiều phần tử `< 4.5:1` | `0` vi phạm trên cả Chrome `158` và Edge `158` (tỷ lệ tối thiểu `6.16:1`..`6.70:1`) | Đạt AA |
| Viền tiêu điểm bàn phím `.u450-open:focus` | `outlineStyle: "none"` | `outlineStyle: "solid", outlineWidth: "2px", outlineColor: "rgb(255, 255, 255)"` | Đạt AA |

## 7. Chỉ số hiệu năng, CLS, dung lượng tải và số lượng truy vấn SQL (Trước và Sau)

| Chỉ số đo lường | Trước V3 (QA V2) | Sau V3 (Đo thực tế) | Mức cải thiện |
|---|---|---|---|
| `CLS` trên `/wishlist` | `0.1577` (vượt ngưỡng `0.10`) | `0.000` (Chrome `158` & Edge `158`) | Giảm `100%` hiện tượng nhảy bố cục |
| `CLS` trên `/`, `/products`, `/compare`, `/products/macbook-pro-14-m4` | `0.000`..`0.02` | `0.000` trên tất cả các trang | Ổn định hoàn toàn |
| Gói font `Material Symbols Outlined` | Tải nguyên bộ `~3.8 MB` | Rút gọn 57 icon theo bảng chữ cái (HTTP `200`) | Giảm hơn `99%` dung lượng font biểu tượng |
| Tổng dung lượng tải trang (`/wishlist`, `/products`, `/`) | `~4,400 KB` (`4.4 MB`) | `626 KB`..`766 KB` | Giảm `~83%`..`86%` dung lượng truyền tải |
| Số câu lệnh SQL của `listActiveProducts()` (12 sản phẩm + Category + Brand) | `1 + N + M` truy vấn rời rạc | `1` câu lệnh SQL duy nhất (`JOIN FETCH`, xác minh qua Hibernate `Statistics`) | Triệt tiêu N+1 |
| TTFB cục bộ sau khởi động ấm (`/`, `/products`, `/wishlist`, `/api/products/suggest`) | Lặp truy vấn danh mục và tồn kho 2 lần/trang | `/`: `29.06 ms`, `/products`: `22.25 ms`, `/wishlist`: `8.03 ms`, `/api/products/suggest`: `11.77 ms` | Phản hồi dưới `30 ms` trên H2 |
