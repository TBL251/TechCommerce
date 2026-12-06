<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Giỏ hàng - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-8">
<div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
<!-- Left Column (8 cols) -->
<div class="lg:col-span-8 flex flex-col gap-6">
<!-- Card 1: Shopping Cart -->
<section class="bg-surface-container-lowest rounded-xl border border-outline-variant overflow-hidden">
<div class="px-6 py-4 border-b border-outline-variant flex items-center justify-between">
<h1 class="font-title-lg text-title-lg text-on-surface">
              Giỏ hàng của bạn <span class="text-on-surface-variant font-body-md text-body-md font-normal">(<span id="cart-item-count">2</span> sản phẩm · Chi nhánh HN-01)</span>
</h1>
</div>
<div class="divide-y divide-outline-variant" id="cart-items-container">
<!-- Item 1 -->
<div class="cart-item p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4" data-price="27990000" data-qty="1">
<div class="flex items-start gap-4">
<div class="w-20 h-20 rounded-lg bg-surface-container-low border border-outline-variant overflow-hidden shrink-0">
<img class="w-full h-full object-cover" data-alt="A sleek, minimalist silver MacBook Air 13-inch laptop photographed from a clean three-quarter angle on a pure white studio surface. Soft, diffused high-key lighting highlights the anodized aluminum chassis and crisp dark screen. The aesthetic is ultra-modern, airy, and clinical with subtle cool slate shadows and zero clutter, matching a light-mode e-commerce UI." src="https://lh3.googleusercontent.com/aida-public/AB6AXuBnBAgGtjNRYO3Z4Lx3zUsK_nzMMuW2UjYRLwUHNXXEZj4xfSyf8ivIYjvqKD-HrITLwZmDY05it-_WNqpnJV5LW61Qci76eoxw2o8LBc97ZvZZj8tLR3HHSimVzrigtQpcJgGSgdqBnhdpH3bKiQNs1uqtEdjJ-fyy6hgEivUpVqDfKq8BmGWJM7TGG716q-rJqExtyjhmgfAorC2wqTZCwHVxDFFaTYXv4N6tKpssPPKMC5PBG5dIUKBXMXjNINI"/>
</div>
<div class="flex flex-col gap-1">
<h2 class="font-title-md text-title-md text-on-surface">MacBook Air 13" M3 16GB/256GB</h2>
<p class="font-body-sm text-body-sm text-on-surface-variant">SKU: MBA13-M3-16</p>
<div class="mt-1">
<span class="inline-flex items-center gap-1 bg-secondary-fixed text-on-secondary-fixed-variant font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Còn hàng tại HN-01
                    </span>
</div>
</div>
</div>
<div class="flex sm:flex-col items-center sm:items-end justify-between gap-3">
<span class="item-total font-title-md text-title-md text-primary tabular-nums">27.990.000₫</span>
<div class="flex items-center gap-4">
<!-- Quantity Stepper -->
<div class="inline-flex items-center border border-outline-variant rounded-lg bg-surface-container-lowest">
<button class="w-8 h-8 flex items-center justify-center text-on-surface-variant hover:text-on-surface hover:bg-surface-container-low rounded-l-lg transition-colors" onclick="updateQty(this, -1)" type="button">
<span class="material-symbols-outlined text-[16px]">remove</span>
</button>
<span class="qty-value w-8 text-center font-label-lg text-label-lg text-on-surface tabular-nums">1</span>
<button class="w-8 h-8 flex items-center justify-center text-on-surface-variant hover:text-on-surface hover:bg-surface-container-low rounded-r-lg transition-colors" onclick="updateQty(this, 1)" type="button">
<span class="material-symbols-outlined text-[16px]">add</span>
</button>
</div>
</div>
<div class="flex items-center gap-2 font-body-sm text-body-sm text-on-surface-variant">
<button class="hover:text-primary transition-colors" type="button">Lưu mua sau</button>
<span>·</span>
<button class="hover:text-error transition-colors" onclick="removeItem(this)" type="button">Xóa</button>
</div>
</div>
</div>
<!-- Item 2 -->
<div class="cart-item p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4" data-price="2490000" data-qty="1">
<div class="flex items-start gap-4">
<div class="w-20 h-20 rounded-lg bg-surface-container-low border border-outline-variant overflow-hidden shrink-0">
<img class="w-full h-full object-cover" data-alt="An ergonomic wireless Logitech MX Master 3S mouse in graphite gray, photographed in crisp studio lighting on a clean pure white background. The matte texture, precision thumb wheel, and sculpted contours are sharply rendered. The composition is minimalist, airy, and high-key, designed to blend seamlessly into a modern light-mode tech storefront." src="https://lh3.googleusercontent.com/aida-public/AB6AXuBkmGMLlCX6rejOYn0u728j5tfQYW4s4AT58-yK_-u_hrD0SK2FIdg5Gkvfge7r3e0awlod__DZ4Fkfw0zvO_lP5N1hjFguWLHMUsnW2E_1bqsllTHVfq9IDiXE10EE6PWsV0OdOUcuwWYDJcmidZYYmlkG5PWgh45YLW7HwvpXaA1gxBH0zeu-N5UvNQ_E9uoj3V9easpiEhY0ME6wBLkJDX0absKIxD3td-J9nRgnG9ddLWNGc1uAOWaVGPESF0k"/>
</div>
<div class="flex flex-col gap-1">
<h2 class="font-title-md text-title-md text-on-surface">Chuột Logitech MX Master 3S</h2>
<p class="font-body-sm text-body-sm text-on-surface-variant">SKU: LOGI-MX3S</p>
<div class="mt-1">
<span class="inline-flex items-center gap-1 bg-secondary-fixed text-on-secondary-fixed-variant font-label-sm text-label-sm px-2.5 py-0.5 rounded-full">
<span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                      Còn hàng tại HN-01
                    </span>
