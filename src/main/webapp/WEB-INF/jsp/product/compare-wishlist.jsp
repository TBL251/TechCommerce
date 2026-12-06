<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>So sánh & Yêu thích - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 24;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-8 space-y-10">
<!-- Section 1: So sánh cấu hình (3 sản phẩm) -->
<section aria-labelledby="compare-heading">
<div class="flex items-center justify-between mb-4">
<h1 class="font-headline-md text-headline-md text-on-surface" id="compare-heading">
          So sánh cấu hình <span class="text-on-surface-variant font-body-lg text-body-lg font-normal">(3 sản phẩm)</span>
</h1>
</div>
<div class="bg-surface-container-lowest rounded-xl border border-outline-variant/60 overflow-hidden">
<div class="overflow-x-auto">
<table style="min-width:100%" class="w-full text-left border-collapse min-w-[760px]">
<!-- Comparison Header Row with 3 Laptops -->
<thead>
<tr class="border-b border-outline-variant/60 align-top">
<th class="w-44 p-5 bg-surface-container-lowest font-label-md text-label-md text-on-surface-variant uppercase tracking-wider">
                  Thông số kỹ thuật
                </th>
<!-- Laptop 1: MacBook Pro 14 M4 -->
<th class="p-5 border-l border-outline-variant/40 w-1/4 relative group">
<button aria-label="Xóa MacBook Pro 14 M4" class="absolute top-3 right-3 w-7 h-7 rounded-full flex items-center justify-center text-on-surface-variant/60 hover:text-error hover:bg-error-container/40 transition-colors" type="button">
<span class="material-symbols-outlined text-[18px]">close</span>
</button>
<div class="flex flex-col items-start gap-3">
<div class="w-full h-28 rounded-lg bg-surface-container-low flex items-center justify-center overflow-hidden p-2">
<img class="h-full w-auto object-contain" data-alt="A sleek silver Apple MacBook Pro 14-inch laptop resting at a slight three-quarter angle on a clean white studio surface. Soft, diffused high-key natural lighting creates gentle shadows, highlighting the aluminum unibody and crisp dark display. Minimalist modern tech e-commerce product photography with a calm, airy light-mode aesthetic." src="https://lh3.googleusercontent.com/aida-public/AB6AXuDvXZ63evJcQIZgwXAU06lOdzwxDbud1nRqWux-zag9KrwkAa0U_AOlGepBPb5QOjRyYIxdxysf_FeVrgGwqskoFn8smwXuTJ29XVc5OwMrHumwthCvynY_SMpMSrO5oxA4o3c3UI--4GvxQihi6jReLyirG8GQiq75vPXyrYVfkJaWnZQZifUx--lBpCnxw5PMf4Xqd7fqdMILEtAOJJwct7FLX25Ot45prjlRU84LGS9pZ9Oo4E46lv0MoG22Uow"/>
</div>
<div class="space-y-1">
<h2 class="font-title-md text-title-md text-on-surface leading-snug">MacBook Pro 14 M4</h2>
<p class="font-title-md text-title-md text-primary">42.990.000₫</p>
</div>
<span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-label-sm">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Còn hàng
                    </span>
<button class="w-full mt-1 py-2 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">
                      Thêm vào giỏ
                    </button>
