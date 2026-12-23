<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản lý &amp; Xử lý Đơn hàng Chi nhánh - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6 min-w-0">
    <div class="flex flex-col lg:flex-row lg:items-center justify-between gap-4 min-w-0">
        <div class="min-w-0">
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Quản lý &amp; Xử lý đơn hàng chi nhánh</h1>
            <p class="text-xs text-on-surface-variant mb-0">Bấm nút <strong>Xử lý</strong> ở từng đơn để cập nhật trạng thái nhận quầy 15 phút, giao vận và lưu số Serial / IMEI.</p>
        </div>
        <div class="flex flex-col sm:flex-row items-stretch sm:items-center gap-2.5 min-w-0 max-w-full">
            <c:if test="${currentUser.role == 'ADMIN' && fn:length(stores) > 1}">
                <form action="${ctx}/admin/orders" method="get" class="m-0 shrink-0">
                    <label for="admin-order-store-filter" class="sr-only">Lọc theo chi nhánh</label>
                    <select id="admin-order-store-filter" name="storeCode" onchange="this.form.submit()"
                            class="h-9 w-full sm:w-auto px-3 rounded-xl border border-outline-variant bg-surface-container-lowest text-xs font-medium text-on-surface">
                        <option value="">Tất cả chi nhánh</option>
                        <c:forEach var="st" items="${stores}">
                            <option value="${st.code}" ${selectedStoreCode == st.code ? 'selected' : ''}><c:out value="${st.code}"/> · <c:out value="${st.city}"/></option>
                        </c:forEach>
                    </select>
                </form>
            </c:if>
            <div class="max-w-full overflow-x-auto pb-0.5">
                <div class="ux u039" data-filter-target=".admin-order-row" data-filter-attr="status" data-empty-target="#admin-orders-empty">
                    <div class="u039-tabs" role="tablist" aria-label="Lọc trạng thái đơn">
                        <span class="u039-pill" aria-hidden="true"></span>
                        <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả (${fn:length(orders)})</button>
                        <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="PENDING">Chờ xác nhận</button>
                        <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="READY_PICKUP">Sẵn tại quầy</button>
                        <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="COMPLETED">Hoàn tất</button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="w-full min-w-0 rounded-2xl bg-surface-container-lowest border border-outline-variant divide-y divide-outline-variant/40 shadow-sm overflow-hidden">
        <c:forEach var="ord" items="${orders}">
            <div class="admin-order-row p-4 transition-colors hover:bg-surface-container-low/50 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
                 data-status="${ord.status}">
                <div class="space-y-1 min-w-0 flex-1">
                    <div class="flex items-center gap-2 flex-wrap">
                        <span class="font-mono text-xs font-bold text-primary">#<c:out value="${ord.orderCode}"/></span>
                        <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[10px] font-bold"><c:out value="${ord.storeCode}"/></span>
                        <span class="text-[11px] text-on-surface-variant"><c:out value="${ord.createdAtFormatted}"/></span>
                    </div>
                    <div class="text-xs font-semibold text-on-surface truncate"><c:out value="${ord.customerName}"/> · <span class="font-mono"><c:out value="${ord.customerPhone}"/></span></div>
                    <div class="text-[11px] text-on-surface-variant truncate"><c:out value="${ord.firstItemSummary}"/> · <c:out value="${ord.fulfillmentLabel}"/></div>
                </div>
                <div class="flex items-center gap-3 shrink-0">
                    <div class="text-right">
                        <div class="font-mono text-xs font-bold text-primary"><c:out value="${ord.totalFormatted}"/></div>
                        <span class="px-2.5 py-0.5 rounded-full ${ord.status == 'COMPLETED' ? 'tc-mint-pill' : 'bg-primary-fixed text-primary'} text-[11px] font-semibold">
                            <c:out value="${ord.statusLabel}"/>
                        </span>
                    </div>
                    <a href="${ctx}/admin/orders?selectedId=${ord.id}${not empty selectedStoreCode ? '&storeCode='.concat(selectedStoreCode) : ''}"
                       class="h-9 px-3.5 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold inline-flex items-center justify-center text-decoration-none shrink-0">
                        Xử lý
                    </a>
                </div>
            </div>
        </c:forEach>
        <div id="admin-orders-empty" class="p-8 text-center text-xs text-on-surface-variant" ${not empty orders ? 'hidden' : ''}>
            Không có đơn hàng nào khớp bộ lọc hiện tại.
        </div>
    </div>
