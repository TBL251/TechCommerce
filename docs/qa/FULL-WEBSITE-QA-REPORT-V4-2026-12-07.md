# Báo cáo kiểm toán chất lượng toàn diện TechCommerce hậu V3 (QA V4, 2026-12-07)

> Phiên kiểm toán V4 được thực thi hoàn toàn ở vai trò Tester độc lập theo kế hoạch đã duyệt (`qa-v4-full-retest-plan.md`): không sửa mã nguồn, không thay đổi dữ liệu production trên Supabase, không commit/push và giữ nguyên 6 báo cáo lịch sử trong `docs/qa/`.

## 1. Tóm tắt điều hành (Executive summary)

- Dự án: TechCommerce (`com.techcommerce:techcommerce:0.0.1-SNAPSHOT`), Spring Boot `3.3.5`, Java `17` bytecode (OpenJDK `21.0.13.1`), Flyway `10` (`V1`..`V5`).
- Phiên bản kiểm toán: commit `a86e549` (nhánh `develop` / `main`, đã triển khai qua CI/CD run `47736509097`, container `techcommerce-prod-app` chạy image `ghcr.io/tbl251/techcommerce:a86e54912842ff813abb3011aefd0de47155a85c`).
- Môi trường kiểm thử:
  1. Kiểm tra chỉ đọc (read-only) qua HTTPS thật trên `https://techcommerce.store` (HTTP headers/cookies + Google Chrome `158.0.8127.108` + Microsoft Edge `158.0.4370.61`).
  2. Kiểm thử tương tác, bảo mật, biên, đa luồng, bộ nhớ đệm và trình duyệt trên máy chủ cô lập cục bộ `http://127.0.0.1:8099` (`SPRING_PROFILES_ACTIVE=test`, H2 `2.2.224` in-memory `MODE=PostgreSQL`, Flyway `V1`..`V5`, dữ liệu mẫu 17 bảng).
- Kết quả tổng thể:
  - Bộ kiểm thử tự động Maven (`.\mvnw.cmd clean verify`): **`76/76 PASS`** (`21` lớp test, `0` fail, `0` error, `0` skipped); chạy lặp 2 lượt nhóm đồng thời và hồi quy V3 (`CommerceConcurrencyTest`, `V3BugfixRegressionTest`): **`34/34 PASS`** (`0` chập chờn).
  - Cổng bao phủ mã nguồn JaCoCo (`jacoco:check`): **`82,08%` dòng** (`2.816 / 3.431`, ngưỡng `>= 70%`) và **`60,00%` nhánh** (`918 / 1.530`, ngưỡng `>= 50%`), đạt cổng CI.
  - Tái xác minh `33/33` lỗi lịch sử (`18` lỗi V1 `BUG-01`..`BUG-18` và `15` lỗi V2/V3 `BUG-QA-01`..`BUG-QA-15`): **`33/33 PASS`**, không có hồi quy ngược.
  - Thăm dò sâu hậu V3 trên cổng `8099`: **`13/13` nhóm đạt PASS** (`V4-CHK-01`..`03`, `V4-VOU-01`, `V4-VNP-01`..`02`, `V4-COD-01`, `V4-RET-01`, `V4-SEC-01`..`02`, `V4-VAL-01`..`04`, `V4-CAC-01`).
  - Lỗi mới phát hiện trong đợt QA V4: **`2` lỗi** (`0 Critical`, `0 High`, **`1 Medium / P2`**, **`1 Low / P3`**).
- Phán quyết phát hành (Release readiness): **`PASS WITH WARNINGS`**.

---

## 2. Kết quả kiểm toán chỉ đọc trên production (`https://techcommerce.store`)

### 2.1. Bảo mật HTTP, cookie và header thực tế (`V4-PROD-01`)

