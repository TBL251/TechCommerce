<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Danh sách & Tìm kiếm Sản phẩm - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
      vertical-align: middle;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-8">
<div class="grid grid-cols-12 gap-6 items-start">
<aside class="col-span-3 bg-surface-container-lowest rounded-xl border border-outline-variant p-5 space-y-6">
<div class="flex items-center justify-between gap-3 pb-4 border-b border-outline-variant/60">
<span class="font-label-lg text-label-lg text-on-surface">Chỉ hiện còn hàng tại HN-01</span>
<button aria-checked="true" class="w-10 h-6 rounded-full bg-secondary p-0.5 transition-colors duration-150 flex items-center justify-end shrink-0" id="stockToggle" role="switch" type="button">
<span class="w-5 h-5 rounded-full bg-surface-container-lowest block"></span>
</button>
</div>
<div class="space-y-3">
<h2 class="font-label-md text-label-md text-on-surface-variant">Danh mục</h2>
<div class="space-y-2.5">
<label class="flex items-center gap-2.5 cursor-pointer">
<input checked="" class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface">Laptop</span>
</label>
<label class="flex items-center gap-2.5 cursor-pointer">
<input class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface-variant">Điện thoại</span>
</label>
<label class="flex items-center gap-2.5 cursor-pointer">
<input class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface-variant">Linh kiện PC</span>
</label>
<label class="flex items-center gap-2.5 cursor-pointer">
<input class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface-variant">Màn hình</span>
</label>
</div>
</div>
<div class="space-y-3 pt-2 border-t border-outline-variant/60">
<h2 class="font-label-md text-label-md text-on-surface-variant">Thương hiệu</h2>
<div class="space-y-2.5">
<label class="flex items-center gap-2.5 cursor-pointer">
<input class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface-variant">Apple</span>
</label>
<label class="flex items-center gap-2.5 cursor-pointer">
<input class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface-variant">Dell</span>
</label>
<label class="flex items-center gap-2.5 cursor-pointer">
<input class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface-variant">ASUS</span>
</label>
<label class="flex items-center gap-2.5 cursor-pointer">
<input class="w-4 h-4 rounded border-outline-variant text-primary focus:ring-primary/30" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface-variant">Lenovo</span>
</label>
</div>
</div>
<div class="space-y-3 pt-2 border-t border-outline-variant/60">
<h2 class="font-label-md text-label-md text-on-surface-variant">Mức giá</h2>
<div class="flex flex-col gap-2">
<button class="text-left px-3 py-1.5 rounded-lg font-label-md text-label-md text-on-surface-variant hover:bg-surface-container-low transition-colors" type="button">
              Dưới 15 triệu
            </button>
<button class="text-left px-3 py-1.5 rounded-lg font-label-md text-label-md bg-primary-fixed text-on-primary-fixed-variant font-semibold" type="button">
              15 – 30 triệu
            </button>
<button class="text-left px-3 py-1.5 rounded-lg font-label-md text-label-md text-on-surface-variant hover:bg-surface-container-low transition-colors" type="button">
              Trên 30 triệu
            </button>
</div>
</div>
<div class="pt-2 border-t border-outline-variant/60">
<button class="font-label-md text-label-md text-on-surface-variant hover:text-primary transition-colors" type="button">
            Xóa bộ lọc
          </button>
</div>
</aside>
<section class="col-span-9 space-y-6">
<div class="flex items-center justify-between">
<p class="font-body-md text-body-md text-on-surface-variant">Hiển thị 24 sản phẩm tại HN-01</p>
<select class="bg-surface-container-lowest border border-outline-variant rounded-lg px-3 py-2 font-label-md text-label-md text-on-surface focus:ring-2 focus:ring-primary/30 focus:border-primary">
<option>Sắp xếp: Phổ biến nhất</option>
<option>Giá: Thấp đến cao</option>
<option>Giá: Cao đến thấp</option>
<option>Mới nhất</option>
</select>
</div>
<div class="grid grid-cols-3 gap-4">
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant p-4 flex flex-col gap-3 hover:border-primary/40 transition-colors">
<div class="bg-surface rounded-lg aspect-[4/3] overflow-hidden flex items-center justify-center p-4">
<img class="w-full h-full object-contain" data-alt="Minimalist studio product photography of a sleek silver Apple MacBook Air M3 laptop slightly angled on a pure light gray-white seamless surface. Soft diffused high-key lighting creates gentle natural shadows. Clean modern light-mode e-commerce aesthetic with subtle cool sky blue and mint teal ambient reflections, crisp metallic details, zero clutter." src="https://lh3.googleusercontent.com/aida-public/AB6AXuBQg7f7k2i8w4kcG7i1z-Fj7PGE9UQgHXye2R1veZbSmV8TWQ7ozkX0UDJ7_1zOtEqKgwSCRbehVcDJzqEwmNFadptdPRzmul6kwdwHWSD7pnKoEXVD9c1TOVr5BbCd_YwJ3QZikjeAWuq_etj-kWW242_TjbrhCflG5Q2AmBjGtcoqJSBQ28mc_fYr6FAqYLh3_5BLRT8BaofC5U53PT3NOvy04xzulsHXlAgz5_28BRwl4HAWdfO7fmrAPXIqoWU"/>
</div>
<div class="space-y-2 flex-1 flex flex-col justify-between">
<h3 class="font-title-md text-title-md text-on-surface line-clamp-2">MacBook Air 13 inch M3 16GB / 256GB</h3>
<div class="space-y-2.5">
<p class="font-mono font-semibold text-title-lg text-primary">27.990.000 ₫</p>
<div class="flex items-center justify-between pt-1">
<span class="bg-secondary-container/30 text-on-secondary-container font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
                    Còn hàng · HN-01
                  </span>
