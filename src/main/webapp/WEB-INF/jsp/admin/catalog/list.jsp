<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Danh mục &amp; Sản phẩm SKU - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Danh mục, Thương hiệu &amp; Sản phẩm SKU</h1>
            <p class="text-xs text-on-surface-variant mb-0">Sản phẩm mới có tồn kho bằng 0 tại mọi chi nhánh. Nhập số thật ở mục Tồn kho.</p>
        </div>
        <div class="max-w-full overflow-x-auto pb-0.5">
            <div class="ux u039" data-filter-target=".cat-admin-pane" data-filter-attr="pane">
                <div class="u039-tabs" role="tablist" aria-label="Phân khu danh mục">
                    <span class="u039-pill" aria-hidden="true"></span>
                    <button class="u039-tab" type="button" role="tab" aria-selected="${empty activeTab || activeTab == 'SKU'}" data-filter-value="SKU">Sản phẩm (${not empty totalProducts ? totalProducts : fn:length(products)})</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="${activeTab == 'VARIANT'}" data-filter-value="VARIANT">Biến thể SKU (${fn:length(variants)})</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="${activeTab == 'CATEGORY'}" data-filter-value="CATEGORY">Danh mục (${fn:length(categories)})</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="${activeTab == 'BRAND'}" data-filter-value="BRAND">Thương hiệu (${fn:length(brands)})</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Pane 1: Products + Create Product Modal Button -->
    <div class="cat-admin-pane space-y-4" data-pane="SKU" ${not empty activeTab && activeTab != 'SKU' ? 'hidden' : ''}>
        <div class="flex items-center justify-between gap-3 flex-wrap">
            <p class="text-xs text-on-surface-variant mb-0">Bấm <strong>Thông số</strong> ở từng dòng để chỉnh sửa cấu hình chi tiết bằng giao diện trực quan.</p>
            <button type="button" id="open-create-product-btn"
                    class="h-10 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold inline-flex items-center gap-1.5 border-0 shadow-sm shrink-0"
                    style="cursor:pointer;">
                <span class="material-symbols-outlined text-[18px]" aria-hidden="true">add_circle</span>
                <span>Thêm sản phẩm</span>
            </button>
        </div>
        <div class="w-full rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden shadow-sm">
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse min-w-[660px] text-xs">
                    <thead>
                    <tr class="border-b border-outline-variant/60 bg-surface-container-low/60 text-on-surface-variant">
                        <th class="py-3 px-4 font-semibold">SKU</th>
                        <th class="py-3 px-4 font-semibold">Sản phẩm</th>
                        <th class="py-3 px-4 font-semibold">Danh mục / Hãng</th>
                        <th class="py-3 px-4 font-semibold text-right">Giá bán</th>
                        <th class="py-3 px-4 font-semibold text-right">Tồn / Trạng thái</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                    <c:forEach var="p" items="${not empty pagedProducts ? pagedProducts : products}">
                        <tr class="hover:bg-surface-container-low/40">
                            <td class="py-3 px-4 font-mono font-bold text-primary"><c:out value="${p.sku}"/></td>
                            <td class="py-3 px-4">
                                <div class="flex items-center gap-2.5">
                                    <img src="<c:out value='${p.imageUrl}'/>" alt="" class="w-9 h-9 rounded-lg object-contain p-0.5 bg-white border border-outline-variant/50 shrink-0"/>
                                    <span class="font-semibold text-on-surface"><c:out value="${p.name}"/></span>
                                </div>
                            </td>
                            <td class="py-3 px-4 text-on-surface-variant"><c:out value="${p.category.name}"/> · <c:out value="${p.brand.name}"/></td>
                            <td class="py-3 px-4 text-right font-mono font-semibold text-on-surface"><c:out value="${p.priceFormatted}"/></td>
                            <td class="py-3 px-4 text-right">
                                <div class="inline-flex items-center gap-1.5">
                                    <span class="px-2 py-0.5 rounded-full tc-mint-pill font-mono font-bold">${not empty stockByProduct[p.id] ? stockByProduct[p.id] : 0}</span>
                                    <button type="button"
                                            class="js-edit-product-specs px-2 py-0.5 rounded-lg border border-outline-variant text-[11px] bg-surface text-on-surface-variant hover:text-primary"
                                            data-id="${p.id}"
                                            data-sku="<c:out value='${p.sku}'/>"
                                            data-name="<c:out value='${p.name}'/>"
                                            data-category="<c:out value='${p.category.name}'/>"
                                            data-specs="<c:out value='${p.specsJson}'/>">
                                        Thông số
                                    </button>
                                    <form action="${ctx}/admin/catalog/products/${p.id}/toggle" method="post" class="inline m-0">
                                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                        <button type="submit" class="px-2 py-0.5 rounded-lg border border-outline-variant text-[11px] bg-surface text-on-surface-variant hover:text-primary">
                                            ${p.active ? 'Đang bán' : 'Đang ẩn'}
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${catalogTotalPages > 1}">
                <nav aria-label="Phân trang danh sách sản phẩm" class="flex items-center justify-between gap-3 px-4 py-3 border-t border-outline-variant/60 bg-surface-container-low/40 text-xs">
                    <span class="text-on-surface-variant">Trang <strong class="font-mono text-on-surface">${catalogPage}</strong> / <strong class="font-mono text-on-surface">${catalogTotalPages}</strong> (${totalProducts} sản phẩm)</span>
                    <div class="inline-flex items-center gap-1.5">
                        <c:if test="${catalogPage > 1}">
                            <a href="${ctx}/admin/catalog?tab=SKU&amp;page=${catalogPage - 1}" class="px-3 py-1.5 rounded-lg border border-outline-variant bg-surface text-on-surface hover:border-primary text-decoration-none font-semibold">← Trước</a>
                        </c:if>
                        <c:if test="${catalogPage < catalogTotalPages}">
                            <a href="${ctx}/admin/catalog?tab=SKU&amp;page=${catalogPage + 1}" class="px-3 py-1.5 rounded-lg border border-outline-variant bg-surface text-on-surface hover:border-primary text-decoration-none font-semibold">Sau →</a>
                        </c:if>
                    </div>
                </nav>
            </c:if>
        </div>
    </div>

    <!-- Pane 1B: Product Variants (Multi-SKU + JSON specs) -->
    <div class="cat-admin-pane grid grid-cols-1 xl:grid-cols-12 gap-6 items-start" data-pane="VARIANT" ${activeTab != 'VARIANT' ? 'hidden' : ''}>
        <div class="xl:col-span-8 rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden shadow-sm">
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse min-w-[680px] text-xs">
                    <thead>
                    <tr class="border-b border-outline-variant/60 bg-surface-container-low/60 text-on-surface-variant">
                        <th class="py-3 px-4 font-semibold">SKU biến thể</th>
                        <th class="py-3 px-4 font-semibold">Sản phẩm</th>
                        <th class="py-3 px-4 font-semibold">Màu / Cấu hình</th>
                        <th class="py-3 px-4 font-semibold text-right">Giá bán</th>
                        <th class="py-3 px-4 font-semibold text-right">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                    <c:forEach var="v" items="${variants}">
                        <tr class="hover:bg-surface-container-low/40">
                            <td class="py-3 px-4 font-mono font-bold text-primary"><c:out value="${v.sku}"/></td>
                            <td class="py-3 px-4 font-semibold text-on-surface"><c:out value="${v.product.name}"/></td>
                            <td class="py-3 px-4">
                                <div class="text-on-surface font-medium"><c:out value="${v.color}"/> · <c:out value="${v.storage}"/></div>
                                <div class="text-[11px] text-on-surface-variant font-mono truncate max-w-[220px]"><c:out value="${v.specsJson}"/></div>
                            </td>
                            <td class="py-3 px-4 text-right font-mono font-semibold text-on-surface"><c:out value="${v.priceFormatted}"/></td>
                            <td class="py-3 px-4 text-right">
                                <div class="inline-flex items-center gap-1.5">
                                    <form action="${ctx}/admin/catalog/variants/${v.id}/toggle" method="post" class="inline m-0">
                                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                        <button type="submit" class="px-2 py-0.5 rounded-lg border border-outline-variant text-[11px] bg-surface text-on-surface-variant hover:text-primary">
                                            ${v.active ? 'Đang bán' : 'Đang ẩn'}
                                        </button>
                                    </form>
                                    <form action="${ctx}/admin/catalog/variants/${v.id}/delete" method="post" class="inline m-0">
                                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                        <button type="submit" class="px-2 py-0.5 rounded-lg border border-outline-variant text-[11px] bg-surface text-error hover:bg-error-container">
                                            Xóa
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty variants}">
                        <tr><td colspan="5" class="py-6 px-4 text-center text-on-surface-variant">Chưa có biến thể nào.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
            <c:if test="${catalogTotalPages > 1}">
                <nav aria-label="Phân trang danh sách sản phẩm" class="flex items-center justify-between gap-3 px-4 py-3 border-t border-outline-variant/60 bg-surface-container-low/40 text-xs">
                    <span class="text-on-surface-variant">Trang <strong class="font-mono text-on-surface">${catalogPage}</strong> / <strong class="font-mono text-on-surface">${catalogTotalPages}</strong> (${totalProducts} sản phẩm)</span>
                    <div class="inline-flex items-center gap-1.5">
                        <c:if test="${catalogPage > 1}">
                            <a href="${ctx}/admin/catalog?tab=SKU&amp;page=${catalogPage - 1}" class="px-3 py-1.5 rounded-lg border border-outline-variant bg-surface text-on-surface hover:border-primary text-decoration-none font-semibold">← Trước</a>
                        </c:if>
                        <c:if test="${catalogPage < catalogTotalPages}">
                            <a href="${ctx}/admin/catalog?tab=SKU&amp;page=${catalogPage + 1}" class="px-3 py-1.5 rounded-lg border border-outline-variant bg-surface text-on-surface hover:border-primary text-decoration-none font-semibold">Sau →</a>
                        </c:if>
                    </div>
                </nav>
            </c:if>
        </div>

        <aside class="xl:col-span-4 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 shadow-sm">
            <h2 class="text-sm font-headline font-bold text-on-surface mb-4">Thêm biến thể SKU mới</h2>
            <form action="${ctx}/admin/catalog/variants" method="post" enctype="multipart/form-data" class="space-y-3 text-xs m-0">
                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                <div>
                    <label for="var-product" class="block font-semibold mb-1">Sản phẩm gốc</label>
                    <select id="var-product" name="productId" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                        <c:forEach var="p" items="${products}"><option value="${p.id}"><c:out value="${p.name}"/> (<c:out value="${p.sku}"/>)</option></c:forEach>
                    </select>
                </div>
                <div><label for="var-sku" class="block font-semibold mb-1">Mã SKU biến thể</label><input id="var-sku" name="sku" type="text" required placeholder="VD: MBP14-M4-SB-1TB" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono uppercase text-on-surface"></div>
                <div class="grid grid-cols-2 gap-2.5">
                    <div><label for="var-color" class="block font-semibold mb-1">Màu sắc</label><input id="var-color" name="color" type="text" required placeholder="Space Black" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface"></div>
                    <div><label for="var-storage" class="block font-semibold mb-1">Cấu hình / Dung lượng</label><input id="var-storage" name="storage" type="text" required placeholder="24GB / 1TB" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface"></div>
                </div>
                <div><label for="var-price" class="block font-semibold mb-1">Giá bán (VNĐ)</label><input id="var-price" name="price" type="number" required min="100000" max="10000000000" step="1000" value="38990000" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface"></div>
                <div>
                    <label for="var-specs" class="block font-semibold mb-1">Thông số kỹ thuật (JSON)</label>
                    <input id="var-specs" name="specsJson" type="text" placeholder='{"ram":"24GB","ssd":"1TB"}' class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface">
                </div>
                <div>
                    <label for="var-image-file" class="block font-semibold mb-1">Ảnh biến thể (tùy chọn)</label>
                    <input id="var-image-file" name="imageFile" type="file" accept="image/jpeg,image/png,image/webp" data-media-guard="true" class="w-full text-[11px] text-on-surface-variant file:mr-2 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:bg-primary-fixed file:text-primary file:font-semibold">
                </div>
                <button type="submit" class="w-full h-10 rounded-xl bg-primary hover:bg-primary-container text-white font-semibold border-0">Lưu biến thể SKU</button>
            </form>
        </aside>
    </div>

    <!-- Pane 2: Categories -->
    <div class="cat-admin-pane grid grid-cols-1 lg:grid-cols-12 gap-6 items-start" data-pane="CATEGORY" ${activeTab != 'CATEGORY' ? 'hidden' : ''}>
        <div class="lg:col-span-8 grid grid-cols-1 sm:grid-cols-2 gap-4">
            <c:forEach var="cat" items="${categories}">
                <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-4 flex items-center gap-3">
                    <span class="w-10 h-10 rounded-xl bg-primary-fixed text-primary inline-flex items-center justify-center"><span class="material-symbols-outlined"><c:out value="${cat.icon}"/></span></span>
                    <div><div class="text-sm font-headline font-bold text-on-surface"><c:out value="${cat.name}"/></div><div class="text-xs text-on-surface-variant"><c:out value="${cat.subtitle}"/></div></div>
                </div>
            </c:forEach>
        </div>
        <form action="${ctx}/admin/catalog/categories" method="post" class="lg:col-span-4 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-3 text-xs m-0">
            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
            <h2 class="text-sm font-headline font-bold text-on-surface mb-1">Thêm danh mục mới</h2>
            <label for="new-cat-name" class="sr-only">Tên danh mục mới</label>
            <input id="new-cat-name" name="name" type="text" required aria-label="Tên danh mục mới" placeholder="Tên danh mục (VD: Máy tính bảng)" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
            <label for="new-cat-sub" class="sr-only">Mô tả danh mục</label>
            <input id="new-cat-sub" name="subtitle" type="text" aria-label="Mô tả danh mục" placeholder="Mô tả ngắn (VD: iPad, Galaxy Tab)" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
            <button type="submit" class="w-full h-9 rounded-xl bg-primary text-white font-semibold border-0">Thêm danh mục</button>
        </form>
    </div>

    <!-- Pane 3: Brands -->
    <div class="cat-admin-pane grid grid-cols-1 lg:grid-cols-12 gap-6 items-start" data-pane="BRAND" ${activeTab != 'BRAND' ? 'hidden' : ''}>
        <div class="lg:col-span-8 grid grid-cols-2 sm:grid-cols-3 gap-4">
            <c:forEach var="b" items="${brands}">
                <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-4 space-y-1">
                    <div class="text-sm font-headline font-bold text-primary"><c:out value="${b.name}"/></div>
                    <div class="text-[11px] text-on-surface-variant"><c:out value="${b.description}"/></div>
                </div>
            </c:forEach>
        </div>
        <form action="${ctx}/admin/catalog/brands" method="post" class="lg:col-span-4 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-3 text-xs m-0">
            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
            <h2 class="text-sm font-headline font-bold text-on-surface mb-1">Thêm thương hiệu mới</h2>
            <label for="new-brand-name" class="sr-only">Tên thương hiệu mới</label>
            <input id="new-brand-name" name="name" type="text" required aria-label="Tên thương hiệu mới" placeholder="Tên hãng (VD: MSI, LG)" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
            <label for="new-brand-desc" class="sr-only">Mô tả thương hiệu</label>
            <input id="new-brand-desc" name="description" type="text" aria-label="Mô tả thương hiệu" placeholder="Mô tả ngắn" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
            <button type="submit" class="w-full h-9 rounded-xl bg-primary text-white font-semibold border-0">Thêm thương hiệu</button>
        </form>
    </div>
    <!-- Modal tạo sản phẩm & trình chỉnh sửa thông số kỹ thuật trực quan (không cần gõ JSON) -->
    <style>
        .tc-admin-specs-overlay {
            position: fixed;
            inset: 0;
            margin: 0 !important;
            z-index: 9999;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 16px;
            background: rgba(15, 23, 42, 0.55);
            backdrop-filter: blur(2px);
        }
        .tc-admin-specs-overlay.is-open { display: flex; }
        .tc-admin-specs-dialog {
            width: 100%;
            max-width: 860px;
            max-height: 90vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            background: var(--tc-surface, #ffffff);
            border-radius: 16px;
            box-shadow: 0 24px 48px -12px rgba(15, 23, 42, 0.35);
        }
        .tc-spec-group-card {
            border: 1px solid var(--tc-border-strong, #cbd5e1);
            border-radius: 12px;
            padding: 12px;
            background: var(--tc-surface-subtle, #f8fafc);
        }
        :root[data-theme="dark"] .tc-spec-group-card,
        html.dark .tc-spec-group-card {
            background: rgba(15, 23, 42, 0.45);
            border-color: #334155;
        }
        .tc-spec-item-row {
            display: grid;
            grid-template-columns: minmax(140px, 1fr) minmax(180px, 1.4fr) auto;
            gap: 8px;
            align-items: start;
        }
        @media (max-width: 640px) {
            .tc-spec-item-row {
                grid-template-columns: 1fr;
            }
        }
    </style>

    <!-- Modal 1: Thêm sản phẩm SKU mới -->
    <div id="admin-create-product-modal" role="dialog" aria-modal="true" aria-labelledby="admin-create-prod-title"
         class="tc-admin-specs-overlay">
        <div class="tc-admin-specs-dialog border border-outline-variant">
            <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
                <div class="min-w-0">
                    <h2 id="admin-create-prod-title" class="text-base font-headline font-bold text-on-surface mb-0">Thêm sản phẩm SKU mới</h2>
                    <p class="text-xs text-on-surface-variant mb-0">Điền thông tin cơ bản và chọn hoặc nhập tay từng mục thông số kỹ thuật.</p>
                </div>
                <button type="button" id="admin-create-prod-close" data-close-modal="admin-create-product-modal" aria-label="Đóng hộp thoại thêm sản phẩm"
                        class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                        style="cursor:pointer;">×</button>
            </div>
            <form id="admin-create-product-form" action="${ctx}/admin/catalog/products" method="post" enctype="multipart/form-data"
                  class="p-5 space-y-4 text-xs m-0 overflow-y-auto">
                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                <input type="hidden" id="create-specs-json-hidden" name="specsJson" value="[]"/>

                <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
                    <div>
                        <label for="cat-prod-sku" class="block font-semibold mb-1">Mã SKU *</label>
                        <input id="cat-prod-sku" name="sku" type="text" required placeholder="VD: IPAD-M4-256" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono uppercase text-on-surface">
                    </div>
                    <div class="sm:col-span-2">
                        <label for="cat-prod-name" class="block font-semibold mb-1">Tên sản phẩm *</label>
                        <input id="cat-prod-name" name="name" type="text" required placeholder="iPad Pro M4 11 inch 256GB" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
                    </div>
                    <div>
                        <label for="cat-prod-category" class="block font-semibold mb-1">Danh mục *</label>
                        <select id="cat-prod-category" name="categoryId" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                            <c:forEach var="cat" items="${categories}"><option value="${cat.id}" data-cat-name="<c:out value='${cat.name}'/>"><c:out value="${cat.name}"/></option></c:forEach>
                        </select>
                    </div>
                    <div>
                        <label for="cat-prod-brand" class="block font-semibold mb-1">Thương hiệu *</label>
                        <select id="cat-prod-brand" name="brandId" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                            <c:forEach var="b" items="${brands}"><option value="${b.id}"><c:out value="${b.name}"/></option></c:forEach>
                        </select>
                    </div>
                    <div>
                        <label for="cat-prod-price" class="block font-semibold mb-1">Giá bán (VNĐ) *</label>
                        <input id="cat-prod-price" name="price" type="number" required min="100000" max="10000000000" step="1000" value="25990000" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface">
                    </div>
                    <div class="sm:col-span-2">
                        <label for="cat-prod-spec" class="block font-semibold mb-1">Thông số nổi bật</label>
                        <input id="cat-prod-spec" name="specCpu" type="text" placeholder="Chip Apple M4 · OLED Ultra Retina" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
                    </div>
                    <div>
                        <label for="cat-prod-image-file" class="block font-semibold mb-1">Ảnh sản phẩm (JPG/PNG/WEBP ≤ 5MB)</label>
                        <input id="cat-prod-image-file" name="imageFile" type="file" accept="image/jpeg,image/png,image/webp" data-media-guard="true" class="w-full text-[11px] text-on-surface-variant file:mr-2 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:bg-primary-fixed file:text-primary file:font-semibold">
                    </div>
                </div>

                <div class="pt-3 border-t border-outline-variant/60 space-y-3">
                    <div class="flex items-center justify-between gap-2 flex-wrap">
                        <h3 class="text-sm font-headline font-bold text-on-surface mb-0">Bảng thông số kỹ thuật chi tiết</h3>
                        <button type="button" id="create-add-spec-group-btn"
                                class="h-8 px-3 rounded-lg border border-primary text-primary bg-transparent hover:bg-primary-fixed text-[11px] font-semibold"
                                style="cursor:pointer;">+ Thêm nhóm thông số</button>
                    </div>
                    <div id="create-specs-builder" class="space-y-3"></div>
                </div>

                <div class="flex justify-end gap-2 pt-3 border-t border-outline-variant/60">
                    <button type="button" id="admin-create-prod-cancel" class="h-9 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Hủy</button>
                    <button type="submit" class="h-9 px-5 rounded-xl bg-primary hover:bg-primary-container text-white font-semibold border-0" style="cursor:pointer;">Lưu sản phẩm vào DB</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal 2: Chỉnh sửa thông số kỹ thuật sản phẩm hiện có (giao diện trực quan) -->
    <div id="admin-product-specs-modal" role="dialog" aria-modal="true" aria-labelledby="admin-specs-modal-title"
         class="tc-admin-specs-overlay">
        <div class="tc-admin-specs-dialog border border-outline-variant">
            <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
                <div class="min-w-0">
                    <h2 id="admin-specs-modal-title" class="text-base font-headline font-bold text-on-surface mb-0">Chỉnh sửa thông số kỹ thuật</h2>
                    <p id="admin-specs-modal-subtitle" class="text-xs text-on-surface-variant truncate mb-0"></p>
                </div>
                <button type="button" id="admin-specs-close-btn" data-close-modal="admin-product-specs-modal" aria-label="Đóng hộp thoại chỉnh sửa thông số"
                        class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                        style="cursor:pointer;">×</button>
            </div>
            <form id="admin-product-specs-form" data-ctx="${ctx}" method="post" class="p-5 space-y-3 text-xs m-0 overflow-y-auto">
                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                <input type="hidden" id="admin-specs-json-input" name="specsJson" value="[]"/>
                <div class="flex items-center justify-between gap-2 flex-wrap">
                    <span class="text-on-surface-variant">Chọn nhanh giá trị gợi ý hoặc chọn <strong>Nhập tay…</strong> để tự điền. Bỏ trống giá trị nếu không dùng.</span>
                    <button type="button" id="edit-add-spec-group-btn"
                            class="h-8 px-3 rounded-lg border border-primary text-primary bg-transparent hover:bg-primary-fixed text-[11px] font-semibold"
                            style="cursor:pointer;">+ Thêm nhóm thông số</button>
                </div>
                <div id="edit-specs-builder" class="space-y-3"></div>
                <div class="flex justify-end gap-2 pt-3 border-t border-outline-variant/60">
                    <button type="button" id="admin-specs-cancel-btn" data-close-modal="admin-product-specs-modal" class="h-9 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Hủy</button>
                    <button type="submit" class="h-9 px-5 rounded-xl bg-primary hover:bg-primary-container text-white font-semibold border-0" style="cursor:pointer;">Lưu thông số</button>
                </div>
            </form>
        </div>
    </div>
</div>
</body>
</html>
