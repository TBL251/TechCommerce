# 04 – Phân tích phạm vi ảnh hưởng và phụ thuộc (Impact & Dependency Analysis)

## 1. Phạm vi ảnh hưởng theo từng lớp hệ thống

| Lớp hệ thống | Các Bug tác động | Tệp / Module dùng chung | Mức độ nhạy cảm hồi quy |
|---|---|---|---|
| **Layout dùng chung (`web.jsp`, `auth.jsp`, `admin.jsp`)** | `REM-03`, `REM-07`, `REM-08`, `REM-12`, `REM-14`, `REM-16` | Ảnh hưởng mọi trang kế thừa SiteMesh decorator | **Cao** — một lỗi nhỏ trong `web.jsp` tác động đồng thời 13+ trang storefront |
| **CSS/JS Component dùng chung (`main.css`, `lucian-components.*`)** | `REM-01`, `REM-02`, `REM-03`, `REM-08`, `REM-09`, `REM-16` | Ảnh hưởng radio cards, chat FAB, thanh lọc, biểu mẫu mật khẩu | **Trung bình – Cao** — dễ gây xung đột giữa Light Mode và Dark Mode |
| **Luồng mua hàng cốt lõi (`detail.jsp`, `checkout.jsp`, `cart/index.jsp`)** | `REM-01`, `REM-04`, `REM-05`, `REM-10`, `REM-19` | Ảnh hưởng trực tiếp doanh thu và các test hồi quy `QaV5RegressionTest` | **Cao** — bắt buộc chạy lại toàn bộ E2E Guest -> Cart -> Login Merge -> Checkout -> Orders |
| **Catalog & Bộ lọc (`list.jsp`, `_card.jsp`, `StorefrontUiController`)** | `REM-02`, `REM-11`, `REM-17`, `REM-18` | Ảnh hưởng trang `/products` và mục sản phẩm tương tự trên PDP | **Trung bình** |
| **Backend Auth & Security (`AuthController`, `SecurityConfig`)** | `REM-06`, `REM-14` | Ảnh hưởng toàn bộ cơ chế đăng nhập, bảo vệ XSS/CSP và test `AuthControllerTest` | **Rất cao** — thay đổi CSP `'unsafe-inline'` có thể phá vỡ sự kiện JS nếu thực hiện trước khi ổn định JSP |
| **Backend Admin & Hiệu năng (`AdminUserController`, `AdminUiController`, `CommerceService`)** | `REM-13` | Ảnh hưởng báo cáo doanh thu, xuất CSV, phân quyền `ADMIN`/`STAFF` | **Trung bình – Cao** — không được làm sai lệch số liệu KPI và lọc theo `storeId` của `STAFF` |
| **Media & Dữ liệu vận hành** | `REM-15`, `REM-20` | Tệp ảnh sản phẩm, DB production | **Thấp** (riêng xóa dữ liệu seed production cần phê duyệt riêng) |

---

## 2. Sơ đồ phụ thuộc giữa các lỗi (Dependency Map)

```mermaid
flowchart TD
    M0["M0: Baseline Build & Test (35 suites) + 3 bước điều tra ngắn"]
    M0 --> R01["REM-01: Checkout u443-ring"]
    M0 --> R02["REM-02: /products .tc-cat-strip overflow"]
    M0 --> R04["REM-04: PDP pre-select default variant"]
    M0 --> R05["REM-05: Edge 4 broken images on PDP"]
    M0 --> R06["REM-06: IP-scoped login throttle (V5-14)"]
    M0 --> R12["REM-12: Admin unload console error"]
    M0 --> R13["REM-13: Admin slow load 3.5-4.5s"]

    R04 --> R10["REM-10: PDP sticky bar inert"]
    R07["REM-07: web.jsp brand text & link-name"] --> R08["REM-08: 320px header overflow"]
    R08 --> R16["REM-16: Mobile touch targets"]
    R03["REM-03: FAB overlap mobile"] --> R16
    R02 --> R11["REM-11: minPrice/maxPrice labels"]
    R11 --> R18["REM-18: minPrice > maxPrice swap"]

    R01 --> R14["REM-14: CSP remove unsafe-inline"]
    R04 --> R14
    R07 --> R14
    R10 --> R14
    R12 --> R14

    R14 --> M5["M5: Full Regression (Maven + Playwright Chrome & Edge + axe-core)"]
    R13 --> M5
    R16 --> M5
    R18 --> M5
```