</div>
</th>
<!-- Laptop 2: Dell XPS 13 9340 -->
<th class="p-5 border-l border-outline-variant/40 w-1/4 relative group">
<button aria-label="Xóa Dell XPS 13 9340" class="absolute top-3 right-3 w-7 h-7 rounded-full flex items-center justify-center text-on-surface-variant/60 hover:text-error hover:bg-error-container/40 transition-colors" type="button">
<span class="material-symbols-outlined text-[18px]">close</span>
</button>
<div class="flex flex-col items-start gap-3">
<div class="w-full h-28 rounded-lg bg-surface-container-low flex items-center justify-center overflow-hidden p-2">
<img class="h-full w-auto object-contain" data-alt="A minimalist Dell XPS 13 9340 ultrabook in platinum silver, photographed from a clean front-angle perspective on a pure white studio background. Bright, even studio lighting emphasizes the razor-thin bezel and machined aluminum chassis, matching a calm, airy light-mode e-commerce aesthetic." src="https://lh3.googleusercontent.com/aida-public/AB6AXuAR_XYwmjiLqbxDxsSLJGEkB751j8CewoS2KT8xTznYRjm5i2g8_rBaL_BCY087HK-srA3LTJOTl03u_k8ieq9n57w75xiN6glU0z1DXEyjxfl_i9FcquKNcaHCKaDnKS9H826v-SksdSuD4DYynJpbZWlOdrzx1PfXy_0SbIxacOknwIxUmLOYgRqegg___aeIdxtwGXcwsN1POX-iPdkGk73boJoJXg2N24xRYDg7afMI52Suq6xLY9ODDGEhB_I"/>
</div>
<div class="space-y-1">
<h2 class="font-title-md text-title-md text-on-surface leading-snug">Dell XPS 13 9340</h2>
<p class="font-title-md text-title-md text-primary">39.990.000₫</p>
</div>
<span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-label-sm">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Còn hàng
                    </span>
<button class="w-full mt-1 py-2 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">
                      Thêm vào giỏ
                    </button>
</div>
</th>
<!-- Laptop 3: ASUS Zenbook 14 OLED -->
<th class="p-5 border-l border-outline-variant/40 w-1/4 relative group">
<button aria-label="Xóa ASUS Zenbook 14 OLED" class="absolute top-3 right-3 w-7 h-7 rounded-full flex items-center justify-center text-on-surface-variant/60 hover:text-error hover:bg-error-container/40 transition-colors" type="button">
<span class="material-symbols-outlined text-[18px]">close</span>
</button>
<div class="flex flex-col items-start gap-3">
<div class="w-full h-28 rounded-lg bg-surface-container-low flex items-center justify-center overflow-hidden p-2">
<img class="h-full w-auto object-contain" data-alt="An ultra-thin ASUS Zenbook 14 OLED laptop in ponder blue-slate finish, displayed open at a crisp angle on a minimalist white studio surface. Soft, bright high-key lighting showcases the vibrant OLED screen and sleek geometric lid, fitting a clean modern tech storefront aesthetic." src="https://lh3.googleusercontent.com/aida-public/AB6AXuBIOJYaD53r6uoQhw6kgX08Wy01RDY20DqDqySuBFDE1PP4Qm-LvysKB2yPC1oq6OypAdAZ7jJ-4PrglaA1_tsquvpz7EjPYuEvP0rHUATKbDftI_UctTxtLSFBhMOYh2CKpa5KPeiI9mqmNWvaGILitHevTfzORf9Ercvj0j3jYa0VFllcLHngEZYPtLbArToJA_9v_85_O4jHQ93Jgg2iq9sfXbmAnbyAaElpESIxOi2TTVp4SS9f7fXIQnzuFsI"/>
</div>
<div class="space-y-1">
<h2 class="font-title-md text-title-md text-on-surface leading-snug">ASUS Zenbook 14 OLED</h2>
<p class="font-title-md text-title-md text-primary">27.990.000₫</p>
</div>
<span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-label-sm">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Còn hàng
                    </span>
<button class="w-full mt-1 py-2 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">
                      Thêm vào giỏ
                    </button>
</div>
</th>
</tr>
</thead>
<!-- 6-Row Spec Comparison Table -->
<tbody class="divide-y divide-outline-variant/40 font-body-md text-body-md">
<!-- Row 1: CPU -->
<tr class="bg-surface">
<td class="px-5 py-3.5 font-label-md text-label-md text-on-surface-variant">CPU</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 bg-secondary-container/20 text-on-secondary-container font-medium">
                  Apple M4 (10-core)
                </td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">
                  Intel Core Ultra 7 155H
                </td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">
                  Intel Core Ultra 5 125H
                </td>
