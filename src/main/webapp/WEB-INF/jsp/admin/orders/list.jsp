<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản lý Đơn hàng Chi nhánh - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="w-full space-y-6">
<!-- Filter Row -->
<div class="flex flex-wrap items-center justify-between gap-4">
<div class="flex flex-wrap items-center gap-2" id="status-tabs">
<button class="status-tab px-3.5 py-2 rounded-full text-on-surface-variant hover:bg-surface-container-low transition-colors font-label-md text-label-md" type="button">Tất cả (28)</button>
<button class="status-tab px-3.5 py-2 rounded-full bg-primary-fixed/60 text-primary font-label-md text-label-md" type="button">Chờ xác nhận (3)</button>
<button class="status-tab px-3.5 py-2 rounded-full text-on-surface-variant hover:bg-surface-container-low transition-colors font-label-md text-label-md" type="button">Đang chuẩn bị (5)</button>
<button class="status-tab px-3.5 py-2 rounded-full text-on-surface-variant hover:bg-surface-container-low transition-colors font-label-md text-label-md" type="button">Sẵn sàng tại quầy (2)</button>
<button class="status-tab px-3.5 py-2 rounded-full text-on-surface-variant hover:bg-surface-container-low transition-colors font-label-md text-label-md" type="button">Hoàn tất</button>
<button class="status-tab px-3.5 py-2 rounded-full text-on-surface-variant hover:bg-surface-container-low transition-colors font-label-md text-label-md" type="button">Đã hủy</button>
</div>
<div class="relative w-64">
<span class="material-symbols-outlined text-[18px] text-on-surface-variant absolute left-3 top-1/2 -translate-y-1/2">search</span>
<input class="w-full pl-9 pr-3 py-2 bg-surface-container-lowest border border-outline-variant rounded-lg font-body-sm text-body-sm text-on-surface placeholder:text-on-surface-variant focus:outline-none focus:border-primary" id="order-search" placeholder="Tìm mã đơn hoặc SĐT..." type="text"/>
</div>
</div>
<!-- 2-Column Split (7:5 ratio, 24px gap) -->
<div class="grid grid-cols-12 gap-6 items-start">
<!-- Left Card (7 cols): Order Queue Table -->
<section class="col-span-7 bg-surface-container-lowest rounded-2xl border border-outline-variant overflow-hidden">
<div class="overflow-x-auto">
<table style="min-width:100%" class="w-full text-left border-collapse">
<thead>
<tr class="border-b border-outline-variant bg-surface-container-low/50">
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant">Mã đơn</th>
<th class="py-3.5 px-4 font-label-md text-label-md text-on-surface-variant">Khách hàng</th>
<th class="py-3.5 px-4 font-label-md text-label-md text-on-surface-variant">Hình thức</th>
<th class="py-3.5 px-5 text-right font-label-md text-label-md text-on-surface-variant">Tổng tiền</th>
</tr>
</thead>
<tbody class="divide-y divide-outline-variant" id="order-rows">
<!-- Row 1 (Selected) -->
<tr class="order-row cursor-pointer bg-primary-fixed/40 transition-colors" data-badge="Nhận tại quầy HN-01" data-customer="Lê Hoàng Nam · 0912 345 678" data-hold="Trước 18:00 hôm nay" data-id="#TC-20261206-018" data-payment="VNPay · Đã thanh toán 34.990.000₫" data-sku="1× MacBook Pro 14 M4 (MBP14-M4-512) — 34.990.000₫" data-time="10:14 · 06/12/2026">
<td class="py-4 px-5">
<div class="font-label-lg text-label-lg text-on-surface">#TC-20261206-018</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">10:14 · 1 sản phẩm</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Lê Hoàng Nam</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">0912 345 678</div>
</td>
<td class="py-4 px-4">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-fixed/50 text-on-secondary-fixed-variant font-label-sm text-label-sm">Nhận tại quầy 15p</span>
</td>
<td class="py-4 px-5 text-right font-label-lg text-label-lg text-primary">34.990.000₫</td>
</tr>
<!-- Row 2 -->
<tr class="order-row cursor-pointer hover:bg-surface-container-low/60 transition-colors" data-badge="Nhận tại quầy HN-01" data-customer="Nguyễn Thị Mai · 0987 654 321" data-hold="Trước 20:00 hôm nay" data-id="#TC-20261206-017" data-payment="Chuyển khoản · Đã thanh toán 18.490.000₫" data-sku="1× iPad Air M2 11 inch Wi-Fi 256GB (IPAD-M2-256) — 18.490.000₫" data-time="09:52 · 06/12/2026">
<td class="py-4 px-5">
<div class="font-label-lg text-label-lg text-on-surface">#TC-20261206-017</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">09:52 · 1 sản phẩm</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Nguyễn Thị Mai</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">0987 654 321</div>
</td>
<td class="py-4 px-4">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-fixed/50 text-on-secondary-fixed-variant font-label-sm text-label-sm">Nhận tại quầy 15p</span>
</td>
<td class="py-4 px-5 text-right font-label-lg text-label-lg text-primary">18.490.000₫</td>
</tr>
<!-- Row 3 -->
<tr class="order-row cursor-pointer hover:bg-surface-container-low/60 transition-colors" data-badge="Giao nhanh HN-01" data-customer="Phạm Quang Huy · 0904 112 233" data-hold="Giao nội thành trước 14:00" data-id="#TC-20261206-016" data-payment="COD · Thanh toán khi nhận 6.290.000₫" data-sku="1× AirPods Pro 2 USB-C (APP2-USBC) — 6.290.000₫" data-time="09:30 · 06/12/2026">
<td class="py-4 px-5">
<div class="font-label-lg text-label-lg text-on-surface">#TC-20261206-016</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">09:30 · 1 sản phẩm</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Phạm Quang Huy</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">0904 112 233</div>
</td>
<td class="py-4 px-4">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-surface-container text-on-surface-variant font-label-sm text-label-sm">Giao nhanh 2h</span>
</td>
<td class="py-4 px-5 text-right font-label-lg text-label-lg text-primary">6.290.000₫</td>
</tr>
<!-- Row 4 -->
<tr class="order-row cursor-pointer hover:bg-surface-container-low/60 transition-colors" data-badge="Nhận tại quầy HN-01" data-customer="Trần Anh Tuấn · 0936 778 899" data-hold="Trước 18:00 hôm nay" data-id="#TC-20261206-015" data-payment="VNPay · Đã thanh toán 29.990.000₫" data-sku="1× iPhone 16 Pro 256GB Titan Tự Nhiên (IP16P-256-TN) — 29.990.000₫" data-time="09:05 · 06/12/2026">
<td class="py-4 px-5">
<div class="font-label-lg text-label-lg text-on-surface">#TC-20261206-015</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">09:05 · 1 sản phẩm</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Trần Anh Tuấn</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">0936 778 899</div>
</td>
<td class="py-4 px-4">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-fixed/50 text-on-secondary-fixed-variant font-label-sm text-label-sm">Nhận tại quầy 15p</span>
</td>
<td class="py-4 px-5 text-right font-label-lg text-label-lg text-primary">29.990.000₫</td>
</tr>
<!-- Row 5 -->
<tr class="order-row cursor-pointer hover:bg-surface-container-low/60 transition-colors" data-badge="Nhận tại quầy HN-01" data-customer="Đỗ Minh Phương · 0978 223 344" data-hold="Trước 18:00 hôm nay" data-id="#TC-20261206-014" data-payment="Thẻ tín dụng · Đã thanh toán 4.590.000₫" data-sku="1× Bàn phím cơ Keychron Q1 Pro (KC-Q1P-BLK) — 4.590.000₫" data-time="08:41 · 06/12/2026">
<td class="py-4 px-5">
<div class="font-label-lg text-label-lg text-on-surface">#TC-20261206-014</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">08:41 · 1 sản phẩm</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Đỗ Minh Phương</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">0978 223 344</div>
</td>
<td class="py-4 px-4">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-fixed/50 text-on-secondary-fixed-variant font-label-sm text-label-sm">Nhận tại quầy 15p</span>
</td>
<td class="py-4 px-5 text-right font-label-lg text-label-lg text-primary">4.590.000₫</td>
</tr>
</tbody>
</table>
</div>
</section>
<!-- Right Card (5 cols): Focused Order Action Panel -->
<aside class="col-span-5 bg-surface-container-lowest rounded-2xl border border-outline-variant p-6 flex flex-col gap-5">
<!-- Header -->
<div class="flex flex-col gap-2 pb-4 border-b border-outline-variant">
<div class="flex items-center justify-between gap-2">
<h2 class="font-headline-sm text-headline-sm text-on-surface" id="detail-id">#TC-20261206-018</h2>
<span class="px-2.5 py-1 rounded-full bg-secondary-fixed/50 text-on-secondary-fixed-variant font-label-sm text-label-sm" id="detail-badge">Nhận tại quầy HN-01</span>
</div>
<p class="font-body-sm text-body-sm text-on-surface-variant" id="detail-time">10:14 · 06/12/2026</p>
</div>
<!-- Customer & Payment Metadata -->
<div class="space-y-3">
<div class="flex flex-col gap-0.5">
<span class="font-label-sm text-label-sm text-on-surface-variant">Khách hàng</span>
<span class="font-body-md text-body-md text-on-surface" id="detail-customer">Lê Hoàng Nam · 0912 345 678</span>
</div>
<div class="flex flex-col gap-0.5">
<span class="font-label-sm text-label-sm text-on-surface-variant">Thanh toán</span>
<span class="font-body-md text-body-md text-on-surface" id="detail-payment">VNPay · Đã thanh toán 34.990.000₫</span>
</div>
<div class="flex flex-col gap-0.5">
<span class="font-label-sm text-label-sm text-on-surface-variant">Hạn giữ hàng</span>
<span class="font-body-md text-body-md text-on-surface" id="detail-hold">Trước 18:00 hôm nay</span>
</div>
</div>
<!-- SKU Item -->
<div class="p-4 rounded-xl bg-surface-container-low border border-outline-variant/60">
<div class="font-label-sm text-label-sm text-on-surface-variant mb-1.5">Sản phẩm</div>
<div class="font-body-md text-body-md text-on-surface" id="detail-sku">1× MacBook Pro 14 M4 (MBP14-M4-512) — 34.990.000₫</div>
</div>
<!-- Actions -->
<div class="pt-2 flex items-center gap-3">
<button class="flex-1 py-2.5 px-4 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-lg text-label-lg transition-colors" id="confirm-btn" type="button">
              Xác nhận &amp; Chuẩn bị hàng
            </button>
