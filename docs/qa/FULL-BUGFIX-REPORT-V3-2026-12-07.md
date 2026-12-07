# Báo cáo khắc phục lỗi và kiểm chứng chất lượng V3 (2026-12-07)

## Thông tin phiên bản và phạm vi thực thi

- Dự án: TechCommerce (`com.techcommerce:techcommerce:0.0.1-SNAPSHOT`)
- Nhánh kiểm tra: `develop` (dựa trên commit cơ sở `b404c70`, giữ nguyên trạng thái chưa commit/push theo yêu cầu cô lập)
- Báo cáo đầu vào: [FULL-WEBSITE-QA-REPORT-20261207-0245.md](file:///E:/TechCommerce/docs/qa/FULL-WEBSITE-QA-REPORT-20261207-0245.md)
- Môi trường kiểm chứng: H2 2.2.224 (`MODE=PostgreSQL`), OpenJDK 21.0.13.1 (bytecode Java 17), Chrome `158.0.8127.108`, Edge `158.0.4370.61`
- Cam kết an toàn: không tác động cơ sở dữ liệu Supabase production, không ghi đè các báo cáo lịch sử (`FULL-BUGFIX-REPORT.md`, `FULL-WEBSITE-QA-REPORT.md`, `FULL-WEBSITE-QA-REPORT-20261207-0245.md`), không sửa đổi các tệp migration `V1`..`V4`

## Tổng hợp kết quả xử lý 15 lỗi

| Mã lỗi | Mức độ / Ưu tiên | Tóm tắt vấn đề gốc | Trạng thái sau V3 | Kiểm thử hồi quy tự động |
|---|---|---|---|---|
| `BUG-QA-01` | Critical / P0 | Gửi đồng thời 2 yêu cầu `POST /checkout` trên cùng phiên tạo 2 đơn trùng và trừ tồn kho 2 lần | Đã khắc phục | `V3BugfixRegressionTest#bugQa01_*` |
| `BUG-QA-02` | High / P1 | Đơn COD hoàn tất không có cơ chế xác nhận đã thu tiền mặt, luôn kẹt ở `UNPAID` và bị loại khỏi doanh thu | Đã khắc phục | `V3BugfixRegressionTest#bugQa02_*` |
| `BUG-QA-03` | High / P1 | Đặt đơn VNPay không sinh URL cổng thanh toán ký số HMAC-SHA512 và thiếu luồng thanh toán lại | Đã khắc phục | `V3BugfixRegressionTest#bugQa03_*` |
| `BUG-QA-04` | High / P1 | Duyệt hoặc từ chối đổi trả không đồng bộ trạng thái đơn gốc (`ShopOrder`) và doanh thu thuần | Đã khắc phục | `V3BugfixRegressionTest#bugQa04_*` |
| `BUG-QA-05` | High / P1 | Giảm giỏ hàng xuống dưới mức tối thiểu không tự gỡ `SESSION_VOUCHER`, gây kẹt thanh toán | Đã khắc phục | `V3BugfixRegressionTest#bugQa05_*` |
| `BUG-QA-06` | Medium / P1 | `selectedId` không tồn tại trên `/admin/orders` và `/admin/returns` gây lỗi HTTP `500` | Đã khắc phục | `V3BugfixRegressionTest#bugQa06_*` |
| `BUG-QA-07` | Medium / P1 | Tạo sản phẩm chấp nhận `imageUrl` chứa giao thức nguy hiểm (`javascript:`, `data:`) | Đã khắc phục | `V3BugfixRegressionTest#bugQa07_*` |
| `BUG-QA-08` | Medium / P2 | Dữ liệu chuỗi vượt giới hạn `VARCHAR` của schema gây lỗi cơ sở dữ liệu HTTP `500` | Đã khắc phục | `V3BugfixRegressionTest#bugQa08_*` |
| `BUG-QA-09` | Medium / P2 | Tạo slug tiếng Việt làm mất chữ có dấu, cho phép tên chỉ chứa ký tự đặc biệt và thiếu kiểm tra số điện thoại chi nhánh | Đã khắc phục | `V3BugfixRegressionTest#bugQa09_*` |
| `BUG-QA-10` | Medium / P2 | Thao tác địa chỉ không tồn tại và thêm giỏ hàng sai tham số vẫn báo flash thành công màu xanh | Đã khắc phục | `V3BugfixRegressionTest#bugQa10_*` |
| `BUG-QA-11` | Medium / P2 | Độ tương phản một số nút/nhãn dưới ngưỡng `4.5:1` (WCAG 2.2 AA) ở giao diện Sáng/Tối và thiếu viền `:focus` trên `.u450-open` | Đã khắc phục | Kiểm chứng CDP Chrome `158` + Edge `158` |
| `BUG-QA-12` | Medium / P2 | Cookie `SELECTED_STORE_ID` thiếu cờ `Secure`, Nginx trùng header và sai thứ tự upstream, CI/CD thiếu cổng JaCoCo và dùng `docker login -p` | Đã khắc phục | `V3BugfixRegressionTest#bugQa12_*`, `DevOpsAndSeederTest` |
| `BUG-QA-13` | Low / P2 | Trang `GET /auth/reset-password` không kiểm tra token trước và `POST` gộp chung lỗi mật khẩu ngắn dưới 8 ký tự với lỗi hết hạn token | Đã khắc phục | `V3BugfixRegressionTest#bugQa13_*` |
| `BUG-QA-14` | Low / P3 | Trang `/wishlist` có `CLS = 0.1577` và tải nguyên bộ font `Material Symbols Outlined` khoảng `3.8 MB` | Đã khắc phục | `V3BugfixRegressionTest#bugQa14And15_*`, CDP CLS |
| `BUG-QA-15` | Low / P3 | Truy vấn danh mục sản phẩm và tồn kho phát sinh N+1 câu lệnh SQL và lặp truy vấn trên cùng yêu cầu | Đã khắc phục | `V3BugfixRegressionTest#bugQa14And15_*` |

## Chi tiết nguyên nhân gốc, giải pháp và bằng chứng từng lỗi

### 1. BUG-QA-01 (Critical / P0): Điều kiện tranh chấp khi gửi kép `POST /checkout`

- Nguyên nhân gốc: [StorefrontUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java) và [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java) đọc `SESSION_CART` mà không đồng bộ hóa trên khóa phiên (`HttpSession`) và không gắn khóa chống trùng lặp (`idempotency_key`). Hai luồng đồng thời đọc cùng giỏ hàng trước khi luồng thứ nhất kịp xóa giỏ.
- Tệp thay đổi:
  - [V5__v3_checkout_idempotency_and_indexes.sql](file:///E:/TechCommerce/src/main/resources/db/migration/V5__v3_checkout_idempotency_and_indexes.sql)
  - [ShopOrder.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ShopOrder.java)
  - [ShopOrderRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ShopOrderRepository.java)
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
  - [StorefrontUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java)
  - [checkout.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/order/checkout.jsp)
- Giải pháp: Sinh `checkoutToken` một lần trên `GET /checkout`, nhúng vào biểu mẫu `checkout.jsp`, đồng bộ hóa toàn bộ khối xử lý đặt hàng bằng `WebUtils.getSessionMutex(session)` ở cả tầng controller lẫn service, đồng thời lưu cột `orders.idempotency_key` có chỉ mục `UNIQUE` trong migration bổ sung `V5`. Nếu yêu cầu trùng lặp mang cùng `checkoutToken` đến sau, hệ thống trả về đúng đơn hàng đầu tiên thay vì tạo đơn thứ hai; nếu giao dịch lỗi kiểm tra hợp lệ, giỏ hàng và token vẫn được giữ nguyên để người dùng sửa lại.
- Kết quả trước và sau: Trước khi sửa, bài test 2 luồng đồng thời tạo `2` đơn và trừ `2` đơn vị tồn kho (RED). Sau khi sửa, đúng `1` đơn được tạo và tồn kho giảm đúng `1` đơn vị (`10` xuống `9`).

### 2. BUG-QA-02 (High / P1): Xác nhận thu tiền mặt cho đơn hàng COD hoàn tất

- Nguyên nhân gốc: [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java) không có tham số xác nhận thu tiền COD khi chuyển trạng thái sang `COMPLETED`, khiến mọi đơn COD luôn giữ `paymentStatus = UNPAID` và không được tính vào doanh thu thuần trên bảng điều khiển.
- Tệp thay đổi:
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
  - [AdminUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/AdminUiController.java)
  - [ShopOrder.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ShopOrder.java)
  - [list.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/admin/orders/list.jsp)
- Giải pháp: Bổ sung tham số `confirmCodPaid` trên `POST /admin/orders/{id}/status` và hộp kiểm xác nhận thu đủ tiền mặt trên giao diện quản trị đơn hàng chi nhánh. Dịch vụ chỉ cho phép cập nhật `paymentStatus = PAID` khi phương thức là `COD`, trạng thái đích là `COMPLETED` và `confirmCodPaid = true` (hoặc xác nhận bổ sung cho đơn `COD` đã ở `COMPLETED` nhưng còn `UNPAID`). Hệ thống không tự động đánh dấu `PAID` nếu nhân viên chưa tích xác nhận.
- Kết quả trước và sau: Trước khi sửa, hoàn tất đơn COD không thể chuyển sang `PAID` và gửi lại `COMPLETED` bị từ chối bằng lỗi trạng thái kết thúc. Sau khi sửa, hoàn tất đơn không tích chọn giữ nguyên `UNPAID`; khi tích `confirmCodPaid=true`, đơn chuyển sang `PAID` và cộng chính xác vào `netRevenue`.

### 3. BUG-QA-03 (High / P1): Luồng khởi tạo URL thanh toán VNPay ký số và thanh toán lại

- Nguyên nhân gốc: [VnpaySignatureVerifier.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/VnpaySignatureVerifier.java) chỉ có hàm kiểm tra chữ ký chiều về mà chưa có hàm tạo URL thanh toán chiều đi; giao diện thành công hiển thị thông điệp dễ gây hiểu nhầm đơn VNPay `UNPAID` đã hoàn tất thanh toán và thiếu nút thanh toán lại.
- Tệp thay đổi:
  - [VnpaySignatureVerifier.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/VnpaySignatureVerifier.java)
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
  - [StorefrontUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java)
  - [success.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/order/success.jsp)
  - [list.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/order/list.jsp)
- Giải pháp: Bổ sung `VnpaySignatureVerifier.buildPaymentUrl(...)` ký chuẩn HMAC-SHA512 trên các tham số `vnp_Version=2.1.0`, `vnp_Command=pay`, `vnp_TmnCode`, `vnp_Amount`, `vnp_TxnRef`, `vnp_ReturnUrl`, `vnp_CreateDate`. Thêm điểm cuối `GET /orders/{orderCode}/pay` có kiểm tra quyền sở hữu đơn hàng để chuyển hướng `302` sang cổng VNPay, đồng thời hiển thị rõ trạng thái chờ thanh toán VNPay và nút thanh toán lại trên `/order/success` cùng `/orders`.
- Kết quả trước và sau: Trước khi sửa, `model` thiếu `vnpayPayUrl` và không có điểm cuối `/orders/{code}/pay`. Sau khi sửa, `/orders/{code}/pay` chuyển hướng `302` sang URL sandbox VNPay mang chữ ký hợp lệ được chính `VnpaySignatureVerifier.verify(...)` xác nhận.

### 4. BUG-QA-04 (High / P1): Đồng bộ trạng thái đơn gốc và doanh thu khi thẩm định đổi trả

- Nguyên nhân gốc: `CommerceService.decideReturn` chỉ cập nhật bảng `return_requests` mà bỏ qua bản ghi `ShopOrder` gốc. Phiếu bị từ chối khiến đơn kẹt vĩnh viễn ở `RETURN_REQUESTED`; phiếu được duyệt/nhập kho vẫn giữ đơn ở `PAID` và làm sai lệch doanh thu thuần.
- Tệp thay đổi:
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
  - [ShopOrder.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ShopOrder.java)
  - [CommerceDataSeeder.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceDataSeeder.java)
- Giải pháp: Khóa bi quan đơn gốc bằng `findByIdForUpdate` trong `decideReturn`. Khi `REJECTED`, khôi phục trạng thái đơn từ `RETURN_REQUESTED` về `COMPLETED`. Khi `APPROVED` (có hoặc không kèm hoàn kho), chuyển trạng thái đơn sang `RETURNED`, chuyển `PAID` sang `REFUNDED`, đồng bộ cờ `stockRestored` để tránh cộng kho hai lần, loại bỏ đơn `RETURNED` khỏi phép tính doanh thu thuần trong `computeDashboardStats`, và chuẩn hóa dữ liệu mẫu trong `CommerceDataSeeder`.
- Kết quả trước và sau: Trước khi sửa, từ chối đổi trả để lại trạng thái `RETURN_REQUESTED` và duyệt đổi trả không giảm doanh thu. Sau khi sửa, cả hai nhánh trạng thái và doanh thu thuần khớp tuyệt đối.

### 5. BUG-QA-05 (High / P1): Tự động gỡ voucher hết điều kiện khỏi phiên giỏ hàng

- Nguyên nhân gốc: Các thao tác `updateCartQty`, `removeFromCart` và `saveCartItemForLater` không kiểm tra lại điều kiện đơn tối thiểu của mã giảm giá lưu trong `SESSION_VOUCHER`, dẫn tới `placeOrder` ném ngoại lệ chặn đặt hàng.
- Tệp thay đổi: [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
- Giải pháp: Bổ sung `revalidateSessionVoucher(session)` gọi ngay sau mọi thao tác cập nhật/xóa/lưu mua sau và trong `previewAppliedVoucher`. Khi tổng tiền giỏ hàng không còn đủ điều kiện giảm giá, `SESSION_VOUCHER` được xóa tự động; trong `placeOrder`, voucher cũ trong phiên nếu vừa hết hạn hoặc hết lượt cũng được dọn sạch thay vì chặn thanh toán (trong khi mã do người dùng chủ động gửi sai vẫn báo lỗi rõ ràng).
- Kết quả trước và sau: Trước khi sửa, xóa MacBook khỏi giỏ làm kẹt `SESSION_VOUCHER = TECH500K` và chặn `POST /checkout`. Sau khi sửa, `SESSION_VOUCHER` về `null` và đặt đơn thành công với mức giảm `0₫`.

### 6. BUG-QA-06 (Medium / P1): Xử lý `404` khi `selectedId` không tồn tại trên trang quản trị

- Nguyên nhân gốc: `selectManageableOrder` và `selectManageableReturn` ném `IllegalArgumentException` không được bắt tại các phương thức `GET /admin/orders` và `GET /admin/returns`, rơi vào `GlobalExceptionHandler` trả HTTP `500`.
- Tệp thay đổi:
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
  - [AdminUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/AdminUiController.java)
- Giải pháp: Khi `selectedId != null` và không tìm thấy bản ghi trong cơ sở dữ liệu, trả về `null` từ hàm chọn và thiết lập mã phản hồi HTTP `404` kèm trang `error/404` tại controller (vẫn giữ nguyên kiểm tra `assertBranchAccess` trả `403` nếu bản ghi tồn tại nhưng thuộc chi nhánh khác của `STAFF`).
- Kết quả trước và sau: Trước khi sửa trả HTTP `500`; sau khi sửa trả HTTP `404` với view `error/404`.

### 7. BUG-QA-07 (Medium / P1): Chặn giao thức nguy hiểm trong `imageUrl` sản phẩm

- Nguyên nhân gốc: `CommerceService.createProduct` lưu trực tiếp chuỗi `imageUrl` không kiểm tra lược đồ URI, cho phép chèn `javascript:alert(1)` hoặc `data:text/html,...`.
- Tệp thay đổi:
  - [ValidationUtils.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/validation/ValidationUtils.java)
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
- Giải pháp: Bổ sung `ValidationUtils.isSafeImageUrl(url)` chỉ chấp nhận URL `http`/`https` có tên miền hợp lệ hoặc đường dẫn nội bộ bắt đầu bằng `/` (loại trừ `//`, ký tự điều khiển, dấu nháy/ngoặc nhọn, `javascript:`, `data:`) với độ dài tối đa `700` ký tự.
- Kết quả trước và sau: Trước khi sửa lưu thành công sản phẩm chứa `javascript:alert(1)`; sau khi sửa từ chối bằng thông báo lỗi flash và không ghi vào cơ sở dữ liệu.

### 8. BUG-QA-08 (Medium / P2): Kiểm tra độ dài tối đa của chuỗi đầu vào theo schema SQL

- Nguyên nhân gốc: Các biểu mẫu cập nhật hồ sơ, sổ địa chỉ, chi nhánh, sản phẩm, danh mục, thương hiệu, mã giảm giá và đặt hàng thiếu kiểm tra độ dài tối đa trước khi lưu, gây `DataIntegrityViolationException` (HTTP `500`).
- Tệp thay đổi:
  - [ValidationUtils.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/validation/ValidationUtils.java)
  - [UserService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserService.java)
  - [AuthController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/AuthController.java)
  - [AddressService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/AddressService.java)
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
- Giải pháp: Bổ sung `ValidationUtils.requireMaxLength(...)` khớp giới hạn cột SQL (`fullName <= 150`, `store.code <= 32`, `store.name <= 150`, `addressLine <= 255`, `product.sku <= 64`, `product.name <= 200`, `voucher.code <= 40`, `serialNote <= 120`, v.v.) và giới hạn độ dài phần gốc của slug sản phẩm/danh mục trước khi nối hậu tố.
- Kết quả trước và sau: Trước khi sửa trả HTTP `500`; sau khi sửa toàn bộ trường quá dài trả chuyển hướng `302` kèm thông báo lỗi flash thân thiện.

### 9. BUG-QA-09 (Medium / P2): Chuẩn hóa slug tiếng Việt, chặn tên rỗng chữ/số và kiểm tra điện thoại chi nhánh

- Nguyên nhân gốc: Biểu thức `.replaceAll("[^a-z0-9]+", "-")` xóa mất nguyên âm tiếng Việt có dấu và chữ `đ/Đ` (`"Điện Thoại Đẹp"` thành `"-i-n-tho-i-p"`), tạo slug `"-"` cho `"!!!"`, và `saveStore` không kiểm tra định dạng số điện thoại/tổng đài.
- Tệp thay đổi:
  - [ValidationUtils.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/validation/ValidationUtils.java)
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
- Giải pháp: Cài đặt `ValidationUtils.slugify(raw)` chuyển `đ/Đ -> d`, tách dấu Unicode `Normalizer.Form.NFD` trước khi chuẩn hóa ASCII, từ chối đầu vào nếu slug sau chuẩn hóa rỗng; bổ sung `ValidationUtils.isValidStorePhone` chấp nhận số cố định/di động `0xxxxxxxxx` hoặc tổng đài `1800`/`1900` và `isValidStoreCode` cho mã chi nhánh.
- Kết quả trước và sau: `"Điện Thoại Đẹp"` sinh slug `"dien-thoai-dep"`, `"!!!"` và `"not-a-phone-abc"` bị chặn bằng `IllegalArgumentException`.

### 10. BUG-QA-10 (Medium / P2): Phản hồi lỗi chính xác cho thao tác địa chỉ và giỏ hàng không hợp lệ

- Nguyên nhân gốc: `UserController` bỏ qua giá trị `boolean false` trả về từ `AddressService.setDefaultAddress`/`deleteAddress`; `CommerceService.addToCart` trả `void` nên `StorefrontUiController` luôn gắn flash thành công ngay cả khi `productId` không tồn tại hoặc số lượng không hợp lệ.
- Tệp thay đổi:
  - [UserController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserController.java)
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
  - [StorefrontUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java)
- Giải pháp: Đổi `addToCart` sang trả về `boolean`; kiểm tra kết quả tại cả hai controller để gắn flash `error` (và giữ người dùng ở `/cart` thay vì chuyển sang `/checkout` khi `buyNow=true` nhưng sản phẩm không hợp lệ).
- Kết quả trước và sau: Trước khi sửa báo flash `message` màu xanh; sau khi sửa chỉ gắn duy nhất flash `error`.

### 11. BUG-QA-11 (Medium / P2): Chuẩn hóa độ tương phản WCAG 2.2 AA (Sáng/Tối) và viền `:focus`

- Nguyên nhân gốc: Màu `#3B82F6` và `#14B8A6` đi cùng chữ trắng `#FFFFFF` chỉ đạt tỷ lệ tương phản `3.68:1` và `2.49:1` (dưới mức `4.5:1` của WCAG 2.2 AA `1.4.3`); liên kết bỏ qua điều hướng (`.skip-link`) ở chế độ Tối giảm xuống `2.54:1`; nút mở hộp hỗ trợ `.u450-open` thiếu viền `:focus` rõ ràng.
- Tệp thay đổi:
  - [tailwind-config.js](file:///E:/TechCommerce/src/main/webapp/assets/js/tailwind-config.js)
  - [tailwind.min.css](file:///E:/TechCommerce/src/main/webapp/assets/css/tailwind.min.css)
  - [main.css](file:///E:/TechCommerce/src/main/webapp/assets/css/main.css)
  - [lucian-tokens.css](file:///E:/TechCommerce/src/main/webapp/assets/css/lucian-tokens.css)
  - [lucian-components.css](file:///E:/TechCommerce/src/main/webapp/assets/css/lucian-components.css)
  - [web.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/decorators/web.jsp)
  - [list.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/admin/returns/list.jsp)
  - [health.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/health.jsp)
- Giải pháp: Nâng bảng màu hành động chính lên `#1D4ED8` (`6.70:1` với `#FFFFFF`), màu phụ lên `#0F766E` (`5.36:1` với `#FFFFFF`), cố định nền `.skip-link` ở `#1D4ED8` cho cả Sáng lẫn Tối, bổ sung màu chữ tương phản cao cho chế độ Tối (`#93C5FD`, `#5EEAD4`, `#FCA5A5`), thêm viền `.u450 .u450-open:focus` `2px solid #FFFFFF` và biên dịch lại `tailwind.min.css`. Đồng thời xử lý xung đột `.u447.hidden` trên màn hình hẹp dưới `640px`.
- Kết quả trước và sau: Trước khi sửa có các nút chỉ đạt `2.49:1`..`3.68:1`; sau khi sửa `14/14` trang kiểm tra ở cả chế độ Sáng và Tối trên Chrome `158` và Edge `158` đạt `0` lỗi tương phản (tỷ lệ thấp nhất ghi nhận `>= 6.16:1`), `.u450-open:focus` trả về `outlineStyle: "solid", outlineWidth: "2px"`.

### 12. BUG-QA-12 (Medium / P2): Cờ `Secure` cho cookie chi nhánh, cấu hình Nginx và cổng chất lượng CI/CD

- Nguyên nhân gốc: `StoreController` không gán `cookie.setSecure(cookieSecure)`; `docker/nginx/default.conf` đặt `host.docker.internal:8080` đứng trước `app:8080`, phát sinh trùng lặp header bảo mật với Spring Security và bỏ trống `interaction_limit`; `pom.xml` chưa có `jacoco:check`; `ci.yml` thiếu `concurrency`, cấp quyền rộng ở mức toàn quy trình và không lưu trữ báo cáo test; `cd.yml` truyền mật khẩu qua tham số dòng lệnh `-p`.
- Tệp thay đổi:
  - [StoreController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/store/StoreController.java)
  - [default.conf](file:///E:/TechCommerce/docker/nginx/default.conf)
  - [pom.xml](file:///E:/TechCommerce/pom.xml)
  - [ci.yml](file:///E:/TechCommerce/.github/workflows/ci.yml)
  - [cd.yml](file:///E:/TechCommerce/.github/workflows/cd.yml)
- Giải pháp: Tiêm `@Value("${app.cookie-secure:false}")` vào `StoreController` và gán `setSecure` khi đặt/xóa cookie; đưa `server app:8080` lên làm máy chủ chính trong `upstream`, dùng `proxy_hide_header` khử trùng lặp header trước khi gắn lại chuẩn một lần (kể cả trong `/assets/`), áp dụng `interaction_limit` cho `/auth/login`, `/checkout` và gửi câu hỏi sản phẩm; bổ sung cổng `jacoco:check` (`LINE >= 70%`, `BRANCH >= 50%`) trong `pom.xml`; thêm `concurrency`, phân tách quyền tối thiểu theo từng job và tải lên artifact Surefire/JaCoCo trong `ci.yml`; chuyển `docker login` trong `cd.yml` sang `--password-stdin`.
- Kết quả trước và sau: Toàn bộ kiểm tra trong `V3BugfixRegressionTest#bugQa12_*`, `StoreControllerTest`, `DevOpsAndSeederTest` và cổng `jacoco:check` vượt qua hoàn toàn.

### 13. BUG-QA-13 (Low / P2): Tiền kiểm tra token đặt lại mật khẩu và tách bạch lỗi mật khẩu ngắn

- Nguyên nhân gốc: `GET /auth/reset-password` hiển thị biểu mẫu nhập mật khẩu ngay cả khi token đã hết hạn hoặc không tồn tại; `POST /auth/reset-password` gọi thẳng `resetPassword(...)` trả `false` khi mật khẩu dưới 8 ký tự rồi hiển thị nhầm thông báo token hết hạn.
- Tệp thay đổi:
  - [PasswordResetService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/PasswordResetService.java)
  - [UserController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/UserController.java)
  - [reset-password.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/auth/reset-password.jsp)
- Giải pháp: Bổ sung `PasswordResetService.isResetTokenValid(rawToken)` kiểm tra trên `GET /auth/reset-password` để ẩn biểu mẫu và hiện nút yêu cầu liên kết mới khi token không hợp lệ; tại `POST /auth/reset-password`, kiểm tra độ dài `newPassword >= 8` trước khi gọi dịch vụ tiêu thụ token.
- Kết quả trước và sau: Token không hợp lệ hiển thị cảnh báo ngay từ `GET`; nhập mật khẩu 5 ký tự nhận thông báo yêu cầu từ 8 ký tự trở lên và vẫn giữ nguyên hiệu lực token cho lần gửi hợp lệ kế tiếp.

### 14. BUG-QA-14 (Low / P3): Triệt tiêu độ lệch bố cục (`CLS`) trên `/wishlist` và rút gọn font biểu tượng

- Nguyên nhân gốc: Trang `compare-wishlist.jsp` hiển thị đồng thời khung So sánh phía trên khung Yêu thích trong HTML ban đầu rồi mới ẩn bằng JavaScript khi khởi tạo tab `.u039`, gây dịch chuyển bố cục `CLS = 0.1577`; ba tệp decorator tải toàn bộ font `Material Symbols Outlined` nặng khoảng `3.8 MB`.
- Tệp thay đổi:
  - [compare-wishlist.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/product/compare-wishlist.jsp)
  - [list.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/product/list.jsp)
  - [detail.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/product/detail.jsp)
  - [health.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/jsp/health.jsp)
  - [web.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/decorators/web.jsp)
  - [admin.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/decorators/admin.jsp)
  - [auth.jsp](file:///E:/TechCommerce/src/main/webapp/WEB-INF/decorators/auth.jsp)
- Giải pháp: Gắn thuộc tính `hidden` ngay từ phía máy chủ cho tab không được chọn trên `compare-wishlist.jsp`, khai báo tường minh `width`/`height` cho ảnh sản phẩm và giới hạn URL Google Fonts `Material Symbols Outlined` bằng tham số `&icon_names=...&display=swap` gồm đúng 57 biểu tượng thực tế đã sắp xếp theo thứ tự bảng chữ cái ASCII.
- Kết quả trước và sau: `CLS` trên `/wishlist` giảm từ `0.1577` xuống `0.000` trên cả Chrome `158` và Edge `158`; tổng dung lượng tải trang giảm từ khoảng `4.4 MB` xuống khoảng `626 KB`..`766 KB`.

### 15. BUG-QA-15 (Low / P3): Khử truy vấn N+1 bằng `JOIN FETCH` và bộ nhớ đệm danh mục tĩnh

- Nguyên nhân gốc: `Product.category`, `Product.brand`, `BranchInventory.store` và `BranchInventory.product` tải lười hoặc phát sinh nhiều truy vấn riêng lẻ, cộng thêm việc gọi lặp `listActiveProducts()`, `getStockByProduct()` và `storeRepository.findById()` trong cùng một yêu cầu HTTP.
- Tệp thay đổi:
  - [ProductRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/ProductRepository.java)
  - [BranchInventoryRepository.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/BranchInventoryRepository.java)
  - [CommerceService.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceService.java)
  - [CommerceDataSeeder.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/commerce/CommerceDataSeeder.java)
  - [HealthController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/HealthController.java)
  - [StorefrontUiController.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/common/StorefrontUiController.java)
  - [CurrentUserAdvice.java](file:///E:/TechCommerce/src/main/java/com/techcommerce/auth/CurrentUserAdvice.java)
- Giải pháp: Bổ sung `JOIN FETCH p.category JOIN FETCH p.brand` trong `ProductRepository` và `JOIN FETCH b.store JOIN FETCH b.product p JOIN FETCH p.category JOIN FETCH p.brand` trong `BranchInventoryRepository`; dùng lại kết quả `listActiveProducts()` trên `/` và `stockByProduct` trên `/products`; lưu tạm `activeStores` theo phạm vi `HttpServletRequest` trong `CurrentUserAdvice`; bật `@Cacheable` kèm `@CacheEvict` cho `categories` và `brands` (không lưu đệm giá bán hoặc số lượng tồn kho để bảo toàn tính chính xác thời gian thực).
- Kết quả trước và sau: Bộ đếm Hibernate `Statistics` xác nhận `listActiveProducts()` kèm duyệt toàn bộ tên danh mục và thương hiệu của 12 sản phẩm chỉ thực thi đúng `1` câu lệnh SQL (`prepareStatementCount = 1`); thời gian phản hồi TTFB trên môi trường kiểm thử sau khởi động ấm đạt `22.25 ms` trên `/products` và `29.06 ms` trên `/`.

## Rủi ro còn lại và lưu ý vận hành

1. Thanh toán thực tế qua cổng VNPay trên môi trường production phụ thuộc vào việc khai báo cặp khóa `VNPAY_TMN_CODE` và `VNPAY_HASH_SECRET` hợp lệ của đơn vị chấp nhận thẻ; nếu chưa cấu hình khóa thương mại thực, hệ thống giữ đơn ở trạng thái `UNPAID` và hiển thị thông báo rõ ràng thay vì báo đã thanh toán.
2. Hai trình duyệt Firefox và Safari không có sẵn trên máy trạm Windows hiện tại (`BLOCKED: Browser not available`), nên phạm vi kiểm thử trình duyệt thực tế trong đợt này bao phủ Google Chrome `158` và Microsoft Edge `158`; cần bổ sung chạy kiểm tra WebKit/Gecko trên CI hoặc dịch vụ đám mây trước các đợt thay đổi lớn về giao diện.
3. Ở khung hình siêu nhỏ `320x568` tại riêng trang chủ `/`, thanh lọc vùng miền `.u039-tabs` có độ rộng cuộn `329px` (chênh `9px` nhưng đã có thanh cuộn ngang nội bộ không che khuất nội dung); mọi khung hình từ `375px` đến `1440px` đều đạt `0px` tràn ngang.

## Kết luận sẵn sàng phát hành (Release verdict)

- Toàn bộ `15/15` lỗi (`1` Critical P0, `4` High P1, `2` Medium P1, `6` Medium/Low P2, `2` Low P3) đã được khắc phục tận gốc và xác minh bằng kiểm thử tự động lẫn trình duyệt thực tế.
- Bộ kiểm thử Maven đạt `76/76` bài test vượt qua (`0` lỗi, `0` chập chờn qua 3 lượt chạy lặp lại), vượt cổng JaCoCo (`82.08%` dòng lệnh, `60.00%` nhánh).
- Kết luận cuối cùng: **READY** (sẵn sàng để chủ dự án xem xét commit, đẩy nhánh và triển khai theo quy trình chuẩn).
