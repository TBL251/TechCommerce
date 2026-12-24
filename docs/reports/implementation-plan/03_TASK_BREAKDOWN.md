# Phân rã công việc triển khai chi tiết (Task Breakdown)

Mỗi task dưới đây được thiết kế đủ chi tiết để bàn giao trực tiếp cho AI Coding Agent hoặc Developer. Các tệp chưa đọc sâu được đánh dấu rõ `NEEDS INVESTIGATION`.

---

## PHASE 0 – Preparation & Baseline

### TASK-000: Thiết lập branch, chạy test baseline và sao lưu trước triển khai
| Field | Description |
|---|---|
| Task ID | `TASK-000` |
| Phase | Phase 0 – Preparation & Baseline |
| Related Bug | N/A (Nền tảng triển khai) |
| Objective | Thiết lập nhánh làm việc sạch, xác nhận 33 bộ test hiện có đều xanh và ghi nhận ảnh chụp/bản sao lưu trạng thái trước sửa |
| Current Problem | Chưa có nhánh remediation riêng và chưa khóa số liệu baseline CI/staging trước khi sửa |
| Root Cause | Quy trình chuẩn bị bắt buộc trước khi thay đổi hệ thống |
| Proposed Solution | Tạo nhánh `fix/audit-remediation` từ nhánh chính; chạy `./mvnw.cmd test` trên môi trường test H2; xác nhận staging Docker (`docker-compose.yml`); ghi lại tag Docker image production hiện tại để rollback |
| Files to Inspect | `pom.xml`, `docker-compose.yml`, `docker-compose.prod.yml`, `.github/workflows/*` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | Không sửa mã nguồn |
| Dependencies | Không |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | 100% test trong 33 bộ test hiện có PASS; nhánh `fix/audit-remediation` được tạo; bản tag image production hiện tại được ghi nhận |
| Test Cases | Toàn bộ `src/test/java/**` |
| Rollback Plan | Không áp dụng (chỉ đọc và tạo nhánh) |

---

## PHASE 1 – Critical & High Priority Fixes (P0 & P1)

