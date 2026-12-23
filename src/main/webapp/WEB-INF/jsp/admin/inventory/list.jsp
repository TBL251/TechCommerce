<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản lý Tồn kho SKU theo Chi nhánh - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Quản lý tồn kho SKU theo chi nhánh</h1>
            <p class="text-xs text-on-surface-variant mb-0">Nhập số lượng mới rồi bấm <strong>Cập nhật</strong> để lưu và đồng bộ ngay lên Storefront.</p>
        </div>
        <div class="flex items-center gap-2 flex-wrap">
            <c:forEach var="st" items="${stores}">
                <a href="${ctx}/admin/inventory?storeId=${st.id}"
                   class="px-3.5 py-2 rounded-xl text-xs font-semibold text-decoration-none transition-colors ${selectedStoreId == st.id ? 'bg-primary text-white shadow-sm' : 'bg-surface-container-lowest border border-outline-variant text-on-surface hover:border-primary'}">
                    <c:out value="${st.code}"/> · <c:out value="${st.city}"/>
                </a>
            </c:forEach>
        </div>
    </div>

    <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden shadow-sm">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[680px] text-xs">
                <thead>
                <tr class="border-b border-outline-variant/60 bg-surface-container-low/60 text-on-surface-variant">
                    <th class="py-3 px-4 font-semibold">SKU / Sản phẩm</th>
                    <th class="py-3 px-4 font-semibold">Chi nhánh</th>
                    <th class="py-3 px-4 font-semibold text-center">Tổng tồn</th>
                    <th class="py-3 px-4 font-semibold text-center">Đang giữ đơn</th>
                    <th class="py-3 px-4 font-semibold text-center">Khả dụng</th>
                    <th class="py-3 px-4 font-semibold text-right">Cập nhật số lượng</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-outline-variant/40">
                <c:forEach var="inv" items="${inventories}">
                    <tr class="hover:bg-surface-container-low/40">
                        <td class="py-3 px-4">
                            <div class="font-semibold text-on-surface"><c:out value="${inv.product.name}"/></div>
                            <div class="font-mono text-[11px] text-primary mt-0.5"><c:out value="${inv.product.sku}"/></div>
                        </td>
                        <td class="py-3 px-4 font-mono font-bold text-on-surface"><c:out value="${inv.store.code}"/></td>
                        <td class="py-3 px-4 text-center font-mono font-bold text-on-surface">${inv.quantity}</td>
                        <td class="py-3 px-4 text-center font-mono text-on-surface-variant">${inv.reservedQuantity}</td>
                        <td class="py-3 px-4 text-center">
                            <span class="px-2.5 py-0.5 rounded-full font-mono font-bold ${inv.available <= 5 ? 'bg-error-container text-on-error-container' : 'tc-mint-pill'}">
                                ${inv.available}
                            </span>
                        </td>
                        <td class="py-3 px-4 text-right">
                            <form action="${ctx}/admin/inventory/${inv.id}/adjust" method="post" class="inline-flex items-center justify-end gap-1.5 m-0">
                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                <input type="hidden" name="storeId" value="${selectedStoreId}"/>
                                <label for="inv-qty-${inv.id}" class="sr-only">Số lượng tồn mới cho <c:out value="${inv.product.sku}"/></label>
                                <input id="inv-qty-${inv.id}" name="exactQty" type="number" min="0" max="100000" required
                                       value="${inv.quantity}"
                                       class="w-20 h-8 px-2 rounded-lg border border-outline-variant bg-surface font-mono text-center font-bold text-on-surface focus:outline-none focus:border-primary"/>
                                <button type="submit"
                                        class="h-8 px-3 rounded-lg bg-primary hover:bg-primary-container text-white font-semibold border-0 transition-colors shrink-0"
                                        style="cursor:pointer;">
                                    Cập nhật
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>
