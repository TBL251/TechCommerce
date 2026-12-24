# 06 – Phân rã chi tiết Epic và Task (Detailed Task Breakdown)

Mỗi task dưới đây được thiết kế đủ rõ để Claude Code có thể thực thi độc lập, không phải suy đoán nghiệp vụ.
Phân loại thực thi:
- **Independent**: Không phụ thuộc task sửa code khác.
- **Sequential**: Phải chạy sau task tiền đề do chạm chung file hoặc phụ thuộc hành vi.
- **Parallelizable**: Có thể chạy đồng thời với các task ở nhóm file khác.

---

## EPIC-01 – Bảo mật phiên đăng nhập & CSP

### TASK-01: Chống khóa tài khoản người khác theo email bằng cơ chế giới hạn theo cặp `(IP, email)`
- **Related Bug IDs**: `REM-06` (`V5-14`)
- **Priority**: P1 | **Complexity**: Medium | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0 (Baseline pass)
- **Description**: Bổ sung cơ chế giới hạn số lần đăng nhập sai theo cặp `(clientIp, email)` (kèm giới hạn tổng theo IP) để kẻ tấn công từ IP khác không thể khóa tài khoản của chủ sở hữu hợp lệ.
- **Expected Files Changed**:
  - `src/main/java/com/techcommerce/auth/AuthController.java`
  - `src/main/java/com/techcommerce/auth/LoginAttemptService.java` (mới, quản lý bộ đếm in-memory có TTL 15 phút và giới hạn dung lượng chống OOM)
  - `src/test/java/com/techcommerce/auth/AuthControllerTest.java`
- **Implementation Steps**:
  1. Kiểm tra cách trích xuất IP an toàn (`request.getRemoteAddr()` kết hợp cấu hình `server.forward-headers-strategy`).
  2. Xây dựng bộ đếm thất bại theo khóa `ip + ":" + email` (tối đa 5 lần / 15 phút -> trả HTTP `423` hoặc `429`).
  3. Giữ ngưỡng khóa toàn cục ở mức cao hơn (ví dụ 20 lần từ nhiều IP trong 15 phút) hoặc gửi cảnh báo thay vì khóa ở lần thứ 5.
  4. Không thu hồi refresh token của phiên đang hoạt động khi có lần thử sai từ IP khác.
  5. Viết unit & integration test xác nhận IP A bị chặn sau 5 lần sai nhưng IP B đăng nhập đúng mật khẩu vẫn thành công.
- **Tests**: Unit (`LoginAttemptServiceTest`), Integration (`AuthControllerTest`), Security Regression.
- **Acceptance Criteria**: IP A thử sai 5 lần bị chặn; IP B với đúng thông tin vẫn đăng nhập HTTP 302 thành công; toàn bộ test cũ của Auth đạt 100%.
- **Rollback Strategy**: Revert commit của `TASK-01`; không thay đổi schema DB.

### TASK-02: Loại bỏ `'unsafe-inline'` khỏi CSP `script-src` bằng Nonce hoặc tách JS tĩnh
- **Related Bug IDs**: `REM-14` (`BUG-003`)
- **Priority**: P2 | **Complexity**: High | **Execution Type**: Sequential (chạy cuối chuỗi sửa đổi, trước `M5`)
- **Dependencies**: `TASK-03`, `TASK-04`, `TASK-06`, `TASK-09`, `TASK-12`, `TASK-14`
- **Description**: Loại bỏ phụ thuộc `'unsafe-inline'` trong `script-src` của `SecurityConfig.java` bằng cách chuyển inline `onclick`/`onchange` sang `addEventListener` trong `assets/js/` và gắn CSP nonce theo request cho các đoạn `<script>` cần giữ lại trong JSP.
- **Expected Files Changed**:
  - `src/main/java/com/techcommerce/config/SecurityConfig.java`
  - Filter cấp nonce theo request (`CspNonceFilter.java`)
  - Các JSP có inline `<script>` / `onclick` / `onchange` (`web.jsp`, `admin.jsp`, `auth.jsp`, `detail.jsp`, `list.jsp`, `checkout.jsp`, `cart/index.jsp`)
  - Tệp JS tách riêng trong `src/main/webapp/assets/js/`
