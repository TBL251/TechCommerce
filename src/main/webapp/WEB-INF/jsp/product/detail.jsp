<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title><c:out value="${product.name()}"/> - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<section class="w-full py-6 sm:py-8 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-6">
        <!-- Breadcrumb -->
        <nav aria-label="Đường dẫn" class="flex items-center gap-2 text-xs text-on-surface-variant flex-wrap">
            <a href="${ctx}/" class="hover:text-primary text-decoration-none text-on-surface-variant">Trang chủ</a>
            <span>/</span>
            <a href="${ctx}/products" class="hover:text-primary text-decoration-none text-on-surface-variant">Sản phẩm</a>
            <span>/</span>
            <span class="text-on-surface font-medium"><c:out value="${product.name()}"/></span>
        </nav>

        <!-- Product Main 12-Col Split -->
        <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
            <!-- Visual Gallery (Stitch Studio Photos) -->
            <div class="lg:col-span-5 space-y-3">
                <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-4 sm:p-5 space-y-3">
                    <div class="flex items-center justify-between gap-2 flex-wrap">
                        <span class="px-3 py-1 rounded-full tc-mint-pill text-xs font-semibold">
                            <c:out value="${product.badgeText()}"/> · Bảo hành 12 tháng
                        </span>
                        <span class="font-mono text-xs text-on-surface-variant">SKU: <c:out value="${product.sku()}"/></span>
                    </div>
                    <div class="rounded-xl overflow-hidden bg-white aspect-[4/3] flex items-center justify-center">
                        <img id="detail-hero-img" src="<c:out value='${product.imageUrl()}'/>" alt="<c:out value='${product.name()}'/>"
                             class="w-full h-full object-cover">
                    </div>
                    <c:if test="${not empty galleryImages}">
                        <div class="grid grid-cols-4 gap-2">
                            <c:forEach var="gImg" items="${galleryImages}" varStatus="gst">
                                <button type="button"
                                        onclick="document.getElementById('detail-hero-img').src='<c:out value="${gImg}"/>';"
                                        aria-label="Xem góc chụp ${gst.index + 1}"
                                        class="rounded-lg overflow-hidden border border-surface-container-high hover:border-primary aspect-square bg-white p-0 transition-colors">
                                    <img src="<c:out value='${gImg}'/>" alt="" class="w-full h-full object-cover" loading="lazy">
                                </button>
                            </c:forEach>
                        </div>
                    </c:if>
                </div>
                <div class="grid grid-cols-3 gap-2.5 text-center text-[11px]">
                    <div class="rounded-xl bg-surface-container-lowest border border-surface-container-high p-3">
                        <span class="material-symbols-outlined text-primary text-[20px] block mb-1">verified</span>
                        <span class="font-medium text-on-surface">Nguyên seal VAT</span>
                    </div>
                    <div class="rounded-xl bg-surface-container-lowest border border-surface-container-high p-3">
                        <span class="material-symbols-outlined text-secondary text-[20px] block mb-1">schedule</span>
                        <span class="font-medium text-on-surface">Nhận sau 15'</span>
                    </div>
                    <div class="rounded-xl bg-surface-container-lowest border border-surface-container-high p-3">
                        <span class="material-symbols-outlined text-[#0891B2] text-[20px] block mb-1">autorenew</span>
                        <span class="font-medium text-on-surface">Đổi trả 7 ngày</span>
                    </div>
                </div>
            </div>

            <!-- Purchase & Branch Stock Info -->
            <div class="lg:col-span-7 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 sm:p-6 space-y-5">
                <div class="space-y-2">
                    <div class="flex items-center justify-between gap-2 flex-wrap">
                        <span class="px-2.5 py-0.5 rounded-full tc-branch-chip text-[11px] font-semibold">
                            <c:out value="${product.brand()}"/> · <c:out value="${product.category()}"/>
                        </span>
                        <span class="inline-flex items-center gap-1 text-xs font-mono text-on-surface">
                            <span class="material-symbols-outlined text-[16px] text-amber-500">star</span>
                            <strong><c:out value="${product.rating()}"/></strong>
                            <span class="text-on-surface-variant">(<c:out value="${product.reviewCount()}"/> đánh giá)</span>
                        </span>
                    </div>
                    <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface leading-tight mb-0">
                        <c:out value="${product.name()}"/>
                    </h1>
                </div>

                <div class="p-4 rounded-xl bg-surface-container-low flex flex-wrap items-baseline justify-between gap-3">
                    <div class="flex items-baseline gap-3">
                        <span class="font-mono text-2xl sm:text-3xl font-bold text-primary"><c:out value="${product.priceText()}"/></span>
                        <span class="font-mono text-sm text-on-surface-variant line-through"><c:out value="${product.originalPriceText()}"/></span>
                    </div>
                    <span class="text-xs font-medium text-secondary">Hỗ trợ VNPay QR &amp; COD</span>
                </div>

                <!-- Real-Time Branch Stock Matrix -->
                <div class="space-y-2.5">
                    <div class="flex items-center justify-between">
                        <h2 class="text-xs font-headline font-bold uppercase tracking-wider text-on-surface-variant mb-0">
                            Tồn kho sẵn nhận tại 3 chi nhánh
                        </h2>
                        <span class="font-mono text-xs font-semibold text-secondary">Tổng: ${product.totalStock()} máy</span>
                    </div>
                    <div class="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
                        <div class="rounded-xl border border-surface-container-high p-3 flex items-center justify-between">
                            <div>
                                <div class="font-mono text-xs font-bold text-on-surface">HN-01</div>
                                <div class="text-[11px] text-on-surface-variant">Cầu Giấy, Hà Nội</div>
                            </div>
                            <span class="px-2 py-0.5 rounded-full tc-mint-pill font-mono text-xs font-bold">${product.stockHn()}</span>
                        </div>
                        <div class="rounded-xl border border-surface-container-high p-3 flex items-center justify-between">
                            <div>
                                <div class="font-mono text-xs font-bold text-on-surface">HCM-01</div>
                                <div class="text-[11px] text-on-surface-variant">Quận 1, TP.HCM</div>
                            </div>
                            <span class="px-2 py-0.5 rounded-full tc-mint-pill font-mono text-xs font-bold">${product.stockHcm()}</span>
                        </div>
                        <div class="rounded-xl border border-surface-container-high p-3 flex items-center justify-between">
                            <div>
                                <div class="font-mono text-xs font-bold text-on-surface">DN-01</div>
                                <div class="text-[11px] text-on-surface-variant">Hải Châu, Đà Nẵng</div>
                            </div>
                            <span class="px-2 py-0.5 rounded-full tc-mint-pill font-mono text-xs font-bold">${product.stockDn()}</span>
                        </div>
                    </div>
                </div>

                <!-- Primary CTAs -->
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-1">
                    <a href="${ctx}/checkout"
                       class="h-11 rounded-xl bg-primary-container hover:bg-primary text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 shadow-sm text-decoration-none transition-colors">
                        <span class="material-symbols-outlined text-[19px]">bolt</span>
                        <span>Đặt giữ máy · Nhận sau 15'</span>
                    </a>
                    <a href="${ctx}/cart"
                       class="h-11 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 text-decoration-none transition-colors">
                        <span class="material-symbols-outlined text-[19px] text-primary">add_shopping_cart</span>
                        <span>Thêm vào giỏ hàng</span>
                    </a>
                </div>

                <div class="flex flex-wrap items-center gap-4 pt-2 border-t border-surface-container text-xs">
                    <a href="${ctx}/compare" class="inline-flex items-center gap-1.5 text-on-surface-variant hover:text-primary text-decoration-none">
                        <span class="material-symbols-outlined text-[17px]">compare_arrows</span>
                        <span>So sánh cấu hình</span>
                    </a>
                    <a href="${ctx}/wishlist" class="inline-flex items-center gap-1.5 text-on-surface-variant hover:text-primary text-decoration-none">
                        <span class="material-symbols-outlined text-[17px]">favorite_border</span>
                        <span>Lưu yêu thích</span>
                    </a>
                </div>
            </div>
        </div>

        <!-- Specs & Q&A Split -->
        <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">
            <div class="lg:col-span-6 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5">
                <h2 class="text-base font-headline font-bold text-on-surface mb-4">Thông số kỹ thuật nổi bật</h2>
                <dl class="divide-y divide-surface-container text-xs mb-0">
                    <div class="py-2.5 flex justify-between gap-4">
                        <dt class="text-on-surface-variant font-normal">Mã SKU</dt>
                        <dd class="font-mono font-semibold text-on-surface mb-0"><c:out value="${product.sku()}"/></dd>
                    </div>
                    <div class="py-2.5 flex justify-between gap-4">
                        <dt class="text-on-surface-variant font-normal">Vi xử lý / Tấm nền</dt>
                        <dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.spec1()}"/></dd>
                    </div>
                    <div class="py-2.5 flex justify-between gap-4">
                        <dt class="text-on-surface-variant font-normal">Bộ nhớ / Lưu trữ</dt>
                        <dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.spec2()}"/></dd>
                    </div>
                    <div class="py-2.5 flex justify-between gap-4">
                        <dt class="text-on-surface-variant font-normal">Hiển thị / Tản nhiệt</dt>
                        <dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.spec3()}"/></dd>
                    </div>
                    <div class="py-2.5 flex justify-between gap-4">
                        <dt class="text-on-surface-variant font-normal">Pin / Kết nối</dt>
                        <dd class="font-medium text-on-surface text-right mb-0"><c:out value="${product.spec4()}"/></dd>
                    </div>
                </dl>
            </div>

            <div class="lg:col-span-6 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4">
                <div class="flex items-center justify-between">
                    <h2 class="text-base font-headline font-bold text-on-surface mb-0">Hỏi đáp nhanh với kỹ thuật viên</h2>
                    <span class="px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">Phản hồi ~5 phút</span>
                </div>
                <div class="space-y-3 text-xs">
                    <div class="p-3 rounded-xl bg-surface-container-low space-y-1">
                        <div class="font-semibold text-on-surface">Hoàng Tuấn · Hỏi về VAT</div>
                        <p class="text-on-surface-variant mb-1">Nhận máy tại chi nhánh HN-01 có xuất hóa đơn VAT điện tử ngay không?</p>
                        <div class="text-primary font-medium">TechCommerce HN-01: Có, hệ thống phát hành hóa đơn VAT điện tử ngay sau khi xuất kho tại quầy.</div>
                    </div>
                    <div class="p-3 rounded-xl bg-surface-container-low space-y-1">
                        <div class="font-semibold text-on-surface">Thu Trang · Kiểm tra máy</div>
                        <p class="text-on-surface-variant mb-1">Đặt giữ máy trên web có giữ nguyên giá trong ngày không?</p>
                        <div class="text-primary font-medium">TechCommerce: Đơn giữ máy tại quầy được giữ giá và giữ tồn kho tối đa 24 giờ.</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>
</body>
</html>