<div class="flex items-center gap-1.5 text-on-surface-variant">
<button class="p-1 hover:text-primary transition-colors" title="So sánh" type="button">
<span class="material-symbols-outlined text-[18px]">compare_arrows</span>
</button>
<button class="p-1 hover:text-primary transition-colors" title="Yêu thích" type="button">
<span class="material-symbols-outlined text-[18px]">favorite</span>
</button>
</div>
</div>
</div>
</div>
</article>
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant p-4 flex flex-col gap-3 hover:border-primary/40 transition-colors">
<div class="bg-surface rounded-lg aspect-[4/3] overflow-hidden flex items-center justify-center p-4">
<img class="w-full h-full object-contain" data-alt="Minimalist studio product photography of a Dell XPS 13 ultrabook in platinum silver resting on a clean light gray-white surface. High-key softbox lighting highlights the precision aluminum chassis and edge-to-edge display. Calm modern light-mode tech aesthetic with subtle cool blue undertones, sharp focus, and airy whitespace." src="https://lh3.googleusercontent.com/aida-public/AB6AXuAwOTGPQTBcvI5DL7uvTdxGUFB1zaX988ksf8jzabXT6W5fNICXrgUmGhaApDKm7frL-Q5I51ikuVaYcLlib4MbAWh7E4q_xNaNG7TxFa7n0t8eNitsFhtL86wfWMxrdUHoKZi1vdBY7b__Hzao6HQclt2MswSwvVYB-ZrFW7sdo_o-657vmFpCLaEr_wbhuMW7kzk56Y2EKvpDML2LOQNb7TWgbWY7jhoJ76yRemHLVYQdqHq7T6bTcc_pvTo7--s"/>
</div>
<div class="space-y-2 flex-1 flex flex-col justify-between">
<h3 class="font-title-md text-title-md text-on-surface line-clamp-2">Dell XPS 13 9340 Core Ultra 5 16GB</h3>
<div class="space-y-2.5">
<p class="font-mono font-semibold text-title-lg text-primary">29.490.000 ₫</p>
<div class="flex items-center justify-between pt-1">
<span class="bg-secondary-container/30 text-on-secondary-container font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
                    Còn hàng · HN-01
                  </span>
<div class="flex items-center gap-1.5 text-on-surface-variant">
<button class="p-1 hover:text-primary transition-colors" title="So sánh" type="button">
<span class="material-symbols-outlined text-[18px]">compare_arrows</span>
</button>
<button class="p-1 hover:text-primary transition-colors" title="Yêu thích" type="button">
<span class="material-symbols-outlined text-[18px]">favorite</span>
</button>
</div>
</div>
</div>
</div>
</article>
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant p-4 flex flex-col gap-3 hover:border-primary/40 transition-colors">
<div class="bg-surface rounded-lg aspect-[4/3] overflow-hidden flex items-center justify-center p-4">
<img class="w-full h-full object-contain" data-alt="Minimalist studio product photography of an ASUS Zenbook 14 OLED laptop in calm ponder blue-gray on a clean off-white background. Soft diffused studio lighting, crisp geometric lines, and a bright minimalist light-mode aesthetic with subtle sky blue highlights and zero background distractions." src="https://lh3.googleusercontent.com/aida-public/AB6AXuAeX--Mdhofivwk2ogMCJqztx3DAvbFP59xdJ_UCqhNWVPQnqE_r_rltglg_ZpX2RxouqfqIwfV18fdiSomHPRk0W2cVCMEf_L05fZmwb_v9fShwAWBtXMoezU45LDPuNV8jD5DAxXbDtVIGBbaCeACl1lzqB-4amuTrDSKmqFgdVMeKElUBUvfhpKs2FOpZ_YMRKn-GZz2l8Ciz6u2A-9UN7q_GjpN6rkAlQJFqt04Cj3GwDAWQDvQN3Z2lobkuwE"/>
</div>
<div class="space-y-2 flex-1 flex flex-col justify-between">
<h3 class="font-title-md text-title-md text-on-surface line-clamp-2">ASUS Zenbook 14 OLED UX3405MA</h3>
<div class="space-y-2.5">
<p class="font-mono font-semibold text-title-lg text-primary">24.990.000 ₫</p>
<div class="flex items-center justify-between pt-1">
<span class="bg-secondary-container/30 text-on-secondary-container font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
                    Còn hàng · HN-01
                  </span>
