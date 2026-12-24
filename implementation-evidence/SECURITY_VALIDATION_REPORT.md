# Security Validation Report

| Hạng mục bảo mật | Trạng thái | Bằng chứng |
|---|---|---|
| **IP-Scoped Login Throttle (`REM-06` / `V5-14`)** | **PASS** | `LoginAttemptService` khóa cặp `(clientIp, email)` sau 5 lần sai (15 phút, bounded capacity 10.000 key chống OOM). Test `failedLoginsFromAttackerIpDoNotLockOutVictimOnDifferentIp` xác minh IP lạ (`198.51.100.10`) bị chặn `423 LOCKED`, trong khi nạn nhân ở IP khác (`203.0.113.20`) vẫn đăng nhập `302` thành công. |
| **CSP Staged Rollout (`REM-14` / `RSK-01`)** | **PASS (Stage 1)** | Kiểm kê thực tế phát hiện `29` inline `on*=` handlers và `12` inline `<script>` blocks trong `WEB-INF/**/*.jsp`. Đã bật `Content-Security-Policy-Report-Only` (`script-src 'self' https://cdn.jsdelivr.net https://static.cloudflareinsights.com`) tại `SecurityConfig.java` để thu thập vi phạm mà không phá vỡ tương tác. |
| **CSRF & Session Cookies** | **PASS** | CSRF enforcement giữ nguyên (403 khi thiếu token); `ACCESS_TOKEN`/`REFRESH_TOKEN` `HttpOnly`; `application-prod.yml` giữ `secure: true`, `same-site: lax`. |
| **RBAC & Store Isolation (`RSK-03`)** | **PASS** | Không thay đổi phân quyền trong `SecurityConfig.java` hay `storeId` scoping trong `AdminUserController`/`AdminUiController`; toàn bộ 35 bộ test gồm `AuthControllerTest`, `WebSocketAuthTest` và `Admin` tests PASS 100%. |
| **Database & Secrets Isolation (`RSK-05`)** | **PASS** | `E:\TechCommerce-remediation` không có tệp `.env`; mọi kiểm thử chạy trên H2 in-memory và PostgreSQL local `localhost:5432/techcommerce`; bổ sung cảnh báo `supabase.co` trong `DemoDataSeeder.java`; không có secrets trong `git diff`. |