</div>
</div>
</div>
<div class="flex sm:flex-col items-center sm:items-end justify-between gap-3">
<span class="item-total font-title-md text-title-md text-primary tabular-nums">2.490.000₫</span>
<div class="flex items-center gap-4">
<!-- Quantity Stepper -->
<div class="inline-flex items-center border border-outline-variant rounded-lg bg-surface-container-lowest">
<button class="w-8 h-8 flex items-center justify-center text-on-surface-variant hover:text-on-surface hover:bg-surface-container-low rounded-l-lg transition-colors" onclick="updateQty(this, -1)" type="button">
<span class="material-symbols-outlined text-[16px]">remove</span>
</button>
<span class="qty-value w-8 text-center font-label-lg text-label-lg text-on-surface tabular-nums">1</span>
<button class="w-8 h-8 flex items-center justify-center text-on-surface-variant hover:text-on-surface hover:bg-surface-container-low rounded-r-lg transition-colors" onclick="updateQty(this, 1)" type="button">
<span class="material-symbols-outlined text-[16px]">add</span>
</button>
</div>
</div>
<div class="flex items-center gap-2 font-body-sm text-body-sm text-on-surface-variant">
<button class="hover:text-primary transition-colors" type="button">Lưu mua sau</button>
<span>·</span>
<button class="hover:text-error transition-colors" onclick="removeItem(this)" type="button">Xóa</button>
</div>
</div>
</div>
</div>
</section>
<!-- Card 2: Save for Later -->
<section class="bg-surface-container-lowest rounded-xl border border-outline-variant overflow-hidden">
<div class="px-6 py-4 border-b border-outline-variant">
<h2 class="font-title-md text-title-md text-on-surface">Đã lưu mua sau <span class="text-on-surface-variant font-body-md text-body-md font-normal">(1)</span></h2>
</div>
<div class="p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
<div class="flex items-center gap-4">
<div class="w-14 h-14 rounded-lg bg-surface-container-low border border-outline-variant overflow-hidden shrink-0">
<img class="w-full h-full object-cover" data-alt="A compact Keychron K2 Pro QMK wireless mechanical keyboard with dark gray and subtle accent keycaps, photographed from above on a clean white studio surface. Soft, even lighting emphasizes the crisp minimalist aluminum frame and tactile keycap legends, creating an airy, high-clarity tech product photograph." src="https://lh3.googleusercontent.com/aida-public/AB6AXuAABx2oIjZVRLwnp1elDaAG4owQRejWGmsxZH5XMZ9Uq_GsK0okKdM8mnRMAzZqlvW1B0Z74iOpkAz1PBzGvG7Kb-vmHJmfAOGGHaM7EXZY9naDo2g8dPH7ADxAETQsQZjm_Zzpy7Kol2iTCPHKjLkAWx7WHLV2LSI0DBO2nxIaLuVf7ou_-2O4IO51Q4eePFiskQuHWnjGhPSKXQHxWcPTndEjVJM7B3pqWXAlk2IJn9oyagL9J0MLvj0urKwJxBQ"/>
</div>
<div>
<h3 class="font-title-md text-title-md text-on-surface">Keychron K2 Pro QMK</h3>
<p class="font-body-md text-body-md text-primary font-semibold tabular-nums">2.390.000₫</p>
</div>
</div>
<button class="inline-flex items-center justify-center gap-1.5 bg-secondary-fixed text-on-secondary-fixed-variant hover:bg-secondary-container font-label-lg text-label-lg px-4 py-2 rounded-lg transition-colors duration-150 shrink-0" type="button">
<span class="material-symbols-outlined text-[18px]">add_shopping_cart</span>
              Chuyển lại giỏ hàng
            </button>
