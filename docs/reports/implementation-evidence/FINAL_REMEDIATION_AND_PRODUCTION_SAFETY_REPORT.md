# Final remediation and production safety report — TechCommerce

- Project directory: `E:\TechCommerce`
- Repository: `https://github.com/TBL251/TechCommerce.git`
- Branch: `develop`
- Baseline commit: `2ae56cce7f104721d7ec51557eeb4152e3ae5a1a`
- Remediation commit: `d8dfd3d874d6d710cb6279541bcb5eac332759c2`
- Production URL: `https://techcommerce.store`
- Audit date: 2026-12-24

---

## 1. Executive summary

All code-level remediation items are complete, verified in Maven (`181/181` PASS across `37` suites) and real browsers (Google Chrome and Microsoft Edge), and pushed to `origin/develop` at commit `d8dfd3d874d6d710cb6279541bcb5eac332759c2`.

Key outcomes:
- `REM-14` (Content Security Policy Stage 2) is `FIXED & VERIFIED`: all `29` inline event handlers and `12` inline `<script>` blocks were moved into static JS (`theme-init.js` and `tc-pages.js`), `'unsafe-inline'` was removed from `script-src` in enforced `Content-Security-Policy`, and `Content-Security-Policy-Report-Only` was retired. Chrome and Edge reported `0` CSP violations, `0` console errors, and `0` uncaught page errors across storefront, checkout, and admin flows.
- `REM-15` (Dell UltraSharp U2723QE product photo) remains `BLOCKED`: `dell-u2723qe-front.jpg` carries a third-party `"SWIFT WARE"` watermark and `dell-u2723qe-arm.jpg` is a `"2025 Desk Setup"` YouTube thumbnail. Neither file was altered or replaced with an unlicensed or AI-generated image; a clean, licensed photo from the project owner is required.
- Full codebase audit found and fixed a High WebSocket Cross-Site WebSocket Hijacking (CSWSH) issue (`WebSocketConfig.java` previously used `.setAllowedOriginPatterns("*")` alongside cookie-based JWT auth). Allowed origins are now derived explicitly from `app.public-url` plus localhost dev origins.
- Read-only production audit on `https://techcommerce.store` found that plain `http://techcommerce.store/` responds with `HTTP/1.1 200 OK` instead of redirecting to HTTPS (`301`/`308`). Because HTTP-to-HTTPS redirect enforcement, Supabase restore drill verification, and pre-remediation Docker tagging require owner approval and production-side actions, the deployment gate decision is **CONDITIONAL GO** (no automatic deployment was performed).

---

## 2. Baseline git and preserved user files

Verification commands:
- `git rev-parse HEAD` -> `2ae56cce7f104721d7ec51557eeb4152e3ae5a1a` (exit `0`)
- `git remote -v` -> `origin https://github.com/TBL251/TechCommerce.git` (exit `0`)
- `git worktree list` -> `E:/TechCommerce [develop]`, plus two pre-existing Orca worktrees outside `E:\TechCommerce` (no new worktrees created)

All three user-preserved modified files kept identical SHA256 hashes before and after remediation:

| File | SHA256 (baseline) | SHA256 (post-remediation) | Status |
|---|---|---|---|
| `.gitignore` | `7250DD3C18DC9049C9807AE602524945D3394599C5243624F66325E397F6A252` | `7250DD3C18DC9049C9807AE602524945D3394599C5243624F66325E397F6A252` | Preserved |
| `src/main/resources/data/catalog-extra.json` | `5BD33E372C929C4F964484BEAC50BAF39892C5D1FC0147068A8CA53380B9AA95` | `5BD33E372C929C4F964484BEAC50BAF39892C5D1FC0147068A8CA53380B9AA95` | Preserved |
| `src/main/resources/data/product-specs.json` | `8C6E858A9443F730627856FC2D32B452867852C9FB2712DA72A08130E8E9B488` | `8C6E858A9443F730627856FC2D32B452867852C9FB2712DA72A08130E8E9B488` | Preserved |

Untracked user folders (`remediation-plan/`, `remediation-execution/`, `tools/product-bot/`, `implementation-evidence/FINAL_PROJECT_COMPLETION_REPORT.md`) were left untouched and excluded from the commit.

---

## 3. Issues found

