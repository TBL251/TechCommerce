<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đơn hàng của tôi - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<section class="w-full py-6 sm:py-8 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-6">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div>
                <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
                    Đơn hàng &amp; Yêu cầu đổi trả 7 ngày
                </h1>
                <p class="text-xs text-on-surface-variant mb-0">
                    Theo dõi tiến độ giữ máy tại chi nhánh, trạng thái giao vận và gửi yêu cầu đổi trả trực tuyến.
                </p>
            </div>

            <!-- Lucian #039 Sliding Pill Status Filter -->
            <div class="ux u039" data-filter-target=".customer-order-card" data-filter-attr="status" data-count-target="#order-visible-count">
                <div class="u039-tabs" role="tablist" aria-label="Lọc trạng thái đơn hàng">
                    <span class="u039-pill" aria-hidden="true"></span>
                    <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="PROCESSING">Nhận quầy</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="SHIPPING">Đang giao</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="COMPLETED">Hoàn tất</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="RETURN">Đổi trả</button>
                </div>
            </div>
        </div>

        <div class="text-xs text-on-surface-variant">
            Hiển thị <strong id="order-visible-count" class="font-mono text-on-surface"><c:out value="${fn:length(orders)}"/></strong> đơn hàng gần đây
        </div>

        <div class="space-y-4">
            <c:forEach var="ord" items="${orders}">
                <article class="customer-order-card rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4"
                         data-status="${ord.statusKey()}">
                    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-3 border-b border-surface-container">
                        <div class="flex items-center gap-2.5 flex-wrap">
                            <span class="font-mono text-xs font-bold text-on-surface"><c:out value="${ord.code()}"/></span>
                            <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[11px] font-semibold"><c:out value="${ord.branchCode()}"/></span>
                            <span class="text-xs text-on-surface-variant"><c:out value="${ord.createdAt()}"/></span>
                        </div>
                        <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full ${ord.statusKey() == 'COMPLETED' ? 'tc-mint-pill' : 'bg-primary-fixed text-primary'} text-[11px] font-semibold self-start sm:self-auto">
                            <c:out value="${ord.statusLabel()}"/>
                        </span>
                    </div>

                    <div class="grid grid-cols-1 md:grid-cols-12 gap-4 items-center">
                        <div class="md:col-span-6 space-y-1">
                            <div class="text-sm font-headline font-bold text-on-surface"><c:out value="${ord.itemSummary()}"/></div>
                            <div class="text-xs text-on-surface-variant">
                                <c:out value="${ord.fulfillment()}"/> · <c:out value="${ord.paymentMethod()}"/>
                            </div>
                        </div>

                        <!-- Compact 4-Step Progress -->
                        <div class="md:col-span-4">
                            <div class="grid grid-cols-4 gap-1 text-[10px] font-medium text-center">
                                <div class="py-1 rounded-md ${ord.stepIndex() >= 1 ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface-variant'}">Đặt đơn</div>
                                <div class="py-1 rounded-md ${ord.stepIndex() >= 2 ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface-variant'}">Giữ máy</div>
                                <div class="py-1 rounded-md ${ord.stepIndex() >= 3 ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface-variant'}">Bàn giao</div>
                                <div class="py-1 rounded-md ${ord.stepIndex() >= 4 ? 'bg-[#14B8A6] text-white' : 'bg-surface-container-low text-on-surface-variant'}">Hoàn tất</div>
                            </div>
                        </div>

                        <div class="md:col-span-2 flex sm:flex-col items-center sm:items-end justify-between gap-2">
                            <span class="font-mono text-sm font-bold text-primary"><c:out value="${ord.totalText()}"/></span>
                            <c:if test="${ord.returnEligible()}">
                                <button type="button"
                                        onclick="document.getElementById('return-modal-box').classList.remove('hidden')"
                                        class="px-3 py-1 rounded-lg bg-surface-container-low hover:bg-primary-fixed text-primary text-[11px] font-semibold border-0 transition-colors">
                                    Yêu cầu đổi trả 7 ngày
                                </button>
                            </c:if>
                        </div>
                    </div>
                </article>
            </c:forEach>
        </div>

        <!-- Inline 7-Day Return Request Panel (toggled on click) -->
        <div id="return-modal-box" class="hidden rounded-2xl bg-surface-container-lowest border border-primary p-5 space-y-4 shadow-sm">
            <div class="flex items-center justify-between">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Gửi yêu cầu đổi trả 7 ngày (Đơn TC-2026-0765)</h2>
                <button type="button" onclick="document.getElementById('return-modal-box').classList.add('hidden')"
                        class="w-8 h-8 rounded-lg bg-surface-container-low text-on-surface border-0 inline-flex items-center justify-center">
                    <span class="material-symbols-outlined text-[18px]">close</span>
                </button>
            </div>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs">
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Lý do đổi trả</label>
                    <select class="w-full h-10 px-3 rounded-xl border border-surface-container-high bg-surface text-on-surface">
                        <option>Lỗi phần cứng từ nhà sản xuất</option>
                        <option>Đổi nâng cấp cấu hình tại chi nhánh</option>
                        <option>Ngoại quan có lỗi khi mở seal</option>
                    </select>
                </div>
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Chi nhánh thẩm định</label>
                    <input type="text" readonly value="HN-01 · Cầu Giấy, Hà Nội"
                           class="w-full h-10 px-3 rounded-xl border border-surface-container-high bg-surface-container-low font-mono text-on-surface">
                </div>
            </div>
            <div class="flex justify-end gap-2">
                <button type="button" onclick="document.getElementById('return-modal-box').classList.add('hidden')"
                        class="px-4 py-2 rounded-xl bg-surface-container-low text-on-surface text-xs font-semibold border-0">Đóng</button>
                <button type="button" onclick="this.textContent='Đã ghi nhận yêu cầu'; this.disabled=true;"
                        class="px-4 py-2 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold border-0">Gửi yêu cầu thẩm định</button>
            </div>
        </div>
    </div>
</section>
</body>
</html>