</div>
</section>
</div>
<!-- Right Column (4 cols): Order Summary -->
<aside class="lg:col-span-4 bg-surface-container-lowest rounded-xl border border-outline-variant p-6 flex flex-col gap-5 sticky top-[92px]">
<h2 class="font-title-lg text-title-lg text-on-surface">Tóm tắt đơn hàng</h2>
<!-- Voucher Input -->
<div class="flex flex-col gap-2.5">
<div class="flex items-center gap-2">
<input class="flex-1 bg-surface-container-lowest border border-outline-variant focus:border-primary rounded-lg px-3 py-2 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:outline-none transition-colors" placeholder="Nhập mã giảm giá..." type="text"/>
<button class="border border-primary text-primary hover:bg-primary-fixed font-label-lg text-label-lg px-4 py-2 rounded-lg transition-colors shrink-0" type="button">
              Áp dụng
            </button>
</div>
<!-- Applied Voucher Tag -->
<div class="flex items-center">
<span class="inline-flex items-center gap-1.5 bg-secondary-fixed text-on-secondary-fixed-variant font-label-md text-label-md px-2.5 py-1 rounded-full">
<span class="material-symbols-outlined text-[14px]">sell</span>
              TECH500K -500.000₫
            </span>
</div>
</div>
<div class="border-t border-outline-variant pt-4 flex flex-col gap-3">
<div class="flex items-center justify-between font-body-md text-body-md">
<span class="text-on-surface-variant">Tạm tính</span>
<span class="text-on-surface font-medium tabular-nums" id="summary-subtotal">30.480.000₫</span>
</div>
<div class="flex items-center justify-between font-body-md text-body-md">
<span class="text-on-surface-variant">Giảm giá</span>
<span class="text-secondary font-medium tabular-nums">-500.000₫</span>
</div>
<div class="border-t border-outline-variant pt-3 flex items-center justify-between">
<span class="font-title-md text-title-md text-on-surface">Tổng cộng</span>
<span class="font-headline-sm text-headline-sm text-primary font-bold tabular-nums" id="summary-total">29.980.000₫</span>
</div>
</div>
<button class="w-full bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg py-3 px-4 rounded-xl transition-colors duration-150 flex items-center justify-center gap-2" type="button">
          Tiến hành đặt hàng →
        </button>
</aside>
</div>
</div>
<script>
    const DISCOUNT = 500000;

    function formatVND(amount) {
      return amount.toLocaleString('vi-VN') + '₫';
    }

    function recalculateCart() {
      const items = document.querySelectorAll('.cart-item');
      let subtotal = 0;
      let totalQty = 0;

      items.forEach(item => {
        const price = parseInt(item.dataset.price, 10);
        const qty = parseInt(item.dataset.qty, 10);
        subtotal += price * qty;
        totalQty += qty;
        item.querySelector('.item-total').textContent = formatVND(price * qty);
      });

      const total = Math.max(0, subtotal - (subtotal > 0 ? DISCOUNT : 0));
      document.getElementById('summary-subtotal').textContent = formatVND(subtotal);
      document.getElementById('summary-total').textContent = formatVND(total);
      document.getElementById('header-cart-badge').textContent = totalQty;
      document.getElementById('cart-item-count').textContent = totalQty;
    }

    function updateQty(btn, delta) {
      const item = btn.closest('.cart-item');
      let qty = parseInt(item.dataset.qty, 10) + delta;
      if (qty < 1) qty = 1;
      item.dataset.qty = qty;
      item.querySelector('.qty-value').textContent = qty;
      recalculateCart();
    }

    function removeItem(btn) {
      const item = btn.closest('.cart-item');
      item.remove();
      recalculateCart();
    }
  </script>
</body>
</html>
