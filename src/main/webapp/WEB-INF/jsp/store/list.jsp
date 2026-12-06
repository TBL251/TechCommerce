<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Hệ thống chi nhánh - TechCommerce</title>
</head>
<body>
<section class="w-full py-6 sm:py-10 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-6 sm:space-y-8">
        <!-- Soft Sky-to-Mint Hero Strip -->
        <div class="tc-soft-hero rounded-2xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-5">
            <div class="space-y-2 max-w-2xl">
                <h1 class="text-2xl sm:text-3xl font-headline font-bold tracking-tight text-on-surface mb-0">
                    Thiết bị công nghệ chính hãng · Nhận tại quầy sau 15&nbsp;phút
                </h1>
                <p class="text-xs sm:text-sm text-on-surface-variant mb-0">
                    Chọn điểm mua sắm để đồng bộ tồn kho thực tế 3 miền và đặt giữ hàng nhanh chóng.
                </p>
            </div>
            <div class="flex flex-wrap items-center gap-2.5 shrink-0">
                <a href="${pageContext.request.contextPath}/products"
                   class="h-10 px-5 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold inline-flex items-center gap-1.5 text-decoration-none transition-colors shadow-sm">
                    <span>Xem sản phẩm</span>
                    <span class="material-symbols-outlined text-[16px]">arrow_forward</span>
                </a>
                <c:if test="${not empty currentStore}">
                    <a href="${pageContext.request.contextPath}/stores/select?code=ALL"
                       class="h-10 px-4 rounded-xl bg-surface-container-lowest hover:bg-surface-container-low text-on-surface border border-surface-container-high text-xs font-semibold inline-flex items-center gap-1.5 text-decoration-none transition-colors">
                        <span class="material-symbols-outlined text-[16px]">refresh</span>
                        <span>Xem toàn hệ thống</span>
                    </a>
                </c:if>
            </div>
        </div>

        <!-- Header + Lucian #039 Sliding Pill Tabs (Region Filter) -->
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div>
                <h2 class="text-lg sm:text-xl font-headline font-bold text-on-surface mb-0.5">
                    Hệ thống chi nhánh TechCommerce
                </h2>
                <p class="text-xs text-on-surface-variant mb-0">
                    Đang hiển thị <strong id="store-visible-count" class="font-mono text-primary"><c:out value="${not empty stores ? stores.size() : 0}"/></strong> cơ sở hoạt động
                </p>
            </div>

            <!-- Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039 -->
            <div class="ux u039" data-filter-target=".store-branch-card" data-filter-attr="region" data-count-target="#store-visible-count">
                <div class="u039-tabs" role="tablist" aria-label="Lọc chi nhánh theo khu vực">
                    <span class="u039-pill" aria-hidden="true"></span>
                    <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="NORTH">Miền Bắc</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="CENTRAL">Miền Trung</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="SOUTH">Miền Nam</button>
                </div>
            </div>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5 sm:gap-6">
            <c:forEach var="store" items="${stores}">
                <c:set var="isSelected" value="${not empty currentStore and currentStore.id == store.id}"/>
                <c:set var="regionKey" value="NORTH"/>
                <c:if test="${fn:startsWith(store.code, 'DN') || fn:containsIgnoreCase(store.city, 'Đà Nẵng')}">
                    <c:set var="regionKey" value="CENTRAL"/>
                </c:if>
                <c:if test="${fn:startsWith(store.code, 'HCM') || fn:containsIgnoreCase(store.city, 'Hồ Chí Minh') || fn:containsIgnoreCase(store.city, 'HCM')}">
                    <c:set var="regionKey" value="SOUTH"/>
                </c:if>

                <article class="store-branch-card bg-surface-container-lowest rounded-2xl shadow-sm flex flex-col justify-between overflow-hidden transition-all duration-200 hover:shadow-md ${isSelected ? 'ring-2 ring-secondary' : 'border border-surface-container-high'}"
                         data-region="${regionKey}">
                    <div class="h-1 w-full ${isSelected ? 'bg-secondary' : 'bg-primary-container'}"></div>
                    <div class="p-5 sm:p-6 flex flex-col gap-4 flex-1">
                        <div class="flex items-center justify-between gap-2 flex-wrap">
                            <span class="px-2.5 py-1 rounded-lg tc-branch-chip font-mono text-xs font-bold tracking-wider">
                                <c:out value="${store.code}"/>
                            </span>
                            <div class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full tc-mint-pill text-[11px] font-semibold">
                                <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                                <span><c:out value="${store.openingHours}"/></span>
                            </div>
                        </div>

                        <div>
                            <h3 class="text-base sm:text-lg font-headline font-bold text-on-surface mb-1"><c:out value="${store.name}"/></h3>
                            <p class="text-xs text-on-surface-variant flex items-start gap-1.5 mb-0">
                                <span class="material-symbols-outlined text-[16px] text-outline shrink-0 mt-0.5">location_on</span>
                                <span><c:out value="${store.address}"/></span>
                            </p>
                        </div>

                        <div class="flex items-center justify-between text-xs text-on-surface-variant pt-2 border-t border-surface-container">
                            <span class="flex items-center gap-1.5">
                                <span class="material-symbols-outlined text-[16px] text-outline">call</span>
                                <span>Hotline:</span>
                            </span>
                            <span class="font-mono font-bold text-primary"><c:out value="${store.phone}"/></span>
                        </div>
                    </div>

                    <div class="p-5 sm:p-6 pt-0">
                        <a href="${pageContext.request.contextPath}/stores/select?storeId=${store.id}"
                           class="w-full py-2.5 px-4 rounded-xl ${isSelected ? 'bg-secondary text-white' : 'bg-primary-container hover:bg-primary text-white'} text-xs font-headline font-semibold flex items-center justify-center gap-2 shadow-sm text-decoration-none transition-colors">
                            <span class="material-symbols-outlined text-[18px]">${isSelected ? 'check_circle' : 'storefront'}</span>
                            <span>${isSelected ? 'Đang chọn chi nhánh này' : 'Chọn chi nhánh này'}</span>
                        </a>
                    </div>
                </article>
            </c:forEach>
        </div>
    </div>
</section>
</body>
</html>