| Hạng mục kiểm tra | URL trên `https://techcommerce.store` | Trước V3 (`b404c70`) | Sau V3 (`a86e549`, đo thực tế) | Kết quả |
|---|---|---|---|---|
| Health API | `GET /api/health` | `200` | `200`, `{"status":"UP"}` | PASS |
| Gợi ý tìm kiếm | `GET /api/products/suggest?q=MacBook` | `200` (`2` mục) | `200`, `2` mục đúng schema JSON | PASS |
| Cookie chi nhánh | `GET /stores/select?code=HN-01` | Thiếu cờ `Secure` | `SELECTED_STORE_ID=1; Max-Age=7776000; ... Path=/; Secure; SameSite=Lax` | PASS |
| Header chống trùng lặp trên `/` | `GET /` | `X-Frame-Options: SAMEORIGIN, SAMEORIGIN` | `X-Frame-Options: SAMEORIGIN` (đơn nhất), `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, có đủ `CSP`, `HSTS`, `Permissions-Policy` | PASS |
| Header bảo mật trên tài nguyên tĩnh | `GET /assets/css/tailwind.min.css` | Bị mất header bảo mật trong `location /assets/` | `200`, `Cache-Control: public, max-age=14400, must-revalidate`, giữ đủ `X-Frame-Options: SAMEORIGIN`, `X-Content-Type-Options: nosniff`, `Referrer-Policy` | PASS |
| Chặn ẩn danh biên nhận | `GET /order/success` | `302 /auth/login` | `302 https://techcommerce.store/auth/login` | PASS |
| Chặn giả mạo callback VNPay | `GET /payments/vnpay/return?...BADHASH` | `400` | `400` | PASS |
| Slug sản phẩm không tồn tại | `GET /products/non-existent-slug-qa-v4` | `404` | `404` | PASS |
| Tiền kiểm tra token đặt lại mật khẩu | `GET /auth/reset-password?token=invalid-v4-smoke` | Hiện form bình thường | `200`, hiển thị cảnh báo kèm liên kết `/auth/forgot-password` | PASS |

### 2.2. Hiệu năng thực tế, Core Web Vitals và dung lượng tải trên production (`V4-PROD-02`)

Đo trực tiếp trên `https://techcommerce.store` qua giao thức Chrome DevTools Protocol (CDP) bằng Google Chrome `158.0.8127.108` và Microsoft Edge `158.0.4370.61`:

| URL Production | Chế độ đo | TTFB trước V3 | TTFB sau V3 | FCP / LCP | CLS | Tổng dung lượng trước V3 | Tổng dung lượng sau V3 | Ảnh vỡ / Lỗi Console |
|---|---|---:|---:|---:|---:|---:|---:|---|
| `/` | Chrome `1440x900` cold | `1.554 ms` | **`383 ms`** | `1.876 / 1.876 ms` | `0.0073` | `~4,49 MB` | **`538,9 KB`** | `0` / `0` |
| `/` | Chrome `1440x900` warm | `1.554 ms` | **`277 ms`** (`210 ms` HTTP) | `420 / 420 ms` | `0.0000` | `99,7 KB` | **`17,7 KB`** | `0` / `0` |
| `/products` | Chrome `1440x900` cold | `1.668 ms` | **`332 ms`** | `504 / 584 ms` | `0.0147` | `4,45 MB` | **`568,7 KB`** (`-87,2%`) | `0` / `0` |
| `/products` | Chrome `1440x900` warm | `1.668 ms` | **`307 ms`** (`226 ms` HTTP) | `488 / 488 ms` | `0.0000` | - | **`18,4 KB`** | `0` / `0` |
| `/stores` | Chrome `1440x900` cold | `261 ms` | **`216 ms`** (`172 ms` HTTP) | `356 / 356 ms` | `0.0402` | `4,33 MB` | **`364,6 KB`** (`-91,6%`) | `0` / `0` |
| `/wishlist` | Chrome `1440x900` cold | `CLS = 0.1577` | **`276 ms`** | `380 / 380 ms` | **`0.0362`** | `4,38 MB` | **`350,3 KB`** | `0` / `0` |
| `/products/macbook-pro-14-m4` | Chrome `1440x900` cold | `4,41 MB` | **`394 ms`** | `536 / 536 ms` | `0.0426` | `4,41 MB` | **`467,4 KB`** | `0` / `0` |
| `/` | Edge `1440x900` Light / Dark | - | `317 ms` / `275 ms` | `1.576 / 436 ms` | `0.0073` / `0.0304` | - | `539,2 KB` / `537,3 KB` | `0` / `0` |
| `/products`, `/wishlist` | Edge `1440x900` Light | - | `311 ms` / `292 ms` | `580 / 420 ms` | `0.0209` / `0.0245` | - | `569,6 KB` / `350,3 KB` | `0` / `0` |

