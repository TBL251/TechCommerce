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
            <form id="catalog-filter-form" action="${ctx}/products" method="get" class="space-y-5 m-0">
                <c:if test="${not empty query}">
                    <input type="hidden" name="q" value="<c:out value='${query}'/>"/>
                </c:if>
                <c:if test="${not empty selectedSort}">
                    <input type="hidden" name="sort" value="<c:out value='${selectedSort}'/>"/>
                </c:if>
                <!-- Tình trạng & Ưu đãi -->
                <div class="ux u433 space-y-2.5 pb-4 border-b border-outline-variant/60">
                    <label for="inStockCheck" class="u433-row u433-sw-row">
                        <span class="text-xs font-semibold leading-snug">
                            Chỉ hiện còn hàng
                            <c:if test="${not empty currentStore}"> tại <c:out value="${currentStore.code}"/></c:if>
                        </span>
                        <input id="inStockCheck" class="u433-in" type="checkbox" role="switch" name="inStock" value="true" ${inStockOnly ? 'checked' : ''}
                               onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                        <span class="u433-sw" aria-hidden="true"></span>
                    </label>
                    <label for="onSaleCheck" class="u433-row u433-sw-row">
                        <span class="text-xs font-semibold leading-snug">Đang giảm giá</span>
                        <input id="onSaleCheck" class="u433-in" type="checkbox" role="switch" name="onSale" value="true" ${onSaleOnly ? 'checked' : ''}
                               onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                        <span class="u433-sw" aria-hidden="true"></span>
                    </label>
                </div>

                <!-- Danh mục (Lucian #433 radio) -->
                <div class="ux u433 space-y-2 pb-4 border-b border-outline-variant/60">
                    <p class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Danh mục</p>
                    <div class="u433-rg max-h-64 overflow-y-auto pr-1" role="radiogroup" aria-label="Lọc danh mục">
                        <label class="u433-row">
                            <input class="u433-in" type="radio" name="category" value="" ${empty selectedCategory ? 'checked' : ''}
                                   onchange="tcResetCategoryDependentFilters(this.form)">
                            <span class="u433-rd" aria-hidden="true"></span>
                            <span>Tất cả danh mục</span>
                        </label>
                        <c:forEach var="cat" items="${categories}">
                            <label class="u433-row">
                                <input class="u433-in" type="radio" name="category" value="${cat.slug}" ${selectedCategory == cat.slug ? 'checked' : ''}
                                       onchange="tcResetCategoryDependentFilters(this.form)">
                                <span class="u433-rd" aria-hidden="true"></span>
                                <span><c:out value="${cat.name}"/></span>
                            </label>
                        </c:forEach>
                    </div>
                </div>

                <!-- Thương hiệu (động theo danh mục đang chọn, chọn nhiều hãng) -->
                <div class="space-y-2 pb-4 border-b border-outline-variant/60">
                    <div class="flex items-center justify-between gap-2">
                        <p class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-0">
                            Thương hiệu <span class="font-mono text-[11px] text-primary">(${fn:length(brands)})</span>
                        </p>
                    </div>
                    <div id="filter-brand-list" class="flex flex-wrap gap-1.5" role="group" aria-label="Lọc thương hiệu">
                        <c:forEach var="b" items="${brands}">
                            <c:set var="brandActive" value="${not empty selectedBrands and selectedBrands.contains(b.slug)}"/>
                            <label class="cursor-pointer inline-flex items-center px-2.5 py-1 rounded-lg border text-xs font-medium transition-colors ${brandActive ? 'bg-primary text-white border-primary' : 'bg-surface border-outline-variant text-on-surface hover:border-primary'}">
                                <input type="checkbox" name="brand" value="${b.slug}" class="sr-only" data-cat-dep ${brandActive ? 'checked' : ''}
                                       onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                                <span><c:out value="${b.name}"/></span>
                            </label>
                        </c:forEach>
                    </div>
                </div>

                <!-- Bộ lọc chuyên sâu tùy biến theo danh mục (accordion gọn gàng) -->
                <c:choose>
                    <c:when test="${not empty filterGroups}">
                        <c:forEach var="fg" items="${filterGroups}" varStatus="fgStatus">
                            <c:set var="groupSelectedCount" value="0"/>
                            <c:forEach var="opt" items="${fg.options()}">
                                <c:if test="${not empty selectedSpecs and selectedSpecs.contains(opt.key())}">
                                    <c:set var="groupSelectedCount" value="${groupSelectedCount + 1}"/>
                                </c:if>
                            </c:forEach>
                            <details class="group pb-3 border-b border-outline-variant/60" data-filter-group="${fg.key()}"
                                     ${fgStatus.index < 2 or groupSelectedCount > 0 ? 'open' : ''}>
                                <summary class="list-none cursor-pointer flex items-center justify-between gap-2 py-1 text-xs font-semibold uppercase tracking-wide text-on-surface-variant hover:text-on-surface select-none">
                                    <span class="inline-flex items-center gap-1.5">
                                        <span><c:out value="${fg.label()}"/></span>
                                        <c:if test="${groupSelectedCount > 0}">
                                            <span class="px-1.5 py-0.5 rounded-full bg-secondary text-white font-mono text-[10px] leading-none">${groupSelectedCount}</span>
                                        </c:if>
                                    </span>
                                    <span class="material-symbols-outlined text-[16px] text-on-surface-variant transition-transform group-open:rotate-180" aria-hidden="true">expand_more</span>
                                </summary>
                                <div class="flex flex-wrap gap-1.5 pt-2" role="group" aria-label="<c:out value='${fg.label()}'/>">
                                    <c:forEach var="opt" items="${fg.options()}">
                                        <c:set var="optActive" value="${not empty selectedSpecs and selectedSpecs.contains(opt.key())}"/>
                                        <label class="cursor-pointer inline-flex items-center px-2.5 py-1 rounded-lg border text-xs font-medium transition-colors ${optActive ? 'bg-secondary text-white border-secondary' : 'bg-surface border-outline-variant text-on-surface hover:border-primary'}">
                                            <input type="checkbox" name="spec" value="<c:out value='${opt.key()}'/>" class="sr-only" data-cat-dep ${optActive ? 'checked' : ''}
                                                   onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()">
                                            <span><c:out value="${opt.label()}"/></span>
                                        </label>
                                    </c:forEach>
                                </div>
                            </details>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <div class="rounded-xl bg-surface-container-low border border-outline-variant/60 p-3 text-xs text-on-surface-variant leading-relaxed">
                            Chọn một <strong>danh mục</strong> phía trên để mở bộ lọc chuyên sâu theo nhu cầu sử dụng và thông số kỹ thuật riêng của từng dòng sản phẩm.
                        </div>
                    </c:otherwise>
                </c:choose>

                <!-- Mức giá tùy biến theo danh mục + tự nhập khoảng giá -->
                <div class="ux u433 space-y-2.5 pb-4 border-b border-outline-variant/60">
                    <p class="text-xs font-semibold uppercase tracking-wide text-on-surface-variant mb-2">Mức giá</p>
                    <div class="u433-rg" role="radiogroup" aria-label="Lọc mức giá">
                        <label class="u433-row px-2 py-1 rounded-lg ${empty selectedPriceRange and empty minPrice and empty maxPrice ? 'bg-primary-fixed text-primary font-semibold' : ''}">
                            <input class="u433-in" type="radio" name="priceRange" value="" ${empty selectedPriceRange and empty minPrice and empty maxPrice ? 'checked' : ''} onchange="tcSelectPriceBucket(this.form)">
                            <span class="u433-rd" aria-hidden="true"></span>
                            <span>Tất cả mức giá</span>
                        </label>
                        <c:forEach var="pb" items="${priceBuckets}">
                            <label class="u433-row px-2 py-1 rounded-lg ${selectedPriceRange == pb.key() ? 'bg-primary-fixed text-primary font-semibold' : ''}">
                                <input class="u433-in" type="radio" name="priceRange" value="${pb.key()}" ${selectedPriceRange == pb.key() ? 'checked' : ''} onchange="tcSelectPriceBucket(this.form)">
                                <span class="u433-rd" aria-hidden="true"></span>
                                <span><c:out value="${pb.label()}"/></span>
                            </label>
                        </c:forEach>
                    </div>
                    <div class="pt-2 space-y-2">
                        <p class="text-[11px] font-medium text-on-surface-variant mb-0">Hoặc nhập khoảng giá (VNĐ)</p>
                        <div class="grid grid-cols-2 gap-1.5">
                            <input id="filter-min-price" type="number" name="minPrice" min="0" step="500000" placeholder="Từ ₫" aria-label="Giá tối thiểu (VNĐ)" value="${minPrice}"
                                   class="w-full h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-primary"/>
                            <input id="filter-max-price" type="number" name="maxPrice" min="0" step="500000" placeholder="Đến ₫" aria-label="Giá tối đa (VNĐ)" value="${maxPrice}"
                                   class="w-full h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-primary"/>
                        </div>
                        <button type="submit" onclick="tcClearPriceBucket(this.form)"
                                class="w-full h-8 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white text-xs font-semibold border-0 transition-colors">
                            Áp dụng mức giá
                        </button>
                    </div>
                </div>

                <a href="${ctx}/products" class="block text-xs font-semibold text-on-surface-variant hover:text-primary text-decoration-none">Xóa toàn bộ bộ lọc</a>
            </form>
            </div>
        </aside>

        <!-- Right Product Catalog Grid (Stitch 07 + Dribbble TECHMART Category Strip) -->
        <div class="lg:col-span-9 min-w-0 space-y-5">
            <c:if test="${not empty categories}">
                <div class="tc-cat-strip" aria-label="Chọn nhanh danh mục">
                    <a href="${ctx}/products" class="tc-cat-pill ${empty selectedCategory ? 'is-active' : ''}">
                        <span class="material-symbols-outlined text-[16px]" aria-hidden="true">grid_view</span>
                        <span>Tất cả</span>
                    </a>
                    <c:forEach var="cat" items="${categories}">
                        <a href="${ctx}/products?category=${cat.slug}" class="tc-cat-pill ${selectedCategory == cat.slug ? 'is-active' : ''}">
                            <span class="material-symbols-outlined text-[16px]" aria-hidden="true"><c:out value="${cat.icon}"/></span>
                            <span><c:out value="${cat.name}"/></span>
                        </a>
                    </c:forEach>
                </div>
            </c:if>
            <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div>
                    <h1 class="text-lg sm:text-xl font-headline font-bold text-on-surface mb-0.5">
                        Hiển thị <span class="font-mono text-primary"><c:out value="${not empty totalProducts ? totalProducts : fn:length(products)}"/></span> sản phẩm
                        <c:if test="${not empty currentStore}"> tại <c:out value="${currentStore.code}"/></c:if>
                    </h1>
                    <c:if test="${not empty query}">
                        <p class="text-xs text-on-surface-variant mb-0">Kết quả tìm kiếm cho từ khóa “<c:out value="${query}"/>”</p>
                    </c:if>
                    <c:if test="${priceRangeSwapped}">
                        <p class="text-xs text-primary mb-0" role="status">Khoảng giá đã được tự động sắp xếp lại từ thấp đến cao.</p>
                    </c:if>
                </div>

                <form action="${ctx}/products" method="get" class="flex items-center gap-2 m-0">
                    <c:if test="${not empty query}"><input type="hidden" name="q" value="<c:out value='${query}'/>"/></c:if>
                    <c:if test="${not empty selectedCategory}"><input type="hidden" name="category" value="<c:out value='${selectedCategory}'/>"/></c:if>
                    <c:forEach var="sb" items="${selectedBrands}"><input type="hidden" name="brand" value="<c:out value='${sb}'/>"/></c:forEach>
                    <c:forEach var="ss" items="${selectedSpecs}"><input type="hidden" name="spec" value="<c:out value='${ss}'/>"/></c:forEach>
                    <c:if test="${not empty selectedPriceRange}"><input type="hidden" name="priceRange" value="<c:out value='${selectedPriceRange}'/>"/></c:if>
                    <c:if test="${not empty minPrice}"><input type="hidden" name="minPrice" value="${minPrice}"/></c:if>
                    <c:if test="${not empty maxPrice}"><input type="hidden" name="maxPrice" value="${maxPrice}"/></c:if>
                    <c:if test="${inStockOnly}"><input type="hidden" name="inStock" value="true"/></c:if>
                    <c:if test="${onSaleOnly}"><input type="hidden" name="onSale" value="true"/></c:if>
                    <select name="sort" onchange="this.form.requestSubmit ? this.form.requestSubmit() : this.form.submit()" aria-label="Sắp xếp sản phẩm"
                            class="h-9 min-w-[200px] px-3 py-0 leading-normal rounded-xl border border-outline-variant bg-surface-container-lowest text-xs font-medium text-on-surface">
                        <option value="" ${empty selectedSort ? 'selected' : ''}>Sắp xếp: Phổ biến nhất</option>
                        <option value="price_asc" ${selectedSort == 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                        <option value="price_desc" ${selectedSort == 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                        <option value="discount_desc" ${selectedSort == 'discount_desc' ? 'selected' : ''}>Giảm giá nhiều nhất</option>
                        <option value="newest" ${selectedSort == 'newest' ? 'selected' : ''}>Mới nhất</option>
                    </select>
                </form>
            </div>

            <c:if test="${hasActiveFilters}">
                <div class="flex items-center flex-wrap gap-1.5 text-xs">
                    <span class="text-on-surface-variant font-medium">Đang lọc:</span>
                    <c:forEach var="cat" items="${categories}">
                        <c:if test="${selectedCategory == cat.slug}">
                            <span class="px-2.5 py-1 rounded-full bg-primary-fixed text-primary font-semibold"><c:out value="${cat.name}"/></span>
                        </c:if>
                    </c:forEach>
                    <c:if test="${inStockOnly}"><span class="px-2.5 py-1 rounded-full bg-primary-fixed text-primary font-semibold">Còn hàng</span></c:if>
                    <c:if test="${onSaleOnly}"><span class="px-2.5 py-1 rounded-full bg-primary-fixed text-primary font-semibold">Đang giảm giá</span></c:if>
                    <c:forEach var="b" items="${brands}">
                        <c:if test="${selectedBrands.contains(b.slug)}">
                            <span class="px-2.5 py-1 rounded-full bg-primary-fixed text-primary font-semibold"><c:out value="${b.name}"/></span>
                        </c:if>
                    </c:forEach>
                    <c:forEach var="spLabel" items="${selectedSpecLabels}">
                        <span class="px-2.5 py-1 rounded-full bg-secondary-fixed text-secondary font-semibold"><c:out value="${spLabel}"/></span>
                    </c:forEach>
                    <c:if test="${not empty activePriceBucketLabel}">
                        <span class="px-2.5 py-1 rounded-full bg-surface-container-high text-on-surface font-semibold"><c:out value="${activePriceBucketLabel}"/></span>
                    </c:if>
                    <c:if test="${not empty minPrice or not empty maxPrice}">
                        <span class="px-2.5 py-1 rounded-full bg-surface-container-high text-on-surface font-mono">
                            <c:if test="${not empty minPrice}">Từ ${minPrice}₫</c:if>
                            <c:if test="${not empty minPrice and not empty maxPrice}"> – </c:if>
                            <c:if test="${not empty maxPrice}">Đến ${maxPrice}₫</c:if>
                        </span>
                    </c:if>
                    <a href="${ctx}/products" class="ml-1 text-primary hover:underline font-semibold text-decoration-none">Xóa tất cả</a>
                </div>
            </c:if>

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
                        <c:forEach var="cardProduct" items="${products}">
                            <%@ include file="/WEB-INF/jsp/product/_card.jsp" %>
                        </c:forEach>
                    </div>
                    <c:if test="${not empty totalPages and totalPages > 1}">
                        <nav aria-label="Phân trang sản phẩm" class="flex items-center justify-center gap-1.5 pt-2">
                            <c:url var="prevUrl" value="/products">
                                <c:if test="${not empty query}"><c:param name="q" value="${query}"/></c:if>
                                <c:if test="${not empty selectedCategory}"><c:param name="category" value="${selectedCategory}"/></c:if>
                                <c:forEach var="sb" items="${selectedBrands}"><c:param name="brand" value="${sb}"/></c:forEach>
                                <c:forEach var="ss" items="${selectedSpecs}"><c:param name="spec" value="${ss}"/></c:forEach>
                                <c:if test="${not empty selectedPriceRange}"><c:param name="priceRange" value="${selectedPriceRange}"/></c:if>
                                <c:if test="${not empty minPrice}"><c:param name="minPrice" value="${minPrice}"/></c:if>
                                <c:if test="${not empty maxPrice}"><c:param name="maxPrice" value="${maxPrice}"/></c:if>
                                <c:if test="${inStockOnly}"><c:param name="inStock" value="true"/></c:if>
                                <c:if test="${onSaleOnly}"><c:param name="onSale" value="true"/></c:if>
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
                                    <c:forEach var="sb" items="${selectedBrands}"><c:param name="brand" value="${sb}"/></c:forEach>
                                    <c:forEach var="ss" items="${selectedSpecs}"><c:param name="spec" value="${ss}"/></c:forEach>
                                    <c:if test="${not empty selectedPriceRange}"><c:param name="priceRange" value="${selectedPriceRange}"/></c:if>
                                    <c:if test="${not empty minPrice}"><c:param name="minPrice" value="${minPrice}"/></c:if>
                                    <c:if test="${not empty maxPrice}"><c:param name="maxPrice" value="${maxPrice}"/></c:if>
                                    <c:if test="${inStockOnly}"><c:param name="inStock" value="true"/></c:if>
                                    <c:if test="${onSaleOnly}"><c:param name="onSale" value="true"/></c:if>
                                    <c:if test="${not empty selectedSort}"><c:param name="sort" value="${selectedSort}"/></c:if>
                                    <c:param name="page" value="${pg}"/>
                                </c:url>
                                <a href="${pageUrl}" aria-current="${pg == currentPage ? 'page' : 'false'}"
                                   class="min-w-[36px] min-h-[36px] px-2.5 rounded-xl text-xs font-mono font-semibold inline-flex items-center justify-center text-decoration-none ${pg == currentPage ? 'bg-primary text-white' : 'border border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary'}">${pg}</a>
                            </c:forEach>
                            <c:url var="nextUrl" value="/products">
                                <c:if test="${not empty query}"><c:param name="q" value="${query}"/></c:if>
                                <c:if test="${not empty selectedCategory}"><c:param name="category" value="${selectedCategory}"/></c:if>
                                <c:forEach var="sb" items="${selectedBrands}"><c:param name="brand" value="${sb}"/></c:forEach>
                                <c:forEach var="ss" items="${selectedSpecs}"><c:param name="spec" value="${ss}"/></c:forEach>
                                <c:if test="${not empty selectedPriceRange}"><c:param name="priceRange" value="${selectedPriceRange}"/></c:if>
                                <c:if test="${not empty minPrice}"><c:param name="minPrice" value="${minPrice}"/></c:if>
                                <c:if test="${not empty maxPrice}"><c:param name="maxPrice" value="${maxPrice}"/></c:if>
                                <c:if test="${inStockOnly}"><c:param name="inStock" value="true"/></c:if>
                                <c:if test="${onSaleOnly}"><c:param name="onSale" value="true"/></c:if>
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
                    <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">
                        <c:forEach var="cardProduct" items="${recentlyViewedProducts}">
                            <%@ include file="/WEB-INF/jsp/product/_card.jsp" %>
                        </c:forEach>
                    </div>
                </section>
            </c:if>
        </div>
    </div>
</div>
<script>
    function tcResetCategoryDependentFilters(form) {
        form.querySelectorAll('input[data-cat-dep]').forEach(function (el) { el.checked = false; });
        form.querySelectorAll('input[name="priceRange"]').forEach(function (el) { el.checked = el.value === ''; });
        form.requestSubmit ? form.requestSubmit() : form.submit();
    }
    function tcSelectPriceBucket(form) {
        var minEl = document.getElementById('filter-min-price');
        var maxEl = document.getElementById('filter-max-price');
        if (minEl) minEl.value = '';
        if (maxEl) maxEl.value = '';
        form.requestSubmit ? form.requestSubmit() : form.submit();
    }
    function tcClearPriceBucket(form) {
        form.querySelectorAll('input[name="priceRange"]').forEach(function (el) { el.checked = false; });
    }
</script>
</body>
</html>