| ID | Severity | Area | Summary | Status |
|---|---|---|---|---|
| `REM-14` | Medium | Security / CSP | Enforced `Content-Security-Policy` still allowed `'unsafe-inline'` in `script-src` due to 29 inline `on*=` handlers and 12 inline `<script>` blocks | FIXED & VERIFIED |
| `REM-15` | Medium | Media / Licensing | `dell-u2723qe-front.jpg` has `"SWIFT WARE"` watermark; `dell-u2723qe-arm.jpg` is a `"2025 Desk Setup"` YouTube thumbnail | BLOCKED (awaiting licensed owner asset) |
| `SEC-WS-01` | High | Backend / WebSocket | `WebSocketConfig.java:38` used `.setAllowedOriginPatterns("*")` while authenticating via `ACCESS_TOKEN` cookie (CSWSH risk) | FIXED & VERIFIED |
| `PROD-TLS-01` | High | Production / Cloudflare / Nginx | `http://techcommerce.store/` returns `HTTP/1.1 200 OK` instead of redirecting to `https://techcommerce.store/` | OPEN (requires Cloudflare/Nginx approval) |
| `TEST-CAT-01` | Low | Test resilience | `UiRoutesControllerTest:195` hardcoded `["apple","samsung","xiaomi"]` and count `4` for `may-tinh-bang`, failing when `catalog-extra.json` adds valid tablet products | FIXED & VERIFIED |

---

## 4. Root cause analysis

1. `REM-14`: Legacy JSP decorators (`admin.jsp`, `auth.jsp`, `web.jsp`) and views embedded theme bootstrap scripts, modal handlers, filter auto-submits, and confirmation dialogs inline. Because CSP blocks both inline `<script>` and inline `on*=` attributes once `'unsafe-inline'` is removed from `script-src`, Stage 1 had kept `'unsafe-inline'` active and used `Content-Security-Policy-Report-Only`.
2. `SEC-WS-01`: `StompEndpointRegistry.addEndpoint("/ws").setAllowedOriginPatterns("*")` accepted WebSocket handshakes from any origin. Because `WebSocketAuthInterceptor.beforeHandshake` reads `ACCESS_TOKEN` from cookies, a malicious origin could attempt cross-site WebSocket handshakes.
3. `PROD-TLS-01`: Cloudflare zone "Always Use HTTPS" is not forcing HTTP-to-HTTPS redirection, and `docker/nginx/default.conf` serves `listen 80;` directly without redirecting when `$http_x_forwarded_proto = "http"`.
4. `REM-15`: Product assets were sourced from third-party retailer/YouTube imagery rather than clean manufacturer press media.

---

## 5. Files modified and added

Committed in `d8dfd3d874d6d710cb6279541bcb5eac332759c2` (`20 files changed, 1052 insertions(+), 896 deletions(-)`):

- Backend security:
  - `src/main/java/com/techcommerce/config/SecurityConfig.java` — removed `'unsafe-inline'` from `script-src` in `CONTENT_SECURITY_POLICY` and removed redundant `Content-Security-Policy-Report-Only` writer.
  - `src/main/java/com/techcommerce/config/WebSocketConfig.java` — replaced `.setAllowedOriginPatterns("*")` with `resolveAllowedOrigins(publicUrl)` derived from `app.public-url` plus `http://localhost:*` and `http://127.0.0.1:*`.
- Static JS (new):
  - `src/main/webapp/assets/js/theme-init.js` — synchronous early dark-theme bootstrap (prevents FOUC without inline script).
  - `src/main/webapp/assets/js/tc-pages.js` — unified delegated `addEventListener` handlers and page modules (admin sidebar/modals, mobile nav drawer, order cancel/refund confirmations, catalog specs builder, admin chat Q&A modal, register password match/toggle, checkout fulfillment toggle, compare diff-only toggle, PDP gallery/qty/variant/specs modal/sticky CTA, product list filters/sort).
