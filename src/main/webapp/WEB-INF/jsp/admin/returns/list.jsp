<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Duyệt Yêu cầu Đổi trả &amp; Hoàn kho - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Thẩm định &amp; Duyệt đổi trả 7 ngày</h1>
            <p class="text-xs text-on-surface-variant mb-0">Kiểm định ngoại quan, phê duyệt hoàn tiền/đổi mới và cộng lại tồn kho chi nhánh tự động.</p>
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

    <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        <div class="xl:col-span-6 space-y-3">
            <c:forEach var="rt" items="${returns}">
                <a href="${ctx}/admin/returns?selectedId=${rt.id}"
                   class="return-row block rounded-2xl bg-surface-container-lowest border p-4 space-y-2 shadow-sm text-xs text-decoration-none transition-colors ${not empty selectedReturn && selectedReturn.id == rt.id ? 'border-primary ring-1 ring-primary' : 'border-outline-variant hover:border-primary'}"
                   data-status="${rt.status}">
                    <div class="flex items-center justify-between gap-2 flex-wrap">
                        <div class="flex items-center gap-2">
                            <span class="font-mono font-bold text-primary"><c:out value="${rt.returnCode}"/></span>
                            <span class="font-mono text-[11px] text-on-surface-variant">Đơn #<c:out value="${rt.orderCode}"/></span>
                            <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[10px] font-bold"><c:out value="${rt.storeCode}"/></span>
                        </div>
                        <span class="px-2.5 py-0.5 rounded-full ${rt.status == 'PENDING' ? 'bg-primary-fixed text-primary' : 'tc-mint-pill'} text-[11px] font-semibold">
                            <c:out value="${rt.statusLabel}"/>
                        </span>
                    </div>
                    <div class="font-semibold text-on-surface"><c:out value="${rt.productName}"/> · <c:out value="${rt.customerName}"/></div>
                    <p class="text-on-surface-variant mb-0 line-clamp-2" style="overflow-wrap: anywhere;"><c:out value="${rt.reason}"/></p>
                    <div class="font-mono font-bold text-on-surface pt-1">Hoàn / Đổi: <span class="text-primary"><c:out value="${rt.refundAmountFormatted}"/></span></div>
                </a>
            </c:forEach>
            <div id="admin-returns-empty" class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-8 text-center text-xs text-on-surface-variant" ${not empty returns ? 'hidden' : ''}>
                Không có phiếu đổi trả nào ở trạng thái này.
            </div>
        </div>

        <aside class="xl:col-span-6 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4 shadow-sm text-xs">
            <c:choose>
                <c:when test="${empty selectedReturn}">
                    <p class="text-on-surface-variant mb-0">Chọn một phiếu đổi trả để thẩm định.</p>
                </c:when>
                <c:otherwise>
                    <div class="flex items-center justify-between gap-2">
                        <div>
                            <span class="font-mono font-bold text-primary"><c:out value="${selectedReturn.returnCode}"/> · Đơn #<c:out value="${selectedReturn.orderCode}"/></span>
                            <h2 class="text-sm font-headline font-bold text-on-surface mt-0.5 mb-0">Biên bản thẩm định (<c:out value="${selectedReturn.storeCode}"/>)</h2>
                        </div>
                        <span class="px-2.5 py-0.5 rounded-full bg-primary-fixed text-primary font-semibold"><c:out value="${selectedReturn.statusLabel}"/></span>
                    </div>

                    <c:set var="returnFinalized" value="${selectedReturn.status == 'RESTOCKED' || selectedReturn.status == 'REJECTED' || selectedReturn.status == 'APPROVED'}"/>
                    <form action="${ctx}/admin/returns/${selectedReturn.id}/decision" method="post" class="space-y-4 m-0">
                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                        <!-- Lucian UX/UI Prompt #433 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#433 -->
                        <div class="ux u433">
                            <label class="u433-row">
                                <input class="u433-in" type="checkbox" name="restock" value="true" ${selectedReturn.restockItem ? 'checked' : ''} ${returnFinalized ? 'disabled' : ''}>
                                <span class="u433-cb" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="m5.5 12.5 4 4 9-9.5"/></svg></span>
                                <span>Cộng lại +1 vào tồn kho chi nhánh <span class="font-mono font-bold"><c:out value="${selectedReturn.storeCode}"/></span> sau khi duyệt</span>
                            </label>
                        </div>
                        <div>
                            <label for="return-tech-note" class="block font-semibold text-on-surface mb-1">Biên bản kỹ thuật viên</label>
                            <textarea id="return-tech-note" name="technicianNote" rows="3" ${returnFinalized ? 'disabled' : ''} class="w-full p-3 rounded-xl border border-outline-variant bg-surface text-on-surface disabled:opacity-60 disabled:cursor-not-allowed"><c:out value="${selectedReturn.technicianNote}"/></textarea>
                        </div>
                        <div class="grid grid-cols-2 gap-2.5">
                            <button type="submit" name="decision" value="APPROVED" ${returnFinalized ? 'disabled' : ''}
                                    class="h-10 rounded-xl bg-secondary hover:bg-[#115E59] text-white font-semibold border-0 disabled:opacity-50 disabled:cursor-not-allowed">
                                Duyệt đổi trả / Hoàn kho
                            </button>
                            <button type="submit" name="decision" value="REJECTED" ${returnFinalized ? 'disabled' : ''}
                                    class="h-10 rounded-xl bg-error-container text-on-error-container font-semibold border-0 disabled:opacity-50 disabled:cursor-not-allowed">
                                Từ chối yêu cầu
                            </button>
                        </div>
                    </form>
                </c:otherwise>
            </c:choose>
        </aside>
    </div>
</div>
</body>
</html>
