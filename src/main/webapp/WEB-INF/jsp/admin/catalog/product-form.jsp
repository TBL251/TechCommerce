<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title><c:out value="${not empty product ? 'Cập nhật sản phẩm & SKU' : 'Thêm sản phẩm mới'}"/> - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <!-- Breadcrumb & Title -->
    <div class="flex items-center justify-between">
        <div>
            <a href="${pageContext.request.contextPath}/admin/catalog"
               class="inline-flex items-center gap-1 text-xs font-semibold text-primary-container hover:text-primary text-decoration-none mb-1">
                <span class="material-symbols-outlined text-[16px]">arrow_back</span>
                <span>Quay lại Danh mục &amp; Sản phẩm</span>
            </a>
            <h1 class="text-2xl font-headline font-bold text-on-surface tracking-tight mb-0">
                <c:out value="${not empty product ? 'Cập nhật sản phẩm: '.concat(product.name) : 'Thêm sản phẩm phần cứng mới'}"/>
            </h1>
        </div>
        <c:if test="${not empty product}">
            <a href="${pageContext.request.contextPath}/products/${product.slug}" target="_blank"
               class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-surface-container hover:bg-surface-container-high text-xs font-semibold text-on-surface text-decoration-none">
                <span>Xem trên trang bán hàng</span>
                <span class="material-symbols-outlined text-[16px]">open_in_new</span>
            </a>
        </c:if>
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

    <!-- Main Product Form -->
    <section class="p-6 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high">
        <c:set var="formAction" value="${not empty product ? '/admin/catalog/'.concat(product.id) : '/admin/catalog/products'}"/>
        <form action="${pageContext.request.contextPath}${formAction}" method="post" enctype="multipart/form-data" class="space-y-4">
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>

            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-12 gap-4">
                <div class="lg:col-span-5">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodName">Tên sản phẩm</label>
                    <input id="prodName" name="name" type="text" required
                           value="<c:out value='${product.name}'/>"
                           placeholder="MacBook Pro 14 M3 Pro 18GB 512GB"
                           class="w-full h-10 px-3.5 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-3">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodSlug">Slug URL (để trống tự sinh)</label>
                    <input id="prodSlug" name="slug" type="text"
                           value="<c:out value='${product.slug}'/>"
                           placeholder="macbook-pro-14-m3-pro"
                           class="w-full h-10 px-3.5 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-2">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodCategory">Danh mục</label>
                    <select id="prodCategory" name="categoryId" required
                            class="w-full h-10 px-3 text-xs rounded-lg bg-surface-container-low text-on-surface border-0">
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${not empty product and product.category.id == cat.id ? 'selected' : ''}>
                                <c:out value="${cat.name}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="lg:col-span-2">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodBrand">Thương hiệu</label>
                    <select id="prodBrand" name="brandId" required
                            class="w-full h-10 px-3 text-xs rounded-lg bg-surface-container-low text-on-surface border-0">
                        <c:forEach var="br" items="${brands}">
                            <option value="${br.id}" ${not empty product and product.brand.id == br.id ? 'selected' : ''}>
                                <c:out value="${br.name}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="lg:col-span-8">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodShortDesc">Mô tả tóm tắt</label>
                    <input id="prodShortDesc" name="shortDescription" type="text"
                           value="<c:out value='${product.shortDescription}'/>"
                           placeholder="Chip Apple M3 Pro 11-core CPU, màn hình Liquid Retina XDR 120Hz"
                           class="w-full h-10 px-3.5 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-4">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodThumb">Ảnh đại diện (JPG/PNG/WEBP ≤ 5MB)</label>
                    <input id="prodThumb" name="thumbnailFile" type="file" accept="image/jpeg,image/png,image/webp"
                           class="w-full h-10 px-3 py-1.5 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"/>
                </div>

                <div class="lg:col-span-6">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodDesc">Bài viết mô tả chi tiết</label>
                    <textarea id="prodDesc" name="description" rows="4"
                              placeholder="Mô tả chi tiết tính năng, bảo hành chính hãng..."
                              class="w-full p-3.5 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"><c:out value="${product.description}"/></textarea>
                </div>
                <div class="lg:col-span-6">
                    <label class="block text-xs font-semibold text-on-surface mb-1.5" for="prodSpecs">Thông số kỹ thuật JSON (specs_json)</label>
                    <textarea id="prodSpecs" name="specsJson" rows="4"
                              placeholder='{"CPU":"Apple M3 Pro","RAM":"18GB Unified","SSD":"512GB NVMe","Màn hình":"14.2 inch Liquid Retina XDR"}'
                              class="w-full p-3.5 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"><c:out value="${not empty product.specsJson ? product.specsJson : '{}'}"/></textarea>
                </div>
            </div>

            <c:if test="${empty product}">
                <!-- Default Variant when creating a new product -->
                <div class="p-4 rounded-xl bg-surface-container-low border border-surface-container-high space-y-3">
                    <h3 class="text-xs font-headline font-bold text-on-surface uppercase tracking-wider mb-0">Biến thể SKU mặc định ban đầu</h3>
                    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-12 gap-3">
                        <div class="lg:col-span-2">
                            <label class="block text-[11px] font-semibold text-on-surface mb-1" for="defSku">Mã SKU</label>
                            <input id="defSku" name="defaultSku" type="text" required placeholder="MBP14-M3P-18-512"
                                   class="w-full h-9 px-3 text-xs font-mono rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                        </div>
                        <div class="lg:col-span-3">
                            <label class="block text-[11px] font-semibold text-on-surface mb-1" for="defVarName">Tên biến thể</label>
                            <input id="defVarName" name="defaultVariantName" type="text" required placeholder="18GB / 512GB / Space Black"
                                   class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                        </div>
                        <div class="lg:col-span-2">
                            <label class="block text-[11px] font-semibold text-on-surface mb-1" for="defColor">Màu sắc</label>
                            <input id="defColor" name="defaultColor" type="text" placeholder="Space Black"
                                   class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                        </div>
                        <div class="lg:col-span-2">
                            <label class="block text-[11px] font-semibold text-on-surface mb-1" for="defStorage">Dung lượng / Cấu hình</label>
                            <input id="defStorage" name="defaultStorage" type="text" placeholder="18GB/512GB"
                                   class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                        </div>
                        <div class="lg:col-span-3">
                            <label class="block text-[11px] font-semibold text-on-surface mb-1" for="defPrice">Giá bán (VNĐ)</label>
                            <input id="defPrice" name="defaultPrice" type="number" min="0" step="1000" required placeholder="49990000"
                                   class="w-full h-9 px-3 text-xs font-mono rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                        </div>
                    </div>
                </div>
            </c:if>

            <div class="flex items-center justify-between pt-2">
                <div class="flex items-center gap-4">
                    <label class="inline-flex items-center gap-2 text-xs font-semibold text-on-surface">
                        <input type="checkbox" name="featured" value="true" ${not empty product and product.featured ? 'checked' : ''}/>
                        <span>Sản phẩm nổi bật (Featured)</span>
                    </label>
                    <c:if test="${not empty product}">
                        <label class="inline-flex items-center gap-2 text-xs font-semibold text-on-surface">
                            <input type="checkbox" name="active" value="true" ${product.active ? 'checked' : ''}/>
                            <span>Đang kinh doanh</span>
                        </label>
                    </c:if>
                </div>

                <button type="submit"
                        class="px-5 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold shadow-sm border-0">
                    <c:out value="${not empty product ? 'Lưu cập nhật sản phẩm' : 'Tạo sản phẩm & SKU'}"/>
                </button>
            </div>
        </form>
    </section>

    <!-- Variants Management (Only when editing existing product) -->
    <c:if test="${not empty product}">
        <section class="p-6 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high space-y-4">
            <div class="flex items-center justify-between">
                <h2 class="text-base font-headline font-bold text-on-surface mb-0">Danh sách Biến thể SKU của sản phẩm</h2>
                <span class="text-xs font-mono text-on-surface-variant">Tổng SKU: <c:out value="${product.variants.size()}"/></span>
            </div>

            <!-- Add Variant Form -->
            <form action="${pageContext.request.contextPath}/admin/catalog/${product.id}/variants" method="post" enctype="multipart/form-data"
                  class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-12 gap-3 items-end p-4 rounded-xl bg-surface-container-low">
                <c:if test="${not empty _csrf}">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                </c:if>
                <div class="lg:col-span-2">
                    <label class="block text-[11px] font-semibold text-on-surface mb-1" for="varSku">Mã SKU</label>
                    <input id="varSku" name="sku" type="text" required placeholder="SKU-NEW-01"
                           class="w-full h-9 px-3 text-xs font-mono rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-3">
                    <label class="block text-[11px] font-semibold text-on-surface mb-1" for="varName">Tên biến thể</label>
                    <input id="varName" name="variantName" type="text" required placeholder="36GB / 1TB / Silver"
                           class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-2">
                    <label class="block text-[11px] font-semibold text-on-surface mb-1" for="varColor">Màu sắc</label>
                    <input id="varColor" name="color" type="text" placeholder="Silver"
                           class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-2">
                    <label class="block text-[11px] font-semibold text-on-surface mb-1" for="varStorage">Cấu hình</label>
                    <input id="varStorage" name="storage" type="text" placeholder="36GB/1TB"
                           class="w-full h-9 px-3 text-xs rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-2">
                    <label class="block text-[11px] font-semibold text-on-surface mb-1" for="varPrice">Giá bán (VNĐ)</label>
                    <input id="varPrice" name="price" type="number" min="0" step="1000" required placeholder="59990000"
                           class="w-full h-9 px-3 text-xs font-mono rounded-lg bg-surface-container-lowest text-on-surface border-0"/>
                </div>
                <div class="lg:col-span-1">
                    <button type="submit"
                            class="w-full h-9 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold border-0">
                        + SKU
                    </button>
                </div>
            </form>

            <div class="overflow-x-auto">
                <table class="w-full text-left text-xs mb-0">
                    <thead>
                    <tr class="bg-surface-container text-on-surface-variant font-label text-[11px] uppercase tracking-wider font-semibold">
                        <th class="py-2.5 px-3">Mã SKU</th>
                        <th class="py-2.5 px-3">Tên biến thể</th>
                        <th class="py-2.5 px-3">Màu / Dung lượng</th>
                        <th class="py-2.5 px-3">Giá bán (VNĐ)</th>
                        <th class="py-2.5 px-3 text-right">Cập nhật nhanh</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-surface-container-low">
                    <c:forEach var="v" items="${product.variants}">
                        <tr>
                            <td class="py-2.5 px-3 font-mono font-bold text-primary"><c:out value="${v.sku}"/></td>
                            <td class="py-2.5 px-3 font-semibold text-on-surface"><c:out value="${v.variantName}"/></td>
                            <td class="py-2.5 px-3 text-on-surface-variant">
                                <c:out value="${not empty v.color ? v.color : '—'}"/> / <c:out value="${not empty v.storage ? v.storage : '—'}"/>
                            </td>
                            <td class="py-2.5 px-3 font-mono font-semibold text-on-surface">
                                <fmt:formatNumber value="${v.price}" type="number" groupingUsed="true"/>₫
                            </td>
                            <td class="py-2.5 px-3 text-right">
                                <form action="${pageContext.request.contextPath}/admin/catalog/${product.id}/variants/${v.id}" method="post" class="inline-flex items-center gap-2">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <input type="number" name="price" value="${v.price}" min="0" step="1000"
                                           class="w-28 h-8 px-2 text-xs font-mono rounded bg-surface-container-low text-on-surface border-0"/>
                                    <input type="hidden" name="active" value="${v.active}"/>
                                    <button type="submit" class="px-2.5 h-8 rounded bg-primary-fixed text-primary text-[11px] font-semibold border-0">
                                        Lưu giá
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </c:if>
</div>
</body>
</html>
