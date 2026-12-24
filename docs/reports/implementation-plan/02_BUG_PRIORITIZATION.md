# Phân loại và sắp xếp ưu tiên toàn bộ 27 lỗi (Bug Prioritization)

> **Lưu ý phạm vi**: Đề bài đề cập 22 lỗi từ đợt audit đầu tiên (`BUG-001`–`BUG-022`). Tài liệu này phân loại đầy đủ **27 lỗi** hiện có trong `E:\TechCommerce\audit-report\BUG_REPORT.md` (gồm cả 5 lỗi `BUG-023`–`BUG-027` phát hiện từ đợt kiểm thử Staging, Lighthouse CWV và `Set-Cookie`), đồng thời giữ rõ nguyên tắc không gán cứng `Severity = Priority`.

---

## 1. Bảng đánh giá đa chiều toàn bộ 27 lỗi

| Bug ID | Tóm tắt lỗi | Sev | Pri | Business Impact | User Impact | Tech Risk | Security Risk | Data Integrity | Complexity | Regression Risk | Lý do xếp Priority |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **BUG-001** | Đổi biến thể PDP không cập nhật `<h1>`, bảng thông số mâu thuẫn & tồn kho giữ nguyên | S1 | **P0** | Rất cao (mất niềm tin mua máy >30tr) | Rất cao | Trung bình | Thấp | Cao (sai cấu hình hiển thị) | Trung bình | Trung bình | Gây hiểu lầm trực tiếp về cấu hình RAM/SSD trước khi đặt hàng |
| **BUG-002** | Mất hoàn toàn menu điều hướng header tại `1024px` | S1 | **P0** | Cao (chặn điều hướng iPad ngang) | Rất cao | Thấp | Không | Không | Thấp | Thấp | Chặn truy cập danh mục ở độ phân giải phổ biến; sửa nhanh nhưng rủi ro UX cực lớn |
| **BUG-023** | Cookie `JSESSIONID` trên HTTPS prod thiếu `Secure` & `SameSite` | S2 | **P0** | Cao (rủi ro chiếm phiên/CSRF) | Trung bình | Thấp | **Cao** | Không | Thấp | Thấp | Sửa 2 dòng cấu hình YAML nhưng vá lỗ hổng phiên quan trọng trên production |
| **BUG-003** | CSP chặn Cloudflare Insights trên mọi trang & còn `'unsafe-inline'` | S2 | **P1** | Trung bình | Thấp | Trung bình | **Cao** | Không | Trung bình | Cao | Cần tách thành 2 bước: sửa ngay lỗi chặn beacon (P1) và bỏ `'unsafe-inline'` (P2) |
| **BUG-004** | Chi nhánh `HUE-01` (và `NT-01`, `BD-01`, `CT-01`) rơi vào tab `Miền Bắc` | S2 | **P1** | Cao (sai điểm nhận hàng 15 phút) | Cao | Thấp | Không | Trung bình | Thấp | Thấp | Ảnh hưởng 4/8 chi nhánh trên trang chủ, sửa nhanh và an toàn |
| **BUG-005** | Tràn ngang `+9px` ở `320px` (tab Miền Nam) & cắt mép nút hamburger | S2 | **P1** | Trung bình | Cao (mobile nhỏ) | Thấp | Không | Không | Thấp | Thấp | Vỡ bố cục mobile XS, sửa CSS cục bộ |
| **BUG-008** | Ảnh sản phẩm dính watermark `SWIFT WARE` / logo lạ & hero từ link ngoài | S2 | **P1** | Cao (uy tín thương hiệu) | Trung bình | Thấp | Thấp (external host) | Không | Thấp | Thấp | Ảnh hưởng trực tiếp độ tin cậy khi mua hàng chính hãng và LCP |
| **BUG-024** | Lighthouse LCP `3.5s` (`/`) và `5.0s` (`/products`), trang nặng `~2MB` | S2 | **P1** | Cao (tỷ lệ thoát & SEO) | Cao | Trung bình | Không | Không | Cao | Trung bình | Vượt xa ngưỡng `2.5s` Core Web Vitals, tác động trực tiếp SEO và chuyển đổi |
| **BUG-007** | Nút chat nổi che CTA, giá sản phẩm và liên kết footer trên nhiều màn hình | S2 | **P1** | Trung bình | Cao | Thấp | Không | Không | Thấp | Thấp | Che trực tiếp giá và nút bấm trên 5 kích thước màn hình |
| **BUG-006** | Bấm thêm giỏ sản phẩm đa biến thể trên `/products` bị đá sang PDP báo lỗi đỏ | S2 | **P2** | Trung bình | Cao | Trung bình | Không | Không | Trung bình | Trung bình | Chức năng vẫn mua được nhưng gây ma sát; cần điều chỉnh cả `QaV5RegressionTest` |
| **BUG-009** | Công tắc Dark Mode tự reset về hình mặt trời khi chuyển sang `/products` | S3 | **P2** | Thấp | Trung bình | Thấp | Không | Không | Thấp | Thấp | Gây nhầm lẫn trạng thái giao diện giữa các trang |
| **BUG-010** | Chữ trong `<select>` lọc `/products` đẩy sát viền trên | S3 | **P2** | Thấp | Trung bình | Thấp | Không | Không | Thấp | Thấp | Xuất hiện ở cả Light & Dark mode trên trang duyệt hàng chính |
| **BUG-012** | Bấm `"Áp dụng"` voucher rỗng không có phản hồi | S3 | **P2** | Thấp | Trung bình | Thấp | Không | Không | Thấp | Thấp | Thiếu phản hồi validation cơ bản trên luồng giỏ hàng |
| **BUG-014** | Sai thứ tự heading trên `/products` (`<h2>` trước `<h1>`) | S3 | **P2** | Thấp | Trung bình (A11y) | Thấp | Không | Không | Thấp | Thấp | Vi phạm cấu trúc ngữ nghĩa WCAG |
| **BUG-015** | Thiếu landmark `<nav>` trên 4/5 trang chính | S3 | **P2** | Thấp | Trung bình (A11y) | Thấp | Không | Không | Thấp | Thấp | Ảnh hưởng điều hướng screen reader |
| **BUG-016** | 20% vùng chạm mobile (`390px`) nhỏ hơn `24×24px` (WCAG 2.2 AA 2.5.8) | S3 | **P2** | Trung bình | Cao (mobile) | Thấp | Không | Không | Trung bình | Thấp | Gây bấm nhầm trên điện thoại và không đạt WCAG 2.2 AA |
| **BUG-017** | Odometer giỏ hàng chớp trắng và lộ chuỗi `"0123456789"` cho screen reader | S3 | **P2** | Thấp | Trung bình | Thấp | Không | Không | Trung bình | Thấp | Vừa lỗi hiển thị vừa nhiễu trình đọc màn hình |
| **BUG-025** | WCAG 2.5.3 `label-content-name-mismatch` trên nút chi nhánh & giỏ hàng | S3 | **P2** | Thấp | Trung bình (A11y) | Thấp | Không | Không | Thấp | Thấp | Lỗi được Lighthouse chỉ đích danh; sửa rất gọn bằng `aria-hidden` và chuẩn hóa nhãn |
| **BUG-026** | Truy cập `/admin` hiển thị header storefront thay vì sidebar quản trị | S3 | **P2** | Thấp | Trung bình (nội bộ) | Thấp | Không | Không | Thấp | Thấp | Sai nhất quán giao diện trang quản trị; sửa 1 dòng `SiteMeshConfig.java` |
| **BUG-011** | Giỏ hàng trống vẫn xếp dọc 10 thẻ mã giảm giá ở thanh bên | S3 | **P3** | Thấp | Thấp | Thấp | Không | Không | Thấp | Thấp | Làm dài trang giỏ trống nhưng không cản trở thao tác |
| **BUG-013** | `/account` trả về HTTP 404 thay vì redirect `/profile` | S3 | **P3** | Thấp | Thấp | Thấp | Không | Không | Thấp | Thấp | Tuyến phụ người dùng có thể tự gõ URL |
| **BUG-018** | Đánh giá `"Khách Hàng Mẫu"` hiển thị trên production | S3 | **P3** | Trung bình (uy tín) | Thấp | Thấp | Không | Thấp | Thấp | Thấp | Vệ sinh dữ liệu seed trên môi trường live (cần xác nhận chủ sở hữu DB) |
| **BUG-019** | Dropdown chi nhánh không có khoảng cách giữa tên và mã (`BD-01`/`HUE-01`) | S4 | **P3** | Rất thấp | Thấp | Thấp | Không | Không | Thấp | Thấp | Lỗi thẩm mỹ nhẹ (`gap-3`) |
| **BUG-020** | Autocomplete tìm `RTX` hiển thị icon laptop cho GPU và nguồn | S4 | **P3** | Rất thấp | Thấp | Thấp | Không | Không | Thấp | Thấp | Lỗi thẩm mỹ nhẹ |
| **BUG-021** | Ô `"Nhập lại mật khẩu"` trang đăng ký thiếu nút hiện/ẩn & cảnh báo khớp live | S4 | **P3** | Thấp | Thấp | Thấp | Không | Không | Thấp | Thấp | Cải thiện tiện dụng form đăng ký |
| **BUG-022** | Header `content-language: en-US` và thiếu `/sitemap.xml` (404) | S4 | **P3** | Trung bình (SEO) | Rất thấp | Thấp | Không | Không | Thấp | Thấp | Cải thiện SEO kỹ thuật |
| **BUG-027** | Cắt placeholder/gãy dòng trên `/admin/users` và `/staff` trả về 404 | S4 | **P3** | Rất thấp | Thấp (nội bộ) | Thấp | Không | Không | Thấp | Thấp | Thẩm mỹ trang quản trị và alias tiện ích |

---

## 2. Gom nhóm theo Priority

- **P0 – Critical (3 bug)**: `BUG-001`, `BUG-002`, `BUG-023`
- **P1 – High (6 bug)**: `BUG-003`, `BUG-004`, `BUG-005`, `BUG-007`, `BUG-008`, `BUG-024`
- **P2 – Medium (10 bug)**: `BUG-006`, `BUG-009`, `BUG-010`, `BUG-012`, `BUG-014`, `BUG-015`, `BUG-016`, `BUG-017`, `BUG-025`, `BUG-026` *(cộng 2 hạng mục thiếu tính năng từ `TC-009` phân trang và `TC-017` bộ chọn số lượng / sản phẩm liên quan PDP)*
- **P3 – Low (8 bug)**: `BUG-011`, `BUG-013`, `BUG-018`, `BUG-019`, `BUG-020`, `BUG-021`, `BUG-022`, `BUG-027`
