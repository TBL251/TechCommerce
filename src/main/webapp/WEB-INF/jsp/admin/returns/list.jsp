<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Yêu cầu Đổi trả 7 ngày - TechCommerce Admin</title>
</head>
<body>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Thẩm định &amp; Duyệt đổi trả 7 ngày</h1>
            <p class="text-xs text-on-surface-variant mb-0">Kiểm tra ngoại quan thiết bị tại quầy, duyệt đổi mới hoặc hoàn tiền và nhập lại tồn kho chi nhánh.</p>
        </div>

        <!-- Lucian #039 Return Status Filter -->
        <div class="ux u039" data-filter-target=".return-row" data-filter-attr="status">
            <div class="u039-tabs" role="tablist" aria-label="Lọc trạng thái đổi trả">
                <span class="u039-pill" aria-hidden="true"></span>
                <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="PENDING">Chờ thẩm định</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="APPROVED">Đã duyệt</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="RESTOCKED">Đã nhập kho</button>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        <!-- 6-Col Return List -->
        <div class="xl:col-span-6 space-y-3">
            <c:forEach var="rt" items="${returns}">
                <article class="return-row rounded-2xl bg-surface-container-lowest border border-surface-container-high p-4 space-y-2 shadow-sm text-xs"
                         data-status="${rt.statusKey()}">
                    <div class="flex items-center justify-between gap-2 flex-wrap">
                        <div class="flex items-center gap-2">
                            <span class="font-mono font-bold text-primary"><c:out value="${rt.code()}"/></span>
                            <span class="font-mono text-[11px] text-on-surface-variant">Đơn <c:out value="${rt.orderCode()}"/></span>
                            <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[11px] font-semibold"><c:out value="${rt.branchCode()}"/></span>
                        </div>
                        <span class="px-2.5 py-0.5 rounded-full ${rt.statusKey() == 'PENDING' ? 'bg-primary-fixed text-primary' : 'tc-mint-pill'} text-[11px] font-semibold">
                            <c:out value="${rt.statusLabel()}"/>
                        </span>
                    </div>
                    <div class="font-semibold text-on-surface"><c:out value="${rt.productName()}"/> · <c:out value="${rt.customerName()}"/></div>
                    <p class="text-on-surface-variant mb-0"><c:out value="${rt.reason()}"/></p>
                    <div class="font-mono font-bold text-on-surface pt-1">Giá trị hoàn: <span class="text-primary"><c:out value="${rt.amountText()}"/></span></div>
                </article>
            </c:forEach>
        </div>

        <!-- 6-Col Inspection Checklist -->
        <aside class="xl:col-span-6 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4 shadow-sm text-xs">
            <div class="flex items-center justify-between">
                <div>
                    <span class="font-mono font-bold text-primary">RT-2026-019 · Đơn TC-2026-0710</span>
                    <h2 class="text-sm font-headline font-bold text-on-surface mt-0.5 mb-0">Biên bản thẩm định thiết bị (DN-01)</h2>
                </div>
                <span class="px-2.5 py-0.5 rounded-full bg-primary-fixed text-primary font-semibold">Trong hạn 7 ngày</span>
            </div>

            <div class="space-y-2">
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="checkbox" checked class="w-4 h-4 accent-[#14B8A6]">
                    <span class="text-on-surface">Trùng khớp số Serial / tem bảo hành chính hãng</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="checkbox" checked class="w-4 h-4 accent-[#14B8A6]">
                    <span class="text-on-surface">Đầy đủ hộp, phụ kiện đi kèm, không móp méo do rơi vỡ</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="checkbox" class="w-4 h-4 accent-[#3B82F6]">
                    <span class="text-on-surface">Cộng lại +1 tồn kho bán mới tại chi nhánh DN-01</span>
                </label>
            </div>

            <div>
                <label class="block font-semibold text-on-surface mb-1">Ghi chú kỹ thuật viên</label>
                <textarea rows="3" class="w-full p-3 rounded-xl border border-surface-container-high bg-surface text-on-surface">Đã test stress GPU 15 phút tại quầy DN-01, xác nhận quạt số 2 phát tiếng ồn bất thường. Đủ điều kiện đổi mới nguyên seal.</textarea>
            </div>

            <div class="grid grid-cols-2 gap-2.5">
                <button type="button" onclick="this.textContent='Đã duyệt đổi mới & hoàn kho'; this.disabled=true;"
                        class="h-10 rounded-xl bg-[#14B8A6] hover:bg-[#0D9488] text-white font-semibold border-0 transition-colors">
                    Duyệt đổi mới / Hoàn tiền
                </button>
                <button type="button" onclick="this.textContent='Đã ghi nhận từ chối'; this.disabled=true;"
                        class="h-10 rounded-xl bg-error-container text-on-error-container font-semibold border-0">
                    Từ chối yêu cầu
                </button>
            </div>
        </aside>
    </div>
</div>
</body>
</html>
