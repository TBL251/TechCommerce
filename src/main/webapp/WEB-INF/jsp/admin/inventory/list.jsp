<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản lý Tồn kho SKU theo Chi nhánh - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <!-- Page Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
                Tồn kho SKU theo Chi nhánh
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Kiểm tra và cập nhật số lượng tồn kho thực tế. Khi cập nhật từ 0 lên &gt; 0, hệ thống tự động gửi email báo có hàng lại cho khách đã đăng ký.
            </p>
        </div>

        <c:if test="${not empty selectedStore}">
            <div class="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl bg-primary-fixed text-primary text-xs font-semibold">
                <span class="material-symbols-outlined text-[18px]">storefront</span>
                <span>Đang xem kho: <strong class="font-mono"><c:out value="${selectedStore.code}"/></strong> · <c:out value="${selectedStore.name}"/></span>
            </div>
        </c:if>
    </div>

    <c:if test="${not empty error}">
        <div class="p-3 rounded-xl bg-error-container text-on-error-container text-xs font-medium flex items-center gap-2" role="alert">
            <span class="material-symbols-outlined text-[18px] shrink-0">error</span>
            <span><c:out value="${error}"/></span>
        </div>
    </c:if>
    <c:if test="${not empty message}">
        <div class="p-3 rounded-xl bg-tertiary-fixed/40 text-tertiary text-xs font-medium flex items-center gap-2" role="status">
            <span class="material-symbols-outlined text-[18px] shrink-0">check_circle</span>
            <span><c:out value="${message}"/></span>
        </div>
    </c:if>

    <!-- Branch Selector Tabs (ADMIN can switch all branches; STAFF sees their assigned branch) -->
    <div class="flex flex-wrap items-center gap-2">
        <c:forEach var="st" items="${stores}">
            <c:set var="isCurrent" value="${not empty selectedStore and selectedStore.id == st.id}"/>
            <c:choose>
                <c:when test="${currentUser.role == 'ADMIN' || currentUser.storeId == st.id}">
                    <a href="${pageContext.request.contextPath}/admin/inventory?storeId=${st.id}"
                       class="px-4 py-2 rounded-xl text-xs font-semibold text-decoration-none transition-colors ${isCurrent ? 'bg-primary-container text-on-primary shadow-sm' : 'bg-surface-container-lowest hover:bg-surface-container text-on-surface border border-surface-container-high'}">
                        <span class="font-mono font-bold"><c:out value="${st.code}"/></span> · <c:out value="${st.name}"/>
                    </a>
                </c:when>
                <c:otherwise>
                    <span class="px-4 py-2 rounded-xl text-xs font-medium bg-surface-container-low text-outline cursor-not-allowed">
                        <span class="font-mono"><c:out value="${st.code}"/></span> · <c:out value="${st.name}"/> (Khóa)
                    </span>
                </c:otherwise>
            </c:choose>
        </c:forEach>
    </div>

    <!-- Inventory Table -->
    <section class="rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high overflow-hidden flex flex-col">
        <div class="p-5 border-b border-surface-container flex items-center justify-between">
            <h2 class="text-base font-headline font-bold text-on-surface mb-0">
                Bảng tồn kho biến thể SKU
                <c:if test="${not empty selectedStore}">
                    — <c:out value="${selectedStore.name}"/> (<c:out value="${selectedStore.code}"/>)
                </c:if>
            </h2>
            <span class="text-xs font-mono text-on-surface-variant">Tổng SKU: <c:out value="${not empty variants ? variants.size() : 0}"/></span>
        </div>

        <div class="overflow-x-auto">
            <table class="w-full text-left text-xs mb-0">
                <thead>
                <tr class="bg-surface-container text-on-surface-variant font-label text-[11px] uppercase tracking-wider font-semibold">
                    <th class="py-3 px-4 pl-6">Mã SKU</th>
                    <th class="py-3 px-4">Sản phẩm &amp; Biến thể</th>
                    <th class="py-3 px-4">Giá bán</th>
                    <th class="py-3 px-4">Tồn kho hiện tại</th>
                    <th class="py-3 px-4 pr-6 text-right">Cập nhật số lượng</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-surface-container-low">
                <c:forEach var="v" items="${variants}">
                    <c:set var="qty" value="${not empty stockMap[v.id] ? stockMap[v.id] : 0}"/>
                    <tr class="hover:bg-surface-container-low/60 transition-colors">
                        <td class="py-3.5 px-4 pl-6 font-mono font-bold text-primary"><c:out value="${v.sku}"/></td>
                        <td class="py-3.5 px-4">
                            <div class="font-headline font-bold text-on-surface"><c:out value="${v.product.name}"/></div>
                            <div class="text-[11px] text-on-surface-variant">
                                <c:out value="${v.variantName}"/>
                                <c:if test="${not empty v.color}"> · <c:out value="${v.color}"/></c:if>
                                <c:if test="${not empty v.storage}"> · <c:out value="${v.storage}"/></c:if>
                            </div>
                        </td>
                        <td class="py-3.5 px-4 font-mono font-semibold text-on-surface">
                            <fmt:formatNumber value="${v.price}" type="number" groupingUsed="true"/>₫
                        </td>
                        <td class="py-3.5 px-4">
                            <c:choose>
                                <c:when test="${qty == 0}">
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold bg-error-container text-on-error-container">
                                        <span class="w-1.5 h-1.5 rounded-full bg-error"></span>
                                        Hết hàng (0)
                                    </span>
                                </c:when>
                                <c:when test="${qty <= 5}">
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold bg-amber-100 text-amber-800">
                                        <span class="w-1.5 h-1.5 rounded-full bg-amber-600"></span>
                                        Sắp hết (<c:out value="${qty}"/> máy)
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold bg-tertiary-fixed/40 text-tertiary">
                                        <span class="w-1.5 h-1.5 rounded-full bg-tertiary-container"></span>
                                        Sẵn hàng (<c:out value="${qty}"/> máy)
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="py-3.5 px-4 pr-6 text-right">
                            <c:if test="${not empty selectedStore}">
                                <form action="${pageContext.request.contextPath}/admin/inventory/update" method="post" class="inline-flex items-center gap-2">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <input type="hidden" name="storeId" value="${selectedStore.id}"/>
                                    <input type="hidden" name="variantId" value="${v.id}"/>
                                    <input type="number" name="quantity" value="${qty}" min="0" max="99999" required
                                           aria-label="Số lượng tồn kho cho ${v.sku}"
                                           class="w-24 h-9 px-3 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
                                    <button type="submit"
                                            class="h-9 px-3.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold border-0">
                                        Lưu
                                    </button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </section>
</div>
</body>
</html>
