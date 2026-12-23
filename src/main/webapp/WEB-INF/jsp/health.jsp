<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title><c:out value="${appName}"/> - Thiết bị công nghệ chính hãng</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Stitch 01 Homepage Layout (100% Live DB Categories, Featured Products, Branch Stock & Showrooms) -->
<section class="w-full py-6 sm:py-8 px-4 sm:px-6 bg-surface">
    <div class="max-w-7xl mx-auto space-y-10">
        <!-- Trust & Service Strip (Dribbble Voltix pattern) -->
        <div class="tc-trust-strip" aria-label="Cam kết dịch vụ" data-reveal>
            <div class="tc-trust-item">
                <span class="w-8 h-8 rounded-lg bg-primary-fixed text-primary inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[18px]" aria-hidden="true">verified_user</span>
                </span>
                <div class="min-w-0">
                    <div class="font-semibold text-on-surface truncate">Chính hãng VAT</div>
                    <div class="text-[11px] text-on-surface-variant truncate">Nguyên seal 100%</div>
                </div>
            </div>
            <div class="tc-trust-item">
                <span class="w-8 h-8 rounded-lg tc-mint-pill inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[18px]" aria-hidden="true">bolt</span>
                </span>
                <div class="min-w-0">
                    <div class="font-semibold text-on-surface truncate">Nhận máy sau 15'</div>
                    <div class="text-[11px] text-on-surface-variant truncate">Đặt giữ tại chi nhánh</div>
                </div>
            </div>
            <div class="tc-trust-item">
                <span class="w-8 h-8 rounded-lg bg-tertiary-fixed text-tertiary inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[18px]" aria-hidden="true">payments</span>
                </span>
                <div class="min-w-0">
                    <div class="font-semibold text-on-surface truncate">COD &amp; VNPay</div>
                    <div class="text-[11px] text-on-surface-variant truncate">Thanh toán linh hoạt</div>
                </div>
            </div>
            <div class="tc-trust-item">
                <span class="w-8 h-8 rounded-lg bg-primary-fixed text-primary inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[18px]" aria-hidden="true">assignment_return</span>
                </span>
                <div class="min-w-0">
                    <div class="font-semibold text-on-surface truncate">Đổi trả 7 ngày</div>
                    <div class="text-[11px] text-on-surface-variant truncate">Thẩm định minh bạch</div>
                </div>
            </div>
        </div>

        <!-- Hero Banner (Dribbble Nuvio + NORTH TECH spec-callout pattern) -->
        <div class="tc-hero-dribbble p-6 sm:p-10 grid grid-cols-1 lg:grid-cols-12 gap-8 items-center" data-reveal data-reveal-delay="40">
            <div class="lg:col-span-7 space-y-5">
                <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full tc-mint-pill text-xs font-semibold">
                    <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                    <span>
                        <c:choose>
                            <c:when test="${not empty currentStore}">
                                Chi nhánh đang chọn: <c:out value="${currentStore.name}"/> (<c:out value="${currentStore.code}"/>)
                            </c:when>
                            <c:otherwise>Đồng bộ tồn kho thực tế 3 miền · Thanh toán COD &amp; VNPay</c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <h1 class="text-2xl sm:text-4xl font-headline font-bold text-on-surface tracking-tight leading-tight mb-0">
                    Thiết bị công nghệ chính hãng · Nhận tại quầy sau 15 phút
                </h1>
                <p class="text-sm sm:text-base text-on-surface-variant max-w-xl mb-0">
                    Kiểm tra tồn kho từng cơ sở theo thời gian thực, đặt giữ máy nguyên seal và đổi trả trực tuyến trong 7 ngày.
                </p>
                <div class="flex flex-wrap items-center gap-3 pt-1">
                    <a href="${ctx}/products"
                       class="inline-flex items-center gap-2 bg-primary hover:bg-primary-container text-white text-sm font-semibold px-6 py-3 rounded-full text-decoration-none transition-colors shadow-sm">
                        <span>Xem sản phẩm</span>
                        <span aria-hidden="true">→</span>
                    </a>
                    <a href="${ctx}/stores"
                       class="inline-flex items-center gap-2 bg-surface-container-lowest hover:bg-surface-container-low text-on-surface border border-outline-variant text-sm font-semibold px-5 py-3 rounded-full text-decoration-none transition-colors">
                        <span class="material-symbols-outlined text-[18px] text-primary">storefront</span>
                        <span>Hệ thống chi nhánh</span>
                    </a>
                </div>
            </div>
            <div class="lg:col-span-5 space-y-3">
                <div class="bg-surface-container-lowest rounded-2xl p-3.5 border border-outline-variant shadow-sm">
                    <c:if test="${not empty heroImageUrl}">
                        <img class="w-full h-56 sm:h-60 object-contain rounded-xl bg-white/90" width="640" height="240" alt="Thiết bị công nghệ TechCommerce" src="<c:out value='${heroImageUrl}'/>"/>
                    </c:if>
                </div>
                <div class="grid grid-cols-3 gap-2.5">
                    <div class="tc-spec-chip justify-center text-center flex-col gap-0.5">
                        <div class="font-mono text-base font-bold text-primary">15'</div>
                        <div class="text-[11px] text-on-surface-variant">Nhận tại quầy</div>
                    </div>
                    <div class="tc-spec-chip justify-center text-center flex-col gap-0.5">
                        <div class="font-mono text-base font-bold text-secondary"><c:out value="${fn:length(activeStores)}"/> CN</div>
                        <div class="text-[11px] text-on-surface-variant">Phủ 3 miền</div>
                    </div>
                    <div class="tc-spec-chip justify-center text-center flex-col gap-0.5">
                        <div class="font-mono text-base font-bold text-tertiary">7 Ngày</div>
                        <div class="text-[11px] text-on-surface-variant">Đổi trả</div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Live DB Categories Row -->
        <c:if test="${not empty navCategories}">
            <div class="space-y-3">
                <div class="flex items-end justify-between gap-2">
                    <div>
                        <span class="tc-eyebrow">Danh mục</span>
                        <h2 class="text-lg font-headline font-bold text-on-surface mb-0">Khám phá theo nhóm sản phẩm</h2>
                    </div>
                    <a class="text-xs font-semibold text-primary hover:underline text-decoration-none shrink-0" href="${ctx}/products">Tất cả →</a>
                </div>
                <div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3 sm:gap-4">
                    <c:forEach var="cat" items="${navCategories}">
                        <a class="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex items-center gap-3 hover:border-primary transition-colors text-decoration-none"
                           href="${ctx}/products?category=${cat.slug}">
                            <div class="w-11 h-11 rounded-xl bg-primary-fixed text-primary flex items-center justify-center shrink-0">
                                <span class="material-symbols-outlined text-[22px]"><c:out value="${cat.icon}"/></span>
                            </div>
                            <div class="min-w-0">
                                <h3 class="text-sm font-headline font-bold text-on-surface truncate mb-0"><c:out value="${cat.name}"/></h3>
                                <p class="text-[11px] text-on-surface-variant truncate mb-0"><c:out value="${cat.subtitle}"/></p>
                            </div>
                        </a>
                    </c:forEach>
                </div>
            </div>
        </c:if>

        <!-- Brand Trust Strip (Dribbble Nuvio pattern) -->
        <div class="space-y-2.5">
            <span class="tc-eyebrow">Thương hiệu nổi bật</span>
            <div class="tc-brand-strip">
                <a class="tc-brand-pill" href="${ctx}/products?q=Apple">Apple</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=Samsung">Samsung</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=ASUS">ASUS</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=Dell">Dell</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=Lenovo">Lenovo</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=MSI">MSI</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=LG">LG</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=Sony">Sony</a>
                <a class="tc-brand-pill" href="${ctx}/products?q=Logitech">Logitech</a>
            </div>
        </div>

        <!-- Live DB Featured Products -->
        <c:if test="${not empty featuredProducts}">
            <div class="space-y-4">
                <div class="flex items-end justify-between">
                    <div>
                        <span class="tc-eyebrow">Nổi bật</span>
                        <h2 class="text-xl font-headline font-bold text-on-surface mb-0">
                            Sản phẩm nổi bật
                            <c:if test="${not empty currentStore}"> tại <c:out value="${currentStore.code}"/></c:if>
                        </h2>
                    </div>
                    <a class="text-xs sm:text-sm font-semibold text-primary hover:underline text-decoration-none" href="${ctx}/products">Xem tất cả →</a>
                </div>
                <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                    <c:forEach var="fp" items="${featuredProducts}">
                        <c:set var="stCount" value="${not empty stockByProduct[fp.id] ? stockByProduct[fp.id] : 0}"/>
                        <article class="tc-product-card bg-surface-container-lowest border border-outline-variant rounded-xl p-3.5 flex flex-col justify-between gap-3 hover:border-primary">
                            <div class="space-y-3">
                                <a href="${ctx}/products/${fp.slug}" class="tc-card-media-wrap border border-outline-variant/40 text-decoration-none">
                                    <c:if test="${fp.discountPercent > 0}">
                                        <span class="tc-discount-badge">Giảm ${fp.discountPercent}%</span>
                                    </c:if>
                                    <c:if test="${not empty fp.badgeText}">
                                        <span class="tc-installment-badge"><c:out value="${fp.badgeText}"/></span>
                                    </c:if>
                                    <img class="w-full h-44 object-contain rounded-md bg-white" width="400" height="176" alt="<c:out value='${fp.name}'/>" src="<c:out value='${fp.imageUrl}'/>" loading="lazy"/>
                                </a>
                                <a href="${ctx}/products/${fp.slug}" class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none line-clamp-2 leading-snug">
                                    <c:out value="${fp.name}"/>
                                </a>
                            </div>
                            <div class="space-y-2.5">
                                <div class="flex items-baseline flex-wrap gap-2">
                                    <span class="tc-price-sale text-base"><c:out value="${fp.priceFormatted}"/></span>
                                    <c:if test="${fp.discountPercent > 0}">
                                        <span class="font-mono text-xs text-on-surface-variant line-through"><c:out value="${fp.originalPriceFormatted}"/></span>
                                    </c:if>
                                </div>
                                <div class="flex items-center justify-between gap-2">
                                    <span class="inline-flex items-center px-2.5 py-1 rounded-full tc-mint-pill text-[11px] font-semibold">
                                        Còn <c:out value="${stCount}"/> máy <c:if test="${not empty currentStore}">· <c:out value="${currentStore.code}"/></c:if>
                                    </span>
                                    <form action="${ctx}/cart/add" method="post" class="m-0">
                                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                        <input type="hidden" name="productId" value="${fp.id}"/>
                                        <button type="submit" aria-label="Thêm vào giỏ" title="Thêm vào giỏ" data-spring-tap
                                                class="w-8 h-8 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white inline-flex items-center justify-center border-0 transition-colors">
                                            <span class="material-symbols-outlined text-[18px]">add_shopping_cart</span>
                                        </button>
                                    </form>
                                </div>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </div>
        </c:if>

        <!-- Live DB Recently Viewed / More Tech Gear (Stitch 01 bottom strip) -->
        <c:if test="${not empty recentProducts}">
            <div class="space-y-4">
                <h2 class="text-lg font-headline font-bold text-on-surface mb-0">Gợi ý dành cho bạn</h2>
                <div class="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
                    <c:forEach var="rp" items="${recentProducts}">
                        <a class="bg-surface-container-lowest border border-outline-variant rounded-xl p-3 flex items-center gap-3 hover:border-primary transition-colors text-decoration-none"
                           href="${ctx}/products/${rp.slug}">
                            <img class="w-14 h-14 object-contain p-1 rounded-lg bg-white shrink-0" width="56" height="56" alt="<c:out value='${rp.name}'/>" src="<c:out value='${rp.imageUrl}'/>" loading="lazy"/>
                            <div class="min-w-0">
                                <p class="text-xs sm:text-sm font-medium text-on-surface truncate mb-0.5"><c:out value="${rp.name}"/></p>
                                <p class="font-mono text-xs text-primary font-semibold mb-0"><c:out value="${rp.priceFormatted}"/></p>
                            </div>
                        </a>
                    </c:forEach>
                </div>
            </div>
        </c:if>

        <!-- Live DB Showrooms + Lucian #039 Sliding Region Filter -->
        <div class="space-y-5" id="showroom-network">
            <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div>
                    <h2 class="text-xl font-headline font-bold text-on-surface mb-0.5">Hệ thống chi nhánh</h2>
                    <p class="text-xs text-on-surface-variant mb-0">Chọn điểm mua sắm để đồng bộ tồn kho thực tế và giữ máy sau 15 phút</p>
                </div>
                <!-- Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039 -->
                <div class="ux u039" data-filter-target=".home-branch-card" data-filter-attr="region">
                    <div class="u039-tabs" role="tablist" aria-label="Lọc chi nhánh theo miền">
                        <span class="u039-pill" aria-hidden="true"></span>
                        <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả</button>
                        <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="NORTH">Miền Bắc</button>
                        <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="CENTRAL">Miền Trung</button>
                        <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="SOUTH">Miền Nam</button>
                    </div>
                </div>
            </div>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-5">
                <c:forEach var="st" items="${activeStores}">
                    <c:set var="isSelected" value="${not empty currentStore and currentStore.id == st.id}"/>
                    <div class="home-branch-card rounded-xl bg-surface-container-lowest p-5 flex flex-col justify-between transition-all ${isSelected ? 'border-2 border-primary' : 'border border-outline-variant'}"
                         data-region="${st.regionKey}">
                        <div>
                            <div class="flex items-center justify-between gap-2 mb-3 flex-wrap">
                                <span class="font-mono text-xs font-bold tc-branch-chip px-2.5 py-1 rounded-lg"><c:out value="${st.code}"/></span>
                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full tc-mint-pill text-[11px] font-semibold">
                                    <span class="h-1.5 w-1.5 rounded-full bg-secondary"></span><c:out value="${st.openingHours}"/>
                                </span>
                            </div>
                            <h3 class="text-base font-headline font-bold text-on-surface mb-2"><c:out value="${st.name}"/></h3>
                            <p class="text-xs text-on-surface-variant flex items-start gap-2 mb-1.5"><span class="material-symbols-outlined text-primary text-base shrink-0">location_on</span><span><c:out value="${st.address}"/></span></p>
                            <p class="text-xs font-mono font-semibold text-on-surface flex items-center gap-2 mb-4"><span class="material-symbols-outlined text-outline text-base shrink-0">call</span><span><c:out value="${st.phone}"/></span></p>
                        </div>
                        <a href="${ctx}/stores/select?storeId=${st.id}"
                           class="w-full py-2.5 px-4 rounded-xl ${isSelected ? 'bg-secondary text-white' : 'bg-primary hover:bg-primary-container text-white'} text-xs font-semibold flex items-center justify-center gap-2 text-decoration-none transition-colors">
                            <span class="material-symbols-outlined text-base">${isSelected ? 'check_circle' : 'storefront'}</span>
                            <span>${isSelected ? 'Đang chọn mặc định' : 'Chọn chi nhánh này'}</span>
                        </a>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>
</section>

<c:if test="${not empty recentlyViewedProducts}">
    <section class="w-full max-w-7xl mx-auto px-4 sm:px-6 py-8">
        <div class="flex items-center justify-between mb-4">
            <h2 class="text-lg font-headline font-bold text-on-surface mb-0">Sản phẩm bạn vừa xem</h2>
            <a href="${ctx}/products" class="text-xs font-semibold text-primary text-decoration-none">Xem danh mục</a>
        </div>
        <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <c:forEach var="cardProduct" items="${recentlyViewedProducts}">
                <%@ include file="/WEB-INF/jsp/product/_card.jsp" %>
            </c:forEach>
        </div>
    </section>
</c:if>
</body>
</html>
