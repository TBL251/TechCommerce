# Regression Report (Milestone 5)

## 1. Hồi quy Backend & API
- `35 / 35` Maven test suites PASS (`177 / 177` tests, `0` failures, `0` errors).
- Không phát hiện hồi quy trên: Authentication, OTP, Password Reset, Address CRUD, Catalog Filter, Cart, Voucher, Checkout Concurrency, VNPay IPN signature, Order Cancel/Return, Notifications, Reviews, Support AI Chat, WebSocket Auth, Store Controller.

## 2. Hồi quy trình duyệt thật (Chrome & Microsoft Edge)
- **E2E Checkout**: Guest mở `/products/macbook-pro-14-m4` -> bấm trực tiếp "Thêm vào giỏ hàng" (biến thể mặc định `variantId=1` đã chọn sẵn) -> kiểm tra `/cart` -> đăng nhập `customer@techcommerce.store` -> giỏ hợp nhất -> `/checkout` (viền xanh `.u443-c.is-sel` ôm khít 1 thẻ) -> đặt COD `#TC-20261224-3D64C5FD` -> `/order/success` -> hủy đơn trên `/orders`. **PASS 100%**.
- **Accessibility (`axe-core` WCAG 2.2 AA)**:
  - `/` (Home): `0` critical/serious (trước: `1` `link-name`).
  - `/products`: `0` critical/serious (trước: `1` `link-name` + `2` unlabeled inputs).
  - `/products/macbook-pro-14-m4`: `0` critical/serious (trước: `3`: `aria-hidden-focus`, `color-contrast`, `link-name`).
  - `/auth/register` & `/profile`: `0` critical/serious (trước: `1` `color-contrast`).
  - `/admin/chat`: `0` critical/serious (trước: `34` `color-contrast`).
- **Responsive 5 Viewports (`1920x1080`, `1366x768`, `768x1024`, `390x844`, `320x568`) × 5 Routes**: `OVERFLOWS: 0` (trước: `5` lỗi tràn ngang).
- **Admin Console**: `0` lỗi `Permissions policy violation: unload` (trước: `2` lỗi mỗi trang).
- **Cross-Browser Edge `1366x768`**: `0` ảnh lỗi trên PDP.