- **Implementation Steps**:
  1. Liệt kê toàn bộ inline `<script>` và `on*=` handler trên các JSP.
  2. Tách các handler sang tệp JS dùng `data-*` attribute + event delegation.
  3. Sinh nonce ngẫu nhiên bằng `SecureRandom` cho mỗi request, gắn vào request attribute `cspNonce` và header `Content-Security-Policy` (`script-src 'self' 'nonce-...' https://cdn.jsdelivr.net https://static.cloudflareinsights.com`).
  4. Kiểm thử toàn bộ nút tương tác trên trình duyệt thật, xác nhận 0 lỗi CSP Console.
- **Tests**: Integration test kiểm tra header CSP không chứa `'unsafe-inline'` ở `script-src`; Full Playwright E2E + Console check.
- **Acceptance Criteria**: Header `CSP` không còn `'unsafe-inline'` trong `script-src`; mọi nút tương tác Storefront và Admin hoạt động bình thường, 0 lỗi CSP trên Console.
- **Rollback Strategy**: Revert commit `TASK-02` để khôi phục cấu hình CSP cũ nếu có chức năng JS bị chặn.

---

## EPIC-02 – Sửa lỗi luồng mua hàng & giao diện chuyển đổi (Checkout, PDP)

### TASK-03: Khắc phục khung viền xanh `.u443-ring` lệch và cắt ngang chữ trên `/checkout`
- **Related Bug IDs**: `REM-01`
- **Priority**: P0 | **Complexity**: Low – Medium | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Điều tra giá trị computed `--h`/`--y` của `.u443-ring` trên `/checkout` và sửa triệt để lỗi khung viền xanh tràn qua 2 thẻ radio.
- **Expected Files Changed**:
  - `src/main/webapp/assets/css/lucian-components.css`
  - `src/main/webapp/assets/js/lucian-components.js`
  - `src/main/webapp/WEB-INF/jsp/order/checkout.jsp` (nếu cần)
- **Implementation Steps**:
  1. Mở `/checkout` trong Chrome DevTools, kiểm tra giá trị `--h`, `--y`, `offsetHeight`, `height` của `.u443-ring` và `.u443-c`.
  2. Sửa gốc nguyên nhân (dùng `ResizeObserver` + `fonts.ready` hoặc đơn giản hóa sang CSS `box-shadow` trực tiếp trên `.u443-c.is-sel` để không bao giờ lệch chiều cao).
  3. Kiểm tra khi chuyển qua lại giữa `PICKUP`/`DELIVERY` và `VNPAY`/`COD` ở cả Light Mode và Dark Mode.
- **Tests**: Playwright visual & bounding-box check cho `.u443-c.is-sel` trên Desktop `1440px` và Mobile `390px`.
- **Acceptance Criteria**: Viền xanh chỉ ôm khít đúng 1 thẻ đang chọn, không cắt chữ, chuyển mượt khi bấm đổi tùy chọn.
- **Rollback Strategy**: Revert commit CSS/JS của `TASK-03`.