<button class="py-2.5 px-4 rounded-lg border border-outline-variant text-on-surface-variant hover:bg-surface-container-low font-label-lg text-label-lg transition-colors" type="button">
              Hủy đơn
            </button>
</div>
</aside>
</div>
</div>
<script>
    const tabs = document.querySelectorAll('.status-tab');
    tabs.forEach(tab => {
      tab.addEventListener('click', () => {
        tabs.forEach(t => {
          t.classList.remove('bg-primary-fixed/60', 'text-primary');
          t.classList.add('text-on-surface-variant', 'hover:bg-surface-container-low');
        });
        tab.classList.add('bg-primary-fixed/60', 'text-primary');
        tab.classList.remove('text-on-surface-variant', 'hover:bg-surface-container-low');
      });
    });

    const rows = document.querySelectorAll('.order-row');
    const detailId = document.getElementById('detail-id');
    const detailTime = document.getElementById('detail-time');
    const detailCustomer = document.getElementById('detail-customer');
    const detailPayment = document.getElementById('detail-payment');
    const detailHold = document.getElementById('detail-hold');
    const detailSku = document.getElementById('detail-sku');
    const detailBadge = document.getElementById('detail-badge');

    rows.forEach(row => {
      row.addEventListener('click', () => {
        rows.forEach(r => {
          r.classList.remove('bg-primary-fixed/40');
          r.classList.add('hover:bg-surface-container-low/60');
        });
        row.classList.add('bg-primary-fixed/40');
        row.classList.remove('hover:bg-surface-container-low/60');

        detailId.textContent = row.dataset.id;
        detailTime.textContent = row.dataset.time;
        detailCustomer.textContent = row.dataset.customer;
        detailPayment.textContent = row.dataset.payment;
        detailHold.textContent = row.dataset.hold;
        detailSku.textContent = row.dataset.sku;
        detailBadge.textContent = row.dataset.badge;
      });
    });

    const searchInput = document.getElementById('order-search');
    searchInput.addEventListener('input', (e) => {
      const q = e.target.value.toLowerCase().trim();
      rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        row.style.display = text.includes(q) ? '' : 'none';
      });
    });
  </script>
</body>
</html>