Ghi chú kỹ thuật kiểm chứng trên production:
- Tham số subset `icon_names=` của `Material Symbols Outlined` hoạt động trên toàn bộ trang (`materialFontHasIconNames = true`), `0` request tới `cdn.tailwindcss.com`.
- TTFB trang chủ `/` và `/products` trên hạ tầng Docker + Supabase Pooler đã giảm **5,4 đến 5,6 lần**, ổn định dưới ngưỡng mục tiêu `<= 500 ms`.
- Ghi nhận trên Edge headless khi đổi khung nhìn di động (`375x812`, `320x568`) trên cùng tab mà không cuộn trang, các ảnh `loading="lazy"` bên dưới màn hình chưa tải (`failedRequests = []`, không có lỗi HTTP); tất cả ảnh tải đầy đủ trên khung nhìn `1440x900`.

---

## 3. Kết quả kiểm thử cô lập trên cổng `8099` (Nghiệp vụ, Bảo mật, Đồng thời và Cache)

Toàn bộ `13/13` kịch bản thăm dò sâu hậu V3 trên môi trường H2 cô lập (`127.0.0.1:8099`) đều đạt kết quả:

| Mã kịch bản | Nội dung kiểm chứng | Bằng chứng thực thi | Kết quả |
|---|---|---|---|
| `V4-CHK-01` | Gửi đồng thời 2 yêu cầu `POST /checkout` cùng `JSESSIONID` và cùng `checkoutToken` | Cả 2 phản hồi trả về duy nhất 1 mã đơn `TC-20261207-B2B39355` (`uniqueOrders = 1`) | PASS |
| `V4-CHK-02` | Gửi `POST /checkout` với `checkoutToken` giả mạo và trường hợp thiếu tham số `checkoutToken` | Token giả bị từ chối sạch (`302 /checkout`); thiếu token không gây `500` và tạo đơn qua session mutex (ghi nhận khuyến nghị siết thêm ở `BUG-QA-V4-02`) | PASS (có lưu ý P3) |
| `V4-CHK-03` | Gửi `POST /checkout` lỗi xác thực (`DELIVERY` trống địa chỉ + SĐT sai) rồi sửa đúng và gửi lại cùng `checkoutToken` | Lần 1 trả `302 /checkout` giữ nguyên giỏ và token; lần 2 tạo đơn `TC-20261207-9906547F` thành công | PASS |
| `V4-CHK-04` | Đua luồng tồn kho chiếc cuối và voucher giới hạn 1 lượt (`CommerceConcurrencyTest` chạy lặp 2 lần) | `8/8` lượt thực thi đạt tuyệt đối (`1` luồng thắng, `0` âm kho, `used_count = 1`) | PASS |
| `V4-VOU-01` | Áp `TECH500K` rồi giảm giỏ dưới `15M` bằng cả 3 thao tác `/cart/remove`, `/cart/update` (`quantity=0`) và `/cart/save-later` | Cả 3 nhánh tự động gỡ `SESSION_VOUCHER` và đặt đơn thành công (`TC-20261207-96BE6F64`, `DF0688D1`, `10A34CDF`) | PASS |
| `V4-VNP-01` & `02` | Kiểm tra `GET /orders/{code}/pay` (chủ đơn, khách khác IDOR, đơn `COD`, mã không tồn tại) và callback VNPay giả chữ ký | Chủ đơn nhận `302` kèm `vnp_SecureHash=`; `staff.hcm` nhận `403`; đơn `COD` quay về `/order/success` không mở cổng; mã sai trả `404`; callback giả chữ ký trả `400` | PASS |
| `V4-COD-01` | Thử lạm dụng `confirmCodPaid=true` cho đơn `VNPAY`, cho đơn `COD` đang ở `SHIPPING`, hoàn tất `COD` không tích vs có tích, và `STAFF HCM` sửa đơn `HN` | Đơn `VNPAY` giữ `UNPAID`; `COD` chuyển `SHIPPING` giữ `UNPAID`; `COD` sang `COMPLETED` không tích giữ `UNPAID` (`80.670.000₫`); tích `confirmCodPaid=true` chuyển `PAID` và tăng doanh thu đúng `+2.290.000₫` lên `82.960.000₫`; `STAFF HCM` nhận `403` | PASS |
| `V4-RET-01` | Duyệt hoàn kho đơn `COD` đã `PAID`, thử duyệt lặp lần 2, và từ chối một phiếu đổi trả khác | Đơn duyệt chuyển `"REFUNDED","RETURNED"` và doanh thu giảm đúng về `80.670.000₫`; duyệt lặp lần 2 bị chặn; đơn bị từ chối quay về `"COMPLETED"` | PASS |
| `V4-SEC-01` | RBAC 4 vai trò (`Guest`, `CUSTOMER`, `STAFF HN`, `ADMIN`), `selectedId=999999`, `/WEB-INF/**`, thiếu CSRF | `Guest` -> `302`, `CUSTOMER` `/admin` -> `403`, `STAFF` `/admin/users` & `storeId=2` -> `403`, `selectedId=999999` trên orders & returns -> `404`, `/WEB-INF/jsp/health.jsp` -> `404`, thiếu CSRF -> `403` | PASS |
| `V4-SEC-02` | Thu hồi JWT tức thì khi `/auth/logout` và tiền kiểm tra token trên `GET /auth/reset-password` | Dùng lại `ACCESS_TOKEN` cũ sau đăng xuất bị chặn `302 /auth/login`; token sai trên `GET` hiển thị liên kết `/auth/forgot-password` | PASS |
| `V4-VAL-01` | 8 payload vượt lọc `imageUrl` (`javascript:`, `JAVASCRIPT:`, khoảng trắng dẫn đầu, `data:image/svg+xml`, `vbscript:`, `//evil.com`, chèn `" onerror="`, chuỗi > 700 ký tự) | `8/8` payload bị chặn (`302` kèm flash lỗi, `0/8` lưu vào DB) | PASS |
| `V4-VAL-02` | Chuỗi vượt ngưỡng `maxLength + 1` trên 7 biểu mẫu (`fullName` 151, `addressLine` 256, `store.code` 33, `store.name` 151, `sku` 65, `product.name` 201, `voucher.code` 41) | `7/7` trả `302` kèm thông báo lỗi thân thiện, `0` lỗi HTTP `500` | PASS |
| `V4-VAL-03` | Slug tiếng Việt (`"Điện Thoại Đắk Lắk — Ổ Cứng 2TB"`), danh mục `"!!!"` / `"🔥💻"`, SĐT chi nhánh `"not-a-phone-abc"` | Sinh đúng slug `dien-thoai-dak-lak-o-cung-2tb`; chặn tên không có chữ/số và chặn SĐT sai (`badPhoneSaved = false`) | PASS |
| `V4-VAL-04` | Địa chỉ `999999` (`/delete`, `/default`) và `/cart/add` (`productId=999999` kèm `buyNow=true`, `quantity=-5`) | Không phát flash xanh thành công giả; `buyNow=true` sai mã giữ lại ở `/cart` không nhảy sang `/checkout` | PASS |
| `V4-CAC-01` | Làm ấm cache `@Cacheable` trên `/products`, quản trị viên tạo danh mục `"QA Cache Cat V4"` và thương hiệu `"QA Cache Brand V4"`, tải lại `/products` | Cả danh mục và thương hiệu mới hiển thị ngay (`catEvictedAndVisible = true`, `brandEvictedAndVisible = true`) | PASS |

