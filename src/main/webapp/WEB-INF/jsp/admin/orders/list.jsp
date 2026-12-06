<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đơn hàng Chi nhánh - TechCommerce Admin</title>
</head>
<body>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Xử lý đơn hàng chi nhánh</h1>
            <p class="text-xs text-on-surface-variant mb-0">Tiếp nhận đơn giữ máy 15 phút, xác nhận thanh toán VNPay/COD và cập nhật bàn giao thiết bị.</p>
        </div>

        <!-- Lucian #039 Order Status Tabs -->
        <div class="ux u039" data-filter-target=".admin-order-row" data-filter-attr="status">
            <div class="u039-tabs" role="tablist" aria-label="Lọc đơn hàng theo trạng thái">
                <span class="u039-pill" aria-hidden="true"></span>
                <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="PROCESSING">Nhận quầy</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="SHIPPING">Đang giao</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="COMPLETED">Hoàn tất</button>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        <!-- 7-Col Order Queue -->
        <div class="xl:col-span-7 rounded-2xl bg-surface-container-lowest border border-surface-container-high divide-y divide-surface-container shadow-sm">
            <c:forEach var="ord" items="${orders}">
                <div class="admin-order-row p-4 hover:bg-surface-container-low/40 transition-colors flex flex-col sm:flex-row sm:items-center justify-between gap-3"
                     data-status="${ord.statusKey()}">
                    <div class="space-y-1 min-w-0">
                        <div class="flex items-center gap-2 flex-wrap">
                            <span class="font-mono text-xs font-bold text-primary"><c:out value="${ord.code()}"/></span>
                            <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[11px] font-semibold"><c:out value="${ord.branchCode()}"/></span>
                            <span class="text-[11px] text-on-surface-variant"><c:out value="${ord.createdAt()}"/></span>
                        </div>
                        <div class="text-xs font-semibold text-on-surface truncate"><c:out value="${ord.itemSummary()}"/></div>
                        <div class="text-[11px] text-on-surface-variant"><c:out value="${ord.fulfillment()}"/> · <c:out value="${ord.paymentMethod()}"/></div>
                    </div>
                    <div class="flex sm:flex-col items-center sm:items-end justify-between gap-1.5 shrink-0">
                        <span class="font-mono text-xs font-bold text-on-surface"><c:out value="${ord.totalText()}"/></span>
                        <span class="px-2.5 py-0.5 rounded-full ${ord.statusKey() == 'COMPLETED' ? 'tc-mint-pill' : 'bg-primary-fixed text-primary'} text-[11px] font-semibold">
                            <c:out value="${ord.statusLabel()}"/>
                        </span>
                    </div>
                </div>
            </c:forEach>
        </div>

        <!-- 5-Col Active Order Action Panel -->
        <aside class="xl:col-span-5 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4 shadow-sm text-xs">
            <div class="flex items-center justify-between">
                <div>
                    <span class="font-mono font-bold text-primary">TC-2026-0842</span>
                    <h2 class="text-sm font-headline font-bold text-on-surface mt-0.5 mb-0">Đơn nhận tại quầy (15 phút)</h2>
                </div>
                <span class="px-2.5 py-0.5 rounded-full tc-mint-pill font-mono font-bold">HN-01</span>
            </div>

            <dl class="space-y-2 border-t border-b border-surface-container py-3 mb-0">
                <div class="flex justify-between">
                    <dt class="text-on-surface-variant font-normal">Sản phẩm</dt>
                    <dd class="font-semibold text-on-surface mb-0">MacBook Pro 14 M4 × 1</dd>
                </div>
                <div class="flex justify-between">
                    <dt class="text-on-surface-variant font-normal">Thanh toán</dt>
                    <dd class="font-semibold text-secondary mb-0">VNPay QR · Đã thanh toán</dd>
                </div>
                <div class="flex justify-between">
                    <dt class="text-on-surface-variant font-normal">Tổng thu</dt>
                    <dd class="font-mono font-bold text-primary mb-0">39.490.000đ</dd>
                </div>
            </dl>

            <div class="space-y-2">
                <label class="block font-semibold text-on-surface">Ghi chú số Serial / IMEI xuất kho</label>
                <input type="text" value="C02M4X9L8Q1P" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
            </div>

            <div class="grid grid-cols-2 gap-2.5">
                <button type="button" onclick="this.textContent='Đã xác nhận bàn giao'; this.disabled=true;"
                        class="h-10 rounded-xl bg-primary-container hover:bg-primary text-white font-semibold border-0 transition-colors">
                    Xác nhận bàn giao
                </button>
                <button type="button" onclick="this.textContent='Đã gửi SMS nhắc khách'; this.disabled=true;"
                        class="h-10 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface font-semibold border-0 transition-colors">
                    Nhắc khách qua SMS
                </button>
            </div>
        </aside>
    </div>
</div>
</body>
</html>
