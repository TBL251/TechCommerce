<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Danh mục & Sản phẩm - TechCommerce</title>
    <style>
    .font-mono-code {
      font-family: 'JetBrains Mono', monospace;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="w-full space-y-6">
<!-- Top Tab & Action Bar -->
<div class="flex flex-wrap items-center justify-between gap-4">
<!-- Segmented Tabs -->
<div class="inline-flex items-center p-1 rounded-lg bg-surface-container-lowest border border-outline-variant gap-1" id="catalogTabs">
<button class="tab-btn px-4 py-2 rounded-lg bg-primary-fixed/70 text-primary font-label-lg text-label-lg transition-colors" data-tab="sku" type="button">
            Sản phẩm &amp; SKU (48)
          </button>
<button class="tab-btn px-4 py-2 rounded-lg text-on-surface-variant hover:text-on-surface font-label-lg text-label-lg transition-colors" data-tab="category" type="button">
            Danh mục (6)
          </button>
<button class="tab-btn px-4 py-2 rounded-lg text-on-surface-variant hover:text-on-surface font-label-lg text-label-lg transition-colors" data-tab="brand" type="button">
            Thương hiệu (12)
          </button>
</div>
<!-- Search + Primary CTA -->
<div class="flex items-center gap-3">
<div class="relative">
<span class="material-symbols-outlined text-[18px] text-on-surface-variant absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none">search</span>
<input class="pl-9 pr-4 py-2 w-64 rounded-lg bg-surface-container-lowest border border-outline-variant font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary transition-colors" id="searchInput" placeholder="Tìm tên sản phẩm, mã SKU..." type="text"/>
</div>
<button class="px-4 py-2 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-lg text-label-lg transition-colors flex items-center gap-1.5" type="button">
<span>+ Thêm sản phẩm mới</span>
</button>
</div>
</div>
<!-- 2-Column Layout (8:4 ratio, 24px gap) -->
<div class="grid grid-cols-12 gap-6 items-start">
<!-- Left Card (8 cols): Danh sách sản phẩm & Biến thể SKU -->
<section class="col-span-12 lg:col-span-8 bg-surface-container-lowest rounded-xl border border-outline-variant overflow-hidden">
<div class="px-6 py-4 border-b border-outline-variant flex items-center justify-between">
<h2 class="font-title-md text-title-md text-on-surface">Danh sách sản phẩm &amp; Biến thể SKU</h2>
<span class="font-body-sm text-body-sm text-on-surface-variant">Hiển thị 5 sản phẩm</span>
</div>
<div class="overflow-x-auto">
<table style="min-width:100%" class="w-full text-left border-collapse">
<thead>
<tr class="border-b border-outline-variant bg-surface-container-low/60">
<th class="py-3 px-6 font-label-md text-label-md text-on-surface-variant">Sản phẩm &amp; Mã SKU</th>
<th class="py-3 px-4 font-label-md text-label-md text-on-surface-variant">Danh mục / Hãng</th>
<th class="py-3 px-4 font-label-md text-label-md text-on-surface-variant">Giá bán</th>
<th class="py-3 px-4 font-label-md text-label-md text-on-surface-variant">Biến thể</th>
<th class="py-3 px-4 font-label-md text-label-md text-on-surface-variant">Trạng thái</th>
<th class="py-3 px-6 font-label-md text-label-md text-on-surface-variant text-right">Thao tác</th>
</tr>
</thead>
<tbody class="divide-y divide-outline-variant" id="skuTableBody">
<!-- Row 1 (Selected) -->
<tr class="sku-row bg-primary-fixed/40 cursor-pointer transition-colors" data-active="true" data-brand="Apple" data-category="Laptop" data-price="42.990.000₫" data-sku="MBP14-M4-16-512" data-title="MacBook Pro 14 M4">
<td class="py-4 px-6">
<div class="font-body-md text-body-md font-semibold text-on-surface">MacBook Pro 14 M4</div>
<div class="font-mono-code text-body-sm text-on-surface-variant mt-0.5">MBP14-M4-16-512</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Laptop</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Apple</div>
</td>
<td class="py-4 px-4 font-mono-code text-body-md font-semibold text-primary">42.990.000₫</td>
<td class="py-4 px-4 font-body-md text-body-md text-on-surface-variant">3 phiên bản</td>
<td class="py-4 px-4">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/60 text-secondary font-label-md text-label-md">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang bán
                    </span>
</td>
<td class="py-4 px-6 text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline" type="button">Sửa</button>
</td>
</tr>
<!-- Row 2 -->
<tr class="sku-row hover:bg-surface-container-low/60 cursor-pointer transition-colors" data-active="true" data-brand="Apple" data-category="Điện thoại" data-price="28.490.000₫" data-sku="IP16P-256-TI" data-title="iPhone 16 Pro 256GB">
<td class="py-4 px-6">
<div class="font-body-md text-body-md font-semibold text-on-surface">iPhone 16 Pro 256GB</div>
<div class="font-mono-code text-body-sm text-on-surface-variant mt-0.5">IP16P-256-TI</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Điện thoại</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Apple</div>
</td>
<td class="py-4 px-4 font-mono-code text-body-md font-semibold text-primary">28.490.000₫</td>
<td class="py-4 px-4 font-body-md text-body-md text-on-surface-variant">4 phiên bản</td>
<td class="py-4 px-4">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/60 text-secondary font-label-md text-label-md">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang bán
                    </span>
</td>
<td class="py-4 px-6 text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline" type="button">Sửa</button>
</td>
</tr>
<!-- Row 3 -->
<tr class="sku-row hover:bg-surface-container-low/60 cursor-pointer transition-colors" data-active="true" data-brand="Dell" data-category="Màn hình" data-price="14.290.000₫" data-sku="DELL-U2723QE-4K" data-title="Dell UltraSharp U2723QE">
<td class="py-4 px-6">
<div class="font-body-md text-body-md font-semibold text-on-surface">Dell UltraSharp U2723QE</div>
<div class="font-mono-code text-body-sm text-on-surface-variant mt-0.5">DELL-U2723QE-4K</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Màn hình</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Dell</div>
</td>
<td class="py-4 px-4 font-mono-code text-body-md font-semibold text-primary">14.290.000₫</td>
<td class="py-4 px-4 font-body-md text-body-md text-on-surface-variant">1 phiên bản</td>
<td class="py-4 px-4">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/60 text-secondary font-label-md text-label-md">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang bán
                    </span>
</td>
<td class="py-4 px-6 text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline" type="button">Sửa</button>
</td>
</tr>
<!-- Row 4 -->
<tr class="sku-row hover:bg-surface-container-low/60 cursor-pointer transition-colors" data-active="true" data-brand="ASUS" data-category="Linh kiện" data-price="17.890.000₫" data-sku="ASUS-RTX4070S-12G" data-title="ASUS Dual RTX 4070 SUPER">
<td class="py-4 px-6">
<div class="font-body-md text-body-md font-semibold text-on-surface">ASUS Dual RTX 4070 SUPER</div>
<div class="font-mono-code text-body-sm text-on-surface-variant mt-0.5">ASUS-RTX4070S-12G</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Linh kiện</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">ASUS</div>
</td>
<td class="py-4 px-4 font-mono-code text-body-md font-semibold text-primary">17.890.000₫</td>
<td class="py-4 px-4 font-body-md text-body-md text-on-surface-variant">2 phiên bản</td>
<td class="py-4 px-4">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/60 text-secondary font-label-md text-label-md">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang bán
                    </span>
</td>
<td class="py-4 px-6 text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline" type="button">Sửa</button>
</td>
</tr>
<!-- Row 5 -->
<tr class="sku-row hover:bg-surface-container-low/60 cursor-pointer transition-colors" data-active="true" data-brand="Logitech" data-category="Phụ kiện" data-price="2.490.000₫" data-sku="LOGI-MXM3S-GRY" data-title="Logitech MX Master 3S">
<td class="py-4 px-6">
<div class="font-body-md text-body-md font-semibold text-on-surface">Logitech MX Master 3S</div>
<div class="font-mono-code text-body-sm text-on-surface-variant mt-0.5">LOGI-MXM3S-GRY</div>
</td>
<td class="py-4 px-4">
<div class="font-body-md text-body-md text-on-surface">Phụ kiện</div>
<div class="font-body-sm text-body-sm text-on-surface-variant">Logitech</div>
</td>
<td class="py-4 px-4 font-mono-code text-body-md font-semibold text-primary">2.490.000₫</td>
<td class="py-4 px-4 font-body-md text-body-md text-on-surface-variant">2 phiên bản</td>
<td class="py-4 px-4">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/60 text-secondary font-label-md text-label-md">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang bán
                    </span>
</td>
<td class="py-4 px-6 text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline" type="button">Sửa</button>
</td>
</tr>
</tbody>
</table>
</div>
</section>
<!-- Right Card (4 cols): Chỉnh sửa nhanh biến thể SKU -->
<aside class="col-span-12 lg:col-span-4 bg-surface-container-lowest rounded-xl border border-outline-variant p-5 space-y-5">
<div class="pb-4 border-b border-outline-variant">
<h2 class="font-title-md text-title-md text-on-surface">Chỉnh sửa nhanh biến thể SKU</h2>
</div>
<form class="space-y-4" id="quickEditForm">
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5">Tên sản phẩm</label>
<input class="w-full px-3.5 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant font-body-md text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary" id="editTitle" type="text" value="MacBook Pro 14 M4"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5">Mã SKU</label>
<input class="w-full px-3.5 py-2 rounded-lg bg-surface-container-low border border-outline-variant font-mono-code text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary" id="editSku" type="text" value="MBP14-M4-16-512"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5">Giá bán</label>
<input class="w-full px-3.5 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant font-mono-code text-body-md font-semibold text-primary focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary" id="editPrice" type="text" value="42.990.000₫"/>
</div>
<div class="grid grid-cols-2 gap-3">
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5">Danh mục</label>
<select class="w-full px-3 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant font-body-md text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary" id="editCategory">
<option selected="" value="Laptop">Laptop</option>
<option value="Điện thoại">Điện thoại</option>
<option value="Màn hình">Màn hình</option>
<option value="Linh kiện">Linh kiện</option>
<option value="Phụ kiện">Phụ kiện</option>
</select>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5">Thương hiệu</label>
<select class="w-full px-3 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant font-body-md text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary" id="editBrand">
<option selected="" value="Apple">Apple</option>
<option value="Dell">Dell</option>
<option value="ASUS">ASUS</option>
<option value="Logitech">Logitech</option>
</select>
</div>
</div>
<!-- Mint Toggle -->
<div class="pt-2 flex items-center justify-between">
<span class="font-body-md text-body-md font-medium text-on-surface">Hiển thị bán hàng</span>
<button aria-checked="true" class="relative inline-flex h-6 w-11 shrink-0 cursor-pointer rounded-full bg-secondary transition-colors duration-200 focus:outline-none" id="toggleActiveBtn" role="switch" type="button">
<span class="pointer-events-none inline-block h-5 w-5 translate-x-5 translate-y-0.5 rounded-full bg-on-secondary transition-transform duration-200" id="toggleKnob"></span>
</button>
</div>
<div class="pt-3">
<button class="w-full py-2.5 px-4 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-lg text-label-lg transition-colors" id="saveSkuBtn" type="submit">
                Cập nhật SKU
              </button>
</div>
<p class="hidden font-body-sm text-body-sm text-secondary text-center" id="saveToast">Đã cập nhật thông tin SKU.</p>
</form>
</aside>
</div>
</div>
<script>
    const rows = document.querySelectorAll('.sku-row');
    const editTitle = document.getElementById('editTitle');
    const editSku = document.getElementById('editSku');
    const editPrice = document.getElementById('editPrice');
    const editCategory = document.getElementById('editCategory');
    const editBrand = document.getElementById('editBrand');
    const toggleBtn = document.getElementById('toggleActiveBtn');
    const toggleKnob = document.getElementById('toggleKnob');
    const saveToast = document.getElementById('saveToast');
    const searchInput = document.getElementById('searchInput');

    rows.forEach((row) => {
      row.addEventListener('click', () => {
        rows.forEach((r) => {
          r.classList.remove('bg-primary-fixed/40');
          r.classList.add('hover:bg-surface-container-low/60');
        });
        row.classList.add('bg-primary-fixed/40');
        row.classList.remove('hover:bg-surface-container-low/60');

        editTitle.value = row.dataset.title;
        editSku.value = row.dataset.sku;
        editPrice.value = row.dataset.price;
        editCategory.value = row.dataset.category;
        editBrand.value = row.dataset.brand;
        saveToast.classList.add('hidden');
      });
    });

    toggleBtn.addEventListener('click', () => {
      const isChecked = toggleBtn.getAttribute('aria-checked') === 'true';
      toggleBtn.setAttribute('aria-checked', String(!isChecked));
      if (!isChecked) {
        toggleBtn.classList.remove('bg-outline-variant');
        toggleBtn.classList.add('bg-secondary');
        toggleKnob.classList.remove('translate-x-0.5');
        toggleKnob.classList.add('translate-x-5');
      } else {
        toggleBtn.classList.remove('bg-secondary');
        toggleBtn.classList.add('bg-outline-variant');
        toggleKnob.classList.remove('translate-x-5');
        toggleKnob.classList.add('translate-x-0.5');
      }
    });

    document.getElementById('quickEditForm').addEventListener('submit', (e) => {
      e.preventDefault();
      saveToast.classList.remove('hidden');
      setTimeout(() => saveToast.classList.add('hidden'), 2200);
    });

    searchInput.addEventListener('input', (e) => {
      const q = e.target.value.trim().toLowerCase();
      rows.forEach((row) => {
        const text = (row.dataset.title + ' ' + row.dataset.sku).toLowerCase();
        row.style.display = text.includes(q) ? '' : 'none';
      });
    });

    document.querySelectorAll('.tab-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        document.querySelectorAll('.tab-btn').forEach((b) => {
          b.classList.remove('bg-primary-fixed/70', 'text-primary');
          b.classList.add('text-on-surface-variant');
        });
        btn.classList.add('bg-primary-fixed/70', 'text-primary');
        btn.classList.remove('text-on-surface-variant');
      });
    });
  </script>
</body>
</html>
