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

<!-- Soft Sky-to-Mint Hero Banner -->
<section class="w-full py-6 sm:py-10 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-8">
        <div class="tc-soft-hero rounded-2xl p-6 sm:p-10 grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
            <div class="lg:col-span-7 flex flex-col items-start">
                <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full tc-mint-pill text-xs font-semibold mb-4">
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

                <h1 class="text-2xl sm:text-4xl font-headline font-bold text-on-surface tracking-tight leading-tight mb-3">
                    Thiết bị công nghệ chính hãng · Nhận tại quầy sau 15&nbsp;phút
                </h1>
                <p class="text-xs sm:text-sm text-on-surface-variant leading-relaxed max-w-xl mb-6">
                    Laptop, điện thoại, màn hình và linh kiện máy tính. Kiểm tra tồn kho từng cơ sở, đặt giữ máy nhanh và đổi trả trực tuyến trong 7&nbsp;ngày.
                </p>

                <div class="flex flex-wrap items-center gap-3">
                    <a href="${pageContext.request.contextPath}/products"
                       class="inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white font-semibold text-xs sm:text-sm shadow-sm text-decoration-none transition-colors">
                        <span>Xem sản phẩm</span>
                        <span class="material-symbols-outlined text-[18px]">arrow_forward</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/stores"
                       class="inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-surface-container-lowest hover:bg-surface-container-low text-on-surface font-semibold text-xs sm:text-sm border border-surface-container-high text-decoration-none transition-colors">
                        <span class="material-symbols-outlined text-primary text-[18px]">storefront</span>
                        <span>Hệ thống chi nhánh</span>
                    </a>
                </div>
            </div>

            <div class="lg:col-span-5 space-y-3">
                <div class="rounded-2xl bg-surface-container-lowest p-3 sm:p-4 shadow-sm border border-surface-container-high space-y-3">
                    <c:if test="${not empty heroImageUrl}">
                        <div class="rounded-xl overflow-hidden bg-surface-container-low aspect-[16/10] flex items-center justify-center">
                            <img src="<c:out value='${heroImageUrl}'/>" alt="Thiết bị công nghệ TechCommerce"
                                 class="w-full h-full object-cover" loading="eager">
                        </div>
                    </c:if>
                    <div class="grid grid-cols-3 gap-2.5 text-center">
                        <div class="p-3.5 rounded-xl bg-primary-fixed">
                            <div class="font-mono text-lg font-bold text-primary">15'</div>
                            <div class="text-[11px] font-medium text-on-surface-variant mt-0.5">Nhận tại quầy</div>
                        </div>
                        <div class="p-3.5 rounded-xl tc-mint-pill">
                            <div class="font-mono text-lg font-bold">03</div>
                            <div class="text-[11px] font-medium mt-0.5">Chi nhánh</div>
                        </div>
                        <div class="p-3.5 rounded-xl bg-[#ECFEFF] text-[#0891B2]">
                            <div class="font-mono text-lg font-bold">7 Ngày</div>
                            <div class="text-[11px] font-medium mt-0.5">Đổi trả</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- 4 Soft Pastel Category Cards -->
        <div class="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4" id="category-grid">
            <a href="${pageContext.request.contextPath}/products?q=laptop"
               class="group rounded-2xl bg-surface-container-lowest border border-surface-container-high p-3 sm:p-4 hover:border-primary transition-all flex items-center gap-2.5 sm:gap-3 text-decoration-none">
                <span class="w-9 h-9 sm:w-10 sm:h-10 rounded-xl bg-primary-fixed text-primary inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[19px] sm:text-[20px]">laptop_mac</span>
                </span>
                <div class="min-w-0">
                    <div class="text-xs sm:text-sm font-headline font-bold text-on-surface truncate">Laptop</div>
                    <div class="text-[11px] text-on-surface-variant truncate">MacBook, Ultrabook</div>
                </div>
            </a>
            <a href="${pageContext.request.contextPath}/products?q=dien+thoai"
               class="group rounded-2xl bg-surface-container-lowest border border-surface-container-high p-3 sm:p-4 hover:border-secondary transition-all flex items-center gap-2.5 sm:gap-3 text-decoration-none">
                <span class="w-9 h-9 sm:w-10 sm:h-10 rounded-xl tc-mint-pill inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[19px] sm:text-[20px]">smartphone</span>
                </span>
                <div class="min-w-0">
                    <div class="text-xs sm:text-sm font-headline font-bold text-on-surface truncate">Điện thoại</div>
                    <div class="text-[11px] text-on-surface-variant truncate">iPhone, Flagship</div>
                </div>
            </a>
            <a href="${pageContext.request.contextPath}/products?q=linh+kien"
               class="group rounded-2xl bg-surface-container-lowest border border-surface-container-high p-3 sm:p-4 hover:border-[#06B6D4] transition-all flex items-center gap-2.5 sm:gap-3 text-decoration-none">
                <span class="w-9 h-9 sm:w-10 sm:h-10 rounded-xl bg-[#ECFEFF] text-[#0891B2] inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[19px] sm:text-[20px]">memory</span>
                </span>
                <div class="min-w-0">
                    <div class="text-xs sm:text-sm font-headline font-bold text-on-surface truncate">Linh kiện PC</div>
                    <div class="text-[11px] text-on-surface-variant truncate">VGA, CPU, RAM</div>
                </div>
            </a>
            <a href="${pageContext.request.contextPath}/products?q=man+hinh"
               class="group rounded-2xl bg-surface-container-lowest border border-surface-container-high p-3 sm:p-4 hover:border-[#6366F1] transition-all flex items-center gap-2.5 sm:gap-3 text-decoration-none">
                <span class="w-9 h-9 sm:w-10 sm:h-10 rounded-xl bg-[#EEF2FF] text-[#4F46E5] inline-flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[19px] sm:text-[20px]">desktop_windows</span>
                </span>
                <div class="min-w-0">
                    <div class="text-xs sm:text-sm font-headline font-bold text-on-surface truncate">Màn hình</div>
                    <div class="text-[11px] text-on-surface-variant truncate">4K, Đồ họa, Gaming</div>
                </div>
            </a>
        </div>

        <!-- Featured Products Grid (Stitch 01) -->
        <c:if test="${not empty featuredProducts}">
            <div class="space-y-4">
                <div class="flex items-center justify-between gap-3">
                    <div>
                        <h2 class="text-lg sm:text-xl font-headline font-bold text-on-surface tracking-tight mb-0.5">Sản phẩm nổi bật</h2>
                        <p class="text-xs text-on-surface-variant mb-0">Thiết bị sẵn kho tại 3 chi nhánh · Nhận ngay sau 15 phút</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/products"
                       class="text-xs font-semibold text-primary text-decoration-none hover:underline inline-flex items-center gap-1 shrink-0">
                        <span>Xem tất cả</span>
                        <span class="material-symbols-outlined text-[16px]">arrow_forward</span>
                    </a>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                    <c:forEach var="fp" items="${featuredProducts}">
                        <article class="rounded-2xl bg-surface-container-lowest border border-surface-container-high hover:border-primary transition-all p-4 flex flex-col justify-between gap-3">
                            <div class="space-y-2.5">
                                <a href="${pageContext.request.contextPath}/products/${fp.slug()}"
                                   class="block rounded-xl bg-surface-container-low p-3 text-decoration-none">
                                    <div class="flex items-center justify-between gap-2 mb-2">
                                        <span class="px-2 py-0.5 rounded-full tc-mint-pill text-[10px] font-semibold whitespace-nowrap"><c:out value="${fp.badgeText()}"/></span>
                                        <span class="font-mono text-[10px] text-on-surface-variant"><c:out value="${fp.brand()}"/></span>
                                    </div>
                                    <div class="h-32 rounded-lg overflow-hidden bg-white flex items-center justify-center">
                                        <img src="<c:out value='${fp.imageUrl()}'/>" alt="<c:out value='${fp.name()}'/>"
                                             class="w-full h-full object-cover" loading="lazy">
                                    </div>
                                </a>
                                <a href="${pageContext.request.contextPath}/products/${fp.slug()}"
                                   class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none leading-snug">
                                    <c:out value="${fp.name()}"/>
                                </a>
                                <div class="text-[11px] text-on-surface-variant truncate"><c:out value="${fp.spec1()}"/></div>
                            </div>
                            <div class="flex items-center justify-between pt-2 border-t border-surface-container">
                                <span class="font-mono text-sm font-bold text-primary"><c:out value="${fp.priceText()}"/></span>
                                <span class="font-mono text-[11px] text-secondary font-semibold">${fp.totalStock()} sẵn</span>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </div>
        </c:if>

        <!-- Recently Viewed Strip (Stitch 01) -->
        <div class="space-y-4">
            <h2 class="text-lg font-headline font-bold text-on-surface tracking-tight mb-0">Bạn vừa xem</h2>
            <div class="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
                <a class="bg-surface-container-lowest border border-outline-variant rounded-xl p-3 flex items-center gap-3 hover:border-primary transition-colors text-decoration-none"
                   href="${pageContext.request.contextPath}/products/detail">
                    <img class="w-12 h-12 sm:w-14 sm:h-14 object-cover rounded-lg bg-surface-container-low shrink-0" alt="Sony WH-1000XM5" loading="lazy"
                         src="https://lh3.googleusercontent.com/aida-public/AB6AXuBfTM4Cj-GTvGCG6BgW9umSixNz9rOleH716qpCP8GjZP0U9yhDMlPFpirf0kiZPTRP9kEcK5NQMhkAyqmfxtuLk7hTCsVqeGjmiMCeRjjQHkGwoYnsNvP35gm_X00ZpeevQVDgSpY2ZTDXvWD4R5_liZ1qrAW02uiDi2vwl2aNv7xqBIJdGnW2XcFE9KHzQ9wQVgDTCcS4bwyLIYotQpUjQvYk4SNJmhAPuLlGAVtZbw4QOlsxPznTSJDjb5BTyTk"/>
                    <div class="min-w-0">
                        <p class="text-xs sm:text-sm font-medium text-on-surface truncate mb-0.5">Sony WH-1000XM5</p>
                        <p class="font-mono text-xs text-primary font-semibold mb-0">6.490.000₫</p>
                    </div>
                </a>
                <a class="bg-surface-container-lowest border border-outline-variant rounded-xl p-3 flex items-center gap-3 hover:border-primary transition-colors text-decoration-none"
                   href="${pageContext.request.contextPath}/products/detail">
                    <img class="w-12 h-12 sm:w-14 sm:h-14 object-cover rounded-lg bg-surface-container-low shrink-0" alt="Keychron K2 Pro" loading="lazy"
                         src="https://lh3.googleusercontent.com/aida-public/AB6AXuCxngLEholPwlYkFGeHB9uQtmdpi1n-eMaxHl_-nvGXxE3-dlJJglukhQlEq7GMX4uMVVjdqWODI6c1bpaT2ySf-UBWbOZJc1uAsC_lAWL9gI8zIArtv17GTcNXOUcOegD8z6RcdK_usNjUO6SNbuGpAjMBVNfpKpiMTi8Xgz-xQYgjOjZN2fk6-Ia2AkzCHNIT5VmcKb_StU1aHL3NkRcm7PIdip8fzSGJUXXN-Sf1QPlJwxQgh3utiYnVuYpefQc"/>
                    <div class="min-w-0">
                        <p class="text-xs sm:text-sm font-medium text-on-surface truncate mb-0.5">Keychron K2 Pro</p>
                        <p class="font-mono text-xs text-primary font-semibold mb-0">2.390.000₫</p>
                    </div>
                </a>
                <a class="bg-surface-container-lowest border border-outline-variant rounded-xl p-3 flex items-center gap-3 hover:border-primary transition-colors text-decoration-none"
                   href="${pageContext.request.contextPath}/products/detail">
                    <img class="w-12 h-12 sm:w-14 sm:h-14 object-cover rounded-lg bg-surface-container-low shrink-0" alt="Logitech MX Master 3S" loading="lazy"
                         src="https://lh3.googleusercontent.com/aida-public/AB6AXuAj0FKfdjwE7Jqh28RD6tXwYbnKCDJu-yPiUWFekJDzb1p0x42RitJls7qMfasaaExOO09FEDVVeaFb3BsiEETFv8HP9-34AUgYrBQadRohCPeSkHgYabbDDidR4KhB7pjHLuKOAtdxyaQaeHE9Cf3MogvlTI3u7_u-1uM9RMLh_lDCi07WPHXYPNEJ2TRdmp5RcA4i12wP8mfSjrRcdwha4q5Ju1PhPnPEapr211zotPOEuw7QvkQumPxqxl2ZscA"/>
                    <div class="min-w-0">
                        <p class="text-xs sm:text-sm font-medium text-on-surface truncate mb-0.5">Logitech MX Master 3S</p>
                        <p class="font-mono text-xs text-primary font-semibold mb-0">2.290.000₫</p>
                    </div>
                </a>
                <a class="bg-surface-container-lowest border border-outline-variant rounded-xl p-3 flex items-center gap-3 hover:border-primary transition-colors text-decoration-none"
                   href="${pageContext.request.contextPath}/products/detail">
                    <img class="w-12 h-12 sm:w-14 sm:h-14 object-cover rounded-lg bg-surface-container-low shrink-0" alt="Samsung T7 Shield 1TB" loading="lazy"
                         src="https://lh3.googleusercontent.com/aida-public/AB6AXuBFmD1Y66HyZmkjfn47K7OiwTKHlnJRsR61kJsIZyqZmGOh5KhdvZEQgKvbo2fnLHo5TNGFCF0thQzZz6Oy19fzTpzTVpWumValKo3SUAoLaF78Cr-9kBFQuPcQCceucEt_kaCNoRCB1pUh498j4Y1G_zvtM3jQ-sw0uDCn4UXPNIlQYSWFzz2ozZzrH5OnfUJppnc3iJtZB1BaI9despaN3C3JXNOZRstKIUzPTIs5faPgyyZBxBUu_cx15jgiHfE"/>
                    <div class="min-w-0">
                        <p class="text-xs sm:text-sm font-medium text-on-surface truncate mb-0.5">Samsung T7 Shield 1TB</p>
                        <p class="font-mono text-xs text-primary font-semibold mb-0">2.590.000₫</p>
                    </div>
                </a>
            </div>
        </div>

        <!-- Showroom Network + Lucian #039 Sliding Pill Region Filter -->
        <div class="space-y-5" id="showroom-network">
            <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div>
                    <h2 class="text-lg sm:text-xl font-headline font-bold text-on-surface tracking-tight mb-0.5">Hệ thống chi nhánh</h2>
                    <p class="text-xs text-on-surface-variant mb-0">Chọn điểm mua sắm để xem tồn kho thực tế và nhận hàng tại quầy</p>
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
                    <c:set var="regionKey" value="NORTH"/>
                    <c:if test="${fn:startsWith(st.code, 'DN') || fn:containsIgnoreCase(st.city, 'Đà Nẵng')}">
                        <c:set var="regionKey" value="CENTRAL"/>
                    </c:if>
                    <c:if test="${fn:startsWith(st.code, 'HCM') || fn:containsIgnoreCase(st.city, 'Hồ Chí Minh') || fn:containsIgnoreCase(st.city, 'HCM')}">
                        <c:set var="regionKey" value="SOUTH"/>
                    </c:if>

                    <div class="home-branch-card rounded-2xl bg-surface-container-lowest p-5 shadow-sm hover:shadow-md transition-all flex flex-col justify-between ${isSelected ? 'ring-2 ring-secondary' : 'border border-surface-container-high'}"
                         data-region="${regionKey}">
                        <div>
                            <div class="flex items-center justify-between gap-2 mb-3 flex-wrap">
                                <span class="font-mono text-xs font-bold tc-branch-chip px-2.5 py-1 rounded-lg"><c:out value="${st.code}"/></span>
                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full tc-mint-pill text-[11px] font-semibold">
                                    <span class="h-1.5 w-1.5 rounded-full bg-secondary"></span>
                                    <c:out value="${st.openingHours}"/>
                                </span>
                            </div>

                            <h3 class="text-base font-headline font-bold text-on-surface mb-2"><c:out value="${st.name}"/></h3>
                            <div class="flex items-start gap-2 mb-2">
                                <span class="material-symbols-outlined text-primary text-base shrink-0 mt-0.5">location_on</span>
                                <span class="text-xs text-on-surface-variant"><c:out value="${st.address}"/></span>
                            </div>
                            <div class="flex items-center gap-2 mb-4 text-xs">
                                <span class="material-symbols-outlined text-outline text-base shrink-0">call</span>
                                <span class="font-mono font-semibold text-on-surface"><c:out value="${st.phone}"/></span>
                            </div>
                        </div>

                        <a href="${pageContext.request.contextPath}/stores/select?storeId=${st.id}"
                           class="w-full py-2.5 px-4 rounded-xl ${isSelected ? 'bg-secondary text-white' : 'bg-primary-container hover:bg-primary text-white'} text-xs font-semibold flex items-center justify-center gap-2 shadow-sm text-decoration-none transition-colors">
                            <span class="material-symbols-outlined text-base">${isSelected ? 'check_circle' : 'storefront'}</span>
                            <span>${isSelected ? 'Chi nhánh đang chọn' : 'Chọn chi nhánh này'}</span>
                        </a>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>
</section>

</body>
</html>
