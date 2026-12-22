# Báo cáo kiểm thử toàn bộ website TechCommerce (V5, 22/12/2026)

Phiên bản được test: commit `1dfae4c`, nhánh `develop`. Chỉ kiểm thử và ghi nhận lỗi, không sửa mã nguồn.

## 1. Kết luận

**Chưa nên phát hành.** Có 2 lỗi nghiêm trọng, 7 lỗi cao, 12 lỗi trung bình và 14 lỗi thấp. Bốn việc cần sửa trước:

1. Khách hàng bất kỳ đọc được tin nhắn và thông báo đơn của khách khác qua WebSocket (V5-01).
2. Khách chọn phiên bản 42.990.000₫ nhưng giỏ hàng chỉ tính 34.990.000₫ (V5-02).
3. Chuông thông báo không lưu được thông báo nào (V5-03).
4. Đơn VNPay chưa trả tiền vẫn được chuyển sang "Hoàn tất" (V5-05).

Bộ test tự động của dự án vẫn đạt 97/97, tức là chưa có test nào bắt được các lỗi trên.

## 2. Môi trường và phạm vi

- App chạy từ một bản sao mã nguồn tại `http://localhost:8099`, cơ sở dữ liệu H2 trong bộ nhớ (chế độ PostgreSQL), máy chủ email giả, khóa VNPay giả.
- Không dùng `start-dev.bat`, vì file `.env` trên máy trỏ tới cùng cơ sở dữ liệu Supabase với `.env.prod` (xem mục 6).
- Test bằng trình duyệt trong ứng dụng Claude (1366×850 và 375×812) và bằng script gọi HTTP/WebSocket với 5 vai trò: khách vãng lai, khách hàng, nhân viên HN, nhân viên HCM, admin.

## 3. Lỗi nghiêm trọng và lỗi cao

### V5-01 (Nghiêm trọng, bảo mật): Khách hàng nghe lén và giả mạo tin nhắn qua WebSocket

- **Các bước:** đăng nhập tài khoản khách, kết nối `/ws/websocket`, gửi `SUBSCRIBE` tới `/topic/store/*/chat`, `/topic/store/*/orders`, `/topic/chat/thread/*` hoặc `/topic/**`.
- **Thực tế:** nhận được nội dung chat và tên của khách khác, mã đơn mới của chi nhánh. Đăng ký đích cụ thể `/topic/store/2/chat` thì bị chặn đúng, nhưng dùng dấu `*` thì lọt.
- **Giả mạo:** khách gửi `SEND` thẳng tới `/topic/chat/thread/CH-102` với `senderRole: STAFF`; nhân viên đang mở hội thoại nhận được tin giả. Tin này không lưu vào cơ sở dữ liệu.
- **Mong đợi:** từ chối mọi đích không nằm trong danh sách cho phép; khách chỉ được gửi tới `/app/**`.
- **Nguyên nhân:** `WebSocketAuthInterceptor.java:135` chỉ kiểm tra hai mẫu đích, đích không khớp mẫu nào thì được cho qua. Nhánh `SEND` (dòng 127) chỉ kiểm tra đã đăng nhập.

### V5-02 (Nghiêm trọng, tiền): Chọn phiên bản sản phẩm nhưng giỏ hàng lấy giá và SKU của bản gốc

- **Các bước:** mở `/products/macbook-pro-14-m4`, chọn bản Silver 24GB/1TB (giá trên trang đổi thành 42.990.000₫, SKU `MBP14-M4-SL-1TB`), bấm "Thêm vào giỏ hàng".
- **Thực tế:** giỏ hàng ghi `MBP14-M4-16-512`, giá 34.990.000₫. Lệch 8.000.000₫, và cửa hàng không biết khách chọn bản nào.
- **Nguyên nhân:** form tại `detail.jsp:166` và `detail.jsp:175` chỉ gửi `productId`. `/cart/add`, giỏ hàng và dòng đơn hàng đều không có khái niệm phiên bản. Tồn kho cũng không tách theo phiên bản.

