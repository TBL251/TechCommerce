# Báo cáo khắc phục lỗi, gia cố bảo mật và kiểm chứng hậu sửa lỗi cho TechCommerce

- **Dự án:** TechCommerce (`com.techcommerce:techcommerce:0.0.1-SNAPSHOT`)
- **Framework:** Spring Boot `3.3.5`, Spring Security `6.3`, Spring Data JPA, Hibernate `6.5.3`, Flyway `10`
- **Runtime kiểm thử:** OpenJDK `21.0.13.1` (biên dịch bytecode đích Java `17`), Apache Tomcat Embedded `10.1.31`, H2 `2.2.224` (`MODE=PostgreSQL`)
- **Nhánh tham chiếu gốc:** `develop` tại commit `a90d945` (đã tạo nhánh sao lưu `backup/before-full-bugfix`)
- **Nhánh làm việc hiện tại:** `fix/full-qa-bugfix` (chưa commit, chưa push, chưa tác động môi trường production)
- **Ngày hoàn tất kiểm chứng:** `2026-12-07`

---

## 1. Tổng quan điều hành (Executive summary)

Đợt xử lý lỗi này giải quyết gốc rễ toàn bộ `18` lỗi đã được xác minh trong báo cáo kiểm toán trước đó (`4 Critical`, `5 High`, `6 Medium`, `3 Low`), bổ sung migration cơ sở dữ liệu [V4__security_and_commerce_constraints.sql](file:///E:/TechCommerce/src/main/resources/db/migration/V4__security_and_commerce_constraints.sql), viết mới `3` bộ kiểm thử tự động (đơn vị, phân quyền bảo mật và đa luồng `CountDownLatch`) và kiểm chứng thực tế trên server chạy thật qua Google Chrome `158`, Microsoft Edge `158` cùng ma trận `7` kích thước màn hình.

| Chỉ số | Trước khi sửa (`a90d945`) | Sau khi sửa (`fix/full-qa-bugfix`) |
|---|---|---|
| Tổng số lỗi được ghi nhận | `18` (`4 Critical`, `5 High`, `6 Medium`, `3 Low`) | `0` lỗi tồn đọng trong phạm vi mã nguồn |
| Trạng thái khắc phục 18 lỗi | `0 FIXED` | `18 FIXED`, `0 PARTIALLY FIXED`, `0 NOT FIXED`, `0 REGRESSION` |
| Bộ test Maven JUnit (`.\mvnw.cmd clean verify`) | `45/45 Passed` (`17` lớp test) | `63/63 Passed`, `0 Failed`, `0 Errors`, `0 Skipped` (`20` lớp test) |
| Kiểm chứng thực tế HTTP + Chrome + Edge + 7 Viewports | Phát hiện `18` lỗi thực thi | `17/17` nhóm kiểm chứng đạt `PASS` (`0` lỗi Console/JS/CSP, `0` tràn ngang) |
| Đóng gói sản phẩm (`target/techcommerce.war`) | Build thành công | Build thành công (`68.233.839 bytes`) |
| Độ phủ dòng lệnh JaCoCo toàn dự án | `66,1%` (`CommerceService`: `52,9%`, `AdminUiController`: `38,1%`) | `79,8%` (`2.519/3.157` dòng; `CommerceService`: `71,2%`, `SecurityConfig`: `94,7%`, `UserService`: `89,4%`, `AdminUiController`: `53,0%`) |
| Tải Tailwind CSS trên trình duyệt | Tải `cdn.tailwindcss.com` (`126.868 bytes` JS mỗi trang, báo cảnh báo trên `24/24` trang) | Tệp tĩnh [tailwind.min.css](file:///E:/TechCommerce/src/main/webapp/assets/css/tailwind.min.css) (`29.248 bytes`), `0` request CDN, `0` cảnh báo |
| Khuyến nghị phát hành | `FAIL` | `PASS WITH WARNINGS` (xem mục 7 và mục 8) |

---

## 2. Báo cáo khám phá và áp dụng kỹ năng (Skill usage report)

Trước khi chỉnh sửa mã nguồn và kiểm thử lại, danh sách kỹ năng cài đặt trong hệ thống đã được rà soát, đọc trực tiếp tệp `SKILL.md` và áp dụng quy trình tương ứng vào từng giai đoạn.

| Skill | Nhận diện | Đã đọc | Đã sử dụng | Cách áp dụng thực tế |
|---|---|---|---|---|
| `using-agent-skills` | Có | Có | Có | Rà soát danh mục kỹ năng khả dụng và chọn đúng kỹ năng theo từng pha sửa lỗi, bảo mật, dữ liệu và trình duyệt. |
| `debugging-and-error-recovery` | Có | Có | Có | Truy vết nguyên nhân gốc cho lỗi duyệt đổi trả HTTP `500` (`FormData` thiếu `submitter`), lỗi xung đột bean `GuestCartMerger` và lỗi khóa dòng tồn kho trên H2. |
| `code-review-and-quality` | Có | Có | Có | Kiểm tra tính nhất quán giữa controller, service, repository và JSP trên mọi nhánh phân quyền trước khi chạy kiểm chứng. |
| `test-driven-development` | Có | Có | Có | Thiết kế các kịch bản kiểm thử âm tính, phân quyền chéo chi nhánh và đua luồng đồng thời để bắt lỗi thực tế trong quá trình sửa. |
| `api-testing` | Có | Có | Có | Kiểm chứng mã trạng thái HTTP (`200`, `302`, `400`, `401`, `403`, `404`), header bảo mật, CSRF và callback thanh toán VNPay. |
| `database-testing` | Có | Có | Có | Thiết kế migration Flyway `V4` tương thích kép PostgreSQL 16 và H2, kiểm tra câu lệnh cập nhật nguyên tử cho tồn kho và mã giảm giá. |
| `security-and-hardening` | Có | Có | Có | Sửa IDOR đơn hàng/đổi trả, cô lập `STAFF` theo `storeId`, xác thực HMAC-SHA512 cho VNPay, thu hồi JWT qua `token_version`, chống CSV Formula Injection và bật CSP. |
| `unit-testing` | Có | Có | Có | Viết [CommerceBugfixUnitAndValidationTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/commerce/CommerceBugfixUnitAndValidationTest.java) kiểm tra chữ ký VNPay, ngày hết hạn voucher, giới hạn phần trăm, thoát chuỗi CSV và chuẩn hóa số điện thoại/email. |
| `agentic-browser-testing` | Có | Có | Có | Điều khiển trình duyệt thực hiện luồng đăng nhập, thêm giỏ hàng, bật giao diện tối, mở/đóng hộp hỗ trợ bằng phím `Escape` và bấm nút duyệt đổi trả tại `/admin/returns`. |
| `browser-testing-with-devtools` | Có | Có | Có | Thu thập log Console, ngoại lệ JavaScript, request mạng và xác nhận `0` vi phạm CSP, `0` request tới `cdn.tailwindcss.com` qua giao thức CDP. |
| `accessibility-testing` | Có | Có | Có | Quét tự động liên kết nhãn form (`label`/`aria-label`), tên nút tương tác, kích thước mục tiêu chạm tối thiểu `24x24px`, thứ bậc tiêu đề và bẫy tiêu điểm hộp thoại. |
| `performance-optimization` | Có | Có | Có | Thay thế trình biên dịch runtime Tailwind CDN (`126,8 KB` JS chặn hiển thị) bằng tệp CSS tĩnh biên dịch sẵn (`28,6 KB`). |
| `cross-browser-testing` | Có | Có | Có | Chạy đối chiếu giao diện và bố cục trên cả Google Chrome `158` và Microsoft Edge `158` ở khung nhìn di động `320x568` và máy tính `1440x900`. |
| `exploratory-testing` | Có | Có | Có | Rà soát các luồng biên như giỏ hàng khách vãng lai sau khi `session.invalidate()`, khóa tài khoản `ADMIN` cuối cùng và hủy đơn nhiều lần. |
| `bug-reproduction` | Có | Có | Có | Đối chiếu từng bước tái hiện của cả `18` lỗi trước và sau khi sửa bằng kiểm thử tự động và phiên trình duyệt thật. |
| `ai-bug-triage` | Có | Có | Có | Phân nhóm xử lý theo mức độ rủi ro từ `P0` (thanh toán, phân quyền, đổi trả) đến `P3` (header, CSS tĩnh, hội thoại hỗ trợ). |
| `test-reliability` | Có | Có | Có | Dọn dẹp dữ liệu tạo mới trong `@AfterEach`, tra cứu `Store` theo mã `HN-01` thay vì gán cứng ID tự tăng và dùng `CountDownLatch` đồng bộ thời điểm xuất phát luồng. |
| `test-planning` | Có | Có | Có | Lập ma trận bao phủ từ `BUG-01` đến `BUG-18` gắn với bài test đơn vị, tích hợp, đồng thời và kiểm chứng trình duyệt. |
| `test-strategy` | Có | Có | Có | Kết hợp kiểm thử nhiều tầng (Unit, MockMvc Integration, Multi-threaded Concurrency, Live Server CDP) để tránh bỏ sót lỗi giao tiếp giữa JSP, JS và Spring Security. |
| `ai-qa-review` | Có | Có | Có | Kiểm tra lại chất lượng assertion của các lớp test mới, bảo đảm kiểm tra cả trạng thái HTTP lẫn dữ liệu lưu trong DB. |
| `ai-test-generation` | Có | Có | Có | Sinh bộ ca kiểm thử biên cho chữ ký VNPay sai tiền, voucher hết hạn hoặc quá `100%`, số điện thoại sai định dạng và tên khách chứa công thức CSV. |
| `release-readiness` | Có | Có | Có | Đánh giá điều kiện xuất xưởng dựa trên bằng chứng build WAR, độ phủ JaCoCo, kết quả hồi quy và danh mục rủi ro môi trường bên ngoài. |
| `ai-system-testing` | Có | Có | Không | Đã đọc `SKILL.md`; không áp dụng vì TechCommerce không tích hợp tính năng LLM hay sinh văn bản AI trong sản phẩm. |

---

## 3. Danh mục tệp tin thêm mới và chỉnh sửa (File change summary)

Tổng cộng có `9` tệp tin được tạo mới (không tính báo cáo này) và `48` tệp tin hiện có được cập nhật trên nhánh `fix/full-qa-bugfix`. Các migration lịch sử `V1`, `V2`, `V3` được giữ nguyên tuyệt đối.

### 3.1. Các tệp tạo mới

| File | Loại thay đổi | Mục đích | Bug liên quan |
|---|---|---|---|
| [V4__security_and_commerce_constraints.sql](file:///E:/TechCommerce/src/main/resources/db/migration/V4__security_and_commerce_constraints.sql) | Tạo mới | Bổ sung cột `users.token_version`, `orders.stock_restored`, `orders.payment_txn_ref` và chỉ mục tra cứu | `BUG-01`, `BUG-04`, `BUG-05`, `BUG-11` |
| [ValidationUtils.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/validation/ValidationUtils.java) | Tạo mới | Kiểm tra định dạng email và chuẩn hóa/kiểm tra số điện thoại Việt Nam (`^0\d{9,10}$`) dùng chung cho toàn bộ backend | `BUG-13` |
| [VnpaySignatureVerifier.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/VnpaySignatureVerifier.java) | Tạo mới | Sắp xếp tham số `vnp_*`, ký `HmacSHA512` và so sánh thời gian hằng số (`MessageDigest.isEqual`) cho callback VNPay | `BUG-01` |
| [CommerceGuestCartMerger.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceGuestCartMerger.java) | Tạo mới | Chụp trạng thái giỏ hàng, mua sau, so sánh, voucher và wishlist của khách trước khi hủy session khi đăng nhập và gộp sang phiên mới/DB | `BUG-08` |
| [400.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/error/400.jsp) | Tạo mới | Trang giao diện lỗi HTTP `400 Bad Request` đồng bộ phong cách hệ thống | `BUG-14` |
| [tailwind.min.css](file:///E:/TechCommerce/src/main/webapp/assets/css/tailwind.min.css) | Tạo mới | Gói CSS tĩnh biên dịch và nén từ cấu hình `tailwind.config` cùng toàn bộ tệp JSP/JS (`29.248 bytes`) | `BUG-17` |
| [CommerceBugfixUnitAndValidationTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/commerce/CommerceBugfixUnitAndValidationTest.java) | Tạo mới | Bộ kiểm thử đơn vị và kiểm tra ràng buộc dữ liệu cho chữ ký VNPay, voucher, CSV, số điện thoại/email, tồn kho và máy trạng thái đơn hàng | `BUG-01`, `BUG-05`, `BUG-07`, `BUG-10`, `BUG-12`, `BUG-13` |
| [SecurityAndRbacRegressionTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/common/SecurityAndRbacRegressionTest.java) | Tạo mới | Bộ kiểm thử tích hợp MockMvc cho IDOR, cô lập chi nhánh `STAFF`, đổi trả, gộp giỏ hàng, khóa `ADMIN`, thu hồi JWT, mã `400`/`404`, CSP và Tailwind tĩnh | `BUG-01`..`BUG-04`, `BUG-08`, `BUG-09`, `BUG-11`, `BUG-14`, `BUG-16`..`BUG-18` |
| [CommerceConcurrencyTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/commerce/CommerceConcurrencyTest.java) | Tạo mới | Bộ kiểm thử đồng thời đa luồng (`CountDownLatch`) cho đặt mua sản phẩm cuối cùng trong kho, voucher `1` lượt, gửi trùng đổi trả và khóa `ADMIN` đồng thời | `BUG-03`, `BUG-05`, `BUG-06`, `BUG-09` |

### 3.2. Các tệp chỉnh sửa

| File | Loại thay đổi | Mục đích | Bug liên quan |
|---|---|---|---|
| [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java) | Chỉnh sửa | Khóa quyền xem đơn, xử lý VNPay, cô lập dữ liệu theo `storeId` của `STAFF`, kiểm tra đổi trả 7 ngày, trừ kho nguyên tử, hoàn kho 1 lần, máy trạng thái đơn hàng, khử độc CSV, bỏ sản phẩm mồi mặc định và sinh hội thoại chat động | `BUG-01`..`BUG-08`, `BUG-10`, `BUG-12`..`BUG-14`, `BUG-18` |
| [BranchInventoryRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/BranchInventoryRepository.java) | Chỉnh sửa | Thêm truy vấn cập nhật trừ kho nguyên tử `decrementStockIfAvailable` và khóa ghi `findByStoreIdAndProductIdForUpdate` | `BUG-05` |
| [ShopOrder.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ShopOrder.java) | Chỉnh sửa | Thêm cờ `stockRestored`, `paymentTxnRef` và kiểm tra hạn 7 ngày trong `isReturnEligible()` | `BUG-01`, `BUG-03`..`BUG-05` |
| [ShopOrderRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ShopOrderRepository.java) | Chỉnh sửa | Thêm truy vấn lọc đơn theo `storeId` và truy vấn khóa bi quan `findByIdForUpdate`, `findByOrderCodeForUpdate` | `BUG-01`, `BUG-02`..`BUG-05` |
| [ReturnRequestRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ReturnRequestRepository.java) | Chỉnh sửa | Thêm truy vấn lọc theo `storeId`, kiểm tra phiếu đổi trả đang mở (`existsByOrderIdAndStatusIn`) và `findByIdForUpdate` | `BUG-02`..`BUG-04` |
| [SupportMessageRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/SupportMessageRepository.java) | Chỉnh sửa | Thêm truy vấn lọc tin nhắn hỗ trợ theo `storeId` | `BUG-02`, `BUG-18` |
| [Voucher.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/Voucher.java) | Chỉnh sửa | Phân tích ngày nghiêm ngặt (`dd/MM/uuuu` và `yyyy-MM-dd`) theo múi giờ `Asia/Ho_Chi_Minh`, kiểm tra hết hạn và trần `1..100%` | `BUG-10` |
| [VoucherRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/VoucherRepository.java) | Chỉnh sửa | Thêm truy vấn cập nhật nguyên tử `incrementUsageIfAvailable` và `decrementUsageIfPositive` | `BUG-05`, `BUG-06` |
| [CommerceDataSeeder.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceDataSeeder.java) | Chỉnh sửa | Tách đơn hàng mẫu của phiếu đổi trả `RT-2026-014` sang `ord5` để mỗi đơn chỉ gắn tối đa một yêu cầu đổi trả | `BUG-03` |
| [StorefrontUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java) | Chỉnh sửa | Tách riêng `/order/success` và `/payments/vnpay/return`, trả `404` khi slug hoặc đơn không tồn tại, nạp SĐT/địa chỉ thật của người dùng ở `/checkout` | `BUG-01`, `BUG-03`, `BUG-13`, `BUG-14` |
| [AdminUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/AdminUiController.java) | Chỉnh sửa | Truyền `UserPrincipal` vào toàn bộ endpoint quản trị để cưỡng chế phạm vi chi nhánh và xử lý lỗi hợp lệ | `BUG-02`, `BUG-04`, `BUG-07`, `BUG-10`, `BUG-18` |
| [GlobalExceptionHandler.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/error/GlobalExceptionHandler.java) | Chỉnh sửa | Bổ sung xử lý lỗi ép kiểu tham số và thiếu tham số bắt buộc trả về HTTP `400` thay vì rơi xuống `500` | `BUG-14` |
| [SecurityConfig.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/config/SecurityConfig.java) | Chỉnh sửa | Thêm `Content-Security-Policy`, `Permissions-Policy`, chặn `/WEB-INF/**`, yêu cầu đăng nhập cho `/order/success`, bỏ các route ảo và đổi mặc định sang `.anyRequest().authenticated()` | `BUG-01`, `BUG-16` |
| [User.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/User.java), [UserPrincipal.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserPrincipal.java), [UserRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserRepository.java) | Chỉnh sửa | Thêm trường `tokenVersion` và truy vấn khóa danh sách `ADMIN` đang hoạt động `findActiveAdminsForUpdate` | `BUG-09`, `BUG-11` |
| [JwtService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/JwtService.java), [JwtAuthenticationFilter.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/JwtAuthenticationFilter.java) | Chỉnh sửa | Nhúng claim `tv` (`tokenVersion`) vào JWT và đối chiếu trực tiếp với `user.getTokenVersion()` trên mỗi request | `BUG-11` |
| [AuthController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/AuthController.java), [OAuth2AuthenticationSuccessHandler.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/OAuth2AuthenticationSuccessHandler.java) | Chỉnh sửa | Kiểm tra định dạng email/SĐT khi đăng ký, tăng `tokenVersion` khi đăng xuất và giữ giỏ hàng khách qua bước tạo lại session | `BUG-08`, `BUG-11`, `BUG-13` |
| [UserService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserService.java), [PasswordResetService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/PasswordResetService.java), [UserController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserController.java), [AdminUserController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/AdminUserController.java), [AddressService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/AddressService.java), [CurrentUserAdvice.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/CurrentUserAdvice.java) | Chỉnh sửa | Chặn `ADMIN` tự khóa mình hoặc khóa `ADMIN` cuối cùng, xoay vòng `tokenVersion` khi đổi/đặt lại mật khẩu, kiểm tra SĐT sổ địa chỉ và truyền `currentUser` cho báo cáo/CSV | `BUG-02`, `BUG-09`, `BUG-11`..`BUG-13` |
| [web.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/decorators/web.jsp), [admin.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/decorators/admin.jsp), [auth.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/decorators/auth.jsp) | Chỉnh sửa | Gỡ `cdn.tailwindcss.com`, nạp `/assets/css/tailwind.min.css`, lấy `new FormData(form, e.submitter)` trước khi khóa nút submit và sửa thẻ tiêu đề modal xác nhận | `BUG-04`, `BUG-15`, `BUG-17` |
| [lucian-components.js](file:///E:/TechCommerce/src/main/webapp/assets/js/lucian-components.js), [lucian-components.css](file:///E:/TechCommerce/src/main/webapp/assets/css/lucian-components.css) | Chỉnh sửa | Bổ sung đóng hộp hỗ trợ `.u450` bằng phím `Escape`, bẫy tiêu điểm `Tab`, trả tiêu điểm về nút mở, truyền `submitter` vào `requestSubmit` và ẩn cột biểu đồ `.u095-b.off` | `BUG-04`, `BUG-15` |
| Các tệp JSP giao diện cửa hàng và quản trị (`14` tệp trong `src/main/webapp/WEB-INF/jsp/**`) | Chỉnh sửa | Bổ sung nhãn truy cập cho toàn bộ ô nhập liệu, tên nút tương tác, nâng kích thước chạm `>= 28x28px`, thoát `<c:out>` cho tên khách chat, nạp danh sách hội thoại động, bỏ SĐT giả gán cứng và hiển thị trạng thái rỗng cho `/compare`, `/wishlist` | `BUG-08`, `BUG-12`, `BUG-13`, `BUG-15`, `BUG-18` |
| [application-test.yml](file:///E:/TechCommerce/src/test/resources/application-test.yml), [UserControllerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/auth/UserControllerTest.java), [UiRoutesControllerTest.java](file:///E:/TechCommerce/src/test/java/com/techcommerce/common/UiRoutesControllerTest.java) | Chỉnh sửa | Cấu hình khóa test cho VNPay, kiểm tra xoay vòng cookie sau khi đổi mật khẩu và tra cứu chi nhánh `HN-01` động theo mã thay vì ID cố định | `BUG-01`, `BUG-11` |

---

## 4. Bảng đối chiếu kết quả trước và sau khi sửa (`BUG-01` đến `BUG-18`)

| Bug ID | Lỗi trước sửa | Đã sửa code | Regression test | Browser/API verification | Kết quả |
|---|---|---|---|---|---|
| `BUG-01` | Lộ thông tin đơn hàng qua `/order/success` và giả mạo thanh toán `PAID` qua `/payments/vnpay/return` không kiểm tra chữ ký | Có | `CommerceBugfixUnitAndValidationTest`, `SecurityAndRbacRegressionTest.bug01_*` | `PASS` (`GET /order/success` -> `302`, giả mạo VNPay -> `400`, không rò rỉ dữ liệu đơn) | `FIXED` |
| `BUG-02` | Nhân viên chi nhánh (`STAFF`) đọc/sửa tồn kho, đơn hàng, đổi trả, chat và xuất CSV của chi nhánh khác | Có | `SecurityAndRbacRegressionTest.bug02_*` | `PASS` (`STAFF HN` truy cập tồn kho `HCM-01` -> `403`, CSV chỉ chứa `HN-01`) | `FIXED` |
| `BUG-03` | IDOR trên `POST /orders/{id}/return` cho phép tạo đổi trả cho đơn người khác, đơn chưa hoàn tất, quá 7 ngày hoặc trùng lặp | Có | `SecurityAndRbacRegressionTest.bug03_*`, `CommerceConcurrencyTest` | `PASS` (chặn đơn người khác `403`, chặn trùng lặp và quá hạn 7 ngày) | `FIXED` |
| `BUG-04` | Bấm nút duyệt/từ chối đổi trả trên `/admin/returns` gây lỗi HTTP `500` do JS vô hiệu hóa nút trước khi gửi và nguy cơ cộng dồn kho nhiều lần | Có | `SecurityAndRbacRegressionTest.bug04_*` | `PASS` (click thật trên Chrome tại `/admin/returns` trả HTTP `200`, cập nhật trạng thái và hoàn kho đúng `1` lần) | `FIXED` |
| `BUG-05` | Đặt hàng vượt tồn kho khả dụng, không khóa dòng dữ liệu và hủy đơn không hoàn lại kho/voucher | Có | `CommerceBugfixUnitAndValidationTest`, `CommerceConcurrencyTest` (`4` luồng tranh `1` sản phẩm) | `PASS` (`1` luồng thắng, `3` luồng bị từ chối sạch, hủy đơn hoàn kho đúng `1` lần) | `FIXED` |
| `BUG-06` | Mã giảm giá không tự tăng `usedCount` nguyên tử, cho phép dùng vượt trần `usageLimit` | Có | `CommerceConcurrencyTest` (`5` luồng tranh voucher giới hạn `1` lượt) | `PASS` (đúng `1` đơn áp được mã, `usedCount = 1`) | `FIXED` |
| `BUG-07` | Máy trạng thái đơn hàng cho phép hồi sinh đơn `CANCELLED -> COMPLETED` và tự gán `UNPAID -> PAID` không qua đối soát | Có | `CommerceBugfixUnitAndValidationTest.orderStateMachineAndRevenue_*` | `PASS` (chặn chuyển trạng thái ngược, không tự đổi `UNPAID -> PAID`, doanh thu chỉ cộng đơn `PAID`) | `FIXED` |
| `BUG-08` | Phiên mới tự nhồi sẵn sản phẩm vào `/cart`, `/compare`, `/wishlist` và đăng nhập làm mất giỏ hàng khách vãng lai | Có | `SecurityAndRbacRegressionTest.bug08_*` | `PASS` (phiên mới `/cart` và `/compare` rỗng `0` sản phẩm; đăng nhập giữ nguyên giỏ và wishlist) | `FIXED` |
| `BUG-09` | Quản trị viên (`ADMIN`) tự khóa chính tài khoản đang đăng nhập hoặc khóa `ADMIN` hoạt động cuối cùng | Có | `SecurityAndRbacRegressionTest.bug09_*`, `CommerceConcurrencyTest` | `PASS` (`POST /admin/users/1/toggle-status` bởi chính `ADMIN` bị chặn, tài khoản vẫn hoạt động) | `FIXED` |
| `BUG-10` | Voucher hết hạn vẫn giảm giá bình thường, cho phép tạo mức giảm trên `100%` hoặc số âm | Có | `CommerceBugfixUnitAndValidationTest.voucherExpiryAndBounds_*` | `PASS` (voucher hết hạn trả mức giảm `0`, tạo voucher `150%` hoặc ngày sai bị từ chối) | `FIXED` |
| `BUG-11` | `ACCESS_TOKEN` JWT vẫn tiếp tục dùng được sau khi đăng xuất, đổi mật khẩu hoặc bị khóa tài khoản | Có | `SecurityAndRbacRegressionTest.bug11_*`, `UserControllerTest` | `PASS` (dùng lại cookie `ACCESS_TOKEN` cũ sau `/auth/logout` bị từ chối với `302 /auth/login`) | `FIXED` |
| `BUG-12` | Lỗ hổng CSV Formula Injection tại `/admin/dashboard/export.csv` và nguy cơ XSS tên khách ở `/admin/chat` | Có | `CommerceBugfixUnitAndValidationTest.csvEscaping_*` | `PASS` (chuỗi bắt đầu bằng `=`, `+`, `-`, `@` được tiền tố `'` và đóng ngoặc kép RFC 4180; JSP dùng `<c:out>`) | `FIXED` |
| `BUG-13` | Thiếu kiểm tra định dạng SĐT/email ở backend, thiếu bắt buộc địa chỉ giao tận nơi và gán cứng SĐT giả ở `/checkout` | Có | `CommerceBugfixUnitAndValidationTest.validationUtils_*` | `PASS` (từ chối SĐT chữ/ngắn, email sai và đơn giao tận nơi trống địa chỉ; `/checkout` nạp SĐT thật của user) | `FIXED` |
| `BUG-14` | Gửi sai kiểu tham số trả HTTP `500` thay vì `400`, và truy cập slug sản phẩm không tồn tại trả `200` thay vì `404` | Có | `SecurityAndRbacRegressionTest.bug14_bug16_bug17_*` | `PASS` (`productId=abc` -> `400`, `/products/non-existent-laptop-999999` -> `404`) | `FIXED` |
| `BUG-15` | Lỗi WCAG 2.2 AA: `33` ô input thiếu nhãn, `9` nút thiếu tên, mục tiêu chạm `< 24x24px`, nhảy cấp tiêu đề và hộp chat không đóng bằng `Escape` | Có | Quét tự động DOM trên `24` trang qua Chrome CDP | `PASS` (`unlabeled=0`, `unnamed=0`, `undersized=0`, `headingSkips=0`, nhấn `Escape` đóng hộp hỗ trợ và trả focus) | `FIXED` |
| `BUG-16` | Thiếu header `Content-Security-Policy`, `Permissions-Policy`, chứa route ảo và để `.anyRequest().permitAll()` | Có | `SecurityAndRbacRegressionTest.bug14_bug16_bug17_*`, `SiteMeshConfigTest` | `PASS` (đầy đủ CSP + Permissions-Policy, chặn `/WEB-INF/**` với `403`, giữ JSON `404` cho `/api/does-not-exist`) | `FIXED` |
| `BUG-17` | Nhúng `cdn.tailwindcss.com` (`126,8 KB` JS) trên mọi trang gây cảnh báo Console và chậm hiển thị | Có | `SecurityAndRbacRegressionTest.bug14_bug16_bug17_*` | `PASS` (`0` request tới `cdn.tailwindcss.com`, `0` cảnh báo Console, bố cục hiển thị chuẩn trên Chrome và Edge) | `FIXED` |
| `BUG-18` | Form phản hồi `/admin/chat` gán cứng 3 hội thoại cố định và trang `/orders` của `STAFF`/`ADMIN` hiển thị lẫn đơn của khách hàng | Có | `SecurityAndRbacRegressionTest.bug02_*` | `PASS` (`STAFF` chưa mua hàng mở `/orders` thấy trạng thái trống cá nhân; `/admin/chat` nạp hội thoại động từ DB) | `FIXED` |

---

## 5. Báo cáo chi tiết khắc phục từng lỗi (`BUG-01` đến `BUG-18`)

### BUG-01: Lộ dữ liệu đơn hàng qua `/order/success` và giả mạo trạng thái thanh toán `PAID` qua `/payments/vnpay/return`
- **Mô tả lỗi cũ:** Endpoint `/order/success` mở công khai kèm cơ chế lấy đơn hàng mới nhất khi không truyền `orderCode`; `/payments/vnpay/return` dùng chung handler và đánh dấu `PAID` ngay khi query string có `vnp_ResponseCode=00` mà không kiểm tra chữ ký HMAC, số tiền hay phương thức thanh toán.
- **Nguyên nhân gốc:** Thiếu tách biệt giữa trang biên nhận nội bộ (cần xác thực chủ sở hữu) và callback cổng thanh toán (cần xác thực chữ ký mật mã `vnp_SecureHash`), đồng thời `findOrderByCode` có nhánh dự phòng trả về đơn đầu tiên trong bảng `orders`.
- **Cách đã sửa:**
  1. Tạo [VnpaySignatureVerifier.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/VnpaySignatureVerifier.java) sắp xếp tham số `vnp_*` theo bảng chữ cái, mã hóa URL chuẩn US-ASCII, tính `HmacSHA512` và đối chiếu hằng thời gian bằng `MessageDigest.isEqual`.
  2. Tách riêng `GET /order/success` (bắt buộc đăng nhập trong `SecurityConfig`, kiểm tra chủ sở hữu đơn hoặc `ADMIN`/`STAFF` cùng chi nhánh trong `getAuthorizedOrderByCode`, trả `404` nếu thiếu mã) và `GET /payments/vnpay/return` (`processVnpayReturn` khóa dòng đơn hàng bằng `findByOrderCodeForUpdate`, từ chối HTTP `400` khi sai chữ ký, sai `vnp_Amount = totalAmount * 100`, đơn `COD` hoặc đơn đã `CANCELLED`, đảm bảo tính bất biến khi gọi lặp).
- **File thay đổi:** `VnpaySignatureVerifier.java`, `CommerceService.java`, `ShopOrder.java`, `ShopOrderRepository.java`, `StorefrontUiController.java`, `SecurityConfig.java`, `order/success.jsp`, `V4__security_and_commerce_constraints.sql`.
- **Test đã thêm:** `CommerceBugfixUnitAndValidationTest.vnpaySignatureVerifierAcceptsValidHmacAndRejectsTamperedAmountOrMissingSecret`, `SecurityAndRbacRegressionTest.bug01_blocksAnonymousOrderSuccessIdorAndForgedVnpayCallbackWhileAcceptingValidHmac`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm tra HTTP trực tiếp trên cổng `8095` (`GET /order/success` ẩn danh -> `302 /auth/login`; callback giả chữ ký -> `400` không rò rỉ sản phẩm).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-02: Nhân viên chi nhánh (`STAFF`) đọc và ghi dữ liệu của chi nhánh khác
- **Mô tả lỗi cũ:** Tài khoản `STAFF` thuộc chi nhánh `HN-01` có thể truyền `?storeId=2` hoặc gọi POST theo ID để xem/chỉnh sửa tồn kho, cập nhật đơn hàng, duyệt đổi trả, xem/trả lời chat và tải báo cáo CSV của `HCM-01` và `DN-01`.
- **Nguyên nhân gốc:** `AdminUiController` và `AdminUserController` chưa truyền `UserPrincipal` xuống tầng nghiệp vụ để cưỡng chế phạm vi `currentUser.storeId()`.
- **Cách đã sửa:** Bổ sung `resolveScopedStoreId` và `assertBranchAccess` trong `CommerceService`; khi người thực thi có vai trò `STAFF`, mọi truy vấn danh sách, thống kê dashboard, xuất CSV và mọi thao tác ghi trên tồn kho, đơn hàng, đổi trả và hội thoại hỗ trợ đều kiểm tra `storeId` trùng khớp với chi nhánh được phân công, ném `AccessDeniedException` (`403`) nếu lệch chi nhánh.
- **File thay đổi:** `CommerceService.java`, `AdminUiController.java`, `AdminUserController.java`, `ShopOrderRepository.java`, `ReturnRequestRepository.java`, `SupportMessageRepository.java`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug02_bug18_enforcesStrictBranchIsolationForStaffOnAllReadsWritesCsvAndPersonalOrders`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm chứng HTTP (`STAFF HN` gọi `GET /admin/inventory?storeId=2` -> `403`, xuất `/admin/dashboard/export.csv` chỉ chứa dữ liệu `HN-01`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-03: Lỗ hổng IDOR và bỏ qua quy tắc nghiệp vụ trên `POST /orders/{id}/return`
- **Mô tả lỗi cũ:** Bất kỳ người dùng đăng nhập nào cũng gửi được yêu cầu đổi trả cho đơn hàng của người khác, đơn đang `PENDING`/`CANCELLED`, đơn quá hạn 7 ngày hoặc tạo hàng loạt phiếu đổi trả trùng trên cùng một đơn.
- **Nguyên nhân gốc:** `createReturnRequest` chỉ đọc đơn hàng theo `orderId` mà không kiểm tra `userId`, trạng thái `COMPLETED`, mốc thời gian `createdAt` và sự tồn tại của phiếu đổi trả đang hoạt động.
- **Cách đã sửa:** Khóa đơn hàng bằng `orderRepository.findByIdForUpdate(orderId)`, kiểm tra quyền sở hữu (`order.getUserId().equals(actor.id())` đối với khách hàng, cùng chi nhánh đối với `STAFF`), yêu cầu trạng thái đơn phải là `COMPLETED` trong vòng `7` ngày kể từ `createdAt` (đồng bộ cả trong `ShopOrder.isReturnEligible()`) và chặn nếu `returnRequestRepository.existsByOrderIdAndStatusIn(...)` đã có phiếu `PENDING`/`APPROVED`/`RESTOCKED`.
- **File thay đổi:** `CommerceService.java`, `ShopOrder.java`, `ReturnRequestRepository.java`, `StorefrontUiController.java`, `CommerceDataSeeder.java`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug03_blocksCrossCustomerReturnIdorUncompletedOrderExpiredWindowAndDuplicateRequests`, `CommerceConcurrencyTest.concurrentReturnRequestsOnSameCompletedOrderAllowOnlyOneRequest`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`, `4` luồng gửi đổi trả đồng thời chỉ tạo đúng `1` bản ghi).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-04: Duyệt/từ chối đổi trả tại `/admin/returns` lỗi HTTP `500` trên trình duyệt và nguy cơ cộng dồn kho nhiều lần
- **Mô tả lỗi cũ:** Khi quản trị viên bấm nút `"Duyệt đổi trả / Hoàn kho"` hoặc `"Từ chối yêu cầu"`, trang trả về lỗi HTTP `500` do thiếu tham số `decision`; nếu gọi trực tiếp qua HTTP nhiều lần, tồn kho bị cộng lặp lại không giới hạn.
- **Nguyên nhân gốc:** Trình lắng nghe sự kiện `submit` trong `admin.jsp` gọi `btn.disabled = true` đồng bộ ngay trong quá trình gửi biểu mẫu khiến trình duyệt loại bỏ cặp `name=value` của nút bấm khỏi dữ liệu POST; ở backend `decideReturn` chưa khóa bản ghi phiếu đổi trả và chưa kiểm tra cờ hoàn kho của đơn hàng.
- **Cách đã sửa:** Trong `admin.jsp`, khởi tạo `new FormData(form, e.submitter)` **trước khi** đặt `disabled = true`; trong `lucian-components.js`, lưu và truyền `submitter` vào `form.requestSubmit(submitterToUse)`; trong `CommerceService.decideReturn`, khóa phiếu bằng `returnRequestRepository.findByIdForUpdate`, chỉ cho phép xử lý khi phiếu đang `PENDING` và chỉ hoàn kho khi `!order.isStockRestored()`, sau đó đánh dấu `order.setStockRestored(true)`.
- **File thay đổi:** `admin.jsp`, `lucian-components.js`, `CommerceService.java`, `AdminUiController.java`, `ReturnRequestRepository.java`, `ShopOrder.java`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug04_approvesReturnOnceWithoutDoubleRestockAndRejectsInvalidDecisionCleanly`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và bấm nút thật trên Google Chrome `158` tại `/admin/returns` trả HTTP `200`, lưu ảnh chụp bằng chứng tại `scratch/qa-postfix-verify/screenshots/postfix-admin-returns-approved-200.png`.
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-05: Đặt hàng vượt tồn kho khả dụng, đua dữ liệu trừ kho và hủy đơn không hoàn kho
- **Mô tả lỗi cũ:** Khách hàng có thể đặt mua số lượng lớn hơn tồn kho khả dụng (`available`), nhiều luồng đặt hàng cùng lúc làm sai lệch số lượng tồn và khi chuyển đơn sang `CANCELLED` thì số lượng hàng cùng lượt dùng voucher không được trả lại.
- **Nguyên nhân gốc:** `placeOrder` chỉ dùng `Math.max(0, inv.getQuantity() - qty)` không kiểm tra điều kiện đủ hàng và không cập nhật nguyên tử có điều kiện ở tầng SQL; `updateOrderStatus` chưa có logic hoàn kho khi hủy đơn.
- **Cách đã sửa:** Sắp xếp các dòng giỏ hàng theo `productId` tăng dần để tránh deadlock, thực thi câu lệnh cập nhật nguyên tử `BranchInventoryRepository.decrementStockIfAvailable` (`UPDATE ... SET quantity = quantity - :qty WHERE ... AND (quantity - reservedQuantity) >= :qty`); nếu kết quả cập nhật bằng `0` thì ném ngoại lệ hủy giao dịch. Khi đơn chuyển sang `CANCELLED`, hàm `restoreOrderStockAndVoucherOnce` khóa đơn hàng, kiểm tra `!order.isStockRestored()`, cộng trả tồn kho, giảm `usedCount` của voucher qua `decrementUsageIfPositive` và bật `stockRestored = true`.
- **File thay đổi:** `BranchInventoryRepository.java`, `CommerceService.java`, `VoucherRepository.java`, `ShopOrder.java`, `V4__security_and_commerce_constraints.sql`.
- **Test đã thêm:** `CommerceBugfixUnitAndValidationTest.stockValidationAndSingleRestoreOnCancellationPreventOversellAndDoubleRestock`, `CommerceConcurrencyTest.concurrentCheckoutForLastUnitInStockAllowsExactlyOneWinner`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`, `4` luồng đặt đồng thời chiếc ổ cứng cuối cùng trong kho chỉ cho phép đúng `1` đơn thành công và tồn kho về `0`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-06: Mã giảm giá dùng vượt quá giới hạn `usageLimit`
- **Mô tả lỗi cũ:** `placeOrder` áp dụng mã giảm giá nhưng không tăng `usedCount` một cách nguyên tử, dẫn tới mã giới hạn `1` lượt vẫn dùng được nhiều lần liên tiếp hoặc đồng thời.
- **Nguyên nhân gốc:** Thiếu câu lệnh `UPDATE` nguyên tử kiểm tra điều kiện `usedCount < usageLimit` ngay tại thời điểm ghi đơn hàng.
- **Cách đã sửa:** Bổ sung `VoucherRepository.incrementUsageIfAvailable(v.getId())` (`UPDATE Voucher v SET v.usedCount = v.usedCount + 1 WHERE v.id = :id AND v.active = true AND v.usedCount < v.usageLimit`); nếu số dòng cập nhật bằng `0`, giao dịch đặt hàng từ chối ngay với thông báo hết lượt sử dụng.
- **File thay đổi:** `VoucherRepository.java`, `CommerceService.java`.
- **Test đã thêm:** `CommerceConcurrencyTest.concurrentCheckoutWithSingleUseVoucherAllowsAtMostOneRedemption`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`, `5` luồng dùng chung mã giới hạn `1` lượt chỉ có đúng `1` luồng thành công).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-07: Máy trạng thái đơn hàng thiếu kiểm soát chiều chuyển đổi và tự động gán `PAID`
- **Mô tả lỗi cũ:** Quản trị viên có thể đổi đơn đã `CANCELLED` ngược sang `COMPLETED`, và khi chuyển đơn sang `COMPLETED` hệ thống tự động đổi `UNPAID` thành `PAID` cho cả đơn `VNPAY` chưa thanh toán.
- **Nguyên nhân gốc:** `updateOrderStatus` gán thẳng chuỗi trạng thái mới không qua bảng chuyển trạng thái hợp lệ và có nhánh tự gán `order.setPaymentStatus("PAID")`; ngoài ra thống kê doanh thu chưa lọc riêng đơn đã `PAID`.
- **Cách đã sửa:** Thiết lập ma trận chuyển trạng thái hợp lệ `ALLOWED_ORDER_TRANSITIONS` (`CANCELLED` và `RETURNED` là trạng thái kết thúc, không thể quay ngược), gỡ bỏ hành vi tự gán `UNPAID -> PAID`, bổ sung tham số xác nhận thu tiền tường minh cho riêng đơn `COD` khi bàn giao và sửa `computeDashboardStats` chỉ cộng doanh thu của đơn không bị hủy có `paymentStatus = PAID`.
- **File thay đổi:** `CommerceService.java`, `AdminUiController.java`, `admin/orders/list.jsp`.
- **Test đã thêm:** `CommerceBugfixUnitAndValidationTest.orderStateMachineAndRevenueBlockInvalidTransitionsAndUnpaidAutoPaid`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-08: Tự động nhồi sản phẩm vào phiên mới và làm mất giỏ hàng khách vãng lai khi đăng nhập
- **Mô tả lỗi cũ:** Mở trình duyệt ẩn danh vào `/cart`, `/compare`, `/wishlist` đã thấy sẵn sản phẩm chưa từng chọn; đồng thời khách thêm hàng trước khi đăng nhập bị xóa sạch giỏ do `session.invalidate()`.
- **Nguyên nhân gốc:** Các hàm khởi tạo session trong `CommerceService` tự chèn dữ liệu mẫu khi session trống, và bước chống cố định phiên (`session.invalidate()`) trong `AuthController` chưa chụp lại dữ liệu giỏ hàng khách để chuyển sang session mới.
- **Cách đã sửa:** Đổi toàn bộ hàm khởi tạo session giỏ hàng, so sánh và wishlist sang tập rỗng mặc định; cài đặt `CommerceGuestCartMerger` chụp bản sao `GuestSessionSnapshot` trước khi hủy session cũ trong cả `AuthController` (đăng nhập mật khẩu + xác thực OTP) và `OAuth2AuthenticationSuccessHandler` (đăng nhập Google), khôi phục sang session mới và đồng bộ wishlist khách vào bảng `wishlist_items`; bổ sung giao diện trạng thái trống rõ ràng cho `product/compare-wishlist.jsp`.
- **File thay đổi:** `CommerceService.java`, `CommerceGuestCartMerger.java`, `AuthController.java`, `OAuth2AuthenticationSuccessHandler.java`, `product/compare-wishlist.jsp`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug08_startsWithEmptySessionAndPreservesGuestCartAndWishlistAcrossLogin`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm chứng HTTP phiên mới (`/cart` và `/compare` đều hiển thị trạng thái trống `0` sản phẩm).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-09: Quản trị viên tự khóa tài khoản của chính mình hoặc khóa `ADMIN` hoạt động cuối cùng
- **Mô tả lỗi cũ:** `POST /admin/users/{id}/toggle-status` cho phép `ADMIN` đang đăng nhập tự vô hiệu hóa chính mình hoặc khóa tài khoản `ADMIN` cuối cùng của hệ thống.
- **Nguyên nhân gốc:** `UserService.toggleUserEnabled` thiếu tham chiếu `actorUserId` và chưa kiểm tra số lượng `ADMIN` đang hoạt động dưới khóa cơ sở dữ liệu.
- **Cách đã sửa:** Truyền `currentUser.id()` vào `toggleUserEnabled`, chặn ngay nếu `targetId.equals(actorUserId)`, sử dụng `userRepository.findActiveAdminsForUpdate()` với `PESSIMISTIC_WRITE` để đảm bảo luôn còn ít nhất `1` quản trị viên đang hoạt động, và khi khóa một tài khoản thì tăng `tokenVersion` đồng thời thu hồi toàn bộ refresh token của người dùng đó.
- **File thay đổi:** `UserService.java`, `UserRepository.java`, `AdminUserController.java`, `admin/users/list.jsp`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug09_preventsAdminSelfLockAndLastActiveAdminLockout`, `CommerceConcurrencyTest.concurrentAdminDisableAttemptsAlwaysPreserveAtLeastOneActiveAdmin`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm chứng HTTP trực tiếp trên cổng `8095` (`PASS`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-10: Mã giảm giá hết hạn vẫn được áp dụng và thiếu kiểm tra biên giá trị tạo mới
- **Mô tả lỗi cũ:** Voucher có ngày hết hạn trong quá khứ (như `BLACKFRI` hạn `30/11/2026`) vẫn giảm giá thành công, và form quản trị cho phép tạo voucher phần trăm vượt `100%` hoặc ngày sai định dạng.
- **Nguyên nhân gốc:** `Voucher.calculateDiscount` chưa đối chiếu `expiryLabel` với ngày hiện tại, và `createVoucher` chưa kiểm tra miền giá trị theo loại giảm giá.
- **Cách đã sửa:** Bổ sung hàm phân tích ngày nghiêm ngặt (`ResolverStyle.STRICT`) hỗ trợ `dd/MM/uuuu` và `uuuu-MM-dd` theo múi giờ `Asia/Ho_Chi_Minh` trong `Voucher.java`; trả mức giảm `0` ngay khi `isExpired()`; trong `createVoucher`, bắt buộc giá trị giảm dương, giới hạn `1..100` cho loại `PERCENT`, không âm cho `minOrderValue`, `usageLimit >= 1` và không nhận ngày hết hạn đã qua.
- **File thay đổi:** `Voucher.java`, `CommerceService.java`, `AdminUiController.java`.
- **Test đã thêm:** `CommerceBugfixUnitAndValidationTest.voucherExpiryAndBoundsRejectExpiredOver100PercentNegativeAndMalformedDates`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-11: `ACCESS_TOKEN` JWT vẫn còn hiệu lực sau khi đăng xuất, đổi mật khẩu hoặc khóa tài khoản
- **Mô tả lỗi cũ:** Do chỉ xóa cookie phía trình duyệt khi `/auth/logout` mà không có phiên bản token phía server, một chuỗi `ACCESS_TOKEN` đã sao lưu trước đó vẫn truy cập được các trang bảo vệ cho tới khi hết hạn tự nhiên.
- **Nguyên nhân gốc:** JWT không mang số phiên bản gắn với trạng thái bảo mật hiện hành của người dùng trong bảng `users`.
- **Cách đã sửa:** Thêm cột `token_version INT NOT NULL DEFAULT 0` trong migration `V4`, đưa claim `tv` vào `JwtService.generateAccessToken`, đối chiếu `principal.tokenVersion() == user.getTokenVersion()` cùng trạng thái `enabled`/khóa tạm trong `JwtAuthenticationFilter`, và tự động tăng `tokenVersion` khi đăng xuất (`/auth/logout`), đổi mật khẩu, đặt lại mật khẩu hoặc bị quản trị viên khóa tài khoản (cấp lại cookie mới cho phiên hiện tại khi người dùng tự đổi mật khẩu).
- **File thay đổi:** `V4__security_and_commerce_constraints.sql`, `User.java`, `UserPrincipal.java`, `JwtService.java`, `JwtAuthenticationFilter.java`, `AuthController.java`, `UserService.java`, `UserController.java`, `PasswordResetService.java`, `UserControllerTest.java`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug11_revokesAccessTokenImmediatelyUponLogoutWithoutAffectingOtherUsers`, cập nhật `UserControllerTest`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm chứng phát lại JWT cũ sau `/auth/logout` trên cổng `8095` (`302 /auth/login`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-12: Lỗ hổng CSV Formula Injection khi xuất báo cáo và nguy cơ XSS tên khách ở `/admin/chat`
- **Mô tả lỗi cũ:** Tên khách hàng bắt đầu bằng ký tự công thức (`=`, `+`, `-`, `@`) được ghi nguyên văn vào tệp `/admin/dashboard/export.csv`, và trang `/admin/chat` in trực tiếp `${msg.customerName}` không qua thẻ thoát HTML.
- **Nguyên nhân gốc:** Hàm tạo CSV nối chuỗi thủ công chưa trung hòa ký tự điều khiển công thức bảng tính và thiếu `<c:out>` tại một vị trí hiển thị tên người gửi chat.
- **Cách đã sửa:** Cài đặt `CommerceService.escapeCsvField` tự động thêm dấu nháy đơn dẫn đầu (`'`) khi giá trị bắt đầu bằng `=`, `+`, `-`, `@`, `\t`, `\r` (kể cả sau khoảng trắng đầu dòng) và bọc dấu ngoặc kép theo chuẩn RFC 4180; bọc `<c:out value="${msg.customerName}"/>` và các trường dữ liệu người dùng liên quan trong `admin/support/chat.jsp`.
- **File thay đổi:** `CommerceService.java`, `admin/support/chat.jsp`.
- **Test đã thêm:** `CommerceBugfixUnitAndValidationTest.csvEscapingNeutralizesFormulaPayloadsAndQuotesCommasAndNewlines`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-13: Thiếu kiểm tra định dạng SĐT/email ở backend, địa chỉ giao hàng rỗng và SĐT giả gán cứng ở `/checkout`
- **Mô tả lỗi cũ:** Backend chấp nhận số điện thoại chứa chữ cái hoặc độ dài tùy ý, email sai cú pháp, đơn giao tận nơi (`DELIVERY`) bỏ trống địa chỉ, còn `checkout.jsp` điền sẵn số điện thoại giả `0901000004` cùng liên kết bước 3 trỏ thẳng tới `/order/success`.
- **Nguyên nhân gốc:** Thiếu bộ kiểm tra dữ liệu đầu vào tập trung ở backend và còn sót giá trị mẫu trong tệp JSP thanh toán.
- **Cách đã sửa:** Tạo `ValidationUtils` kiểm tra email và chuẩn hóa/kiểm tra số điện thoại Việt Nam (`10` hoặc `11` chữ số bắt đầu bằng `0`), áp dụng thống nhất tại `CommerceService.placeOrder`, `AuthController.registerSendOtp` và `AddressService`; bắt buộc nhập `shippingAddress` khi chọn `DELIVERY`; nạp số điện thoại và địa chỉ mặc định thật của người dùng từ `StorefrontUiController.checkout` sang `order/checkout.jsp` và đổi bước 3 trên thanh tiến trình thành nhãn văn bản không gắn liên kết tắt.
- **File thay đổi:** `ValidationUtils.java`, `CommerceService.java`, `AuthController.java`, `AddressService.java`, `StorefrontUiController.java`, `order/checkout.jsp`.
- **Test đã thêm:** `CommerceBugfixUnitAndValidationTest.validationUtilsAndPlaceOrderRejectInvalidPhoneEmailAndBlankDeliveryAddress`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm tra DOM trang `/checkout` trên Chrome (`PASS`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-14: Gửi sai kiểu tham số gây lỗi HTTP `500` và truy cập slug sản phẩm không tồn tại vẫn trả HTTP `200`
- **Mô tả lỗi cũ:** Gửi `productId=abc` vào `/cart/add` hoặc thiếu tham số bắt buộc bị rơi vào nhánh lỗi tổng quát HTTP `500`, còn truy cập `/products/slug-khong-ton-tai` vẫn trả HTTP `200` bằng cách hiển thị đại sản phẩm đầu tiên trong danh mục.
- **Nguyên nhân gốc:** `GlobalExceptionHandler` chưa bắt riêng nhóm ngoại lệ ràng buộc tham số request của Spring MVC, và `CommerceService.findProductBySlug` dùng nhánh dự phòng `.or(() -> findFirst())`.
- **Cách đã sửa:** Thêm `@ExceptionHandler` cho `MethodArgumentTypeMismatchException`, `MissingServletRequestParameterException` và `ServletRequestBindingException` trong `GlobalExceptionHandler` trả mã HTTP `400` kèm trang [400.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/error/400.jsp) (hoặc JSON `400` cho `/api/*`); bỏ fallback trong `findProductBySlug` và trả mã HTTP `404` kèm trang `error/404` trong `StorefrontUiController` khi không tìm thấy sản phẩm.
- **File thay đổi:** `GlobalExceptionHandler.java`, `400.jsp`, `CommerceService.java`, `StorefrontUiController.java`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug14_bug16_bug17_enforcesHttp400And404SecurityHeadersAndStaticTailwindBundle`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm chứng HTTP trên cổng `8095` (`badParam=400, badSlug=404`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-15: Vi phạm khả năng tiếp cận WCAG 2.2 AA trên biểu mẫu, nút bấm, thứ bậc tiêu đề và hộp thoại hỗ trợ
- **Mô tả lỗi cũ:** Quét DOM trên `24` trang phát hiện `33` trường nhập liệu chưa gắn nhãn lập trình, `9` nút tương tác thiếu tên đọc màn hình, các nút `×` / `Xóa` / `Lưu mua sau` nhỏ hơn `24x24px`, nhảy cấp tiêu đề `h1 -> h3` do thẻ `<h3>` ẩn trong modal xác nhận và hộp hỗ trợ `.u450` không đóng khi nhấn phím `Escape`.
- **Nguyên nhân gốc:** Nhiều thẻ `<label>` đặt cạnh `<input>` nhưng thiếu cặp `for`/`id` hoặc thẻ bọc ngoài, các nút phụ dùng `p-0` không có chiều cao tối thiểu và thành phần `.u450` trong `lucian-components.js` chưa cài đặt trình xử lý bàn phím `Escape`/`Tab`.
- **Cách đã sửa:** Liên kết nhãn đầy đủ (`label` bọc ngoài, `for`/`id` hoặc `aria-label`) trên toàn bộ JSP cửa hàng và quản trị; bổ sung `aria-label` cho nút ảnh thu nhỏ sản phẩm và cột biểu đồ doanh thu (ẩn `display: none` các cột `.u095-b.off` không dùng); nâng kích thước vùng chạm các nút phụ lên tối thiểu `28x28px`; đổi tiêu đề modal `#ux-confirm-backdrop` sang `<p class="u436-title">` để giữ mạch thứ bậc tiêu đề; thêm xử lý đóng bằng `Escape`, bẫy tiêu điểm `Tab` và trả tiêu điểm về nút `.u450-open` trong `lucian-components.js`.
- **File thay đổi:** `admin.jsp`, `lucian-components.js`, `lucian-components.css` và `12` tệp JSP trong `product/`, `cart/`, `order/`, `admin/`.
- **Test đã thêm:** Quét tự động DOM trên toàn bộ `24` trang trong kịch bản CDP hậu sửa lỗi.
- **Lệnh và kết quả kiểm chứng:** Chạy Chrome `158` trên cổng `8095`: `unlabeled=0`, `unnamed=0`, `undersized=0`, `headingSkips=0`, nhấn `Escape` đóng hộp hỗ trợ (`afterEscExpanded="false"`) và trả tiêu điểm (`focusRestoredToFab=true`).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-16: Thiếu header bảo mật `Content-Security-Policy`, `Permissions-Policy` và cấu hình thừa route ảo trong `SecurityConfig`
- **Mô tả lỗi cũ:** Phản hồi HTTP thiếu `Content-Security-Policy` và `Permissions-Policy`; `SecurityConfig` khai báo các đường dẫn API không tồn tại (`/api/payments/vnpay/ipn`, `/api/cart/**`, `/api/vouchers/preview`) và kết thúc bằng `.anyRequest().permitAll()`.
- **Nguyên nhân gốc:** Cấu hình bảo mật giữ lại các mẫu đường dẫn dự kiến từ giai đoạn thiết kế ban đầu và chưa khóa mặc định ở cuối chuỗi lọc.
- **Cách đã sửa:** Bổ sung `Content-Security-Policy` và `Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()`, chặn truy cập trực tiếp `/WEB-INF/**` với mã `403`, xóa toàn bộ đường dẫn ảo không tồn tại, liệt kê tường minh các route công khai thực tế và đặt `.anyRequest().authenticated()` làm chốt chặn cuối cùng (vẫn cho phép các đường dẫn `GET` không khớp bất kỳ controller nào đi tới `DispatcherServlet` để trả về mã `404` chuẩn xác).
- **File thay đổi:** `SecurityConfig.java`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug14_bug16_bug17_enforcesHttp400And404SecurityHeadersAndStaticTailwindBundle`, kiểm tra hồi quy `SiteMeshConfigTest`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm chứng HTTP + Chrome DevTools (`CSP=true`, `0` lỗi vi phạm CSP trên cả `24` trang).
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-17: Tải trình biên dịch `cdn.tailwindcss.com` (`126,8 KB` JS) trực tiếp trên trình duyệt ở mọi trang
- **Mô tả lỗi cũ:** Cả `3` tệp decorator (`web.jsp`, `admin.jsp`, `auth.jsp`) đều nhúng `<script src="https://cdn.tailwindcss.com">`, gây cảnh báo Console trên `24/24` trang, tốn băng thông JS trên luồng chính và phụ thuộc mạng bên ngoài.
- **Nguyên nhân gốc:** Chưa đóng gói cấu hình Tailwind thành tệp CSS tĩnh nội bộ.
- **Cách đã sửa:** Biên dịch và nén toàn bộ utility class từ cấu hình màu sắc, phông chữ và đường dẫn quét `./src/main/webapp/**/*.{jsp,js,html}` bằng Tailwind CSS `v3.4.17` ra tệp tĩnh `/assets/css/tailwind.min.css` (`29.248 bytes`), sau đó thay thế thẻ script CDN trong cả `3` decorator bằng `<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/tailwind.min.css?v=6.1">`.
- **File thay đổi:** `tailwind.min.css`, `web.jsp`, `admin.jsp`, `auth.jsp`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug14_bug16_bug17_enforcesHttp400And404SecurityHeadersAndStaticTailwindBundle` và kiểm tra Network/Console trên Chrome `158` + Edge `158`.
- **Lệnh và kết quả kiểm chứng:** `cdnReqs=0`, `cdnWarns=0`, `bodyDisplay="flex"` trên cả Chrome và Edge.
- **Trạng thái cuối cùng:** `FIXED`.

### BUG-18: Form phản hồi `/admin/chat` gán cứng 3 hội thoại cố định và trang `/orders` của nhân viên hiển thị lẫn đơn khách hàng
- **Mô tả lỗi cũ:** Thẻ `<select name="threadCode">` tại `/admin/chat` chỉ chứa 3 mục tĩnh `CH-101..CH-103`, không đồng bộ tên khách/sản phẩm của hội thoại; đồng thời `listCustomerOrders` trả về toàn bộ đơn hàng hệ thống khi tài khoản `STAFF` hoặc `ADMIN` chưa tự mua đơn cá nhân nào.
- **Nguyên nhân gốc:** Gán cứng tùy chọn trong `admin/support/chat.jsp` và viết nhánh fallback lấy toàn bộ đơn hàng cho vai trò nội bộ ngay trong hàm xem đơn cá nhân `/orders`.
- **Cách đã sửa:** Sửa `listCustomerOrders` chỉ trả về `orderRepository.findByUserIdOrderByCreatedAtDescIdDesc(user.id())` cho mọi tài khoản (quản lý đơn hệ thống thực hiện riêng tại `/admin/orders`); bổ sung `listManageableSupportThreads` và `replySupportThread` trong `CommerceService` để kết xuất danh sách hội thoại thực tế từ DB (lọc theo chi nhánh của `STAFF`) và tự động kế thừa đúng `storeId`, `customerName`, `productRef` của hội thoại được trả lời.
- **File thay đổi:** `CommerceService.java`, `AdminUiController.java`, `admin/support/chat.jsp`.
- **Test đã thêm:** `SecurityAndRbacRegressionTest.bug02_bug18_enforcesStrictBranchIsolationForStaffOnAllReadsWritesCsvAndPersonalOrders`.
- **Lệnh và kết quả kiểm chứng:** `.\mvnw.cmd clean verify` (`PASS`) và kiểm chứng HTTP với `staff.hn@techcommerce.store` (`GET /orders` hiển thị trạng thái trống cá nhân).
- **Trạng thái cuối cùng:** `FIXED`.

---

## 6. Báo cáo kiểm thử tổng hợp (Test report)

### 6.1. Kiểm thử tự động Maven (Unit, Integration, Security & Concurrency)

Lệnh thực thi: `.\mvnw.cmd clean verify`

- **Tổng số lớp test:** `20` lớp (`17` lớp hiện có + `3` lớp viết mới)
- **Tổng số ca kiểm thử JUnit:** `63` (`Passed: 63`, `Failed: 0`, `Errors: 0`, `Skipped: 0`)
- **Thời gian chạy:** `~40,6 giây` (gồm cả đóng gói `target/techcommerce.war` và báo cáo JaCoCo)

| Nhóm kiểm thử | Lớp tiêu biểu | Số test | Kết quả |
|---|---|---|---|
| Kiểm thử đơn vị & ràng buộc dữ liệu mới | `CommerceBugfixUnitAndValidationTest` | `7` | `7/7 PASS` |
| Kiểm thử hồi quy bảo mật & phân quyền mới | `SecurityAndRbacRegressionTest` | `7` | `7/7 PASS` |
| Kiểm thử đồng thời đa luồng (`CountDownLatch`) mới | `CommerceConcurrencyTest` | `4` | `4/4 PASS` |
| Xác thực, OTP, OAuth2, JWT, đặt lại mật khẩu & sổ địa chỉ | `AuthFlowIntegrationTest`, `OAuth2SuccessHandlerTest`, `RegistrationFlowTest`, `PasswordResetFlowTest`, `UserControllerTest`, `AddressServiceTest`, `AdminUserControllerTest`, `UserManagementServiceTest`, `SecurityAccessControlTest` | `26` | `26/26 PASS` |
| Tuyến giao diện, cửa hàng, SiteMesh, Email & Seeder | `UiRoutesControllerTest`, `StoreControllerTest`, `SiteMeshConfigTest`, `HealthControllerTest`, `DevOpsAndSeederTest`, `EmailServiceTest` | `19` | `19/19 PASS` |

### 6.2. Kiểm thử API, trình duyệt thực tế, Responsive 7 màn hình, Giao diện Sáng/Tối và Accessibility

Server kiểm thử cô lập được khởi chạy trên cổng `8095` với `SPRING_PROFILES_ACTIVE=test`, `APP_SEED_DEMO_DATA=true` và cơ sở dữ liệu H2 in-memory sạch (tự động tắt tiến trình con sau khi thu thập kết quả).

1. **Google Chrome `158` (`24` tuyến đường công khai, khách hàng và quản trị):**
   - `0` lỗi Console (`consoleErrors = 0`), `0` ngoại lệ JavaScript (`jsExceptions = 0`), `0` vi phạm `Content-Security-Policy`.
   - `0` request mạng tới `cdn.tailwindcss.com`, `0` cảnh báo Tailwind trên Console.
   - Bấm thực tế nút `"Duyệt đổi trả / Hoàn kho"` tại `/admin/returns` trả HTTP `200`, chuyển trạng thái sang đã duyệt/hoàn kho sạch lỗi.
2. **Kiểm tra khả năng tiếp cận (WCAG 2.2 AA) trên `24` trang:**
   - Ô nhập liệu thiếu nhãn (`unlabeledInputs`): giảm từ `33` xuống `0`.
   - Nút/liên kết thiếu tên truy cập (`unnamedInteractive`): giảm từ `9` xuống `0`.
   - Mục tiêu tương tác nhỏ hơn `24x24px` (`undersizedTargets`): giảm xuống `0`.
   - Nhảy cấp tiêu đề (`headingOrderSkips`): giảm xuống `0`.
   - Hộp thoại hỗ trợ `.u450`: nhấn phím `Escape` đóng hộp thoại ngay (`aria-expanded="false"`), bẫy vòng tiêu điểm `Tab` khi mở và trả tiêu điểm về nút `.u450-open` khi đóng.
3. **Ma trận Responsive trên `7` kích thước khung nhìn (`320x568`, `375x812`, `430x932`, `768x1024`, `1366x768`, `1440x900`, `1920x1080`):**
   - Kiểm tra `42` tổ hợp trang và kích thước màn hình (`6` tuyến đại diện x `7` khung nhìn): `0/42` trường hợp bị tràn ngang (`overflowPx = 0`).
4. **Chế độ giao diện Sáng / Tối (Light / Dark mode):**
   - Nút chuyển chủ đề `.u447-b` cập nhật lớp `html.dark` và khóa `localStorage['tc-theme']`, giữ nguyên chủ đề khi chuyển trang từ `/` sang `/products` và không phát sinh lỗi vỡ nền chữ.
5. **Tương thích trình duyệt chéo trên Microsoft Edge `158`:**
   - Kiểm tra `8` tổ hợp trên khung nhìn `320x568` và `1440x900` tại `/`, `/products`, `/cart`, `/auth/login`: `0` tràn ngang, bố cục `flex` hiển thị đúng và `0` lỗi Console.

---

## 7. Các hạng mục bị chặn bởi môi trường và rủi ro còn lại (Remaining risks)

1. **Các tích hợp bên ngoài ghi nhận trạng thái Blocked trong môi trường kiểm thử cô lập:**
   - **Đăng nhập Google OAuth2 trực tiếp với máy chủ Google:** Môi trường test nội bộ không nạp cặp `GOOGLE_CLIENT_ID` và `GOOGLE_CLIENT_SECRET` thật; luồng xử lý thành công, từ chối email chưa xác minh và gộp giỏ hàng khách đã được kiểm chứng tự động qua `OAuth2SuccessHandlerTest`.
   - **Cổng thanh toán VNPay Sandbox từ xa và IPN server-to-server:** Đã hoàn thiện và kiểm chứng bộ xác thực chữ ký `HmacSHA512` tại `/payments/vnpay/return`, nhưng ứng dụng chưa cấu hình tài khoản merchant thật để chuyển hướng trình duyệt sang `sandbox.vnpayment.vn`. Trước khi mở thanh toán thật trên production, cần khai báo `VNPAY_TMN_CODE`, `VNPAY_HASH_SECRET` thực tế trong biến môi trường và nối bước tạo URL thanh toán ký số tại `StorefrontUiController.submitCheckout`.
   - **Máy chủ gửi thư SMTP bên ngoài:** Trong profile `test`, `EmailService` lưu thư vào bộ nhớ đệm nội bộ để kiểm thử OTP và khôi phục mật khẩu mà không gửi thư ra internet.
   - **Trình duyệt Firefox (Gecko) và Safari (WebKit):** Máy trạm Windows hiện tại chỉ cài đặt Google Chrome và Microsoft Edge. Khuyến nghị bổ sung job Playwright đa trình duyệt (`chromium`, `firefox`, `webkit`) trên GitHub Actions CI.
2. **Lưu ý vận hành khi triển khai và phát triển tiếp:**
   - **Biên dịch lại CSS tĩnh khi thêm class Tailwind mới:** Vì dự án đã chuyển từ Play CDN sang tệp tĩnh `/assets/css/tailwind.min.css`, mỗi khi thêm lớp tiện ích Tailwind mới chưa từng xuất hiện trong các tệp JSP/JS, lập trình viên cần chạy lại lệnh `npx tailwindcss@3.4.17` để cập nhật tệp tĩnh (hoặc tích hợp `frontend-maven-plugin` vào `pom.xml`).
   - **Migration Flyway `V4` trên PostgreSQL 16:** Tệp `V4__security_and_commerce_constraints.sql` chỉ thêm cột có giá trị mặc định không null (`DEFAULT 0`, `DEFAULT FALSE`) và chỉ mục mới, an toàn cho dữ liệu hiện có nhưng vẫn nên sao lưu nhanh PostgreSQL trước khi chạy bản cập nhật đầu tiên trên máy chủ.

---

## 8. Kết luận và khuyến nghị phát hành (Final recommendation)

- **Đánh giá xuất xưởng:** **PASS WITH WARNINGS**
- **Cơ sở kết luận:**
  1. Toàn bộ `18/18` lỗi (`BUG-01` đến `BUG-18`), bao gồm cả `4` lỗi `Critical` và `5` lỗi `High`, đã được xử lý tại nguyên nhân gốc và xác minh đạt `FIXED` qua cả bộ kiểm thử tự động (`63/63 PASS`) lẫn kiểm thử thực tế trên trình duyệt và API (`17/17 PASS`), không phát sinh lỗi hồi quy.
  2. Gói triển khai `target/techcommerce.war` được đóng gói sạch trên nhánh làm việc `fix/full-qa-bugfix` mà không làm ảnh hưởng tới nhánh `develop` hay hệ thống production đang chạy.
  3. Mức cảnh báo (`WITH WARNINGS`) chỉ áp dụng cho các dịch vụ phụ thuộc môi trường bên ngoài chưa nối khóa thật trong phiên kiểm thử cục bộ (Google OAuth2 thật, tài khoản cổng VNPay Sandbox/Production, SMTP thật và kiểm thử trên engine Firefox/Safari). Sau khi cấu hình biến môi trường `VNPAY_HASH_SECRET` trên môi trường staging và chạy kiểm tra khói (smoke test) các tích hợp ngoài này, bản sửa lỗi đủ điều kiện gộp nhánh và triển khai.
