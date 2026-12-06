<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đơn hàng của tôi - TechCommerce</title>
    <style>
    
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-8">
<!-- Top Row: Title + Filter Pills -->
<div class="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
<div class="flex items-center gap-3">
<h1 class="font-headline-md text-headline-md text-on-surface">Đơn hàng của tôi</h1>
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/40 text-on-secondary-container font-label-sm text-label-sm">
<span class="w-1.5 h-1.5 rounded-full bg-secondary animate-pulse"></span>
          Trực tiếp
        </span>
</div>
<div class="flex flex-wrap items-center gap-2" id="filter-pills">
<button class="filter-btn px-3.5 py-1.5 rounded-full font-label-md text-label-md bg-primary-fixed/80 text-primary transition-colors" data-filter="all" type="button">
          Tất cả (4)
        </button>
<button class="filter-btn px-3.5 py-1.5 rounded-full font-label-md text-label-md bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:border-primary/50 hover:text-primary transition-colors" data-filter="processing" type="button">
          Đang xử lý
        </button>
<button class="filter-btn px-3.5 py-1.5 rounded-full font-label-md text-label-md bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:border-primary/50 hover:text-primary transition-colors" data-filter="ready" type="button">
          Sẵn sàng nhận tại quầy
        </button>
<button class="filter-btn px-3.5 py-1.5 rounded-full font-label-md text-label-md bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:border-primary/50 hover:text-primary transition-colors" data-filter="completed" type="button">
          Hoàn tất
        </button>
<button class="filter-btn px-3.5 py-1.5 rounded-full font-label-md text-label-md bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:border-primary/50 hover:text-primary transition-colors" data-filter="return" type="button">
          Đổi trả
        </button>
</div>
</div>
<!-- 2-Column Split Layout (7:5 ratio, 24px gap) -->
<div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
<!-- Left Column (7 cols): Order Cards -->
<div class="lg:col-span-7 flex flex-col gap-4">
<!-- Order Card 1 (Active Selected) -->
<article class="order-card bg-surface-container-lowest rounded-xl border-2 border-primary-fixed-dim p-6 transition-all cursor-pointer" data-status="ready">
<div class="flex flex-wrap items-center justify-between gap-2 mb-5">
<div class="flex items-center gap-2.5">
<span class="font-title-md text-title-md text-on-surface">#TC-20261206-018</span>
<span class="text-outline-variant">·</span>
<span class="inline-flex items-center gap-1 font-body-sm text-body-sm text-on-surface-variant">
<span class="material-symbols-outlined text-[16px] text-primary">storefront</span>
                Nhận tại quầy HN-01
              </span>
</div>
<span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-md text-label-md">
              Sẵn sàng nhận hàng
            </span>
</div>
<!-- 4-Step Horizontal Progress Bar -->
<div class="mb-6">
<div class="relative flex items-center justify-between">
<!-- Connecting Line -->
<div class="absolute left-0 right-0 top-3.5 h-0.5 bg-secondary-container -z-0 mx-6"></div>
<!-- Step 1 -->
<div class="relative z-10 flex flex-col items-center gap-1.5 text-center">
<div class="w-7 h-7 rounded-full bg-secondary text-on-secondary flex items-center justify-center">
<span class="material-symbols-outlined text-[16px]">check</span>
</div>
<span class="font-label-sm text-label-sm text-on-surface">Đã đặt</span>
</div>
<!-- Step 2 -->
<div class="relative z-10 flex flex-col items-center gap-1.5 text-center">
<div class="w-7 h-7 rounded-full bg-secondary text-on-secondary flex items-center justify-center">
<span class="material-symbols-outlined text-[16px]">check</span>
</div>
<span class="font-label-sm text-label-sm text-on-surface">Xác nhận</span>
</div>
<!-- Step 3 -->
<div class="relative z-10 flex flex-col items-center gap-1.5 text-center">
<div class="w-7 h-7 rounded-full bg-secondary text-on-secondary flex items-center justify-center">
<span class="material-symbols-outlined text-[16px]">check</span>
</div>
<span class="font-label-sm text-label-sm text-on-surface">Đang chuẩn bị</span>
</div>
<!-- Step 4 -->
<div class="relative z-10 flex flex-col items-center gap-1.5 text-center">
<div class="w-7 h-7 rounded-full bg-primary text-on-primary flex items-center justify-center ring-4 ring-primary-fixed">
<span class="material-symbols-outlined text-[16px]">check</span>
</div>
<span class="font-label-sm text-label-sm text-primary font-semibold">Sẵn sàng nhận tại quầy</span>
</div>
</div>
</div>
<!-- Order Summary Footer -->
<div class="pt-4 border-t border-outline-variant/60 flex flex-wrap items-center justify-between gap-2">
<span class="font-body-md text-body-md text-on-surface">MacBook Air 13" M3 + 1 sản phẩm</span>
<span class="font-title-md text-title-md text-on-surface">29.980.000₫</span>
</div>
</article>
<!-- Order Card 2 -->
<article class="order-card bg-surface-container-lowest rounded-xl border border-outline-variant p-6 hover:border-primary-fixed-dim transition-all cursor-pointer" data-status="completed">
<div class="flex flex-wrap items-center justify-between gap-2 mb-4">
<div class="flex items-center gap-2.5">
<span class="font-title-md text-title-md text-on-surface">#TC-20261202-009</span>
<span class="text-outline-variant">·</span>
<span class="font-body-sm text-body-sm text-on-surface-variant">Hoàn tất (02/12/2026)</span>
</div>
<span class="inline-flex items-center px-2.5 py-1 rounded-full bg-surface-container-low text-on-surface-variant font-label-md text-label-md">
              Đã giao
            </span>