### V5-03 (Cao): Chuông thông báo luôn trống với mọi vai trò

- **Các bước:** đặt hơn 10 đơn, đổi trạng thái đơn, gửi yêu cầu đổi trả, rồi gọi `GET /api/notifications` bằng khách, nhân viên và admin.
- **Thực tế:** cả ba đều nhận `{"unreadCount":0,"items":[]}`. Tin đẩy realtime có tới nhưng `id` là `null`; tải lại trang là mất.
- **Nguyên nhân:** `OrderNotificationListener` chạy ở pha `AFTER_COMMIT`, còn `NotificationService.java:31` và `:46` dùng `@Transactional` mặc định nên tham gia giao dịch đã kết thúc và không được ghi. `StockAlertEventListener` dùng `REQUIRES_NEW` nên hoạt động đúng.

### V5-04 (Cao): Biểu đồ doanh thu trên dashboard là số bịa

- **Thực tế:** nhãn "Dữ liệu thực từ DB" nhưng biểu đồ ghi "Tuần này 86 Tr₫, +14%", "Tháng 12: 310 Tr₫, +9%", "Năm 2026: 2,64 Tỷ, +18%", trong khi tổng doanh thu thật của mọi đơn là 87.160.000₫.
- **Nguyên nhân:** `lucian-components.js:1317` nhân tổng doanh thu với các hệ số cố định; phần trăm tăng trưởng viết cứng. Theo mã nguồn, khi doanh thu bằng 0 biểu đồ sẽ dùng số mẫu 284.500.000₫.

### V5-05 (Cao, tiền): Đơn VNPay chưa thanh toán vẫn chuyển được sang "Hoàn tất"

- **Các bước:** khách đặt đơn VNPay nhận tại quầy, không thanh toán. Nhân viên chọn "Hoàn tất".
- **Thực tế:** được chấp nhận, không cảnh báo. Khách vẫn thấy "Chờ thanh toán VNPay" và link thanh toán vẫn mở.
- **Nguyên nhân:** `CommerceService.java:1692` chỉ xử lý cờ thu tiền COD, không kiểm tra `paymentStatus` của đơn VNPay. Đơn COD cũng hoàn tất được khi chưa xác nhận thu tiền.

### V5-06 (Cao, tiền): Hủy đơn đã thanh toán không để lại dấu vết hoàn tiền

- **Trường hợp A:** admin hủy đơn VNPay đã trả 34.990.000₫. Đơn thành "Đã hủy · Đã thanh toán", không có trạng thái chờ hoàn tiền, không cảnh báo admin.
- **Trường hợp B:** đơn bị hủy trong lúc khách đang trả tiền. VNPay báo thành công, hệ thống trả `RspCode 02 "Order already confirmed"` và khách thấy trang lỗi 400. Tiền đã trừ nhưng hệ thống không lưu giao dịch nào.
- **Nguyên nhân:** `CommerceService.java:1688` và `:951`.

### V5-07 (Cao): Voucher làm đơn còn 0₫ gây lỗi 500 sau khi đặt

- **Các bước:** tạo voucher giảm 100% (form admin cho phép), đặt hàng với VNPay.
- **Thực tế:** đơn đã tạo và đã trừ kho, nhưng `/order/success` và `/orders/{mã}/pay` trả lỗi 500. Khách không biết đơn đã được tạo, và sau 15 phút đơn bị tự hủy vì "chưa thanh toán".
- **Nguyên nhân:** `buildVnpayUrlForOrder` (`CommerceService.java:908`) không xử lý số tiền 0, nên `VnpaySignatureVerifier.java:54` ném ngoại lệ.

### V5-08 (Cao): Tạo sản phẩm hoặc chi nhánh mới thì tự sinh tồn kho ảo

- **Thực tế:** sản phẩm mới có ngay 10 máy ở mỗi chi nhánh; chi nhánh mới có ngay 5 máy cho mỗi sản phẩm. Khách đặt mua được hàng không tồn tại.
- **Mong đợi:** tồn kho ban đầu bằng 0 hoặc do admin nhập.
- **Nguyên nhân:** `CommerceService.java:1279` và `:1357` viết cứng số lượng.

