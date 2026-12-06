<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Thanh toán &amp; Nhận hàng - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<section class="w-full py-6 sm:py-8 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-7xl mx-auto space-y-6">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2">
            <div>
                <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Thanh toán đơn hàng</h1>
                <p class="text-xs text-on-surface-variant mb-0">Chọn nhận tại chi nhánh sau 15 phút hoặc giao hàng tận nơi, thanh toán qua VNPay QR hoặc COD.</p>
            </div>
            <a href="${ctx}/cart" class="text-xs font-semibold text-primary text-decoration-none hover:underline">← Quay lại giỏ hàng</a>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
            <!-- Left Form -->
            <div class="lg:col-span-8 space-y-5">
                <!-- 1. Fulfillment Method -->
                <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4">
                    <h2 class="text-sm font-headline font-bold text-on-surface mb-0">1. Hình thức nhận hàng</h2>
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                        <label class="p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 cursor-pointer flex items-start gap-3">
                            <input type="radio" name="fulfillment" value="PICKUP" checked class="mt-0.5 accent-[#3B82F6]">
                            <div class="text-xs">
                                <div class="font-semibold text-on-surface">Nhận tại chi nhánh (15 phút)</div>
                                <div class="text-on-surface-variant mt-0.5">Kiểm tra seal trực tiếp tại quầy, miễn phí giữ máy 24 giờ.</div>
                            </div>
                        </label>
                        <label class="p-4 rounded-xl border border-surface-container-high hover:border-primary cursor-pointer flex items-start gap-3">
                            <input type="radio" name="fulfillment" value="DELIVERY" class="mt-0.5 accent-[#3B82F6]">
                            <div class="text-xs">
                                <div class="font-semibold text-on-surface">Giao tận nơi tiêu chuẩn</div>
                                <div class="text-on-surface-variant mt-0.5">Giao nội thành trong 2 giờ, miễn phí đơn từ 5.000.000đ.</div>
                            </div>
                        </label>
                    </div>

                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-1">
                        <div>
                            <label for="pickup-branch" class="block text-xs font-semibold text-on-surface mb-1">Chi nhánh phục vụ</label>
                            <select id="pickup-branch"
                                    class="w-full h-10 px-3 rounded-xl border border-surface-container-high bg-surface text-xs text-on-surface focus:outline-none focus:border-primary">
                                <c:forEach var="st" items="${stores}">
                                    <option value="${st.code}" ${not empty currentStore && currentStore.id == st.id ? 'selected' : ''}>
                                        <c:out value="${st.code}"/> · <c:out value="${st.name}"/> (<c:out value="${st.city}"/>)
                                    </option>
                                </c:forEach>
                                <c:if test="${empty stores}">
                                    <option value="HN-01">HN-01 · Chi nhánh Cầu Giấy (Hà Nội)</option>
                                    <option value="HCM-01">HCM-01 · Chi nhánh Quận 1 (TP.HCM)</option>
                                    <option value="DN-01">DN-01 · Chi nhánh Hải Châu (Đà Nẵng)</option>
                                </c:if>
                            </select>
                        </div>
                        <div>
                            <label for="receiver-phone" class="block text-xs font-semibold text-on-surface mb-1">Số điện thoại nhận thông báo</label>
                            <input id="receiver-phone" type="tel" value="0912345678"
                                   class="w-full h-10 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-xs text-on-surface focus:outline-none focus:border-primary">
                        </div>
                    </div>
                </div>

                <!-- 2. Payment Method -->
                <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4">
                    <h2 class="text-sm font-headline font-bold text-on-surface mb-0">2. Phương thức thanh toán</h2>
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                        <label class="p-4 rounded-xl border-2 border-secondary bg-secondary-container/50 cursor-pointer flex items-start gap-3">
                            <input type="radio" name="paymentMethod" value="VNPAY" checked class="mt-0.5 accent-[#14B8A6]">
                            <div class="text-xs">
                                <div class="font-semibold text-on-surface">VNPay QR / Thẻ nội địa</div>
                                <div class="text-on-surface-variant mt-0.5">Xác nhận tự động tức thì, ưu tiên giữ máy ngay.</div>
                            </div>
                        </label>
                        <label class="p-4 rounded-xl border border-surface-container-high hover:border-primary cursor-pointer flex items-start gap-3">
                            <input type="radio" name="paymentMethod" value="COD" class="mt-0.5 accent-[#3B82F6]">
                            <div class="text-xs">
                                <div class="font-semibold text-on-surface">Thanh toán tại quầy / COD</div>
                                <div class="text-on-surface-variant mt-0.5">Thanh toán tiền mặt hoặc quẹt thẻ khi kiểm tra xong thiết bị.</div>
                            </div>
                        </label>
                    </div>
                </div>
            </div>

            <!-- Right Order Summary -->
            <aside class="lg:col-span-4 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4">
                <h2 class="text-base font-headline font-bold text-on-surface mb-0">Đơn hàng của bạn</h2>
                <div class="divide-y divide-surface-container text-xs">
                    <c:forEach var="item" items="${checkoutItems}">
                        <div class="py-2.5 flex items-center justify-between gap-3">
                            <div class="min-w-0">
                                <div class="font-semibold text-on-surface truncate"><c:out value="${item.name()}"/></div>
                                <div class="font-mono text-[11px] text-on-surface-variant"><c:out value="${item.sku()}"/> × 1</div>
                            </div>
                            <span class="font-mono font-semibold text-on-surface shrink-0"><c:out value="${item.priceText()}"/></span>
                        </div>
                    </c:forEach>
                </div>

                <dl class="space-y-2 text-xs pt-2 border-t border-surface-container mb-0">
                    <div class="flex justify-between">
                        <dt class="text-on-surface-variant font-normal">Tạm tính</dt>
                        <dd class="font-mono font-semibold text-on-surface mb-0">53.880.000đ</dd>
                    </div>
                    <div class="flex justify-between">
                        <dt class="text-on-surface-variant font-normal">Mã TECH500</dt>
                        <dd class="font-mono font-semibold text-secondary mb-0">-500.000đ</dd>
                    </div>
                    <div class="flex justify-between pt-2 border-t border-surface-container text-sm">
                        <dt class="font-headline font-bold text-on-surface">Thanh toán</dt>
                        <dd class="font-mono font-bold text-primary mb-0">53.380.000đ</dd>
                    </div>
                </dl>

                <a href="${ctx}/order/success?orderCode=TC-2026-0842"
                   class="w-full h-11 rounded-xl bg-primary-container hover:bg-primary text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 shadow-sm text-decoration-none transition-colors">
                    <span class="material-symbols-outlined text-[18px]">lock</span>
                    <span>Xác nhận đặt hàng</span>
                </a>
                <p class="text-[11px] text-on-surface-variant text-center mb-0">Đổi trả trực tuyến miễn phí trong 7 ngày nếu lỗi NSX.</p>
            </aside>
        </div>
    </div>
</section>
</body>
</html>
