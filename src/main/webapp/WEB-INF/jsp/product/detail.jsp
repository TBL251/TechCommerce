<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title><c:out value="${not empty product ? product.name : 'Chi tiết sản phẩm'}"/> - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Stitch 08 Product Detail Layout wired to Real DB Product, Branch Stock Matrix & Q&A -->
<div class="w-full max-w-7xl mx-auto px-4 sm:px-6 py-6 sm:py-8 space-y-8">
    <c:choose>
        <c:when test="${empty product}">
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-10 text-center">
                <p class="text-sm font-semibold text-on-surface">Không tìm thấy sản phẩm.</p>
                <a href="${ctx}/products" class="inline-flex px-4 py-2 rounded-xl bg-primary text-white text-xs font-semibold text-decoration-none">Về danh mục</a>
            </div>
        </c:when>
        <c:otherwise>
            <nav aria-label="Đường dẫn" class="flex items-center gap-2 text-xs text-on-surface-variant flex-wrap">
                <a href="${ctx}/" class="text-on-surface-variant hover:text-primary text-decoration-none">Trang chủ</a>
                <span>/</span>
                <a href="${ctx}/products?category=${product.category.slug}" class="text-on-surface-variant hover:text-primary text-decoration-none"><c:out value="${product.category.name}"/></a>
                <span>/</span>
                <span class="text-on-surface font-semibold"><c:out value="${product.name}"/></span>
            </nav>

            <!-- Top 12-Col Split -->
            <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
                <!-- Gallery (5 cols) -->
                <div class="lg:col-span-5 space-y-3">
                    <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-4 space-y-3">
                        <div class="flex items-center justify-between gap-2 flex-wrap text-xs">
                            <span class="px-2.5 py-0.5 rounded-full tc-mint-pill font-semibold"><c:out value="${product.badgeText}"/></span>
                            <!-- Lucian UX/UI Prompt #008 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#008 -->
                            <c:set var="shownSku" value="${not empty variants ? variants[0].sku : product.sku}"/>
                            <div id="detail-sku-copy" class="ux u008 is-sm" data-copy-value="<c:out value='${shownSku}'/>" data-copied-label="Đã sao chép SKU">
                                <div class="u008-box">
                                    <code class="u008-code"><em>SKU</em><span class="u008-cmd"><c:out value="${shownSku}"/></span></code>
                                    <button class="u008-btn" type="button" aria-label="Sao chép mã SKU">
                                        <svg class="u008-cp" viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11" height="11" rx="2.5"/><path d="M15.5 8.5V6.5a2 2 0 0 0-2-2h-7a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h2"/></svg>
                                        <svg class="u008-ok" viewBox="0 0 24 24" aria-hidden="true"><path d="M5.5 12.5l4.2 4.2L18.5 8"/></svg>
                                    </button>
                                    <span class="u008-tip" role="status"></span>
                                </div>
                            </div>
                        </div>
                        <div class="rounded-xl overflow-hidden bg-white aspect-[4/3] flex items-center justify-center">
                            <img id="detail-main-img" src="<c:out value='${product.imageUrl}'/>" alt="<c:out value='${product.name}'/>" width="600" height="450" class="w-full h-full object-cover"/>
                        </div>
                        <c:if test="${fn:length(product.galleryList) > 1}">
                            <div class="grid grid-cols-4 gap-2">
                                <c:forEach var="img" items="${product.galleryList}" varStatus="st">
                                    <button type="button" onclick="document.getElementById('detail-main-img').src='<c:out value="${img}"/>'"
                                            aria-label="Xem ảnh sản phẩm thứ ${st.count}"
                                            class="rounded-lg overflow-hidden border border-outline-variant hover:border-primary aspect-square p-0 bg-white">
                                        <img src="<c:out value='${img}'/>" alt="" width="120" height="120" class="w-full h-full object-cover" loading="lazy"/>
                                    </button>
                                </c:forEach>
                            </div>
                        </c:if>
                    </div>
                </div>

                <!-- Purchase Box + Real Branch Stock Matrix (7 cols) -->
                <div class="lg:col-span-7 rounded-2xl bg-surface-container-lowest border border-outline-variant p-6 space-y-5">
                    <div class="space-y-2">
                        <div class="flex items-center justify-between flex-wrap gap-2">
                            <span class="px-2.5 py-0.5 rounded-full tc-branch-chip text-xs font-semibold">
                                <c:out value="${product.brand.name}"/> · <c:out value="${product.category.name}"/>
                            </span>
                            <span class="inline-flex items-center gap-1 text-xs font-mono text-on-surface">
                                <span class="material-symbols-outlined text-[16px] text-amber-500">star</span>
                                <c:if test="${product.reviewCount > 0}"><strong><c:out value="${product.rating}"/></strong></c:if>
                                <span class="text-on-surface-variant"><c:out value="${product.reviewCount > 0 ? '('.concat(product.reviewCount).concat(' đánh giá)') : 'Chưa có đánh giá'}"/></span>
                            </span>
                        </div>
                        <h1 class="text-2xl font-headline font-bold text-on-surface leading-tight mb-0"><c:out value="${product.name}"/></h1>
                        <p class="text-xs text-on-surface-variant mb-0"><c:out value="${product.description}"/></p>
                    </div>

                    <div class="p-4 rounded-xl bg-surface-container-low flex flex-wrap items-baseline justify-between gap-3">
                        <div class="flex items-baseline gap-3">
                            <c:set var="initialPrice" value="${not empty variants ? variants[0].price : product.price}"/>
                            <span id="detail-price-display" class="font-mono text-2xl sm:text-3xl font-bold text-primary"><c:out value="${not empty variants ? variants[0].priceFormatted : product.priceFormatted}"/></span>
                            <span id="detail-original-price" data-original-price="${product.originalPrice}"
                                  class="font-mono text-sm text-on-surface-variant line-through"
                                  ${empty product.originalPrice || initialPrice >= product.originalPrice ? 'hidden' : ''}><c:out value="${product.originalPriceFormatted}"/></span>
                        </div>
                        <span class="text-xs font-semibold text-secondary">Hỗ trợ VNPay QR · COD · VAT</span>
                    </div>

                    <!-- Multi-SKU Product Variants Selector -->
                    <c:if test="${not empty variants}">
                        <div class="space-y-2">
                            <h2 class="text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-0">Phiên bản cấu hình / Màu sắc</h2>
                            <div class="grid grid-cols-1 sm:grid-cols-2 gap-2" id="variant-selector">
                                <c:forEach var="v" items="${variants}" varStatus="vst">
                                    <button type="button"
                                            class="variant-pill text-left rounded-xl border p-3 transition-colors bg-surface ${vst.first ? 'border-primary bg-primary-fixed/30' : 'border-outline-variant hover:border-primary'}"
                                            data-id="${v.id}"
                                            data-sku="<c:out value='${v.sku}'/>"
                                            data-price="<c:out value='${v.priceFormatted}'/>"
                                            data-price-raw="${v.price}"
                                            data-image="<c:out value='${v.imageUrl}'/>"
                                            data-specs="<c:out value='${v.specsJson}'/>"
                                            onclick="window.tcSelectVariant && window.tcSelectVariant(this)">
                                        <div class="flex items-center justify-between gap-2">
                                            <span class="text-xs font-semibold text-on-surface"><c:out value="${v.color}"/> · <c:out value="${v.storage}"/></span>
                                            <span class="font-mono text-xs font-bold text-primary"><c:out value="${v.priceFormatted}"/></span>
                                        </div>
                                        <div class="font-mono text-[11px] text-on-surface-variant mt-0.5"><c:out value="${v.sku}"/></div>
                                    </button>
                                </c:forEach>
                            </div>
                        </div>
                    </c:if>

                    <!-- Real Branch Inventory Matrix from DB -->
                    <div class="space-y-2.5">
                        <h2 class="text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-0">Tồn kho thực tế theo chi nhánh</h2>
                        <div class="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
                            <c:forEach var="inv" items="${branchStocks}">
                                <div class="rounded-xl border border-outline-variant p-3 flex items-center justify-between gap-2">
                                    <div class="min-w-0">
                                        <div class="font-mono text-xs font-bold text-on-surface"><c:out value="${inv.store.code}"/></div>
                                        <div class="text-[11px] text-on-surface-variant truncate"><c:out value="${inv.store.city}"/></div>
                                    </div>
                                    <span class="px-2.5 py-0.5 rounded-full ${inv.available > 0 ? 'tc-mint-pill' : 'bg-error-container text-on-error-container'} font-mono text-xs font-bold shrink-0">
                                        ${inv.available} máy
                                    </span>
                                </div>
                            </c:forEach>
                        </div>
                    </div>

                    <!-- Back-in-stock Email Alert (shown when any branch is out of stock) -->
                    <c:if test="${hasOutOfStockBranch}">
                        <div class="rounded-xl border border-outline-variant bg-surface-container-low/60 p-4 space-y-2.5">
                            <div class="flex items-center gap-2 text-xs font-bold text-on-surface">
                                <span class="material-symbols-outlined text-[18px] text-primary">notifications_active</span>
                                <span>Báo tôi khi chi nhánh nhập lại hàng</span>
                            </div>
                            <form action="${ctx}/products/${product.slug}/stock-alert" method="post" class="flex flex-col sm:flex-row gap-2 m-0">
                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                <label for="stock-alert-store" class="sr-only">Chọn chi nhánh hết hàng</label>
                                <select id="stock-alert-store" name="storeId" required class="h-9 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                                    <c:forEach var="inv" items="${branchStocks}">
                                        <c:if test="${inv.available <= 0}">
                                            <option value="${inv.store.id}"><c:out value="${inv.store.code}"/> - <c:out value="${inv.store.city}"/></option>
                                        </c:if>
                                    </c:forEach>
                                </select>
                                <label for="stock-alert-email" class="sr-only">Email nhận thông báo</label>
                                <input id="stock-alert-email" name="email" type="email" required
                                       value="<c:out value='${not empty currentUser ? currentUser.email : ""}'/>"
                                       placeholder="Nhập email nhận thông báo..."
                                       class="flex-1 h-9 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                                <button type="submit" class="h-9 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0">
                                    Đăng ký nhận tin
                                </button>
                            </form>
                        </div>
                    </c:if>

                    <!-- Real Add-to-Cart & Buy-Now Actions -->
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-1">
                        <form action="${ctx}/cart/add" method="post" class="m-0">
                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                            <input type="hidden" name="productId" value="${product.id}"/>
                            <c:if test="${not empty variants}"><input type="hidden" name="variantId" class="js-variant-id" autocomplete="off" value="${variants[0].id}"/></c:if>
                            <input type="hidden" name="buyNow" value="true"/>
                            <button type="submit" class="w-full h-11 rounded-xl bg-primary hover:bg-primary-container text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 border-0 shadow-sm transition-colors">
                                <span class="material-symbols-outlined text-[18px]">bolt</span>
                                <span>Đặt giữ máy · Nhận sau 15'</span>
                            </button>
                        </form>
                        <form action="${ctx}/cart/add" method="post" class="m-0">
                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                            <input type="hidden" name="productId" value="${product.id}"/>
                            <c:if test="${not empty variants}"><input type="hidden" name="variantId" class="js-variant-id" autocomplete="off" value="${variants[0].id}"/></c:if>
                            <button type="submit" class="w-full h-11 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 border-0 transition-colors">
                                <span class="material-symbols-outlined text-[18px] text-primary">add_shopping_cart</span>
                                <span>Thêm vào giỏ hàng</span>
                            </button>
                        </form>
                    </div>

                    <div class="flex flex-wrap items-center gap-4 pt-2 border-t border-outline-variant/50 text-xs">
                        <form action="${ctx}/compare/toggle" method="post" class="m-0">
                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                            <input type="hidden" name="productId" value="${product.id}"/>
                            <button type="submit" class="min-h-[32px] px-2.5 rounded-lg inline-flex items-center gap-1.5 text-on-surface-variant hover:text-primary hover:bg-surface-container-low border-0 bg-transparent transition-colors">
                                <span class="material-symbols-outlined text-[17px]">compare_arrows</span><span>So sánh cấu hình</span>
                            </button>
                        </form>
                        <!-- Lucian UX/UI Prompt #022 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#022 -->
                        <div class="ux u022 ${wishlisted ? 'is-on' : ''}" data-count="${wishlistCount}" data-product-id="${product.id}" data-toggle-url="${ctx}/wishlist/toggle">
                            <button class="u022-btn" type="button" aria-pressed="${wishlisted}" aria-label="Lưu vào danh sách yêu thích">
                                <span class="u022-ring" aria-hidden="true"></span>
                                <span class="u022-dot" style="--a:0deg;--c:#FF4D6D;--c2:#FFB26B" aria-hidden="true"><i></i><i></i></span>
                                <span class="u022-dot" style="--a:51deg;--c:#3B82F6;--c2:#FF7A93" aria-hidden="true"><i></i><i></i></span>
                                <span class="u022-dot" style="--a:103deg;--c:#FFB547;--c2:#14B8A6" aria-hidden="true"><i></i><i></i></span>
                                <span class="u022-dot" style="--a:154deg;--c:#FF4D6D;--c2:#3B82F6" aria-hidden="true"><i></i><i></i></span>
                                <span class="u022-dot" style="--a:206deg;--c:#14B8A6;--c2:#FFB547" aria-hidden="true"><i></i><i></i></span>
                                <span class="u022-dot" style="--a:257deg;--c:#FF7A93;--c2:#3B82F6" aria-hidden="true"><i></i><i></i></span>
                                <span class="u022-dot" style="--a:309deg;--c:#3B82F6;--c2:#FF4D6D" aria-hidden="true"><i></i><i></i></span>
                                <span class="u022-heart" aria-hidden="true">
                                    <svg viewBox="0 0 52 52">
                                        <defs><linearGradient id="u022-g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FF7A93"/><stop offset="1" stop-color="#F0264D"/></linearGradient></defs>
                                        <path class="u022-f" d="M26 45S5 33 5 18.5C5 11.6 10.4 7 16.4 7c4.3 0 7.6 2.3 9.6 5.6C28 9.3 31.3 7 35.6 7 41.6 7 47 11.6 47 18.5 47 33 26 45 26 45z"/>
                                        <path class="u022-o" d="M26 45S5 33 5 18.5C5 11.6 10.4 7 16.4 7c4.3 0 7.6 2.3 9.6 5.6C28 9.3 31.3 7 35.6 7 41.6 7 47 11.6 47 18.5 47 33 26 45 26 45z"/>
                                    </svg>
                                </span>
                            </button>
                            <p class="u022-meta"><span class="u022-roll" aria-live="polite"><span><c:out value="${wishlistCount}"/></span><span></span></span> yêu thích</p>
                        </div>
                        <div class="ml-auto flex items-center gap-3">
                            <a href="${ctx}/compare" class="text-xs font-semibold text-primary hover:underline text-decoration-none">Bảng so sánh</a>
                            <a href="${ctx}/wishlist" class="text-xs font-semibold text-primary hover:underline text-decoration-none">Yêu thích</a>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Stitch Screen 08 Bottom 2-Column Section: Specs (Left) + Stacked Reviews & Q&A (Right) -->
            <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
                <!-- LEFT COLUMN: Thông số kỹ thuật -->
                <div class="lg:col-span-5 rounded-2xl bg-surface-container-lowest border border-outline-variant p-6">
                    <h2 class="text-base font-headline font-bold text-on-surface mb-4">Thông số kỹ thuật</h2>
                    <dl class="divide-y divide-outline-variant/40 text-xs mb-0">
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Mã SKU</dt><dd id="detail-spec-sku" class="font-mono font-semibold text-on-surface mb-0"><c:out value="${shownSku}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Vi xử lý / Cảm biến</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specCpu}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Bộ nhớ / Lưu trữ</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specRamStorage}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Hiển thị / Thiết kế</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specDisplay}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Pin / Kết nối</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specExtra}"/></dd></div>
                    </dl>
                    <div id="variant-extra-specs" class="mt-3 pt-3 border-t border-outline-variant/40 text-xs space-y-1.5" hidden></div>
                </div>

                <!-- RIGHT COLUMN: Stacked Product Reviews Card + Product Q&A Card (Stitch Screen 08) -->
                <div class="lg:col-span-7 space-y-6">

                    <!-- 1. PRODUCT REVIEWS & STAR RATING DISTRIBUTION CARD -->
                    <section id="product-reviews" class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-6 space-y-4">
                        <div class="flex flex-wrap items-center justify-between gap-2">
                            <h2 class="text-base font-headline font-bold text-on-surface mb-0">
                                Đánh giá (<c:out value="${reviewSummary.averageFormatted()}"/>★ · <c:out value="${reviewSummary.totalCount()}"/> đánh giá đã mua)
                            </h2>
                            <span class="px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">Xác thực mua hàng</span>
                        </div>

                        <!-- Stitch Rating Summary & 5★-1★ Distribution Box -->
                        <div class="rounded-xl bg-surface-container-low p-4 flex flex-col sm:flex-row sm:items-center gap-5">
                            <div class="flex flex-col items-center justify-center shrink-0 px-2">
                                <span class="text-3xl font-bold text-on-surface font-mono tc-mono">
                                    <c:out value="${reviewSummary.averageFormatted()}"/>
                                </span>
                                <div class="flex items-center gap-0.5 mt-1" aria-label="Điểm trung bình ${reviewSummary.averageFormatted()} trên 5 sao">
                                    <c:forEach begin="1" end="5" var="starIdx">
                                        <c:choose>
                                            <c:when test="${reviewSummary.totalCount() > 0 && reviewSummary.average() >= starIdx}">
                                                <span class="material-symbols-outlined text-[16px]" style="color: #FBBF24; font-variation-settings: 'FILL' 1;">star</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="material-symbols-outlined text-[16px] text-outline-variant" style="font-variation-settings: 'FILL' 0;">star</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:forEach>
                                </div>
                            </div>

                            <div class="flex-1 space-y-2">
                                <c:forEach var="st" items="${reviewSummary.distribution()}">
                                    <div class="flex items-center gap-2.5 text-xs">
                                        <span class="w-7 font-mono text-on-surface-variant shrink-0"><c:out value="${st.star()}"/>★</span>
                                        <div class="flex-1 tc-star-track">
                                            <div class="tc-star-fill" style="width: ${st.percent()}%;"></div>
                                        </div>
                                        <span class="w-9 text-right font-mono text-[11px] text-on-surface-variant shrink-0"><c:out value="${st.percent()}"/>%</span>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>

                        <!-- Filter Pills by Star & With Images -->
                        <div class="flex flex-wrap items-center gap-1.5 text-xs">
                            <a href="${ctx}/products/${product.slug}#product-reviews"
                               class="px-3 py-1 rounded-full text-decoration-none font-semibold transition-colors ${empty selectedRating && !withImagesOnly ? 'bg-primary text-white' : 'bg-surface-container-low text-on-surface hover:bg-surface-container'}">
                                Tất cả
                            </a>
                            <c:forEach var="st" items="${reviewSummary.distribution()}">
                                <a href="${ctx}/products/${product.slug}?rating=${st.star()}&amp;withImages=${withImagesOnly}#product-reviews"
                                   class="px-2.5 py-1 rounded-full text-decoration-none font-mono font-semibold transition-colors ${selectedRating == st.star() ? 'bg-primary text-white' : 'bg-surface-container-low text-on-surface hover:bg-surface-container'}">
                                    <c:out value="${st.star()}"/>★ (<c:out value="${st.count()}"/>)
                                </a>
                            </c:forEach>
                            <a href="${ctx}/products/${product.slug}?withImages=${!withImagesOnly}${not empty selectedRating ? '&amp;rating=' += selectedRating : ''}#product-reviews"
                               class="inline-flex items-center gap-1 px-3 py-1 rounded-full text-decoration-none font-semibold transition-colors ${withImagesOnly ? 'bg-primary text-white' : 'bg-surface-container-low text-on-surface hover:bg-surface-container'}">
                                <span class="material-symbols-outlined text-[14px]">photo_camera</span>
                                <span>Có hình ảnh</span>
                            </a>
                        </div>

                        <!-- Verified Buyer Review Submission Form -->
                        <c:if test="${not empty eligibleReviewOrders}">
                            <form action="${ctx}/products/${product.slug}/reviews" method="post" enctype="multipart/form-data"
                                  class="p-4 rounded-xl bg-surface-container-low/70 border border-outline-variant/60 space-y-3 text-xs m-0">
                                <c:if test="${not empty _csrf}">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                </c:if>
                                <div class="flex flex-wrap items-center justify-between gap-2">
                                    <span class="font-semibold text-on-surface">Gửi đánh giá từ đơn hàng đã hoàn tất</span>
                                    <select name="orderId" aria-label="Đơn hàng đủ điều kiện đánh giá"
                                            class="h-8 px-2.5 rounded-lg border border-outline-variant bg-surface-container-lowest font-mono text-[11px] text-on-surface">
                                        <c:forEach var="eo" items="${eligibleReviewOrders}">
                                            <option value="${eo.orderId()}">
                                                #<c:out value="${eo.orderCode()}"/> · <c:out value="${eo.storeCode()}"/>
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="grid grid-cols-1 sm:grid-cols-12 gap-2.5">
                                    <div class="sm:col-span-4">
                                        <label for="review-rating-select" class="block text-[11px] text-on-surface-variant mb-1">Mức đánh giá</label>
                                        <select id="review-rating-select" name="rating"
                                                class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface-container-lowest text-on-surface font-semibold">
                                            <option value="5">5 ★ — Rất hài lòng</option>
                                            <option value="4">4 ★ — Hài lòng</option>
                                            <option value="3">3 ★ — Bình thường</option>
                                            <option value="2">2 ★ — Chưa tốt</option>
                                            <option value="1">1 ★ — Không hài lòng</option>
                                        </select>
                                    </div>
                                    <div class="sm:col-span-8">
                                        <label for="review-image-input" class="block text-[11px] text-on-surface-variant mb-1">Ảnh thực tế (JPG/PNG/WEBP, tối đa 5MB)</label>
                                        <input id="review-image-input" name="image" type="file" accept="image/jpeg,image/png,image/webp"
                                               class="w-full h-9 px-2.5 py-1.5 rounded-xl border border-outline-variant bg-surface-container-lowest text-[11px] text-on-surface"/>
                                    </div>
                                </div>
                                <div class="flex flex-col sm:flex-row gap-2">
                                    <label for="review-comment-input" class="sr-only">Nội dung đánh giá sản phẩm</label>
                                    <input id="review-comment-input" name="comment" type="text" maxlength="2000" required
                                           placeholder="Chia sẻ trải nghiệm thực tế về sản phẩm..."
                                           class="flex-1 h-10 px-3.5 rounded-xl border border-outline-variant bg-surface-container-lowest text-xs text-on-surface focus:outline-none focus:border-primary"/>
                                    <button type="submit"
                                            class="h-10 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0">
                                        Gửi đánh giá
                                    </button>
                                </div>
                            </form>
                        </c:if>

                        <!-- Verified Customer Review List -->
                        <div class="divide-y divide-outline-variant/40 text-xs">
                            <c:forEach var="rv" items="${reviewSummary.reviews()}">
                                <article class="py-3.5 first:pt-0 last:pb-0 space-y-2">
                                    <div class="flex flex-wrap items-center justify-between gap-2">
                                        <div class="flex items-center gap-2 flex-wrap">
                                            <span class="font-semibold text-on-surface"><c:out value="${rv.authorName()}"/></span>
                                            <span class="font-mono text-[11px]" style="color: #F59E0B;"><c:out value="${rv.rating()}"/>★</span>
                                            <span class="text-[11px] font-mono text-on-surface-variant"><c:out value="${rv.createdAtFormatted()}"/></span>
                                        </div>
                                        <div class="flex items-center gap-2">
                                            <c:if test="${rv.verifiedPurchase()}">
                                                <span class="inline-flex items-center px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">
                                                    Đã mua tại <c:out value="${rv.storeCode()}"/>
                                                </span>
                                            </c:if>
                                            <c:if test="${not empty currentUser && currentUser.role == 'ADMIN'}">
                                                <form action="${ctx}/products/${product.slug}/reviews/${rv.id()}/delete" method="post" class="m-0 inline"
                                                      data-ux-confirm-title="Xóa đánh giá này?"
                                                      data-ux-confirm-body="Ảnh đính kèm trên Cloudinary (nếu có) cũng sẽ được dọn sạch."
                                                      data-ux-confirm-ok="Xóa">
                                                    <c:if test="${not empty _csrf}">
                                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                                    </c:if>
                                                    <button type="submit" aria-label="Xóa đánh giá #${rv.id()}"
                                                            class="px-2 py-0.5 rounded-lg bg-error-container text-error text-[11px] font-semibold border-0">
                                                        Xóa
                                                    </button>
                                                </form>
                                            </c:if>
                                        </div>
                                    </div>
                                    <p class="text-on-surface-variant leading-relaxed mb-0"><c:out value="${rv.comment()}"/></p>
                                    <c:if test="${not empty rv.imageUrl()}">
                                        <div>
                                            <img src="<c:out value='${rv.imageUrl()}'/>"
                                                 alt="Ảnh đánh giá thực tế của <c:out value='${rv.authorName()}'/>"
                                                 loading="lazy"
                                                 class="rounded-xl border border-outline-variant max-h-40 object-cover"/>
                                        </div>
                                    </c:if>
                                </article>
                            </c:forEach>
                            <c:if test="${empty reviewSummary.reviews()}">
                                <p class="py-3 text-xs text-on-surface-variant mb-0">
                                    Chưa có đánh giá nào khớp bộ lọc. Khách hàng có đơn hàng đã hoàn tất có thể gửi đánh giá kèm ảnh thực tế.
                                </p>
                            </c:if>
                        </div>
                    </section>

                    <!-- 2. PRODUCT Q&A CARD (Stitch Screen 08) -->
                    <section class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-6 space-y-4">
                        <div class="flex items-center justify-between">
                            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Hỏi đáp Q&amp;A (<c:out value="${fn:length(questions)}"/>)</h2>
                            <span class="px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">Kỹ thuật viên trực tuyến</span>
                        </div>

                        <form action="${ctx}/products/${product.slug}/questions" method="post" class="flex flex-col sm:flex-row gap-2">
                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                            <label for="product-question-input" class="sr-only">Đặt câu hỏi về sản phẩm</label>
                            <input id="product-question-input" name="question" type="text" required aria-label="Đặt câu hỏi về sản phẩm" placeholder="Đặt câu hỏi về sản phẩm..."
                                   class="flex-1 h-10 px-3.5 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                            <button type="submit" class="h-10 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0">
                                Gửi
                            </button>
                        </form>

                        <div class="space-y-3 text-xs">
                            <c:forEach var="qa" items="${questions}">
                                <div class="p-4 rounded-xl bg-surface-container-low space-y-2">
                                    <div class="flex items-center justify-between gap-2">
                                        <span class="font-semibold text-on-surface"><c:out value="${qa.customerName}"/></span>
                                        <span class="text-[11px] text-on-surface-variant"><c:out value="${qa.createdAtFormatted}"/></span>
                                    </div>
                                    <p class="font-medium text-on-surface mb-0"><c:out value="${qa.question}"/></p>
                                    <c:choose>
                                        <c:when test="${qa.answered}">
                                            <div class="flex items-start gap-2 pt-1">
                                                <span class="shrink-0 inline-flex items-center px-2.5 py-0.5 rounded-full tc-branch-chip text-[10px] font-semibold">
                                                    Nhân viên TechCommerce
                                                </span>
                                                <span class="text-on-surface-variant leading-relaxed"><c:out value="${qa.answer}"/></span>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="pt-1 text-[11px] text-on-surface-variant italic">Đang chờ kỹ thuật viên chi nhánh phản hồi...</div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </c:forEach>
                            <c:if test="${empty questions}">
                                <p class="text-xs text-on-surface-variant mb-0">Chưa có câu hỏi nào. Hãy đặt câu hỏi đầu tiên cho kỹ thuật viên!</p>
                            </c:if>
                        </div>
                    </section>

                    <!-- 3. STITCH SCREEN 08 LIVE BRANCH CHAT PILL TRIGGER -->
                    <div class="flex justify-end pt-1">
                        <c:choose>
                            <c:when test="${not empty currentUser}">
                                <button type="button"
                                        data-open-branch-chat="true"
                                        data-product-ref="<c:out value='${product.name}'/>"
                                        class="inline-flex items-center gap-2 px-4 py-2.5 rounded-full bg-secondary hover:opacity-95 text-white text-xs font-semibold border-0 shadow-sm transition-all">
                                    <span class="material-symbols-outlined text-[17px]">chat</span>
                                    <span>Chat với <c:out value="${not empty currentStore ? currentStore.code : 'hỗ trợ'}"/></span>
                                </button>
                            </c:when>
                            <c:otherwise>
                                <a href="${ctx}/auth/login"
                                   class="inline-flex items-center gap-2 px-4 py-2.5 rounded-full bg-secondary hover:opacity-95 text-white text-xs font-semibold text-decoration-none shadow-sm transition-all">
                                    <span class="material-symbols-outlined text-[17px]">chat</span>
                                    <span>Chat với <c:out value="${not empty currentStore ? currentStore.code : 'hỗ trợ'}"/></span>
                                </a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- Recently Viewed Products Strip (RECENTLY_VIEWED cookie) -->
            <c:if test="${not empty recentlyViewedProducts}">
                <section class="space-y-4 pt-2">
                    <div class="flex items-center justify-between">
                        <h2 class="text-base font-headline font-bold text-on-surface mb-0">Sản phẩm bạn vừa xem</h2>
                        <a href="${ctx}/products" class="text-xs font-semibold text-primary text-decoration-none">Xem tất cả</a>
                    </div>
                    <div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-3">
                        <c:forEach var="rv" items="${recentlyViewedProducts}">
                            <a href="${ctx}/products/${rv.slug}" class="rounded-xl bg-surface-container-lowest border border-outline-variant hover:border-primary p-3 text-decoration-none space-y-2 transition-colors">
                                <img src="<c:out value='${rv.imageUrl}'/>" alt="<c:out value='${rv.name}'/>" loading="lazy" class="w-full h-24 object-cover rounded-lg bg-white"/>
                                <div class="text-xs font-semibold text-on-surface line-clamp-2 leading-snug"><c:out value="${rv.name}"/></div>
                                <div class="font-mono text-xs font-bold text-primary"><c:out value="${rv.priceFormatted}"/></div>
                            </a>
                        </c:forEach>
                    </div>
                </section>
            </c:if>

            <script>
                window.tcSelectVariant = function (btn) {
                    if (!btn) return;
                    document.querySelectorAll('#variant-selector .variant-pill').forEach(function (el) {
                        el.classList.remove('border-primary', 'bg-primary-fixed/30');
                        el.classList.add('border-outline-variant');
                    });
                    btn.classList.remove('border-outline-variant');
                    btn.classList.add('border-primary', 'bg-primary-fixed/30');
                    document.querySelectorAll('.js-variant-id').forEach(function (el) { el.value = btn.getAttribute('data-id'); });
                    var sku = btn.getAttribute('data-sku');
                    var price = btn.getAttribute('data-price');
                    var priceRaw = Number(btn.getAttribute('data-price-raw') || 0);
                    var img = btn.getAttribute('data-image');
                    var specsRaw = btn.getAttribute('data-specs');
                    var priceEl = document.getElementById('detail-price-display');
                    if (priceEl && price) priceEl.textContent = price;
                    var origEl = document.getElementById('detail-original-price');
                    if (origEl) {
                        var origRaw = Number(origEl.getAttribute('data-original-price') || 0);
                        origEl.hidden = !origRaw || (priceRaw > 0 && priceRaw >= origRaw);
                    }
                    var skuEl = document.getElementById('detail-spec-sku');
                    if (skuEl && sku) skuEl.textContent = sku;
                    var skuCopy = document.getElementById('detail-sku-copy');
                    if (skuCopy && sku) {
                        skuCopy.setAttribute('data-copy-value', sku);
                        skuCopy.querySelector('.u008-cmd').textContent = sku;
                    }
                    var imgEl = document.getElementById('detail-main-img');
                    if (imgEl && img) imgEl.src = img;
                    var specsBox = document.getElementById('variant-extra-specs');
                    if (specsBox && specsRaw) {
                        try {
                            var obj = JSON.parse(specsRaw);
                            var keys = Object.keys(obj || {});
                            specsBox.innerHTML = '';
                            if (keys.length > 0) {
                                keys.forEach(function (k) {
                                    var row = document.createElement('div');
                                    row.className = 'flex justify-between gap-4';
                                    var dt = document.createElement('span');
                                    dt.className = 'text-on-surface-variant uppercase text-[11px]';
                                    dt.textContent = k;
                                    var dd = document.createElement('span');
                                    dd.className = 'font-medium text-on-surface text-right';
                                    dd.textContent = String(obj[k]);
                                    row.appendChild(dt);
                                    row.appendChild(dd);
                                    specsBox.appendChild(row);
                                });
                                specsBox.hidden = false;
                            } else {
                                specsBox.hidden = true;
                            }
                        } catch (e) {
                            specsBox.hidden = true;
                        }
                    }
                };
            </script>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
