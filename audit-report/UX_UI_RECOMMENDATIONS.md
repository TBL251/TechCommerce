# Đề xuất cải thiện UI/UX và kỹ thuật — TechCommerce

Các đề xuất dưới đây được sắp xếp theo tác động thực tế tới trải nghiệm mua hàng và độ tin cậy của website, dựa trên dữ liệu kiểm thử trực tiếp trên `https://techcommerce.store`.

---

## Nhóm 1: Khắc phục ngay (Quick Wins — 1 đến 3 ngày)

1. **Đồng bộ biến thể trên trang chi tiết sản phẩm (`BUG-001`)**
   - Khi người dùng đổi cấu hình (ví dụ `16GB/512GB` → `24GB/1TB`), cập nhật đồng bộ cả `<h1>`, các dòng RAM/SSD/CPU trong bảng thông số tiếng Việt hiện có (không chèn thêm khóa viết thường tiếng Anh) và tồn kho theo từng chi nhánh của đúng biến thể đó.
2. **Vá khoảng trống breakpoint header ở `1024px` (`BUG-002`)**
   - Trong `web.jsp`, dùng chung một ngưỡng breakpoint cho nút `"Danh mục"` và nút hamburger (ví dụ `hidden xl:flex` đi cùng `xl:hidden`) để không bị mất điều hướng ở đúng `1024px`.
3. **Sửa phân loại chi nhánh Huế (`BUG-004`)**
   - Chuyển `TechCommerce Huế (HUE-01)` từ tab `Miền Bắc` sang `Miền Trung` và bổ sung trường `region` chuẩn trên dữ liệu `Store`.
4. **Sửa tràn ngang `320px` và mép nút hamburger (`BUG-005`)**
   - Bật `overflow-x-auto` (hoặc `flex-wrap`) cho thanh tab `.u039-tabs` và thu gọn nhẹ khoảng cách icon header dưới `375px`.
5. **Giải quyết xung đột CSP với Cloudflare Insights (`BUG-003`)**
   - Tắt auto-inject Cloudflare Web Analytics hoặc bổ sung `https://static.cloudflareinsights.com` vào `SecurityConfig.java` để chấm dứt lỗi đỏ Console trên mọi trang.
6. **Thay ảnh sản phẩm có watermark và tự host ảnh hero (`BUG-008`)**
   - Thay ngay ảnh `Dell UltraSharp U2723QE` (dính `"SWIFT WARE"`) và `Corsair RM850e`, đồng thời đưa ảnh hero từ `lh3.googleusercontent.com` về `/assets/images/`.

---

## Nhóm 2: Cải thiện trải nghiệm mua hàng ngắn hạn (1 đến 2 tuần)

1. **Cải thiện luồng thêm vào giỏ hàng từ `/products` (`BUG-006`)**
   - Với sản phẩm nhiều biến thể, đổi nút giỏ hàng trên thẻ thành `"Chọn phiên bản"` hoặc mở popover/modal chọn nhanh biến thể ngay trên trang danh mục thay vì đẩy sang PDP kèm thông báo lỗi đỏ.
2. **Bổ sung bộ chọn số lượng và khu vực sản phẩm liên quan trên PDP**
   - Cho phép chọn số lượng trước khi bấm `"Thêm vào giỏ hàng"`, đồng thời thêm khối `"Sản phẩm tương tự"` ở cuối PDP để giữ chân khách khi biến thể hết hàng hoặc vượt ngân sách.
3. **Tinh chỉnh nút chat nổi (`BUG-007`)**
   - Thu nhỏ nút FAB trên mobile (`44×44px`), đẩy cao hoặc thêm đệm đáy cho footer để không che chữ `"Hỗ trợ"`, `"Xem tất cả →"`, giá sản phẩm hay nút CTA; căn giữa lại icon bên trong nút sau khi đóng hộp thoại.
