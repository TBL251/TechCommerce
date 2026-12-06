<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>So sánh &amp; Yêu thích - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<section class="w-full py-6 sm:py-8 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-6">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div>
                <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
                    So sánh thông số &amp; Danh sách yêu thích
                </h1>
                <p class="text-xs text-on-surface-variant mb-0">Đối chiếu nhanh cấu hình, giá bán và tồn kho 3 chi nhánh trước khi đặt giữ máy.</p>
            </div>

            <!-- Lucian #039 Sliding Pill Switch -->
            <div class="ux u039" data-filter-target=".cw-panel" data-filter-attr="panel">
                <div class="u039-tabs" role="tablist" aria-label="Chuyển đổi So sánh và Yêu thích">
                    <span class="u039-pill" aria-hidden="true"></span>
                    <button class="u039-tab" type="button" role="tab" aria-selected="${activeTab != 'WISHLIST'}" data-filter-value="COMPARE">So sánh (3)</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="${activeTab == 'WISHLIST'}" data-filter-value="WISHLIST">Yêu thích (4)</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="ALL">Xem cả hai</button>
                </div>
            </div>
        </div>

        <!-- Compare Table Panel -->
        <div class="cw-panel rounded-2xl bg-surface-container-lowest border border-surface-container-high overflow-hidden" data-panel="COMPARE">
            <div class="px-5 py-4 border-b border-surface-container flex items-center justify-between">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Bảng đối chiếu cấu hình (3 SKU)</h2>
                <a href="${ctx}/products" class="text-xs font-semibold text-primary text-decoration-none hover:underline">+ Thêm sản phẩm</a>
            </div>
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse min-w-[640px] text-xs">
                    <thead>
                    <tr class="border-b border-surface-container bg-surface-container-low/60">
                        <th class="py-3 px-4 font-semibold text-on-surface-variant w-44">Tiêu chí</th>
                        <c:forEach var="item" items="${compareItems}">
                            <th class="py-3 px-4 font-headline font-bold text-on-surface">
                                <a href="${ctx}/products/${item.slug()}" class="text-on-surface hover:text-primary text-decoration-none">
                                    <c:out value="${item.name()}"/>
                                </a>
                                <div class="font-mono text-[11px] font-normal text-on-surface-variant mt-0.5"><c:out value="${item.sku()}"/></div>
                            </th>
                        </c:forEach>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-surface-container">
                    <tr>
                        <td class="py-3 px-4 text-on-surface-variant">Giá bán</td>
                        <c:forEach var="item" items="${compareItems}">
                            <td class="py-3 px-4 font-mono font-bold text-primary text-sm"><c:out value="${item.priceText()}"/></td>
                        </c:forEach>
                    </tr>
                    <tr>
                        <td class="py-3 px-4 text-on-surface-variant">Thông số chính</td>
                        <c:forEach var="item" items="${compareItems}">
                            <td class="py-3 px-4 text-on-surface"><c:out value="${item.spec1()}"/></td>
                        </c:forEach>
                    </tr>
                    <tr>
                        <td class="py-3 px-4 text-on-surface-variant">Bộ nhớ / Lưu trữ</td>
                        <c:forEach var="item" items="${compareItems}">
                            <td class="py-3 px-4 text-on-surface"><c:out value="${item.spec2()}"/></td>
                        </c:forEach>
                    </tr>
                    <tr>
                        <td class="py-3 px-4 text-on-surface-variant">Màn hình / Tản nhiệt</td>
                        <c:forEach var="item" items="${compareItems}">
                            <td class="py-3 px-4 text-on-surface"><c:out value="${item.spec3()}"/></td>
                        </c:forEach>
                    </tr>
                    <tr>
                        <td class="py-3 px-4 text-on-surface-variant">Tồn kho toàn chuỗi</td>
                        <c:forEach var="item" items="${compareItems}">
                            <td class="py-3 px-4 font-mono">
                                <span class="px-2 py-0.5 rounded-full tc-mint-pill font-semibold">${item.totalStock()} máy</span>
                            </td>
                        </c:forEach>
                    </tr>
                    <tr>
                        <td class="py-3 px-4 text-on-surface-variant">Thao tác</td>
                        <c:forEach var="item" items="${compareItems}">
                            <td class="py-3 px-4">
                                <a href="${ctx}/cart"
                                   class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-primary-container hover:bg-primary text-white text-xs font-semibold text-decoration-none">
                                    Thêm vào giỏ
                                </a>
                            </td>
                        </c:forEach>
                    </tr>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Saved Wishlist Grid -->
        <div class="cw-panel space-y-4" data-panel="WISHLIST">
            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Sản phẩm đã lưu yêu thích</h2>
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                <c:forEach var="w" items="${wishlistItems}">
                    <article class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-4 flex flex-col justify-between gap-3">
                        <div class="space-y-2.5">
                            <div class="rounded-xl overflow-hidden bg-white h-32 flex items-center justify-center">
                                <img src="<c:out value='${w.imageUrl()}'/>" alt="<c:out value='${w.name()}'/>"
                                     class="w-full h-full object-cover" loading="lazy">
                            </div>
                            <a href="${ctx}/products/${w.slug()}" class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none leading-snug">
                                <c:out value="${w.name()}"/>
                            </a>
                            <div class="font-mono text-sm font-bold text-primary"><c:out value="${w.priceText()}"/></div>
                        </div>
                        <div class="flex items-center gap-2">
                            <a href="${ctx}/cart"
                               class="flex-1 h-9 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold inline-flex items-center justify-center text-decoration-none">
                                Cho vào giỏ
                            </a>
                            <a href="${ctx}/products/${w.slug()}"
                               class="w-9 h-9 rounded-xl bg-surface-container-low text-on-surface inline-flex items-center justify-center text-decoration-none"
                               title="Xem chi tiết">
                                <span class="material-symbols-outlined text-[18px]">open_in_new</span>
                            </a>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </div>
    </div>
</section>
</body>
</html>
