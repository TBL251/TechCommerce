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
                            <div class="ux u008 is-sm" data-copy-value="<c:out value='${product.sku}'/>" data-copied-label="Đã sao chép SKU">
                                <div class="u008-box">
                                    <code class="u008-code"><em>SKU</em><span class="u008-cmd"><c:out value="${product.sku}"/></span></code>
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
                                <strong><c:out value="${product.rating}"/></strong>
                                <span class="text-on-surface-variant">(<c:out value="${product.reviewCount}"/> đánh giá)</span>
                            </span>
                        </div>
                        <h1 class="text-2xl font-headline font-bold text-on-surface leading-tight mb-0"><c:out value="${product.name}"/></h1>
                        <p class="text-xs text-on-surface-variant mb-0"><c:out value="${product.description}"/></p>
                    </div>

                    <div class="p-4 rounded-xl bg-surface-container-low flex flex-wrap items-baseline justify-between gap-3">
                        <div class="flex items-baseline gap-3">
                            <span class="font-mono text-2xl sm:text-3xl font-bold text-primary"><c:out value="${product.priceFormatted}"/></span>
                            <span class="font-mono text-sm text-on-surface-variant line-through"><c:out value="${product.originalPriceFormatted}"/></span>
                        </div>
                        <span class="text-xs font-semibold text-secondary">Hỗ trợ VNPay QR · COD · VAT</span>
                    </div>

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

                    <!-- Real Add-to-Cart & Buy-Now Actions -->
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-1">
                        <form action="${ctx}/cart/add" method="post" class="m-0">
                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                            <input type="hidden" name="productId" value="${product.id}"/>
                            <input type="hidden" name="buyNow" value="true"/>
                            <button type="submit" class="w-full h-11 rounded-xl bg-primary hover:bg-primary-container text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 border-0 shadow-sm transition-colors">
                                <span class="material-symbols-outlined text-[18px]">bolt</span>
                                <span>Đặt giữ máy · Nhận sau 15'</span>
                            </button>
                        </form>
                        <form action="${ctx}/cart/add" method="post" class="m-0">
                            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                            <input type="hidden" name="productId" value="${product.id}"/>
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
                        <div class="ux u022" data-count="${product.reviewCount}" data-product-id="${product.id}" data-toggle-url="${ctx}/wishlist/toggle">
                            <button class="u022-btn" type="button" aria-pressed="false" aria-label="Lưu vào danh sách yêu thích">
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
                            <p class="u022-meta"><span class="u022-roll" aria-live="polite"><span><c:out value="${product.reviewCount}"/></span><span></span></span> yêu thích</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Specs + Live DB Q&A -->
            <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">
                <div class="lg:col-span-5 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5">
                    <h2 class="text-base font-headline font-bold text-on-surface mb-4">Thông số kỹ thuật</h2>
                    <dl class="divide-y divide-outline-variant/40 text-xs mb-0">
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Mã SKU</dt><dd class="font-mono font-semibold text-on-surface mb-0"><c:out value="${product.sku}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Vi xử lý / Cảm biến</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specCpu}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Bộ nhớ / Lưu trữ</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specRamStorage}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Hiển thị / Thiết kế</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specDisplay}"/></dd></div>
                        <div class="py-2.5 flex justify-between gap-4"><dt class="text-on-surface-variant font-normal">Pin / Kết nối</dt><dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.specExtra}"/></dd></div>
                    </dl>
                </div>

                <div class="lg:col-span-7 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4">
                    <div class="flex items-center justify-between">
                        <h2 class="text-base font-headline font-bold text-on-surface mb-0">Hỏi đáp sản phẩm (<c:out value="${fn:length(questions)}"/>)</h2>
                        <span class="px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">Kỹ thuật viên trực tuyến</span>
                    </div>

                    <form action="${ctx}/products/${product.slug}/questions" method="post" class="flex flex-col sm:flex-row gap-2">
                        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                        <label for="product-question-input" class="sr-only">Đặt câu hỏi về sản phẩm</label>
                        <input id="product-question-input" name="question" type="text" required aria-label="Đặt câu hỏi về sản phẩm" placeholder="Đặt câu hỏi về bảo hành, VAT, tương thích..."
                               class="flex-1 h-10 px-3.5 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                        <button type="submit" class="h-10 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0">
                            Gửi câu hỏi
                        </button>
                    </form>

                    <div class="space-y-3 text-xs">
                        <c:forEach var="qa" items="${questions}">
                            <div class="p-3.5 rounded-xl bg-surface-container-low space-y-1.5">
                                <div class="flex items-center justify-between gap-2">
                                    <span class="font-semibold text-on-surface"><c:out value="${qa.customerName}"/></span>
                                    <span class="text-[11px] text-on-surface-variant"><c:out value="${qa.createdAtFormatted}"/></span>
                                </div>
                                <p class="text-on-surface mb-0"><c:out value="${qa.question}"/></p>
                                <c:choose>
                                    <c:when test="${qa.answered}">
                                        <div class="pt-1.5 text-primary font-medium">TechCommerce: <c:out value="${qa.answer}"/></div>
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
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