- JSP templates updated (0 inline `<script>`, 0 inline `on*=` remaining):
  - `src/main/webapp/WEB-INF/decorators/admin.jsp`
  - `src/main/webapp/WEB-INF/decorators/auth.jsp`
  - `src/main/webapp/WEB-INF/decorators/web.jsp`
  - `src/main/webapp/WEB-INF/jsp/admin/catalog/list.jsp`
  - `src/main/webapp/WEB-INF/jsp/admin/orders/list.jsp`
  - `src/main/webapp/WEB-INF/jsp/admin/support/chat.jsp`
  - `src/main/webapp/WEB-INF/jsp/auth/register.jsp`
  - `src/main/webapp/WEB-INF/jsp/order/checkout.jsp`
  - `src/main/webapp/WEB-INF/jsp/order/list.jsp`
  - `src/main/webapp/WEB-INF/jsp/product/compare-wishlist.jsp`
  - `src/main/webapp/WEB-INF/jsp/product/detail.jsp`
  - `src/main/webapp/WEB-INF/jsp/product/list.jsp`
- Tests:
  - `src/test/java/com/techcommerce/common/AuditRemediationTest.java` — asserts enforced `script-src 'self' https://cdn.jsdelivr.net https://static.cloudflareinsights.com`, no `'unsafe-eval'`, and no `Content-Security-Policy-Report-Only`.
  - `src/test/java/com/techcommerce/config/WebSocketConfigTest.java` — unit test verifying `resolveAllowedOrigins` never emits `*` and derives exact production and `www` origins.
  - `src/test/java/com/techcommerce/commerce/ProductDetailedSpecsTest.java` — verifies `js-edit-product-specs` in `admin/catalog/list.jsp` and `tcOpenProductSpecsModal` in `tc-pages.js`.
  - `src/test/java/com/techcommerce/common/UiRoutesControllerTest.java` — compares `may-tinh-bang` brands and total count against seeded DB records while asserting `apple`/`samsung`/`xiaomi` present and `dell` excluded.

---

## 6. Security changes summary

1. Enforced CSP header:
   `default-src 'self'; script-src 'self' https://cdn.jsdelivr.net https://static.cloudflareinsights.com; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com https://cdn.jsdelivr.net; font-src 'self' data: https://fonts.gstatic.com https://cdn.jsdelivr.net; img-src 'self' data: https:; connect-src 'self' ws: wss: https://cloudflareinsights.com; frame-ancestors 'self'; base-uri 'self'; form-action 'self'`
2. Eliminated `onclick="document.getElementById('detail-main-img').src='<c:out value="${img}"/>'"` in `product/detail.jsp:57`, replacing it with `data-gallery-src="<c:out value='${img}'/>"` read via `getAttribute`, removing JS-context string interpolation risk.
3. Applied `encodeURIComponent(id)` when building dynamic form action URLs in `tc-pages.js` for admin product specs and Q&A answers.
4. Eliminated wildcard WebSocket origin pattern (`*`) in `WebSocketConfig.java` to mitigate CSWSH.

---

## 7. REM-14 disposition

- Status: **FIXED & VERIFIED**
- Static verification command:
  - Scan for `\bon[a-z]+\s*=` across `src/main/webapp/**/*.{jsp,jspf,tag,html}` -> `0` matches (exit `0`).
  - Scan for `<script(?![^>]*\bsrc=)` across `src/main/webapp/**/*.{jsp,jspf,tag,html}` -> `0` matches (exit `0`).
  - Scan for `eval(`, `new Function(`, `document.write`, `setTimeout("...")` -> `0` executable uses (exit `0`).
- Runtime verification:
  - Strict enforcement was directly proven when Playwright attempted `page.addScriptTag({ content: AXE_SOURCE })` on the main context and Chrome blocked execution with `Executing inline script violates the following Content Security Policy directive 'script-src 'self' https://cdn.jsdelivr.net https://static.cloudflareinsights.com'`.
  - Across all tested storefront, auth, checkout, order, and admin flows on Chrome and Edge: `cspViolations: 0`, `consoleErrors: 0`, `pageErrors: 0`.

---

## 8. REM-15 disposition

- Status: **BLOCKED** (awaiting clean licensed asset from project owner)
- File locations:
  - `src/main/webapp/assets/images/products/dell-u2723qe-front.jpg` (`56,770` bytes) — visually inspected; contains `"SWIFT WARE"` retailer watermark and `"3 YEARS WARRANTY"` overlay.
  - `src/main/webapp/assets/images/products/dell-u2723qe-arm.jpg` (`126,260` bytes) — visually inspected; YouTube thumbnail displaying `"2025 Desk Setup"`.
  - Seed reference: `src/main/java/com/techcommerce/commerce/CommerceDataSeeder.java:135`.
