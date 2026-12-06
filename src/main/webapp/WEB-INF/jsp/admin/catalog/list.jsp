<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Danh mục &amp; Sản phẩm - TechCommerce Admin</title>
</head>
<body>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Danh mục &amp; Sản phẩm SKU</h1>
            <p class="text-xs text-on-surface-variant mb-0">Quản lý danh sách SKU, giá niêm yết, phân loại danh mục và thương hiệu chính hãng.</p>
        </div>

        <!-- Lucian #039 Sliding Pill Switch -->
        <div class="ux u039" data-filter-target=".cat-admin-pane" data-filter-attr="pane">
            <div class="u039-tabs" role="tablist" aria-label="Phân khu quản lý danh mục">
                <span class="u039-pill" aria-hidden="true"></span>
                <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="SKU">Sản phẩm (${fn:length(products)})</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="CATEGORY">Danh mục (${fn:length(categories)})</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="BRAND">Thương hiệu (${fn:length(brands)})</button>
            </div>
        </div>
    </div>

    <!-- SKU Table Pane -->
    <div class="cat-admin-pane rounded-2xl bg-surface-container-lowest border border-surface-container-high overflow-hidden shadow-sm" data-pane="SKU">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[660px] text-xs">
                <thead>
                <tr class="border-b border-surface-container bg-surface-container-low/60 text-on-surface-variant">
                    <th class="py-3 px-4 font-semibold">Mã SKU</th>
                    <th class="py-3 px-4 font-semibold">Tên sản phẩm</th>
                    <th class="py-3 px-4 font-semibold">Danh mục / Hãng</th>
                    <th class="py-3 px-4 font-semibold text-right">Giá bán</th>
                    <th class="py-3 px-4 font-semibold text-right">Tổng tồn</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-surface-container">
                <c:forEach var="p" items="${products}">
                    <tr class="hover:bg-surface-container-low/40">
                        <td class="py-3 px-4 font-mono font-bold text-primary"><c:out value="${p.sku()}"/></td>
                        <td class="py-3 px-4 font-semibold text-on-surface"><c:out value="${p.name()}"/></td>
                        <td class="py-3 px-4 text-on-surface-variant"><c:out value="${p.category()}"/> · <c:out value="${p.brand()}"/></td>
                        <td class="py-3 px-4 text-right font-mono font-semibold text-on-surface"><c:out value="${p.priceText()}"/></td>
                        <td class="py-3 px-4 text-right">
                            <span class="px-2 py-0.5 rounded-full tc-mint-pill font-mono font-bold">${p.totalStock()}</span>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Categories Pane -->
    <div class="cat-admin-pane grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4" data-pane="CATEGORY" hidden>
        <c:forEach var="cat" items="${categories}">
            <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-4 space-y-1">
                <div class="text-sm font-headline font-bold text-on-surface"><c:out value="${cat}"/></div>
                <div class="text-xs text-on-surface-variant">Trạng thái: Đang hiển thị trên storefront</div>
            </div>
        </c:forEach>
    </div>

    <!-- Brands Pane -->
    <div class="cat-admin-pane grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-4" data-pane="BRAND" hidden>
        <c:forEach var="b" items="${brands}">
            <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-4 text-center space-y-1">
                <div class="text-sm font-headline font-bold text-primary"><c:out value="${b}"/></div>
                <div class="text-[11px] text-on-surface-variant">Đại lý ủy quyền</div>
            </div>
        </c:forEach>
    </div>
</div>
</body>
</html>