</div>

<c:if test="${not empty selectedOrder && not empty param.selectedId}">
    <c:set var="orderFinalized" value="${selectedOrder.status == 'CANCELLED' || selectedOrder.status == 'RETURNED'}"/>
    <div id="admin-order-modal" role="dialog" aria-modal="true" aria-labelledby="admin-order-modal-title"
         class="tc-admin-modal-overlay is-open">
        <div class="tc-admin-modal-dialog border border-outline-variant" style="max-width:560px;">
            <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
                <div>
                    <span class="font-mono text-xs font-bold text-primary">#<c:out value="${selectedOrder.orderCode}"/></span>
                    <h2 id="admin-order-modal-title" class="text-sm font-headline font-bold text-on-surface mt-0.5 mb-0"><c:out value="${selectedOrder.fulfillmentLabel}"/> (<c:out value="${selectedOrder.storeCode}"/>)</h2>
                </div>
                <button type="button" data-close-modal="admin-order-modal" aria-label="Đóng"
                        class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                        style="cursor:pointer;">×</button>
            </div>
            <div class="p-5 space-y-4 text-xs overflow-y-auto">
                <dl class="space-y-2 border-b border-outline-variant/50 pb-3 mb-0">
                    <div class="flex justify-between gap-3"><dt class="text-on-surface-variant font-normal">Khách hàng</dt><dd class="font-semibold text-on-surface text-right mb-0"><c:out value="${selectedOrder.customerName}"/> · <span class="font-mono"><c:out value="${selectedOrder.customerPhone}"/></span></dd></div>
                    <div class="flex justify-between gap-3"><dt class="text-on-surface-variant font-normal">Thanh toán</dt><dd class="font-semibold text-right mb-0 ${selectedOrder.paymentStatus == 'REFUND_PENDING' ? 'text-amber-600' : (selectedOrder.paymentStatus == 'PAID' ? 'text-secondary' : 'text-on-surface')}"><c:out value="${selectedOrder.paymentLabel}"/></dd></div>
                    <div class="flex justify-between gap-3"><dt class="text-on-surface-variant font-normal">Sản phẩm</dt><dd class="font-medium text-on-surface text-right mb-0">
                        <c:forEach var="it" items="${selectedOrder.items}">
                            <div><c:out value="${it.productName}"/><c:if test="${not empty it.variantLabel}"> (<c:out value="${it.variantLabel}"/>)</c:if> × ${it.quantity}<span class="block font-mono text-[11px] text-on-surface-variant"><c:out value="${it.sku}"/></span></div>
                        </c:forEach>
                    </dd></div>
                    <div class="flex justify-between gap-3"><dt class="text-on-surface-variant font-normal">Tổng thu</dt><dd class="font-mono font-bold text-primary mb-0"><c:out value="${selectedOrder.totalFormatted}"/></dd></div>
                </dl>

                <c:if test="${selectedOrder.paymentStatus == 'REFUND_PENDING'}">
                    <div class="rounded-xl bg-error-container text-on-error-container p-3 space-y-2">
                        <p class="font-semibold mb-0">Đơn đã hủy nhưng khách đã thanh toán. Cần hoàn <c:out value="${selectedOrder.totalFormatted}"/> trên cổng VNPay.</p>
                        <p class="font-mono mb-0">Mã giao dịch: <c:out value="${not empty selectedOrder.paymentTxnRef ? selectedOrder.paymentTxnRef : 'Chưa có'}"/></p>
                        <c:if test="${currentUser.role == 'ADMIN'}">
                            <form action="${ctx}/admin/orders/${selectedOrder.id}/refunded" method="post" class="m-0"
                                  onsubmit="return confirm('Xác nhận đã hoàn tiền cho khách trên cổng VNPay?')">
                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                <button type="submit" class="h-9 px-4 rounded-xl bg-primary text-white font-semibold border-0">Đã hoàn tiền</button>
                            </form>
                        </c:if>
                    </div>
                </c:if>

                <form action="${ctx}/admin/orders/${selectedOrder.id}/status" method="post" class="space-y-3 m-0"
                      onsubmit="if (${selectedOrder.paymentStatus == 'PAID'} && this.status.value === 'CANCELLED') { return confirm('Đơn hàng này đã thanh toán. Bạn chắc chắn muốn hủy và chuyển sang trạng thái chờ hoàn tiền?'); } return true;">
                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                    <div>
                        <label for="order-serial-note" class="block font-semibold text-on-surface mb-1">Số Serial / IMEI xuất kho</label>
                        <input id="order-serial-note" name="serialNote" type="text" value="<c:out value='${selectedOrder.serialNote}'/>" placeholder="VD: C02M4X9L8Q1P" ${orderFinalized ? 'disabled' : ''}
                               class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface disabled:opacity-60 disabled:cursor-not-allowed">
                    </div>
                    <div>
                        <label for="order-next-status" class="block font-semibold text-on-surface mb-1">Chuyển trạng thái đơn</label>
                        <select id="order-next-status" name="status" ${orderFinalized ? 'disabled' : ''} class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface disabled:opacity-60 disabled:cursor-not-allowed">
                            <option value="PREPARING" ${selectedOrder.status == 'PREPARING' ? 'selected' : ''}>Đang chuẩn bị hàng</option>
                            <option value="READY_PICKUP" ${selectedOrder.status == 'READY_PICKUP' ? 'selected' : ''}>Sẵn sàng nhận tại quầy (15')</option>
                            <c:if test="${selectedOrder.fulfillmentType != 'PICKUP' || selectedOrder.status == 'SHIPPING'}">
                                <option value="SHIPPING" ${selectedOrder.status == 'SHIPPING' ? 'selected' : ''}>Đang giao hàng</option>
                            </c:if>
                            <option value="COMPLETED" ${selectedOrder.status == 'COMPLETED' ? 'selected' : ''}>Hoàn tất &amp; Đã bàn giao</option>
                            <option value="CANCELLED" ${selectedOrder.status == 'CANCELLED' ? 'selected' : ''}>Hủy đơn</option>
                        </select>
                    </div>
                    <c:if test="${selectedOrder.paymentMethod == 'COD' && selectedOrder.paymentStatus != 'PAID' && !orderFinalized}">
                        <div class="ux u433">
                            <label class="u433-row">
                                <input class="u433-in" type="checkbox" name="confirmCodPaid" value="true">
                                <span class="u433-cb" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="m5.5 12.5 4 4 9-9.5"/></svg></span>
                                <span>Xác nhận đã thu đủ tiền mặt COD (<span class="font-mono font-bold"><c:out value="${selectedOrder.totalFormatted}"/></span>)</span>
                            </label>
                        </div>
                    </c:if>
                    <div class="flex items-center justify-end gap-2 pt-1">
                        <button type="button" data-close-modal="admin-order-modal"
                                class="h-10 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Đóng</button>
                        <button type="submit" ${orderFinalized ? 'disabled' : ''} class="h-10 px-5 rounded-xl bg-primary hover:bg-primary-container text-white font-semibold border-0 transition-colors disabled:opacity-50 disabled:cursor-not-allowed">
                            ${orderFinalized ? 'Đơn hàng đã đóng' : 'Lưu cập nhật đơn hàng'}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <script>
    (function () {
        var modal = document.getElementById('admin-order-modal');
        if (!modal) return;
        function close() { modal.classList.remove('is-open'); }
        modal.addEventListener('click', function (e) {
            if (e.target === modal || e.target.closest('[data-close-modal="admin-order-modal"]')) close();
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && modal.classList.contains('is-open')) close();
        });
    })();
    </script>
</c:if>
</body>
</html>