### TASK-04: Tự động chọn sẵn biến thể mặc định trên PDP khớp với giá và SKU hiển thị
- **Related Bug IDs**: `REM-04`
- **Priority**: P1 | **Complexity**: Low – Medium | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Đảm bảo khi mở `/products/{slug}` có biến thể (không có cờ `?chooseVariant=true`), giao diện chọn sẵn biến thể đầu tiên tương ứng với giá/SKU đang hiển thị để người dùng bấm "Thêm vào giỏ hàng" hoặc "Đặt giữ máy" thành công ngay.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp`
- **Implementation Steps**:
  1. Kiểm tra các test hiện có (`QaV5RegressionTest`) xem có test nào kỳ vọng `variantId` rỗng khi vào PDP kèm `?chooseVariant=true`.
  2. Nếu không có `?chooseVariant=true` và `variants` không rỗng: tự động gọi `selectStorage` + `selectColor` cho phần tử đầu tiên (hoặc gọi `tcSelectVariant(sourcePills[0])`), cập nhật `.js-variant-id` và trạng thái `is-active` trên cả 2 hàng pill.
  3. Giữ nguyên hành vi yêu cầu chọn lại khi mở từ `?chooseVariant=true` nếu cần nhắc người dùng.
  4. Xác minh chuyển sang biến thể thứ 2 (`24GB / 1TB`, `Silver`) vẫn cập nhật đúng `<h1>`, giá, SKU, ảnh và `variantId=2`.
- **Tests**: E2E Playwright (mở PDP -> bấm "Thêm vào giỏ" ngay -> kiểm tra `/cart`; chọn biến thể 2 -> bấm "Thêm vào giỏ" -> kiểm tra giá `42.990.000₫`); `mvnw test`.
- **Acceptance Criteria**: Không còn lỗi đỏ vô lý khi người dùng bấm mua ngay cấu hình đang hiển thị; chọn biến thể khác ghi nhận đúng `variantId` và giá.
- **Rollback Strategy**: Revert commit `TASK-04`.

### TASK-05: Điều tra và khắc phục 4 ảnh lỗi (`naturalWidth === 0`) trên Microsoft Edge tại PDP
- **Related Bug IDs**: `REM-05`
- **Priority**: P1 | **Complexity**: Low – Medium | **Execution Type**: Sequential (sau `TASK-04` nếu cùng sửa `detail.jsp`)
- **Dependencies**: `TASK-04`
- **Description**: Xác định chính xác 4 thẻ `<img>` báo `naturalWidth === 0` trên Edge `1366x768` tại `/products/macbook-pro-14-m4` và sửa nguyên nhân gốc.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp` và/hoặc `product/_card.jsp` / tệp ảnh bị hỏng (xác nhận sau bước điều tra).
- **Implementation Steps**:
  1. Chạy script Playwright trên Edge in ra `src`, `complete`, `naturalWidth`, `loading`, và HTTP status của 4 ảnh lỗi trước và sau khi cuộn trang.
  2. Nếu ảnh lỗi 404 hoặc hỏng định dạng: thay tệp ảnh/đường dẫn đúng.
  3. Nếu ảnh hiển thị trong viewport ban đầu bị trì hoãn bởi `loading="lazy"`: đổi sang `loading="eager"` cho gallery chính và thumbnail biến thể.
- **Tests**: Playwright chạy trên Microsoft Edge `1366x768`: 0 ảnh `naturalWidth === 0` sau khi cuộn toàn trang.
- **Acceptance Criteria**: 100% ảnh trên PDP tải thành công trên cả Chrome và Microsoft Edge.
- **Rollback Strategy**: Revert commit `TASK-05`.

---

## EPIC-03 – Sửa lỗi Responsive Mobile/XS & FAB chồng lấn

### TASK-06: Sửa tràn ngang `.tc-cat-strip` trên `/products` ở Mobile (`390px`, `320px`)
- **Related Bug IDs**: `REM-02`
- **Priority**: P0 | **Complexity**: Low | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Ngăn thanh pill danh mục đẩy cột CSS Grid giãn rộng quá màn hình điện thoại.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp`
  - `src/main/webapp/assets/css/main.css`
- **Implementation Steps**:
  1. Thêm `min-w-0` vào phần tử cột nội dung chính trong grid của `product/list.jsp`.
  2. Đảm bảo `.tc-cat-strip` có `max-width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch;`.
  3. Xác minh lại trên `390x844` và `320x568`.
- **Tests**: Playwright đo `document.documentElement.scrollWidth <= document.documentElement.clientWidth` trên `/products` ở cả 5 viewport.
- **Acceptance Criteria**: `scrollWidth === clientWidth` trên toàn bộ 5 viewport; thanh danh mục vẫn cuộn ngang mượt bên trong khung.
- **Rollback Strategy**: Revert commit `TASK-06`.

### TASK-07: Sửa nút Chat FAB che khuất CTA `"Chọn bản"` và liên kết footer
- **Related Bug IDs**: `REM-03` (`BUG-007`)
- **Priority**: P1 | **Complexity**: Low | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Điều chỉnh kích thước, khoảng cách đáy và vùng đệm trang để nút chat nổi không che khuất nút tương tác trên mobile và footer trên desktop.
- **Expected Files Changed**:
  - `src/main/webapp/assets/css/lucian-components.css`
  - `src/main/webapp/WEB-INF/decorators/web.jsp`
- **Implementation Steps**:
  1. Giảm kích thước FAB xuống `44px` trên `< 640px`, đặt `right: 12px; bottom: 14px`.
  2. Thêm `padding-bottom: 72px` cho `footer` (hoặc `<main>`) trên mobile để khi cuộn xuống cuối không bị FAB đè lên liên kết hay CTA cuối cùng.
  3. Khi `#tc-pdp-sticky-bar.is-visible` xuất hiện, dịch FAB lên trên thanh sticky (`bottom: 76px`).
