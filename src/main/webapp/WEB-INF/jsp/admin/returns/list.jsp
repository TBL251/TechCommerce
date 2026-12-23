<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Duyệt Yêu cầu Đổi trả - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Thẩm định &amp; Duyệt đổi trả 7 ngày</h1>
            <p class="text-xs text-on-surface-variant mb-0">Bấm nút <strong>Thẩm định</strong> ở từng phiếu để ghi biên bản và duyệt hoặc từ chối yêu cầu.</p>
        </div>
        <div class="max-w-full overflow-x-auto pb-0.5">
            <div class="ux u039" data-filter-target=".return-row" data-filter-attr="status" data-empty-target="#admin-returns-empty">
                <div class="u039-tabs" role="tablist" aria-label="Lọc trạng thái đổi trả">
                    <span class="u039-pill" aria-hidden="true"></span>
                    <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả (${fn:length(returns)})</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="PENDING">Chờ duyệt</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="APPROVED">Đã duyệt</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="RESTOCKED">Đã hoàn kho</button>
                </div>
            </div>
        </div>
    </div>

    <div class="w-full space-y-3">
        <c:forEach var="rt" items="${returns}">
            <div class="return-row rounded-2xl bg-surface-container-lowest border border-outline-variant p-4 shadow-sm text-xs flex flex-col sm:flex-row sm:items-center justify-between gap-3 transition-colors hover:border-primary"
                 data-status="${rt.status}">
                <div class="space-y-1.5 min-w-0 flex-1">
                    <div class="flex items-center gap-2 flex-wrap">
                        <span class="font-mono font-bold text-primary"><c:out value="${rt.returnCode}"/></span>
                        <span class="font-mono text-[11px] text-on-surface-variant">Đơn #<c:out value="${rt.orderCode}"/></span>
                        <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[10px] font-bold"><c:out value="${rt.storeCode}"/></span>
                        <span class="px-2.5 py-0.5 rounded-full ${rt.status == 'PENDING' ? 'bg-primary-fixed text-primary' : 'tc-mint-pill'} text-[11px] font-semibold">
                            <c:out value="${rt.statusLabel}"/>
                        </span>
                    </div>
                    <div class="font-semibold text-on-surface"><c:out value="${rt.productName}"/> · <c:out value="${rt.customerName}"/></div>
                    <p class="text-on-surface-variant mb-0 line-clamp-2" style="overflow-wrap: anywhere;"><c:out value="${rt.reason}"/></p>
                </div>
                <div class="flex items-center gap-3 shrink-0">
                    <div class="text-right font-mono font-bold text-on-surface">
                        <div class="text-[11px] font-normal text-on-surface-variant">Hoàn / Đổi</div>
                        <span class="text-primary"><c:out value="${rt.refundAmountFormatted}"/></span>
                    </div>
                    <a href="${ctx}/admin/returns?selectedId=${rt.id}"
                       class="h-9 px-3.5 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold inline-flex items-center justify-center text-decoration-none shrink-0">
                        Thẩm định
                    </a>
                </div>
            </div>
        </c:forEach>
        <div id="admin-returns-empty" class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-8 text-center text-xs text-on-surface-variant" ${not empty returns ? 'hidden' : ''}>
            Không có phiếu đổi trả nào ở trạng thái này.
        </div>
    </div>
</div>

<c:if test="${not empty selectedReturn && not empty param.selectedId}">
    <c:set var="returnFinalized" value="${selectedReturn.status == 'RESTOCKED' || selectedReturn.status == 'REJECTED' || selectedReturn.status == 'APPROVED'}"/>
    <div id="admin-return-modal" role="dialog" aria-modal="true" aria-labelledby="admin-return-modal-title"
         class="tc-admin-modal-overlay is-open">
        <div class="tc-admin-modal-dialog border border-outline-variant" style="max-width:520px;">
            <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
                <div>
                    <span class="font-mono text-xs font-bold text-primary"><c:out value="${selectedReturn.returnCode}"/> · Đơn #<c:out value="${selectedReturn.orderCode}"/></span>
                    <h2 id="admin-return-modal-title" class="text-sm font-headline font-bold text-on-surface mt-0.5 mb-0">Biên bản thẩm định (<c:out value="${selectedReturn.storeCode}"/>)</h2>
                </div>
                <button type="button" data-close-modal="admin-return-modal" aria-label="Đóng"
                        class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                        style="cursor:pointer;">×</button>
            </div>
            <form action="${ctx}/admin/returns/${selectedReturn.id}/decision" method="post" class="p-5 space-y-4 text-xs m-0 overflow-y-auto">
                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                <div class="flex items-center justify-between gap-2 pb-2 border-b border-outline-variant/50">
                    <div>
                        <div class="font-semibold text-on-surface"><c:out value="${selectedReturn.productName}"/></div>
                        <div class="text-on-surface-variant"><c:out value="${selectedReturn.customerName}"/> · <span class="font-mono font-bold text-primary"><c:out value="${selectedReturn.refundAmountFormatted}"/></span></div>
                    </div>
                    <span class="px-2.5 py-0.5 rounded-full bg-primary-fixed text-primary font-semibold shrink-0"><c:out value="${selectedReturn.statusLabel}"/></span>
                </div>
                <div>
                    <label for="return-tech-note" class="block font-semibold text-on-surface mb-1">Biên bản kỹ thuật viên</label>
                    <textarea id="return-tech-note" name="technicianNote" rows="3" ${returnFinalized ? 'disabled' : ''} class="w-full p-3 rounded-xl border border-outline-variant bg-surface text-on-surface disabled:opacity-60 disabled:cursor-not-allowed"><c:out value="${selectedReturn.technicianNote}"/></textarea>
                </div>
                <div class="grid grid-cols-2 gap-2.5">
                    <button type="submit" name="decision" value="APPROVED" ${returnFinalized ? 'disabled' : ''}
                            class="h-10 rounded-xl bg-secondary hover:bg-[#115E59] text-white font-semibold border-0 disabled:opacity-50 disabled:cursor-not-allowed">
                        Duyệt đổi trả
                    </button>
                    <button type="submit" name="decision" value="REJECTED" ${returnFinalized ? 'disabled' : ''}
                            class="h-10 rounded-xl bg-error-container text-on-error-container font-semibold border-0 disabled:opacity-50 disabled:cursor-not-allowed">
                        Từ chối yêu cầu
                    </button>
                </div>
            </form>
        </div>
    </div>
    <script>
    (function () {
        var modal = document.getElementById('admin-return-modal');
        if (!modal) return;
        function close() { modal.classList.remove('is-open'); }
        modal.addEventListener('click', function (e) {
            if (e.target === modal || e.target.closest('[data-close-modal="admin-return-modal"]')) close();
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && modal.classList.contains('is-open')) close();
        });
    })();
    </script>
</c:if>
</body>
</html>
