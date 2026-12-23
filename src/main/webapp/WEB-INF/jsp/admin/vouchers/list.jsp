<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Mã giảm giá - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Quản trị mã giảm giá (Voucher)</h1>
            <p class="text-xs text-on-surface-variant mb-0">Phát hành và bật/tắt mã ưu đãi áp dụng trực tiếp trên Giỏ hàng và Thanh toán.</p>
        </div>
        <button type="button" id="open-create-voucher-btn"
                class="h-10 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold inline-flex items-center gap-1.5 border-0 shadow-sm shrink-0 self-start sm:self-auto"
                style="cursor:pointer;">
            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">add_circle</span>
            <span>Tạo mã giảm giá</span>
        </button>
    </div>

    <div class="w-full rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden shadow-sm">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[600px] text-xs">
                <thead>
                <tr class="border-b border-outline-variant/60 bg-surface-container-low/60 text-on-surface-variant">
                    <th class="py-3 px-4 font-semibold">Mã</th>
                    <th class="py-3 px-4 font-semibold">Ưu đãi &amp; Điều kiện</th>
                    <th class="py-3 px-4 font-semibold">Lượt dùng</th>
                    <th class="py-3 px-4 font-semibold">Hạn dùng</th>
                    <th class="py-3 px-4 font-semibold text-right">Trạng thái</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-outline-variant/40">
                <c:forEach var="v" items="${vouchers}">
                    <tr class="hover:bg-surface-container-low/40">
                        <td class="py-3.5 px-4">
                            <!-- Lucian UX/UI Prompt #008 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#008 -->
                            <div class="ux u008 is-sm" data-copy-value="<c:out value='${v.code}'/>" data-copied-label="Đã sao chép">
                                <div class="u008-box">
                                    <code class="u008-code"><b class="u008-cmd"><c:out value="${v.code}"/></b></code>
                                    <button class="u008-btn" type="button" aria-label="Sao chép mã <c:out value='${v.code}'/>">
                                        <svg class="u008-cp" viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11" height="11" rx="2.5"/><path d="M15.5 8.5V6.5a2 2 0 0 0-2-2h-7a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h2"/></svg>
                                        <svg class="u008-ok" viewBox="0 0 24 24" aria-hidden="true"><path d="M5.5 12.5l4.2 4.2L18.5 8"/></svg>
                                    </button>
                                    <span class="u008-tip" role="status"></span>
                                </div>
                            </div>
                        </td>
                        <td class="py-3.5 px-4">
                            <div class="font-semibold text-on-surface"><c:out value="${v.discountLabel}"/> · Từ <c:out value="${v.minOrderFormatted}"/></div>
                            <div class="text-[11px] text-on-surface-variant mt-0.5"><c:out value="${v.description}"/></div>
                            <c:if test="${not empty v.conditionLabel}">
                                <div class="text-[11px] text-on-surface-variant mt-0.5"><c:out value="${v.conditionLabel}"/><c:if test="${not empty v.categorySlugs}"> (<c:out value="${v.categorySlugs}"/>)</c:if></div>
                            </c:if>
                        </td>
                        <td class="py-3.5 px-4 font-mono text-on-surface">${v.usedCount} / ${v.usageLimit}</td>
                        <td class="py-3.5 px-4 font-mono text-on-surface-variant"><c:out value="${v.validUntil}"/></td>
                        <td class="py-3.5 px-4 text-right">
                            <form action="${ctx}/admin/vouchers/${v.id}/toggle" method="post" class="inline m-0">
                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                <button type="submit" class="px-2.5 py-1 rounded-full ${v.active && !v.exhausted ? 'tc-mint-pill' : 'bg-surface-container text-on-surface-variant'} text-[11px] font-semibold border-0">
                                    ${v.exhausted ? 'Hết lượt' : (v.active ? 'Đang chạy' : 'Tạm dừng')}
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<div id="admin-create-voucher-modal" role="dialog" aria-modal="true" aria-labelledby="admin-create-voucher-title"
     class="tc-admin-modal-overlay">
    <div class="tc-admin-modal-dialog border border-outline-variant">
        <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
            <h2 id="admin-create-voucher-title" class="text-base font-headline font-bold text-on-surface mb-0">Phát hành mã ưu đãi mới</h2>
            <button type="button" data-close-modal="admin-create-voucher-modal" aria-label="Đóng"
                    class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                    style="cursor:pointer;">×</button>
        </div>
        <form action="${ctx}/admin/vouchers" method="post" class="p-5 space-y-3 text-xs m-0 overflow-y-auto">
            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
                <div><label for="vch-code" class="block font-semibold mb-1">Mã voucher</label><input id="vch-code" name="code" type="text" required placeholder="VD: SUMMER300" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono uppercase text-on-surface"></div>
                <div><label for="vch-valid-until" class="block font-semibold mb-1">Hạn sử dụng</label><input id="vch-valid-until" name="validUntil" type="text" value="31/12/2027" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface"></div>
            </div>
            <div><label for="vch-desc" class="block font-semibold mb-1">Mô tả ưu đãi</label><input id="vch-desc" name="description" type="text" placeholder="Giảm cho đơn Laptop & Phụ kiện" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface"></div>
            <div class="grid grid-cols-2 gap-2.5">
                <div>
                    <label for="vch-type" class="block font-semibold mb-1">Loại giảm</label>
                    <select id="vch-type" name="discountType" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                        <option value="FIXED">Số tiền cố định (₫)</option>
                        <option value="PERCENT">Phần trăm (%)</option>
                    </select>
                </div>
                <div><label for="vch-value" class="block font-semibold mb-1">Giá trị giảm</label><input id="vch-value" name="discountValue" type="number" required min="1" value="300000" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface"></div>
            </div>
            <div class="grid grid-cols-2 gap-2.5">
                <div><label for="vch-min-order" class="block font-semibold mb-1">Đơn tối thiểu (₫)</label><input id="vch-min-order" name="minOrderAmount" type="number" min="0" value="5000000" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface"></div>
                <div><label for="vch-limit" class="block font-semibold mb-1">Giới hạn lượt</label><input id="vch-limit" name="usageLimit" type="number" min="1" value="200" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface"></div>
            </div>
            <div class="grid grid-cols-2 gap-2.5">
                <div>
                    <label for="vch-payment" class="block font-semibold mb-1">Cách thanh toán</label>
                    <select id="vch-payment" name="paymentMethod" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                        <option value="">Tất cả</option>
                        <option value="VNPAY">Chỉ VNPay</option>
                        <option value="COD">Chỉ tiền mặt (COD)</option>
                    </select>
                </div>
                <div>
                    <label for="vch-fulfillment" class="block font-semibold mb-1">Hình thức nhận</label>
                    <select id="vch-fulfillment" name="fulfillmentType" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                        <option value="">Tất cả</option>
                        <option value="PICKUP">Chỉ nhận tại quầy</option>
                        <option value="DELIVERY">Chỉ giao tận nơi</option>
                    </select>
                </div>
            </div>
            <div class="grid grid-cols-2 gap-2.5">
                <div>
                    <label for="vch-region" class="block font-semibold mb-1">Áp dụng theo vùng</label>
                    <select id="vch-region" name="region" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                        <option value="">Toàn quốc</option>
                        <option value="NORTH">Miền Bắc</option>
                        <option value="CENTRAL">Miền Trung</option>
                        <option value="SOUTH">Miền Nam</option>
                    </select>
                </div>
                <div>
                    <label for="vch-store" class="block font-semibold mb-1">Áp dụng theo chi nhánh</label>
                    <select id="vch-store" name="storeCode" class="w-full h-9 px-2.5 rounded-xl border border-outline-variant bg-surface text-on-surface">
                        <option value="">Tất cả chi nhánh</option>
                        <c:forEach var="st" items="${stores}">
                            <option value="<c:out value='${st.code}'/>"><c:out value="${st.code}"/> · <c:out value="${st.city}"/></option>
                        </c:forEach>
                    </select>
                </div>
            </div>
            <fieldset class="border-0 p-0 m-0">
                <legend class="block text-xs font-semibold mb-1">Danh mục áp dụng (bỏ trống là tất cả)</legend>
                <div class="flex flex-wrap gap-x-4 gap-y-1.5">
                    <c:forEach var="cat" items="${categories}">
                        <label class="inline-flex items-center gap-2 cursor-pointer"><input type="checkbox" name="categorySlugs" value="<c:out value='${cat.slug}'/>" class="mr-1"><span><c:out value="${cat.name}"/></span></label>
                    </c:forEach>
                </div>
            </fieldset>
            <div class="flex items-center justify-end gap-2 pt-2">
                <button type="button" data-close-modal="admin-create-voucher-modal"
                        class="h-10 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Hủy</button>
                <button type="submit" class="h-10 px-5 rounded-xl bg-primary hover:bg-primary-container text-white font-semibold border-0">Phát hành voucher</button>
            </div>
        </form>
    </div>
</div>

<script>
(function () {
    var modal = document.getElementById('admin-create-voucher-modal');
    var openBtn = document.getElementById('open-create-voucher-btn');
    if (!modal || !openBtn) return;
    function open() { modal.classList.add('is-open'); }
    function close() { modal.classList.remove('is-open'); }
    openBtn.addEventListener('click', open);
    modal.addEventListener('click', function (e) {
        if (e.target === modal || e.target.closest('[data-close-modal="admin-create-voucher-modal"]')) close();
    });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && modal.classList.contains('is-open')) close();
    });
})();
</script>
</body>
</html>