### V5-09 (Cao): Khách không hủy được đơn nhận tại quầy

- **Thực tế:** "Nhận tại quầy" là lựa chọn mặc định, và đơn loại này vào thẳng trạng thái "Sẵn sàng tại quầy". Trang đơn hàng không có nút hủy; gửi yêu cầu trực tiếp thì báo "Chỉ có thể hủy đơn chờ xác nhận và chưa thanh toán". Khách đặt nhầm phải chờ hệ thống tự hủy sau 24 giờ.
- **Nguyên nhân:** `CommerceService.java:826` chỉ chấp nhận trạng thái `PENDING`.

## 4. Lỗi trung bình

| Mã | Lỗi | Cách tái hiện và kết quả |
|---|---|---|
| V5-10 | Tìm kiếm quá cứng | `macbook m4`, `dien thoai`, `ban phim` đều ra 0 kết quả; `điện thoại` có dấu thì ra. Từ khóa phải khớp nguyên cụm và đúng dấu (`CommerceService.java:294`). |
| V5-11 | Điều kiện voucher không được áp dụng | `VNPAY5` ("khi thanh toán VNPay QR") dùng được với COD. `PICKUP15` ("nhận tại quầy") dùng được với giao tận nơi. `TECH500K` ("cho đơn Laptop & Màn hình") dùng được với iPhone. |
| V5-12 | Không gửi email xác nhận đơn và kết quả đổi trả | Đặt nhiều đơn COD, duyệt đổi trả: không có email nào. `sendOrderConfirmationEmail` và `sendReturnStatusEmail` chỉ được gọi trong test. |
| V5-13 | Link đặt lại mật khẩu cũ vẫn dùng được | Yêu cầu 2 link, dùng link mới để đổi mật khẩu, sau đó link cũ vẫn đổi được mật khẩu lần nữa trong 15 phút. |
| V5-14 | Người lạ khóa được tài khoản người khác | Chỉ cần biết email và nhập sai 5 lần: chủ tài khoản bị chặn 15 phút và phiên đang mở cũng bị đẩy ra. |
| V5-15 | Không giới hạn số lần gửi email | Gửi lại OTP 7 lần liên tiếp cho một địa chỉ, cả 7 email đều đi. Mỗi lần gửi lại cũng đặt lại bộ đếm 5 lần nhập sai. |
| V5-16 | Hiển thị sai chi nhánh | Chưa chọn chi nhánh thì menu vẫn ghi "Hà Nội" (`web.jsp:114`), nhưng tồn kho là tổng toàn hệ thống. MacBook Pro ghi "Còn 37 máy" trong khi Hà Nội có 12. |
| V5-17 | Số đánh giá và lượt thích không thật | Đầu trang ghi "4.9 (48 đánh giá)" và "48 yêu thích", phần đánh giá bên dưới ghi "0.0 · 0 đánh giá". "Yêu thích" đang in `reviewCount`. |
| V5-18 | Hoàn tiền cho đơn chưa thu tiền | Đơn COD "Hoàn tất · Chưa thu tiền" vẫn tạo được phiếu đổi trả ghi "Hoàn / Đổi: 13.490.000₫" và được duyệt. |
| V5-19 | Thêm được hàng đã hết vào giỏ | iPhone tại HCM còn 0 máy: vẫn báo "Đã thêm sản phẩm vào giỏ hàng", đến bước đặt hàng mới báo lỗi. |
| V5-20 | Chi nhánh không hợp lệ bị đổi ngầm sang Hà Nội | Gửi đơn với `storeId=999`: đơn vẫn tạo tại HN-01, không cảnh báo (`CommerceService.java:698`). Dễ gặp khi chi nhánh bị đóng lúc khách đang ở trang thanh toán. |
| V5-21 | Lỗi 500 ngẫu nhiên khi nhiều người truy cập | 480 request, 12 luồng: trang chủ lỗi 500 một lần. `/checkout` cũng lỗi một lần ở lượt chạy khác. Log ghi `JspTagException`. Chưa xác định được nguyên nhân gốc; app test chạy JSP ở chế độ phát triển. |