- **Tests**: Playwright kiểm tra giao cắt bounding-box trên `390x844`, `320x568`, `1366x768`, `1440x900`.
- **Acceptance Criteria**: Không còn che khuất nút `"Chọn bản"`, giá sản phẩm hay liên kết footer.
- **Rollback Strategy**: Revert commit `TASK-07`.

### TASK-08: Sửa tràn ngang Small Mobile `320x568` trên `/auth/login`, `/` và PDP
- **Related Bug IDs**: `REM-08`
- **Priority**: P2 | **Complexity**: Low | **Execution Type**: Sequential (sau `TASK-09` do cùng chạm `web.jsp`)
- **Dependencies**: `TASK-09`
- **Description**: Đảm bảo header `auth.jsp` và `web.jsp` hiển thị trọn vẹn trong `320px`, không cắt nút `"← Trang chủ"`.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/decorators/auth.jsp`
  - `src/main/webapp/WEB-INF/decorators/web.jsp`
  - `src/main/webapp/assets/css/lucian-components.css`
- **Implementation Steps**:
  1. Trên `auth.jsp` ở `< 380px`: thu nhỏ công tắc `.u447` (scale `0.78`) và giảm padding ngang `px-2.5` để logo + toggle + `"← Trang chủ"` vừa gọn `320px`.
  2. Trên `web.jsp` ở `< 360px`: tối ưu khoảng cách cụm nút bên phải để `/` và PDP đạt `scrollWidth <= 320`.
- **Tests**: Playwright kiểm tra `scrollWidth <= 320` trên `/auth/login`, `/`, `/products/macbook-pro-14-m4`, `/cart` tại `320x568`.
- **Acceptance Criteria**: 0px tràn ngang ở `320x568` trên toàn bộ trang storefront và auth; nút `"← Trang chủ"` hiển thị đủ chữ.
- **Rollback Strategy**: Revert commit `TASK-08`.

### TASK-09 (thuộc EPIC-04) & TASK-10: Chuẩn hóa vùng chạm (touch target) mobile `>= 24x24px`
- **Related Bug IDs**: `REM-16` (`BUG-016`)
- **Priority**: P2 | **Complexity**: Medium | **Execution Type**: Sequential (sau `TASK-08`)
- **Dependencies**: `TASK-07`, `TASK-08`
- **Description**: Nâng kích thước vùng chạm của các nút icon và liên kết chính trên mobile đạt tối thiểu `24x24px` (WCAG 2.2 AA 2.5.8), ưu tiên `40–44px` cho nút hành động chính.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/decorators/web.jsp`
  - `src/main/webapp/WEB-INF/jsp/product/_card.jsp`
  - `src/main/webapp/assets/css/main.css`
- **Implementation Steps**:
  1. Tăng padding dọc/ngang cho liên kết footer (`py-2 px-1`), nút so sánh/yêu thích trên `_card.jsp` (`min-w-[36px] min-h-[36px]`) và nút hamburger/giỏ hàng trên header mobile (`min-w-[40px] min-h-[40px]`).
  2. Kiểm tra lại không gây tràn ngang ở `320x568` và `390x844`.
- **Tests**: Playwright script đo `rect.width >= 24 && rect.height >= 24` cho nút/link chính trên `390x844`.
- **Acceptance Criteria**: Không còn nút thao tác chính nào nhỏ hơn `24x24px` và không phát sinh tràn ngang mới.
- **Rollback Strategy**: Revert commit `TASK-10`.

---

## EPIC-04 – Tuân thủ Accessibility WCAG 2.2 AA

