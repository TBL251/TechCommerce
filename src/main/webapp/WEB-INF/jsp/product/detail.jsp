<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Chi tiết Sản phẩm - TechCommerce</title>
    
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-6">
<!-- Breadcrumb -->
<nav class="flex items-center gap-2 font-body-sm text-body-sm text-on-surface-variant mb-5">
<a class="hover:text-primary transition-colors" href="${ctx}/">Trang chủ</a>
<span>/</span>
<a class="hover:text-primary transition-colors" href="#">Laptop</a>
<span>/</span>
<span class="text-on-surface font-medium">MacBook Pro 14 M4</span>
</nav>
<!-- Product Hero Card -->
<section class="bg-surface-container-lowest rounded-2xl border border-outline-variant p-7 grid grid-cols-1 lg:grid-cols-2 gap-8">
<!-- Left: Product Gallery -->
<div class="flex flex-col gap-4">
<div class="aspect-[4/3] w-full rounded-xl bg-surface-container-low border border-outline-variant overflow-hidden flex items-center justify-center">
<img class="w-full h-full object-cover" data-alt="A crisp, high-resolution studio photograph of a Space Black MacBook Pro 14-inch laptop open at a slight angle on a clean, bright minimalist white surface. Soft, diffused daylight illuminates the sleek aluminum chassis and vibrant Liquid Retina XDR display. The aesthetic is airy, modern, and clutter-free, matching a light-mode TechCommerce interface with subtle slate-gray shadows and pristine white surroundings." id="main-product-img" src="https://lh3.googleusercontent.com/aida-public/AB6AXuBEQ8VNQM-lSTV2SqnyJ2scDmYxtN-5KqdTxfyz9N-PCf4Kq9cVgQqTBL_i6egPdAEynkB5wccwGMXD6AlRsRem0X7qomL_JcHL3RlXQ_4fjTVhXZnHT7M0XYwnDOjlzDrm7nUSKQgoCcVmKr6znsOHw36DMOKTnFHReGZyo3zHyU-To0I8kQYs1ApFOfDKBd2Nmm5_Pq9x3wts1pArgC4B3xIFEH36rVbTZuNaJYZyikPwrynDHqZGzDkGg7Wafvw"/>
</div>
<div class="grid grid-cols-3 gap-3">
<button class="thumb-btn aspect-[4/3] rounded-lg overflow-hidden border-2 border-primary bg-surface-container-low transition-all" onclick="selectThumb(this)" type="button">
<img class="w-full h-full object-cover" data-alt="Front three-quarter studio view of a Space Black MacBook Pro 14-inch laptop on a pure white background, showcasing the crisp keyboard and glowing screen in a bright, minimalist light-mode aesthetic." src="https://lh3.googleusercontent.com/aida-public/AB6AXuAjA8lIDIj-RxmLD90aJ3s8TXT28Tuhr1Q2I8AGIXjXJjSa1W0Yuet3YzP-ACzIlV2-dKcXF-ghOBEW0ohezboWYHzKqkXi3QqTgdWBav4rkTMwlSr66Lt-b_jiz07LyqR9gwMtFuLqg7Fc2Ei4Do21ZLU49EFeSD7zEpQqkcDRjA0w0XWuwS1GaDbEGWh8NdCwq0MDetMFKEO8WgSXhJb4dOz_3gGI9xHOVZ7MoN48DrnIcI4R4MJs5A_rSlAunSA"/>
</button>
<button class="thumb-btn aspect-[4/3] rounded-lg overflow-hidden border border-outline-variant hover:border-primary/60 bg-surface-container-low transition-all" onclick="selectThumb(this)" type="button">
<img class="w-full h-full object-cover" data-alt="Side profile studio photograph of a sleek Space Black MacBook Pro 14-inch showing the thin aluminum unibody, Thunderbolt ports, and MagSafe connector against a clean, bright white backdrop." src="https://lh3.googleusercontent.com/aida-public/AB6AXuC8PPIMdacpWzXbA9AFoiHklQz3dOey_i1KdWpLdrdMxhWtWGFlNbToGTX7S6BzBMNUlclM6IBettzdxT6LFlxVcR3PYrQcuE2wlNhvADEYcemtDqV4URPwTczPhhSeV8YiUaiSAvIkKCSmYDs41eLB-nralkrjJdQ5XdU9a3FNAd2PerIKx1D1S9YoSkWOaoXnAfPWitkHpFRF0u7gT4wxrU7z8KPr1kVzxcoADFxGQYiF2Wd4Q2B2v_kP21gdHi8"/>
</button>
<button class="thumb-btn aspect-[4/3] rounded-lg overflow-hidden border border-outline-variant hover:border-primary/60 bg-surface-container-low transition-all" onclick="selectThumb(this)" type="button">
<img class="w-full h-full object-cover" data-alt="Top-down studio close-up of the Space Black MacBook Pro 14-inch backlit Magic Keyboard and large Force Touch trackpad, illuminated by soft, even daylight on a minimalist white desk." src="https://lh3.googleusercontent.com/aida-public/AB6AXuCx6WorRIM55r7wW-mn_OoeMzk9U7cqosuDS6JZVSJIwBR-EtDPq_J6T4BNYEDgpSDtQBLInuMyPuj1AbAQX9OEvYi82NWL84NNIjf3b_TcFKeLZECiek3y6ida15FX9jc7RcEEy_68JxJRkYicNqFPVWOdWr9XqqYAqq7DOH1Mt4t3go65V4hBKwVNf0ZA_EA3ClGemaN6_A3XneEv4-Bs2PUJyZx0HX2DBSoGJlP3eNoyWg0GEYrWaJ44HWHShaY"/>
</button>
</div>
</div>
<!-- Right: Product Info & Actions -->
<div class="flex flex-col justify-between gap-5">
<div class="space-y-4">
<div class="flex flex-wrap items-center justify-between gap-2">
<h1 class="font-headline-md text-headline-md text-on-surface">MacBook Pro 14 M4</h1>
<span class="px-2.5 py-1 rounded-full bg-surface-container-low text-on-surface-variant font-label-sm text-label-sm border border-outline-variant">
              SKU: MBP14-M4-16-512
            </span>
