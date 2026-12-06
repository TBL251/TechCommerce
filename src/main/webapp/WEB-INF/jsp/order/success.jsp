<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Kết quả Đặt hàng & Thanh toán - TechCommerce</title>
    
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="flex-1 flex items-center justify-center px-4 sm:px-6 py-12">
<section class="w-full max-w-[640px] bg-surface-container-lowest border border-outline-variant rounded-xl p-9">
<!-- Success Icon & Heading -->
<div class="flex flex-col items-center text-center mb-7">
<div class="w-14 h-14 rounded-full bg-secondary-container text-on-secondary-container flex items-center justify-center mb-4">
<span class="material-symbols-outlined text-[30px]" style="font-variation-settings: 'FILL' 1;">check_circle</span>
</div>
<h1 class="font-headline-md text-headline-md text-on-surface mb-2">
          Đặt hàng &amp; Thanh toán thành công
        </h1>
<p class="font-body-md text-body-md text-on-surface-variant max-w-md">
          Đơn hàng của bạn đang được chi nhánh HN-01 chuẩn bị sẵn sàng tại quầy sau 15 phút.
        </p>
</div>
<!-- 5-Row Summary Box -->
<div class="bg-background border border-outline-variant rounded-xl p-5 mb-6 space-y-3.5">
<div class="flex items-center justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Mã đơn hàng</span>
<span class="font-mono text-body-md font-bold text-primary">#TC-20261206-018</span>
</div>
<div class="flex items-center justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Trạng thái thanh toán</span>
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md">
<span class="w-1.5 h-1.5 rounded-full bg-on-secondary-container"></span>
            VNPay · Đã thanh toán (Mã GD: VNP1429831)
          </span>
</div>
<div class="flex items-center justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Điểm nhận hàng</span>
<span class="font-body-md text-body-md font-medium text-on-surface text-right">HN-01 · 128 Xuân Thủy, Cầu Giấy, Hà Nội</span>
</div>
<div class="flex items-center justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Hạn giữ hàng tại quầy</span>
<span class="font-body-md text-body-md font-medium text-on-surface">Trước 18:00 hôm nay (06/12/2026)</span>
</div>
<div class="pt-3 border-t border-outline-variant flex items-center justify-between gap-4">
<span class="font-title-md text-title-md text-on-surface">Tổng tiền đã thanh toán</span>
<span class="font-mono text-title-md font-bold text-on-surface">29.980.000₫</span>
</div>
</div>
<!-- Compact 2-Item Receipt Summary -->
<div class="mb-7">
<h2 class="font-label-md text-label-md text-on-surface-variant uppercase tracking-wider mb-3">
          Chi tiết đơn hàng
        </h2>
<div class="divide-y divide-outline-variant border border-outline-variant rounded-xl bg-surface-container-lowest">
<div class="flex items-center justify-between gap-4 px-4 py-3">
<span class="font-body-md text-body-md text-on-surface">1× MacBook Air 13" M3 8GB/256GB · Midnight</span>
<span class="font-mono text-body-md text-on-surface shrink-0">27.990.000₫</span>
</div>
<div class="flex items-center justify-between gap-4 px-4 py-3">
<span class="font-body-md text-body-md text-on-surface">1× Chuột Logitech MX Master 3S</span>
<span class="font-mono text-body-md text-on-surface shrink-0">2.490.000₫</span>
</div>
<div class="flex items-center justify-between gap-4 px-4 py-2.5 bg-surface-container-low rounded-b-xl">
<span class="font-body-sm text-body-sm text-on-secondary-container font-medium">Mã giảm giá TECH500K</span>
<span class="font-mono text-body-sm text-on-secondary-container font-medium shrink-0">-500.000₫</span>
</div>
</div>
</div>
<!-- 2-Button Action Row -->
<div class="flex flex-col sm:flex-row items-center gap-3">
<a class="w-full sm:flex-1 inline-flex items-center justify-center gap-2 px-5 py-3 rounded-lg bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg transition-colors" href="${ctx}/orders">
<span>Theo dõi đơn hàng</span>
<span class="material-symbols-outlined text-[18px]">arrow_forward</span>
</a>
<a class="w-full sm:flex-1 inline-flex items-center justify-center gap-2 px-5 py-3 rounded-lg border border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low text-on-surface font-label-lg text-label-lg transition-colors" href="${ctx}/products">
<span>Tiếp tục mua sắm</span>
</a>
</div>
</section>
</div>

</body>
</html>
