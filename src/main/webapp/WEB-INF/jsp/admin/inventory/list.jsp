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
            <p class="text-xs text-on-surface-variant mb-0">Cập nhật trực tiếp số lượng thực tế tại từng showroom, đồng bộ ngay lên Storefront.</p>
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
                    <th class="py-3 px-4 font-semibold text-right">Điều chỉnh trực tiếp</th>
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
                            <div class="inline-flex items-center gap-1.5">
                                <form action="${ctx}/admin/inventory/${inv.id}/adjust" method="post" class="inline m-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <input type="hidden" name="storeId" value="${selectedStoreId}"/>
                                    <input type="hidden" name="delta" value="-1"/>
                                    <button type="submit" class="px-2.5 py-1 rounded-lg bg-surface-container-low hover:bg-error-container text-on-surface hover:text-error font-mono font-bold border-0">−1</button>
                                </form>
                                <form action="${ctx}/admin/inventory/${inv.id}/adjust" method="post" class="inline m-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <input type="hidden" name="storeId" value="${selectedStoreId}"/>
                                    <input type="hidden" name="delta" value="1"/>
                                    <button type="submit" class="px-2.5 py-1 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white font-mono font-bold border-0">+1</button>
                                </form>
                                <form action="${ctx}/admin/inventory/${inv.id}/adjust" method="post" class="inline m-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <input type="hidden" name="storeId" value="${selectedStoreId}"/>
                                    <input type="hidden" name="delta" value="5"/>
                                    <button type="submit" class="px-2.5 py-1 rounded-lg tc-mint-pill font-mono font-bold border-0">+5 nhập</button>
                                </form>
                            </div>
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