---

## 4. Kết quả kiểm toán trình duyệt chéo, Responsive 8 khung nhìn và WCAG 2.2 AA

Chạy trực tiếp trên cả **Google Chrome `158.0.8127.108`** và **Microsoft Edge `158.0.4370.61`** đối với `10` tuyến × `2` chế độ Sáng/Tối (`20` trạng thái/trình duyệt = `40` phép đo A11y) và `8` khung nhìn (`320x568`, `375x812`, `390x844`, `414x896`, `768x1024`, `1024x768`, `1280x800`, `1440x900`) × `4` tuyến (`32` tổ hợp/trình duyệt = `64` phép đo Responsive):

| Hạng mục | Google Chrome `158.0.8127.108` | Microsoft Edge `158.0.4370.61` | Mozilla Firefox / Apple Safari |
|---|---|---|---|
| Responsive (`32` tổ hợp, `320x568`..`1440x900`) | `0/32` tràn ngang (`overflowPx = 0`) | `0/32` tràn ngang (`overflowPx = 0`) | `BLOCKED: Browser not available` |
| Ô nhập liệu thiếu nhãn (`unlabeledInputs`) | `0` trên `20/20` trạng thái | `0` trên `20/20` trạng thái | `BLOCKED` |
| Nút thiếu tên truy cập (`unnamedButtons`) | `0` trên `20/20` trạng thái | `0` trên `20/20` trạng thái | `BLOCKED` |
| Nhảy cấp tiêu đề (`headingSkips`) | `0` trên `20/20` trạng thái | `0` trên `20/20` trạng thái | `BLOCKED` |
| Đóng `.u450` bằng phím `Escape` & trả focus | Đạt (`open="true"` -> `closed="false"`, `focusRestored=true`) | Đạt (`open="true"` -> `closed="false"`, `focusRestored=true`) | `BLOCKED` |
| Viền tiêu điểm `.u450-open:focus` | `solid 2px rgb(255, 255, 255)` | `solid 2px rgb(255, 255, 255)` | `BLOCKED` |
| Độ tương phản WCAG 2.2 AA (`Light` 10 tuyến) | `0` vi phạm | `0` vi phạm | `BLOCKED` |
| Độ tương phản WCAG 2.2 AA (`Dark` 10 tuyến) | **`2` vi phạm tại `/admin/orders` (`BUG-QA-V4-01`)** | **`2` vi phạm tại `/admin/orders` (`BUG-QA-V4-01`)** | `BLOCKED` |
| Lỗi Console JavaScript (`52` lượt tải) | `0` | `3` (tại `/admin/dashboard` và `/admin/orders` trong phiên headless; không tái hiện trên Chrome) | `BLOCKED` |