- Policy compliance: No unlicensed image was downloaded and no synthetic AI image was created. Existing files remain untouched until the project owner supplies a clean, licensed Dell UltraSharp U2723QE photo.

---

## 9. Code review findings

- `CR-01`..`CR-04` from prior remediation (`2ae56cc`) were verified in source code and tests (`LoginAttemptService`, `DemoDataSeeder`, native WebSocket `/ws/websocket`, `overflow-x: clip`).
- New codebase audit findings:
  - `SEC-WS-01` (High): Wildcard WebSocket allowed origins in `WebSocketConfig.java` — **Fixed & Verified** in `d8dfd3d`.
  - Backend SQLi/XSS/Upload/Concurrency audit:
    - `0` native SQL queries (`nativeQuery=true`, `createNativeQuery`, `JdbcTemplate`).
    - `0` `escapeXml="false"` usages in JSP.
    - `0` sensitive log statements exposing passwords, tokens, secrets, or cookies.
    - `CloudinaryService.validateAndReadImage` enforces 5MB max size, extension allowlist (`jpg`/`jpeg`/`png`/`webp`), MIME allowlist, and `ImageIO` raster decoding / WEBP header verification.
    - Pessimistic write locks (`@Lock(LockModeType.PESSIMISTIC_WRITE)`) are in place on `BranchInventoryRepository`, `ShopOrderRepository`, `ReturnRequestRepository`, and `UserRepository`; session mutexes guard cart/checkout operations.

---

## 10. Maven test results

- Command: `.\mvnw.cmd test`
- Exit code: `0` (`BUILD SUCCESS`)
- Duration: `04:11 min`
- Summary: **`37` test suites, `181` tests run, `0` Failures, `0` Errors, `0` Skipped**
- JaCoCo report: `128` classes analyzed (`E:\TechCommerce\target\jacoco.exec`)
- Note on baseline run: The initial baseline run on `2ae56cc` reported `1` failure (`UiRoutesControllerTest:195`) caused solely by the user's uncommitted additions in `src/main/resources/data/catalog-extra.json` (Microsoft Surface tablet in `may-tinh-bang`). Updating `UiRoutesControllerTest` to assert exact equality against seeded `may-tinh-bang` records resolved the failure without weakening assertions or touching `catalog-extra.json`.

---

## 11. Browser test results (Chrome & Microsoft Edge)

Executed against isolated local build (`target/techcommerce.war`, port `8089`, `--spring.config.import=` disabled, local Docker PostgreSQL `localhost:5432/techcommerce`, Mailpit `localhost:1025`).

- **Google Chrome** (`C:\Program Files\Google\Chrome\Application\chrome.exe`):
  - Enforced `Content-Security-Policy` verified (`script-src 'self' https://cdn.jsdelivr.net https://static.cloudflareinsights.com`), `Content-Security-Policy-Report-Only`: absent (`null`).
  - `cspViolations`: `0`, `consoleErrors`: `0`, `pageErrors`: `0`.
  - Product sort auto-submit: `/products?sort=price_asc` (PASS).
  - PDP quantity stepper (`data-qty-step`): `1 -> 2` (PASS); specs modal open/Escape close: `true` (PASS).
  - Register confirm-password validation: `"Mật khẩu xác nhận chưa khớp."` and visibility toggle `password -> text` (PASS).
  - Customer login -> Checkout PICKUP hides address (`true`) -> COD order `#TC-20261224-6094951F` created -> Order cancelled cleanly (`HTTP 302`) (PASS).
  - Admin login -> `/admin/dashboard` WebSocket STOMP connected: `window._tcStompConnected === true` (PASS).
  - Admin `/admin/catalog` specs modal open (`true`) and pagination `?page=1` (`HTTP 200`) (PASS).
- **Microsoft Edge** (`C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`):
  - `cspViolations`: `0`, `consoleErrors`: `0`, `pageErrors`: `0`.
  - PDP `1366x768` broken images: `0` (PASS).
  - Admin `/admin/dashboard` WebSocket STOMP connected: `window._tcStompConnected === true` (PASS).
