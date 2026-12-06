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
    <div class="flex items-center justify-between flex-wrap gap-2">
        <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface mb-0">Thanh toán đơn hàng</h1>
        <a href="${ctx}/cart" class="text-xs font-semibold text-primary text-decoration-none hover:underline">← Quay lại giỏ hàng</a>
    </div>

    <form action="${ctx}/checkout" method="post" class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start m-0">
        <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
        <input type="hidden" name="voucherCode" value="<c:out value='${appliedVoucher}'/>"/>

        <!-- Left Form (8 cols) -->
        <div class="lg:col-span-8 space-y-5">
            <!-- 1. Hình thức nhận hàng -->
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">1. Hình thức nhận hàng</h2>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <label class="p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 cursor-pointer flex items-start gap-3">
                        <input type="radio" name="fulfillmentType" value="PICKUP" checked class="mt-0.5 accent-[#2563EB]">
                        <div class="text-xs">
                            <div class="font-semibold text-on-surface">Nhận tại quầy chi nhánh (15 phút)</div>
                            <div class="text-on-surface-variant mt-0.5">Kiểm tra nguyên seal trực tiếp, miễn phí giữ máy 24 giờ.</div>
                        </div>
                    </label>
                    <label class="p-4 rounded-xl border border-outline-variant hover:border-primary cursor-pointer flex items-start gap-3">
                        <input type="radio" name="fulfillmentType" value="DELIVERY" class="mt-0.5 accent-[#2563EB]">
                        <div class="text-xs">
                            <div class="font-semibold text-on-surface">Giao tận nơi tiêu chuẩn</div>
                            <div class="text-on-surface-variant mt-0.5">Giao nội thành trong 2 giờ, miễn phí vận chuyển.</div>
                        </div>
                    </label>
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
                        <input id="checkout-phone" name="customerPhone" type="tel" required value="0901000004"
                               class="w-full h-10 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-xs text-on-surface">
                    </div>
                    <div>
                        <label for="checkout-address" class="block text-xs font-semibold text-on-surface mb-1">Địa chỉ giao (nếu giao tận nơi)</label>
                        <input id="checkout-address" name="shippingAddress" type="text" placeholder="Số nhà, đường, quận/huyện"
                               class="w-full h-10 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface">
                    </div>
                </div>
            </div>

            <!-- 2. Phương thức thanh toán -->
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">2. Phương thức thanh toán</h2>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <label class="p-4 rounded-xl border-2 border-secondary bg-secondary-container/40 cursor-pointer flex items-start gap-3">
                        <input type="radio" name="paymentMethod" value="VNPAY" checked class="mt-0.5 accent-[#14B8A6]">
                        <div class="text-xs">
                            <div class="font-semibold text-on-surface">VNPay QR / Thẻ nội địa</div>
                            <div class="text-on-surface-variant mt-0.5">Xác nhận tự động, ưu tiên giữ tồn kho ngay lập tức.</div>
                        </div>
                    </label>
                    <label class="p-4 rounded-xl border border-outline-variant hover:border-primary cursor-pointer flex items-start gap-3">
                        <input type="radio" name="paymentMethod" value="COD" class="mt-0.5 accent-[#2563EB]">
                        <div class="text-xs">
                            <div class="font-semibold text-on-surface">Thanh toán tại quầy / COD</div>
                            <div class="text-on-surface-variant mt-0.5">Kiểm tra thiết bị rồi thanh toán tiền mặt hoặc thẻ.</div>
                        </div>
                    </label>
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
                            <div class="font-mono text-[11px] text-on-surface-variant"><c:out value="${line.product().sku}"/> × ${line.quantity()}</div>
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
            <button type="submit" ${empty cartLines ? 'disabled' : ''}
                    class="w-full h-11 rounded-xl bg-primary hover:bg-primary-container disabled:opacity-50 text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 border-0 shadow-sm transition-colors">
                <span class="material-symbols-outlined text-[18px]">lock</span>
                <span>Xác nhận đặt hàng</span>
            </button>
        </aside>
    </form>
</div>
</body>
</html>