## 5. Lỗi thấp

| Mã | Lỗi |
|---|---|
| V5-22 | Thêm sản phẩm thứ 5 vào so sánh: báo "Đã cập nhật" nhưng không thêm (tối đa 4). |
| V5-23 | Thêm sản phẩm không tồn tại vào so sánh hoặc yêu thích vẫn báo thành công. |
| V5-24 | Sản phẩm bị ẩn sau khi đã vào giỏ: biểu tượng giỏ vẫn đếm 1 nhưng giỏ trống, không giải thích. |
| V5-25 | Xóa đánh giá cuối cùng: điểm cũ còn lại, hiện "2.0 (0 đánh giá)". |
| V5-26 | Giá sản phẩm không có mức trần: lưu được 9.223.372.036.854.775.807₫, làm vỡ trang `/products` trên mobile. |
| V5-27 | Tạo được danh mục và thương hiệu trùng tên. |
| V5-28 | Lý do đổi trả nhận 5.000 ký tự; chuỗi dài không có khoảng trắng kéo trang `/admin/returns` rộng hơn 33.000px trên mobile. |
| V5-29 | Biểu mẫu đăng ký nhận mật khẩu gồm 8 dấu cách; đổi mật khẩu mới trùng mật khẩu cũ vẫn thành công. |
| V5-30 | Tồn kho nhận 2.147.483.647; cộng thêm nữa thì bị tràn số và báo sai lý do. |
| V5-31 | Tải ảnh quá 5MB: trang lỗi chung "Tham số không hợp lệ", không nói ảnh quá lớn, và mất dữ liệu đã nhập. |
| V5-32 | JSON sai cú pháp gửi tới `/api/chat/send` trả 500 thay vì 400. |
| V5-33 | Yêu cầu `HEAD` tới trang công khai và file CSS bị chuyển về trang đăng nhập (`SecurityConfig.java:83`). Có thể làm công cụ giám sát báo sai. |
| V5-34 | Hạn đổi trả 7 ngày tính từ ngày đặt, không phải ngày nhận hàng. Đơn giao chậm bị mất ngày. |
| V5-35 | "Mua lại" bắt chọn chi nhánh trước, trong khi trang thanh toán thì không. |

## 6. Rủi ro vận hành cần xử lý

- **`.env` trên máy phát triển trỏ tới cùng cơ sở dữ liệu với production** và dùng Gmail thật. Chạy `start-dev.bat` sẽ chạy migration, nạp dữ liệu mẫu và chạy tác vụ tự hủy đơn trên dữ liệu thật. Nên dùng PostgreSQL và Mailpit trong `docker-compose.yml`.
- **README và `demo-accounts.txt` công khai mật khẩu chung của tài khoản admin** cho trang production. Không thử đăng nhập trên production. Nếu mật khẩu còn hiệu lực, cần đổi ngay.
- README nói trang đăng nhập có nút điền nhanh tài khoản mẫu, nhưng trang hiện không có.

## 7. Chức năng đạt

- **Tài khoản:** đăng ký OTP, khóa sau 5 lần nhập sai OTP, đăng nhập, đăng xuất hủy phiên cũ, đổi mật khẩu đăng xuất thiết bị khác, hồ sơ, sổ địa chỉ, gộp giỏ hàng khi đăng nhập.
- **Mua hàng:** lọc và sắp xếp, giỏ hàng, để dành mua sau, voucher hết lượt/hết hạn, đặt COD và VNPay, chống gửi đơn trùng, 5 phiên cùng mua 1 máy cuối thì chỉ 1 phiên mua được.
- **VNPay (chữ ký giả lập):** từ chối chữ ký sai và số tiền sai, xử lý đúng khi VNPay báo lặp.
- **Sau bán:** hủy đơn hoàn kho đúng một lần, đổi trả nhập kho đúng một lần, đánh giá chỉ dành cho người đã mua, email báo có hàng lại. Đơn VNPay quá 15 phút tự hủy đúng.
- **Quản trị:** chi nhánh, sản phẩm, phiên bản, tồn kho, voucher, đơn hàng, đổi trả, chat, hỏi đáp, khóa nhân viên, xuất CSV (đã chặn công thức Excel).
- **Bảo mật:** nhân viên không xem được đơn chi nhánh khác, khách không vào được trang admin, không xem được đơn và địa chỉ của người khác qua HTTP, chặn CSRF, các chuỗi XSS đã thử đều được mã hóa.
- **Mobile 375px:** 21 trang đã đo không bị tràn ngang, trừ hai trường hợp do dữ liệu bất thường (V5-26, V5-28).

