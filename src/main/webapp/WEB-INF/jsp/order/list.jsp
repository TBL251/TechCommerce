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
    <div class="flex flex-col gap-3">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface mb-1">Đơn hàng của tôi</h1>
            <p class="text-xs text-on-surface-variant mb-0">Theo dõi tiến trình giữ máy tại quầy, giao vận và gửi yêu cầu đổi trả 7 ngày.</p>
        </div>
        <div class="ux u039" data-filter-target=".customer-order-card" data-filter-attr="status" data-count-target="#order-count">
            <div class="u039-tabs" role="tablist" aria-label="Lọc trạng thái đơn hàng">
                <span class="u039-pill" aria-hidden="true"></span>
                <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả (${fn:length(orders)})</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="PENDING">Chờ xác nhận</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="READY_PICKUP">Nhận quầy</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="SHIPPING">Đang giao</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="COMPLETED">Hoàn tất</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="RETURN_REQUESTED,RETURNED">Đổi trả</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="CANCELLED">Đã hủy</button>
            </div>
        </div>
    </div>

    <div class="text-xs text-on-surface-variant">Đang hiển thị <strong id="order-count" class="font-mono text-on-surface">${fn:length(orders)}</strong> đơn hàng</div>

    <c:choose>
        <c:when test="${empty orders}">
            <!-- Lucian UX/UI Prompt #440 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#440 -->
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant">
                <div class="ux u440 py-10">
                    <div class="u440-ill" aria-hidden="true">
                        <svg class="u440-il" viewBox="0 0 160 120">
                            <ellipse class="sh" cx="80" cy="116" rx="50" ry="5"/>
                            <path class="sp" d="M138 22l1.8 4.4 4.4 1.8-4.4 1.8-1.8 4.4-1.8-4.4-4.4-1.8 4.4-1.8z"/>
                            <path class="sp" d="M20 40l1.4 3.4 3.4 1.4-3.4 1.4-1.4 3.4-1.4-3.4-3.4-1.4 3.4-1.4z"/>
                            <path class="sp" d="M128 70l1 2.5 2.5 1-2.5 1-1 2.5-1-2.5-2.5-1 2.5-1z"/>
                            <g class="fol">
                                <path class="bk" d="M28 34a8 8 0 0 1 8-8h22a6 6 0 0 1 4.6 2.2l4.6 5.8H124a8 8 0 0 1 8 8v58a8 8 0 0 1-8 8H36a8 8 0 0 1-8-8z"/>
                                <g class="doc"><rect class="p" x="50" y="24" width="60" height="58" rx="6"/><rect class="hd" x="57" y="31" width="20" height="5" rx="2.5"/><rect class="ln" x="57" y="42" width="44" height="3.5" rx="1.75"/><rect class="ln" x="57" y="50" width="36" height="3.5" rx="1.75"/></g>
                                <path class="fr" d="M22 56a8 8 0 0 1 8-8h100a8 8 0 0 1 8 8.6l-4.4 44a8 8 0 0 1-8 7.4H34.4a8 8 0 0 1-8-7.4z"/>
                                <path class="fh" d="M30 48h100a8 8 0 0 1 8 8.6l-.3 3H22.1l-.1-3.6A8 8 0 0 1 30 48z"/>
                            </g>
                        </svg>
                        <span class="u440-burst"><i style="--a:-60deg;--c:var(--ux-warn)"></i><i style="--a:-25deg;--c:var(--ux-mint)"></i><i style="--a:10deg;--c:var(--ux-accent-2)"></i><i style="--a:45deg;--c:var(--ux-warn)"></i><i style="--a:-95deg;--c:var(--ux-accent)"></i><i style="--a:80deg;--c:var(--ux-mint)"></i></span>
                    </div>
                    <p class="u440-h">Bạn chưa có đơn hàng nào</p>
                    <p class="u440-sub">Đặt mua thiết bị để theo dõi tiến trình giữ máy 15 phút và bảo hành trực tuyến.</p>
                    <a href="${ctx}/products" class="u440-go">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
                        <span>Đặt mua sản phẩm ngay</span>
                    </a>
                </div>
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
                            <div class="md:col-span-4 flex flex-wrap gap-2">
                                <form method="post" action="${ctx}/orders/${ord.id}/reorder" class="m-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <button type="submit" class="rounded-lg px-3 py-2 text-xs font-semibold bg-primary-fixed text-primary border-0">Mua lại</button>
                                </form>
                                <c:if test="${ord.status == 'PENDING' && ord.paymentStatus == 'UNPAID'}">
                                    <form method="post" action="${ctx}/orders/${ord.id}/cancel" class="m-0"
                                          onsubmit="return confirm('Bạn muốn hủy đơn hàng này?')">
                                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                        <button type="submit" class="rounded-lg px-3 py-2 text-xs font-semibold text-error bg-transparent border border-outline-variant">Hủy đơn</button>
                                    </form>
                                </c:if>
                            </div>
                            <div class="md:col-span-2 flex sm:flex-col items-center sm:items-end justify-between gap-2">
                                <span class="font-mono text-sm font-bold text-primary"><c:out value="${ord.totalFormatted}"/></span>
                                <c:if test="${ord.paymentMethod == 'VNPAY' && ord.paymentStatus == 'UNPAID' && ord.status != 'CANCELLED' && ord.status != 'RETURNED'}">
                                    <a href="${ctx}/orders/${ord.orderCode}/pay"
                                       class="px-3 py-1 rounded-lg bg-primary hover:bg-primary-container text-white text-[11px] font-semibold text-decoration-none">
                                        Thanh toán VNPay
                                    </a>
                                </c:if>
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
                                <label for="ret-reason-${ord.id}" class="sr-only">Lý do đổi trả đơn <c:out value="${ord.orderCode}"/></label>
                                <input id="ret-reason-${ord.id}" name="reason" type="text" required aria-label="Lý do đổi trả đơn <c:out value='${ord.orderCode}'/>" placeholder="Nhập lý do đổi trả trong 7 ngày (lỗi kỹ thuật, đổi cấu hình...)"
                                       class="flex-1 h-9 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                                <button type="submit" class="h-9 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0">
                                    Gửi yêu cầu thẩm định
                                </button>
                            </form>
                        </c:if>
                        <ol aria-label="Tiến trình đơn hàng" class="flex flex-col sm:flex-row flex-wrap gap-3 list-none p-0 m-0">
                            <c:forEach items="${ord.timeline}" var="step" varStatus="pos">
                                <li class="flex-1 border-l-2 sm:border-l-0 sm:border-t-2 pl-3 sm:pl-0 sm:pt-2 ${pos.last ? 'border-primary text-primary' : 'border-outline-variant text-on-surface-variant'}">
                                    <span class="text-xs font-semibold"><c:out value="${step.label}"/></span>
                                    <span class="block text-[11px] font-mono"><c:out value="${step.time}"/></span>
                                </li>
                            </c:forEach>
                        </ol>
                    </article>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
