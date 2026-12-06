<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đơn hàng của tôi - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Stitch 13 My Orders & Real 7-Day Return Request Submission -->
<div class="w-full max-w-7xl mx-auto px-4 sm:px-6 py-6 sm:py-8 space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface mb-1">Đơn hàng của tôi</h1>
            <p class="text-xs text-on-surface-variant mb-0">Theo dõi tiến trình giữ máy tại quầy, giao vận và gửi yêu cầu đổi trả 7 ngày.</p>
        </div>
        <div class="ux u039" data-filter-target=".customer-order-card" data-filter-attr="status" data-count-target="#order-count">
            <div class="u039-tabs" role="tablist" aria-label="Lọc trạng thái đơn hàng">
                <span class="u039-pill" aria-hidden="true"></span>
                <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả (${fn:length(orders)})</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="READY_PICKUP">Nhận quầy</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="SHIPPING">Đang giao</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="COMPLETED">Hoàn tất</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="RETURN_REQUESTED">Đổi trả</button>
            </div>
        </div>
    </div>

    <div class="text-xs text-on-surface-variant">Đang hiển thị <strong id="order-count" class="font-mono text-on-surface">${fn:length(orders)}</strong> đơn hàng</div>

    <c:choose>
        <c:when test="${empty orders}">
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-10 text-center space-y-3">
                <p class="text-sm font-semibold text-on-surface mb-0">Bạn chưa có đơn hàng nào.</p>
                <a href="${ctx}/products" class="inline-flex px-4 py-2 rounded-xl bg-primary text-white text-xs font-semibold text-decoration-none">Đặt mua sản phẩm ngay</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="space-y-4">
                <c:forEach var="ord" items="${orders}">
                    <article class="customer-order-card rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4" data-status="${ord.status}">
                        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-3 border-b border-outline-variant/50">
                            <div class="flex items-center gap-2.5 flex-wrap">
                                <span class="font-mono text-xs font-bold text-primary">#<c:out value="${ord.orderCode}"/></span>
                                <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[11px] font-semibold"><c:out value="${ord.storeCode}"/></span>
                                <span class="text-xs text-on-surface-variant"><c:out value="${ord.createdAtFormatted}"/></span>
                            </div>
                            <span class="px-2.5 py-1 rounded-full ${ord.status == 'COMPLETED' ? 'tc-mint-pill' : 'bg-primary-fixed text-primary'} text-[11px] font-semibold self-start">
                                <c:out value="${ord.statusLabel}"/>
                            </span>
                        </div>

                        <div class="grid grid-cols-1 md:grid-cols-12 gap-4 items-center">
                            <div class="md:col-span-6 space-y-1">
                                <div class="text-sm font-headline font-bold text-on-surface"><c:out value="${ord.firstItemSummary}"/></div>
                                <div class="text-xs text-on-surface-variant"><c:out value="${ord.fulfillmentLabel}"/> · <c:out value="${ord.paymentLabel}"/></div>
                            </div>
                            <div class="md:col-span-4 grid grid-cols-4 gap-1 text-[10px] font-medium text-center">
                                <div class="py-1 rounded-md ${ord.stepIndex >= 1 ? 'bg-primary text-white' : 'bg-surface-container-low text-on-surface-variant'}">Đặt đơn</div>
                                <div class="py-1 rounded-md ${ord.stepIndex >= 2 ? 'bg-primary text-white' : 'bg-surface-container-low text-on-surface-variant'}">Giữ máy</div>
                                <div class="py-1 rounded-md ${ord.stepIndex >= 3 ? 'bg-primary text-white' : 'bg-surface-container-low text-on-surface-variant'}">Giao vận</div>
                                <div class="py-1 rounded-md ${ord.stepIndex >= 4 ? 'bg-[#14B8A6] text-white' : 'bg-surface-container-low text-on-surface-variant'}">Hoàn tất</div>
                            </div>
                            <div class="md:col-span-2 flex sm:flex-col items-center sm:items-end justify-between gap-2">
                                <span class="font-mono text-sm font-bold text-primary"><c:out value="${ord.totalFormatted}"/></span>
                                <c:if test="${ord.returnEligible}">
                                    <button type="button" onclick="document.getElementById('ret-form-${ord.id}').classList.toggle('hidden')"
                                            class="px-3 py-1 rounded-lg bg-surface-container-low hover:bg-primary-fixed text-primary text-[11px] font-semibold border-0">
                                        Đổi trả 7 ngày
                                    </button>
                                </c:if>
                            </div>
                        </div>

                        <c:if test="${ord.returnEligible}">
                            <form id="ret-form-${ord.id}" action="${ctx}/orders/${ord.id}/return" method="post" class="hidden pt-3 border-t border-outline-variant/50 flex flex-col sm:flex-row gap-2 m-0">
                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                <input name="reason" type="text" required placeholder="Nhập lý do đổi trả trong 7 ngày (lỗi kỹ thuật, đổi cấu hình...)"
                                       class="flex-1 h-9 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                                <button type="submit" class="h-9 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0">
                                    Gửi yêu cầu thẩm định
                                </button>
                            </form>
                        </c:if>
                    </article>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