### TASK-09: Khôi phục tên thương hiệu `TechCommerce.` trên header và vá lỗi `link-name` toàn trang
- **Related Bug IDs**: `REM-07`
- **Priority**: P1 | **Complexity**: Low | **Execution Type**: Independent / Parallelizable (tiền đề cho `TASK-08`)
- **Dependencies**: Milestone 0
- **Description**: Thay thế utility `min-[360px]:inline` (và `min-[390px]:inline`) không tồn tại trong `tailwind.min.css` bằng CSS tường minh và thêm `aria-label="Trang chủ TechCommerce"` cho logo.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/decorators/web.jsp`
  - `src/main/webapp/assets/css/main.css`
- **Implementation Steps**:
  1. Thêm `aria-label="Trang chủ TechCommerce"` vào `<a href="${ctx}/">` ở `web.jsp:51`.
  2. Định nghĩa class CSS chuẩn trong `main.css` (ví dụ `.tc-brand-name` hiển thị từ `@media (min-width: 380px)`) thay cho `hidden min-[360px]:inline`, và tương tự cho tên chi nhánh thay cho `hidden min-[390px]:inline`.
  3. Kiểm tra bằng `axe-core` trên toàn bộ trang storefront.
- **Tests**: `axe-core` 0 lỗi `link-name` trên `/`, `/products`, `/cart`, `/stores`, `/profile`, `/orders`, `/checkout`.
- **Acceptance Criteria**: Chữ `TechCommerce.` hiển thị trên Desktop/Tablet/Mobile >= 380px; 0 lỗi `link-name` toàn hệ thống.
- **Rollback Strategy**: Revert commit `TASK-09`.

### TASK-11: Khắc phục 34 lỗi tương phản màu trên `/admin/chat`, nhãn `5★` trên PDP và nhãn mật khẩu
- **Related Bug IDs**: `REM-09`
- **Priority**: P2 | **Complexity**: Low | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Nâng tỷ lệ tương phản chữ/nền lên tối thiểu 4.5:1 ở 3 vị trí bị `axe-core` báo Serious.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/jsp/admin/support/chat.jsp`
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp`
  - `src/main/webapp/assets/css/lucian-components.css`
- **Implementation Steps**:
  1. Đổi nút xóa ở `chat.jsp:127` sang màu chữ đỏ đậm (`text-on-error-container` hoặc `#991B1B` trên nền nhạt, tương ứng trên Dark Mode).
  2. Đổi `color: #F59E0B` của nhãn `5★` ở `detail.jsp` sang `#B45309` (tương phản > 5.0:1 trên trắng) và dùng biến CSS cho Dark Mode.
  3. Tăng độ đậm màu chữ `.u036-word` trên `/auth/register` và `/profile`.
- **Tests**: `axe-core` WCAG 2.2 AA trên `/admin/chat`, `/products/macbook-pro-14-m4`, `/auth/register`, `/profile`.
- **Acceptance Criteria**: 0 lỗi `color-contrast` trên tất cả 4 trang ở cả Light Mode và Dark Mode.
- **Rollback Strategy**: Revert commit `TASK-11`.

### TASK-12: Thêm thuộc tính `inert` đồng bộ cho `#tc-pdp-sticky-bar`
- **Related Bug IDs**: `REM-10`
- **Priority**: P2 | **Complexity**: Low | **Execution Type**: Sequential (sau `TASK-04`)
- **Dependencies**: `TASK-04`
- **Description**: Loại bỏ lỗi `aria-hidden-focus` bằng cách gắn `inert` khi thanh mua nhanh đang ẩn và gỡ `inert` khi hiển thị.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp`
- **Implementation Steps**:
  1. Thêm thuộc tính `inert` mặc định vào `<div id="tc-pdp-sticky-bar" ... aria-hidden="true" inert>`.
  2. Trong `IntersectionObserver` điều khiển `is-visible`, cập nhật đồng bộ `bar.inert = !visible` cùng `bar.setAttribute('aria-hidden', visible ? 'false' : 'true')`.
- **Tests**: `axe-core` trên PDP báo 0 lỗi `aria-hidden-focus`; Tab keyboard không rơi vào sticky bar khi ở đầu trang.
- **Acceptance Criteria**: Đạt WCAG 4.1.2, nút "Chọn mua ngay" trên sticky bar vẫn bấm và focus bình thường khi cuộn xuống.
- **Rollback Strategy**: Revert commit `TASK-12`.

### TASK-13: Bổ sung nhãn ẩn (`sr-only` / `aria-label`) cho `minPrice` và `maxPrice` trên `/products`
- **Related Bug IDs**: `REM-11`
- **Priority**: P2 | **Complexity**: Low | **Execution Type**: Sequential (sau `TASK-06`)
- **Dependencies**: `TASK-06`
- **Description**: Thêm `<label class="sr-only">` hoặc `aria-label` cho hai ô nhập mức giá tối thiểu/tối đa.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp`
- **Implementation Steps**:
  1. Gắn `aria-label="Giá tối thiểu (VNĐ)"` cho `#filter-min-price` và `aria-label="Giá tối đa (VNĐ)"` cho `#filter-max-price`.
- **Tests**: Kiểm tra DOM và `axe-core` trên `/products`.
- **Acceptance Criteria**: 0 input thiếu accessible label trên `/products`.
- **Rollback Strategy**: Revert commit `TASK-13`.

