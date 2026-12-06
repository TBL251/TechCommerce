<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Duyệt Yêu cầu Đổi trả - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
    }
    .icon-filled {
      font-variation-settings: 'FILL' 1, 'wght' 500, 'GRAD' 0, 'opsz' 20;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="w-full space-y-6">
<!-- Filter Tabs -->
<div aria-label="Lọc trạng thái đổi trả" class="flex items-center gap-2 mb-6" role="tablist">
<button class="filter-tab px-4 py-2 rounded-full bg-primary-fixed/60 text-primary font-label-lg text-label-lg transition-colors" data-filter="pending" type="button">
            Chờ duyệt (2)
          </button>
<button class="filter-tab px-4 py-2 rounded-full bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:bg-surface-container-low font-label-lg text-label-lg transition-colors" data-filter="approved" type="button">
            Đã duyệt
          </button>
<button class="filter-tab px-4 py-2 rounded-full bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:bg-surface-container-low font-label-lg text-label-lg transition-colors" data-filter="refunded" type="button">
            Đã hoàn tiền
          </button>
<button class="filter-tab px-4 py-2 rounded-full bg-surface-container-lowest border border-outline-variant text-on-surface-variant hover:bg-surface-container-low font-label-lg text-label-lg transition-colors" data-filter="rejected" type="button">
            Từ chối
          </button>
</div>
<!-- 2-Column Split (6:6 ratio, 24px gap) -->
<div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
<!-- Left Card: Return Requests Table -->
<section class="lg:col-span-6 bg-surface-container-lowest rounded-2xl border border-outline-variant overflow-hidden">
<div class="px-6 py-4 border-b border-outline-variant flex items-center justify-between">
<h2 class="font-title-md text-title-md text-on-surface">Danh sách yêu cầu</h2>
<span class="font-body-sm text-body-sm text-on-surface-variant">4 yêu cầu gần nhất</span>
</div>
<div class="divide-y divide-outline-variant" id="return-list">
<!-- Row 1 (Selected) -->
<button class="return-row w-full text-left px-6 py-4 bg-primary-fixed/40 transition-colors flex items-start justify-between gap-4" data-id="RET-042" type="button">
<div class="min-w-0">
<div class="flex items-center gap-2 mb-1">
<span class="font-label-lg text-label-lg text-primary">#RET-042</span>
<span class="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-sm text-label-sm">Chờ duyệt</span>
</div>
<p class="font-body-md text-body-md text-on-surface font-medium truncate">
                    Đơn #TC-20261201-009 · Logitech G Pro X Superlight 2
                  </p>
<p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
                    Phạm Thu Hà · Ngày thứ 4 / 7 ngày
                  </p>
</div>
<span class="font-label-lg text-label-lg text-on-surface shrink-0">3.490.000₫</span>
</button>
<!-- Row 2 -->
<button class="return-row w-full text-left px-6 py-4 hover:bg-surface-container-low transition-colors flex items-start justify-between gap-4" data-id="RET-041" type="button">
<div class="min-w-0">
<div class="flex items-center gap-2 mb-1">
<span class="font-label-lg text-label-lg text-on-surface">#RET-041</span>
<span class="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-sm text-label-sm">Chờ duyệt</span>
</div>
<p class="font-body-md text-body-md text-on-surface font-medium truncate">
                    Đơn #TC-20261130-114 · Keychron Q1 Pro QMK
                  </p>
<p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
                    Nguyễn Quang Huy · Ngày thứ 5 / 7 ngày
                  </p>
</div>
<span class="font-label-lg text-label-lg text-on-surface shrink-0">4.290.000₫</span>
</button>
<!-- Row 3 -->
<button class="return-row w-full text-left px-6 py-4 hover:bg-surface-container-low transition-colors flex items-start justify-between gap-4" data-id="RET-039" type="button">
<div class="min-w-0">
<div class="flex items-center gap-2 mb-1">
<span class="font-label-lg text-label-lg text-on-surface">#RET-039</span>
<span class="px-2 py-0.5 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-label-sm">Đã duyệt</span>
</div>
<p class="font-body-md text-body-md text-on-surface font-medium truncate">
                    Đơn #TC-20261128-052 · Sony WH-1000XM5
                  </p>
<p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
                    Lê Minh Tuấn · Ngày thứ 6 / 7 ngày
                  </p>
</div>
<span class="font-label-lg text-label-lg text-on-surface shrink-0">7.990.000₫</span>
</button>
<!-- Row 4 -->
<button class="return-row w-full text-left px-6 py-4 hover:bg-surface-container-low transition-colors flex items-start justify-between gap-4" data-id="RET-037" type="button">
<div class="min-w-0">
<div class="flex items-center gap-2 mb-1">
<span class="font-label-lg text-label-lg text-on-surface">#RET-037</span>
<span class="px-2 py-0.5 rounded-full bg-surface-container text-on-surface-variant font-label-sm text-label-sm">Đã hoàn tiền</span>
</div>
<p class="font-body-md text-body-md text-on-surface font-medium truncate">
                    Đơn #TC-20261126-018 · Dell UltraSharp U2723QE
                  </p>
<p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
                    Vũ Thảo Vy · Ngày thứ 2 / 7 ngày
                  </p>
</div>
<span class="font-label-lg text-label-lg text-on-surface shrink-0">13.890.000₫</span>
</button>
</div>
</section>
<!-- Right Card: Inspection & Restock Decision -->
<section class="lg:col-span-6 bg-surface-container-lowest rounded-2xl border border-outline-variant p-6 space-y-5">
<!-- Header -->
<div class="flex items-center justify-between gap-3 pb-4 border-b border-outline-variant">
<div class="flex items-center gap-2.5">
<h2 class="font-headline-sm text-headline-sm text-on-surface" id="detail-id">#RET-042</h2>
<span class="px-3 py-1 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-md text-label-md" id="detail-day-badge">
                  Ngày thứ 4 / 7 ngày
                </span>
</div>
<span class="font-label-md text-label-md text-primary" id="detail-status-pill">Đang chờ kiểm tra</span>
</div>
<!-- Customer & SKU Block -->
<div class="space-y-1.5">
<p class="font-body-md text-body-md text-on-surface font-medium" id="detail-customer">
                Phạm Thu Hà · 0987 654 321
              </p>
<p class="font-body-md text-body-md text-on-surface-variant" id="detail-sku">
                1× Logitech G Pro X Superlight 2 (LOGI-GPX2-BLK) · <span class="text-on-surface font-semibold">3.490.000₫</span>
</p>
</div>
<!-- Reason Box -->
<div class="p-4 rounded-xl bg-surface-container-low border border-outline-variant">
<p class="font-label-md text-label-md text-on-surface-variant mb-1">Lý do khách hàng gửi</p>
<p class="font-body-md text-body-md text-on-surface" id="detail-reason">
                Con lăn bị nhảy bước khi cuộn nhanh ngay khi mở hộp.
              </p>
</div>
<!-- Proof Photos (2 neat 84x84px thumbnails) -->
<div>
<p class="font-label-md text-label-md text-on-surface-variant mb-2.5">Ảnh minh chứng (2)</p>
<div class="flex items-center gap-3">
<img class="w-[84px] h-[84px] rounded-xl object-cover border border-outline-variant bg-surface-container-low" data-alt="Close-up studio product photograph of a sleek matte black wireless gaming mouse resting on a clean white desk surface, highlighting the scroll wheel and ergonomic side profile under soft, diffused daylight. Minimalist light-mode e-commerce aesthetic with crisp neutral tones and subtle natural shadows." src="https://lh3.googleusercontent.com/aida-public/AB6AXuCLpsNmcfNHuPVa6fk_LQtuZIbIQfBF0yCErqtXVLyuZaoi9Yny2pnzJDZe1a5_wBRbDF1XjiKfa4y0Uxs7Kz3YQqJF-oEXmFZzQxQuTn7hoAfEHAYI8x46wAhGY10tim_xb6_-yDL2UnVjZ1W6ILFlsO6lcZTUJQe2IEAoOrql6dOKmfnJ3t-5_iF6qaHuiWIph66M6U0D6LUri9nOZGmKQFUeUXYMHPtNuchVLU5iraltLceKnYiMODxm1tXPk0c"/>
<img class="w-[84px] h-[84px] rounded-xl object-cover border border-outline-variant bg-surface-container-low" data-alt="Overhead product photograph of an opened minimalist retail box containing a black wireless gaming mouse, USB receiver, and braided cable neatly arranged on a bright white surface. Clean high-key lighting, crisp e-commerce inspection style with soft sky-blue and neutral slate accents." src="https://lh3.googleusercontent.com/aida-public/AB6AXuDViV3Imn3fDLRjUT6w2SUlfDOtPGRHRtbShRBspcxSvovgOCSIO2UI7mxj8vIDvlWYD4AgWfplKhTyNYVw2_LfL9xxqAuD79DO7wFvEPlkN_46P0XbhAXhYR9RRkg2LQQ8P6_HFi5ZV8zoMOPwMQXUFDR_6Gzuw7VlF-2AoWaT9W1fWU9fRj-Y9XPCRJ921nu2P4EpoTMXf0e6I7yR-5B1jrGf46pNoZFzcYNDSRiU0stQLfdQDP5wLgrKE4mgFog"/>
</div>
</div>
<!-- Restock Checkbox & Staff Note -->
<div class="space-y-3 pt-1">
<label class="flex items-center gap-3 cursor-pointer select-none">
<input checked="" class="w-4 h-4 rounded border-outline-variant text-secondary focus:ring-secondary" id="restock-checkbox" type="checkbox"/>
<span class="font-body-md text-body-md text-on-surface">
                  Cộng lại +1 sản phẩm vào tồn kho chi nhánh HN-01
                </span>
</label>
<div>
<input class="w-full px-3.5 py-2.5 rounded-lg bg-surface-container-lowest border border-outline-variant font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary" id="staff-note" placeholder="Ghi chú kiểm tra của nhân viên (tuỳ chọn)..." type="text"/>
</div>
</div>
<!-- Actions -->
<div class="pt-2 flex items-center gap-3">
<button class="flex-1 px-5 py-2.5 rounded-lg bg-secondary hover:bg-on-secondary-container text-on-secondary font-label-lg text-label-lg transition-colors" id="btn-approve" type="button">
                Duyệt đổi trả &amp; Hoàn tiền
              </button>
<button class="px-5 py-2.5 rounded-lg bg-surface-container-lowest border border-outline-variant hover:bg-surface-container-low text-on-surface-variant font-label-lg text-label-lg transition-colors" id="btn-reject" type="button">
                Từ chối
              </button>
</div>
</section>
</div>
</div>
<script>
    const returnData = {
      "RET-042": {
        id: "#RET-042",
        day: "Ngày thứ 4 / 7 ngày",
        status: "Đang chờ kiểm tra",
        customer: "Phạm Thu Hà · 0987 654 321",
        sku: "1× Logitech G Pro X Superlight 2 (LOGI-GPX2-BLK) · 3.490.000₫",
        reason: "Con lăn bị nhảy bước khi cuộn nhanh ngay khi mở hộp."
      },
      "RET-041": {
        id: "#RET-041",
        day: "Ngày thứ 5 / 7 ngày",
        status: "Đang chờ kiểm tra",
        customer: "Nguyễn Quang Huy · 0912 345 678",
        sku: "1× Keychron Q1 Pro QMK (KEY-Q1P-GRY) · 4.290.000₫",
        reason: "Phím Space hơi cấn nhẹ ở cạnh trái khi gõ nhanh."
      },
      "RET-039": {
        id: "#RET-039",
        day: "Ngày thứ 6 / 7 ngày",
        status: "Đã duyệt đổi trả",
        customer: "Lê Minh Tuấn · 0904 888 222",
        sku: "1× Sony WH-1000XM5 (SONY-XM5-SLV) · 7.990.000₫",
        reason: "Khách đổi sang màu đen nguyên seal tại quầy HN-01."
      },
      "RET-037": {
        id: "#RET-037",
        day: "Ngày thứ 2 / 7 ngày",
        status: "Đã hoàn tiền",
        customer: "Vũ Thảo Vy · 0978 111 999",
        sku: "1× Dell UltraSharp U2723QE (DELL-U2723QE) · 13.890.000₫",
        reason: "Phát hiện 1 điểm ảnh sáng ở góc trên bên phải."
      }
    };

    const rows = document.querySelectorAll(".return-row");
    const filterTabs = document.querySelectorAll(".filter-tab");
    const toast = document.getElementById("toast");

    function showToast(message) {
      toast.textContent = message;
      toast.classList.remove("hidden");
      setTimeout(() => toast.classList.add("hidden"), 2600);
    }

    rows.forEach((row) => {
      row.addEventListener("click", () => {
        rows.forEach((r) => {
          r.classList.remove("bg-primary-fixed/40");
          r.classList.add("hover:bg-surface-container-low");
        });
        row.classList.add("bg-primary-fixed/40");
        row.classList.remove("hover:bg-surface-container-low");

        const item = returnData[row.dataset.id];
        if (item) {
          document.getElementById("detail-id").textContent = item.id;
          document.getElementById("detail-day-badge").textContent = item.day;
          document.getElementById("detail-status-pill").textContent = item.status;
          document.getElementById("detail-customer").textContent = item.customer;
          document.getElementById("detail-sku").textContent = item.sku;
          document.getElementById("detail-reason").textContent = item.reason;
        }
      });
    });

    filterTabs.forEach((tab) => {
      tab.addEventListener("click", () => {
        filterTabs.forEach((t) => {
          t.classList.remove("bg-primary-fixed/60", "text-primary");
          t.classList.add("bg-surface-container-lowest", "border", "border-outline-variant", "text-on-surface-variant");
        });
        tab.classList.add("bg-primary-fixed/60", "text-primary");
        tab.classList.remove("bg-surface-container-lowest", "border", "border-outline-variant", "text-on-surface-variant");
      });
    });

    document.getElementById("btn-approve").addEventListener("click", () => {
      const id = document.getElementById("detail-id").textContent;
      const restock = document.getElementById("restock-checkbox").checked;
      showToast(restock ? `Đã duyệt \${id} và cộng +1 vào tồn kho HN-01.` : `Đã duyệt đổi trả & hoàn tiền cho \${id}.`);
    });

    document.getElementById("btn-reject").addEventListener("click", () => {
      const id = document.getElementById("detail-id").textContent;
      showToast(`Đã ghi nhận từ chối yêu cầu \${id}.`);
    });
  </script>
</body>
</html>