- **WCAG 2.2 AA (`axe-core`)**:
  - `0` critical/serious violations across all 6 routes: `/`, `/products`, PDP, `/auth/register`, `/profile`, `/admin/chat` (PASS).
- **Responsive layout**:
  - `0` horizontal overflows across all `25/25` viewport × route combinations (`1920x1080`, `1366x768`, `768x1024`, `390x844`, `320x568` × `/`, `/products`, PDP, `/auth/login`, `/cart`) (PASS).

---

## 12. Security audit results

| Control | Local (commit `d8dfd3d`) | Live Production (`2ae56cc`) | Status |
|---|---|---|---|
| CSP `script-src` without `'unsafe-inline'` | Enforced, verified 0 violations | Still Stage 1 (`'unsafe-inline'` + Report-Only) | Fixed in code; pending approved deploy |
| HSTS | Configured via HTTPS proxy/Spring | `max-age=31536000 ; includeSubDomains` | PASS |
| `X-Content-Type-Options` | `nosniff` | `nosniff` | PASS |
| `X-Frame-Options` / `frame-ancestors` | `SAMEORIGIN` / `'self'` | `SAMEORIGIN` / `'self'` | PASS |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | `strict-origin-when-cross-origin` | PASS |
| `Permissions-Policy` | `camera=(), microphone=(), geolocation=(), payment=()` | Present | PASS |
| Session cookie flags | `HttpOnly; SameSite=Lax` (`Secure` in `prod`) | `Secure; HttpOnly; SameSite=Lax` | PASS |
| HTTP -> HTTPS redirect | N/A local | `http://techcommerce.store/` returned `200 OK` | FAIL (`PROD-TLS-01`) |
| WebSocket Origin check (CSWSH) | Restricted to `app.public-url` + localhost | Wildcard `*` (`2ae56cc`) | Fixed in code (`d8dfd3d`) |
| WebSocket `/ws/websocket` auth | Enforced (`401` without JWT) | Enforced (`HTTP/1.1 401 Unauthorized` via Nginx) | PASS |

---

## 13. Production infrastructure audit (read-only)

- Containers (`docker ps -a`, untouched):
  - `techcommerce-prod-app`: `ghcr.io/tbl251/techcommerce:2ae56cce7f104721d7ec51557eeb4152e3ae5a1a`, `Up (healthy)`, `restart: unless-stopped`, port `127.0.0.1:18081->8080/tcp` (localhost-only, not exposed publicly).
  - `techcommerce-prod-nginx`: `nginx:1.27-alpine`, `Up 23 hours`, port `127.0.0.1:18080->80/tcp`.
  - `techcommerce-prod-tunnel`: `cloudflare/cloudflared:latest`, `Up 23 hours`, no exposed host ports.
- Nginx WebSocket routing (`docker/nginx/default.conf:81-93`):
  - `location /ws` proxies to `http://techcommerce_app/ws` with `proxy_http_version 1.1`, `Upgrade $http_upgrade`, `Connection $connection_upgrade`, and `3600s` read/send timeouts.
  - Live read-only probe `curl -sI -H "Upgrade: websocket" -H "Connection: Upgrade" https://techcommerce.store/ws/websocket` returned `HTTP/1.1 401 Unauthorized` with `Upgrade: websocket`, confirming end-to-end routing through Cloudflare Tunnel + Nginx to Spring Boot `WebSocketAuthInterceptor`.
- CI/CD safety (`.github/workflows/cd.yml`):
  - Self-hosted production deployment triggers only on push to `main` (or `workflow_dispatch`), not on `develop`. Pushing `d8dfd3d` to `develop` did not alter production.

---

## 14. Docker rollback readiness

Current running production image (recorded read-only, no tag modified):
- Image: `ghcr.io/tbl251/techcommerce:2ae56cce7f104721d7ec51557eeb4152e3ae5a1a`
- Digest: `sha256:2085e27ef772d79d8c6f3a0f173b435f9b8936af862415af8f651ac8bcb39580`
- Local previous fallback image also cached: `ghcr.io/tbl251/techcommerce:3bb733d1e42fc28ffc2a9ea7f8451b077d4311f3` (`sha256:7ade308c4b59d551ff86c765c8260b5e36814dd1c390c88af3fc6cfb76a3a2c1`)

Proposed pre-deployment backup tag and rollback procedure (requires owner approval before execution):