### Quy tắc phụ thuộc quan trọng không được vi phạm
1. **`REM-14` (CSP bỏ `'unsafe-inline'`) PHẢI chạy SAU CÙNG trước bước Regression (`M5`)**: Nếu tách inline script/handler trước khi sửa `REM-01`, `REM-04`, `REM-07`, `REM-10`, `REM-12`, các thay đổi JSP ở những task trước sẽ gây xung đột hoặc tạo thêm inline handler mới.
2. **`REM-07` trước `REM-08` và `REM-16`**: Cả 3 đều chạm `web.jsp`. Hiện lại chữ `TechCommerce.` (`REM-07`) sẽ làm tăng chiều rộng header, nên phải sửa `REM-07` xong rồi mới tinh chỉnh breakpoint `320px` (`REM-08`) và kích thước vùng chạm (`REM-16`).
3. **`REM-04` trước `REM-10`**: Cả 2 cùng sửa `product/detail.jsp`, cần làm tuần tự để tránh xung đột merge.
4. **`REM-02` trước `REM-11` và `REM-18`**: Cả 3 cùng sửa `product/list.jsp`, nên gom theo thứ tự hoặc chạy tuần tự trên cùng nhánh.
5. **Các nhánh độc lập hoàn toàn có thể làm song song**:
   - `REM-06` (`AuthController.java`) độc lập với toàn bộ nhóm CSS/JSP storefront.
   - `REM-13` (Backend Admin query) độc lập với nhóm Storefront UI.
   - `REM-09` (`admin/support/chat.jsp` + màu sắc) và `REM-15` (ảnh sản phẩm) độc lập với Backend.

---

## 3. Danh sách Regression bắt buộc theo vùng ảnh hưởng

- **Sau khi sửa `REM-01` hoặc `REM-04`**: Bắt buộc chạy lại `QaV5RegressionTest`, `OrderCheckoutConcurrencyTest` và E2E Playwright luồng Guest -> PDP -> Cart -> Login Merge -> Checkout (cả PICKUP và DELIVERY, cả COD và VNPay) -> `/orders` -> Cancel.
- **Sau khi sửa `REM-06`**: Bắt buộc chạy lại `AuthControllerTest` và thêm test khóa theo IP không làm khóa tài khoản từ IP hợp lệ khác.
- **Sau khi sửa `REM-07`, `REM-08`, `REM-16`**: Bắt buộc chụp và kiểm tra tràn ngang (`scrollWidth <= clientWidth`) trên đủ 5 viewport (`1920x1080`, `1366x768`, `768x1024`, `390x844`, `320x568`) ở cả Light Mode và Dark Mode.
- **Sau khi sửa `REM-13`**: Bắt buộc chạy lại kiểm thử phân quyền `ADMIN` vs `STAFF` (đảm bảo `STAFF` vẫn chỉ thấy dữ liệu chi nhánh của mình trên Dashboard và `/admin/orders`) và kiểm tra nội dung file `/admin/dashboard/export.csv`.
- **Sau khi sửa `REM-14`**: Bắt buộc chạy lại toàn bộ kịch bản click tương tác trên trình duyệt thật (dropdown danh mục, đổi showroom, autocomplete, đổi biến thể PDP, tăng giảm số lượng giỏ hàng, mở/đóng chat widget, nút xóa xác nhận modal trên Admin) với 0 lỗi CSP Console.
