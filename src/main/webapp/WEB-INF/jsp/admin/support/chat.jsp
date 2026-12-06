<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Chat &amp; Hỏi đáp Chi nhánh - TechCommerce Admin</title>
</head>
<body>
<div class="space-y-6">
    <div>
        <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Hỗ trợ Chat trực tiếp &amp; Hỏi đáp sản phẩm</h1>
        <p class="text-xs text-on-surface-variant mb-0">Trả lời nhanh tư vấn giữ máy theo chi nhánh và duyệt câu hỏi công khai trên trang sản phẩm.</p>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        <!-- Live Branch Chat (7 Cols) -->
        <div class="xl:col-span-7 rounded-2xl bg-surface-container-lowest border border-surface-container-high overflow-hidden shadow-sm">
            <div class="px-5 py-3.5 border-b border-surface-container flex items-center justify-between">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Hội thoại đang hoạt động</h2>
                <span class="px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">2 chờ phản hồi</span>
            </div>

            <div class="divide-y divide-surface-container text-xs">
                <c:forEach var="th" items="${threads}">
                    <div class="p-4 flex items-start justify-between gap-3 ${th.unread() ? 'bg-primary-fixed/30' : ''}">
                        <div class="space-y-1 min-w-0">
                            <div class="flex items-center gap-2 flex-wrap">
                                <span class="font-semibold text-on-surface"><c:out value="${th.customerName()}"/></span>
                                <span class="px-2 py-0.5 rounded-full tc-branch-chip font-mono text-[10px] font-bold"><c:out value="${th.branchCode()}"/></span>
                                <span class="text-[11px] text-primary font-medium"><c:out value="${th.productRef()}"/></span>
                            </div>
                            <p class="text-on-surface-variant mb-0"><c:out value="${th.lastMessage()}"/></p>
                        </div>
                        <span class="text-[11px] text-on-surface-variant shrink-0"><c:out value="${th.timeAgo()}"/></span>
                    </div>
                </c:forEach>
            </div>

            <div class="p-4 border-t border-surface-container bg-surface-container-low/50 flex gap-2">
                <input type="text" placeholder="Nhập phản hồi nhanh cho khách Phạm Gia Huy (HN-01)..."
                       class="flex-1 h-9 px-3 rounded-xl border border-surface-container-high bg-surface-container-lowest text-xs text-on-surface focus:outline-none focus:border-primary">
                <button type="button" onclick="this.textContent='Đã gửi'; this.disabled=true;"
                        class="h-9 px-4 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold border-0">
                    Gửi
                </button>
            </div>
        </div>

        <!-- Product Q&A Moderation (5 Cols) -->
        <aside class="xl:col-span-5 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4 shadow-sm text-xs">
            <div class="flex items-center justify-between">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Hỏi đáp chờ duyệt</h2>
                <span class="font-mono text-[11px] text-on-surface-variant">Q&amp;A Storefront</span>
            </div>

            <div class="space-y-3">
                <c:forEach var="qa" items="${questions}">
                    <div class="p-3.5 rounded-xl border border-surface-container space-y-2">
                        <div class="flex items-center justify-between gap-2">
                            <span class="font-semibold text-on-surface"><c:out value="${qa.customerName()}"/></span>
                            <span class="px-2 py-0.5 rounded-full ${qa.answered() ? 'tc-mint-pill' : 'bg-primary-fixed text-primary'} text-[10px] font-semibold">
                                ${qa.answered() ? 'Đã trả lời' : 'Chờ duyệt'}
                            </span>
                        </div>
                        <div class="text-[11px] font-medium text-primary"><c:out value="${qa.productName()}"/></div>
                        <p class="text-on-surface-variant mb-0"><c:out value="${qa.question()}"/></p>
                        <c:if test="${!qa.answered()}">
                            <button type="button" onclick="this.textContent='Đã đăng phản hồi'; this.disabled=true;"
                                    class="px-3 py-1 rounded-lg bg-primary-container text-white text-[11px] font-semibold border-0">
                                Phản hồi &amp; hiển thị
                            </button>
                        </c:if>
                    </div>
                </c:forEach>
            </div>
        </aside>
    </div>
</div>
</body>
</html>
