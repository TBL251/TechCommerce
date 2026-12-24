# Task Execution Log (`TASK-01` – `TASK-18`)

| Task ID | Bug ID | Trạng thái | Tệp đã thay đổi | Ghi chú kỹ thuật & kiểm thử |
|---|---|---|---|---|
| `TASK-01` | `REM-06` | DONE | `LoginAttemptService.java` (mới), `AuthController.java`, `AuthControllerTest.java` | Khóa đăng nhập theo `(IP, email)` với bounded map 10k key + TTL 15 phút; giữ tương thích kiểm tra DB audit `failedLoginAttempts`/`lockedUntil`. `AuthControllerTest` 6/6 PASS. |
| `TASK-02` | `REM-14` | DONE (Stage 1 RSK-01) | `SecurityConfig.java` | Kiểm kê 29 `on*=` + 12 inline `<script>`; bật `Content-Security-Policy-Report-Only` không có `'unsafe-inline'` ở `script-src`. Xác minh header HTTP PASS. |
| `TASK-03` | `REM-01` | DONE | `lucian-components.css` | Tắt `.u443-ring`, chuyển viền chọn sang CSS `.u443-c.is-sel`. Xác minh `after_04_checkout.png` PASS. |
| `TASK-04` | `REM-04` | DONE | `product/detail.jsp` | Pre-select `items[0]` trừ khi có `?chooseVariant=true`. Xác minh `defaultVariantId=1` và mua trực tiếp vào `/cart` PASS. |
| `TASK-05` | `REM-05` | DONE | `product/detail.jsp` | Đổi `loading="eager"` cho ảnh biến thể. Xác minh Edge `1366x768`: `0` ảnh lỗi. |
| `TASK-06` | `REM-02` | DONE | `product/list.jsp`, `main.css` | Thêm `min-w-0` cho cột grid và khóa `max-width: 100%` + `overflow-x: clip`. Xác minh `0` tràn ngang trên 5 viewport. |
| `TASK-07` | `REM-03` | DONE | `lucian-components.css`, `main.css`, `tc-motion.js` | Mobile FAB `40x40px`, `body.has-pdp-sticky .u450`, `footer` `padding-bottom: 5rem`. Xác minh `after_06_mobile390_products.png` PASS. |
| `TASK-08` | `REM-08` | DONE | `decorators/auth.jsp`, `lucian-components.css`, `main.css` | Thu gọn `.u447` (`scale(.76)`) dưới `380px` và padding header `320px`. Xác minh `after_07_mobile320_login.png` và `OVERFLOWS: 0`. |
| `TASK-09` | `REM-07` | DONE | `decorators/web.jsp`, `main.css` | Thay `min-[360px]:inline`/`min-[390px]:inline` bằng `.tc-brand-label`/`.tc-store-label` và thêm `aria-label` cho logo. `axe-core` 0 lỗi `link-name`. |
| `TASK-10` | `REM-16` | DONE | `main.css` | Tăng `min-height: 28px` + padding chạm cho liên kết footer mobile, giữ `0` tràn ngang `320px`. |
| `TASK-11` | `REM-09` | DONE | `admin/support/chat.jsp`, `product/detail.jsp`, `lucian-components.css`, `lucian-components.js` | Nâng tương phản nút xóa Q&A, `5★` (`#B45309`) và `.u036-word` (`var(--ux-ink-2)`). `axe-core` 0 lỗi contrast trên 4 trang. |
| `TASK-12` | `REM-10` | DONE | `product/detail.jsp`, `tc-motion.js` | Thêm `inert` và đồng bộ `stickyBar.inert = !show`. `axe-core` 0 lỗi `aria-hidden-focus`. |
| `TASK-13` | `REM-11` | DONE | `product/list.jsp` | Thêm `aria-label` cho `#filter-min-price` và `#filter-max-price`. |
| `TASK-14` | `REM-12` | DONE | `notifications.js`, `decorators/admin.jsp`, `decorators/web.jsp` | Dùng native `WebSocket` (`/ws/websocket`) trực tiếp, bỏ CDN `sockjs-client@1`. Xác minh `unloadErrors=0`. |
| `TASK-15` | `REM-13` | VERIFIED (No-op SQL) | Không sửa SQL để bảo toàn `RSK-03` | Local Postgres đã đạt Dashboard `1.01s` & Orders `0.81s`; giữ nguyên toàn vẹn KPI/CSV/STAFF scoping. |
| `TASK-16` | `REM-15` | BLOCKED | Không sửa | Chờ ảnh chính hãng sạch watermark từ chủ dự án (ảnh thay thế có sẵn bị dính chữ YouTube thumbnail). |
| `TASK-17` | `REM-17/18/19` | DONE | `product/_card.jsp`, `StorefrontUiController.java`, `product/list.jsp`, `cart/index.jsp`, `main.css` | Chống trùng badge, tự hoán đổi `minPrice > maxPrice`, thu gọn voucher `> 3`, trust strip mobile 2x2. |
| `TASK-18` | `REM-20` | DONE | `DemoDataSeeder.java` | Bổ sung cảnh báo log bảo vệ nếu `DB_URL` chứa `supabase.co` khi `seedOnStartup=true`. |
