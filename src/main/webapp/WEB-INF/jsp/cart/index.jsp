<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Giỏ hàng - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<section class="w-full py-6 sm:py-8 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-6">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
                <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Giỏ hàng của bạn</h1>
                <p class="text-xs text-on-surface-variant mb-0">
                    Kiểm tra số lượng, áp dụng mã giảm giá và chọn nhận tại quầy sau 15 phút ở bước thanh toán.
                </p>
            </div>
            <a href="${ctx}/products" class="text-xs font-semibold text-primary text-decoration-none hover:underline inline-flex items-center gap-1">
                <span class="material-symbols-outlined text-[16px]">arrow_back</span>
                <span>Tiếp tục xem sản phẩm</span>
            </a>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
            <!-- Cart Items -->
            <div class="lg:col-span-8 space-y-4">
                <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high divide-y divide-surface-container">
                    <c:forEach var="item" items="${cartItems}" varStatus="st">
                        <div class="p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4" data-cart-row data-unit-price="${item.priceValue()}">
                            <div class="flex items-center gap-3.5 min-w-0">
                                <div class="w-16 h-16 rounded-xl overflow-hidden bg-white border border-surface-container shrink-0">
                                    <img src="<c:out value='${item.imageUrl()}'/>" alt="<c:out value='${item.name()}'/>"
                                         class="w-full h-full object-cover" loading="lazy">
                                </div>
                                <div class="min-w-0">
                                    <a href="${ctx}/products/${item.slug()}" class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none truncate">
                                        <c:out value="${item.name()}"/>
                                    </a>
                                    <div class="font-mono text-[11px] text-on-surface-variant mt-0.5"><c:out value="${item.sku()}"/> · <c:out value="${item.badgeText()}"/></div>
                                    <div class="font-mono text-sm font-bold text-primary mt-1"><c:out value="${item.priceText()}"/></div>
                                </div>
                            </div>

                            <div class="flex items-center justify-between sm:justify-end gap-3 shrink-0">
                                <div class="inline-flex items-center rounded-xl border border-surface-container-high bg-surface">
                                    <button type="button" data-qty-delta="-1" aria-label="Giảm số lượng"
                                            class="w-8 h-8 inline-flex items-center justify-center text-on-surface hover:text-primary bg-transparent border-0">−</button>
                                    <span data-qty-val class="w-8 text-center font-mono text-xs font-bold text-on-surface">1</span>
                                    <button type="button" data-qty-delta="1" aria-label="Tăng số lượng"
                                            class="w-8 h-8 inline-flex items-center justify-center text-on-surface hover:text-primary bg-transparent border-0">+</button>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>

                <!-- Saved for Later -->
                <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-3">
                    <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Để dành mua sau</h2>
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                        <c:forEach var="sv" items="${savedItems}">
                            <div class="rounded-xl border border-surface-container p-3 flex items-center justify-between gap-3">
                                <div class="min-w-0">
                                    <div class="text-xs font-semibold text-on-surface truncate"><c:out value="${sv.name()}"/></div>
                                    <div class="font-mono text-xs font-bold text-primary mt-0.5"><c:out value="${sv.priceText()}"/></div>
                                </div>
                                <a href="${ctx}/products/${sv.slug()}" class="px-2.5 py-1.5 rounded-lg bg-primary-fixed text-primary text-[11px] font-semibold text-decoration-none shrink-0">
                                    Xem máy
                                </a>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>

            <!-- Summary Sidebar -->
            <aside class="lg:col-span-4 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4">
                <h2 class="text-base font-headline font-bold text-on-surface mb-0">Tóm tắt đơn hàng</h2>

                <!-- Voucher Preview -->
                <div class="space-y-1.5">
                    <label for="voucher-code" class="text-xs font-medium text-on-surface-variant">Mã giảm giá (thử: <span class="font-mono text-primary">TECH500</span>)</label>
                    <div class="flex gap-2">
                        <input id="voucher-code" type="text" placeholder="Nhập mã ưu đãi"
                               class="flex-1 h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-xs uppercase text-on-surface focus:outline-none focus:border-primary">
                        <button type="button" id="apply-voucher-btn"
                                class="h-9 px-3.5 rounded-xl bg-surface-container-low hover:bg-primary-fixed text-primary text-xs font-semibold border-0 transition-colors">
                            Áp dụng
                        </button>
                    </div>
                    <p id="voucher-status" class="text-[11px] text-secondary mb-0 hidden"></p>
                </div>

                <dl class="space-y-2 text-xs pt-2 border-t border-surface-container mb-0">
                    <div class="flex justify-between">
                        <dt class="text-on-surface-variant font-normal">Tạm tính</dt>
                        <dd id="cart-subtotal" class="font-mono font-semibold text-on-surface mb-0">53.880.000đ</dd>
                    </div>
                    <div class="flex justify-between">
                        <dt class="text-on-surface-variant font-normal">Giảm giá voucher</dt>
                        <dd id="cart-discount" class="font-mono font-semibold text-secondary mb-0">0đ</dd>
                    </div>
                    <div class="flex justify-between">
                        <dt class="text-on-surface-variant font-normal">Phí vận chuyển</dt>
                        <dd class="font-mono font-semibold text-secondary mb-0">Miễn phí</dd>
                    </div>
                    <div class="flex justify-between pt-2.5 border-t border-surface-container text-sm">
                        <dt class="font-headline font-bold text-on-surface">Tổng thanh toán</dt>
                        <dd id="cart-total" class="font-mono font-bold text-primary mb-0">53.880.000đ</dd>
                    </div>
                </dl>

                <a href="${ctx}/checkout"
                   class="w-full h-11 rounded-xl bg-primary-container hover:bg-primary text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 shadow-sm text-decoration-none transition-colors">
                    <span>Tiến hành thanh toán</span>
                    <span class="material-symbols-outlined text-[18px]">arrow_forward</span>
                </a>
                <p class="text-[11px] text-on-surface-variant text-center mb-0">Đã bao gồm VAT · Hỗ trợ xuất hóa đơn công ty</p>
            </aside>
        </div>
    </div>