### TASK-001: Đồng bộ tiêu đề `<h1>`, bảng thông số tiếng Việt và tồn kho khi đổi biến thể trên PDP
| Field | Description |
|---|---|
| Task ID | `TASK-001` |
| Phase | Phase 1 – Critical & High Priority (P0) |
| Related Bug | `BUG-001` |
| Objective | Khi chọn biến thể trên PDP, cập nhật nhất quán `<h1>`, giá, SKU, ảnh, bảng thông số tiếng Việt và tồn kho chi nhánh |
| Current Problem | `window.tcSelectVariant` giữ nguyên `<h1>` và bảng thông số `16GB/512GB`, đồng thời chèn khóa tiếng Anh viết thường (`cpu`, `ram`, `ssd`, `display`) vào `#variant-extra-specs`; tồn kho 8 chi nhánh không đổi |
| Root Cause | `detail.jsp:647-705` chỉ cập nhật giá/SKU/ảnh và đổ `JSON.parse(data-specs)` thô sang khối riêng mà không ánh xạ nhãn tiếng Việt hay cập nhật `<h1>`/tồn kho |
| Proposed Solution | Thêm `data-title` (hoặc tên biến thể) và từ điển ánh xạ khóa thông số sang nhãn tiếng Việt; cập nhật trực tiếp các dòng tương ứng trong bảng thông số thay vì hiển thị trùng lặp mâu thuẫn; kiểm tra xem tồn kho có theo `variantId` ở DB hay chỉ theo `productId` (`NEEDS INVESTIGATION` trong `StorefrontUiController.java` và `Inventory` entity) để cập nhật hoặc ghi chú rõ phạm vi tồn kho |
| Files to Inspect | `src/main/webapp/WEB-INF/jsp/product/detail.jsp`, `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `src/main/java/com/techcommerce/commerce/*` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | `src/main/webapp/WEB-INF/jsp/product/detail.jsp`, có thể thêm `StorefrontUiController.java` nếu bổ sung dữ liệu tồn kho theo biến thể |
| Dependencies | `TASK-000` |
| Risk | Trung bình (ảnh hưởng hiển thị mua hàng trên toàn bộ PDP) |
| Complexity | Trung bình |
| Acceptance Criteria | Đổi `Space Black 16GB/512GB` → `Silver 24GB/1TB` cập nhật `<h1>`, giá `42.990.000₫`, SKU `MBP14-M4-SL-1TB`, không còn mâu thuẫn `16GB` vs `24GB` và không còn khóa tiếng Anh viết thường; reload không lỗi JS |
| Test Cases | `TC-016`, `ProductDetailedSpecsTest`, `JspRenderingTest` |
| Rollback Plan | Revert commit của `TASK-001` |

### TASK-002: Vá khoảng trống breakpoint header tại `1024px–1279px`
| Field | Description |
|---|---|
| Task ID | `TASK-002` |
| Phase | Phase 1 – Critical & High Priority (P0) |
| Related Bug | `BUG-002` |
| Objective | Đảm bảo ở mọi chiều rộng màn hình (đặc biệt `1024px`) luôn có nút `"Danh mục"` hoặc nút menu hamburger |
| Current Problem | `Danh mục` dùng `hidden xl:block` (`>=1280px`), trong khi nút hamburger dùng `lg:hidden` (`<1024px`), tạo vùng mù không có menu từ `1024px` đến `1279px` |
| Root Cause | Lệch ngưỡng breakpoint `xl` và `lg` trong `web.jsp:59` và `web.jsp:283,290` |
| Proposed Solution | Đổi nút `"Danh mục"` sang `hidden lg:block` (hoặc đổi nút hamburger và `#mobile-nav-drawer` sang `xl:hidden`) sao cho hai điều kiện bù nhau khít 100%, không chồng lấn và không trống |
| Files to Inspect | `src/main/webapp/WEB-INF/decorators/web.jsp` |
| Files Expected to Change | `src/main/webapp/WEB-INF/decorators/web.jsp` |
| Dependencies | `TASK-000` |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | Ở `1024×768`, `1279×768`, `1280×800`, `768×1024` đều có đúng 1 cơ chế điều hướng hiển thị và bấm mở được; 0 tràn ngang |
| Test Cases | `TC-039`, `TC-040` |
| Rollback Plan | Revert commit `web.jsp` |

### TASK-003: Bật cờ `Secure` và `SameSite=Lax` cho cookie phiên `JSESSIONID` trên production
| Field | Description |
|---|---|
| Task ID | `TASK-003` |
| Phase | Phase 1 – Critical & High Priority (P0) |
| Related Bug | `BUG-023` |
| Objective | Mọi cookie phiên `JSESSIONID` phát ra trên HTTPS production đều có đủ `HttpOnly; Secure; SameSite=Lax` |
| Current Problem | `Set-Cookie: JSESSIONID=...; Path=/; HttpOnly` thiếu `Secure` và `SameSite` |
| Root Cause | `application-prod.yml` mới cấu hình `app.cookie-secure: true` cho cookie tùy chỉnh, chưa cấu hình `server.servlet.session.cookie.*` cho Tomcat |
| Proposed Solution | Thêm `server.servlet.session.cookie.http-only: true`, `secure: true`, `same-site: lax` vào `application-prod.yml`; xác minh không ảnh hưởng Google OAuth2 callback (SameSite=Lax hỗ trợ top-level GET redirect từ OAuth2 và VNPay return) |
| Files to Inspect | `src/main/resources/application-prod.yml`, `src/main/resources/application.yml`, `src/main/java/com/techcommerce/auth/OAuth2AuthenticationSuccessHandler.java` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | `src/main/resources/application-prod.yml` |
| Dependencies | `TASK-000` |
| Risk | Thấp (cần kiểm tra lại callback OAuth2 và VNPay GET return sau khi bật) |
| Complexity | Thấp |
| Acceptance Criteria | `curl -sI https://techcommerce.store/` và `/auth/login` trả về `JSESSIONID` có đủ `HttpOnly; Secure; SameSite=Lax`; đăng nhập, giỏ hàng và VNPay return vẫn hoạt động bình thường |
| Test Cases | `TC-051`, `SecurityAndRbacRegressionTest` |
| Rollback Plan | Bỏ 3 dòng `server.servlet.session.cookie.*` trong `application-prod.yml` và redeploy |

### TASK-004: Sửa xung đột CSP với Cloudflare Insights và đồng bộ chính sách CSP production
| Field | Description |
|---|---|
| Task ID | `TASK-004` |
| Phase | Phase 1 – Critical & High Priority (P1) |
| Related Bug | `BUG-003` |
| Objective | Chấm dứt hoàn toàn lỗi CSP chặn `static.cloudflareinsights.com` trên mọi trang và chuẩn hóa lộ trình bỏ `'unsafe-inline'` |
| Current Problem | Mọi trang ghi lỗi Console `net::ERR_FAILED (csp)` cho `beacon.min.js`; CSP vẫn có `'unsafe-inline'` trong `script-src`/`style-src` |
| Root Cause | `SecurityConfig.java:42-52` không cho phép `https://static.cloudflareinsights.com` trong `script-src`/`connect-src`, trong khi Cloudflare tự chèn Web Analytics beacon |
| Proposed Solution | (1) Xác nhận với quản trị Cloudflare: hoặc tắt Cloudflare Web Analytics auto-inject, hoặc bổ sung `https://static.cloudflareinsights.com` vào `script-src` và `https://cloudflareinsights.com` vào `connect-src`; (2) Xác minh đồng bộ bản build Docker production với `SecurityConfig.java` hiện tại; (3) Ghi nhận tách inline `<script>` sang file tĩnh ở đợt hardening tiếp theo để loại bỏ `'unsafe-inline'` |
| Files to Inspect | `src/main/java/com/techcommerce/config/SecurityConfig.java`, `docker/nginx/default.conf`, `src/test/java/com/techcommerce/common/SecurityAndRbacRegressionTest.java` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | `src/main/java/com/techcommerce/config/SecurityConfig.java`, test liên quan |
| Dependencies | `TASK-000` |
| Risk | Cao (cấu hình CSP sai có thể chặn Bootstrap/Lucian JS hoặc WebSocket) |
| Complexity | Trung bình |
| Acceptance Criteria | 0 lỗi CSP trong Console trên `/`, `/products`, PDP, `/cart`, `/auth/login`, `/admin/dashboard`; toàn bộ script, CSS, font và WebSocket hoạt động bình thường |
| Test Cases | `TC-002`, `TC-049`, `SecurityAndRbacRegressionTest` |
| Rollback Plan | Revert `SecurityConfig.java` về chính sách trước đó |

### TASK-005: Sửa phân loại vùng miền cho toàn bộ 8 chi nhánh
| Field | Description |
|---|---|
| Task ID | `TASK-005` |
| Phase | Phase 1 – Critical & High Priority (P1) |
| Related Bug | `BUG-004` |
| Objective | Phân loại chính xác 8 chi nhánh vào 3 miền: Bắc (`HN-01`, `HP-01`), Trung (`DN-01`, `HUE-01`, `NT-01`), Nam (`HCM-01`, `BD-01`, `CT-01`) |
| Current Problem | `health.jsp:168-170` chỉ nhận `DN` là Trung và `HCM` là Nam, đẩy 4 chi nhánh (`HUE-01`, `NT-01`, `BD-01`, `CT-01`) vào mặc định `NORTH` |
| Root Cause | Logic so khớp chuỗi thiếu mã chi nhánh trong `health.jsp` và chưa có nguồn sự thật chuẩn hóa miền trên entity `Store` |
| Proposed Solution | Phương án gọn không cần migration DB: cập nhật ánh xạ đầy đủ trong `Store.java` (helper method `getRegionKey()` dựa trên `code`/`city`) hoặc `health.jsp` + `store/list.jsp` (`NEEDS INVESTIGATION` kiểm tra xem `/stores` có logic tương tự không); viết unit test cho đủ 8 chi nhánh |
| Files to Inspect | `src/main/webapp/WEB-INF/jsp/health.jsp`, `src/main/webapp/WEB-INF/jsp/store/list.jsp` (`NEEDS INVESTIGATION`), `src/main/java/com/techcommerce/store/Store.java` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | `src/main/java/com/techcommerce/store/Store.java`, `src/main/webapp/WEB-INF/jsp/health.jsp`, `src/test/java/com/techcommerce/store/StoreControllerTest.java` |
| Dependencies | `TASK-000` |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | Tab `Miền Bắc` chỉ hiện 2 chi nhánh (`HN-01`, `HP-01`); `Miền Trung` hiện 3 chi nhánh (`DN-01`, `HUE-01`, `NT-01`); `Miền Nam` hiện 3 chi nhánh (`HCM-01`, `BD-01`, `CT-01`) |
| Test Cases | `TC-005`, `StoreControllerTest` |
| Rollback Plan | Revert commit `TASK-005` |

### TASK-006: Khắc phục tràn ngang `320px` trên tab chi nhánh và chống cắt nút hamburger
| Field | Description |
|---|---|
| Task ID | `TASK-006` |
| Phase | Phase 1 – Critical & High Priority (P1) |
| Related Bug | `BUG-005` |
| Objective | Đạt `0px` tràn ngang tại viewport `320×568` và hiển thị trọn vẹn nút hamburger trên header |
| Current Problem | Tab `"Miền Nam"` trong `.u039-tabs` tràn tới `329px`; nút hamburger sát mép phải bị scrollbar cắt |
| Root Cause | `.u039-tabs` không bọc xuống dòng hoặc cuộn ngang khi chiều rộng `<340px`; header thiếu không gian trên màn hình `320px` |
| Proposed Solution | Thêm `max-w-full overflow-x-auto` (hoặc `flex-wrap`) cho `.u039-tabs` trong `lucian-components.css` / `health.jsp`; thu gọn nhẹ padding/font thương hiệu dưới `360px` trong `web.jsp` |
| Files to Inspect | `src/main/webapp/WEB-INF/jsp/health.jsp`, `src/main/webapp/assets/css/lucian-components.css`, `src/main/webapp/WEB-INF/decorators/web.jsp` |
| Files Expected to Change | `src/main/webapp/assets/css/lucian-components.css`, `src/main/webapp/WEB-INF/decorators/web.jsp` |
| Dependencies | `TASK-002` (cùng chỉnh header `web.jsp`, không sửa song song) |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | Ở `320×568`: `document.documentElement.scrollWidth <= window.innerWidth`, tab `"Miền Nam"` không vượt khung, 4 cạnh viền nút hamburger hiển thị đủ |
| Test Cases | `TC-042` |
| Rollback Plan | Revert commit CSS/JSP |

### TASK-007: Thay ảnh sản phẩm dính watermark và tự host ảnh hero banner
| Field | Description |
|---|---|
| Task ID | `TASK-007` |
| Phase | Phase 1 – Critical & High Priority (P1) |
| Related Bug | `BUG-008` |
| Objective | Loại bỏ toàn bộ ảnh dính watermark cửa hàng khác (`SWIFT WARE`, logo lạ) và chuyển ảnh hero về lưu nội bộ `/assets/images/` |
| Current Problem | Ảnh `dell-u2723qe-front.jpg` có watermark `SWIFT WARE` và tem bảo hành bị cắt; ảnh `Corsair RM850e` có logo lạ; hero banner dùng URL ngoài `lh3.googleusercontent.com` |
| Root Cause | Dữ liệu ảnh mẫu/seed lấy từ nguồn không đồng nhất và trỏ URL bên thứ ba |
| Proposed Solution | Cung cấp ảnh sạch bản quyền (định dạng WebP) thay thế file trong `src/main/webapp/assets/images/products/` (`NEEDS INVESTIGATION` kiểm tra danh sách toàn bộ file ảnh đang có) và tải ảnh hero về `/assets/images/hero-banner.webp`, cập nhật tham chiếu trong `health.jsp` / `CommerceDataSeeder.java` (`NEEDS INVESTIGATION`) |
| Files to Inspect | `src/main/webapp/assets/images/**`, `src/main/webapp/WEB-INF/jsp/health.jsp`, `src/main/java/com/techcommerce/commerce/CommerceDataSeeder.java` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | Các tệp ảnh trong `src/main/webapp/assets/images/`, `health.jsp`, `CommerceDataSeeder.java` (nếu seed URL ngoài) |
| Dependencies | `TASK-000` (cần người dùng cung cấp/duyệt ảnh gốc sạch bản quyền) |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | `0` ảnh vỡ; không còn watermark bên thứ ba trên `Dell U2723QE` và `Corsair RM850e`; `0` request tải ảnh hero tới `lh3.googleusercontent.com` |
| Test Cases | `TC-007`, `TC-001` |
| Rollback Plan | Khôi phục các tệp ảnh và tham chiếu cũ qua git revert |

### TASK-008: Xử lý nút chat nổi che nội dung và lệch icon sau khi đóng
| Field | Description |
|---|---|
| Task ID | `TASK-008` |
| Phase | Phase 1 – Critical & High Priority (P1) |
| Related Bug | `BUG-007` |
| Objective | Nút chat nổi `.u450` không đè lên CTA, giá sản phẩm, hay liên kết footer ở mọi kích thước màn hình và giữ icon căn giữa sau khi đóng |
| Current Problem | Nút FAB đè lên `"Xem tất cả →"` (`1366px`/`1024px`), thẻ `"7 Ngày Đổi trả"` (`390px`), giá gốc (`375px`), CTA `"Hệ thống chi nhánh"` (`320px`) và `"Hỗ trợ"` ở footer; icon lệch góc trên phải sau khi đóng |
| Root Cause | Vị trí cố định góc phải dưới của `.u450` chưa phối hợp đệm đáy với trang/footer và CSS transition của `.u450-open svg` |
| Proposed Solution | Giảm kích thước FAB trên mobile (`44×44px`, `bottom: 14px; right: 14px`), tăng đệm dưới cho `<footer>` (nhất là trên mobile), sửa căn giữa flex/transform của icon `.u450-open` sau trạng thái đóng |
| Files to Inspect | `src/main/webapp/assets/css/lucian-components.css`, `src/main/webapp/WEB-INF/decorators/web.jsp` |
| Files Expected to Change | `src/main/webapp/assets/css/lucian-components.css`, `src/main/webapp/WEB-INF/decorators/web.jsp` |
| Dependencies | `TASK-006` (cùng chỉnh `lucian-components.css` và `web.jsp`) |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | Không che liên kết footer `"Hỗ trợ"` ở `1440px`; mở và đóng hộp chat 3 lần liên tiếp icon vẫn căn giữa chính xác; không đè nút CTA chính ở `390px`/`320px` |
| Test Cases | `TC-036`, `TC-R01` |
| Rollback Plan | Revert commit CSS/JSP |

---

## PHASE 2 – Functional & Reliability Improvements (P2)

### TASK-009: Cải thiện luồng thêm giỏ hàng sản phẩm đa biến thể trên `/products`
| Field | Description |
|---|---|
| Task ID | `TASK-009` |
| Phase | Phase 2 – Functional & Reliability (P2) |
| Related Bug | `BUG-006` |
| Objective | Loại bỏ cảm giác lỗi đỏ khi người dùng bấm nút mua trên thẻ sản phẩm đa biến thể ở `/products` |
| Current Problem | `StorefrontUiController.java:351` redirect về `/products/{slug}?chooseVariant=true` và gắn flash attribute `error` (hiển thị banner đỏ) |
| Root Cause | Thiết kế hiện tại dùng nút giỏ hàng giống sản phẩm đơn biến thể nhưng trả về trạng thái `error` |
| Proposed Solution | Trên `product/list.jsp`, với sản phẩm có `>1` biến thể, đổi nút hành động thành `"Chọn phiên bản"` (điều hướng trực tiếp tới PDP hoặc mở modal chọn nhanh); đồng thời trên `StorefrontUiController.java:142` đổi thông báo `?chooseVariant=true` từ `error` (đỏ) sang `message` trung tính; cập nhật `QaV5RegressionTest.java` tương ứng |
| Files to Inspect | `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `src/main/webapp/WEB-INF/jsp/product/list.jsp`, `src/test/java/com/techcommerce/commerce/QaV5RegressionTest.java` |
| Files Expected to Change | `StorefrontUiController.java`, `product/list.jsp`, `QaV5RegressionTest.java` |
| Dependencies | `TASK-001` |
| Risk | Trung bình (có test hồi quy `QaV5RegressionTest:140` đang kiểm tra redirect này) |
| Complexity | Trung bình |
| Acceptance Criteria | Bấm nút trên thẻ đa biến thể không còn hiển thị cảnh báo lỗi đỏ; người dùng chọn phiên bản và thêm giỏ thành công; `QaV5RegressionTest` PASS |
| Test Cases | `TC-019`, `QaV5RegressionTest` |
| Rollback Plan | Revert commit `TASK-009` |

### TASK-010: Thêm phản hồi validation khi gửi mã giảm giá rỗng trên `/cart`
| Field | Description |
|---|---|
| Task ID | `TASK-010` |
| Phase | Phase 2 – Functional & Reliability (P2) |
| Related Bug | `BUG-012` |
| Objective | Hiển thị thông báo rõ ràng khi bấm `"Áp dụng"` lúc ô mã giảm giá để trống |
| Current Problem | Bấm `"Áp dụng"` với ô rỗng tải lại trang im lặng, không báo lỗi |
| Root Cause | Input voucher trong `cart/index.jsp` thiếu `required` hoặc handler `POST /cart/voucher` không gắn thông báo khi chuỗi rỗng (`NEEDS INVESTIGATION` trong `StorefrontUiController.java`) |
| Proposed Solution | Thêm validation client (`required` + thông báo tiếng Việt) và kiểm tra phía server trả flash error `"Vui lòng nhập mã giảm giá."` khi `code` rỗng (trừ thao tác gỡ mã chủ động) |
| Files to Inspect | `src/main/webapp/WEB-INF/jsp/cart/index.jsp`, `src/main/java/com/techcommerce/common/StorefrontUiController.java` |
| Files Expected to Change | `src/main/webapp/WEB-INF/jsp/cart/index.jsp`, `StorefrontUiController.java` |
| Dependencies | `TASK-000` |
| Risk | Thấp (tránh phá vỡ nút gỡ mã nếu dùng chung endpoint `/cart/voucher`) |
| Complexity | Thấp |
| Acceptance Criteria | Bấm `"Áp dụng"` với ô trống hiển thị thông báo yêu cầu nhập mã; áp mã sai và mã hợp lệ (`TECH500K`) vẫn hoạt động đúng |
| Test Cases | `TC-024`, `TC-025` |
| Rollback Plan | Revert commit `TASK-010` |

### TASK-011: Sửa SiteMesh decorator cho `/admin` và thêm redirect chuẩn cho `/account` & `/staff`
| Field | Description |
|---|---|
| Task ID | `TASK-011` |
| Phase | Phase 2 – Functional & Reliability (P2) |
| Related Bug | `BUG-026`, `BUG-013`, `BUG-027` (phần routing) |
| Objective | `/admin` hiển thị đúng layout quản trị; `/account` chuyển hướng về `/profile`; `/staff` chuyển hướng về `/admin/dashboard` |
| Current Problem | `SiteMeshConfig.java:26` chỉ khai báo `/admin/*` nên `/admin` rơi vào `web.jsp`; `/account` và `/staff` trả về 404 |
| Root Cause | Thiếu ánh xạ đường dẫn chính xác `/admin` trong `SiteMeshConfig.java` và thiếu route redirect alias trong controller |
| Proposed Solution | Thêm `.addDecoratorPath("/admin", "/WEB-INF/decorators/admin.jsp")` trong `SiteMeshConfig.java` (hoặc redirect `/admin` → `/admin/dashboard`); thêm `GET /account` → `redirect:/profile` và `GET /staff` → `redirect:/admin/dashboard` (giữ nguyên rule `SecurityConfig.java:83,86`) |
| Files to Inspect | `src/main/java/com/techcommerce/config/SiteMeshConfig.java`, `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `src/test/java/com/techcommerce/config/SiteMeshConfigTest.java` |
| Files Expected to Change | `SiteMeshConfig.java`, `StorefrontUiController.java`, `SiteMeshConfigTest.java`, `UiRoutesControllerTest.java` |
| Dependencies | `TASK-000` |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | `/admin` render sidebar quản trị (không hiện header bán hàng); `/account` (chưa đăng nhập) về `/auth/login` và (đã đăng nhập) về `/profile`; `/staff` (STAFF/ADMIN) về `/admin/dashboard` |
| Test Cases | `TC-034`, `TC-035`, `TC-R10`, `SiteMeshConfigTest` |
| Rollback Plan | Revert commit `TASK-011` |

### TASK-012: Bổ sung phân trang cho trang danh mục `/products`
| Field | Description |
|---|---|
| Task ID | `TASK-012` |
| Phase | Phase 2 – Functional & Reliability (P2) |
| Related Bug | `TC-009` (Gap phát hiện trong Audit) |
| Objective | Giới hạn số sản phẩm mỗi trang (ví dụ `12` hoặc `16` sản phẩm/trang) kèm điều hướng trang giữ nguyên tham số lọc/sắp xếp |
| Current Problem | Toàn bộ `35` sản phẩm đổ trên 1 trang, kéo nặng tài nguyên và làm xấu LCP (`5.0s`) |
| Root Cause | Endpoint `GET /products` chưa áp dụng `Pageable` / điều khiển phân trang trên giao diện (`NEEDS INVESTIGATION` trong `StorefrontUiController.java` và `ProductRepository`) |
| Proposed Solution | Áp dụng `page` (mặc định `0` hoặc `1`) và `size` (`12`) ở backend, render thanh phân trang trong `product/list.jsp` giữ nguyên các query param `category`, `brand`, `priceRange`, `q`, `sort` |
| Files to Inspect | `src/main/java/com/techcommerce/common/StorefrontUiController.java`, `src/main/webapp/WEB-INF/jsp/product/list.jsp`, `src/main/java/com/techcommerce/commerce/ProductRepository.java` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | `StorefrontUiController.java`, `ProductRepository.java`, `product/list.jsp` |
| Dependencies | `TASK-009` (tránh xung đột trên `product/list.jsp` và `StorefrontUiController.java`) |
| Risk | Trung bình (ảnh hưởng các test kiểm tra số lượng kết quả trên `/products`) |
| Complexity | Trung bình |
| Acceptance Criteria | `/products` hiển thị tối đa `12` sản phẩm/trang; bấm Trang 2, Trước/Sau giữ nguyên bộ lọc & sắp xếp; số ảnh tải ban đầu giảm rõ rệt |
| Test Cases | `TC-008`, `TC-009` |
| Rollback Plan | Revert commit `TASK-012` |

### TASK-013: Bổ sung bộ chọn số lượng và khu vực sản phẩm liên quan trên PDP
| Field | Description |
|---|---|
| Task ID | `TASK-013` |
| Phase | Phase 2 – Functional & Reliability (P2) |
| Related Bug | `TC-017` (Gap phát hiện trong Audit) |
| Objective | Cho phép khách chọn số lượng (`1`..tồn kho tối đa) trước khi thêm vào giỏ và xem `4` sản phẩm liên quan cùng danh mục ở cuối PDP |
| Current Problem | PDP không có ô chọn số lượng và không có gợi ý sản phẩm tương tự |
| Root Cause | `detail.jsp:170-190` chỉ gửi form `/cart/add` với `productId` và `variantId` mặc định số lượng 1 |
| Proposed Solution | Thêm bộ chọn số lượng có biên `min=1`, `max=stock` truyền `quantity` vào form `/cart/add` (xác minh `StorefrontUiController` nhận tham số `quantity` — `NEEDS INVESTIGATION`); truy vấn 4 sản phẩm cùng danh mục loại trừ sản phẩm hiện tại và render ở cuối `detail.jsp` |
| Files to Inspect | `src/main/webapp/WEB-INF/jsp/product/detail.jsp`, `src/main/java/com/techcommerce/common/StorefrontUiController.java` |
| Files Expected to Change | `detail.jsp`, `StorefrontUiController.java` |
| Dependencies | `TASK-001` (cùng sửa `detail.jsp`) |
| Risk | Thấp |
| Complexity | Trung bình |
| Acceptance Criteria | Chọn số lượng `2` và bấm `"Thêm vào giỏ hàng"` cộng đúng `2` máy vào giỏ; nhập `0`/`-1`/`9999` bị chặn hợp lệ; hiển thị 4 sản phẩm liên quan bấm mở được |
| Test Cases | `TC-017`, `TC-018` |
| Rollback Plan | Revert commit `TASK-013` |

---

## PHASE 3 – UI/UX & Accessibility Improvements (P2 & P3)

### TASK-014: Đồng bộ trạng thái nút gạt Dark Mode khi chuyển trang
| Field | Description |
|---|---|
| Task ID | `TASK-014` |
| Phase | Phase 3 – UI/UX & Accessibility (P2) |
| Related Bug | `BUG-009` |
| Objective | Nút gạt `.u447-b` luôn hiển thị đúng trạng thái Mặt trăng (Dark) hoặc Mặt trời (Light) sau mọi lần điều hướng trang |
| Current Problem | Bật Dark Mode ở `/` rồi chuyển sang `/products` giữ nền tối nhưng nút gạt reset về hình mặt trời |
| Root Cause | `web.jsp:185`, `admin.jsp:206`, `auth.jsp:49` render cứng `aria-checked="false"` và hàm khởi tạo trong `lucian-components.js` chưa đồng bộ lại thuộc tính `aria-checked="true"` / class hiển thị từ `document.documentElement.getAttribute('data-theme')` |
| Proposed Solution | Trong `lucian-components.js` (khi `DOMContentLoaded` hoặc ngay trong init `.u447`), đọc `data-theme === 'dark'` và đồng bộ `aria-checked="true"` cho tất cả nút `.u447-b` (cả desktop lẫn mobile drawer) |
| Files to Inspect | `src/main/webapp/assets/js/lucian-components.js`, `src/main/webapp/WEB-INF/decorators/web.jsp`, `auth.jsp`, `admin.jsp` |
| Files Expected to Change | `src/main/webapp/assets/js/lucian-components.js` |
| Dependencies | `TASK-000` |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | Bật Dark Mode ở `/` → mở `/products` → mở PDP → reload: `aria-checked="true"` và giao diện nút gạt luôn hiển thị chế độ Mặt trăng đồng bộ |
| Test Cases | `TC-037` |
| Rollback Plan | Revert commit `lucian-components.js` |

### TASK-015: Sửa căn lề dọc `<select>` trên `/products` và thu gọn danh sách voucher khi giỏ trống
| Field | Description |
|---|---|
| Task ID | `TASK-015` |
| Phase | Phase 3 – UI/UX & Accessibility (P2/P3) |
| Related Bug | `BUG-010`, `BUG-011` |
| Objective | Văn bản trong `<select>` căn giữa chiều dọc chuẩn xác; thanh bên giỏ trống gọn gàng không xếp dọc 10 thẻ mã giảm giá |
| Current Problem | Chữ trong `"Thương hiệu"` và `"Sắp xếp sản phẩm"` sát viền trên; giỏ trống vẫn hiện đủ 10 thẻ mã giảm giá |
| Root Cause | Xung đột chiều cao/padding giữa Bootstrap 5 và Tailwind utility trên `<select>` trong `product/list.jsp`; `cart/index.jsp` render danh sách voucher không kiểm tra điều kiện giỏ trống |
| Proposed Solution | Chuẩn hóa `py-0 leading-normal` (hoặc gỡ class xung đột) cho `<select>` trong `product/list.jsp`; ẩn hoặc thu gọn khối 10 thẻ mã giảm giá vào `<details>` / chỉ hiển thị khi `cartItems` không rỗng trong `cart/index.jsp` |
| Files to Inspect | `src/main/webapp/WEB-INF/jsp/product/list.jsp`, `src/main/webapp/WEB-INF/jsp/cart/index.jsp`, `src/main/webapp/assets/css/main.css` |
| Files Expected to Change | `product/list.jsp`, `cart/index.jsp` |
| Dependencies | `TASK-010` (cùng sửa `cart/index.jsp`), `TASK-012` (cùng sửa `product/list.jsp`) |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | Chữ trong 2 `<select>` căn giữa ngang hàng mũi tên ở cả Light/Dark mode; giỏ trống không còn 10 thẻ voucher xếp dọc |
| Test Cases | `TC-010`, `TC-022`, `TC-R02` |
| Rollback Plan | Revert commit `TASK-015` |

### TASK-016: Khắc phục trọn gói các lỗi Accessibility (WCAG 2.2 AA & Lighthouse)
| Field | Description |
|---|---|
| Task ID | `TASK-016` |
| Phase | Phase 3 – UI/UX & Accessibility (P2) |
| Related Bug | `BUG-014`, `BUG-015`, `BUG-016`, `BUG-017`, `BUG-025` |
| Objective | Giải quyết toàn bộ vi phạm WCAG 2.2 AA đã phát hiện: thứ tự heading, `<nav>` landmark, `label-content-name-mismatch`, touch target `>=24×24px`, và accessibility cho odometer giỏ hàng |
| Current Problem | `/products` có `<h2>` trước `<h1>`; 4/5 trang thiếu `<nav>`; nút chi nhánh & giỏ hàng lỗi `label-content-name-mismatch`; 20% vùng chạm mobile `<24px`; odometer lộ chuỗi `"0123456789"` và chớp trắng |
| Root Cause | Thiếu `<nav>`, thiếu `aria-hidden="true"` trên icon Material, padding liên kết nhỏ (`16px` cao), và dải chữ số animation của odometer chưa ẩn khỏi accessibility tree |
| Proposed Solution | (1) Đưa `<h1>` lên trước `<h2>` trên `product/list.jsp`; (2) Bọc điều hướng chính và footer links bằng `<nav aria-label="...">` trong `web.jsp`; (3) Gắn `aria-hidden="true"` cho tất cả `<span class="material-symbols-outlined">` trang trí và đồng bộ `aria-label` chứa text hiển thị (`BUG-025`); (4) Tăng `min-h-[24px]` (khuyến nghị `min-h-[36px]`–`44px` cho nút bấm) cho liên kết/nút trên mobile; (5) Gắn `aria-hidden="true"` cho dải số cuộn của odometer, thêm `<span class="sr-only" aria-live="polite">` đọc giá trị thật và ổn định CSS tránh chớp trắng |
| Files to Inspect | `src/main/webapp/WEB-INF/decorators/web.jsp`, `src/main/webapp/WEB-INF/jsp/product/list.jsp`, `src/main/webapp/WEB-INF/jsp/cart/index.jsp`, `src/main/webapp/assets/css/lucian-components.css` |
| Files Expected to Change | `web.jsp`, `product/list.jsp`, `cart/index.jsp`, `lucian-components.css` |
| Dependencies | `TASK-008`, `TASK-015` (cùng sửa `web.jsp`, `product/list.jsp`, `cart/index.jsp`) |
| Risk | Trung bình (chạm nhiều file JSP/CSS chung) |
| Complexity | Trung bình |
| Acceptance Criteria | Lighthouse `label-content-name-mismatch` = `0` lỗi; `<h1>` luôn đứng trước `<h2>` trên `/products`; mọi trang có `<nav>`; `0` phần tử tương tác `<24×24px` tại `390px`; odometer không đọc `"0123456789"` và không chớp trắng |
| Test Cases | `TC-045`, `TC-R03`, `TC-R08` |
| Rollback Plan | Revert commit `TASK-016` |

### TASK-017: Tinh chỉnh các lỗi thẩm mỹ UI (P3) & vệ sinh dữ liệu mẫu
| Field | Description |
|---|---|
| Task ID | `TASK-017` |
| Phase | Phase 3 – UI/UX & Accessibility (P3) |
| Related Bug | `BUG-018`, `BUG-019`, `BUG-020`, `BUG-021`, `BUG-027` (phần UI) |
| Objective | Hoàn thiện các chi tiết giao diện nhỏ trên header, tìm kiếm, form đăng ký, bảng `/admin/users` và làm sạch dữ liệu đánh giá mẫu |
| Current Problem | Dropdown chi nhánh dính chữ mã (`BD-01`/`HUE-01`); autocomplete `RTX` dùng icon laptop; ô nhập lại mật khẩu thiếu nút mắt & kiểm tra khớp live; `/admin/users` gãy 2 dòng; PDP hiện `"Khách Hàng Mẫu"` |
| Root Cause | Thiếu `gap-3` ở `web.jsp:129`; icon tĩnh trong `lucian-components.js` (`u429`); thiếu toggle password trên `auth/register.jsp`; độ rộng cột bảng `admin/users/list.jsp`; dữ liệu seed review trên prod |
| Proposed Solution | Thêm `gap-3` vào item dropdown chi nhánh (`web.jsp`); ánh xạ icon theo danh mục sản phẩm cho autocomplete (`lucian-components.js`); thêm nút hiện/ẩn và kiểm tra khớp live cho `confirmPassword` (`auth/register.jsp`); thêm `whitespace-nowrap` / điều chỉnh độ rộng cột trên `admin/users/list.jsp`; chuẩn bị script SQL riêng (chỉ chạy khi được chủ hệ thống duyệt) để gỡ/ẩn đánh giá `"Khách Hàng Mẫu"` trên production |
| Files to Inspect | `web.jsp`, `lucian-components.js`, `src/main/webapp/WEB-INF/jsp/auth/register.jsp`, `src/main/webapp/WEB-INF/jsp/admin/users/list.jsp` |
| Files Expected to Change | `web.jsp`, `lucian-components.js`, `register.jsp`, `admin/users/list.jsp` |
| Dependencies | `TASK-016` |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | Dropdown chi nhánh có khoảng cách rõ; tìm `RTX` hiển thị đúng icon linh kiện/GPU; ô xác nhận mật khẩu có nút hiện/ẩn và báo lệch tức thì; bảng `/admin/users` không gãy dòng chữ trạng thái |
| Test Cases | `TC-R04`, `TC-R05`, `TC-R06`, `TC-R07`, `TC-R11` |
| Rollback Plan | Revert commit `TASK-017` |

---

## PHASE 4 – Performance & SEO Optimization (P1 & P2)

### TASK-018: Tối ưu Core Web Vitals (`LCP` từ `3.5s/5.0s` xuống `<= 2.5s`)
| Field | Description |
|---|---|
| Task ID | `TASK-018` |
| Phase | Phase 4 – Performance & SEO (P1) |
| Related Bug | `BUG-024` |
| Objective | Đưa `LCP` của `/` và `/products` đạt chuẩn Good (`<= 2.5 s`) và giảm tổng dung lượng tải xuống `< 1.2 MB` |
| Current Problem | Lighthouse đo `LCP 3.5 s` (`1,925 KiB`) trên `/` và `LCP 5.0 s` (`2,024 KiB`) trên `/products`; tải `28` file Google Fonts; phần lớn ảnh vẫn `.jpg`/`.png` và thiếu `width`/`height` |
| Root Cause | Ảnh hero/sản phẩm dung lượng lớn chưa chuyển WebP, tải quá nhiều biến thể font ngoài và chưa phân trang `/products` |
| Proposed Solution | (1) Chuyển đổi ảnh sản phẩm & hero sang `.webp` tối ưu dung lượng; (2) Thêm `<link rel="preload" as="image" fetchpriority="high">` cho ảnh hero trên `health.jsp` và ảnh chính PDP; (3) Bổ sung đủ `width` và `height` cho toàn bộ thẻ `<img>` còn thiếu; (4) Rà soát giảm weight Google Fonts trong `web.jsp:25` (chỉ giữ weight thực dùng) và tăng thời gian cache `/assets/` trong `docker/nginx/default.conf` (từ `5m` lên `7d` kèm query version `?v=...`) |
| Files to Inspect | `src/main/webapp/WEB-INF/decorators/web.jsp`, `src/main/webapp/WEB-INF/jsp/health.jsp`, `src/main/webapp/WEB-INF/jsp/product/list.jsp`, `docker/nginx/default.conf`, `src/main/webapp/assets/images/**` |
| Files Expected to Change | `web.jsp`, `health.jsp`, `product/list.jsp`, `docker/nginx/default.conf`, thư mục ảnh |
| Dependencies | `TASK-007` (thay ảnh sạch), `TASK-012` (phân trang `/products`) |
| Risk | Trung bình (tăng cache Nginx cần đảm bảo mọi file CSS/JS đều có tham số `?v=` mỗi khi phát hành) |
| Complexity | Cao |
| Acceptance Criteria | Đo lại Lighthouse: `LCP <= 2.5 s` trên `/` và `/products`, `CLS = 0`, Performance score `>= 90` trên `/` và `>= 85` trên `/products` |
| Test Cases | `TC-047`, `TC-048` |
| Rollback Plan | Revert commit `TASK-018` và khôi phục `default.conf` |

### TASK-019: Chuẩn hóa `content-language: vi-VN` và bổ sung `/sitemap.xml` + `/robots.txt`
| Field | Description |
|---|---|
| Task ID | `TASK-019` |
| Phase | Phase 4 – Performance & SEO (P3) |
| Related Bug | `BUG-022` |
| Objective | Phản hồi HTTP đúng ngôn ngữ tiếng Việt và có `/sitemap.xml` động cho công cụ tìm kiếm |
| Current Problem | Header trả về `content-language: en-US`; `/sitemap.xml` trả về HTTP `404` |
| Root Cause | Chưa cấu hình `LocaleResolver` mặc định `vi_VN` trong Spring MVC và chưa có endpoint sinh `sitemap.xml` (`NEEDS INVESTIGATION`) |
| Proposed Solution | Thiết lập `FixedLocaleResolver(Locale.forLanguageTag("vi-VN"))` (hoặc cấu hình tương đương); tạo controller `GET /sitemap.xml` (`application/xml`) liệt kê trang chủ, `/products`, `/stores` và danh sách slug sản phẩm đang bán (cho phép công khai trong `SecurityConfig.PUBLIC_PAGES`); thêm dòng `Sitemap: https://techcommerce.store/sitemap.xml` vào `/robots.txt` |
| Files to Inspect | `src/main/java/com/techcommerce/config/SecurityConfig.java`, `src/main/java/com/techcommerce/common/*` (`NEEDS INVESTIGATION`) |
| Files Expected to Change | Config Locale mới/hiện có, `SitemapController.java` (mới), `SecurityConfig.java`, `robots.txt` (`NEEDS INVESTIGATION`) |
| Dependencies | `TASK-004` (cùng chỉnh `SecurityConfig.java`) |
| Risk | Thấp |
| Complexity | Thấp |
| Acceptance Criteria | `GET /` trả về `content-language: vi-VN`; `GET /sitemap.xml` trả về HTTP `200` XML hợp lệ; `robots.txt` trỏ đúng tới `/sitemap.xml` |
| Test Cases | `TC-052`, `TC-R09` |
| Rollback Plan | Revert commit `TASK-019` |

---

## PHASE 5 – Regression Testing & Release Readiness

### TASK-020: Kiểm thử hồi quy toàn phần, xác minh trên Staging và chốt Go/No-Go
| Field | Description |
|---|---|
| Task ID | `TASK-020` |
| Phase | Phase 5 – Regression & Release Readiness |
| Related Bug | Toàn bộ `BUG-001` – `BUG-027` |
| Objective | Xác minh toàn bộ 27 lỗi đã đóng, không phát sinh regression và đạt ngưỡng chất lượng phát hành (`>= 90 / 100`) |
| Current Problem | Cần bằng chứng kiểm thử lại sau toàn bộ thay đổi ở Phase 1–4 |
| Root Cause | Cổng kiểm soát chất lượng bắt buộc trước khi đẩy lên production |
| Proposed Solution | Chạy `mvnw test` (33+ suite); triển khai bản build mới lên staging cô lập; chạy lại toàn bộ 52 test case + 11 test case bổ sung (`TC-R01`–`TC-R11`); kiểm tra đủ 9 viewport, Checkout + VNPay Sandbox, OTP Mailpit, RBAC `STAFF`/`ADMIN`, `Set-Cookie`, Lighthouse CWV và diễn tập rollback Docker image |
| Files to Inspect | Toàn bộ tài liệu `audit-report/*` và `implementation-plan/05_TEST_AND_ACCEPTANCE_PLAN.md` |
| Files Expected to Change | Không sửa mã nguồn (chỉ xuất báo cáo nghiệm thu mới) |
| Dependencies | Toàn bộ `TASK-001` – `TASK-019` |
| Risk | Thấp |
| Complexity | Trung bình |
| Acceptance Criteria | `0` lỗi S0/S1/S2 mở; 100% unit/integration test PASS; `LCP <= 2.5s`; `JSESSIONID` có `Secure; SameSite=Lax`; điểm tổng audit lại `>= 90 / 100` |
| Test Cases | Toàn bộ `TC-001`–`TC-052` + `TC-R01`–`TC-R11` |
| Rollback Plan | Không áp dụng (chỉ nghiệm thu trước release) |