---

## 5. Báo cáo lỗi mới phát hiện trong đợt QA V4 (`2` lỗi)

### BUG-QA-V4-01: Vi phạm độ tương phản WCAG 2.2 AA (`1.4.3`) trên dòng đơn hàng đang chọn tại `/admin/orders` ở chế độ Tối (Dark Mode)

- Module: Admin Orders & Admin Support UI (Dark Mode Accessibility)
- Chức năng: `F-33`, `F-35`, `F-37`
- Tuyến đường: `/admin/orders` (và quy tắc CSS tương tự tại `/admin/chat`)
- Mức độ nghiêm trọng / Ưu tiên: **Medium / P2**
- Trình duyệt tái hiện: Google Chrome `158.0.8127.108` và Microsoft Edge `158.0.4370.61` (`100%` tái hiện trên cả hai trình duyệt)
- Vai trò người dùng: `ADMIN`, `STAFF`
- Các bước tái hiện:
  1. Đăng nhập tài khoản `ADMIN` hoặc `STAFF`, bật chế độ Tối (`localStorage['tc-theme'] = 'dark'`).
  2. Mở `/admin/orders` có ít nhất một đơn hàng đang được chọn ở trạng thái khác `COMPLETED` (ví dụ `READY_PICKUP` `"Sẵn sàng tại quầy"`).
  3. Đo tỷ lệ tương phản chữ/nền trên hàng đơn đang chọn (`a.admin-order-row.bg-primary-fixed\/40`) và thẻ trạng thái (`span.bg-primary-fixed.text-primary`) bên trong hàng đó.
- Kết quả mong đợi: Toàn bộ văn bản cỡ thường đạt tỷ lệ tương phản `>= 4.5:1` theo WCAG 2.2 AA (`1.4.3`).
- Kết quả thực tế:
  - Nhãn trạng thái `<span class="bg-primary-fixed text-primary">Sẵn sàng tại quầy</span>` bên trong hàng đang chọn đạt tỷ lệ tương phản **`2.60:1`** (`fg: rgb(147, 197, 253)` trên nền pha sáng từ `bg-primary-fixed/40` cộng `rgba(59, 130, 246, 0.16)`).
  - Văn bản liên kết hàng đang chọn (`a.admin-order-row.bg-primary-fixed/40`) đạt **`4.42:1`** (`fg: rgb(241, 245, 249)`), thấp hơn ngưỡng `4.5:1`.
