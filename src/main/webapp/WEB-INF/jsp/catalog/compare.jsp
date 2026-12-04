<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>So sánh cấu hình sản phẩm - TechCommerce</title>
</head>
<body>
<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
    <!-- Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl sm:text-3xl font-headline font-bold text-on-surface tracking-tight mb-1">
                So sánh cấu hình kỹ thuật (Tối đa 3 thiết bị)
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Đối chiếu trực tiếp thông số CPU, RAM, SSD, Màn hình và mức giá giữa các mẫu máy.
            </p>
        </div>

        <div class="flex items-center gap-2.5">
            <a href="${pageContext.request.contextPath}/products"
               class="px-4 py-2 rounded-xl bg-surface-container-lowest hover:bg-surface-container text-xs font-semibold text-on-surface border border-surface-container-high text-decoration-none">
                + Chọn thêm máy
            </a>
            <c:if test="${not empty compareProducts}">
                <form action="${pageContext.request.contextPath}/compare/clear" method="post" class="inline">
                    <c:if test="${not empty _csrf}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    </c:if>
                    <button type="submit"
                            class="px-4 py-2 rounded-xl bg-error-container text-on-error-container text-xs font-semibold border-0">
                        Xóa tất cả
                    </button>
                </form>
            </c:if>
        </div>
    </div>

    <c:if test="${not empty error}">
        <div class="p-3 rounded-xl bg-error-container text-on-error-container text-xs font-medium flex items-center gap-2" role="alert">
            <span class="material-symbols-outlined text-[18px] shrink-0">error</span>
            <span><c:out value="${error}"/></span>
        </div>
    </c:if>
    <c:if test="${not empty message}">
        <div class="p-3 rounded-xl bg-tertiary-fixed/40 text-tertiary text-xs font-medium flex items-center gap-2" role="status">
            <span class="material-symbols-outlined text-[18px] shrink-0">check_circle</span>
            <span><c:out value="${message}"/></span>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${empty compareProducts}">
            <div class="p-12 rounded-2xl bg-surface-container-lowest border border-surface-container-high text-center space-y-3">
                <span class="material-symbols-outlined text-4xl text-outline">compare_arrows</span>
                <h2 class="text-base font-headline font-bold text-on-surface">Chưa có thiết bị nào trong bảng so sánh</h2>
                <p class="text-xs text-on-surface-variant max-w-md mx-auto">
                    Hãy chọn từ 2 đến 3 sản phẩm tại trang Danh sách sản phẩm để đối chiếu cấu hình chi tiết.
                </p>
                <a href="${pageContext.request.contextPath}/products"
                   class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-primary-container text-on-primary text-xs font-semibold text-decoration-none">
                    Khám phá sản phẩm
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <section class="rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high overflow-x-auto">
                <table class="w-full text-left text-xs mb-0">
                    <thead>
                    <tr class="border-b border-surface-container">
                        <th class="p-4 w-48 bg-surface-container-low font-headline font-bold text-on-surface align-top">
                            Thông số / Thiết bị
                        </th>
                        <c:forEach var="p" items="${compareProducts}">
                            <th class="p-4 align-top min-w-[240px]">
                                <div class="flex flex-col justify-between h-full space-y-3">
                                    <div>
                                        <div class="flex items-center justify-between gap-2 mb-2">
                                            <span class="px-2 py-0.5 rounded bg-primary-fixed text-primary font-mono text-[11px] font-bold">
                                                <c:out value="${p.brand.name}"/>
                                            </span>
                                            <form action="${pageContext.request.contextPath}/compare/remove" method="post" class="inline">
                                                <c:if test="${not empty _csrf}">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                                </c:if>
                                                <input type="hidden" name="productId" value="${p.id}"/>
                                                <button type="submit" class="text-[11px] text-error hover:underline border-0 bg-transparent">
                                                    Bỏ
                                                </button>
                                            </form>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/products/${p.slug}"
                                           class="text-sm font-headline font-bold text-on-surface hover:text-primary-container text-decoration-none block mb-1">
                                            <c:out value="${p.name}"/>
                                        </a>
                                        <c:if test="${not empty p.defaultVariant}">
                                            <div class="font-mono text-base font-bold text-primary-container">
                                                <fmt:formatNumber value="${p.defaultVariant.price}" type="number" groupingUsed="true"/>₫
                                            </div>
                                        </c:if>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/products/${p.slug}"
                                       class="py-2 px-3 rounded-lg bg-primary-container text-on-primary text-center text-xs font-semibold text-decoration-none">
                                        Xem chi tiết
                                    </a>
                                </div>
                            </th>
                        </c:forEach>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-surface-container-low">
                    <tr>
                        <th class="p-4 bg-surface-container-low font-semibold text-on-surface-variant">Danh mục</th>
                        <c:forEach var="p" items="${compareProducts}">
                            <td class="p-4 font-semibold text-on-surface"><c:out value="${p.category.name}"/></td>
                        </c:forEach>
                    </tr>
                    <tr>
                        <th class="p-4 bg-surface-container-low font-semibold text-on-surface-variant">SKU Mặc định</th>
                        <c:forEach var="p" items="${compareProducts}">
                            <td class="p-4 font-mono text-on-surface">
                                <c:out value="${not empty p.defaultVariant ? p.defaultVariant.sku : '—'}"/>
                            </td>
                        </c:forEach>
                    </tr>
                    <c:forEach var="specKey" items="${allSpecKeys}">
                        <tr>
                            <th class="p-4 bg-surface-container-low font-semibold text-on-surface-variant">
                                <c:out value="${specKey}"/>
                            </th>
                            <c:forEach var="p" items="${compareProducts}">
                                <c:set var="pSpecs" value="${specsByProductId[p.id]}"/>
                                <td class="p-4 font-mono text-on-surface">
                                    <c:out value="${not empty pSpecs[specKey] ? pSpecs[specKey] : '—'}"/>
                                </td>
                            </c:forEach>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </section>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
