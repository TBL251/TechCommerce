# 05 – Thứ tự ưu tiên khắc phục (Remediation Priority)

Ưu tiên (`P0–P3`) được xác định dựa trên tổng hợp 7 tiêu chí: Business Impact, Security Risk, Data Integrity, Exploitability, Dependencies, Implementation Complexity và Regression Risk — không chỉ sao chép máy móc từ Severity.

| Thứ tự | Bug ID | Severity | Priority | Lý do xếp hạng ưu tiên | Độ phức tạp | Rủi ro hồi quy |
|---:|---|---|---|---|---|---|
| 1 | **REM-01** | High | **P0** | Lỗi trực quan rõ rệt ngay bước thanh toán `/checkout` (viền xanh cắt ngang chữ COD), tác động trực tiếp độ tin cậy và tỷ lệ hoàn tất đơn hàng. | Thấp – TB | Thấp |
| 2 | **REM-02** | High | **P0** | Tràn ngang `+182px` trên trang danh mục `/products` ở mobile `390px` (lưu lượng mua sắm chính), làm vỡ trải nghiệm duyệt sản phẩm. | Thấp | Thấp |
| 3 | **REM-06** | High | **P1** | Rủi ro bảo mật khả năng khai thác dễ (`V5-14`): bất kỳ ai biết email đều khóa được đăng nhập của nạn nhân 15 phút. | Trung bình | Trung bình |
| 4 | **REM-04** | High | **P1** | Ma sát chuyển đổi trực tiếp trên PDP: người dùng thấy sẵn giá & SKU nhưng bấm "Thêm vào giỏ" bị báo lỗi. | Thấp – TB | Trung bình |
| 5 | **REM-03** | High | **P1** | Nút chat nổi che nút `"Chọn bản"` trên mobile và link footer trên desktop. | Thấp | Thấp |
| 6 | **REM-05** | High | **P1** | 4 ảnh không hiển thị trên Microsoft Edge tại trang sản phẩm — cần điều tra và vá triệt để tương thích trình duyệt. | Thấp – TB | Thấp |
| 7 | **REM-07** | Medium | **P1** | Tên thương hiệu `TechCommerce.` biến mất hoàn toàn khỏi header trên mọi màn hình và gây lỗi WCAG Serious `link-name` trên toàn bộ 13 trang storefront. Là điều kiện tiên quyết của `REM-08`. | Thấp | Thấp |
| 8 | **REM-08** | Medium | **P2** | Tràn ngang ở `320x568` làm cắt cụt nút `"← Trang chủ"` trên `/auth/login`. Phụ thuộc `REM-07`. | Thấp | Thấp |
| 9 | **REM-09** | Medium | **P2** | 34 phần tử vi phạm tương phản màu WCAG AA trên `/admin/chat`, cùng nhãn `5★` trên PDP và nhãn mật khẩu. | Thấp | Thấp |
| 10 | **REM-10** | Medium | **P2** | `#tc-pdp-sticky-bar` vi phạm `aria-hidden-focus` trên PDP. Phụ thuộc `REM-04`. | Thấp | Thấp |
| 11 | **REM-11** | Medium | **P2** | 2 ô nhập giá trên `/products` thiếu label/aria-label. | Rất thấp | Rất thấp |
| 12 | **REM-12** | Medium | **P2** | Lỗi Console `Permissions policy violation: unload` xuất hiện trên mọi trang Admin. | Trung bình | Thấp |
| 13 | **REM-13** | Medium | **P2** | Trang Admin mất `3.5s–4.5s` để tải ở môi trường local; cần profiling và tối ưu truy vấn. | Trung bình – Cao | Trung bình |
| 14 | **REM-15** | Medium | **P2** | Ảnh `Dell UltraSharp U2723QE` dính watermark `"SWIFT WARE"` gây giảm uy tín bán lẻ. | Rất thấp | Rất thấp |
| 15 | **REM-16** | Medium | **P2** | Vùng chạm nhỏ `< 24x24px` trên mobile ảnh hưởng khả năng bấm và chuẩn WCAG 2.2 AA 2.5.8. | Trung bình | Thấp |
| 16 | **REM-14** | Medium | **P2** | Loại bỏ `'unsafe-inline'` khỏi CSP `script-src` — có rủi ro hồi quy JS cao nhất nên xếp cuối chuỗi sửa đổi trước `M5`. | Cao | **Cao** |
| 17 | **REM-17** | Low | **P3** | Trùng 2 badge `Giảm 9%` trên thẻ `ASUS Zenbook 14 OLED`. | Rất thấp | Rất thấp |
| 18 | **REM-18** | Low | **P3** | Bộ lọc khoảng giá ngược `minPrice > maxPrice` trả rỗng không cảnh báo. | Thấp | Thấp |
| 19 | **REM-19** | Low | **P3** | Tối ưu UX giỏ hàng (thu gọn 10 mã voucher) và vị trí trust strip trên mobile `320px`. | Thấp | Thấp |
| 20 | **REM-20** | Low | **P3** | Dọn dữ liệu mẫu `"Khách Hàng Mẫu"` (cần xác nhận DB prod) và bổ sung cảnh báo `.env`. | Thấp | Thấp |

### Tổng hợp theo nhóm ưu tiên
- **P0 (2 bug)**: `REM-01`, `REM-02`
- **P1 (5 bug)**: `REM-03`, `REM-04`, `REM-05`, `REM-06`, `REM-07`
- **P2 (9 bug)**: `REM-08`, `REM-09`, `REM-10`, `REM-11`, `REM-12`, `REM-13`, `REM-14`, `REM-15`, `REM-16`
- **P3 (4 bug)**: `REM-17`, `REM-18`, `REM-19`, `REM-20`
