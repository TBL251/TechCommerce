<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đặt hàng &amp; Thanh toán - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Stitch 11 Checkout Layout wired to Real POST /checkout DB Order Creation -->
<div class="w-full max-w-7xl mx-auto px-4 sm:px-6 py-6 sm:py-8 space-y-6">
    <!-- Lucian UX/UI Prompt #444 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#444 -->
    <div class="max-w-lg mx-auto">
        <div class="ux u444" data-steps="Giỏ hàng|Thanh toán|Hoàn tất" data-current="1" data-links="${ctx}/cart|${ctx}/checkout|">
            <ol class="u444-st" aria-label="Tiến trình đặt hàng"></ol>
            <p class="u444-live" role="status"></p>
        </div>
    </div>

    <div class="flex items-center justify-between flex-wrap gap-2">
        <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface mb-0">Thanh toán đơn hàng</h1>
        <a href="${ctx}/cart" class="text-xs font-semibold text-primary text-decoration-none hover:underline">← Quay lại giỏ hàng</a>
    </div>

    <form action="${ctx}/checkout" method="post" class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start m-0">
        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
        <input type="hidden" name="voucherCode" value="<c:out value='${appliedVoucher}'/>"/>
        <input type="hidden" name="checkoutToken" value="<c:out value='${checkoutToken}'/>"/>

        <!-- Left Form (8 cols) -->
        <div class="lg:col-span-8 space-y-5">
            <!-- 1. Hình thức nhận hàng (Lucian #443 radio cards) -->
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">1. Hình thức nhận hàng</h2>
                <!-- Lucian UX/UI Prompt #443 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#443 -->
                <div class="ux u443">
                    <div class="u443-ls" role="radiogroup" aria-label="Hình thức nhận hàng">
                        <i class="u443-ring" aria-hidden="true"></i>
                        <label class="u443-c is-sel">
                            <input type="radio" name="fulfillmentType" value="PICKUP" checked>
                            <span class="u443-mk is-pickup" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M3 9l1.5-5h15L21 9M4 9v10a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1V9M9 20v-6h6v6"/></svg></span>
                            <span class="u443-nm"><b>Nhận tại quầy chi nhánh (15 phút)</b><small>Kiểm tra nguyên seal trực tiếp, miễn phí giữ máy 24 giờ.</small></span>
                            <span class="u443-rd" aria-hidden="true"></span>
                        </label>
                        <label class="u443-c">
                            <input type="radio" name="fulfillmentType" value="DELIVERY">
                            <span class="u443-mk is-delivery" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M1 4h14v11H1zM15 8h4l3 4v3h-7z"/><circle cx="5.5" cy="17.5" r="2"/><circle cx="18.5" cy="17.5" r="2"/></svg></span>
                            <span class="u443-nm"><b>Giao tận nơi tiêu chuẩn</b><small>Giao nội thành trong 2 giờ, miễn phí vận chuyển.</small></span>
                            <span class="u443-rd" aria-hidden="true"></span>
                        </label>
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-1">
                    <div>
                        <label for="checkout-store" class="block text-xs font-semibold text-on-surface mb-1">Chi nhánh phục vụ</label>
                        <select id="checkout-store" name="storeId"
                                class="w-full h-10 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                            <c:forEach var="st" items="${stores}">
                                <option value="${st.id}" ${not empty currentStore && currentStore.id == st.id ? 'selected' : ''}>
                                    <c:out value="${st.code}"/> · <c:out value="${st.name}"/> (<c:out value="${st.city}"/>)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label for="checkout-name" class="block text-xs font-semibold text-on-surface mb-1">Người nhận hàng</label>
                        <input id="checkout-name" name="customerName" type="text" required
                               value="<c:out value='${not empty currentUser ? currentUser.fullName : ""}'/>"
                               placeholder="Họ và tên người nhận"
                               class="w-full h-10 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                    </div>
                    <div>
                        <label for="checkout-phone" class="block text-xs font-semibold text-on-surface mb-1">Số điện thoại</label>
                        <input id="checkout-phone" name="customerPhone" type="tel" required pattern="0[0-9]{9,10}"
                               value="<c:out value='${checkoutPhone}'/>" placeholder="09xxxxxxxx"
                               class="w-full h-10 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-xs text-on-surface">
                    </div>
                    <div id="checkout-address-group" hidden>
                        <label for="checkout-address" class="block text-xs font-semibold text-on-surface mb-1">Địa chỉ giao hàng <span class="text-error">*</span></label>
                        <input id="checkout-address" name="shippingAddress" type="text"
                               value="<c:out value='${checkoutAddress}'/>" placeholder="Số nhà, đường, quận/huyện, tỉnh/thành"
                               class="w-full h-10 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                    </div>
                </div>
            </div>

            <!-- 2. Phương thức thanh toán (Lucian #443 radio cards) -->
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">2. Phương thức thanh toán</h2>
                <!-- Lucian UX/UI Prompt #443 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#443 -->
                <div class="ux u443">
                    <div class="u443-ls" role="radiogroup" aria-label="Phương thức thanh toán">
                        <i class="u443-ring" aria-hidden="true"></i>
                        <label class="u443-c is-sel">
                            <input type="radio" name="paymentMethod" value="VNPAY" checked>
                            <span class="u443-mk is-vnpay" aria-hidden="true">VNPay</span>
                            <span class="u443-nm"><b>VNPay QR / Thẻ nội địa</b><small>Xác nhận tự động, ưu tiên giữ tồn kho ngay lập tức.</small></span>
                            <span class="u443-rd" aria-hidden="true"></span>
                        </label>
                        <label class="u443-c">
                            <input type="radio" name="paymentMethod" value="COD">
                            <span class="u443-mk is-cod" aria-hidden="true"><svg viewBox="0 0 24 24"><rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/></svg></span>
                            <span class="u443-nm"><b>Thanh toán tại quầy / COD</b><small>Kiểm tra thiết bị rồi thanh toán tiền mặt hoặc thẻ.</small></span>
                            <span class="u443-rd" aria-hidden="true"></span>
                        </label>
                    </div>
                </div>
            </div>
        </div>

        <!-- Right Order Summary (4 cols) -->
        <aside class="lg:col-span-4 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4">
            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Tóm tắt đơn hàng</h2>
            <div class="divide-y divide-outline-variant/40 text-xs">
                <c:forEach var="line" items="${cartLines}">
                    <div class="py-2.5 flex items-center justify-between gap-3">
                        <div class="min-w-0">
                            <div class="font-semibold text-on-surface truncate"><c:out value="${line.product().name}"/></div>
                            <div class="font-mono text-[11px] text-on-surface-variant"><c:out value="${line.sku}"/> × ${line.quantity()}</div>
                            <c:if test="${not empty line.variantLabel}"><div class="text-[11px] text-on-surface-variant"><c:out value="${line.variantLabel}"/></div></c:if>
                        </div>
                        <span class="font-mono font-semibold text-on-surface shrink-0"><c:out value="${line.lineTotalFormatted}"/></span>
                    </div>
                </c:forEach>
            </div>
            <dl class="space-y-2 text-xs pt-2 border-t border-outline-variant/50 mb-0">
                <div class="flex justify-between"><dt class="text-on-surface-variant font-normal">Tạm tính</dt><dd class="font-mono font-semibold text-on-surface mb-0"><c:out value="${subtotalFormatted}"/></dd></div>
                <div class="flex justify-between"><dt class="text-on-surface-variant font-normal">Giảm giá <c:if test="${not empty appliedVoucher}">(<c:out value="${appliedVoucher}"/>)</c:if></dt><dd class="font-mono font-semibold text-secondary mb-0">-${discountFormatted}</dd></div>
                <div class="flex justify-between pt-2 border-t border-outline-variant/50 text-base">
                    <dt class="font-headline font-bold text-on-surface">Thanh toán</dt>
                    <dd class="font-mono font-bold text-primary mb-0"><c:out value="${totalFormatted}"/></dd>
                </div>
            </dl>
            <c:if test="${not empty voucherCondition}"><p class="text-[11px] text-on-surface-variant mb-0"><c:out value="${voucherCondition}"/></p></c:if>
            <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
            <div class="ux u438" data-busy-text="Đang tạo đơn hàng…">
                <button type="submit" ${empty cartLines ? 'disabled' : ''} class="u438-b" data-s="idle">
                    <span class="u438-l"><span class="material-symbols-outlined text-[18px]">lock</span><span>Xác nhận đặt hàng</span></span>
                    <i class="u438-sp" aria-hidden="true"></i>
                    <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-9.5"/></svg>
                    <i class="u438-ring" aria-hidden="true"></i>
                </button>
                <p class="u438-live" role="status"></p>
            </div>
        </aside>
    </form>
</div>
<script>
    (function () {
        var group = document.getElementById('checkout-address-group');
        var input = document.getElementById('checkout-address');
        var radios = document.querySelectorAll('input[name="fulfillmentType"]');
        if (!group || !input || !radios.length) return;
        function syncFulfillment() {
            var checked = document.querySelector('input[name="fulfillmentType"]:checked');
            var isDelivery = checked && checked.value === 'DELIVERY';
            group.hidden = !isDelivery;
            input.required = isDelivery;
        }
        radios.forEach(function (r) { r.addEventListener('change', syncFulfillment); });
        syncFulfillment();
    })();
</script>
</body>
</html>
