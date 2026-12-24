<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="stCount" value="${not empty stockByProduct[cardProduct.id] ? stockByProduct[cardProduct.id] : 0}"/>
<article class="tc-product-card bg-surface-container-lowest border border-outline-variant hover:border-primary rounded-2xl p-4 flex flex-col justify-between gap-4">
    <div class="space-y-3">
        <a href="${ctx}/products/${cardProduct.slug}" class="tc-card-media-wrap tc-square-media border border-outline-variant/40 text-decoration-none group">
            <c:if test="${cardProduct.discountPercent > 0}">
                <span class="tc-discount-badge">Giảm ${cardProduct.discountPercent}%</span>
            </c:if>
            <c:if test="${not empty cardProduct.badgeText and not (cardProduct.discountPercent > 0 and fn:startsWith(fn:toLowerCase(cardProduct.badgeText), 'giảm'))}">
                <span class="tc-installment-badge"><c:out value="${cardProduct.badgeText}"/></span>
            </c:if>
            <img src="<c:out value='${cardProduct.imageUrl}'/>" alt="<c:out value='${cardProduct.name}'/>" width="320" height="320" loading="lazy"
                 class="group-hover:scale-[1.03] transition-transform duration-300"/>
        </a>
        <div>
            <div class="flex items-center justify-between gap-2 text-[11px] text-on-surface-variant mb-1">
                <span class="truncate"><c:out value="${cardProduct.brand.name}"/> · <c:out value="${cardProduct.category.name}"/></span>
                <span class="font-mono shrink-0"><c:out value="${cardProduct.sku}"/></span>
            </div>
            <a href="${ctx}/products/${cardProduct.slug}" class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none leading-snug line-clamp-2 mb-1">
                <c:out value="${cardProduct.name}"/>
            </a>
            <p class="text-[11px] text-on-surface-variant truncate mb-0"><c:out value="${cardProduct.specCpu}"/></p>
        </div>
    </div>

    <div class="space-y-3 pt-2 border-t border-outline-variant/40">
        <div class="flex items-baseline flex-wrap gap-2">
            <span class="tc-price-sale text-base"><c:out value="${cardProduct.priceFormatted}"/></span>
            <c:if test="${cardProduct.discountPercent > 0}">
                <span class="font-mono text-xs text-on-surface-variant line-through"><c:out value="${cardProduct.originalPriceFormatted}"/></span>
            </c:if>
        </div>
        <div class="flex items-center justify-between gap-1.5 flex-wrap">
            <span class="inline-flex items-center px-2.5 py-1 rounded-full whitespace-nowrap ${stCount > 0 ? 'tc-mint-pill' : 'bg-error-container text-on-error-container'} text-[11px] font-semibold">
                <c:choose>
                    <c:when test="${stCount > 0}">Còn ${stCount} máy<c:if test="${not empty currentStore}"> · <c:out value="${currentStore.code}"/></c:if></c:when>
                    <c:otherwise>Tạm hết tại CN</c:otherwise>
                </c:choose>
            </span>
            <div class="flex items-center gap-1 shrink-0">
                <form action="${ctx}/compare/toggle" method="post" class="m-0">
                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                    <input type="hidden" name="productId" value="${cardProduct.id}"/>
                    <button type="submit" title="So sánh" aria-label="Thêm vào so sánh"
                            class="w-8 h-8 rounded-lg hover:bg-surface-container-low text-on-surface-variant hover:text-primary inline-flex items-center justify-center border-0 bg-transparent">
                        <span class="material-symbols-outlined text-[18px]" aria-hidden="true">compare_arrows</span>
                    </button>
                </form>
                <form action="${ctx}/wishlist/toggle" method="post" class="m-0">
                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                    <input type="hidden" name="productId" value="${cardProduct.id}"/>
                    <button type="submit" title="Yêu thích" aria-label="Lưu yêu thích" data-spring-tap
                            class="w-8 h-8 rounded-lg hover:bg-surface-container-low text-on-surface-variant hover:text-error inline-flex items-center justify-center border-0 bg-transparent">
                        <span class="material-symbols-outlined text-[18px]" aria-hidden="true">favorite</span>
                    </button>
                </form>
                <c:choose>
                    <c:when test="${not empty multiVariantProductIds and multiVariantProductIds.contains(cardProduct.id)}">
                        <a href="${ctx}/products/${cardProduct.slug}" title="Chọn phiên bản" aria-label="Chọn phiên bản ${cardProduct.name}"
                           class="h-8 px-2.5 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white inline-flex items-center justify-center text-[11px] font-semibold whitespace-nowrap text-decoration-none transition-colors">
                            Chọn bản
                        </a>
                    </c:when>
                    <c:otherwise>
                        <form action="${ctx}/cart/add" method="post" class="m-0">
                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                            <input type="hidden" name="productId" value="${cardProduct.id}"/>
                            <button type="submit" title="Thêm vào giỏ hàng" aria-label="Thêm vào giỏ hàng" data-spring-tap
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