</tr>
<!-- Row 2: RAM -->
<tr class="bg-surface-container-lowest">
<td class="px-5 py-3.5 font-label-md text-label-md text-on-surface-variant">RAM</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">16GB Unified</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">16GB LPDDR5x</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">16GB LPDDR5x</td>
</tr>
<!-- Row 3: Ổ cứng SSD -->
<tr class="bg-surface">
<td class="px-5 py-3.5 font-label-md text-label-md text-on-surface-variant">Ổ cứng SSD</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">512GB NVMe</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">512GB PCIe 4.0</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">512GB PCIe 4.0</td>
</tr>
<!-- Row 4: Màn hình -->
<tr class="bg-surface-container-lowest">
<td class="px-5 py-3.5 font-label-md text-label-md text-on-surface-variant">Màn hình</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 bg-secondary-container/20 text-on-secondary-container font-medium">
                  14.2" Liquid Retina XDR 120Hz
                </td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">
                  13.4" FHD+ 120Hz
                </td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">
                  14" 3K OLED 120Hz
                </td>
</tr>
<!-- Row 5: Trọng lượng -->
<tr class="bg-surface">
<td class="px-5 py-3.5 font-label-md text-label-md text-on-surface-variant">Trọng lượng</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">1.55 kg</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 bg-secondary-container/20 text-on-secondary-container font-medium">
                  1.19 kg
                </td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">1.20 kg</td>
</tr>
<!-- Row 6: Thời lượng pin -->
<tr class="bg-surface-container-lowest">
<td class="px-5 py-3.5 font-label-md text-label-md text-on-surface-variant">Thời lượng pin</td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 bg-secondary-container/20 text-on-secondary-container font-medium">
                  Lên đến 24 giờ
                </td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">
                  Lên đến 18 giờ
                </td>
<td class="px-5 py-3.5 border-l border-outline-variant/40 text-on-surface">
                  Lên đến 15 giờ
                </td>
</tr>
</tbody>
</table>
</div>
</div>
</section>
<!-- Section 2: Danh sách yêu thích (3) -->
<section aria-labelledby="wishlist-heading">
<div class="flex items-center justify-between mb-4">
<h2 class="font-headline-md text-headline-md text-on-surface" id="wishlist-heading">
          Danh sách yêu thích <span class="text-on-surface-variant font-body-lg text-body-lg font-normal">(3)</span>
</h2>
</div>
<div class="grid grid-cols-1 md:grid-cols-3 gap-4">
<!-- Card 1: Logitech MX Master 3S -->
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant/60 p-5 flex flex-col justify-between gap-4 hover:border-primary/40 transition-colors">
<div class="flex items-start gap-4">
<div class="w-20 h-20 rounded-lg bg-surface-container-low shrink-0 flex items-center justify-center p-2 overflow-hidden">
<img class="w-full h-full object-contain" data-alt="A graphite-gray Logitech MX Master 3S ergonomic wireless mouse photographed from a clean side-three-quarter angle on a pure white studio background. Soft, even high-key lighting highlights the sculpted thumb rest and precision scroll wheel in a minimalist light-mode e-commerce style." src="https://lh3.googleusercontent.com/aida-public/AB6AXuBBCrQBKltORLP-kbXZW3gIyUIGg8Hn86hXnKvOAmBGGMK0e2KtDS5oQ5s9I2Wt3iSiDCK-0rZkJIp5XsUqp6XpLuj1kdh8jqxbmZjuGeSBSZRqPQiBjMSCoYmsjZL28ucCQIkoTm2m2vRx5UgFBmDzi1NkL46XqTJ0DEOlYtmbr0_AJNuyZYHjzlWZlFJ7iLu7Hafe4C25fmwiF08NG8Cll8Lglki_lRj5ryxrsT-n5ekrW9Fi7CALoGsecVWJa70"/>
</div>
<div class="space-y-1.5 min-w-0">
<h3 class="font-title-md text-title-md text-on-surface truncate">Logitech MX Master 3S</h3>
<p class="font-title-md text-title-md text-primary">2.490.000₫</p>
<span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-label-sm">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                Còn hàng
              </span>
</div>
</div>
<div class="flex items-center justify-between gap-3 pt-2 border-t border-outline-variant/40">
<button class="flex-1 py-2 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">
              Chuyển sang giỏ
            </button>
<button class="px-2.5 py-2 text-on-surface-variant hover:text-error font-body-sm text-body-sm transition-colors" type="button">
              Bỏ lưu
            </button>
