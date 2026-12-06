<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản lý Tồn kho SKU - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
    }
    input[type="number"]::-webkit-inner-spin-button,
    input[type="number"]::-webkit-outer-spin-button {
      opacity: 1;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="w-full space-y-6">
<!-- Filter Bar -->
<section class="flex flex-wrap items-center justify-between gap-4">
<!-- Branch Selector Pills -->
<div class="flex items-center gap-2 flex-wrap" id="branch-pills">
<button class="branch-pill px-3.5 py-2 rounded-lg bg-primary-fixed/60 text-primary font-label-lg text-label-lg transition-colors" data-branch="HN-01" type="button">
            HN-01 Cầu Giấy
          </button>
<button class="branch-pill px-3.5 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant/60 text-on-surface-variant hover:text-on-surface font-body-md text-body-md transition-colors" data-branch="HCM-01" type="button">
            HCM-01 Quận 1
          </button>
<button class="branch-pill px-3.5 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant/60 text-on-surface-variant hover:text-on-surface font-body-md text-body-md transition-colors" data-branch="DN-01" type="button">
            DN-01 Hải Châu
          </button>
</div>
<!-- Search & Low-stock Toggle -->
<div class="flex items-center gap-4 flex-wrap">
<div class="relative">
<span class="material-symbols-outlined text-[18px] text-on-surface-variant absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none">search</span>
<input class="w-72 pl-9 pr-3.5 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant/80 text-on-surface placeholder:text-on-surface-variant/70 font-body-md text-body-md focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary transition-colors" id="sku-search" placeholder="Tìm mã SKU hoặc tên sản phẩm..." type="text"/>
</div>
<label class="inline-flex items-center gap-2.5 cursor-pointer select-none bg-surface-container-lowest border border-outline-variant/60 px-3.5 py-2 rounded-lg">
<input class="sr-only peer" id="low-stock-toggle" type="checkbox"/>
<div class="w-9 h-5 bg-surface-container-highest rounded-full peer peer-checked:bg-primary transition-colors relative after:content-[''] after:absolute after:top-0.5 after:left-0.5 after:bg-surface-container-lowest after:rounded-full after:h-4 after:w-4 after:transition-all peer-checked:after:translate-x-4"></div>
<span class="font-body-md text-body-md text-on-surface">Chỉ hiện sắp hết hàng</span>
</label>
</div>
</section>
<!-- Clean Inventory Table Card -->
<section class="bg-surface-container-lowest rounded-xl border border-outline-variant/60 overflow-hidden">
<div class="overflow-x-auto">
<table style="min-width:100%" class="w-full text-left border-collapse">
<thead>
<tr class="border-b border-outline-variant/60 bg-surface-container-low/50">
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant uppercase tracking-wider">Mã SKU</th>
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant uppercase tracking-wider">Tên sản phẩm</th>
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant uppercase tracking-wider text-right">Tồn thực tế</th>
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant uppercase tracking-wider text-right">Đang giữ tại quầy</th>
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant uppercase tracking-wider text-right">Khả dụng</th>
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant uppercase tracking-wider">Trạng thái</th>
<th class="py-3.5 px-5 font-label-md text-label-md text-on-surface-variant uppercase tracking-wider text-right">Điều chỉnh nhanh</th>
</tr>
</thead>
<tbody class="divide-y divide-outline-variant/40" id="inventory-tbody">
<!-- Row 1 -->
<tr class="inventory-row hover:bg-surface-container-low/40 transition-colors" data-available="18" data-held="2" data-name="MacBook Pro 14 M3 16GB/512GB" data-sku="TC-MBP14-M3">
<td class="py-4 px-5 font-mono text-body-sm text-on-surface-variant">TC-MBP14-M3</td>
<td class="py-4 px-5 font-title-md text-title-md text-on-surface">MacBook Pro 14 M3 16GB/512GB</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface text-right actual-cell">20</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface-variant text-right">2</td>
<td class="py-4 px-5 font-mono text-body-md font-bold text-on-surface text-right available-cell">18</td>
<td class="py-4 px-5 status-cell">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-md text-label-md">Ổn định</span>
</td>
<td class="py-4 px-5 text-right">
<div class="inline-flex items-center gap-2">
<input class="qty-input w-20 px-2.5 py-1.5 rounded-lg border border-outline-variant/80 bg-surface-container-lowest font-mono text-body-sm text-on-surface text-right focus:outline-none focus:border-primary" min="0" type="number" value="20"/>
<button class="save-btn px-3.5 py-1.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">Lưu</button>
</div>
</td>
</tr>
<!-- Row 2 -->
<tr class="inventory-row hover:bg-surface-container-low/40 transition-colors" data-available="3" data-held="1" data-name="iPhone 15 Pro Max 256GB Titan Tự Nhiên" data-sku="TC-IP15PM-256">
<td class="py-4 px-5 font-mono text-body-sm text-on-surface-variant">TC-IP15PM-256</td>
<td class="py-4 px-5 font-title-md text-title-md text-on-surface">iPhone 15 Pro Max 256GB Titan Tự Nhiên</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface text-right actual-cell">4</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface-variant text-right">1</td>
<td class="py-4 px-5 font-mono text-body-md font-bold text-on-surface text-right available-cell">3</td>
<td class="py-4 px-5 status-cell">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-error-container/60 text-on-error-container font-label-md text-label-md">Sắp hết ≤3</span>
</td>
<td class="py-4 px-5 text-right">
<div class="inline-flex items-center gap-2">
<input class="qty-input w-20 px-2.5 py-1.5 rounded-lg border border-outline-variant/80 bg-surface-container-lowest font-mono text-body-sm text-on-surface text-right focus:outline-none focus:border-primary" min="0" type="number" value="4"/>
<button class="save-btn px-3.5 py-1.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">Lưu</button>
</div>
</td>
</tr>
<!-- Row 3 -->
<tr class="inventory-row hover:bg-surface-container-low/40 transition-colors" data-available="24" data-held="0" data-name="Bàn phím cơ Keychron K2 Pro RGB" data-sku="TC-KEY-K2PRO">
<td class="py-4 px-5 font-mono text-body-sm text-on-surface-variant">TC-KEY-K2PRO</td>
<td class="py-4 px-5 font-title-md text-title-md text-on-surface">Bàn phím cơ Keychron K2 Pro RGB</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface text-right actual-cell">24</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface-variant text-right">0</td>
<td class="py-4 px-5 font-mono text-body-md font-bold text-on-surface text-right available-cell">24</td>
<td class="py-4 px-5 status-cell">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-md text-label-md">Ổn định</span>
</td>
<td class="py-4 px-5 text-right">
<div class="inline-flex items-center gap-2">
<input class="qty-input w-20 px-2.5 py-1.5 rounded-lg border border-outline-variant/80 bg-surface-container-lowest font-mono text-body-sm text-on-surface text-right focus:outline-none focus:border-primary" min="0" type="number" value="24"/>
<button class="save-btn px-3.5 py-1.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">Lưu</button>
</div>
</td>
</tr>
<!-- Row 4 -->
<tr class="inventory-row hover:bg-surface-container-low/40 transition-colors" data-available="0" data-held="0" data-name="Màn hình Dell UltraSharp 27 4K U2723QE" data-sku="TC-MON-U2723QE">
<td class="py-4 px-5 font-mono text-body-sm text-on-surface-variant">TC-MON-U2723QE</td>
<td class="py-4 px-5 font-title-md text-title-md text-on-surface">Màn hình Dell UltraSharp 27 4K U2723QE</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface text-right actual-cell">0</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface-variant text-right">0</td>
<td class="py-4 px-5 font-mono text-body-md font-bold text-on-surface text-right available-cell">0</td>
<td class="py-4 px-5 status-cell">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-surface-container-high text-on-surface-variant font-label-md text-label-md">Hết hàng</span>
</td>
<td class="py-4 px-5 text-right">
<div class="inline-flex items-center gap-2">
<input class="qty-input w-20 px-2.5 py-1.5 rounded-lg border border-outline-variant/80 bg-surface-container-lowest font-mono text-body-sm text-on-surface text-right focus:outline-none focus:border-primary" min="0" type="number" value="0"/>
<button class="save-btn px-3.5 py-1.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">Lưu</button>
</div>
</td>
</tr>
<!-- Row 5 -->
<tr class="inventory-row hover:bg-surface-container-low/40 transition-colors" data-available="2" data-held="1" data-name="Tai nghe Sony WH-1000XM5 Đen" data-sku="TC-AUD-XM5">
<td class="py-4 px-5 font-mono text-body-sm text-on-surface-variant">TC-AUD-XM5</td>
<td class="py-4 px-5 font-title-md text-title-md text-on-surface">Tai nghe Sony WH-1000XM5 Đen</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface text-right actual-cell">3</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface-variant text-right">1</td>
<td class="py-4 px-5 font-mono text-body-md font-bold text-on-surface text-right available-cell">2</td>
<td class="py-4 px-5 status-cell">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-error-container/60 text-on-error-container font-label-md text-label-md">Sắp hết ≤3</span>
</td>
<td class="py-4 px-5 text-right">
<div class="inline-flex items-center gap-2">
<input class="qty-input w-20 px-2.5 py-1.5 rounded-lg border border-outline-variant/80 bg-surface-container-lowest font-mono text-body-sm text-on-surface text-right focus:outline-none focus:border-primary" min="0" type="number" value="3"/>
<button class="save-btn px-3.5 py-1.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">Lưu</button>
</div>
</td>
</tr>
<!-- Row 6 -->
<tr class="inventory-row hover:bg-surface-container-low/40 transition-colors" data-available="15" data-held="0" data-name="Chuột Logitech MX Master 3S Graphite" data-sku="TC-MOU-MX3S">
<td class="py-4 px-5 font-mono text-body-sm text-on-surface-variant">TC-MOU-MX3S</td>
<td class="py-4 px-5 font-title-md text-title-md text-on-surface">Chuột Logitech MX Master 3S Graphite</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface text-right actual-cell">15</td>
<td class="py-4 px-5 font-mono text-body-md text-on-surface-variant text-right">0</td>
<td class="py-4 px-5 font-mono text-body-md font-bold text-on-surface text-right available-cell">15</td>
<td class="py-4 px-5 status-cell">
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-md text-label-md">Ổn định</span>
</td>
<td class="py-4 px-5 text-right">
<div class="inline-flex items-center gap-2">
<input class="qty-input w-20 px-2.5 py-1.5 rounded-lg border border-outline-variant/80 bg-surface-container-lowest font-mono text-body-sm text-on-surface text-right focus:outline-none focus:border-primary" min="0" type="number" value="15"/>
<button class="save-btn px-3.5 py-1.5 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">Lưu</button>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</section>
</div>
<script>
    (function () {
      const branchPills = document.querySelectorAll('.branch-pill');
      const searchInput = document.getElementById('sku-search');
      const lowStockToggle = document.getElementById('low-stock-toggle');
      const rows = document.querySelectorAll('.inventory-row');

      branchPills.forEach(pill => {
        pill.addEventListener('click', () => {
          branchPills.forEach(p => {
            p.className = 'branch-pill px-3.5 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant/60 text-on-surface-variant hover:text-on-surface font-body-md text-body-md transition-colors';
          });
          pill.className = 'branch-pill px-3.5 py-2 rounded-lg bg-primary-fixed/60 text-primary font-label-lg text-label-lg transition-colors';
        });
      });

      function filterRows() {
        const query = searchInput.value.trim().toLowerCase();
        const onlyLow = lowStockToggle.checked;

        rows.forEach(row => {
          const sku = row.dataset.sku.toLowerCase();
          const name = row.dataset.name.toLowerCase();
          const available = parseInt(row.dataset.available, 10);

          const matchesSearch = !query || sku.includes(query) || name.includes(query);
          const matchesLow = !onlyLow || available <= 3;

          row.style.display = (matchesSearch && matchesLow) ? '' : 'none';
        });
      }

      searchInput.addEventListener('input', filterRows);
      lowStockToggle.addEventListener('change', filterRows);

      document.querySelectorAll('.save-btn').forEach(btn => {
        btn.addEventListener('click', () => {
          const row = btn.closest('.inventory-row');
          const input = row.querySelector('.qty-input');
          const actualVal = Math.max(0, parseInt(input.value || '0', 10));
          const heldVal = parseInt(row.dataset.held, 10);
          const availableVal = Math.max(0, actualVal - heldVal);

          row.dataset.available = availableVal;
          row.querySelector('.actual-cell').textContent = actualVal;
          row.querySelector('.available-cell').textContent = availableVal;

          const statusCell = row.querySelector('.status-cell');
          if (availableVal === 0) {
            statusCell.innerHTML = '<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-surface-container-high text-on-surface-variant font-label-md text-label-md">Hết hàng</span>';
          } else if (availableVal <= 3) {
            statusCell.innerHTML = '<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-error-container/60 text-on-error-container font-label-md text-label-md">Sắp hết ≤3</span>';
          } else {
            statusCell.innerHTML = '<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-md text-label-md">Ổn định</span>';
          }

          const originalText = btn.textContent;
          btn.textContent = 'Đã lưu';
          btn.classList.remove('bg-primary-container', 'hover:bg-primary');
          btn.classList.add('bg-secondary', 'hover:bg-secondary');
          setTimeout(() => {
            btn.textContent = originalText;
            btn.classList.remove('bg-secondary', 'hover:bg-secondary');
            btn.classList.add('bg-primary-container', 'hover:bg-primary');
          }, 1200);

          filterRows();
        });
      });
    })();
  </script>
</body>
</html>