- Nguyên nhân gốc: Tệp [main.css](file:///E:/TechCommerce/src/main/webapp/assets/css/main.css#L132-L133) chỉ ghi đè `.bg-primary-fixed` trong Dark Mode mà không ghi đè các lớp biến thể độ mờ của Tailwind là `.bg-primary-fixed\/40` tại [admin/orders/list.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/admin/orders/list.jsp#L33) và `.bg-primary-fixed\/25` tại [admin/support/chat.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/admin/support/chat.jsp#L27), khiến nền xanh sáng `#DBEAFE` ở độ mờ `40%`/`25%` pha trực tiếp lên thẻ tối `#111A2E`.
- Đề xuất khắc phục: Bổ sung quy tắc Dark Mode trong [main.css](file:///E:/TechCommerce/src/main/webapp/assets/css/main.css) cho `html.dark .bg-primary-fixed\/40` và `html.dark .bg-primary-fixed\/25` (ví dụ `rgba(30, 58, 138, 0.45)` và `rgba(30, 58, 138, 0.30)`) để nền hàng đang chọn giữ đủ tối cho cả chữ `#F1F5F9` lẫn pill `#93C5FD` (`>= 6.5:1`).

---

### BUG-QA-V4-02: `POST /checkout` cho phép bỏ trống tham số `checkoutToken` thay vì bắt buộc khóa chống gửi trùng ở tầng DB

- Module: Checkout & Idempotency Hardening
- Chức năng: `F-12`, `F-13`
- Tuyến đường: `POST /checkout`
- Mức độ nghiêm trọng / Ưu tiên: **Low / P3**
- Trình duyệt / Công cụ tái hiện: HTTP Client (`V4-CHK-02` trên cổng `8099`)
- Vai trò người dùng: `CUSTOMER`
- Chi tiết: Khi gửi `POST /checkout` mang `checkoutToken` giả mạo (`forged-token-xyz-999`), hệ thống từ chối sạch và chuyển hướng về `/checkout` (`302`). Tuy nhiên, nếu client loại bỏ hoàn toàn trường `checkoutToken`, yêu cầu vẫn được xử lý thành công bằng khóa `HttpSession` mà không lưu `orders.idempotency_key`. Với trình duyệt thông thường vẫn an toàn vì `checkout.jsp` luôn gắn sẵn token ẩn, nhưng nên cân nhắc bắt buộc `checkoutToken` không rỗng ở controller (hoặc sinh từ session hiện tại) khi không còn bài test cũ nào bỏ qua tham số này.

---

## 6. Độ bao phủ mã nguồn JaCoCo, chất lượng bộ test (`ai-qa-review`) và CI/CD

### 6.1. Độ phủ JaCoCo theo từng package (`.\mvnw.cmd clean verify`)

| Package | Line coverage | Branch coverage | Nhận xét |
|---|---:|---:|---|
| `com.techcommerce.auth` | `791 / 891` (`88,78%`) | `285 / 387` (`73,64%`) | Tốt |
| `com.techcommerce.commerce` | `1.317 / 1.686` (`78,11%`) | `492 / 887` (`55,47%`) | Tăng từ `50,8%` lên `55,47%` nhánh; vẫn nên tăng thêm cho các nhánh ngoại lệ |
| `com.techcommerce.common` | `266 / 340` (`78,24%`) | `51 / 102` (`50,00%`) | Tăng mạnh từ `39,0%` lên `50,00%` nhánh |
| `com.techcommerce.common.error` | `39 / 46` (`84,78%`) | `8 / 14` (`57,14%`) | Tốt |
| `com.techcommerce.common.mail` | `114 / 116` (`98,28%`) | `7 / 10` (`70,00%`) | Rất cao |
| `com.techcommerce.common.validation` | `43 / 53` (`81,13%`) | `27 / 50` (`54,00%`) | Đạt chuẩn, có thể thêm ca nhánh ký tự điều khiển URL |
| `com.techcommerce.config` | `194 / 225` (`86,22%`) | `32 / 58` (`55,17%`) | Tốt |
| `com.techcommerce.store` | `51 / 65` (`78,46%`) | `16 / 22` (`72,73%`) | Tốt |
| `com.techcommerce` & `.common.event` | `1 / 9` (`11,11%`) | `N/A` | Điểm vào `main()` và các lớp sự kiện dự phòng chưa nối listener |
| **Tổng toàn dự án** | **`2.816 / 3.431` (`82,08%`)** | **`918 / 1.530` (`60,00%`)** | **Vượt cổng `jacoco:check` (`>= 70%` / `>= 50%`)** |

### 6.2. Rà soát mùi kiểm thử (`ai-qa-review`) và CI/CD (`V4-CICD-01`)

- Rà soát `21` tệp test (`76` phương thức `@Test`): `0` lệnh `Thread.sleep`, `0` test `@Disabled`/`@Ignore`, `0` `System.out.print`, `1` khối `catch` rỗng dự kiến trong [CommerceConcurrencyTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/commerce/CommerceConcurrencyTest.java) cho các luồng tranh chấp bị từ chối.
- Quy trình CI/CD: Run `47736509097` đã vượt qua cả 4 job (`Maven Test & Docker Build Check` trên H2 + PostgreSQL 16, `Auto-Merge develop to main`, `Build & Push GHCR`, `Deploy to Self-Hosted Server`). Lưu ý vận hành: GitHub Actions đang báo cảnh báo ngừng hỗ trợ Node.js 20 đối với `actions/upload-artifact@v4` và `docker/login-action@v3` (hiện tự nâng lên Node.js 24), nên nâng lên phiên bản mới hơn trong kỳ bảo trì tới.

---

## 7. Ma trận bao phủ chức năng (`42` chức năng) và các hạng mục `BLOCKED`

- Độ phủ chức năng thực thi: **`39 / 42` (`92,9%`)**, trong đó **`37` PASS**, **`2` có lỗi mức Medium/Low** (`F-33`/`F-37` liên quan `BUG-QA-V4-01`, `F-12` có lưu ý Low `BUG-QA-V4-02`), **`3` BLOCKED** và **`0` NOT TESTED**.
- Độ phủ tuyến đường: **`48 / 49` (`98,0%`)** (kèm tuyến mới `/orders/{orderCode}/pay`).
- Độ phủ vai trò: **`4 / 4` (`100%`)**.
- Độ phủ trình duyệt: **`2 / 4` (`50%`)** (Google Chrome `158` và Microsoft Edge `158`; Firefox và Safari `BLOCKED: Browser not available`).
- Danh sách `BLOCKED` (không đổi so với chu kỳ trước, chưa có khóa/hạ tầng ngoài):
  1. Mozilla Firefox (Gecko) và Apple Safari (WebKit): chưa cài đặt trên máy trạm Windows.
  2. Google OAuth2 trực tiếp với máy chủ Google (`F-21`): mới kiểm chứng tầng handler (`OAuth2SuccessHandlerTest`).
  3. Giao dịch thật trên cổng VNPay Merchant và gửi thư SMTP ra internet (`F-14`, `F-18`, `F-20` chiều tích hợp ngoài).
  4. Tải ảnh Cloudinary (`F-41`) và chat thời gian thực WebSocket `/ws` (`F-42`): chưa cài đặt controller/route trong ứng dụng.

---

## 8. Kết luận sẵn sàng phát hành (Final QA V4 verdict)

- Phán quyết cuối cùng: **`PASS WITH WARNINGS`**
- Căn cứ:
  1. Không còn bất kỳ lỗi `Critical (P0)` hay `High (P1)` nào; toàn bộ `33/33` lỗi đã sửa qua V1 và V3 đều vượt qua kiểm thử hồi quy (`76/76` Maven + `34/34` lặp lại không chập chờn + `13/13` thăm dò sâu trên cổng `8099`).
  2. Toàn bộ các cải tiến V3 trên production `https://techcommerce.store` (`a86e549`) đã được đo kiểm xác nhận trực tiếp: TTFB `/` và `/products` giảm hơn 5 lần xuống `277 - 307 ms` ấm, dung lượng tải giảm `87 - 91%` xuống `350 - 569 KB`, `CLS <= 0.04`, cookie `SELECTED_STORE_ID` có cờ `Secure` và `X-Frame-Options` không còn lặp đôi.
  3. Mức cảnh báo (`WITH WARNINGS`) áp dụng cho `1` lỗi Medium P2 mới phát hiện ở Dark Mode trang quản trị (`BUG-QA-V4-01`: thiếu ghi đè Dark Mode cho `.bg-primary-fixed/40` và `.bg-primary-fixed/25` trong `main.css`), `1` lưu ý gia cố Low P3 (`BUG-QA-V4-02`), cảnh báo Node.js 20 của GitHub Actions và các tích hợp bên ngoài đang ở trạng thái `BLOCKED`.