</div>
</article>
<!-- Card 2: Keychron K2 Pro -->
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant/60 p-5 flex flex-col justify-between gap-4 hover:border-primary/40 transition-colors">
<div class="flex items-start gap-4">
<div class="w-20 h-20 rounded-lg bg-surface-container-low shrink-0 flex items-center justify-center p-2 overflow-hidden">
<img class="w-full h-full object-contain" data-alt="A compact Keychron K2 Pro 75% wireless mechanical keyboard with matte dark gray and light gray keycaps and a subtle accent key, photographed from an elevated angle on a pure white studio surface. Crisp, soft high-key lighting creates a clean, modern tech e-commerce aesthetic." src="https://lh3.googleusercontent.com/aida-public/AB6AXuCbVHAeUwf57-g4-IocNJ-J135gC3VdVPKW8JN297r95wmnGTI7o9Wee5igfQKo8cGv1UyKChu5mxd2csuB3QQgzxnBnPcmJE5WTOVhPQAYDznEIlwqAoQEBnUI6SfVHClU4YVXnSJtoOATkWTvCX6THaqzjEsV8tvwS3WkHEBAr_jfVLXbCykwF9taCQwcSxDkKGUDCo0BdkmvSQsF3o5AP-cpUmdz301mIqpjS81oGYkWZu9XACNM8JKclaUYqeA"/>
</div>
<div class="space-y-1.5 min-w-0">
<h3 class="font-title-md text-title-md text-on-surface truncate">Keychron K2 Pro</h3>
<p class="font-title-md text-title-md text-primary">2.190.000₫</p>
<span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-label-sm">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                Còn hàng
              </span>
</div>
</div>
<div class="flex items-center justify-between gap-3 pt-2 border-t border-outline-variant/40">
<button class="flex-1 py-2 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">
              Chuyển sang giỏ
            </button>
<button class="px-2.5 py-2 text-on-surface-variant hover:text-error font-body-sm text-body-sm transition-colors" type="button">
              Bỏ lưu
            </button>
</div>
</article>
<!-- Card 3: AirPods Pro 2 -->
<article class="bg-surface-container-lowest rounded-xl border border-outline-variant/60 p-5 flex flex-col justify-between gap-4 hover:border-primary/40 transition-colors">
<div class="flex items-start gap-4">
<div class="w-20 h-20 rounded-lg bg-surface-container-low shrink-0 flex items-center justify-center p-2 overflow-hidden">
<img class="w-full h-full object-contain" data-alt="Apple AirPods Pro 2nd generation white wireless earbuds resting neatly beside their open glossy white MagSafe charging case on a pure white studio surface. Soft, diffused high-key lighting creates gentle reflections, matching a minimalist, airy light-mode e-commerce aesthetic." src="https://lh3.googleusercontent.com/aida-public/AB6AXuBmjHUm4BLNHm8S61GM4UXYWj3-HBZg-Kqc2GfL3xOgKHRPs8gGzZSnlcbiwDjn67GSRZmU4MPbnTwmUn7IC5af2hFDbdf61eep8XN1ydTQq9DMY5RkKK3cRT6Q4I8afIqB0-ine8kxemG2ds0POv8rFzGJqEEHJI97hzgUsVkZfX4gTXPTRD9biN8mzHHbdPyjWud5NBG-N3ew5u0WQ0P1KZUN2CAEL_kCUrqMNvGbelMJUSNAkow0os6BzAmXHrM"/>
</div>
<div class="space-y-1.5 min-w-0">
<h3 class="font-title-md text-title-md text-on-surface truncate">AirPods Pro 2</h3>
<p class="font-title-md text-title-md text-primary">5.990.000₫</p>
<span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-label-sm">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                Còn hàng
              </span>
</div>
</div>
<div class="flex items-center justify-between gap-3 pt-2 border-t border-outline-variant/40">
<button class="flex-1 py-2 px-3 rounded-lg bg-primary-container hover:bg-primary text-on-primary font-label-md text-label-md transition-colors" type="button">
              Chuyển sang giỏ
            </button>
<button class="px-2.5 py-2 text-on-surface-variant hover:text-error font-body-sm text-body-sm transition-colors" type="button">
              Bỏ lưu
            </button>
</div>
</article>
</div>
</section>
</div>

</body>
</html>