```powershell
# 1. Create rollback tag before deploying new image
docker tag ghcr.io/tbl251/techcommerce:2ae56cce7f104721d7ec51557eeb4152e3ae5a1a techcommerce:pre-remediation

# 2. Rollback procedure if new release fails health checks or smoke tests
$env:APP_IMAGE = "techcommerce:pre-remediation"
docker compose -p techcommerce-prod -f docker-compose.prod.yml --env-file .env.prod up -d --no-build app
docker inspect techcommerce-prod-app --format "{{.State.Health.Status}}"
```

---

## 15. Database backup and migration readiness

- Flyway migrations: `0` new migrations added in this remediation (`V1` through `V11` unchanged). Schema is 100% backward-compatible with `2ae56cc` and `3bb733d`.
- Supabase Production database: not accessed or modified during this audit; no database ports are exposed by `docker-compose.prod.yml`.
- Gap to verify before Production deploy: automated Supabase daily backup / point-in-time recovery (PITR) status and a tested restore drill were not verifiable from local read-only tooling because Supabase dashboard/CLI credentials are outside local scope. Project owner must verify a fresh Supabase backup snapshot before deployment.

---

## 16. Performance results (read-only production latency probe)

Single non-intrusive HTTPS GET probes against `https://techcommerce.store`:
- `GET /` -> `HTTP 200`, `TTFB=0.569s`, `Total=0.627s`
- `GET /products` -> `HTTP 200`, `TTFB=0.594s`, `Total=0.693s`
- `GET /api/health` -> `HTTP 200`, `TTFB=0.490s`, `Total=0.490s`

Full Lighthouse CWV (LCP, INP, CLS) against Production should be measured after approved deployment of `d8dfd3d`.

---

## 17. Commit hash

- Local commit on `develop`: `d8dfd3d874d6d710cb6279541bcb5eac332759c2`
- Commit message: `fix: complete remaining remediation and production hardening`
- `git diff --check`: exit `0`
- Secrets scan: `0` leaks

---

## 18. Remote synchronization

- Command: `git fetch origin; git push origin develop; git rev-parse develop origin/develop`
- Result: `2ae56cc..d8dfd3d  develop -> develop` (fast-forward, no force push)
- Verified SHA match:
  - `develop`: `d8dfd3d874d6d710cb6279541bcb5eac332759c2`
  - `origin/develop`: `d8dfd3d874d6d710cb6279541bcb5eac332759c2`

---

## 19. Remaining risks and open items

1. `PROD-TLS-01` (High): Plain `http://techcommerce.store/` currently serves `200 OK` without redirecting to HTTPS. Enable Cloudflare "Always Use HTTPS" (and/or add an Nginx `$http_x_forwarded_proto = "http"` `301` redirect after approval).
2. `REM-15` (Medium — `BLOCKED`): `dell-u2723qe-front.jpg` still has the `"SWIFT WARE"` watermark until the project owner supplies a clean, licensed Dell UltraSharp U2723QE image.
3. Database backup/restore drill: Verify current Supabase backup/PITR snapshot in the Supabase dashboard before deploying.
4. Docker pre-remediation tag: Execute `docker tag ... techcommerce:pre-remediation` immediately before deploying the new image.

---

## 20. Production deployment decision

**Decision: CONDITIONAL GO (NOT DEPLOYED — REQUIRES SEPARATE OWNER APPROVAL)**

Code and regression gates on `develop` (`d8dfd3d`) are complete and verified (`REM-14` CSP enforcement PASS, `SEC-WS-01` CSWSH fixed, `181/181` Maven PASS, Chrome + Edge + WebSocket + axe-core + 25/25 responsive PASS). Deployment to `https://techcommerce.store` may proceed only after the project owner explicitly approves and completes:
1. Enable HTTP -> HTTPS redirect on Cloudflare ("Always Use HTTPS") or approve the Nginx redirect update (`PROD-TLS-01`).
2. Confirm a fresh Supabase backup snapshot / restore readiness in the Supabase dashboard.
3. Tag the running production image `techcommerce:pre-remediation` before rollout.
4. Decide whether to include a clean licensed `dell-u2723qe-front.jpg` (`REM-15`) in this release or defer media replacement to a follow-up asset update.
