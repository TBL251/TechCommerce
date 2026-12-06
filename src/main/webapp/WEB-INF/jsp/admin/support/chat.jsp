<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Chat Hỗ trợ & Hỏi đáp - TechCommerce</title>
    <style>
    .material-symbols-outlined {
      font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20;
    }
  </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="w-full space-y-6">
<!-- Section 1: Live Branch Chat Card (split 4:8) -->
<section class="bg-surface-container-lowest rounded-2xl border border-outline-variant overflow-hidden grid grid-cols-12 min-h-[430px]">
<!-- Left Thread List (4 cols) -->
<div class="col-span-4 border-r border-outline-variant flex flex-col">
<div class="px-5 py-3.5 border-b border-outline-variant flex items-center justify-between">
<span class="font-label-lg text-label-lg text-on-surface">Hội thoại trực tuyến</span>
<span class="font-label-sm text-label-sm text-on-surface-variant">3 phiên</span>
</div>
<div class="divide-y divide-outline-variant/60 flex-1" id="thread-list">
<!-- Thread 1 (Active) -->
<button class="thread-item w-full text-left px-5 py-4 bg-primary-fixed/35 transition-colors flex flex-col gap-1" onclick="selectThread(0)" type="button">
<div class="flex items-center justify-between">
<div class="flex items-center gap-2">
<span class="w-2 h-2 rounded-full bg-primary inline-block unread-dot"></span>
<span class="font-title-md text-title-md text-on-surface">Nguyễn Văn An</span>
</div>
<span class="font-body-sm text-body-sm text-on-surface-variant">10:22</span>
</div>
<p class="font-body-sm text-body-sm text-on-surface-variant truncate">Cửa hàng Cầu Giấy còn sẵn bản 32GB không ạ?</p>
</button>
<!-- Thread 2 -->
<button class="thread-item w-full text-left px-5 py-4 hover:bg-surface-container-low transition-colors flex flex-col gap-1" onclick="selectThread(1)" type="button">
<div class="flex items-center justify-between">
<span class="font-title-md text-title-md text-on-surface">Hoàng Minh Tú</span>
<span class="font-body-sm text-body-sm text-on-surface-variant">09:45</span>
</div>
<p class="font-body-sm text-body-sm text-on-surface-variant truncate">Cảm ơn shop, mình qua nhận lúc 15h</p>
</button>
<!-- Thread 3 -->
<button class="thread-item w-full text-left px-5 py-4 hover:bg-surface-container-low transition-colors flex flex-col gap-1" onclick="selectThread(2)" type="button">
<div class="flex items-center justify-between">
<span class="font-title-md text-title-md text-on-surface">Lê Thanh Mai</span>
<span class="font-body-sm text-body-sm text-on-surface-variant">Hôm qua</span>
</div>
<p class="font-body-sm text-body-sm text-on-surface-variant truncate">Cho mình hỏi xuất hóa đơn VAT đơn #TC-014</p>
</button>
</div>
</div>
<!-- Right Chat Window (8 cols) -->
<div class="col-span-8 flex flex-col justify-between bg-surface-container-lowest">
<!-- Chat Header -->
<div class="px-6 py-3.5 border-b border-outline-variant flex items-center justify-between">
<div class="flex items-center gap-2">
<span class="font-title-md text-title-md text-on-surface" id="chat-header-title">Nguyễn Văn An · Đang xem: ASUS ROG Zephyrus G16</span>
</div>
<button class="font-label-md text-label-md text-on-surface-variant hover:text-error transition-colors" type="button">
                Đóng phiên
              </button>
</div>
<!-- Chat Messages -->
<div class="flex-1 p-6 space-y-4 overflow-y-auto" id="chat-messages">
<!-- Customer Bubble -->
<div class="flex justify-start">
<div class="max-w-md px-4 py-2.5 rounded-2xl rounded-tl-sm bg-surface-container-low text-on-surface font-body-md text-body-md">
                  Chào shop, cửa hàng Cầu Giấy còn sẵn bản 32GB không ạ?
                </div>
