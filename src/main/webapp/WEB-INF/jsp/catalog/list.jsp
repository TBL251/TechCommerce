<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Danh sách sản phẩm công nghệ chính hãng - TechCommerce</title>
</head>
<body>
<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-8">
    <!-- Top Header & Branch Context -->
    <div class="flex flex-col md:flex-row md:items-end justify-between gap-4">
        <div>
            <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-surface-container-highest text-xs font-semibold text-primary mb-2">
                <span class="material-symbols-outlined text-[16px]">storefront</span>
                <c:choose>
                    <c:when test="${not empty currentStore}">
                        <span>Tồn kho tại: <strong><c:out value="${currentStore.name}"/> (<c:out value="${currentStore.code}"/>)</strong></span>
                    </c:when>
                    <c:otherwise>
                        <span>Tồn kho tổng toàn hệ thống (Hà Nội · TP.HCM · Đà Nẵng)</span>
                    </c:otherwise>
                </c:choose>
            </div>
            <h1 class="text-2xl sm:text-3xl font-headline font-bold text-on-surface tracking-tight mb-0">
                <c:choose>
                    <c:when test="${not empty searchQuery}">
                        Kết quả tìm kiếm: &ldquo;<c:out value="${searchQuery}"/>&rdquo;
                    </c:when>
                    <c:otherwise>Danh mục thiết bị công nghệ</c:otherwise>
                </c:choose>
            </h1>
        </div>

        <div class="flex items-center gap-2.5">
            <a href="${pageContext.request.contextPath}/compare"
               class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-surface-container-lowest hover:bg-surface-container text-xs font-semibold text-on-surface border border-surface-container-high text-decoration-none">
                <span class="material-symbols-outlined text-[18px] text-primary-container">compare_arrows</span>
                <span>Bảng so sánh</span>
            </a>
            <a href="${pageContext.request.contextPath}/wishlist"
               class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-surface-container-lowest hover:bg-surface-container text-xs font-semibold text-on-surface border border-surface-container-high text-decoration-none">
                <span class="material-symbols-outlined text-[18px] text-error">favorite</span>
                <span>Yêu thích</span>
            </a>
        </div>
    </div>

    <!-- Filter Bar (Category, Brand, Unaccented Search) -->
    <section class="p-4 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high">
        <form action="${pageContext.request.contextPath}/products" method="get" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-12 gap-3 items-end">
            <div class="lg:col-span-5">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="filterQuery">Từ khóa (hỗ trợ tìm không dấu)</label>
                <input id="filterQuery" name="q" type="search" value="<c:out value='${searchQuery}'/>"
                       placeholder="Nhập tên máy, dòng chip, ví dụ: dien thoai, laptop, macbook..."
                       class="w-full h-10 px-3.5 text-xs rounded-xl bg-surface-container-low text-on-surface border-0"/>
            </div>
            <div class="lg:col-span-3">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="filterCategory">Danh mục</label>
                <select id="filterCategory" name="category"
                        class="w-full h-10 px-3 text-xs rounded-xl bg-surface-container-low text-on-surface border-0">
                    <option value="">Tất cả danh mục</option>
                    <c:forEach var="cat" items="${categories}">
                        <option value="${cat.slug}" ${selectedCategory == cat.slug ? 'selected' : ''}>
                            <c:out value="${cat.name}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="lg:col-span-2">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="filterBrand">Thương hiệu</label>
                <select id="filterBrand" name="brand"
                        class="w-full h-10 px-3 text-xs rounded-xl bg-surface-container-low text-on-surface border-0">
                    <option value="">Tất cả hãng</option>
                    <c:forEach var="br" items="${brands}">
                        <option value="${br.slug}" ${selectedBrand == br.slug ? 'selected' : ''}>
                            <c:out value="${br.name}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="lg:col-span-2 flex gap-2">
                <button type="submit"
                        class="flex-1 h-10 px-4 rounded-xl bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold border-0">
                    Lọc
                </button>
                <a href="${pageContext.request.contextPath}/products"
                   class="h-10 px-3 rounded-xl bg-surface-container hover:bg-surface-container-high text-on-surface text-xs font-semibold flex items-center justify-center text-decoration-none">
                    Xóa
                </a>
            </div>
        </form>
    </section>

    <!-- Product Grid -->
    <c:choose>
        <c:when test="${empty products}">
            <div class="p-12 rounded-2xl bg-surface-container-lowest border border-surface-container-high text-center space-y-3">
                <span class="material-symbols-outlined text-4xl text-outline">inventory_2</span>
                <h2 class="text-base font-headline font-bold text-on-surface">Không tìm thấy sản phẩm phù hợp</h2>
                <p class="text-xs text-on-surface-variant max-w-md mx-auto">
                    Thử tìm kiếm với từ khóa không dấu khác hoặc xóa bộ lọc danh mục/thương hiệu.
                </p>
                <a href="${pageContext.request.contextPath}/products"
                   class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-primary-container text-on-primary text-xs font-semibold text-decoration-none">
                    Xem toàn bộ sản phẩm
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
                <c:forEach var="p" items="${products}">
                    <c:set var="defVar" value="${p.defaultVariant}"/>
                    <c:set var="stock" value="${not empty productStockMap[p.id] ? productStockMap[p.id] : 0}"/>
                    <article class="rounded-2xl bg-surface-container-lowest p-4 shadow-sm hover:shadow-xl border border-surface-container-high transition-all flex flex-col justify-between">
                        <div>
                            <div class="flex items-center justify-between gap-2 mb-3">
                                <span class="px-2.5 py-0.5 rounded-md bg-surface-container text-[11px] font-mono font-semibold text-primary">
                                    <c:out value="${p.brand.name}"/>
                                </span>
                                <c:choose>
                                    <c:when test="${stock == 0}">
                                        <span class="px-2 py-0.5 rounded-full bg-error-container text-on-error-container text-[10px] font-semibold">
                                            Tạm hết hàng
                                        </span>
                                    </c:when>
                                    <c:when test="${stock <= 5}">
                                        <span class="px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 text-[10px] font-semibold">
                                            Chỉ còn <c:out value="${stock}"/> sản phẩm
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="px-2 py-0.5 rounded-full bg-tertiary-fixed/40 text-tertiary text-[10px] font-semibold">
                                            Sẵn hàng (<c:out value="${stock}"/>)
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <a href="${pageContext.request.contextPath}/products/${p.slug}" class="block text-decoration-none group">
                                <div class="w-full h-44 rounded-xl bg-surface-container-low overflow-hidden mb-3 flex items-center justify-center">
                                    <c:choose>
                                        <c:when test="${not empty p.thumbnailUrl}">
                                            <img src="<c:out value='${p.thumbnailUrl}'/>" alt="<c:out value='${p.name}'/>"
                                                 loading="lazy"
                                                 class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"/>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="material-symbols-outlined text-4xl text-outline">devices</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <h2 class="text-sm font-headline font-bold text-on-surface group-hover:text-primary-container transition-colors line-clamp-2 mb-1">
                                    <c:out value="${p.name}"/>
                                </h2>
                            </a>

                            <p class="text-xs text-on-surface-variant line-clamp-2 mb-3">
                                <c:out value="${p.shortDescription}"/>
                            </p>
                        </div>

                        <div class="pt-3 border-t border-surface-container space-y-3">
                            <div>
                                <c:if test="${not empty defVar}">
                                    <div class="font-mono text-base font-bold text-primary-container">
                                        <fmt:formatNumber value="${defVar.price}" type="number" groupingUsed="true"/>₫
                                    </div>
                                    <c:if test="${not empty defVar.originalPrice and defVar.originalPrice > defVar.price}">
                                        <div class="font-mono text-[11px] text-outline line-through">
                                            <fmt:formatNumber value="${defVar.originalPrice}" type="number" groupingUsed="true"/>₫
                                        </div>
                                    </c:if>
                                </c:if>
                            </div>

                            <div class="flex items-center gap-2">
                                <a href="${pageContext.request.contextPath}/products/${p.slug}"
                                   class="flex-1 py-2 px-3 rounded-xl bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold text-center text-decoration-none">
                                    Xem chi tiết
                                </a>
                                <form action="${pageContext.request.contextPath}/compare/add" method="post" class="inline">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <input type="hidden" name="productId" value="${p.id}"/>
                                    <button type="submit" title="Thêm vào so sánh"
                                            class="h-9 w-9 rounded-xl bg-surface-container hover:bg-surface-container-high text-on-surface flex items-center justify-center border-0">
                                        <span class="material-symbols-outlined text-[18px]">compare_arrows</span>
                                    </button>
                                </form>
                                <form action="${pageContext.request.contextPath}/api/wishlist/toggle" method="post" class="inline">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <input type="hidden" name="productId" value="${p.id}"/>
                                    <button type="submit" title="Yêu thích"
                                            class="h-9 w-9 rounded-xl bg-surface-container hover:bg-error-container hover:text-on-error-container text-on-surface flex items-center justify-center border-0">
                                        <span class="material-symbols-outlined text-[18px]">favorite</span>
                                    </button>
                                </form>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>

            <!-- Pagination -->
            <c:if test="${productPage.totalPages > 1}">
                <nav class="flex items-center justify-center gap-2 pt-4" aria-label="Phân trang sản phẩm">
                    <c:forEach begin="0" end="${productPage.totalPages - 1}" var="pIdx">
                        <a href="${pageContext.request.contextPath}/products?page=${pIdx}&amp;q=<c:out value='${searchQuery}'/>&amp;category=<c:out value='${selectedCategory}'/>&amp;brand=<c:out value='${selectedBrand}'/>"
                           class="w-9 h-9 rounded-xl text-xs font-mono font-bold flex items-center justify-center text-decoration-none ${productPage.number == pIdx ? 'bg-primary-container text-on-primary' : 'bg-surface-container-lowest text-on-surface border border-surface-container-high'}">
                            <c:out value="${pIdx + 1}"/>
                        </a>
                    </c:forEach>
                </nav>
            </c:if>
        </c:otherwise>
    </c:choose>

    <!-- Recently Viewed Products -->
    <c:if test="${not empty recentlyViewedProducts}">
        <section class="pt-6 border-t border-surface-container space-y-4">
            <h2 class="text-lg font-headline font-bold text-on-surface mb-0">Sản phẩm bạn vừa xem</h2>
            <div class="grid grid-cols-2 sm:grid-cols-4 gap-4">
                <c:forEach var="rv" items="${recentlyViewedProducts}">
                    <a href="${pageContext.request.contextPath}/products/${rv.slug}"
                       class="p-3 rounded-xl bg-surface-container-lowest border border-surface-container-high hover:shadow-md transition-all text-decoration-none flex flex-col justify-between">
                        <div class="text-xs font-headline font-bold text-on-surface line-clamp-2 mb-1"><c:out value="${rv.name}"/></div>
                        <c:if test="${not empty rv.defaultVariant}">
                            <div class="font-mono text-xs font-bold text-primary-container">
                                <fmt:formatNumber value="${rv.defaultVariant.price}" type="number" groupingUsed="true"/>₫
                            </div>
                        </c:if>
                    </a>
                </c:forEach>
            </div>
        </section>
    </c:if>
</div>
<script src="${pageContext.request.contextPath}/assets/js/search-autocomplete.js"></script>
</body>
</html>