<div class="flex items-center gap-1.5 text-on-surface-variant">
<button class="p-1 hover:text-primary transition-colors" title="So sánh" type="button">
<span class="material-symbols-outlined text-[18px]">compare_arrows</span>
</button>
<button class="p-1 hover:text-primary transition-colors" title="Yêu thích" type="button">
<span class="material-symbols-outlined text-[18px]">favorite</span>
</button>
</div>
</div>
</div>
</div>
</article>
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant p-4 flex flex-col gap-3 hover:border-primary/40 transition-colors">
<div class="bg-surface rounded-lg aspect-[4/3] overflow-hidden flex items-center justify-center p-4">
<img class="w-full h-full object-contain" data-alt="Minimalist studio product photography of a Lenovo ThinkPad X1 Carbon Gen 11 in matte deep slate black positioned on a soft light gray-white surface. High-key studio lighting emphasizes the clean keyboard deck and slim profile. Modern light-mode e-commerce aesthetic, crisp focus, and generous negative space." src="https://lh3.googleusercontent.com/aida-public/AB6AXuBERh5AmXB0LoIkXUn5CPR2z3BiLDq72HtkTEDfC7QrBChiBbTnyLCEDlqCXTEFStuMvfBasTuGLeScq-FMMeft6fPuNzEXPxmqRho9pNXVir0JlZ-izmlHLPoVOTTwoB7mfuLcrmmJ5jmFVd9UjrebA8N7Wn6hN8r99ebPcV3qQoVHS4tuUNjLKkow2sMejzWz6qDHiP0UcM-z2ezHTNGWbMq2Wo-2S4UC_IsGUHpM5j7Wy90RjFd3DYJeXxHVwXk"/>
</div>
<div class="space-y-2 flex-1 flex flex-col justify-between">
<h3 class="font-title-md text-title-md text-on-surface line-clamp-2">Lenovo ThinkPad X1 Carbon Gen 11</h3>
<div class="space-y-2.5">
<p class="font-mono font-semibold text-title-lg text-primary">28.900.000 ₫</p>
<div class="flex items-center justify-between pt-1">
<span class="bg-secondary-container/30 text-on-secondary-container font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
                    Còn hàng · HN-01
                  </span>
<div class="flex items-center gap-1.5 text-on-surface-variant">
<button class="p-1 hover:text-primary transition-colors" title="So sánh" type="button">
<span class="material-symbols-outlined text-[18px]">compare_arrows</span>
</button>
<button class="p-1 hover:text-primary transition-colors" title="Yêu thích" type="button">
<span class="material-symbols-outlined text-[18px]">favorite</span>
</button>
</div>
</div>
</div>
</div>
</article>
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant p-4 flex flex-col gap-3 hover:border-primary/40 transition-colors">
<div class="bg-surface rounded-lg aspect-[4/3] overflow-hidden flex items-center justify-center p-4">
<img class="w-full h-full object-contain" data-alt="Minimalist studio product photography of a Lenovo Yoga Slim 7i Pro laptop in misty silver on a pure light gray-white seamless backdrop. Soft, even high-key lighting creates a calm, airy light-mode tech aesthetic with subtle cool sky blue reflections and clean industrial design." src="https://lh3.googleusercontent.com/aida-public/AB6AXuDLcPVMlMc0iYxhaWVLOC1YnLgwFTkjLeb-voq4WP6ujVGgnQok_iTOnjfUv7QT7MTqwecHymRYTMuDGOoy94sZW268DELCPQvAjoM4ppyG-b8A503dy5TMF0AOueCYsjOIwoaiwwDLCPPlkmO7PKE-Fya1Za8hZoA9CAZxQBHTWYx8MfDzUFJJhiC-Astgqtm5plGJW_y5L31qPGJy_FMiAC2JKChOhZ5WXNYKN1AjKJic5ralzQbgzZMl_smUW4c"/>
</div>
<div class="space-y-2 flex-1 flex flex-col justify-between">
<h3 class="font-title-md text-title-md text-on-surface line-clamp-2">Lenovo Yoga Slim 7i 14IMH9 OLED</h3>
<div class="space-y-2.5">
<p class="font-mono font-semibold text-title-lg text-primary">23.490.000 ₫</p>
<div class="flex items-center justify-between pt-1">
<span class="bg-secondary-container/30 text-on-secondary-container font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
                    Còn hàng · HN-01
                  </span>
