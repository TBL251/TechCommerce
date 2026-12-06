<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Mã giảm giá - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="w-full space-y-6">
<section class="bg-surface-container-lowest rounded-xl border border-outline-variant p-5">
<h2 class="font-title-md text-title-md text-on-surface mb-4">Tạo mã giảm giá mới</h2>
<form class="space-y-4" id="voucher-form">
<div class="grid grid-cols-1 md:grid-cols-4 gap-4">
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="voucher-code">Mã Voucher</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest px-3 py-2 font-mono text-body-md text-on-surface focus:border-primary focus:ring-primary" id="voucher-code" placeholder="VD: TECH500K" required="" type="text" value="TECH500K"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="discount-type">Loại giảm</label>
<select class="w-full rounded-lg border-outline-variant bg-surface-container-lowest px-3 py-2 font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary" id="discount-type">
<option value="percent">Giảm %</option>
<option value="fixed">Tiền cố định</option>
</select>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="discount-value">Giá trị giảm &amp; Trần giảm</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest px-3 py-2 font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary" id="discount-value" required="" type="text" value="10% · Tối đa 500.000₫"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="min-order">Đơn tối thiểu</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest px-3 py-2 font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary" id="min-order" required="" type="text" value="5.000.000₫"/>
</div>
</div>
<div class="grid grid-cols-1 md:grid-cols-4 gap-4 items-end">
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="scope">Phạm vi</label>
<select class="w-full rounded-lg border-outline-variant bg-surface-container-lowest px-3 py-2 font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary" id="scope">
<option value="Toàn hệ thống">Toàn hệ thống</option>
<option value="HN-01 · Hà Nội">HN-01 · Hà Nội</option>
<option value="HCM-01 · TP.HCM">HCM-01 · TP.HCM</option>
<option value="Online Store">Online Store</option>
</select>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="usage-limit">Giới hạn lượt</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest px-3 py-2 font-mono text-body-md text-on-surface focus:border-primary focus:ring-primary" id="usage-limit" min="1" required="" type="number" value="100"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="expiry-date">Hạn dùng</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest px-3 py-2 font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary" id="expiry-date" required="" type="text" value="31/12/2026"/>
</div>
<div>
<button class="w-full rounded-lg bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg px-4 py-2.5 transition-colors cursor-pointer" type="submit">
                Tạo mã giảm giá
              </button>