</div>
<!-- Staff Bubble -->
<div class="flex justify-end">
<div class="max-w-md px-4 py-2.5 rounded-2xl rounded-tr-sm bg-primary text-on-primary font-body-md text-body-md">
                  Dạ chào anh An, chi nhánh HN-01 Cầu Giấy hiện còn sẵn 2 máy bản 32GB màu Xám ạ.
                </div>
</div>
<!-- Customer Bubble -->
<div class="flex justify-start">
<div class="max-w-md px-4 py-2.5 rounded-2xl rounded-tl-sm bg-surface-container-low text-on-surface font-body-md text-body-md">
                  Tuyệt quá, giữ giúp mình 1 máy trưa nay mình ghé xem nhé!
                </div>
</div>
</div>
<!-- Reply Input -->
<form class="px-6 py-4 border-t border-outline-variant flex items-center gap-3" onsubmit="sendMessage(event)">
<input class="flex-1 rounded-xl border border-outline-variant bg-surface px-4 py-2.5 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:border-primary focus:ring-0 focus:outline-none" id="chat-input" placeholder="Nhập tin nhắn trả lời khách hàng..." type="text"/>
<button class="px-5 py-2.5 rounded-xl bg-primary text-on-primary font-label-lg text-label-lg hover:bg-primary-container transition-colors shrink-0" type="submit">
                Gửi
              </button>
</form>
</div>
</section>
<!-- Section 2: Pending Product Q&A Card -->
<section class="bg-surface-container-lowest rounded-2xl border border-outline-variant p-5">
<div class="flex items-center justify-between mb-4">
<h2 class="font-title-md text-title-md text-on-surface">
              Câu hỏi Q&amp;A trên trang sản phẩm chờ trả lời (2)
            </h2>
</div>
<div class="divide-y divide-outline-variant/70">
<!-- Q&A Row 1 -->
<div class="py-4 first:pt-1 last:pb-1 flex flex-col gap-3">
<div class="flex items-center justify-between gap-4">
<div class="flex items-center gap-2.5 flex-wrap">
<span class="px-2.5 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-md text-label-md">
                    MacBook Air M3 13"
                  </span>
<span class="font-body-md text-body-md text-on-surface">
                    "Máy có hỗ trợ xuất ra 2 màn hình rời khi gập nắp không shop?"
                  </span>
</div>
<span class="font-body-sm text-body-sm text-on-surface-variant shrink-0">Phạm Quốc Bảo · 15 phút trước</span>
</div>
<div class="flex items-center gap-3">
<input class="flex-1 rounded-xl border border-outline-variant bg-surface px-4 py-2 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:border-secondary focus:ring-0 focus:outline-none" placeholder="Nhập câu trả lời công khai trên trang sản phẩm..." type="text"/>
<button class="px-4 py-2 rounded-xl bg-secondary text-on-secondary font-label-lg text-label-lg hover:opacity-90 transition-opacity shrink-0" onclick="publishAnswer(this)" type="button">
                  Đăng trả lời
                </button>
</div>
</div>
<!-- Q&A Row 2 -->
<div class="py-4 first:pt-1 last:pb-1 flex flex-col gap-3">
<div class="flex items-center justify-between gap-4">
<div class="flex items-center gap-2.5 flex-wrap">
<span class="px-2.5 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-md text-label-md">
                    Bàn phím Keychron Q1 Pro
                  </span>
<span class="font-body-md text-body-md text-on-surface">
                    "Chi nhánh Cầu Giấy có sẵn bản switch Red để gõ thử không ạ?"
                  </span>
</div>
<span class="font-body-sm text-body-sm text-on-surface-variant shrink-0">Đỗ Hải Yến · 42 phút trước</span>
</div>
<div class="flex items-center gap-3">
<input class="flex-1 rounded-xl border border-outline-variant bg-surface px-4 py-2 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant focus:border-secondary focus:ring-0 focus:outline-none" placeholder="Nhập câu trả lời công khai trên trang sản phẩm..." type="text"/>
<button class="px-4 py-2 rounded-xl bg-secondary text-on-secondary font-label-lg text-label-lg hover:opacity-90 transition-opacity shrink-0" onclick="publishAnswer(this)" type="button">
                  Đăng trả lời
                </button>