## 8. Chưa kiểm thử

- Website production `https://techcommerce.store`.
- Đăng nhập Google thật, cổng VNPay Sandbox thật, tải ảnh lên Cloudinary, gửi Gmail thật.
- PostgreSQL thật: kết quả ở trên chạy trên H2.
- Tự hủy đơn nhận tại quầy sau 24 giờ, chế độ tối, thao tác bằng bàn phím, Firefox, Safari và điện thoại thật.

## 9. Trạng thái sửa lỗi (nhánh `fix/qa-v5`, 22/12/2026)

Các mục 1–8 ghi lại hiện trạng tại commit `1dfae4c`, trước khi sửa.

| Mã | Trạng thái | Commit |
|---|---|---|
| V5-01, 02, 05, 06, 07, 09, 18, 24 | Đã sửa | `1491e95` |
| V5-03, 04, 08, 12 | Đã sửa | `85ffe9d` |
| V5-13, 15, 29 | Đã sửa | `6ca129f` |
| V5-14 | Sửa một phần | `6ca129f` |
| V5-10, 11, 16, 17, 19, 20, 22, 23, 25, 34, 35 | Đã sửa | `28a38c1` |
| V5-26, 27, 28, 30, 31, 32, 33 | Đã sửa | `bd04254` |
| V5-21 | Đã sửa | `6a4c473` |

**V5-14:** phiên đang mở không còn bị đẩy ra. Người lạ vẫn có thể nhập sai mật khẩu 5 lần để chặn chủ tài khoản đăng nhập mới trong 15 phút. Đặt lại mật khẩu sẽ mở khóa. Muốn chặn hẳn cần giới hạn theo IP.

**V5-21, nguyên nhân gốc:** mã do Jasper sinh ra trả thẻ JSTL về kho dùng chung rồi mới gọi `release()`. Request khác có thể lấy đúng thẻ đó trong lúc thuộc tính đang bị xóa. Cách sửa là tắt kho thẻ (`enablePooling: false`). Đo 45 giây với 8 luồng trên mỗi app: khi bật có 20 lỗi 500 trên 19.368 request, khi tắt có 0 lỗi trên 20.308 request.

**Lỗi phát hiện thêm khi kiểm tra lại (đã sửa):** ở màn hình 375px, nút "Xóa" trong giỏ hàng nằm ngoài khung nhìn khi giá có 8 chữ số.

### Kiểm tra sau khi sửa

- Bộ test: 125/125 đạt trên H2.
- Kịch bản đầu cuối: 46/46 đạt trên PostgreSQL 16 tạm. Kịch bản gồm chọn phiên bản từ giỏ tới trang quản trị, VNPay trả tiền sau khi hủy đơn, và 5 phiên cùng mua một máy (chỉ một đơn được tạo).
- WebSocket: 6 kiểu đăng ký nghe lén bị từ chối, tin giả mạo không tới nhân viên, chat hai chiều giữa khách và cửa hàng vẫn hoạt động.
- Migration V9: chạy được trên PostgreSQL 16, cả cơ sở dữ liệu trống và nâng cấp từ V8 có sẵn dữ liệu.
- Trình duyệt ở 1366px và 375px: 18 trang không tràn ngang ở 375px.

Chưa kiểm tra: cổng VNPay thật, đăng nhập Google thật, tải ảnh lên Cloudinary, gửi Gmail thật và website production.
