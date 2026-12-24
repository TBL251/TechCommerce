# Test Execution Report (Milestone 5)

## 1. Maven Automated Tests (`.\mvnw.cmd -o test` tại `E:\TechCommerce-remediation`)
- **Test suites**: `35`
- **Tests run**: `177` (tăng +1 so với baseline `176` nhờ thêm test `failedLoginsFromAttackerIpDoNotLockOutVictimOnDifferentIp`)
- **Passed**: `177` | **Failures**: `0` | **Errors**: `0` | **Skipped**: `0`
- **Total time**: `01:24 min` (`BUILD SUCCESS`)
- **JaCoCo**: Đã phân tích `128` classes (`target/jacoco.exec`).

## 2. Real Browser Automation (Playwright Chrome + Edge tại `http://localhost:8089`)

| Nhóm kiểm thử | Kết quả | Chi tiết xác minh |
|---|---|---|
| Header Brand & `link-name` (`REM-07`) | **PASS** | `brandVisible=true`, `aria-label="Trang chủ TechCommerce"`, `axe-core` `[]` trên `/` |
| Catalog Labels & Inverted Price (`REM-11`, `REM-18`) | **PASS** | `minPrice`/`maxPrice` đủ `aria-label`; `/products?minPrice=90000000&maxPrice=10000000` trả `swapNotice=1, cards=12`; `axe-core` `[]` |
| PDP Default Variant, Sticky Bar, Contrast, Badges (`REM-04`, `09`, `10`, `17`) | **PASS** | `defaultVariantId=1`, `stickyInert=true`, `dupBadgeCount=0`, `axe-core` `[]` |
| Direct E2E Checkout (`REM-01`, `REM-04`) | **PASS** | Thêm thẳng từ PDP (`guestCartItems=1`) -> Login Merge -> `/checkout` (`.u443-ring: none`, `.u443-c.is-sel` 2 thẻ có viền) -> Đặt COD `TC-20261224-3D64C5FD` -> Hủy đơn sạch trên DB local |
| Admin Console & Contrast & CSV (`REM-09`, `REM-12`, `RSK-03`) | **PASS** | `unloadErrors=0`, `axe-core` `/admin/chat` `[]` (từ 34 lỗi về 0), `/admin/dashboard/export.csv` HTTP `200` |
| Profile & Register Contrast (`REM-09`) | **PASS** | `REGISTER_AXE: 0 []`, `PROFILE_AXE: 0 []` |
| Responsive 5 Viewports × 5 Routes (`REM-02`, `REM-08`) | **PASS** | `OVERFLOWS: 0` trên toàn bộ 25 tổ hợp (`1920`, `1366`, `768`, `390`, `320`) |
| Cross-Browser Microsoft Edge `1366x768` (`REM-05`) | **PASS** | `brokenImgs=0` trên `/products/macbook-pro-14-m4` |
| CSP Report-Only (`REM-14` / `RSK-01`) | **PASS** | Header `Content-Security-Policy-Report-Only` hiện diện không chứa `'unsafe-inline'` ở `script-src` |