</div>
</div>
</div>
</section>
</div>
<script>
    const threads = [
      {
        header: "Nguyễn Văn An · Đang xem: ASUS ROG Zephyrus G16",
        messages: [
          { sender: "customer", text: "Chào shop, cửa hàng Cầu Giấy còn sẵn bản 32GB không ạ?" },
          { sender: "staff", text: "Dạ chào anh An, chi nhánh HN-01 Cầu Giấy hiện còn sẵn 2 máy bản 32GB màu Xám ạ." },
          { sender: "customer", text: "Tuyệt quá, giữ giúp mình 1 máy trưa nay mình ghé xem nhé!" }
        ]
      },
      {
        header: "Hoàng Minh Tú · Đang xem: Đơn hàng #TC-089",
        messages: [
          { sender: "customer", text: "Shop ơi đơn #TC-089 của mình đã sẵn sàng tại quầy chưa?" },
          { sender: "staff", text: "Dạ đơn hàng của anh đã được đóng gói xong tại quầy HN-01 rồi ạ." },
          { sender: "customer", text: "Cảm ơn shop, mình qua nhận lúc 15h" }
        ]
      },
      {
        header: "Lê Thanh Mai · Đang xem: Hóa đơn VAT #TC-014",
        messages: [
          { sender: "customer", text: "Cho mình hỏi xuất hóa đơn VAT đơn #TC-014" },
          { sender: "staff", text: "Dạ chị gửi giúp em mã số thuế và email nhận hóa đơn điện tử nhé ạ." }
        ]
      }
    ];

    function selectThread(index) {
      const items = document.querySelectorAll(".thread-item");
      items.forEach((el, i) => {
        if (i === index) {
          el.classList.add("bg-primary-fixed/35");
          el.classList.remove("hover:bg-surface-container-low");
          const dot = el.querySelector(".unread-dot");
          if (dot) dot.remove();
        } else {
          el.classList.remove("bg-primary-fixed/35");
          el.classList.add("hover:bg-surface-container-low");
        }
      });

      const thread = threads[index];
      document.getElementById("chat-header-title").textContent = thread.header;
      const container = document.getElementById("chat-messages");
      container.innerHTML = thread.messages
        .map((m) =>
          m.sender === "customer"
            ? `<div class="flex justify-start"><div class="max-w-md px-4 py-2.5 rounded-2xl rounded-tl-sm bg-surface-container-low text-on-surface font-body-md text-body-md">\${m.text}</div></div>`
            : `<div class="flex justify-end"><div class="max-w-md px-4 py-2.5 rounded-2xl rounded-tr-sm bg-primary text-on-primary font-body-md text-body-md">\${m.text}</div></div>`
        )
        .join("");
    }

    function sendMessage(e) {
      e.preventDefault();
      const input = document.getElementById("chat-input");
      const text = input.value.trim();
      if (!text) return;

      const container = document.getElementById("chat-messages");
      const bubble = document.createElement("div");
      bubble.className = "flex justify-end";
      bubble.innerHTML = `<div class="max-w-md px-4 py-2.5 rounded-2xl rounded-tr-sm bg-primary text-on-primary font-body-md text-body-md"></div>`;
      bubble.querySelector("div").textContent = text;
      container.appendChild(bubble);
      container.scrollTop = container.scrollHeight;
      input.value = "";
    }

    function publishAnswer(btn) {
      const input = btn.previousElementSibling;
      if (!input.value.trim()) {
        input.focus();
        return;
      }
      btn.textContent = "Đã đăng ✓";
      btn.disabled = true;
      btn.classList.add("opacity-70");
      input.disabled = true;
    }
  </script>
</body>
</html>