---

## EPIC-05 – Ổn định Console, hiệu năng Admin & hình ảnh thương hiệu

### TASK-14: Điều tra và khắc phục lỗi Console `Permissions policy violation: unload` trên `/admin/*`
- **Related Bug IDs**: `REM-12`
- **Priority**: P2 | **Complexity**: Medium | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Xác định đúng nguồn đăng ký sự kiện `unload` trên trang Admin và loại bỏ để Console sạch hoàn toàn.
- **Expected Files Changed**:
  - Xác định sau bước điều tra stack trace (dự kiến `decorators/admin.jsp` hoặc tệp JS WebSocket/thư viện trong `assets/js/`).
- **Implementation Steps**:
  1. Chạy Playwright trên `/admin/dashboard` in chi tiết `msg.location()` của lỗi `Permissions policy violation: unload`.
  2. Thay `unload` bằng `pagehide` (hoặc cấu hình tắt transport gây `unload` nếu thuộc thư viện).
  3. Kiểm tra lại kết nối realtime chat/notification trên `/admin/chat` và `/admin/dashboard`.
- **Tests**: Playwright trên `/admin/dashboard`, `/admin/orders`, `/admin/chat`: 0 lỗi Console; WebSocket vẫn kết nối bình thường.
- **Acceptance Criteria**: 0 lỗi Console trên toàn bộ trang Admin khi duyệt bằng Chrome sạch.
- **Rollback Strategy**: Revert commit `TASK-14`.

### TASK-15: Profiling và tối ưu tốc độ tải `/admin/dashboard`, `/admin/catalog`, `/admin/orders`
- **Related Bug IDs**: `REM-13` (`BUG-024`)
- **Priority**: P2 | **Complexity**: Medium – High | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Đo thời gian thực thi truy vấn của 3 trang Admin chậm nhất (`3.5s–4.5s` local) và tối ưu để giảm xuống `< 1.5s`, giữ nguyên số liệu và phân quyền chi nhánh.
- **Expected Files Changed**:
  - `src/main/java/com/techcommerce/auth/AdminUserController.java`
  - `src/main/java/com/techcommerce/common/AdminUiController.java`
  - `src/main/java/com/techcommerce/commerce/CommerceService.java` và các Repository liên quan
- **Implementation Steps**:
  1. Bật thống kê thời gian/số lượng SQL trên môi trường local cho 3 endpoint `/admin/dashboard`, `/admin/catalog`, `/admin/orders`.
  2. Gộp truy vấn lặp (N+1) bằng `JOIN FETCH` hoặc projection SQL (`GROUP BY` cho thống kê theo chi nhánh/trạng thái) và áp dụng phân trang cho bảng lớn nếu đang nạp toàn bộ.
  3. Xác minh số liệu KPI, biểu đồ, xuất CSV và lọc theo `storeId` của `STAFF` không thay đổi.
- **Tests**: `mvnw test` (toàn bộ Admin & Commerce tests) + đo thời gian tải Playwright trước/sau.
- **Acceptance Criteria**: Thời gian tải local `/admin/dashboard`, `/admin/catalog`, `/admin/orders` giảm rõ rệt (`< 1.5s` hoặc giảm tối thiểu 50% số truy vấn SQL); số liệu KPI và CSV khớp 100%.
- **Rollback Strategy**: Revert commit `TASK-15`; không thay đổi schema DB.

### TASK-16: Thay thế ảnh sản phẩm dính watermark (`Dell UltraSharp U2723QE`, `Corsair RM850e`)
- **Related Bug IDs**: `REM-15` (`BUG-008`)
- **Priority**: P2 | **Complexity**: Low | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Thay tệp ảnh chứa watermark `"SWIFT WARE"` bằng ảnh chính hãng sạch, dung lượng nhẹ.
- **Expected Files Changed**:
  - `src/main/webapp/assets/images/products/dell-u2723qe-front.jpg` (và kiểm tra `corsair-rm850e-850w.jpg`)
- **Implementation Steps**:
  1. Rà soát trực quan các ảnh nổi bật trên `/` và `/products`.
  2. Thay ảnh sạch không logo cửa hàng bên thứ ba, giữ đúng tên tệp hoặc cập nhật đường dẫn nhất quán.
