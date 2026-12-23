<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Báo cáo Doanh thu &amp; Vận hành - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <!-- Executive Header Banner + Real CSV Export -->
    <section class="tc-dash-hero p-5 sm:p-6 shadow-sm flex flex-wrap items-center justify-between gap-4">
        <div class="space-y-1.5">
            <div class="flex items-center gap-2 flex-wrap">
                <span class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full tc-branch-chip text-[11px] font-mono font-bold">
                    <span class="material-symbols-outlined text-[14px]">verified_user</span>
                    <span>VAI TRÒ: <c:out value="${currentUser.role}"/></span>
                </span>
                <span class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">
                    Dữ liệu thực từ DB
                </span>
                <c:if test="${not empty report}">
                    <span class="inline-flex items-center px-2.5 py-0.5 rounded-full bg-surface-container-low text-on-surface-variant text-[11px] font-mono">
                        Tổng ${report.totalOrders()} đơn · ${report.totalUnitsSold()} máy đã bán
                    </span>
                </c:if>
            </div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-0">Báo cáo Doanh thu &amp; Vận hành</h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Xin chào <strong><c:out value="${currentUser.fullName}"/></strong> (<span class="font-mono"><c:out value="${currentUser.email}"/></span>).
            </p>
        </div>

        <div class="flex items-center gap-2.5 flex-wrap">
            <!-- Lucian UX/UI Prompt #004 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#004 -->
            <div class="ux u004" data-state="idle" data-download-url="${ctx}/admin/dashboard/export.csv">
                <button class="u004-btn" type="button" aria-label="Xuất báo cáo doanh thu CSV">
                    <span class="u004-track" aria-hidden="true"><span class="u004-bar"></span></span>
                    <span class="u004-idle" aria-hidden="true">
                        <span class="u004-arw"><svg viewBox="0 0 24 24"><g class="u004-a"><path d="M12 4.5v11M7 11l5 5 5-5"/></g><path d="M5 19.5h14"/></svg></span>
                        <b>Xuất CSV</b><small>.csv</small>
                    </span>
                    <span class="u004-run" aria-hidden="true"><b class="u004-pct">0%</b><small class="u004-eta">Đang tạo CSV</small></span>
                    <span class="u004-ok" aria-hidden="true"><i><svg viewBox="0 0 16 16"><path d="M3.5 8.4l3 3 6-6.4"/></svg></i><span>Đã tải CSV</span></span>
                </button>
                <span class="u004-live" aria-live="polite"></span>
            </div>
            <a href="${ctx}/admin/orders"
               class="inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-primary text-on-surface text-xs font-semibold text-decoration-none transition-colors">
                <span class="material-symbols-outlined text-[17px] text-primary">receipt_long</span>
                <span>Đơn hàng</span>
            </a>
            <c:if test="${currentUser.role == 'ADMIN'}">
                <a href="${ctx}/admin/users"
                   class="inline-flex items-center justify-center gap-1.5 px-4 py-2 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold text-decoration-none shadow-sm transition-colors">
                    <span class="material-symbols-outlined text-[17px]">person_add</span>
                    <span>Quản lý Nhân sự</span>
                </a>
            </c:if>
        </div>
    </section>

    <!-- 6 Executive KPI Cards -->
    <section aria-label="Chỉ số tổng quan" class="tc-dash-grid-kpi">
        <div class="tc-kpi-card shadow-sm flex flex-col">
            <div class="h-1 bg-primary"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-3">
                <div class="flex items-center justify-between">
                    <span class="text-xs font-semibold text-on-surface-variant">Doanh thu ghi nhận</span>
                    <div class="w-9 h-9 rounded-xl bg-primary-fixed text-primary flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">payments</span></div>
                </div>
                <div>
                    <p class="font-mono text-xl font-bold text-on-surface tracking-tight mb-0"><c:out value="${not empty stats ? stats.netRevenueFormatted : '0₫'}"/></p>
                    <p class="text-[11px] text-on-surface-variant mt-1 mb-0">
                        Từ <strong class="font-mono text-on-surface">${not empty report ? report.paidOrders() : 0}</strong> đơn đã thanh toán · <strong class="font-mono text-on-surface">${not empty report ? report.totalUnitsSold() : 0}</strong> sản phẩm
                    </p>
                </div>
            </div>
        </div>

        <div class="tc-kpi-card shadow-sm flex flex-col">
            <div class="h-1 bg-secondary"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-3">
                <div class="flex items-center justify-between">
                    <span class="text-xs font-semibold text-on-surface-variant">Giá trị đơn trung bình (AOV)</span>
                    <div class="w-9 h-9 rounded-xl tc-mint-pill flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">bar_chart</span></div>
                </div>
                <div>
                    <p class="font-mono text-xl font-bold text-on-surface tracking-tight mb-0"><c:out value="${not empty report ? report.avgOrderValueFormatted : '0₫'}"/></p>
                    <p class="text-[11px] text-on-surface-variant mt-1 mb-0">
                        Tổng chiết khấu Voucher: <strong class="font-mono text-primary"><c:out value="${not empty report ? report.totalDiscountFormatted : '0₫'}"/></strong>
                    </p>
                </div>
            </div>
        </div>

        <div class="tc-kpi-card shadow-sm flex flex-col">
            <div class="h-1 bg-secondary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-3">
                <div class="flex items-center justify-between">
                    <span class="text-xs font-semibold text-on-surface-variant">Đơn hoàn tất &amp; Tỷ lệ</span>
                    <div class="w-9 h-9 rounded-xl tc-mint-pill flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">check_circle</span></div>
                </div>
                <div>
                    <div class="flex items-baseline justify-between gap-2">
                        <p class="font-mono text-xl font-bold text-on-surface mb-0"><c:out value="${not empty stats ? stats.completedOrders() : 0}"/></p>
                        <span class="px-2 py-0.5 rounded-full tc-mint-pill font-mono text-[11px] font-bold">${not empty report ? report.completionRatePercent() : 0}%</span>
                    </div>
                    <div class="tc-bar-track mt-2"><div class="tc-bar-fill" style="width:${not empty report ? report.completionRatePercent() : 0}%;"></div></div>
                </div>
            </div>
        </div>

        <div class="tc-kpi-card shadow-sm flex flex-col">
            <div class="h-1 bg-tertiary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-3">
                <div class="flex items-center justify-between">
                    <span class="text-xs font-semibold text-on-surface-variant">Đơn đang xử lý</span>
                    <div class="w-9 h-9 rounded-xl bg-tertiary-fixed text-tertiary flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">hourglass_top</span></div>
                </div>
                <div>
                    <p class="font-mono text-xl font-bold text-on-surface mb-0"><c:out value="${not empty stats ? stats.pendingOrders() : 0}"/></p>
                    <p class="text-[11px] text-on-surface-variant mt-1 mb-0">
                        Tổng đơn toàn kỳ: <strong class="font-mono text-on-surface">${not empty report ? report.totalOrders() : 0}</strong> · Đã hủy: <strong class="font-mono text-error">${not empty report ? report.cancelledOrders() : 0}</strong>
                    </p>
                </div>
            </div>
        </div>

        <div class="tc-kpi-card shadow-sm flex flex-col">
            <div class="h-1 bg-primary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-3">
                <div class="flex items-center justify-between">
                    <span class="text-xs font-semibold text-on-surface-variant">Đổi trả chờ duyệt</span>
                    <div class="w-9 h-9 rounded-xl bg-primary-fixed text-primary flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">assignment_return</span></div>
                </div>
                <div>
                    <p class="font-mono text-xl font-bold text-on-surface mb-0"><c:out value="${not empty stats ? stats.pendingReturns() : 0}"/></p>
                    <a href="${ctx}/admin/returns" class="inline-block text-[11px] font-semibold text-primary hover:underline text-decoration-none mt-1">Xem danh sách đổi trả →</a>
                </div>
            </div>
        </div>

        <div class="tc-kpi-card shadow-sm flex flex-col">
            <div class="h-1" style="background:#ef4444;"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-3">
                <div class="flex items-center justify-between">
                    <span class="text-xs font-semibold text-on-surface-variant">Cảnh báo tồn kho thấp</span>
                    <div class="w-9 h-9 rounded-xl bg-error-container text-error flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">warning</span></div>
                </div>
                <div>
                    <p class="font-mono text-xl font-bold text-on-surface mb-0"><c:out value="${not empty stats ? stats.lowStockCount() : 0}"/> <span class="text-xs font-normal text-on-surface-variant">dòng SKU ≤ 5</span></p>
                    <a href="${ctx}/admin/inventory" class="inline-block text-[11px] font-semibold text-primary hover:underline text-decoration-none mt-1">Cập nhật tồn kho ngay →</a>
                </div>
            </div>
        </div>
    </section>

    <!-- Row 2: Revenue Chart (7 cols) + Top Products (5 cols) -->
    <section class="tc-dash-grid-7-5">
        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-6 flex flex-col justify-between shadow-sm min-w-0">
            <!-- Lucian UX/UI Prompt #095 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#095 -->
            <div class="ux u095" data-week="${stats.series().weekCsv}" data-month="${stats.series().monthCsv}" data-year="${stats.series().yearCsv}"
                 data-prev="${stats.series().previousWeek()},${stats.series().previousMonth()},${stats.series().previousYear()}"
                 data-month-label="Tháng ${stats.series().today().monthValue}" data-year-label="Năm ${stats.series().today().year}">
                <div class="u095-h">
                    <div>
                        <div class="u095-top"><small class="u095-lab">Tuần này</small><span class="u095-dl"></span></div>
                        <div class="u095-v"><b>0 Tr₫</b></div>
                    </div>
                    <div class="u095-seg" role="group" aria-label="Chọn chu kỳ biểu đồ">
                        <button type="button" aria-pressed="true">Tuần</button>
                        <button type="button" aria-pressed="false">Tháng</button>
                        <button type="button" aria-pressed="false">Năm</button>
                    </div>
                </div>
                <div class="u095-ch">
                    <div class="u095-grid" aria-hidden="true"></div>
                    <div class="u095-bars" role="group" aria-label="Cột doanh thu theo thời gian"></div>
                    <div class="u095-avg" aria-hidden="true"><span>TB</span></div>
                    <div class="u095-tip" aria-hidden="true"><span></span><small></small></div>
                </div>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-6 shadow-sm min-w-0">
            <div class="flex items-center justify-between gap-2 mb-4">
                <div>
                    <span class="tc-eyebrow">Bán chạy</span>
                    <h2 class="text-sm sm:text-base font-headline font-bold text-on-surface mb-0">Top sản phẩm theo doanh thu</h2>
                </div>
                <span class="font-mono text-[11px] text-on-surface-variant">Top 5</span>
            </div>
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                        <th class="py-2 pr-2 w-8">#</th>
                        <th class="py-2 px-2">Sản phẩm</th>
                        <th class="py-2 px-2 text-center">SL</th>
                        <th class="py-2 pl-2 text-right">Doanh thu</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40 text-xs">
                    <c:forEach var="tp" items="${stats.topProducts()}" varStatus="st">
                        <tr class="hover:bg-surface-container-low/40">
                            <td class="py-2.5 pr-2"><span class="w-6 h-6 rounded-full bg-primary-fixed text-primary font-mono text-[11px] font-bold inline-flex items-center justify-center">${st.index + 1}</span></td>
                            <td class="py-2.5 px-2 text-on-surface font-medium"><c:out value="${tp.productName()}"/></td>
                            <td class="py-2.5 px-2 text-center font-mono text-on-surface-variant">${tp.units()}</td>
                            <td class="py-2.5 pl-2 text-right font-mono font-semibold text-primary"><c:out value="${tp.revenueFormatted}"/></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty stats.topProducts()}">
                        <tr><td colspan="4" class="py-6 text-center text-on-surface-variant">Chưa có dữ liệu đơn đã thanh toán.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <!-- Row 3: Branch Revenue Table & Bar Chart + Payment & Fulfillment Donut Charts -->
    <c:if test="${not empty report}">
    <section class="tc-dash-grid-2">
        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-6 shadow-sm min-w-0 space-y-5">
            <div class="flex items-center justify-between gap-2">
                <div>
                    <span class="tc-eyebrow">Chi nhánh</span>
                    <h2 class="text-sm sm:text-base font-headline font-bold text-on-surface mb-0">Biểu đồ &amp; Doanh thu theo chi nhánh</h2>
                </div>
                <span class="font-mono text-[11px] text-on-surface-variant shrink-0">${fn:length(report.branchStats())} điểm bán</span>
            </div>
            <c:if test="${not empty report.branchStats()}">
                <div class="space-y-2.5 p-3.5 rounded-xl bg-surface-container-low/60 border border-outline-variant/40" aria-label="Biểu đồ cột ngang doanh thu chi nhánh">
                    <c:forEach var="br" items="${report.branchStats()}">
                        <div class="space-y-1">
                            <div class="flex items-center justify-between text-[11px]">
                                <span class="font-mono font-bold text-on-surface"><c:out value="${br.storeCode()}"/></span>
                                <span class="font-mono text-on-surface-variant"><c:out value="${br.revenueFormatted}"/> · <strong class="text-primary">${br.sharePercent()}%</strong></span>
                            </div>
                            <div class="tc-bar-track" style="height:9px;"><div class="tc-bar-fill" style="width:${br.sharePercent()}%;"></div></div>
                        </div>
                    </c:forEach>
                </div>
            </c:if>
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse text-xs">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                        <th class="py-2 pr-2">Chi nhánh</th>
                        <th class="py-2 px-2 text-center">Tổng đơn</th>
                        <th class="py-2 px-2 text-center">Hoàn tất</th>
                        <th class="py-2 px-2 text-right">Doanh thu</th>
                        <th class="py-2 pl-3 text-right">Tỷ trọng</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                    <c:forEach var="br" items="${report.branchStats()}">
                        <tr class="hover:bg-surface-container-low/40">
                            <td class="py-2.5 pr-2"><span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[11px] font-bold whitespace-nowrap"><c:out value="${br.storeCode()}"/></span></td>
                            <td class="py-2.5 px-2 text-center font-mono text-on-surface">${br.totalOrders()}</td>
                            <td class="py-2.5 px-2 text-center font-mono text-secondary font-semibold">${br.completedOrders()}</td>
                            <td class="py-2.5 px-2 text-right font-mono font-semibold text-primary whitespace-nowrap"><c:out value="${br.revenueFormatted}"/></td>
                            <td class="py-2.5 pl-3 text-right font-mono text-[11px] text-on-surface-variant">${br.sharePercent()}%</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty report.branchStats()}">
                        <tr><td colspan="5" class="py-6 text-center text-on-surface-variant">Chưa có dữ liệu đơn theo chi nhánh.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-6 shadow-sm min-w-0 space-y-5">
            <div>
                <span class="tc-eyebrow">Biểu đồ kênh giao dịch</span>
                <h2 class="text-sm sm:text-base font-headline font-bold text-on-surface mb-3">Thanh toán &amp; Hình thức nhận hàng</h2>
                <c:set var="vnpayPct" value="${not empty report.paymentBreakdown() ? report.paymentBreakdown()[0].sharePercent() : 0}"/>
                <c:set var="pickupPct" value="${not empty report.fulfillmentBreakdown() ? report.fulfillmentBreakdown()[0].sharePercent() : 0}"/>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-4 mb-4">
                    <div class="p-3.5 rounded-xl bg-surface-container-low/60 border border-outline-variant/40 tc-donut-wrap">
                        <svg class="tc-donut-svg" viewBox="0 0 36 36" aria-label="Biểu đồ tỷ trọng thanh toán VNPay và COD">
                            <circle cx="18" cy="18" r="14" fill="none" stroke="rgba(148,163,184,0.22)" stroke-width="4.2"/>
                            <circle cx="18" cy="18" r="14" fill="none" stroke="#3B82F6" stroke-width="4.2"
                                    stroke-dasharray="${vnpayPct * 0.88} 88" stroke-dashoffset="22" stroke-linecap="round"/>
                            <text x="18" y="19.5" text-anchor="middle" fill="currentColor" font-size="6.8" font-weight="700" font-family="var(--tc-font-mono)">${vnpayPct}%</text>
                        </svg>
                        <div class="space-y-1 text-xs min-w-0">
                            <div class="font-semibold text-on-surface">Thanh toán</div>
                            <div class="flex items-center gap-1.5 text-[11px]"><span class="w-2.5 h-2.5 rounded-full" style="background:#3B82F6;"></span><span>VNPay: <strong class="font-mono">${vnpayPct}%</strong></span></div>
                            <div class="flex items-center gap-1.5 text-[11px] text-on-surface-variant"><span class="w-2.5 h-2.5 rounded-full" style="background:rgba(148,163,184,0.45);"></span><span>COD: <strong class="font-mono">${100 - vnpayPct}%</strong></span></div>
                        </div>
                    </div>
                    <div class="p-3.5 rounded-xl bg-surface-container-low/60 border border-outline-variant/40 tc-donut-wrap">
                        <svg class="tc-donut-svg" viewBox="0 0 36 36" aria-label="Biểu đồ tỷ trọng hình thức giao nhận">
                            <circle cx="18" cy="18" r="14" fill="none" stroke="rgba(148,163,184,0.22)" stroke-width="4.2"/>
                            <circle cx="18" cy="18" r="14" fill="none" stroke="#14B8A6" stroke-width="4.2"
                                    stroke-dasharray="${pickupPct * 0.88} 88" stroke-dashoffset="22" stroke-linecap="round"/>
                            <text x="18" y="19.5" text-anchor="middle" fill="currentColor" font-size="6.8" font-weight="700" font-family="var(--tc-font-mono)">${pickupPct}%</text>
                        </svg>
                        <div class="space-y-1 text-xs min-w-0">
                            <div class="font-semibold text-on-surface">Giao nhận</div>
                            <div class="flex items-center gap-1.5 text-[11px]"><span class="w-2.5 h-2.5 rounded-full" style="background:#14B8A6;"></span><span>Tại quầy: <strong class="font-mono">${pickupPct}%</strong></span></div>
                            <div class="flex items-center gap-1.5 text-[11px] text-on-surface-variant"><span class="w-2.5 h-2.5 rounded-full" style="background:rgba(148,163,184,0.45);"></span><span>Giao tận nơi: <strong class="font-mono">${100 - pickupPct}%</strong></span></div>
                        </div>
                    </div>
                </div>
                <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse text-xs">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                        <th class="py-2 pr-2">Phương thức thanh toán</th>
                        <th class="py-2 px-2 text-center">Số đơn</th>
                        <th class="py-2 px-2 text-right">Doanh thu</th>
                        <th class="py-2 pl-3 text-right">Tỷ trọng</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                    <c:forEach var="pm" items="${report.paymentBreakdown()}">
                        <tr>
                            <td class="py-2.5 pr-2 font-semibold text-on-surface"><c:out value="${pm.label()}"/></td>
                            <td class="py-2.5 px-2 text-center font-mono">${pm.orderCount()}</td>
                            <td class="py-2.5 px-2 text-right font-mono font-semibold text-primary whitespace-nowrap"><c:out value="${pm.revenueFormatted}"/></td>
                            <td class="py-2.5 pl-3 text-right font-mono text-[11px] text-on-surface-variant">${pm.sharePercent()}%</td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
                </div>
            </div>

            <div class="pt-2 border-t border-outline-variant/50 overflow-x-auto">
                <table class="w-full text-left border-collapse text-xs">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                        <th class="py-2 pr-2">Hình thức giao nhận</th>
                        <th class="py-2 px-2 text-center">Số đơn</th>
                        <th class="py-2 px-2 text-right">Doanh thu</th>
                        <th class="py-2 pl-3 text-right">Tỷ trọng</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                    <c:forEach var="ff" items="${report.fulfillmentBreakdown()}">
                        <tr>
                            <td class="py-2.5 pr-2 font-semibold text-on-surface"><c:out value="${ff.label()}"/></td>
                            <td class="py-2.5 px-2 text-center font-mono">${ff.orderCount()}</td>
                            <td class="py-2.5 px-2 text-right font-mono font-semibold text-secondary whitespace-nowrap"><c:out value="${ff.revenueFormatted}"/></td>
                            <td class="py-2.5 pl-3 text-right font-mono text-[11px] text-on-surface-variant">${ff.sharePercent()}%</td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <!-- Row 4: Order Status Breakdown (5 cols) + Low Stock Alert Table (7 cols) -->
    <section class="tc-dash-grid-5-7">
        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-6 shadow-sm min-w-0 space-y-4">
            <div class="flex items-center justify-between gap-2">
                <div>
                    <span class="tc-eyebrow">Trạng thái</span>
                    <h2 class="text-sm sm:text-base font-headline font-bold text-on-surface mb-0">Phân bổ đơn hàng theo trạng thái</h2>
                </div>
            </div>
            <c:if test="${report.totalOrders() > 0}">
                <div class="tc-stacked-bar" aria-label="Biểu đồ thanh phân bổ trạng thái đơn hàng">
                    <c:forEach var="sb" items="${report.statusBreakdown()}">
                        <c:if test="${sb.count() > 0}">
                            <div class="tc-stacked-seg"
                                 title="${sb.label()}: ${sb.count()} đơn"
                                 style="width:${sb.count() * 100 / report.totalOrders()}%; background:${sb.code() == 'COMPLETED' ? '#14B8A6' : (sb.code() == 'CANCELLED' || sb.code() == 'RETURNED' ? '#EF4444' : '#3B82F6')};"></div>
                        </c:if>
                    </c:forEach>
                </div>
            </c:if>
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse text-xs">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                        <th class="py-2 pr-2">Trạng thái</th>
                        <th class="py-2 px-2 text-center">Số đơn</th>
                        <th class="py-2 pl-2 text-right">Tổng giá trị</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                    <c:forEach var="sb" items="${report.statusBreakdown()}">
                        <tr class="hover:bg-surface-container-low/40">
                            <td class="py-2.5 pr-2">
                                <span class="px-2.5 py-0.5 rounded-full text-[11px] font-semibold ${sb.code() == 'COMPLETED' ? 'tc-mint-pill' : (sb.code() == 'CANCELLED' || sb.code() == 'RETURNED' ? 'bg-error-container text-on-error-container' : 'bg-primary-fixed text-primary')}">
                                    <c:out value="${sb.label()}"/>
                                </span>
                            </td>
                            <td class="py-2.5 px-2 text-center font-mono font-bold text-on-surface">${sb.count()}</td>
                            <td class="py-2.5 pl-2 text-right font-mono text-on-surface-variant"><c:out value="${sb.amountFormatted}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-6 shadow-sm min-w-0">
            <div class="flex items-center justify-between gap-2 mb-4">
                <div>
                    <span class="tc-eyebrow">Cảnh báo kho</span>
                    <h2 class="text-sm sm:text-base font-headline font-bold text-on-surface mb-0">SKU sắp hết hàng (Khả dụng ≤ 5)</h2>
                </div>
                <a href="${ctx}/admin/inventory" class="text-xs font-semibold text-primary hover:underline text-decoration-none">Nhập kho →</a>
            </div>
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse text-xs">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                        <th class="py-2 pr-2">Sản phẩm / SKU</th>
                        <th class="py-2 px-2">Chi nhánh</th>
                        <th class="py-2 px-2 text-center">Tổng</th>
                        <th class="py-2 px-2 text-center">Giữ đơn</th>
                        <th class="py-2 pl-2 text-right">Khả dụng</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                    <c:forEach var="ls" items="${report.lowStockAlerts()}">
                        <tr class="hover:bg-surface-container-low/40">
                            <td class="py-2.5 pr-2">
                                <div class="font-semibold text-on-surface"><c:out value="${ls.productName()}"/></div>
                                <div class="font-mono text-[10px] text-primary"><c:out value="${ls.sku()}"/></div>
                            </td>
                            <td class="py-2.5 px-2"><span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[10px] font-bold"><c:out value="${ls.storeCode()}"/></span></td>
                            <td class="py-2.5 px-2 text-center font-mono">${ls.quantity()}</td>
                            <td class="py-2.5 px-2 text-center font-mono text-on-surface-variant">${ls.reserved()}</td>
                            <td class="py-2.5 pl-2 text-right">
                                <a href="${ctx}/admin/inventory?storeId=${ls.storeId()}" class="px-2.5 py-0.5 rounded-full bg-error-container text-on-error-container font-mono font-bold text-[11px] text-decoration-none">
                                    ${ls.available()}
                                </a>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty report.lowStockAlerts()}">
                        <tr><td colspan="5" class="py-6 text-center text-on-surface-variant">Tồn kho các chi nhánh đều đang ở mức an toàn.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <!-- Row 5: Recent Orders Table -->
    <section class="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-6 shadow-sm">
        <div class="flex items-center justify-between gap-2 mb-4">
            <div>
                <span class="tc-eyebrow">Giao dịch mới nhất</span>
                <h2 class="text-sm sm:text-base font-headline font-bold text-on-surface mb-0">6 đơn hàng gần đây</h2>
            </div>
            <a href="${ctx}/admin/orders" class="text-xs font-semibold text-primary hover:underline text-decoration-none">Xem toàn bộ đơn →</a>
        </div>
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[680px] text-xs">
                <thead>
                <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                    <th class="py-2 pr-3">Mã đơn</th>
                    <th class="py-2 px-2">Khách hàng</th>
                    <th class="py-2 px-2">Chi nhánh</th>
                    <th class="py-2 px-2">Thanh toán</th>
                    <th class="py-2 px-2">Trạng thái</th>
                    <th class="py-2 px-2 text-right">Tổng tiền</th>
                    <th class="py-2 pl-2 text-right">Thao tác</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-outline-variant/40">
                <c:forEach var="ro" items="${report.recentOrders()}">
                    <tr class="hover:bg-surface-container-low/40">
                        <td class="py-2.5 pr-3">
                            <div class="font-mono font-bold text-primary">#<c:out value="${ro.orderCode}"/></div>
                            <div class="text-[10px] text-on-surface-variant"><c:out value="${ro.createdAtFormatted}"/></div>
                        </td>
                        <td class="py-2.5 px-2">
                            <div class="font-semibold text-on-surface"><c:out value="${ro.customerName}"/></div>
                            <div class="font-mono text-[10px] text-on-surface-variant"><c:out value="${ro.customerPhone}"/></div>
                        </td>
                        <td class="py-2.5 px-2"><span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[10px] font-bold"><c:out value="${ro.storeCode}"/></span></td>
                        <td class="py-2.5 px-2 text-on-surface-variant"><c:out value="${ro.paymentLabel}"/></td>
                        <td class="py-2.5 px-2">
                            <span class="px-2.5 py-0.5 rounded-full ${ro.status == 'COMPLETED' ? 'tc-mint-pill' : (ro.status == 'CANCELLED' || ro.status == 'RETURNED' ? 'bg-error-container text-on-error-container' : 'bg-primary-fixed text-primary')} text-[11px] font-semibold">
                                <c:out value="${ro.statusLabel}"/>
                            </span>
                        </td>
                        <td class="py-2.5 px-2 text-right font-mono font-bold text-on-surface"><c:out value="${ro.totalFormatted}"/></td>
                        <td class="py-2.5 pl-2 text-right">
                            <a href="${ctx}/admin/orders?selectedId=${ro.id}" class="px-2.5 py-1 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white text-[11px] font-semibold text-decoration-none transition-colors">
                                Xử lý
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty report.recentOrders()}">
                    <tr><td colspan="7" class="py-6 text-center text-on-surface-variant">Chưa có đơn hàng nào.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </section>
    </c:if>

    <!-- Role Notice (Lucian #072) -->
    <div class="ux u072">
        <ul class="u072-list">
            <li class="u072-it"><div><div class="u072-a" role="status" style="--c:var(--ux-accent)"><span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 7.5v4M8 4.8h.01"/></svg></span><div class="u072-tx"><b>Quy định phân quyền tài khoản</b><p>Đăng ký công khai và Google OAuth2 chỉ tạo tài khoản <span class="font-mono">CUSTOMER</span>. Tài khoản <span class="font-mono">STAFF</span> do <span class="font-mono">ADMIN</span> cấp và gán chi nhánh trực tiếp.</p></div><button class="u072-x" type="button" aria-label="Đóng"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button></div></div></li>
        </ul>
    </div>
</div>
</body>
</html>
