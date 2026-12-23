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
        <aside class="lg:col-span-3 bg-surface-container-lowest border border-outline-variant rounded-2xl p-4 sm:p-5 space-y-4">
            <button type="button" id="mobile-filter-toggle" aria-expanded="false" aria-controls="catalog-filter-body"
                    onclick="var b=document.getElementById('catalog-filter-body');var open=b.classList.toggle('hidden');this.setAttribute('aria-expanded',String(!open));"
                    class="lg:hidden w-full flex items-center justify-between gap-2 text-xs font-headline font-bold text-on-surface bg-transparent border-0 p-0">
                <span class="inline-flex items-center gap-2"><span class="material-symbols-outlined text-[18px] text-primary">tune</span><span>Bộ lọc sản phẩm</span></span>
                <span class="material-symbols-outlined text-[18px] text-on-surface-variant">expand_more</span>
            </button>
            <div id="catalog-filter-body" class="hidden lg:block">
            <form action="${ctx}/products" method="get" class="space-y-5 m-0">
                <c:if test="${not empty query}">
                    <input type="hidden" name="q" value="<c:out value='${query}'/>"/>
                </c:if>
                <!-- Lucian UX/UI Prompt #433 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#433 -->
                <div class="ux u433 pb-4 border-b border-outline-variant/60">
                    <label for="inStockCheck" class="u433-row u433-sw-row">
                        <span class="text-xs font-semibold leading-snug">
                            Chỉ hiện còn hàng
                            <c:if test="${not empty currentStore}"> tại <c:out value="${currentStore.code}"/></c:if>
                        </span>
                        <input id="inStockCheck" class="u433-in" type="checkbox" role="switch" name="inStock" value="true" ${inStockOnly ? 'checked' : ''}
                               onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                        <span class="u433-sw" aria-hidden="true"></span>
                    </label>
                </div>

                <!-- Danh mục (Lucian #433 radio) -->
                <div class="ux u433 space-y-2 pb-4 border-b border-outline-variant/60">
                    <p class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Danh mục</p>
                    <div class="u433-rg" role="radiogroup" aria-label="Lọc danh mục">
                        <label class="u433-row">
                            <input class="u433-in" type="radio" name="category" value="" ${empty selectedCategory ? 'checked' : ''} onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                            <span class="u433-rd" aria-hidden="true"></span>
                            <span>Tất cả danh mục</span>
                        </label>
                        <c:forEach var="cat" items="${categories}">
                            <label class="u433-row">
                                <input class="u433-in" type="radio" name="category" value="${cat.slug}" ${selectedCategory == cat.slug ? 'checked' : ''} onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                                <span class="u433-rd" aria-hidden="true"></span>
                                <span><c:out value="${cat.name}"/></span>
                            </label>
                        </c:forEach>
                    </div>
                </div>

                <!-- Thương hiệu -->
                <div class="space-y-2 pb-4 border-b border-outline-variant/60">
                    <label for="filter-brand" class="block text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Thương hiệu</label>
                    <select id="filter-brand" name="brand" onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()"
                            class="w-full h-9 px-3 py-0 leading-normal rounded-xl border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                        <option value="">Tất cả thương hiệu</option>
                        <c:forEach var="b" items="${brands}">
                            <option value="${b.slug}" ${selectedBrand == b.slug ? 'selected' : ''}><c:out value="${b.name}"/></option>
                        </c:forEach>
                    </select>
                </div>

                <!-- Mức giá (Lucian #433 radio) -->
                <div class="ux u433 space-y-2 pb-4 border-b border-outline-variant/60">
                    <p class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Mức giá</p>
                    <div class="u433-rg" role="radiogroup" aria-label="Lọc mức giá">
                        <label class="u433-row px-2 py-1 rounded-lg ${empty selectedPriceRange ? 'bg-primary-fixed text-primary font-semibold' : ''}">
                            <input class="u433-in" type="radio" name="priceRange" value="" ${empty selectedPriceRange ? 'checked' : ''} onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                            <span class="u433-rd" aria-hidden="true"></span>
                            <span>Tất cả mức giá</span>
                        </label>
                        <label class="u433-row px-2 py-1 rounded-lg ${selectedPriceRange == 'under15' ? 'bg-primary-fixed text-primary font-semibold' : ''}">
                            <input class="u433-in" type="radio" name="priceRange" value="under15" ${selectedPriceRange == 'under15' ? 'checked' : ''} onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                            <span class="u433-rd" aria-hidden="true"></span>
                            <span>Dưới 15 triệu</span>
                        </label>
                        <label class="u433-row px-2 py-1 rounded-lg ${selectedPriceRange == '15to30' ? 'bg-primary-fixed text-primary font-semibold' : ''}">
                            <input class="u433-in" type="radio" name="priceRange" value="15to30" ${selectedPriceRange == '15to30' ? 'checked' : ''} onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                            <span class="u433-rd" aria-hidden="true"></span>
                            <span>15 – 30 triệu</span>
                        </label>
                        <label class="u433-row px-2 py-1 rounded-lg ${selectedPriceRange == 'over30' ? 'bg-primary-fixed text-primary font-semibold' : ''}">
                            <input class="u433-in" type="radio" name="priceRange" value="over30" ${selectedPriceRange == 'over30' ? 'checked' : ''} onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                            <span class="u433-rd" aria-hidden="true"></span>
                            <span>Trên 30 triệu</span>
                        </label>
                    </div>
                </div>

                <a href="${ctx}/products" class="block text-xs font-semibold text-on-surface-variant hover:text-primary text-decoration-none">Xóa bộ lọc</a>
            </form>
            </div>
        </aside>

        <!-- Right Product Catalog Grid (Stitch 07) -->
        <div class="lg:col-span-9 space-y-5">
            <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div>
                    <h1 class="text-lg sm:text-xl font-headline font-bold text-on-surface mb-0.5">
                        Hiển thị <span class="font-mono text-primary"><c:out value="${not empty totalProducts ? totalProducts : fn:length(products)}"/></span> sản phẩm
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
                    <select name="sort" onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()" aria-label="Sắp xếp sản phẩm"
                            class="h-9 min-w-[190px] px-3 py-0 leading-normal rounded-xl border border-outline-variant bg-surface-container-lowest text-xs font-medium text-on-surface">
                        <option value="" ${empty selectedSort ? 'selected' : ''}>Sắp xếp: Phổ biến nhất</option>
                        <option value="price_asc" ${selectedSort == 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                        <option value="price_desc" ${selectedSort == 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                    </select>
                </form>
            </div>

            <c:choose>
                <c:when test="${empty products}">
                    <!-- Lucian UX/UI Prompt #092 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#092 -->
                    <div class="ux u092">
                        <div class="u092-art" aria-hidden="true">
                            <svg viewBox="0 0 150 92">
                                <path class="u092-shelf" d="M8 30h134M8 56h134M8 82h134"/>
                                <g class="u092-lens"><circle cx="34" cy="38" r="20"/><path class="gl" d="M24 30a12 12 0 0 1 8-5"/><path d="M48 52l14 14"/></g>
                            </svg>
                        </div>
                        <p class="u092-nt">Không tìm thấy sản phẩm khớp bộ lọc hiện tại</p>
                        <p class="u092-ns">Thử nới lỏng một bộ lọc hoặc chọn nhanh từ khóa phổ biến bên dưới</p>
                        <div class="u092-sgs">
                            <c:if test="${not empty query}">
                                <a class="u092-sg" href="${ctx}/products?category=${selectedCategory}&amp;brand=${selectedBrand}&amp;priceRange=${selectedPriceRange}">
                                    <s><c:out value="${query}"/></s><span>Bỏ từ khóa</span>
                                    <svg viewBox="0 0 15 15" aria-hidden="true"><path d="M3 7.5h9M8.5 4l3.5 3.5L8.5 11"/></svg>
                                </a>
                            </c:if>
                            <c:if test="${not empty selectedPriceRange}">
                                <a class="u092-sg" href="${ctx}/products?q=${query}&amp;category=${selectedCategory}&amp;brand=${selectedBrand}">
                                    <s>Mức giá</s><span>Mở rộng mức giá</span>
                                    <svg viewBox="0 0 15 15" aria-hidden="true"><path d="M3 7.5h9M8.5 4l3.5 3.5L8.5 11"/></svg>
                                </a>
                            </c:if>
                            <a class="u092-sg" href="${ctx}/products?q=MacBook"><b>MacBook</b><svg viewBox="0 0 15 15" aria-hidden="true"><path d="M3 7.5h9M8.5 4l3.5 3.5L8.5 11"/></svg></a>
                            <a class="u092-sg" href="${ctx}/products?q=iPhone"><b>iPhone</b><svg viewBox="0 0 15 15" aria-hidden="true"><path d="M3 7.5h9M8.5 4l3.5 3.5L8.5 11"/></svg></a>
                            <a class="u092-sg" href="${ctx}/products"><b>Xem toàn bộ danh mục</b><svg viewBox="0 0 15 15" aria-hidden="true"><path d="M3 7.5h9M8.5 4l3.5 3.5L8.5 11"/></svg></a>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-5">
                        <c:forEach var="p" items="${products}">
                            <c:set var="stCount" value="${not empty stockByProduct[p.id] ? stockByProduct[p.id] : 0}"/>
                            <article class="bg-surface-container-lowest border border-outline-variant hover:border-primary rounded-2xl p-4 flex flex-col justify-between gap-4 transition-all">
                                <div class="space-y-3">
                                    <a href="${ctx}/products/${p.slug}" class="tc-card-media-wrap border border-outline-variant/40 text-decoration-none group">
                                        <c:if test="${p.discountPercent > 0}">
                                            <span class="tc-discount-badge">Giảm ${p.discountPercent}%</span>
                                        </c:if>
                                        <c:if test="${not empty p.badgeText}">
                                            <span class="tc-installment-badge"><c:out value="${p.badgeText}"/></span>
                                        </c:if>
                                        <img src="<c:out value='${p.imageUrl}'/>" alt="<c:out value='${p.name}'/>" width="360" height="160" loading="lazy"
                                             class="w-full h-40 object-contain rounded-lg bg-white group-hover:scale-[1.03] transition-transform duration-300"/>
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
                                    <div class="flex items-baseline flex-wrap gap-2">
                                        <span class="tc-price-sale text-base"><c:out value="${p.priceFormatted}"/></span>
                                        <c:if test="${p.discountPercent > 0}">
                                            <span class="font-mono text-xs text-on-surface-variant line-through"><c:out value="${p.originalPriceFormatted}"/></span>
                                        </c:if>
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
                                            <c:choose>
                                                <c:when test="${not empty multiVariantProductIds and multiVariantProductIds.contains(p.id)}">
                                                    <a href="${ctx}/products/${p.slug}" title="Chọn phiên bản" aria-label="Chọn phiên bản ${p.name}"
                                                       class="h-8 px-2.5 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white inline-flex items-center justify-center gap-1 text-[11px] font-semibold text-decoration-none transition-colors">
                                                        <span>Chọn bản</span>
                                                    </a>
                                                </c:when>
                                                <c:otherwise>
                                                    <form action="${ctx}/cart/add" method="post" class="m-0">
                                                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                                        <input type="hidden" name="productId" value="${p.id}"/>
                                                        <button type="submit" title="Thêm vào giỏ hàng" aria-label="Thêm vào giỏ hàng"
                                                                class="w-8 h-8 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white inline-flex items-center justify-center border-0 transition-colors">
                                                            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">add_shopping_cart</span>
                                                        </button>
                                                    </form>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                    <c:if test="${not empty totalPages and totalPages > 1}">
                        <nav aria-label="Phân trang sản phẩm" class="flex items-center justify-center gap-1.5 pt-2">
                            <c:url var="prevUrl" value="/products">
                                <c:if test="${not empty query}"><c:param name="q" value="${query}"/></c:if>
                                <c:if test="${not empty selectedCategory}"><c:param name="category" value="${selectedCategory}"/></c:if>
                                <c:if test="${not empty selectedBrand}"><c:param name="brand" value="${selectedBrand}"/></c:if>
                                <c:if test="${not empty selectedPriceRange}"><c:param name="priceRange" value="${selectedPriceRange}"/></c:if>
                                <c:if test="${inStockOnly}"><c:param name="inStock" value="true"/></c:if>
                                <c:if test="${not empty selectedSort}"><c:param name="sort" value="${selectedSort}"/></c:if>
                                <c:param name="page" value="${currentPage - 1}"/>
                            </c:url>
                            <c:if test="${currentPage > 1}">
                                <a href="${prevUrl}" class="min-h-[36px] px-3 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-primary text-xs font-semibold text-on-surface inline-flex items-center text-decoration-none">Trước</a>
                            </c:if>
                            <c:forEach begin="1" end="${totalPages}" var="pg">
                                <c:url var="pageUrl" value="/products">
                                    <c:if test="${not empty query}"><c:param name="q" value="${query}"/></c:if>
                                    <c:if test="${not empty selectedCategory}"><c:param name="category" value="${selectedCategory}"/></c:if>
                                    <c:if test="${not empty selectedBrand}"><c:param name="brand" value="${selectedBrand}"/></c:if>
                                    <c:if test="${not empty selectedPriceRange}"><c:param name="priceRange" value="${selectedPriceRange}"/></c:if>
                                    <c:if test="${inStockOnly}"><c:param name="inStock" value="true"/></c:if>
                                    <c:if test="${not empty selectedSort}"><c:param name="sort" value="${selectedSort}"/></c:if>
                                    <c:param name="page" value="${pg}"/>
                                </c:url>
                                <a href="${pageUrl}" aria-current="${pg == currentPage ? 'page' : 'false'}"
                                   class="min-w-[36px] min-h-[36px] px-2.5 rounded-xl text-xs font-mono font-semibold inline-flex items-center justify-center text-decoration-none ${pg == currentPage ? 'bg-primary text-white' : 'border border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary'}">${pg}</a>
                            </c:forEach>
                            <c:url var="nextUrl" value="/products">
                                <c:if test="${not empty query}"><c:param name="q" value="${query}"/></c:if>
                                <c:if test="${not empty selectedCategory}"><c:param name="category" value="${selectedCategory}"/></c:if>
                                <c:if test="${not empty selectedBrand}"><c:param name="brand" value="${selectedBrand}"/></c:if>
                                <c:if test="${not empty selectedPriceRange}"><c:param name="priceRange" value="${selectedPriceRange}"/></c:if>
                                <c:if test="${inStockOnly}"><c:param name="inStock" value="true"/></c:if>
                                <c:if test="${not empty selectedSort}"><c:param name="sort" value="${selectedSort}"/></c:if>
                                <c:param name="page" value="${currentPage + 1}"/>
                            </c:url>
                            <c:if test="${currentPage < totalPages}">
                                <a href="${nextUrl}" class="min-h-[36px] px-3 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-primary text-xs font-semibold text-on-surface inline-flex items-center text-decoration-none">Sau</a>
                            </c:if>
                        </nav>
                    </c:if>
                </c:otherwise>
            </c:choose>

            <c:if test="${not empty recentlyViewedProducts}">
                <section class="pt-4 border-t border-outline-variant/50 space-y-3">
                    <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Sản phẩm bạn vừa xem</h2>
                    <div class="grid grid-cols-2 sm:grid-cols-3 xl:grid-cols-6 gap-3">
                        <c:forEach var="rv" items="${recentlyViewedProducts}">
                            <a href="${ctx}/products/${rv.slug}" class="rounded-xl bg-surface-container-lowest border border-outline-variant hover:border-primary p-2.5 text-decoration-none space-y-2 transition-colors flex flex-col">
                                <div class="tc-card-media-wrap tc-square-media border border-outline-variant/40">
                                    <c:if test="${rv.discountPercent > 0}">
                                        <span class="tc-discount-badge">Giảm ${rv.discountPercent}%</span>
                                    </c:if>
                                    <c:if test="${not empty rv.badgeText}">
                                        <span class="tc-installment-badge"><c:out value="${rv.badgeText}"/></span>
                                    </c:if>
                                    <img src="<c:out value='${rv.imageUrl}'/>" alt="<c:out value='${rv.name}'/>" width="220" height="220" loading="lazy"/>
                                </div>
                                <div class="text-[11px] font-semibold text-on-surface line-clamp-2 leading-snug"><c:out value="${rv.name}"/></div>
                                <div class="flex items-baseline flex-wrap gap-1.5 mt-auto">
                                    <span class="tc-price-sale text-xs"><c:out value="${rv.priceFormatted}"/></span>
                                    <c:if test="${rv.discountPercent > 0}">
                                        <span class="font-mono text-[10px] text-on-surface-variant line-through"><c:out value="${rv.originalPriceFormatted}"/></span>
                                    </c:if>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </section>
            </c:if>
        </div>
    </div>
</div>
</body>
</html>