</div>
</div>
</form>
</section>
<section class="bg-surface-container-lowest rounded-xl border border-outline-variant overflow-hidden">
<div class="px-5 py-4 border-b border-outline-variant flex items-center justify-between">
<h2 class="font-title-md text-title-md text-on-surface">Danh sách mã giảm giá</h2>
<span class="font-body-sm text-body-sm text-on-surface-variant" id="voucher-count">4 mã đang quản lý</span>
</div>
<div class="overflow-x-auto">
<table style="min-width:100%" class="w-full text-left border-collapse">
<thead>
<tr class="bg-surface-container-low border-b border-outline-variant">
<th class="px-5 py-3 font-label-md text-label-md text-on-surface-variant">Mã Voucher</th>
<th class="px-5 py-3 font-label-md text-label-md text-on-surface-variant">Mức giảm &amp; Đơn tối thiểu</th>
<th class="px-5 py-3 font-label-md text-label-md text-on-surface-variant">Phạm vi</th>
<th class="px-5 py-3 font-label-md text-label-md text-on-surface-variant">Đã dùng / Giới hạn</th>
<th class="px-5 py-3 font-label-md text-label-md text-on-surface-variant">Thời hạn</th>
<th class="px-5 py-3 font-label-md text-label-md text-on-surface-variant">Trạng thái</th>
<th class="px-5 py-3 font-label-md text-label-md text-on-surface-variant text-right">Thao tác</th>
</tr>
</thead>
<tbody class="divide-y divide-outline-variant" id="voucher-table-body">
<tr class="hover:bg-surface-container-low/50 transition-colors">
<td class="px-5 py-4 font-mono text-body-md font-semibold text-primary">TECH500K</td>
<td class="px-5 py-4">
<div class="font-body-md text-body-md text-on-surface font-medium">10% · Tối đa 500.000₫</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Đơn tối thiểu 5.000.000₫</div>
</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface">Toàn hệ thống</td>
<td class="px-5 py-4 font-mono text-body-md text-on-surface">42 / 100</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface-variant">31/12/2026</td>
<td class="px-5 py-4">
<span class="status-pill inline-flex items-center px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md">Đang hoạt động</span>
</td>
<td class="px-5 py-4 text-right">
<button class="toggle-status font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors" type="button">Tạm dừng</button>
</td>
</tr>
<tr class="hover:bg-surface-container-low/50 transition-colors">
<td class="px-5 py-4 font-mono text-body-md font-semibold text-primary">LAPTOP1TR</td>
<td class="px-5 py-4">
<div class="font-body-md text-body-md text-on-surface font-medium">Giảm 1.000.000₫</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Đơn tối thiểu 18.000.000₫</div>
</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface">Online Store</td>
<td class="px-5 py-4 font-mono text-body-md text-on-surface">18 / 50</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface-variant">30/06/2026</td>
<td class="px-5 py-4">
<span class="status-pill inline-flex items-center px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md">Đang hoạt động</span>
</td>
<td class="px-5 py-4 text-right">
<button class="toggle-status font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors" type="button">Tạm dừng</button>
</td>
</tr>
<tr class="hover:bg-surface-container-low/50 transition-colors">
<td class="px-5 py-4 font-mono text-body-md font-semibold text-primary">HN01PICKUP</td>
<td class="px-5 py-4">
<div class="font-body-md text-body-md text-on-surface font-medium">5% · Tối đa 250.000₫</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Đơn tối thiểu 2.000.000₫</div>
</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface">HN-01 · Hà Nội</td>
<td class="px-5 py-4 font-mono text-body-md text-on-surface">76 / 150</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface-variant">15/09/2026</td>
<td class="px-5 py-4">
<span class="status-pill inline-flex items-center px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md">Đang hoạt động</span>
</td>
<td class="px-5 py-4 text-right">
<button class="toggle-status font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors" type="button">Tạm dừng</button>
</td>
</tr>
<tr class="hover:bg-surface-container-low/50 transition-colors">
<td class="px-5 py-4 font-mono text-body-md font-semibold text-primary">NEWMEMBER200K</td>
<td class="px-5 py-4">
<div class="font-body-md text-body-md text-on-surface font-medium">Giảm 200.000₫</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Đơn tối thiểu 1.500.000₫</div>
</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface">Toàn hệ thống</td>
<td class="px-5 py-4 font-mono text-body-md text-on-surface">200 / 200</td>
<td class="px-5 py-4 font-body-md text-body-md text-on-surface-variant">01/03/2025</td>
<td class="px-5 py-4">
<span class="status-pill inline-flex items-center px-2.5 py-0.5 rounded-full bg-surface-container-high text-on-surface-variant font-label-md text-label-md">Hết hạn</span>
</td>
<td class="px-5 py-4 text-right">
<button class="toggle-status font-label-md text-label-md text-primary hover:underline transition-colors" type="button">Kích hoạt</button>
</td>
</tr>
</tbody>
</table>
</div>
</section>
</div>
<script>
    const tableBody = document.getElementById('voucher-table-body');
    const voucherForm = document.getElementById('voucher-form');
    const voucherCount = document.getElementById('voucher-count');

    function updateCount() {
      const rows = tableBody.querySelectorAll('tr').length;
      voucherCount.textContent = `\${rows} mã đang quản lý`;
    }

    tableBody.addEventListener('click', (e) => {
      if (!e.target.classList.contains('toggle-status')) return;
      const btn = e.target;
      const row = btn.closest('tr');
      const pill = row.querySelector('.status-pill');

      if (btn.textContent.trim() === 'Tạm dừng') {
        pill.textContent = 'Tạm dừng';
        pill.className = 'status-pill inline-flex items-center px-2.5 py-0.5 rounded-full bg-surface-container-high text-on-surface-variant font-label-md text-label-md';
        btn.textContent = 'Kích hoạt';
        btn.className = 'toggle-status font-label-md text-label-md text-primary hover:underline transition-colors';
      } else {
        pill.textContent = 'Đang hoạt động';
        pill.className = 'status-pill inline-flex items-center px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md';
        btn.textContent = 'Tạm dừng';
        btn.className = 'toggle-status font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors';
      }
    });

    voucherForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const code = document.getElementById('voucher-code').value.trim().toUpperCase();
      const discountValue = document.getElementById('discount-value').value.trim();
      const minOrder = document.getElementById('min-order').value.trim();
      const scope = document.getElementById('scope').value;
      const limit = document.getElementById('usage-limit').value;
      const expiry = document.getElementById('expiry-date').value.trim();

      if (!code) return;

      const tr = document.createElement('tr');
      tr.className = 'hover:bg-surface-container-low/50 transition-colors';
      tr.innerHTML = `
        <td class="px-5 py-4 font-mono text-body-md font-semibold text-primary">\${code}</td>
        <td class="px-5 py-4">
          <div class="font-body-md text-body-md text-on-surface font-medium">\${discountValue}</div>
          <div class="font-body-sm text-body-sm text-on-surface-variant">Đơn tối thiểu \${minOrder}</div>
        </td>
        <td class="px-5 py-4 font-body-md text-body-md text-on-surface">\${scope}</td>
        <td class="px-5 py-4 font-mono text-body-md text-on-surface">0 / \${limit}</td>
        <td class="px-5 py-4 font-body-md text-body-md text-on-surface-variant">\${expiry}</td>
        <td class="px-5 py-4">
          <span class="status-pill inline-flex items-center px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md">Đang hoạt động</span>
        </td>
        <td class="px-5 py-4 text-right">
          <button type="button" class="toggle-status font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors">Tạm dừng</button>
        </td>
      `;

      tableBody.prepend(tr);
      updateCount();
    });
  </script>
</body>
</html>
