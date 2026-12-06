<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Danh sách &amp; Tìm kiếm Sản phẩm - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Stitch 07 Product Listing Layout wired to Real DB Filter & Actions -->
<div class="w-full max-w-7xl mx-auto px-4 sm:px-6 py-6 sm:py-8">
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        <!-- Left Filter Sidebar (Stitch 07) -->
        <aside class="lg:col-span-3 bg-surface-container-lowest border border-outline-variant rounded-2xl p-5 space-y-5">
            <form action="${ctx}/products" method="get" class="space-y-5 m-0">
                <c:if test="${not empty query}">
                    <input type="hidden" name="q" value="<c:out value='${query}'/>"/>
                </c:if>
                <div class="flex items-center justify-between gap-2 pb-4 border-b border-outline-variant/60">
                    <label for="inStockCheck" class="text-xs font-semibold text-on-surface cursor-pointer leading-snug">
                        Chỉ hiện còn hàng
                        <c:if test="${not empty currentStore}"> tại <c:out value="${currentStore.code}"/></c:if>
                    </label>
                    <input id="inStockCheck" type="checkbox" name="inStock" value="true" ${inStockOnly ? 'checked' : ''}
                           onchange="this.form.submit()" class="w-4 h-4 accent-[#14B8A6] cursor-pointer">
                </div>

                <!-- Danh mục -->
                <div class="space-y-2 pb-4 border-b border-outline-variant/60">
                    <h2 class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Danh mục</h2>
                    <label class="flex items-center gap-2 text-xs text-on-surface cursor-pointer">
                        <input type="radio" name="category" value="" ${empty selectedCategory ? 'checked' : ''} onchange="this.form.submit()" class="accent-[#2563EB]">
                        <span>Tất cả danh mục</span>
                    </label>
                    <c:forEach var="cat" items="${categories}">
                        <label class="flex items-center gap-2 text-xs text-on-surface cursor-pointer">
                            <input type="radio" name="category" value="${cat.slug}" ${selectedCategory == cat.slug ? 'checked' : ''} onchange="this.form.submit()" class="accent-[#2563EB]">
                            <span><c:out value="${cat.name}"/></span>
                        </label>
                    </c:forEach>
                </div>

                <!-- Thương hiệu -->
                <div class="space-y-2 pb-4 border-b border-outline-variant/60">
                    <h2 class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Thương hiệu</h2>
                    <select name="brand" onchange="this.form.submit()"
                            class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                        <option value="">Tất cả thương hiệu</option>
                        <c:forEach var="b" items="${brands}">
                            <option value="${b.slug}" ${selectedBrand == b.slug ? 'selected' : ''}><c:out value="${b.name}"/></option>
                        </c:forEach>
                    </select>
                </div>

                <!-- Mức giá -->
                <div class="space-y-2 pb-4 border-b border-outline-variant/60">
                    <h2 class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Mức giá</h2>
                    <div class="space-y-1.5 text-xs">
                        <label class="flex items-center gap-2 px-2.5 py-1.5 rounded-lg cursor-pointer ${empty selectedPriceRange ? 'bg-primary-fixed text-primary font-semibold' : 'text-on-surface'}">
                            <input type="radio" name="priceRange" value="" ${empty selectedPriceRange ? 'checked' : ''} onchange="this.form.submit()" class="accent-[#2563EB]">
                            <span>Tất cả mức giá</span>
                        </label>
                        <label class="flex items-center gap-2 px-2.5 py-1.5 rounded-lg cursor-pointer ${selectedPriceRange == 'under15' ? 'bg-primary-fixed text-primary font-semibold' : 'text-on-surface'}">
                            <input type="radio" name="priceRange" value="under15" ${selectedPriceRange == 'under15' ? 'checked' : ''} onchange="this.form.submit()" class="accent-[#2563EB]">
                            <span>Dưới 15 triệu</span>
                        </label>
                        <label class="flex items-center gap-2 px-2.5 py-1.5 rounded-lg cursor-pointer ${selectedPriceRange == '15to30' ? 'bg-primary-fixed text-primary font-semibold' : 'text-on-surface'}">
                            <input type="radio" name="priceRange" value="15to30" ${selectedPriceRange == '15to30' ? 'checked' : ''} onchange="this.form.submit()" class="accent-[#2563EB]">
                            <span>15 – 30 triệu</span>
                        </label>
                        <label class="flex items-center gap-2 px-2.5 py-1.5 rounded-lg cursor-pointer ${selectedPriceRange == 'over30' ? 'bg-primary-fixed text-primary font-semibold' : 'text-on-surface'}">
                            <input type="radio" name="priceRange" value="over30" ${selectedPriceRange == 'over30' ? 'checked' : ''} onchange="this.form.submit()" class="accent-[#2563EB]">
                            <span>Trên 30 triệu</span>
                        </label>
                    </div>
                </div>

                <a href="${ctx}/products" class="block text-xs font-semibold text-on-surface-variant hover:text-primary text-decoration-none">Xóa bộ lọc</a>
            </form>
        </aside>

        <!-- Right Product Catalog Grid (Stitch 07) -->
        <div class="lg:col-span-9 space-y-5">
            <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div>
                    <h1 class="text-lg sm:text-xl font-headline font-bold text-on-surface mb-0.5">
                        Hiển thị <span class="font-mono text-primary"><c:out value="${fn:length(products)}"/></span> sản phẩm
                        <c:if test="${not empty currentStore}"> tại <c:out value="${currentStore.code}"/></c:if>
                    </h1>
                    <c:if test="${not empty query}">
                        <p class="text-xs text-on-surface-variant mb-0">Kết quả tìm kiếm cho từ khóa “<c:out value="${query}"/>”</p>
                    </c:if>
                </div>

                <form action="${ctx}/products" method="get" class="flex items-center gap-2 m-0">
                    <c:if test="${not empty query}"><input type="hidden" name="q" value="<c:out value='${query}'/>"/></c:if>
                    <c:if test="${not empty selectedCategory}"><input type="hidden" name="category" value="<c:out value='${selectedCategory}'/>"/></c:if>
                    <c:if test="${not empty selectedBrand}"><input type="hidden" name="brand" value="<c:out value='${selectedBrand}'/>"/></c:if>
                    <c:if test="${not empty selectedPriceRange}"><input type="hidden" name="priceRange" value="<c:out value='${selectedPriceRange}'/>"/></c:if>
                    <c:if test="${inStockOnly}"><input type="hidden" name="inStock" value="true"/></c:if>
                    <select name="sort" onchange="this.form.submit()" aria-label="Sắp xếp sản phẩm"
                            class="h-9 px-3 rounded-xl border border-outline-variant bg-surface-container-lowest text-xs font-medium text-on-surface">
                        <option value="" ${empty selectedSort ? 'selected' : ''}>Sắp xếp: Phổ biến nhất</option>
                        <option value="price_asc" ${selectedSort == 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                        <option value="price_desc" ${selectedSort == 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                    </select>
                </form>
            </div>

            <c:choose>
                <c:when test="${empty products}">
                    <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-10 text-center space-y-3">
                        <span class="material-symbols-outlined text-4xl text-outline">search_off</span>
                        <p class="text-sm font-semibold text-on-surface mb-0">Không có sản phẩm nào khớp bộ lọc hiện tại.</p>
                        <a href="${ctx}/products" class="inline-flex px-4 py-2 rounded-xl bg-primary text-white text-xs font-semibold text-decoration-none">Xem toàn bộ danh mục</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-5">
                        <c:forEach var="p" items="${products}">
                            <c:set var="stCount" value="${not empty stockByProduct[p.id] ? stockByProduct[p.id] : 0}"/>
                            <article class="bg-surface-container-lowest border border-outline-variant hover:border-primary rounded-2xl p-4 flex flex-col justify-between gap-4 transition-all">
                                <div class="space-y-3">
                                    <a href="${ctx}/products/${p.slug}" class="block rounded-xl bg-surface-container-low p-3 text-decoration-none group">
                                        <img src="<c:out value='${p.imageUrl}'/>" alt="<c:out value='${p.name}'/>" loading="lazy"
                                             class="w-full h-40 object-cover rounded-lg bg-white group-hover:scale-[1.03] transition-transform duration-300"/>
                                    </a>
                                    <div>
                                        <div class="flex items-center justify-between text-[11px] text-on-surface-variant mb-1">
                                            <span><c:out value="${p.brand.name}"/> · <c:out value="${p.category.name}"/></span>
                                            <span class="font-mono"><c:out value="${p.sku}"/></span>
                                        </div>
                                        <a href="${ctx}/products/${p.slug}" class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none leading-snug mb-1">
                                            <c:out value="${p.name}"/>
                                        </a>
                                        <p class="text-[11px] text-on-surface-variant truncate mb-0"><c:out value="${p.specCpu}"/></p>
                                    </div>
                                </div>

                                <div class="space-y-3 pt-2 border-t border-outline-variant/40">
                                    <div class="flex items-baseline justify-between gap-2">
                                        <span class="font-mono text-base font-bold text-primary"><c:out value="${p.priceFormatted}"/></span>
                                        <span class="font-mono text-[11px] text-on-surface-variant line-through"><c:out value="${p.originalPriceFormatted}"/></span>
                                    </div>
                                    <div class="flex items-center justify-between gap-2">
                                        <span class="inline-flex items-center px-2.5 py-1 rounded-full ${stCount > 0 ? 'tc-mint-pill' : 'bg-error-container text-on-error-container'} text-[11px] font-semibold">
                                            <c:choose>
                                                <c:when test="${stCount > 0}">Còn ${stCount} máy <c:if test="${not empty currentStore}">· <c:out value="${currentStore.code}"/></c:if></c:when>
                                                <c:otherwise>Tạm hết tại CN</c:otherwise>
                                            </c:choose>
                                        </span>
                                        <div class="flex items-center gap-1">
                                            <form action="${ctx}/compare/toggle" method="post" class="m-0">
                                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                                <input type="hidden" name="productId" value="${p.id}"/>
                                                <button type="submit" title="So sánh" aria-label="Thêm vào so sánh"
                                                        class="w-8 h-8 rounded-lg hover:bg-surface-container-low text-on-surface-variant hover:text-primary inline-flex items-center justify-center border-0 bg-transparent">
                                                    <span class="material-symbols-outlined text-[18px]">compare_arrows</span>
                                                </button>
                                            </form>
                                            <form action="${ctx}/wishlist/toggle" method="post" class="m-0">
                                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                                <input type="hidden" name="productId" value="${p.id}"/>
                                                <button type="submit" title="Yêu thích" aria-label="Lưu yêu thích"
                                                        class="w-8 h-8 rounded-lg hover:bg-surface-container-low text-on-surface-variant hover:text-error inline-flex items-center justify-center border-0 bg-transparent">
                                                    <span class="material-symbols-outlined text-[18px]">favorite</span>
                                                </button>
                                            </form>
                                            <form action="${ctx}/cart/add" method="post" class="m-0">
                                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                                <input type="hidden" name="productId" value="${p.id}"/>
                                                <button type="submit" title="Thêm vào giỏ hàng" aria-label="Thêm vào giỏ hàng"
                                                        class="w-8 h-8 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white inline-flex items-center justify-center border-0 transition-colors">
                                                    <span class="material-symbols-outlined text-[18px]">add_shopping_cart</span>
                                                </button>
                                            </form>
                                        </div>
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
</body>
</html>