</section>

<script>
    (function () {
        var discount = 0;
        function fmt(v) { return v.toLocaleString('vi-VN') + 'đ'; }
        function recalc() {
            var sub = 0;
            document.querySelectorAll('[data-cart-row]').forEach(function (row) {
                var price = Number(row.dataset.unitPrice || 0);
                var qty = Number((row.querySelector('[data-qty-val]') || {}).textContent || 1);
                sub += price * qty;
            });
            var total = Math.max(0, sub - discount);
            var s = document.getElementById('cart-subtotal');
            var d = document.getElementById('cart-discount');
            var t = document.getElementById('cart-total');
            if (s) s.textContent = fmt(sub);
            if (d) d.textContent = discount > 0 ? '-' + fmt(discount) : '0đ';
            if (t) t.textContent = fmt(total);
        }
        document.querySelectorAll('[data-qty-delta]').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var row = btn.closest('[data-cart-row]');
                var valEl = row && row.querySelector('[data-qty-val]');
                if (!valEl) return;
                var next = Math.max(1, Math.min(9, Number(valEl.textContent || 1) + Number(btn.dataset.qtyDelta)));
                valEl.textContent = String(next);
                recalc();
            });
        });
        var vBtn = document.getElementById('apply-voucher-btn');
        if (vBtn) {
            vBtn.addEventListener('click', function () {
                var code = (document.getElementById('voucher-code').value || '').trim().toUpperCase();
                var st = document.getElementById('voucher-status');
                if (code === 'TECH500') {
                    discount = 500000;
                    st.textContent = 'Đã áp dụng mã TECH500 (-500.000đ).';
                    st.className = 'text-[11px] text-secondary mb-0';
                } else if (code === 'PICKUP15') {
                    discount = 200000;
                    st.textContent = 'Đã áp dụng mã PICKUP15 (-200.000đ).';
                    st.className = 'text-[11px] text-secondary mb-0';
                } else {
                    discount = 0;
                    st.textContent = 'Mã chưa hợp lệ. Thử TECH500 hoặc PICKUP15.';
                    st.className = 'text-[11px] text-error mb-0';
                }
                recalc();
            });
        }
        recalc();
    })();
</script>
</body>
</html>
