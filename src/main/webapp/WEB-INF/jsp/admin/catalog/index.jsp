<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Danh mục, Thương hiệu &amp; Sản phẩm - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <!-- Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
                Danh mục, Thương hiệu &amp; Sản phẩm (SKU)
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Quản lý danh mục phần cứng, thương hiệu phân phối và cấu hình biến thể SKU trên toàn chuỗi.
            </p>
        </div>
        <a href="${pageContext.request.contextPath}/admin/catalog/new"
           class="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold text-decoration-none shadow-sm transition-all shrink-0">
            <span class="material-symbols-outlined text-[18px]">add_box</span>
            <span>Thêm sản phẩm mới</span>
        </a>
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

    <!-- Grid: Categories & Brands -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <!-- Categories Section -->
        <section class="p-6 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high space-y-4">
            <div class="flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <span class="material-symbols-outlined text-primary-container text-[22px]">category</span>
                    <h2 class="text-base font-headline font-bold text-on-surface mb-0">Danh mục sản phẩm</h2>
                </div>
                <span class="text-xs font-mono text-on-surface-variant">Tổng: <c:out value="${not empty categories ? categories.size() : 0}"/></span>
            </div>

            <form action="${pageContext.request.contextPath}/admin/catalog/categories" method="post" class="grid grid-cols-1 sm:grid-cols-12 gap-2.5 items-end">
                <c:if test="${not empty _csrf}">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                </c:if>
                <div class="sm:col-span-5">
                    <label class="block text-xs font-semibold text-on-surface mb-1" for="catName">Tên danh mục</label>
                    <input id="catName" name="name" type="text" required placeholder="Laptop & Workstation"
                           class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>
                <div class="sm:col-span-4">
                    <label class="block text-xs font-semibold text-on-surface mb-1" for="catDesc">Mô tả ngắn</label>
                    <input id="catDesc" name="description" type="text" placeholder="ThinkPad, MacBook..."
                           class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>
                <div class="sm:col-span-3">
                    <button type="submit"
                            class="w-full h-9 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold border-0">
                        + Thêm
                    </button>
                </div>
            </form>

            <div class="overflow-x-auto">
                <table class="w-full text-left text-xs mb-0">
                    <thead>
                    <tr class="bg-surface-container text-on-surface-variant font-label text-[11px] uppercase tracking-wider font-semibold">
                        <th class="py-2.5 px-3">Slug</th>
                        <th class="py-2.5 px-3">Tên danh mục</th>
                        <th class="py-2.5 px-3">Trạng thái</th>
                        <th class="py-2.5 px-3 text-right">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-surface-container-low">
                    <c:forEach var="cat" items="${categories}">
                        <tr>
                            <td class="py-2.5 px-3 font-mono text-[11px] text-primary"><c:out value="${cat.slug}"/></td>
                            <td class="py-2.5 px-3 font-semibold text-on-surface"><c:out value="${cat.name}"/></td>
                            <td class="py-2.5 px-3">
                                <span class="inline-flex px-2 py-0.5 rounded-full text-[10px] font-semibold ${cat.active ? 'bg-tertiary-fixed/40 text-tertiary' : 'bg-error-container text-on-error-container'}">
                                    <c:out value="${cat.active ? 'Hiển thị' : 'Đã ẩn'}"/>
                                </span>
                            </td>
                            <td class="py-2.5 px-3 text-right">
                                <form action="${pageContext.request.contextPath}/admin/catalog/categories/${cat.id}/delete" method="post" class="inline">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <button type="submit" class="px-2.5 py-1 rounded text-[11px] font-semibold bg-surface-container hover:bg-error-container hover:text-on-error-container text-on-surface-variant border-0">
                                        Xóa / Ẩn
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>

        <!-- Brands Section -->
        <section class="p-6 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high space-y-4">
            <div class="flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <span class="material-symbols-outlined text-primary-container text-[22px]">verified</span>
                    <h2 class="text-base font-headline font-bold text-on-surface mb-0">Thương hiệu chính hãng</h2>
                </div>
                <span class="text-xs font-mono text-on-surface-variant">Tổng: <c:out value="${not empty brands ? brands.size() : 0}"/></span>
            </div>

            <form action="${pageContext.request.contextPath}/admin/catalog/brands" method="post" class="grid grid-cols-1 sm:grid-cols-12 gap-2.5 items-end">
                <c:if test="${not empty _csrf}">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                </c:if>
                <div class="sm:col-span-5">
                    <label class="block text-xs font-semibold text-on-surface mb-1" for="brandName">Tên thương hiệu</label>
                    <input id="brandName" name="name" type="text" required placeholder="Apple, Lenovo, ASUS..."
                           class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>
                <div class="sm:col-span-4">
                    <label class="block text-xs font-semibold text-on-surface mb-1" for="brandSlug">Slug (tùy chọn)</label>
                    <input id="brandSlug" name="slug" type="text" placeholder="apple"
                           class="w-full h-9 px-3 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>
                <div class="sm:col-span-3">
                    <button type="submit"
                            class="w-full h-9 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold border-0">
                        + Thêm
                    </button>
                </div>
            </form>

            <div class="overflow-x-auto">
                <table class="w-full text-left text-xs mb-0">
                    <thead>
                    <tr class="bg-surface-container text-on-surface-variant font-label text-[11px] uppercase tracking-wider font-semibold">
                        <th class="py-2.5 px-3">Slug</th>
                        <th class="py-2.5 px-3">Thương hiệu</th>
                        <th class="py-2.5 px-3">Trạng thái</th>
                        <th class="py-2.5 px-3 text-right">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-surface-container-low">
                    <c:forEach var="br" items="${brands}">
                        <tr>
                            <td class="py-2.5 px-3 font-mono text-[11px] text-primary"><c:out value="${br.slug}"/></td>
                            <td class="py-2.5 px-3 font-semibold text-on-surface"><c:out value="${br.name}"/></td>
                            <td class="py-2.5 px-3">
                                <span class="inline-flex px-2 py-0.5 rounded-full text-[10px] font-semibold ${br.active ? 'bg-tertiary-fixed/40 text-tertiary' : 'bg-error-container text-on-error-container'}">
                                    <c:out value="${br.active ? 'Hiển thị' : 'Đã ẩn'}"/>
                                </span>
                            </td>
                            <td class="py-2.5 px-3 text-right">
                                <form action="${pageContext.request.contextPath}/admin/catalog/brands/${br.id}/delete" method="post" class="inline">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <button type="submit" class="px-2.5 py-1 rounded text-[11px] font-semibold bg-surface-container hover:bg-error-container hover:text-on-error-container text-on-surface-variant border-0">
                                        Xóa / Ẩn
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </div>

    <!-- Products & Variants Table -->
    <section class="rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high overflow-hidden flex flex-col">
        <div class="p-5 border-b border-surface-container flex items-center justify-between">
            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Danh sách Sản phẩm &amp; Biến thể SKU</h2>
            <span class="text-xs font-mono text-on-surface-variant">Tổng: <c:out value="${not empty products ? products.size() : 0}"/></span>
        </div>

        <div class="overflow-x-auto">
            <table class="w-full text-left text-xs mb-0">
                <thead>
                <tr class="bg-surface-container text-on-surface-variant font-label text-[11px] uppercase tracking-wider font-semibold">
                    <th class="py-3 px-4 pl-6">Sản phẩm</th>
                    <th class="py-3 px-4">Danh mục / Hãng</th>
                    <th class="py-3 px-4">Các biến thể SKU</th>
                    <th class="py-3 px-4">Trạng thái</th>
                    <th class="py-3 px-4 pr-6 text-right">Thao tác</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-surface-container-low">
                <c:forEach var="p" items="${products}">
                    <tr class="hover:bg-surface-container-low/60 transition-colors">
                        <td class="py-3.5 px-4 pl-6">
                            <div class="flex items-center gap-3">
                                <c:if test="${not empty p.thumbnailUrl}">
                                    <img src="<c:out value='${p.thumbnailUrl}'/>" alt="<c:out value='${p.name}'/>"
                                         class="w-11 h-11 rounded-lg object-cover border border-surface-container-high shrink-0"/>
                                </c:if>
                                <div>
                                    <div class="font-headline font-bold text-on-surface"><c:out value="${p.name}"/></div>
                                    <div class="text-[11px] font-mono text-on-surface-variant">/<c:out value="${p.slug}"/></div>
                                </div>
                            </div>
                        </td>
                        <td class="py-3.5 px-4">
                            <div class="font-semibold text-on-surface"><c:out value="${p.category.name}"/></div>
                            <div class="text-[11px] text-primary font-mono"><c:out value="${p.brand.name}"/></div>
                        </td>
                        <td class="py-3.5 px-4">
                            <div class="flex flex-wrap gap-1.5">
                                <c:forEach var="v" items="${p.variants}">
                                    <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-surface-container text-[11px] font-mono text-on-surface">
                                        <strong><c:out value="${v.sku}"/></strong>
                                        <span>· <fmt:formatNumber value="${v.price}" type="number" groupingUsed="true"/>₫</span>
                                    </span>
                                </c:forEach>
                            </div>
                        </td>
                        <td class="py-3.5 px-4">
                            <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-medium ${p.active ? 'bg-tertiary-fixed/40 text-tertiary' : 'bg-error-container text-on-error-container'}">
                                <c:out value="${p.active ? 'Đang bán' : 'Đã ẩn'}"/>
                            </span>
                        </td>
                        <td class="py-3.5 px-4 pr-6 text-right space-x-1.5">
                            <a href="${pageContext.request.contextPath}/admin/catalog/${p.id}/edit"
                               class="inline-flex items-center px-3 py-1.5 rounded-lg text-[11px] font-semibold bg-primary-fixed text-primary text-decoration-none">
                                Sửa &amp; SKU
                            </a>
                            <form action="${pageContext.request.contextPath}/admin/catalog/${p.id}/toggle" method="post" class="inline">
                                <c:if test="${not empty _csrf}">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                </c:if>
                                <button type="submit"
                                        class="px-3 py-1.5 rounded-lg text-[11px] font-semibold bg-surface-container hover:bg-error-container hover:text-on-error-container text-on-surface-variant border-0">
                                    <c:out value="${p.active ? 'Ẩn' : 'Hiện'}"/>
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </section>
</div>
</body>
</html>
