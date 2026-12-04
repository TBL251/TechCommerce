<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Sản phẩm yêu thích - TechCommerce</title>
</head>
<body>
<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
    <!-- Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl sm:text-3xl font-headline font-bold text-on-surface tracking-tight mb-1">
                Danh sách sản phẩm yêu thích
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Các mẫu thiết bị bạn đã đánh dấu quan tâm để theo dõi mức giá và tồn kho chi nhánh.
            </p>
        </div>
        <a href="${pageContext.request.contextPath}/products"
           class="px-4 py-2 rounded-xl bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold text-decoration-none">
            Tiếp tục xem sản phẩm
        </a>
    </div>

    <c:if test="${not empty message}">
        <div class="p-3 rounded-xl bg-tertiary-fixed/40 text-tertiary text-xs font-medium flex items-center gap-2" role="status">
            <span class="material-symbols-outlined text-[18px] shrink-0">check_circle</span>
            <span><c:out value="${message}"/></span>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${empty wishlistProducts}">
            <div class="p-12 rounded-2xl bg-surface-container-lowest border border-surface-container-high text-center space-y-3">
                <span class="material-symbols-outlined text-4xl text-outline">favorite_border</span>
                <h2 class="text-base font-headline font-bold text-on-surface">Danh sách yêu thích đang trống</h2>
                <p class="text-xs text-on-surface-variant max-w-md mx-auto">
                    Nhấn biểu tượng trái tim trên bất kỳ sản phẩm nào để lưu lại vào danh sách theo dõi.
                </p>
                <a href="${pageContext.request.contextPath}/products"
                   class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-primary-container text-on-primary text-xs font-semibold text-decoration-none">
                    Xem danh mục sản phẩm
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
                <c:forEach var="p" items="${wishlistProducts}">
                    <c:set var="defVar" value="${p.defaultVariant}"/>
                    <article class="rounded-2xl bg-surface-container-lowest p-4 shadow-sm hover:shadow-xl border border-surface-container-high flex flex-col justify-between">
                        <div>
                            <div class="flex items-center justify-between mb-2">
                                <span class="px-2 py-0.5 rounded bg-primary-fixed text-primary font-mono text-[11px] font-bold">
                                    <c:out value="${p.brand.name}"/>
                                </span>
                                <form action="${pageContext.request.contextPath}/api/wishlist/toggle" method="post" class="inline">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <input type="hidden" name="productId" value="${p.id}"/>
                                    <button type="submit" class="text-xs text-error hover:underline border-0 bg-transparent">
                                        Bỏ lưu
                                    </button>
                                </form>
                            </div>
                            <a href="${pageContext.request.contextPath}/products/${p.slug}" class="text-decoration-none">
                                <h2 class="text-sm font-headline font-bold text-on-surface hover:text-primary-container mb-1">
                                    <c:out value="${p.name}"/>
                                </h2>
                            </a>
                            <p class="text-xs text-on-surface-variant line-clamp-2 mb-3">
                                <c:out value="${p.shortDescription}"/>
                            </p>
                        </div>

                        <div class="pt-3 border-t border-surface-container space-y-2.5">
                            <c:if test="${not empty defVar}">
                                <div class="font-mono text-sm font-bold text-primary-container">
                                    <fmt:formatNumber value="${defVar.price}" type="number" groupingUsed="true"/>₫
                                </div>
                            </c:if>
                            <div class="flex items-center gap-2">
                                <c:if test="${not empty defVar}">
                                    <form action="${pageContext.request.contextPath}/cart/add" method="post" class="flex-1">
                                        <c:if test="${not empty _csrf}">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        </c:if>
                                        <input type="hidden" name="variantId" value="${defVar.id}"/>
                                        <input type="hidden" name="quantity" value="1"/>
                                        <button type="submit"
                                                class="w-full py-1.5 px-2.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold border-0">
                                            Thêm vào giỏ
                                        </button>
                                    </form>
                                </c:if>
                                <a href="${pageContext.request.contextPath}/products/${p.slug}"
                                   class="py-1.5 px-3 rounded-lg bg-surface-container hover:bg-surface-container-high text-on-surface text-xs font-semibold text-decoration-none">
                                    Chi tiết
                                </a>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
