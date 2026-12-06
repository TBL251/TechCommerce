<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đặt hàng & Thanh toán - TechCommerce</title>
    
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-8">
<div class="mb-6">
<h1 class="font-headline-md text-headline-md text-on-surface">Thanh toán</h1>
</div>
<div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
<!-- Left Column (7 cols) -->
<div class="lg:col-span-7 flex flex-col gap-5">
<!-- Card 1: Phương thức nhận hàng -->
<section class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6">
<h2 class="font-title-md text-title-md text-on-surface mb-4">1. Phương thức nhận hàng</h2>
<div class="grid grid-cols-1 sm:grid-cols-2 gap-4 mb-4">
<!-- Option A (Selected) -->
<button class="text-left p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 transition-all flex flex-col justify-between gap-2.5" id="delivery-pickup" onclick="selectDelivery('pickup')" type="button">
<div class="flex items-start justify-between gap-2 w-full">
<span class="font-label-lg text-label-lg text-on-surface">Nhận tại quầy sau 15 phút</span>
<span class="material-symbols-outlined text-primary text-[20px]" style="font-variation-settings: 'FILL' 1;">check_circle</span>
</div>
<span class="inline-flex items-center self-start px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-label-sm">
                Miễn phí · Giữ hàng tại HN-01 Cầu Giấy
              </span>
