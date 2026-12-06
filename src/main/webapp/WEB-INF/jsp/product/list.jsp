<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Danh mục Sản phẩm - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<section class="w-full py-6 sm:py-8 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-6">
        <!-- Header & Active Branch Notice -->
        <div class="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
            <div>
                <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
                    Danh mục thiết bị công nghệ
                </h1>
                <p class="text-xs text-on-surface-variant mb-0">
                    Hiển thị <span class="font-mono font-semibold text-on-surface"><c:out value="${fn:length(products)}"/></span> sản phẩm chính hãng
                    <c:if test="${not empty query}"> cho từ khóa “<c:out value="${query}"/>”</c:if>
                    <c:if test="${not empty currentStore}"> · Tồn kho ưu tiên tại <strong><c:out value="${currentStore.code}"/></strong></c:if>.
                </p>
            </div>
            <div class="flex items-center gap-2 flex-wrap">
                <a href="${ctx}/compare"
                   class="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-surface-container-lowest hover:bg-surface-container-low border border-surface-container-high text-xs font-medium text-on-surface text-decoration-none transition-colors">
                    <span class="material-symbols-outlined text-[17px] text-primary">compare_arrows</span>
                    <span>So sánh cấu hình</span>
                </a>
                <a href="${ctx}/stores"
                   class="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl tc-mint-pill text-xs font-semibold text-decoration-none">
                    <span class="material-symbols-outlined text-[17px]">storefront</span>
                    <span>Đổi chi nhánh</span>
                </a>
            </div>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
            <!-- Left Filter Panel -->
            <aside class="lg:col-span-3 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-4 sm:p-5 space-y-5">
                <form action="${ctx}/products" method="get" class="space-y-4">
                    <div>
                        <label for="catalog-q" class="block text-xs font-semibold text-on-surface mb-1.5">Từ khóa / SKU</label>
                        <input id="catalog-q" name="q" type="text" value="<c:out value='${query}'/>"
                               placeholder="VD: MacBook, iPhone, 4070..."
                               class="w-full h-10 px-3 rounded-xl border border-surface-container-high bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                    </div>

                    <div>
                        <label for="catalog-cat" class="block text-xs font-semibold text-on-surface mb-1.5">Danh mục</label>
                        <select id="catalog-cat" name="category"
                                class="w-full h-10 px-3 rounded-xl border border-surface-container-high bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                            <option value="">Tất cả danh mục</option>
                            <c:forEach var="cat" items="${categories}">
                                <option value="<c:out value='${cat}'/>" ${selectedCategory == cat ? 'selected' : ''}><c:out value="${cat}"/></option>
                            </c:forEach>
                        </select>
                    </div>

                    <div>
                        <label for="catalog-brand" class="block text-xs font-semibold text-on-surface mb-1.5">Thương hiệu</label>
                        <select id="catalog-brand" name="brand"
                                class="w-full h-10 px-3 rounded-xl border border-surface-container-high bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                            <option value="">Tất cả thương hiệu</option>
                            <c:forEach var="b" items="${brands}">
                                <option value="<c:out value='${b}'/>" ${selectedBrand == b ? 'selected' : ''}><c:out value="${b}"/></option>
                            </c:forEach>
                        </select>
                    </div>

                    <label class="flex items-center gap-2 text-xs text-on-surface cursor-pointer select-none">
                        <input type="checkbox" name="inStock" value="true" ${inStockOnly ? 'checked' : ''}
                               class="w-4 h-4 rounded border-surface-container-high accent-[#3B82F6]">
                        <span>Chỉ hiện sản phẩm còn hàng</span>
                    </label>

                    <div class="flex items-center gap-2 pt-1">
                        <button type="submit"
                                class="flex-1 h-9 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold border-0 transition-colors">
                            Áp dụng lọc
                        </button>
                        <a href="${ctx}/products"
                           class="h-9 px-3 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface text-xs font-medium inline-flex items-center justify-center text-decoration-none transition-colors">
                            Xóa
                        </a>
                    </div>
                </form>
            </aside>

            <!-- Product Grid -->
            <div class="lg:col-span-9 space-y-4">
                <!-- Quick Category Pills (Lucian #039) -->
                <div class="flex flex-wrap items-center justify-between gap-3">
                    <div class="ux u039" data-filter-target=".catalog-card" data-filter-attr="category" data-count-target="#catalog-visible-count">
                        <div class="u039-tabs" role="tablist" aria-label="Lọc nhanh danh mục">
                            <span class="u039-pill" aria-hidden="true"></span>
                            <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả</button>
                            <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="LAPTOP">Laptop</button>
                            <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="ĐIỆN THOẠI">Điện thoại</button>
                            <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="MÀN HÌNH">Màn hình</button>
                            <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="LINH KIỆN PC">Linh kiện</button>
                        </div>
                    </div>
                    <span class="text-xs text-on-surface-variant">
                        Đang hiển thị <strong id="catalog-visible-count" class="font-mono text-on-surface"><c:out value="${fn:length(products)}"/></strong> SKU
                    </span>
                </div>

                <c:choose>
                    <c:when test="${empty products}">
                        <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-10 text-center space-y-3">
                            <span class="material-symbols-outlined text-4xl text-outline">search_off</span>
                            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Không tìm thấy sản phẩm phù hợp</h2>
                            <p class="text-xs text-on-surface-variant mb-0">Thử đổi từ khóa hoặc xóa bộ lọc để xem toàn bộ danh mục.</p>
                            <a href="${ctx}/products"
                               class="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-primary-container text-white text-xs font-semibold text-decoration-none">
                                Xem tất cả sản phẩm
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-4">
                            <c:forEach var="p" items="${products}">
                                <article class="catalog-card rounded-2xl bg-surface-container-lowest border border-surface-container-high hover:border-primary transition-all p-4 flex flex-col justify-between gap-4"
                                         data-category="${fn:toUpperCase(p.category())}">
                                    <div class="space-y-3">
                                        <!-- Stitch Studio Product Photo -->
                                        <a href="${ctx}/products/${p.slug()}"
                                           class="block rounded-xl bg-surface-container-low p-3 text-decoration-none relative group">
                                            <div class="flex items-center justify-between gap-2 mb-2.5">
                                                <span class="px-2 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold whitespace-nowrap shrink-0">
                                                    <c:out value="${p.badgeText()}"/>
                                                </span>
                                                <span class="font-mono text-[10px] text-on-surface-variant truncate"><c:out value="${p.sku()}"/></span>
                                            </div>
                                            <div class="h-36 rounded-lg overflow-hidden bg-white flex items-center justify-center">
                                                <img src="<c:out value='${p.imageUrl()}'/>" alt="<c:out value='${p.name()}'/>"
                                                     class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy">
                                            </div>
                                        </a>

                                        <div>
                                            <div class="flex items-center justify-between gap-2 text-[11px] text-on-surface-variant mb-1">
                                                <span><c:out value="${p.brand()}"/> · <c:out value="${p.category()}"/></span>
                                                <span class="inline-flex items-center gap-0.5 font-mono font-semibold text-on-surface">
                                                    <span class="material-symbols-outlined text-[14px] text-amber-500">star</span>
                                                    <c:out value="${p.rating()}"/>
                                                </span>
                                            </div>
                                            <a href="${ctx}/products/${p.slug()}"
                                               class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none leading-snug mb-1.5">
                                                <c:out value="${p.name()}"/>
                                            </a>
                                            <p class="text-[11px] text-on-surface-variant mb-0 truncate">
                                                <c:out value="${p.spec1()}"/> · <c:out value="${p.spec2()}"/>
                                            </p>
                                        </div>
                                    </div>

                                    <div class="space-y-3 pt-2 border-t border-surface-container">
                                        <div class="flex items-baseline justify-between gap-2">
                                            <span class="font-mono text-base font-bold text-primary"><c:out value="${p.priceText()}"/></span>
                                            <span class="font-mono text-[11px] text-on-surface-variant line-through"><c:out value="${p.originalPriceText()}"/></span>
                                        </div>

                                        <div class="flex items-center justify-between text-[11px] text-on-surface-variant font-mono">
                                            <span>HN: <strong class="text-on-surface">${p.stockHn()}</strong></span>
                                            <span>HCM: <strong class="text-on-surface">${p.stockHcm()}</strong></span>
                                            <span>DN: <strong class="text-on-surface">${p.stockDn()}</strong></span>
                                        </div>

                                        <div class="flex items-center gap-2">
                                            <a href="${ctx}/products/${p.slug()}"
                                               class="flex-1 h-9 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold inline-flex items-center justify-center text-decoration-none transition-colors">
                                                Xem chi tiết
                                            </a>
                                            <a href="${ctx}/cart"
                                               aria-label="Thêm ${p.name()} vào giỏ hàng"
                                               title="Thêm vào giỏ"
                                               class="w-9 h-9 rounded-xl bg-surface-container-low hover:bg-primary-fixed text-primary inline-flex items-center justify-center text-decoration-none transition-colors">
                                                <span class="material-symbols-outlined text-[18px]">add_shopping_cart</span>
                                            </a>
                                        </div>
                                    </div>
                                </article>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</section>
</body>
</html>