- **Tests**: Kiểm tra ảnh trên `/` và `/products`, đảm bảo `naturalWidth > 0` và không vỡ tỷ lệ khung.
- **Acceptance Criteria**: Không còn watermark cửa hàng bên thứ ba trên sản phẩm hiển thị.
- **Rollback Strategy**: Khôi phục tệp ảnh gốc qua Git.

---

## EPIC-06 – Hoàn thiện UX, dữ liệu hiển thị & vệ sinh môi trường

### TASK-17: Sửa trùng badge `Giảm 9%`, xử lý khoảng giá ngược và tối ưu UX `/cart` & `/` Mobile 320px
- **Related Bug IDs**: `REM-17`, `REM-18`, `REM-19`
- **Priority**: P3 | **Complexity**: Low | **Execution Type**: Sequential (sau `TASK-13`)
- **Dependencies**: `TASK-13`
- **Description**: Khắc phục 3 vấn đề UX nhỏ trên thẻ sản phẩm, bộ lọc giá, thanh voucher giỏ hàng và trust strip trang chủ.
- **Expected Files Changed**:
  - `src/main/webapp/WEB-INF/jsp/product/_card.jsp`
  - `src/main/java/com/techcommerce/common/StorefrontUiController.java`
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp`
  - `src/main/webapp/WEB-INF/jsp/cart/index.jsp`
  - `src/main/webapp/WEB-INF/jsp/health.jsp`
- **Implementation Steps**:
  1. `_card.jsp`: không in `tc-installment-badge` nếu `discountPercent > 0` và `badgeText` bắt đầu bằng `"Giảm"`.
  2. `StorefrontUiController`: nếu `minPrice > maxPrice`, tự hoán đổi và truyền cờ thông báo nhẹ ra `product/list.jsp`.
  3. `cart/index.jsp`: ẩn danh sách gợi ý 10 voucher khi giỏ trống; khi có hàng, hiển thị 3 mã tiêu biểu + `<details>` mở rộng phần còn lại.
  4. `health.jsp`: trên `< 640px`, đưa trust strip thành lưới 2x2 gọn hoặc đặt ngay dưới Hero để Hero nằm trên màn hình đầu tiên.
- **Tests**: Functional test `/products?minPrice=90000000&maxPrice=10000000`; kiểm tra trực quan `/`, `/cart`, `/products/macbook-pro-14-m4`.
- **Acceptance Criteria**: 0 badge trùng lặp; khoảng giá ngược tự hoán đổi có thông báo; Hero trang chủ thấy rõ trên `320x568`; `/cart` gọn gàng.
- **Rollback Strategy**: Revert commit `TASK-17`.

### TASK-18: Vệ sinh cấu hình dữ liệu mẫu và bổ sung rào chắn bảo vệ môi trường `.env`
- **Related Bug IDs**: `REM-20` (`BUG-018`)
- **Priority**: P3 | **Complexity**: Low | **Execution Type**: Independent / Parallelizable
- **Dependencies**: Milestone 0
- **Description**: Đảm bảo `application-prod.yml` không bao giờ bật seed dữ liệu mẫu, bổ sung tài liệu/quy trình dọn đánh giá `"Khách Hàng Mẫu"` (chỉ thực hiện trên production khi có phê duyệt chủ sở hữu DB) và cảnh báo khi chạy local bằng `.env` trỏ DB production.
- **Expected Files Changed**:
  - `README.md` / `CONTRIBUTING.md` (ghi chú tách `.env` local khỏi Supabase prod)
  - `src/main/java/com/techcommerce/config/DemoDataSeeder.java` (chỉ kiểm tra điều kiện an toàn, không xóa dữ liệu tự động)
- **Implementation Steps**:
  1. Xác minh `app.seed-demo-data: false` trong `application-prod.yml`.
  2. Chuẩn bị script SQL dọn đánh giá `"Khách Hàng Mẫu"` dạng tài liệu để DBA/trưởng nhóm duyệt và chạy thủ công trên production nếu muốn.
  3. Bổ sung kiểm tra cảnh báo khi khởi động local nếu `DB_URL` trỏ host `supabase.co`.
- **Tests**: Unit/Integration test khởi động profile `prod` không chạy `DemoDataSeeder`.
- **Acceptance Criteria**: Không tự động nạp dữ liệu mẫu trên production; có cảnh báo rõ nếu dev dùng nhầm DB production.
- **Rollback Strategy**: Revert commit `TASK-18`.
