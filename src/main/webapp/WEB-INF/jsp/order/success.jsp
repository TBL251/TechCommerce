<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đặt hàng &amp; Thanh toán thành công - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Stitch 12 Order Success Receipt bound to Real Saved DB Order -->
<div class="w-full max-w-2xl mx-auto px-4 sm:px-6 py-8 sm:py-10 space-y-6">
    <!-- Lucian UX/UI Prompt #444 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#444 -->
    <div class="max-w-lg mx-auto">
        <div class="ux u444 is-done-mint" data-steps="Giỏ hàng|Thanh toán|Hoàn tất" data-current="3" data-readonly="true">
            <ol class="u444-st" aria-label="Tiến trình đặt hàng đã hoàn tất"></ol>
            <p class="u444-live" role="status"></p>
        </div>
    </div>

    <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-6 sm:p-8 space-y-6 shadow-sm" data-reveal>
        <div class="text-center space-y-3">
            <div class="w-16 h-16 mx-auto rounded-2xl ${paymentFailed ? 'bg-error-container text-on-error-container' : 'tc-mint-pill'} inline-flex items-center justify-center">
                <c:choose>
                    <c:when test="${paymentFailed}">
                        <span class="material-symbols-outlined text-[32px]">error</span>
                    </c:when>
                    <c:otherwise>
                        <svg class="tc-check-draw w-9 h-9" viewBox="0 0 36 36" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M8 18.5l7 7 13-14"/>
                        </svg>
                    </c:otherwise>
                </c:choose>
            </div>
            <div class="space-y-2 flex flex-col items-center">
                <!-- Lucian UX/UI Prompt #008 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#008 -->
                <c:if test="${not empty orderCode}">
                    <div class="ux u008" data-copy-value="<c:out value='${orderCode}'/>" data-copied-label="Đã sao chép mã đơn">
                        <div class="u008-box">
                            <code class="u008-code"><em>MÃ ĐƠN</em>#<b class="u008-cmd"><c:out value="${orderCode}"/></b></code>
                            <button class="u008-btn" type="button" aria-label="Sao chép mã đơn hàng">
                                <svg class="u008-cp" viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11" height="11" rx="2.5"/><path d="M15.5 8.5V6.5a2 2 0 0 0-2-2h-7a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h2"/></svg>
                                <svg class="u008-ok" viewBox="0 0 24 24" aria-hidden="true"><path d="M5.5 12.5l4.2 4.2L18.5 8"/></svg>
                            </button>
                            <span class="u008-tip" role="status"></span>
                        </div>
                    </div>
                </c:if>
                <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface mb-0">
                    <c:choose>
                        <c:when test="${paymentFailed}">Giao dịch thanh toán chưa hoàn tất</c:when>
                        <c:when test="${paymentPending}">Đặt giữ đơn thành công · Chờ thanh toán VNPay</c:when>
                        <c:otherwise>Đặt hàng thành công</c:otherwise>
                    </c:choose>
                </h1>
                <p class="text-xs text-on-surface-variant mb-0">
                    <c:choose>
                        <c:when test="${not empty errorMessage}"><c:out value="${errorMessage}"/></c:when>
                        <c:when test="${paymentPending}">Đơn hàng đã được giữ tồn kho nhưng chưa thanh toán. Vui lòng hoàn tất thanh toán qua cổng VNPay trong vòng 15 phút (quá hạn hệ thống tự động hủy đơn và hoàn tồn kho).</c:when>
                        <c:otherwise>Chi nhánh đã trừ tồn kho giữ máy (tối đa 24 giờ đối với đơn nhận tại quầy chưa thanh toán) và bắt đầu chuẩn bị thiết bị nguyên seal cho bạn.</c:otherwise>
                    </c:choose>
                </p>
            </div>
        </div>

        <c:if test="${not empty order}">
            <div class="rounded-xl bg-surface-container-low p-4 grid grid-cols-1 sm:grid-cols-3 gap-3 text-xs">
                <div><div class="text-on-surface-variant">Hình thức</div><div class="font-semibold text-on-surface mt-0.5"><c:out value="${order.fulfillmentLabel}"/></div></div>
                <div><div class="text-on-surface-variant">Chi nhánh</div><div class="font-mono font-semibold text-on-surface mt-0.5"><c:out value="${order.storeCode}"/></div></div>
                <div><div class="text-on-surface-variant">Thanh toán</div><div class="font-semibold text-secondary mt-0.5"><c:out value="${order.paymentLabel}"/></div></div>
            </div>

            <div class="border-t border-b border-outline-variant/50 py-4 space-y-2.5 text-xs">
                <c:forEach var="item" items="${order.items}">
                    <div class="flex items-center justify-between gap-3">
                        <div class="min-w-0">
                            <div class="font-semibold text-on-surface truncate"><c:out value="${item.productName}"/></div>
                            <div class="font-mono text-[11px] text-on-surface-variant"><c:out value="${item.sku}"/> × ${item.quantity}</div>
                            <c:if test="${not empty item.variantLabel}"><div class="text-[11px] text-on-surface-variant"><c:out value="${item.variantLabel}"/></div></c:if>
                        </div>
                        <span class="font-mono font-bold text-primary shrink-0"><c:out value="${item.lineTotalFormatted}"/></span>
                    </div>
                </c:forEach>
                <div class="flex items-center justify-between pt-2.5 border-t border-outline-variant/40 text-sm">
                    <span class="font-headline font-bold text-on-surface">Tổng thanh toán</span>
                    <span class="font-mono font-bold text-primary"><c:out value="${order.totalFormatted}"/></span>
                </div>
            </div>
        </c:if>

        <div class="flex flex-col sm:flex-row items-center justify-center gap-3 flex-wrap">
            <c:if test="${paymentPending && not empty order}">
                <a href="${ctx}/orders/${order.orderCode}/pay" class="w-full sm:w-auto px-5 py-2.5 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold inline-flex items-center justify-center gap-2 text-decoration-none">
                    <span class="material-symbols-outlined text-[18px]">qr_code_2</span><span>Thanh toán ngay qua VNPay</span>
                </a>
            </c:if>
            <a href="${ctx}/orders" class="w-full sm:w-auto px-5 py-2.5 rounded-xl ${paymentPending ? 'bg-surface-container-low hover:bg-surface-container text-on-surface' : 'bg-primary hover:bg-primary-container text-white'} text-xs font-semibold inline-flex items-center justify-center gap-2 text-decoration-none">
                <span class="material-symbols-outlined text-[18px]">package_2</span><span>Xem đơn hàng của tôi</span>
            </a>
            <a href="${ctx}/products" class="w-full sm:w-auto px-5 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface text-xs font-semibold inline-flex items-center justify-center text-decoration-none">
                Tiếp tục mua sắm
            </a>
        </div>
    </div>
</div>
</body>
</html>