</button>
<!-- Option B (Unselected) -->
<button class="text-left p-4 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-outline transition-all flex flex-col justify-between gap-2.5" id="delivery-ship" onclick="selectDelivery('ship')" type="button">
<div class="flex items-start justify-between gap-2 w-full">
<span class="font-label-lg text-label-lg text-on-surface">Giao hàng tận nơi</span>
<span class="material-symbols-outlined text-outline-variant text-[20px]">radio_button_unchecked</span>
</div>
<span class="font-body-sm text-body-sm text-on-surface-variant">Từ sổ địa chỉ đã lưu</span>
</button>
</div>
<!-- Compact Recipient Row -->
<div class="flex items-center gap-2.5 px-3.5 py-2.5 rounded-lg bg-surface-container-low text-on-surface-variant font-body-sm text-body-sm">
<span class="material-symbols-outlined text-[18px] text-primary">location_on</span>
<span>Nguyễn Minh Anh · 0912 345 678 · Nhận tại 128 Xuân Thủy, Cầu Giấy (HN-01)</span>
</div>
</section>
<!-- Card 2: Phương thức thanh toán -->
<section class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6">
<h2 class="font-title-md text-title-md text-on-surface mb-4">2. Phương thức thanh toán</h2>
<div class="flex flex-col gap-3">
<!-- VNPay (Selected) -->
<button class="w-full text-left p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 transition-all flex items-center justify-between gap-4" id="pay-vnpay" onclick="selectPayment('vnpay')" type="button">
<div class="flex items-center gap-3">
<span class="material-symbols-outlined text-primary text-[20px]" style="font-variation-settings: 'FILL' 1;">radio_button_checked</span>
<span class="font-label-lg text-label-lg text-on-surface">Thanh toán trực tuyến VNPay</span>
</div>
<span class="px-2.5 py-0.5 rounded-md bg-primary-fixed text-primary font-label-sm text-label-sm">VNPay</span>
</button>
<!-- COD (Unselected) -->
<button class="w-full text-left p-4 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-outline transition-all flex items-center justify-between gap-4" id="pay-cod" onclick="selectPayment('cod')" type="button">
<div class="flex items-center gap-3">
<span class="material-symbols-outlined text-outline-variant text-[20px]">radio_button_unchecked</span>
<span class="font-label-lg text-label-lg text-on-surface">Thanh toán khi nhận hàng (COD)</span>
</div>
</button>
</div>
</section>
<!-- Card 3: Ghi chú đơn hàng -->
<section class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6">
<label class="block font-title-md text-title-md text-on-surface mb-3" for="order-note">Ghi chú đơn hàng</label>
<input class="w-full bg-surface-container-low border border-outline-variant rounded-xl px-4 py-2.5 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:ring-2 focus:ring-primary focus:border-primary focus:bg-surface-container-lowest transition-all" id="order-note" placeholder="Ghi chú xuất hóa đơn VAT hoặc giờ ghé quầy..." type="text"/>
</section>
</div>
<!-- Right Column (5 cols) -->
<aside class="lg:col-span-5">
<div class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 sticky top-[92px]">
<h2 class="font-title-lg text-title-lg text-on-surface mb-4">Tóm tắt đơn hàng</h2>
<!-- Compact List of 2 Items -->
<div class="divide-y divide-outline-variant/60 mb-5">
<div class="py-3 flex items-center justify-between gap-4">
<div class="min-w-0">
<p class="font-label-lg text-label-lg text-on-surface truncate">1× MacBook Air 13" M3</p>
<p class="font-body-sm text-body-sm text-on-surface-variant">8GB / 256GB · Midnight</p>
</div>
<span class="font-label-lg text-label-lg text-on-surface shrink-0">27.990.000₫</span>
</div>
<div class="py-3 flex items-center justify-between gap-4">
<div class="min-w-0">
<p class="font-label-lg text-label-lg text-on-surface truncate">1× Logitech MX Master 3S</p>
<p class="font-body-sm text-body-sm text-on-surface-variant">Graphite · Không dây</p>
</div>
<span class="font-label-lg text-label-lg text-on-surface shrink-0">2.490.000₫</span>
</div>
</div>
<!-- Cost Breakdown -->
<div class="border-t border-outline-variant pt-4 space-y-2.5 mb-6">
<div class="flex items-center justify-between font-body-md text-body-md text-on-surface-variant">
<span>Tạm tính</span>
<span class="text-on-surface">30.480.000₫</span>
</div>
<div class="flex items-center justify-between font-body-md text-body-md text-on-surface-variant">
<span>Phí giao hàng</span>
<span class="text-secondary font-medium">Miễn phí</span>
</div>
<div class="flex items-center justify-between font-body-md text-body-md text-on-surface-variant">
<span>Mã TECH500K</span>
<span class="text-secondary font-medium">-500.000₫</span>
</div>
<div class="border-t border-outline-variant pt-3 mt-3 flex items-center justify-between">
<span class="font-title-md text-title-md text-on-surface">Tổng thanh toán</span>
<span class="font-headline-sm text-headline-sm text-primary font-bold">29.980.000₫</span>
</div>
</div>
<!-- Primary CTA -->
<button class="w-full py-3.5 px-6 rounded-xl bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg transition-colors flex items-center justify-center gap-2" id="checkout-cta" type="button">
<span>Xác nhận &amp; Thanh toán VNPay</span>
<span class="material-symbols-outlined text-[18px]">arrow_forward</span>
</button>
</div>
</aside>
</div>
</div>
<script>
    function selectDelivery(type) {
      const pickup = document.getElementById('delivery-pickup');
      const ship = document.getElementById('delivery-ship');
      const pickupIcon = pickup.querySelector('.material-symbols-outlined');
      const shipIcon = ship.querySelector('.material-symbols-outlined');

      if (type === 'pickup') {
        pickup.className = 'text-left p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 transition-all flex flex-col justify-between gap-2.5';
        ship.className = 'text-left p-4 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-outline transition-all flex flex-col justify-between gap-2.5';
        pickupIcon.textContent = 'check_circle';
        pickupIcon.className = 'material-symbols-outlined text-primary text-[20px]';
        pickupIcon.style.fontVariationSettings = "'FILL' 1";
        shipIcon.textContent = 'radio_button_unchecked';
        shipIcon.className = 'material-symbols-outlined text-outline-variant text-[20px]';
        shipIcon.style.fontVariationSettings = "'FILL' 0";
      } else {
        ship.className = 'text-left p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 transition-all flex flex-col justify-between gap-2.5';
        pickup.className = 'text-left p-4 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-outline transition-all flex flex-col justify-between gap-2.5';
        shipIcon.textContent = 'check_circle';
        shipIcon.className = 'material-symbols-outlined text-primary text-[20px]';
        shipIcon.style.fontVariationSettings = "'FILL' 1";
        pickupIcon.textContent = 'radio_button_unchecked';
        pickupIcon.className = 'material-symbols-outlined text-outline-variant text-[20px]';
        pickupIcon.style.fontVariationSettings = "'FILL' 0";
      }
    }

    function selectPayment(method) {
      const vnpay = document.getElementById('pay-vnpay');
      const cod = document.getElementById('pay-cod');
      const vnpayIcon = vnpay.querySelector('.material-symbols-outlined');
      const codIcon = cod.querySelector('.material-symbols-outlined');
      const cta = document.getElementById('checkout-cta').querySelector('span:first-child');

      if (method === 'vnpay') {
        vnpay.className = 'w-full text-left p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 transition-all flex items-center justify-between gap-4';
        cod.className = 'w-full text-left p-4 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-outline transition-all flex items-center justify-between gap-4';
        vnpayIcon.textContent = 'radio_button_checked';
        vnpayIcon.className = 'material-symbols-outlined text-primary text-[20px]';
        vnpayIcon.style.fontVariationSettings = "'FILL' 1";
        codIcon.textContent = 'radio_button_unchecked';
        codIcon.className = 'material-symbols-outlined text-outline-variant text-[20px]';
        codIcon.style.fontVariationSettings = "'FILL' 0";
        cta.textContent = 'Xác nhận & Thanh toán VNPay';
      } else {
        cod.className = 'w-full text-left p-4 rounded-xl border-2 border-primary bg-primary-fixed/40 transition-all flex items-center justify-between gap-4';
        vnpay.className = 'w-full text-left p-4 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-outline transition-all flex items-center justify-between gap-4';
        codIcon.textContent = 'radio_button_checked';
        codIcon.className = 'material-symbols-outlined text-primary text-[20px]';
        codIcon.style.fontVariationSettings = "'FILL' 1";
        vnpayIcon.textContent = 'radio_button_unchecked';
        vnpayIcon.className = 'material-symbols-outlined text-outline-variant text-[20px]';
        vnpayIcon.style.fontVariationSettings = "'FILL' 0";
        cta.textContent = 'Xác nhận đặt hàng (COD)';
      }
    }
  </script>
</body>
</html>
