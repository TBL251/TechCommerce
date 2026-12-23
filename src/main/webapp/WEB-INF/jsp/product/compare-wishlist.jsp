<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>So sánh &amp; Yêu thích - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="w-full max-w-7xl mx-auto px-4 sm:px-6 py-6 sm:py-8 space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface mb-1">So sánh cấu hình &amp; Yêu thích</h1>
            <p class="text-xs text-on-surface-variant mb-0">Đối chiếu thông số kỹ thuật, giá bán và tồn kho thực tế trước khi đặt giữ máy.</p>
        </div>
        <div class="ux u039" data-filter-target=".cw-panel" data-filter-attr="panel">
            <div class="u039-tabs" role="tablist" aria-label="Chuyển đổi So sánh và Yêu thích">
                <span class="u039-pill" aria-hidden="true"></span>
                <button class="u039-tab" type="button" role="tab" aria-selected="${activeTab != 'WISHLIST'}" data-filter-value="COMPARE">So sánh (${fn:length(compareItems)})</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="${activeTab == 'WISHLIST'}" data-filter-value="WISHLIST">Yêu thích (${fn:length(wishlistItems)})</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="ALL">Cả hai</button>
            </div>
        </div>
    </div>

    <!-- Compare Panel -->
    <div class="cw-panel tc-pane-fade rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden" data-panel="COMPARE" ${activeTab == 'WISHLIST' ? 'hidden' : ''}>
        <div class="px-5 py-4 border-b border-outline-variant/60 flex flex-wrap items-center justify-between gap-3">
            <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Bảng đối chiếu cấu hình (${fn:length(compareItems)} sản phẩm)</h2>
            <div class="flex items-center gap-3 flex-wrap">
                <c:if test="${fn:length(compareItems) > 1}">
                    <label class="inline-flex items-center gap-2 text-xs font-semibold text-on-surface cursor-pointer select-none px-3 py-1 rounded-full border border-outline-variant bg-surface">
                        <input id="tc-compare-diff-only" type="checkbox" style="margin:0; accent-color:#2563eb; width:14px; height:14px;">
                        <span>Chỉ hiện điểm khác biệt</span>
                    </label>
                </c:if>
                <a href="${ctx}/products" class="text-xs font-semibold text-primary text-decoration-none hover:underline">+ Thêm sản phẩm</a>
            </div>
        </div>
        <c:choose>
            <c:when test="${empty compareItems}">
                <div class="p-8 text-center space-y-3">
                    <p class="text-sm font-semibold text-on-surface mb-0">Danh sách so sánh đang trống</p>
                    <p class="text-xs text-on-surface-variant mb-0">Chọn tối đa 4 sản phẩm từ trang danh mục để đối chiếu thông số kỹ thuật cạnh nhau.</p>
                    <a href="${ctx}/products" class="inline-flex items-center justify-center px-4 py-2 rounded-xl bg-primary text-white text-xs font-semibold text-decoration-none">Chọn sản phẩm so sánh</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="overflow-x-auto">
                    <table class="w-full text-left border-collapse ${fn:length(compareItems) > 1 ? 'min-w-[640px]' : ''} text-xs">
                        <thead>
                        <tr class="border-b border-outline-variant/60 bg-surface-container-low/60">
                            <th class="py-3 px-4 font-semibold text-on-surface-variant ${fn:length(compareItems) > 1 ? 'w-44' : 'w-28 sm:w-44'}">Tiêu chí</th>
                            <c:forEach var="item" items="${compareItems}">
                                <th class="py-3 px-4">
                                    <div class="flex items-start justify-between gap-2">
                                        <a href="${ctx}/products/${item.slug}" class="font-headline font-bold text-on-surface hover:text-primary text-decoration-none">
                                            <c:out value="${item.name}"/>
                                        </a>
                                        <form action="${ctx}/compare/toggle" method="post" class="m-0 shrink-0">
                                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                            <input type="hidden" name="productId" value="${item.id}"/>
                                            <button type="submit" title="Bỏ so sánh" aria-label="Bỏ so sánh <c:out value='${item.name}'/>"
                                                    class="w-7 h-7 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:text-error hover:bg-error-container border-0 bg-transparent transition-colors">×</button>
                                        </form>
                                    </div>
                                    <div class="font-mono text-[11px] font-normal text-on-surface-variant mt-0.5"><c:out value="${not empty skuByProduct[item.id] ? skuByProduct[item.id] : item.sku}"/></div>
                                </th>
                            </c:forEach>
                        </tr>
                        </thead>
                        <tbody id="tc-compare-tbody" class="divide-y divide-outline-variant/40">
                        <tr class="tc-diff-row" data-compare-row="spec">
                            <td class="py-3 px-4 text-on-surface-variant">Giá bán</td>
                            <c:forEach var="item" items="${compareItems}">
                                <td class="py-3 px-4 font-mono font-bold text-primary text-sm"><c:out value="${item.priceFormatted}"/></td>
                            </c:forEach>
                        </tr>
                        <tr class="tc-diff-row" data-compare-row="spec">
                            <td class="py-3 px-4 text-on-surface-variant">Vi xử lý / Tấm nền</td>
                            <c:forEach var="item" items="${compareItems}"><td class="py-3 px-4 text-on-surface"><c:out value="${item.specCpu}"/></td></c:forEach>
                        </tr>
                        <tr class="tc-diff-row" data-compare-row="spec">
                            <td class="py-3 px-4 text-on-surface-variant">Bộ nhớ / Lưu trữ</td>
                            <c:forEach var="item" items="${compareItems}"><td class="py-3 px-4 text-on-surface"><c:out value="${item.specRamStorage}"/></td></c:forEach>
                        </tr>
                        <tr class="tc-diff-row" data-compare-row="spec">
                            <td class="py-3 px-4 text-on-surface-variant">Màn hình / Tản nhiệt</td>
                            <c:forEach var="item" items="${compareItems}"><td class="py-3 px-4 text-on-surface"><c:out value="${item.specDisplay}"/></td></c:forEach>
                        </tr>
                        <tr class="tc-diff-row" data-compare-row="spec">
                            <td class="py-3 px-4 text-on-surface-variant">Tồn kho sẵn</td>
                            <c:forEach var="item" items="${compareItems}">
                                <td class="py-3 px-4 font-mono"><span class="px-2 py-0.5 rounded-full tc-mint-pill font-semibold">${not empty stockByProduct[item.id] ? stockByProduct[item.id] : 0} máy</span></td>
                            </c:forEach>
                        </tr>
                        <tr>
                            <td class="py-3 px-4 text-on-surface-variant">Thao tác</td>
                            <c:forEach var="item" items="${compareItems}">
                                <td class="py-3 px-4">
                                    <form action="${ctx}/cart/add" method="post" class="m-0">
                                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                        <input type="hidden" name="productId" value="${item.id}"/>
                                        <button type="submit" class="min-h-[32px] px-3 py-1.5 rounded-lg bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0">Thêm vào giỏ</button>
                                    </form>
                                </td>
                            </c:forEach>
                        </tr>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- Wishlist Grid -->
    <div class="cw-panel tc-pane-fade space-y-4" data-panel="WISHLIST" ${activeTab != 'WISHLIST' ? 'hidden' : ''}>
        <h2 class="text-base font-headline font-bold text-on-surface mb-0">Danh sách sản phẩm yêu thích (${fn:length(wishlistItems)})</h2>
        <c:choose>
            <c:when test="${empty wishlistItems}">
                <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-8 text-center space-y-3">
                    <p class="text-sm font-semibold text-on-surface mb-0">Chưa có sản phẩm yêu thích</p>
                    <p class="text-xs text-on-surface-variant mb-0">Nhấn biểu tượng trái tim trên sản phẩm để lưu lại theo dõi giá và tồn kho chi nhánh.</p>
                    <a href="${ctx}/products" class="inline-flex items-center justify-center px-4 py-2 rounded-xl bg-primary text-white text-xs font-semibold text-decoration-none">Khám phá sản phẩm</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                    <c:forEach var="w" items="${wishlistItems}">
                        <article class="tc-product-card rounded-2xl bg-surface-container-lowest border border-outline-variant p-4 flex flex-col justify-between gap-3">
                            <div class="space-y-2.5">
                                <a href="${ctx}/products/${w.slug}" class="block rounded-xl overflow-hidden bg-white h-36">
                                    <img src="<c:out value='${w.imageUrl}'/>" alt="<c:out value='${w.name}'/>" width="320" height="144" class="w-full h-full object-contain p-2 bg-white" loading="lazy"/>
                                </a>
                                <a href="${ctx}/products/${w.slug}" class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none leading-snug"><c:out value="${w.name}"/></a>
                                <div class="font-mono text-sm font-bold text-primary"><c:out value="${w.priceFormatted}"/></div>
                            </div>
                            <div class="flex items-center gap-2">
                                <form action="${ctx}/cart/add" method="post" class="flex-1 m-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <input type="hidden" name="productId" value="${w.id}"/>
                                    <button type="submit" class="w-full h-9 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0">Cho vào giỏ</button>
                                </form>
                                <form action="${ctx}/wishlist/toggle" method="post" class="m-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <input type="hidden" name="productId" value="${w.id}"/>
                                    <button type="submit" title="Bỏ yêu thích" aria-label="Bỏ yêu thích <c:out value='${w.name}'/>" class="w-9 h-9 rounded-xl bg-surface-container-low hover:bg-error-container text-error inline-flex items-center justify-center border-0">
                                        <span class="material-symbols-outlined text-[18px]">delete</span>
                                    </button>
                                </form>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>
<script>
(function () {
    var toggle = document.getElementById('tc-compare-diff-only');
    var tbody = document.getElementById('tc-compare-tbody');
    if (!toggle || !tbody) return;
    function applyDiff() {
        var onlyDiff = toggle.checked;
        tbody.querySelectorAll('tr[data-compare-row="spec"]').forEach(function (tr) {
            var cells = Array.prototype.slice.call(tr.querySelectorAll('td'), 1);
            var vals = cells.map(function (td) { return (td.textContent || '').trim().toLowerCase(); });
            var isDiff = new Set(vals).size > 1;
            tr.classList.toggle('is-diff-highlight', isDiff);
            tr.classList.toggle('is-diff-hidden', onlyDiff && !isDiff);
        });
    }
    toggle.addEventListener('change', applyDiff);
    applyDiff();
})();
</script>
</body>
</html>