</div>
<div class="font-headline-lg text-headline-lg text-primary">
            42.990.000₫
          </div>
<!-- Variant Chips -->
<div class="space-y-3 pt-1">
<div class="flex items-center gap-3">
<span class="font-label-md text-label-md text-on-surface-variant w-20">Màu sắc</span>
<div class="flex items-center gap-2">
<button class="px-3.5 py-1.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-md text-label-md border border-primary/30" type="button">Đen</button>
<button class="px-3.5 py-1.5 rounded-full bg-surface-container-low text-on-surface-variant font-label-md text-label-md border border-outline-variant hover:border-primary/40 transition-colors" type="button">Bạc</button>
</div>
</div>
<div class="flex items-center gap-3">
<span class="font-label-md text-label-md text-on-surface-variant w-20">Cấu hình</span>
<div class="flex items-center gap-2">
<button class="px-3.5 py-1.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-md text-label-md border border-primary/30" type="button">16GB-512GB</button>
<button class="px-3.5 py-1.5 rounded-full bg-surface-container-low text-on-surface-variant font-label-md text-label-md border border-outline-variant hover:border-primary/40 transition-colors" type="button">24GB-1TB</button>
</div>
</div>
</div>
<!-- Branch Stock Box -->
<div class="bg-surface-container-low rounded-xl p-4 border border-outline-variant space-y-2.5">
<div class="flex items-center justify-between gap-2 flex-wrap">
<div class="flex items-center gap-2">
<span class="material-symbols-outlined text-secondary text-[18px]">storefront</span>
<span class="font-label-lg text-label-lg text-on-surface">HN-01 Hà Nội:</span>
</div>
<span class="px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-md text-label-md">
                Chỉ còn 3 máy · Nhận sau 15 phút
              </span>
