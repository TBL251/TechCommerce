# Phân tích phụ thuộc giữa các Task (Dependency Graph)

## 1. Sơ đồ phụ thuộc (Mermaid)

```mermaid
flowchart TD
    T0["TASK-000: Baseline & Branch"]

    subgraph P1["Phase 1: P0 & P1 Fixes"]
        T1["TASK-001: PDP Variant Sync (BUG-001)"]
        T2["TASK-002: Header 1024px Fix (BUG-002)"]
        T3["TASK-003: JSESSIONID Secure/SameSite (BUG-023)"]
        T4["TASK-004: CSP & Cloudflare Beacon (BUG-003)"]
        T5["TASK-005: Store Region Mapping (BUG-004)"]
        T6["TASK-006: 320px Overflow (BUG-005)"]
        T7["TASK-007: Clean Images & Self-host Hero (BUG-008)"]
        T8["TASK-008: Floating FAB Overlap (BUG-007)"]
    end

    subgraph P2["Phase 2: Functional & Reliability"]
        T9["TASK-009: Multi-variant Add-to-Cart UX (BUG-006)"]
        T10["TASK-010: Empty Voucher Feedback (BUG-012)"]
        T11["TASK-011: SiteMesh /admin & Redirects (BUG-026/013/027)"]
        T12["TASK-012: Catalog Pagination (TC-009)"]
        T13["TASK-013: PDP Qty & Related Products (TC-017)"]
    end

    subgraph P3["Phase 3: UI/UX & Accessibility"]
        T14["TASK-014: Dark Mode Toggle Sync (BUG-009)"]
        T15["TASK-015: Select Align & Empty Cart Vouchers (BUG-010/011)"]
        T16["TASK-016: WCAG 2.2 AA Bundle (BUG-014/015/016/017/025)"]
        T17["TASK-017: Cosmetic UI & Seed Hygiene (BUG-018..021/027)"]
    end

    subgraph P4["Phase 4: Performance & SEO"]
        T18["TASK-018: Lighthouse LCP Optimization (BUG-024)"]
        T19["TASK-019: vi-VN Header & Sitemap XML (BUG-022)"]
    end

    T20["TASK-020: Full Regression & Release Gate"]

    T0 --> T1 & T2 & T3 & T4 & T5 & T7 & T10 & T11 & T14
    T2 --> T6 --> T8 --> T16 --> T17
    T1 --> T9 --> T12 --> T15 --> T16
    T1 --> T13
    T10 --> T15
    T7 --> T18
    T12 --> T18
    T4 --> T19
    T3 & T5 & T11 & T13 & T14 & T17 & T18 & T19 --> T20
```

## 2. Nhóm Task có thể triển khai song song (Parallel Lanes)

Sau khi hoàn thành `TASK-000`, có thể tách thành **4 luồng song song an toàn** không chạm cùng file:

| Luồng song song | Danh sách Task | File chính sở hữu |
|---|---|---|
| **Lane A (Security & Routing Backend)** | `TASK-003` → `TASK-004` → `TASK-019` và `TASK-011` | `application-prod.yml`, `SecurityConfig.java`, `SiteMeshConfig.java` |
| **Lane B (Header / CSS / Layout chung)** | `TASK-002` → `TASK-006` → `TASK-008` → `TASK-016` → `TASK-017` | `web.jsp`, `lucian-components.css` |
| **Lane C (PDP & Catalog & Cart)** | `TASK-001` → (`TASK-009` → `TASK-012` → `TASK-015`) & `TASK-013`, `TASK-010` | `detail.jsp`, `list.jsp`, `cart/index.jsp`, `StorefrontUiController.java` |
| **Lane D (Store Data, Theme JS & Media)** | `TASK-005`, `TASK-014`, `TASK-007` → `TASK-018` | `Store.java`, `health.jsp`, `lucian-components.js`, `assets/images/**`, `nginx/default.conf` |

## 3. Các cặp Task CẤM triển khai đồng thời (Conflict Matrix)

| Cặp / Nhóm Task | File xung đột chung | Lý do không chạy song song |
|---|---|---|
| `TASK-002`, `TASK-006`, `TASK-008`, `TASK-016`, `TASK-017` | `WEB-INF/decorators/web.jsp`, `lucian-components.css` | Cùng sửa cấu trúc header, footer, nút FAB và thuộc tính ARIA trong cùng decorator |
| `TASK-001`, `TASK-013` | `WEB-INF/jsp/product/detail.jsp` | Cùng sửa khu vực mua hàng và script của trang chi tiết sản phẩm |
| `TASK-009`, `TASK-012`, `TASK-015`, `TASK-016` | `WEB-INF/jsp/product/list.jsp`, `StorefrontUiController.java` | Cùng sửa vòng lặp thẻ sản phẩm, bộ lọc, phân trang và tiêu đề `<h1>`/`<h2>` |
| `TASK-010`, `TASK-015`, `TASK-016` | `WEB-INF/jsp/cart/index.jsp` | Cùng sửa khu vực voucher và bộ đếm số lượng giỏ hàng |
| `TASK-004`, `TASK-019` | `SecurityConfig.java` | Cùng sửa cấu hình `PUBLIC_PAGES` và filter chain |
| `TASK-007`, `TASK-018` | `assets/images/**`, `health.jsp` | Cần chốt ảnh sạch trước khi nén hàng loạt sang WebP và đo lại LCP |

## 4. Tác động kiến trúc (DB, API Contract, Cross-Module)

- **Database Migration**: **Không bắt buộc** cho toàn bộ 20 task (`0` migration Flyway mới nếu dùng `Store.getRegionKey()` cho `TASK-005`). Riêng `BUG-018` (gỡ review `"Khách Hàng Mẫu"` trên production) là thao tác dữ liệu tách biệt, cần phê duyệt trước khi chạy.
- **Thay đổi API Contract**: Không phá vỡ API JSON công khai (`/api/products/suggest`, `/api/reviews/**`, `/api/chat/*`). `TASK-009` thay đổi hành vi chuyển hướng giao diện và cần đồng bộ `QaV5RegressionTest.java`.
- **Nguy cơ Regression cao nhất**:
  1. `TASK-004` (`SecurityConfig.java` CSP) — có thể vô tình chặn script/WebSocket nếu thiếu nguồn.
  2. `TASK-003` (`JSESSIONID` `SameSite=Lax`) — cần kiểm tra lại luồng chuyển hướng Google OAuth2 và VNPay return.
  3. `TASK-012` (Phân trang `/products`) — có thể làm fail test cũ kỳ vọng đủ 35 sản phẩm trên 1 trang.
  4. `TASK-016` (Chỉnh `web.jsp` và `lucian-components.css`) — tác động toàn bộ trang storefront.
