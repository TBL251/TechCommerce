# 12 – Kế hoạch sẵn sàng phát hành (Release Readiness Plan)

## 1. Bảng điều kiện Go / No-Go trước khi phát hành

Hệ thống chỉ đạt quyết định **GO** khi 100% các cổng kiểm soát (Quality Gates) bắt buộc dưới đây đạt **PASS**:

| Gate ID | Hạng mục kiểm soát | Tiêu chuẩn đạt (Go Criteria) | Mức độ bắt buộc |
|---|---|---|---|
| **G-01** | Lỗi P0 và P1 | `0` lỗi P0 mở (`REM-01`, `REM-02`); `0` lỗi P1 mở (`REM-03`..`REM-07`). | Bắt buộc (Blocker) |
| **G-02** | Bộ test tự động Maven | `mvnw.cmd test` đạt 100% PASS (toàn bộ 35 suite cũ + test mới cho `REM-06`, `REM-14`, `REM-18`). | Bắt buộc (Blocker) |
| **G-03** | Kiểm thử E2E độc lập (Antigravity QA) | Luồng Guest -> PDP -> Cart -> Login Merge -> Checkout COD -> `/orders` -> Cancel PASS 100%; Admin CSV export & Staff RBAC PASS 100%. | Bắt buộc (Blocker) |
| **G-04** | Bảo mật & Header | Không còn `V5-14` (IP lockout bypass test PASS); CSP không còn `'unsafe-inline'` ở `script-src` (`REM-14`); `JSESSIONID` trên HTTPS prod có `HttpOnly; Secure; SameSite=Lax`; CSRF trả 403. | Bắt buộc (Blocker) |
| **G-05** | Responsive & Cross-Browser | 0 tràn ngang trên 5 viewport (`1920`, `1366`, `768`, `390`, `320`); 0 ảnh lỗi trên Chrome và Microsoft Edge. | Bắt buộc (Blocker) |
| **G-06** | Accessibility WCAG 2.2 AA | `axe-core` đạt `0` lỗi `critical` và `0` lỗi `serious` trên tất cả các trang Storefront, Auth và Admin. | Bắt buộc |
| **G-07** | Console & Hiệu năng | 0 lỗi Console trên Storefront và Admin (`REM-12`); `/admin/dashboard` local `< 1.5s`; Lighthouse LCP production được đo lại xác nhận tiến bộ so với mốc `3.5s`/`5.0s` (`BUG-024`). | Bắt buộc |
| **G-08** | An toàn cấu hình Production | Xác minh `application-prod.yml` đặt `app.seed-demo-data: false`, `DB_URL` tách biệt môi trường dev, mật khẩu tài khoản mẫu trên production đã được đổi (theo cảnh báo QA V5). | Bắt buộc (Blocker) |

---

## 2. Danh sách Smoke Test ngay sau khi Deploy Production

Trong vòng 15 phút sau khi triển khai bản build mới lên `https://techcommerce.store`, thực hiện kiểm tra trực tiếp:
1. `GET /api/health`, `/robots.txt`, `/sitemap.xml` -> HTTP 200.
2. `curl -sI https://techcommerce.store/` -> xác nhận `Content-Security-Policy` (không `'unsafe-inline'` ở `script-src`), `X-Frame-Options: SAMEORIGIN`, `Set-Cookie: JSESSIONID=...; HttpOnly; Secure; SameSite=Lax`.
3. Mở `/` trên Chrome & Edge: chữ `TechCommerce.` hiển thị trên header, 0 lỗi Console, ảnh `Dell U2723QE` sạch watermark.
4. Mở `/products` ở `390x844`: `scrollWidth === 390`, nút Chat FAB không che nút `"Chọn bản"`.
5. Mở `/products/macbook-pro-14-m4`: biến thể mặc định đã chọn sẵn, bấm "Thêm vào giỏ hàng" vào `/cart` thành công.
6. Mở `/checkout`: khung viền radio card ôm khít đúng 1 lựa chọn, không cắt chữ.
7. Mở `/admin/dashboard` bằng tài khoản quản trị: 0 lỗi Console `unload`, tải nhanh, xuất CSV hoạt động.

---

## 3. Kế hoạch Rollback

Do toàn bộ 18 task trong đợt khắc phục này **không thay đổi schema cơ sở dữ liệu (0 Flyway migration mới)**:
1. **Điều kiện kích hoạt Rollback**: Phát hiện lỗi HTTP 500 trên luồng đặt hàng/đăng nhập, lỗi CSP chặn nút thanh toán/đăng nhập, hoặc sai lệch dữ liệu hiển thị KPI/tồn kho sau deploy.
2. **Quy trình Rollback**:
   - Đánh tag phiên bản Docker image ổn định hiện tại trước khi deploy bản mới (`techcommerce:pre-remediation`).
   - Khi cần rollback: chuyển `docker-compose.prod.yml` về tag `techcommerce:pre-remediation`, chạy `docker compose up -d --no-build`.
   - Kiểm tra lại `/api/health` và luồng đăng nhập/giỏ hàng trong 5 phút.
   - Không cần thao tác khôi phục schema DB.