</div>
<div class="flex flex-wrap items-center justify-between gap-4">
<div>
<p class="font-body-md text-body-md text-on-surface mb-1">Chuột Logitech G Pro X Superlight 2</p>
<p class="font-title-md text-title-md text-on-surface">3.490.000₫</p>
</div>
<button class="px-4 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low text-on-surface font-label-md text-label-md transition-colors" onclick="focusReturnForm()" type="button">
              Yêu cầu đổi trả (Còn 3 ngày)
            </button>
</div>
</article>
</div>
<!-- Right Column (5 cols): 7-Day Return Request Card -->
<aside class="lg:col-span-5">
<div class="bg-surface-container-lowest rounded-xl border border-outline-variant p-6" id="return-card">
<div class="mb-4">
<span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/40 text-on-secondary-container font-label-sm text-label-sm mb-3">
<span class="material-symbols-outlined text-[14px]">verified</span>
              Trong hạn 7 ngày đổi trả
            </span>
<h2 class="font-title-lg text-title-lg text-on-surface">
              Yêu cầu đổi trả trong 7 ngày (#TC-20261202-009)
            </h2>
</div>
<!-- Selected Item -->
<div class="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant/60 mb-5 flex items-center justify-between gap-3">
<span class="font-body-md text-body-md text-on-surface font-medium">1× Chuột Logitech G Pro X Superlight 2</span>
<span class="font-label-md text-label-md text-on-surface-variant shrink-0">3.490.000₫</span>
</div>
<form class="flex flex-col gap-4" id="return-form">
<!-- Reason Select -->
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="return-reason">
                Lý do đổi trả
              </label>
<select class="w-full rounded-lg border border-outline-variant bg-surface-container-lowest px-3 py-2.5 font-body-md text-body-md text-on-surface focus:border-primary focus:ring-0" id="return-reason">
<option value="defect">Sản phẩm lỗi kỹ thuật</option>
<option value="wrong">Giao sai mẫu / cấu hình</option>
<option value="damaged">Hư hỏng trong quá trình vận chuyển</option>
</select>
</div>
<!-- Concise Textarea -->
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5" for="return-note">
                Mô tả chi tiết
              </label>
<textarea class="w-full rounded-lg border border-outline-variant bg-surface-container-lowest px-3 py-2.5 font-body-md text-body-md text-on-surface placeholder:text-outline focus:border-primary focus:ring-0 resize-none" id="return-note" placeholder="Mô tả ngắn tình trạng sản phẩm..." rows="3"></textarea>
</div>
<!-- Dashed Upload Dropzone -->
<div>
<label class="block font-label-md text-label-md text-on-surface-variant mb-1.5">
                Hình ảnh minh chứng
              </label>
<label class="flex flex-col items-center justify-center gap-1.5 rounded-lg border border-dashed border-outline-variant bg-surface-container-low/60 hover:bg-surface-container-low hover:border-primary/60 px-4 py-5 cursor-pointer transition-colors text-center" for="evidence-upload">
<span class="material-symbols-outlined text-[24px] text-primary">upload_file</span>
<span class="font-body-sm text-body-sm text-on-surface-variant" id="upload-label">
                  Tải ảnh minh chứng (tối đa 3 ảnh)
                </span>
<input accept="image/*" class="hidden" id="evidence-upload" multiple="" type="file"/>
</label>
</div>
<!-- Submit Button -->
<button class="w-full mt-1 py-2.5 px-4 rounded-lg bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg transition-colors" type="submit">
              Gửi yêu cầu đổi trả
            </button>
</form>
<!-- Subtle confirmation message -->
<div class="hidden mt-4 p-3 rounded-lg bg-secondary-container/40 text-on-secondary-container font-body-sm text-body-sm flex items-center gap-2" id="return-success">
<span class="material-symbols-outlined text-[18px]">check_circle</span>
<span>Đã gửi yêu cầu đổi trả thành công. Nhân viên sẽ phản hồi trong 15 phút.</span>
</div>
</div>
</aside>
</div>
</div>
<script>
    // Filter pills interaction
    const filterButtons = document.querySelectorAll('.filter-btn');
    const orderCards = document.querySelectorAll('.order-card');

    filterButtons.forEach(btn => {
      btn.addEventListener('click', () => {
        filterButtons.forEach(b => {
          b.classList.remove('bg-primary-fixed/80', 'text-primary');
          b.classList.add('bg-surface-container-lowest', 'border', 'border-outline-variant', 'text-on-surface-variant');
        });
        btn.classList.remove('bg-surface-container-lowest', 'border', 'border-outline-variant', 'text-on-surface-variant');
        btn.classList.add('bg-primary-fixed/80', 'text-primary');

        const filter = btn.dataset.filter;
        orderCards.forEach(card => {
          if (filter === 'all' || card.dataset.status === filter) {
            card.classList.remove('hidden');
          } else {
            card.classList.add('hidden');
          }
        });
      });
    });

    // File upload label update
    const fileInput = document.getElementById('evidence-upload');
    const uploadLabel = document.getElementById('upload-label');
    fileInput.addEventListener('change', () => {
      const count = Math.min(fileInput.files.length, 3);
      if (count > 0) {
        uploadLabel.textContent = `Đã chọn \${count} ảnh minh chứng`;
      } else {
        uploadLabel.textContent = 'Tải ảnh minh chứng (tối đa 3 ảnh)';
      }
    });

    // Form submit feedback
    const returnForm = document.getElementById('return-form');
    const returnSuccess = document.getElementById('return-success');
    returnForm.addEventListener('submit', (e) => {
      e.preventDefault();
      returnSuccess.classList.remove('hidden');
    });

    function focusReturnForm() {
      document.getElementById('return-note').focus();
    }
  </script>
</body>
</html>
