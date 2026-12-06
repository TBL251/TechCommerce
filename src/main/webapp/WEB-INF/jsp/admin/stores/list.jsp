<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Hệ thống Chi nhánh - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
      font-size: 20px;
    }
    .icon-filled {
      font-variation-settings: 'FILL' 1, 'wght' 500, 'GRAD' 0, 'opsz' 20;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="w-full space-y-6">
<div class="grid grid-cols-12 gap-6 items-start">
<!-- LEFT CARD (7 cols): Danh sách chi nhánh -->
<section class="col-span-12 lg:col-span-7 bg-surface-container-lowest rounded-xl border border-outline-variant overflow-hidden">
<div class="px-6 py-5 border-b border-outline-variant flex items-center justify-between">
<h2 class="font-title-md text-title-md font-semibold text-on-surface">Danh sách chi nhánh (3 cơ sở)</h2>
<span class="font-body-sm text-body-sm text-on-surface-variant">Cập nhật theo thời gian thực</span>
</div>
<div class="overflow-x-auto">
<table style="min-width:100%" class="w-full text-left border-collapse">
<thead>
<tr class="border-b border-outline-variant bg-surface-container-low/60 text-on-surface-variant font-label-md text-label-md">
<th class="py-3.5 px-5 font-semibold">Mã cơ sở</th>
<th class="py-3.5 px-4 font-semibold">Tên &amp; Địa chỉ</th>
<th class="py-3.5 px-4 font-semibold">Giờ mở cửa</th>
<th class="py-3.5 px-4 font-semibold">Trạng thái</th>
<th class="py-3.5 px-5 font-semibold text-right">Thao tác</th>
</tr>
</thead>
<tbody class="divide-y divide-outline-variant" id="branch-table-body">
<!-- Row 1: HN-01 (Selected) -->
<tr class="branch-row bg-primary-fixed/40 transition-colors cursor-pointer" data-branch="HN-01">
<td class="py-4 px-5 align-top">
<span class="font-mono font-bold text-on-surface text-body-md">HN-01</span>
</td>
<td class="py-4 px-4 align-top">
<div class="font-title-md text-body-md font-semibold text-on-surface">TechCommerce Cầu Giấy</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">128 Xuân Thủy, Cầu Giấy, Hà Nội</div>
</td>
<td class="py-4 px-4 align-top font-body-md text-body-md text-on-surface-variant whitespace-nowrap">
                    08:30 – 21:30
                  </td>
<td class="py-4 px-4 align-top">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md font-semibold whitespace-nowrap">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang hoạt động
                    </span>
</td>
<td class="py-4 px-5 align-top text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline font-semibold" onclick="selectBranch('HN-01')" type="button">Sửa</button>
</td>
</tr>
<!-- Row 2: HCM-01 -->
<tr class="branch-row hover:bg-surface-container-low/50 transition-colors cursor-pointer" data-branch="HCM-01">
<td class="py-4 px-5 align-top">
<span class="font-mono font-bold text-on-surface text-body-md">HCM-01</span>
</td>
<td class="py-4 px-4 align-top">
<div class="font-title-md text-body-md font-semibold text-on-surface">TechCommerce Quận 1</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">45 Nguyễn Thị Minh Khai, Quận 1, TP.HCM</div>
</td>
<td class="py-4 px-4 align-top font-body-md text-body-md text-on-surface-variant whitespace-nowrap">
                    08:30 – 22:00
                  </td>
<td class="py-4 px-4 align-top">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md font-semibold whitespace-nowrap">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang hoạt động
                    </span>
</td>
<td class="py-4 px-5 align-top text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline font-semibold" onclick="selectBranch('HCM-01')" type="button">Sửa</button>
</td>
</tr>
<!-- Row 3: DN-01 -->
<tr class="branch-row hover:bg-surface-container-low/50 transition-colors cursor-pointer" data-branch="DN-01">
<td class="py-4 px-5 align-top">
<span class="font-mono font-bold text-on-surface text-body-md">DN-01</span>
</td>
<td class="py-4 px-4 align-top">
<div class="font-title-md text-body-md font-semibold text-on-surface">TechCommerce Hải Châu</div>
<div class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">210 Nguyễn Văn Linh, Hải Châu, Đà Nẵng</div>
</td>
<td class="py-4 px-4 align-top font-body-md text-body-md text-on-surface-variant whitespace-nowrap">
                    08:30 – 21:30
                  </td>
<td class="py-4 px-4 align-top">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md font-semibold whitespace-nowrap">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Đang hoạt động
                    </span>
</td>
<td class="py-4 px-5 align-top text-right">
<button class="font-label-lg text-label-lg text-primary hover:underline font-semibold" onclick="selectBranch('DN-01')" type="button">Sửa</button>
</td>
</tr>
</tbody>
</table>
</div>
</section>
<!-- RIGHT CARD (5 cols): Thêm / Cập nhật chi nhánh -->
<section class="col-span-12 lg:col-span-5 bg-surface-container-lowest rounded-xl border border-outline-variant p-6">
<div class="flex items-center justify-between pb-4 mb-5 border-b border-outline-variant">
<h2 class="font-title-md text-title-md font-semibold text-on-surface">Thêm / Cập nhật chi nhánh</h2>
<span class="px-2.5 py-0.5 rounded-full bg-primary-fixed text-primary font-label-sm text-label-sm font-semibold" id="form-mode-badge">Đang chỉnh sửa</span>
</div>
<form class="space-y-4" id="branch-form" onsubmit="handleSave(event)">
<div class="grid grid-cols-2 gap-4">
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="branch-code">Mã chi nhánh</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest font-mono text-body-md text-on-surface focus:border-primary focus:ring-primary/20" id="branch-code" type="text" value="HN-01"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="branch-region">Khu vực</label>
<select class="w-full rounded-lg border-outline-variant bg-surface-container-lowest font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary/20" id="branch-region">
<option selected="" value="Miền Bắc">Miền Bắc</option>
<option value="Miền Trung">Miền Trung</option>
<option value="Miền Nam">Miền Nam</option>
</select>
</div>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="branch-name">Tên chi nhánh</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary/20" id="branch-name" type="text" value="TechCommerce Cầu Giấy"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="branch-address">Địa chỉ chi tiết</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary/20" id="branch-address" type="text" value="128 Xuân Thủy, Cầu Giấy, Hà Nội"/>
</div>
<div class="grid grid-cols-2 gap-4">
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="branch-hotline">Số hotline</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary/20" id="branch-hotline" type="text" value="024 3888 1101"/>
</div>
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="branch-hours">Giờ mở cửa</label>
<input class="w-full rounded-lg border-outline-variant bg-surface-container-lowest font-body-md text-body-md text-on-surface focus:border-primary focus:ring-primary/20" id="branch-hours" type="text" value="08:30 – 21:30"/>
</div>
</div>
<!-- Toggle "Đang hoạt động" -->
<div class="pt-2 flex items-center justify-between">
<div>
<span class="block font-label-lg text-label-lg text-on-surface">Đang hoạt động</span>
<span class="block font-body-sm text-body-sm text-on-surface-variant">Hiển thị chi nhánh trên toàn hệ thống</span>
</div>
<button aria-checked="true" class="relative inline-flex h-6 w-11 shrink-0 cursor-pointer rounded-full border-2 border-transparent bg-secondary transition-colors duration-200 ease-in-out focus:outline-none" id="status-toggle" onclick="toggleStatus()" role="switch" type="button">
<span class="pointer-events-none inline-block h-5 w-5 transform rounded-full bg-surface-container-lowest transition duration-200 ease-in-out translate-x-5" id="status-toggle-knob"></span>
</button>
</div>
<!-- Action Row -->
<div class="pt-4 border-t border-outline-variant flex items-center gap-3">
<button class="flex-1 py-2.5 px-4 rounded-lg bg-primary text-on-primary font-label-lg text-label-lg font-semibold hover:bg-primary-container transition-colors" type="submit">
                Lưu thông tin
              </button>
<button class="py-2.5 px-4 rounded-lg border border-outline-variant bg-surface-container-lowest text-on-surface font-label-lg text-label-lg font-medium hover:bg-surface-container-low transition-colors" onclick="resetForNewBranch()" type="button">
                + Thêm chi nhánh mới
              </button>
</div>
</form>
</section>
</div>
</div>
<script>
    const branches = {
      'HN-01': {
        code: 'HN-01',
        name: 'TechCommerce Cầu Giấy',
        region: 'Miền Bắc',
        address: '128 Xuân Thủy, Cầu Giấy, Hà Nội',
        hotline: '024 3888 1101',
        hours: '08:30 – 21:30',
        active: true
      },
      'HCM-01': {
        code: 'HCM-01',
        name: 'TechCommerce Quận 1',
        region: 'Miền Nam',
        address: '45 Nguyễn Thị Minh Khai, Quận 1, TP.HCM',
        hotline: '028 3888 2201',
        hours: '08:30 – 22:00',
        active: true
      },
      'DN-01': {
        code: 'DN-01',
        name: 'TechCommerce Hải Châu',
        region: 'Miền Trung',
        address: '210 Nguyễn Văn Linh, Hải Châu, Đà Nẵng',
        hotline: '0236 3888 3301',
        hours: '08:30 – 21:30',
        active: true
      }
    };

    function selectBranch(code) {
      const data = branches[code];
      if (!data) return;

      document.querySelectorAll('.branch-row').forEach(row => {
        if (row.dataset.branch === code) {
          row.classList.add('bg-primary-fixed/40');
          row.classList.remove('hover:bg-surface-container-low/50');
        } else {
          row.classList.remove('bg-primary-fixed/40');
          row.classList.add('hover:bg-surface-container-low/50');
        }
      });

      document.getElementById('branch-code').value = data.code;
      document.getElementById('branch-name').value = data.name;
      document.getElementById('branch-region').value = data.region;
      document.getElementById('branch-address').value = data.address;
      document.getElementById('branch-hotline').value = data.hotline;
      document.getElementById('branch-hours').value = data.hours;
      document.getElementById('form-mode-badge').textContent = 'Đang chỉnh sửa';
      setToggleState(data.active);
    }

    function resetForNewBranch() {
      document.querySelectorAll('.branch-row').forEach(row => {
        row.classList.remove('bg-primary-fixed/40');
        row.classList.add('hover:bg-surface-container-low/50');
      });
      document.getElementById('branch-code').value = '';
      document.getElementById('branch-name').value = '';
      document.getElementById('branch-region').value = 'Miền Bắc';
      document.getElementById('branch-address').value = '';
      document.getElementById('branch-hotline').value = '';
      document.getElementById('branch-hours').value = '08:30 – 21:30';
      document.getElementById('form-mode-badge').textContent = 'Tạo mới';
      setToggleState(true);
      document.getElementById('branch-code').focus();
    }

    function setToggleState(isActive) {
      const btn = document.getElementById('status-toggle');
      const knob = document.getElementById('status-toggle-knob');
      btn.setAttribute('aria-checked', String(isActive));
      if (isActive) {
        btn.classList.remove('bg-outline-variant');
        btn.classList.add('bg-secondary');
        knob.classList.remove('translate-x-0');
        knob.classList.add('translate-x-5');
      } else {
        btn.classList.remove('bg-secondary');
        btn.classList.add('bg-outline-variant');
        knob.classList.remove('translate-x-5');
        knob.classList.add('translate-x-0');
      }
    }

    function toggleStatus() {
      const btn = document.getElementById('status-toggle');
      const current = btn.getAttribute('aria-checked') === 'true';
      setToggleState(!current);
    }

    function handleSave(e) {
      e.preventDefault();
      const toast = document.getElementById('toast');
      toast.classList.remove('hidden');
      toast.classList.add('flex');
      setTimeout(() => {
        toast.classList.add('hidden');
        toast.classList.remove('flex');
      }, 2500);
    }

    document.querySelectorAll('.branch-row').forEach(row => {
      row.addEventListener('click', (e) => {
        if (e.target.tagName !== 'BUTTON') {
          selectBranch(row.dataset.branch);
        }
      });
    });
  </script>
</body>
</html>