</div>
<div class="flex items-center justify-between text-body-sm font-body-sm text-on-surface-variant pt-1 border-t border-outline-variant/60">
<span>HCM-01: Còn hàng <a class="text-primary hover:underline font-medium" href="#">(Đổi sang)</a></span>
<span>DN-01: Tạm hết</span>
</div>
</div>
</div>
<!-- Action Buttons -->
<div class="space-y-3 pt-2">
<div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
<button class="w-full py-3 px-5 rounded-lg bg-primary text-on-primary font-label-lg text-label-lg hover:bg-primary-container transition-colors flex items-center justify-center gap-2" type="button">
<span>Mua ngay</span>
</button>
<button class="w-full py-3 px-5 rounded-lg bg-secondary-container text-on-secondary-container font-label-lg text-label-lg hover:opacity-90 transition-opacity flex items-center justify-center gap-2" type="button">
<span class="material-symbols-outlined text-[18px]">add_shopping_cart</span>
<span>Thêm vào giỏ</span>
</button>
</div>
<div class="flex items-center justify-center gap-6 pt-1">
<button class="flex items-center gap-1.5 font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors" type="button">
<span class="material-symbols-outlined text-[18px]">compare_arrows</span>
<span>So sánh</span>
</button>
<button class="flex items-center gap-1.5 font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors" type="button">
<span class="material-symbols-outlined text-[18px]">favorite</span>
<span>Yêu thích</span>
</button>
</div>
</div>
</div>
</section>
<!-- Bottom 2-Column Details -->
<section class="grid grid-cols-1 lg:grid-cols-2 gap-6 mt-6 items-start">
<!-- Left Card: Specifications -->
<div class="bg-surface-container-lowest rounded-2xl border border-outline-variant p-6">
<h2 class="font-title-lg text-title-lg text-on-surface mb-4">Thông số kỹ thuật</h2>
<div class="divide-y divide-outline-variant/60">
<div class="py-3 flex justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Chip xử lý</span>
<span class="font-body-md text-body-md text-on-surface font-medium text-right">Apple M4 (10-core CPU, 10-core GPU)</span>
</div>
<div class="py-3 flex justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">RAM</span>
<span class="font-body-md text-body-md text-on-surface font-medium text-right">16GB Unified Memory</span>
</div>
<div class="py-3 flex justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Ổ cứng SSD</span>
<span class="font-body-md text-body-md text-on-surface font-medium text-right">512GB NVMe</span>
</div>
<div class="py-3 flex justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Màn hình</span>
<span class="font-body-md text-body-md text-on-surface font-medium text-right">14.2" Liquid Retina XDR 120Hz</span>
</div>
<div class="py-3 flex justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Pin &amp; Sạc</span>
<span class="font-body-md text-body-md text-on-surface font-medium text-right">72.4Wh · Lên đến 24 giờ</span>
</div>
<div class="py-3 flex justify-between gap-4">
<span class="font-body-md text-body-md text-on-surface-variant">Cổng kết nối</span>
<span class="font-body-md text-body-md text-on-surface font-medium text-right">3x Thunderbolt 4, HDMI, SDXC, MagSafe 3</span>
</div>
</div>
</div>
<!-- Right Stacked Cards: Reviews & Q&A -->
<div class="space-y-6">
<!-- Reviews Card -->
<div class="bg-surface-container-lowest rounded-2xl border border-outline-variant p-6 space-y-5">
<div class="flex items-center justify-between flex-wrap gap-2">
<h2 class="font-title-lg text-title-lg text-on-surface">Đánh giá (4.8★ · 24 đánh giá đã mua)</h2>
</div>
<!-- Rating Summary -->
<div class="flex items-center gap-6 bg-surface-container-low rounded-xl p-4">
<div class="text-center shrink-0">
<div class="font-headline-lg text-headline-lg text-on-surface">4.8</div>
<div class="flex items-center justify-center text-amber-400">
<span class="material-symbols-outlined text-[16px]" style="font-variation-settings: 'FILL' 1;">star</span>
<span class="material-symbols-outlined text-[16px]" style="font-variation-settings: 'FILL' 1;">star</span>
<span class="material-symbols-outlined text-[16px]" style="font-variation-settings: 'FILL' 1;">star</span>
<span class="material-symbols-outlined text-[16px]" style="font-variation-settings: 'FILL' 1;">star</span>
<span class="material-symbols-outlined text-[16px]" style="font-variation-settings: 'FILL' 1;">star</span>
</div>
</div>
<div class="flex-1 space-y-1.5">
<div class="flex items-center gap-2">
<span class="font-label-sm text-label-sm text-on-surface-variant w-6">5★</span>
<div class="flex-1 h-2 bg-surface-container-highest rounded-full overflow-hidden">
<div class="h-full bg-primary rounded-full w-[85%]"></div>
</div>
</div>
<div class="flex items-center gap-2">
<span class="font-label-sm text-label-sm text-on-surface-variant w-6">4★</span>
<div class="flex-1 h-2 bg-surface-container-highest rounded-full overflow-hidden">
<div class="h-full bg-primary rounded-full w-[12%]"></div>
</div>
</div>
<div class="flex items-center gap-2">
<span class="font-label-sm text-label-sm text-on-surface-variant w-6">3★</span>
<div class="flex-1 h-2 bg-surface-container-highest rounded-full overflow-hidden">
<div class="h-full bg-primary rounded-full w-[3%]"></div>
</div>
</div>
</div>
</div>
<!-- 2 Concise Reviews -->
<div class="divide-y divide-outline-variant/60">
<div class="pb-4 space-y-1.5">
<div class="flex items-center justify-between gap-2">
<span class="font-label-lg text-label-lg text-on-surface">Minh Tuấn</span>
<span class="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-label-sm">Đã mua tại HN-01</span>
</div>
<p class="font-body-md text-body-md text-on-surface-variant">Máy chạy cực mượt, màn hình XDR rất nét. Nhận hàng tại chi nhánh HN-01 chỉ mất 10 phút.</p>
</div>
<div class="pt-4 space-y-1.5">
<div class="flex items-center justify-between gap-2">
<span class="font-label-lg text-label-lg text-on-surface">Lan Anh</span>
<span class="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-label-sm">Đã mua tại HN-01</span>
</div>
<p class="font-body-md text-body-md text-on-surface-variant">Pin trâu dùng cả ngày làm việc không cần sạc, màu Đen nhám nhìn rất sang.</p>
</div>
</div>
</div>
<!-- Q&A Card -->
<div class="bg-surface-container-lowest rounded-2xl border border-outline-variant p-6 space-y-4">
<h2 class="font-title-lg text-title-lg text-on-surface">Hỏi đáp Q&amp;A</h2>
<div class="flex items-center gap-2">
<input class="flex-1 bg-surface-container-low border border-outline-variant rounded-lg px-3.5 py-2 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:ring-2 focus:ring-primary/30 focus:border-primary" placeholder="Đặt câu hỏi về sản phẩm..." type="text"/>
<button class="px-4 py-2 rounded-lg bg-primary text-on-primary font-label-lg text-label-lg hover:bg-primary-container transition-colors shrink-0" type="button">
              Gửi
            </button>
</div>
<div class="bg-surface-container-low rounded-xl p-4 space-y-2">
<div class="font-body-md text-body-md text-on-surface font-medium">
              Máy có hỗ trợ xuất ra 2 màn hình rời cùng lúc không?
            </div>
<div class="flex items-start gap-2 pt-1">
<span class="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-label-sm shrink-0">Nhân viên TechCommerce</span>
<p class="font-body-sm text-body-sm text-on-surface-variant">Dạ có ạ, MacBook Pro 14 M4 hỗ trợ xuất tối đa 2 màn hình rời độ phân giải lên đến 6K qua Thunderbolt 4 ngay cả khi mở nắp máy.</p>
</div>
</div>
</div>
</div>
</section>
</div>
<script>
    function selectThumb(btn) {
      document.querySelectorAll('.thumb-btn').forEach(el => {
        el.classList.remove('border-2', 'border-primary');
        el.classList.add('border', 'border-outline-variant');
      });
      btn.classList.remove('border', 'border-outline-variant');
      btn.classList.add('border-2', 'border-primary');
    }
  </script>
</body>
</html>