4. **Dọn gọn thanh bên giỏ hàng và bổ sung phản hồi voucher (`BUG-011`, `BUG-012`, `BUG-017`)**
   - Ẩn hoặc thu gọn 10 thẻ mã giảm giá vào nút `"Xem mã ưu đãi (10)"` (đặc biệt ẩn khi giỏ trống).
   - Hiển thị thông báo lỗi inline khi người dùng bấm `"Áp dụng"` lúc ô mã đang trống.
   - Bổ sung ô nhập số lượng trực tiếp (hoặc sửa lỗi chớp trắng của odometer và gắn `aria-hidden="true"` cho dải chữ số animation).
5. **Đồng bộ giao diện Dark Mode và tinh chỉnh thẻ ảnh (`BUG-009`)**
   - Đồng bộ trạng thái nút gạt `.u447-b` (`aria-checked="true"`) ngay khi khởi tạo trang từ `localStorage`/`data-theme` để không bị reset về hình mặt trời.
   - Bo góc mềm và dùng nền thẻ nhẹ (ví dụ `#F8FAFC` với padding hợp lý hoặc ảnh nền trong suốt) cho ảnh sản phẩm trong Dark Mode.
6. **Sửa căn lề `<select>` và chi tiết nhỏ trên form (`BUG-010`, `BUG-019`, `BUG-021`)**
   - Đồng bộ `line-height` và `padding-y` cho hai ô `<select>` trên `/products`.
   - Thêm khoảng cách ngang (`gap-2`) giữa tên chi nhánh và mã `BD-01`/`HUE-01` trong dropdown header.
   - Thêm nút hiện/ẩn mật khẩu và thông báo khớp mật khẩu tức thì cho ô `"Nhập lại mật khẩu"` trên `/auth/register`.

---

## Nhóm 3: Nâng cấp chuẩn WCAG 2.2 AA, Hiệu năng & SEO (Trung hạn)

1. **Hoàn thiện Accessibility (`BUG-014`, `BUG-015`, `BUG-016`)**
   - Đưa `<h1>` lên trước `<h2>` trên `/products`.
   - Bọc điều hướng chính và footer bằng `<nav aria-label="...">`.
   - Nâng chiều cao/vùng chạm của các liên kết và nút nhỏ trên mobile lên tối thiểu `24×24px` (ưu tiên `44×44px` cho nút bấm).
   - Thêm vòng lặp focus trap khi mở modal thông số và nâng độ tương phản của placeholder mặc định (`>= 4.5:1`).
2. **Tối ưu hiệu năng ảnh & font**
   - Chuyển đổi hàng loạt ảnh sản phẩm `.jpg`/`.png` sang `.webp` hoặc `.avif`, bổ sung đủ thuộc tính `width` và `height` trên `<img>` để ngăn CLS.
   - Giảm số lượng biến thể Google Fonts (hiện tải tới 28 file trên trang chủ) bằng cách chỉ lấy đúng các weight đang dùng hoặc self-host font subset tiếng Việt.
   - Bổ sung phân trang cho `/products` trước khi danh mục mở rộng vượt 50–100 sản phẩm.
3. **Tăng cường bảo mật, chuyển đổi và SEO (`BUG-013`, `BUG-018`, `BUG-022`)**
   - Cân nhắc hỗ trợ **Guest Checkout** (hoặc ít nhất lưu `?redirect=/checkout` rõ ràng sau khi đăng nhập) để giảm tỷ lệ rời bỏ ở bước thanh toán.
   - Chuyển hướng `/account` sang `/profile` (hoặc `/auth/login`).
   - Dọn dữ liệu đánh giá `"Khách Hàng Mẫu"` trên production.
   - Chỉnh header `content-language` thành `vi-VN`, tạo `/sitemap.xml` và khai báo trong `/robots.txt`.
   - Lên kế hoạch loại bỏ `'unsafe-inline'` khỏi CSP bằng cơ chế nonce.