<div class="flex items-center gap-1.5 text-on-surface-variant">
<button class="p-1 hover:text-primary transition-colors" title="So sánh" type="button">
<span class="material-symbols-outlined text-[18px]">compare_arrows</span>
</button>
<button class="p-1 hover:text-primary transition-colors" title="Yêu thích" type="button">
<span class="material-symbols-outlined text-[18px]">favorite</span>
</button>
</div>
</div>
</div>
</div>
</article>
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant p-4 flex flex-col gap-3 hover:border-primary/40 transition-colors">
<div class="bg-surface rounded-lg aspect-[4/3] overflow-hidden flex items-center justify-center p-4">
<img class="w-full h-full object-contain" data-alt="Minimalist studio product photography of a Dell Inspiron 14 Plus laptop in ice blue aluminum finish on a clean off-white studio surface. Soft diffused lighting highlights the minimalist chassis in a bright light-mode e-commerce style with subtle mint teal and sky blue tones." src="https://lh3.googleusercontent.com/aida-public/AB6AXuADZ2aLslAkCefh1Ys8NH9VJ3jA-_VeBZsfIXGvKoEu7IESJnYs6QQm-gkDpEuqJ56d953p9Zd1XTH08LYFfigqVPqH4nXYd6lARxuKH22KgBTcSUSnf1pqamznYVGDHoPKsvLr6Vl2R-MDFNj4aWMuDYRDAsYTxHQ_pV0h1Vs_X71A1g_r_IlqjegGQ0WvKeEk0OI99DBZs3uGYezHXVXmXXerIJw6agH0dBn2BZ0GYiZkPvpUH0VgdGwh29g9w2U"/>
</div>
<div class="space-y-2 flex-1 flex flex-col justify-between">
<h3 class="font-title-md text-title-md text-on-surface line-clamp-2">Dell Inspiron 14 Plus 7440 Core Ultra 7</h3>
<div class="space-y-2.5">
<p class="font-mono font-semibold text-title-lg text-primary">22.790.000 ₫</p>
<div class="flex items-center justify-between pt-1">
<span class="bg-secondary-container/30 text-on-secondary-container font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
                    Còn hàng · HN-01
                  </span>
<div class="flex items-center gap-1.5 text-on-surface-variant">
<button class="p-1 hover:text-primary transition-colors" title="So sánh" type="button">
<span class="material-symbols-outlined text-[18px]">compare_arrows</span>
</button>
<button class="p-1 hover:text-primary transition-colors" title="Yêu thích" type="button">
<span class="material-symbols-outlined text-[18px]">favorite</span>
</button>
</div>
</div>
</div>
</div>
</article>
</div>
<div class="flex items-center justify-center gap-2 pt-4">
<button class="w-9 h-9 rounded-full bg-primary text-on-primary font-label-md text-label-md flex items-center justify-center" type="button">
            1
          </button>
<button class="w-9 h-9 rounded-full bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:border-primary hover:text-primary font-label-md text-label-md flex items-center justify-center transition-colors" type="button">
            2
          </button>
<button class="w-9 h-9 rounded-full bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:border-primary hover:text-primary font-label-md text-label-md flex items-center justify-center transition-colors" type="button">
            3
          </button>
</div>
</section>
</div>
</div>
<script>
    const stockToggle = document.getElementById('stockToggle');
    if (stockToggle) {
      stockToggle.addEventListener('click', () => {
        const isChecked = stockToggle.getAttribute('aria-checked') === 'true';
        stockToggle.setAttribute('aria-checked', String(!isChecked));
        stockToggle.classList.toggle('bg-secondary', !isChecked);
        stockToggle.classList.toggle('bg-outline-variant', isChecked);
        stockToggle.classList.toggle('justify-end', !isChecked);
        stockToggle.classList.toggle('justify-start', isChecked);
      });
    }
  </script>
</body>
</html>
