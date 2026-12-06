<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Chat Hỗ trợ &amp; Hỏi đáp Q&amp;A - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <div>
        <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Chat hỗ trợ chi nhánh &amp; Duyệt hỏi đáp Q&amp;A</h1>
        <p class="text-xs text-on-surface-variant mb-0">Trả lời trực tiếp khách hàng thuộc phạm vi chi nhánh và phản hồi câu hỏi công khai lên trang chi tiết sản phẩm.</p>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        <!-- Live Branch Chat Messages + Real DB-Scoped Reply Form (7 cols) -->
        <div class="xl:col-span-7 rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden shadow-sm">
            <div class="px-5 py-3.5 border-b border-outline-variant/60 flex items-center justify-between">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Luồng hội thoại chi nhánh (${fn:length(messages)})</h2>
                <span class="px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">Lưu trực tiếp DB</span>
            </div>

            <div class="divide-y divide-outline-variant/40 text-xs max-h-[420px] overflow-y-auto">
                <c:forEach var="msg" items="${messages}">
                    <div class="p-4 flex items-start justify-between gap-3 ${msg.senderRole == 'CUSTOMER' ? 'bg-primary-fixed/25' : ''}">
                        <div class="space-y-1 min-w-0">
                            <div class="flex items-center gap-2 flex-wrap">
                                <span class="font-mono text-[10px] font-bold px-2 py-0.5 rounded-full tc-branch-chip"><c:out value="${msg.threadCode}"/> · <c:out value="${msg.storeCode}"/></span>
                                <span class="font-semibold text-on-surface">
                                    <c:out value="${msg.senderRole == 'STAFF' ? 'Nhân viên hỗ trợ' : msg.customerName}"/>
                                </span>
                                <span class="text-[11px] text-primary font-medium"><c:out value="${msg.productRef}"/></span>
                            </div>
                            <p class="text-on-surface-variant mb-0"><c:out value="${msg.message}"/></p>
                        </div>
                        <span class="text-[11px] text-on-surface-variant shrink-0"><c:out value="${msg.createdAtFormatted}"/></span>
                    </div>
                </c:forEach>
                <c:if test="${empty messages}">
                    <div class="p-6 text-center text-on-surface-variant">Chưa có tin nhắn hỗ trợ nào trong phạm vi chi nhánh này.</div>
                </c:if>
            </div>

            <c:if test="${not empty threads}">
                <form action="${ctx}/admin/chat/reply" method="post" class="p-4 border-t border-outline-variant/60 bg-surface-container-low/50 space-y-2.5 m-0 text-xs">
                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                    <div>
                        <label for="chat-thread-select" class="block font-semibold text-on-surface mb-1">Chọn hội thoại khách hàng</label>
                        <select id="chat-thread-select" name="threadCode" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface-container-lowest text-on-surface font-mono">
                            <c:forEach var="th" items="${threads}">
                                <option value="<c:out value='${th.threadCode()}'/>">
                                    <c:out value="${th.threadCode()}"/> · <c:out value="${th.customerName()}"/> (<c:out value="${th.storeCode()}"/> · <c:out value="${th.productRef()}"/>)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="flex gap-2">
                        <label for="chat-reply-message" class="sr-only">Nội dung phản hồi khách hàng</label>
                        <input id="chat-reply-message" name="message" type="text" required aria-label="Nội dung phản hồi khách hàng" placeholder="Nhập nội dung phản hồi cho khách hàng..."
                               class="flex-1 h-9 px-3 rounded-xl border border-outline-variant bg-surface-container-lowest text-on-surface focus:outline-none focus:border-primary">
                        <button type="submit" class="h-9 px-4 rounded-xl bg-primary hover:bg-primary-container text-white font-semibold border-0 shrink-0">Gửi phản hồi</button>
                    </div>
                </form>
            </c:if>
        </div>

        <!-- Product Q&A Moderation + Real Answer Form (5 cols) -->
        <aside class="xl:col-span-5 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4 shadow-sm text-xs">
            <div class="flex items-center justify-between">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Hỏi đáp sản phẩm (${fn:length(questions)})</h2>
                <span class="font-mono text-[11px] text-on-surface-variant">Đồng bộ /products/{slug}</span>
            </div>

            <div class="space-y-3">
                <c:forEach var="qa" items="${questions}">
                    <div class="p-3.5 rounded-xl border border-outline-variant/60 space-y-2">
                        <div class="flex items-center justify-between gap-2">
                            <span class="font-semibold text-on-surface"><c:out value="${qa.customerName}"/></span>
                            <span class="px-2 py-0.5 rounded-full ${qa.answered ? 'tc-mint-pill' : 'bg-primary-fixed text-primary'} text-[10px] font-semibold">
                                ${qa.answered ? 'Đã trả lời' : 'Chờ duyệt'}
                            </span>
                        </div>
                        <div class="text-[11px] font-medium text-primary"><c:out value="${qa.product.name}"/></div>
                        <p class="text-on-surface-variant mb-0"><c:out value="${qa.question}"/></p>
                        <c:choose>
                            <c:when test="${qa.answered}">
                                <div class="p-2.5 rounded-lg bg-surface-container-low text-on-surface"><strong>Trả lời:</strong> <c:out value="${qa.answer}"/></div>
                            </c:when>
                            <c:otherwise>
                                <form action="${ctx}/admin/questions/${qa.id}/answer" method="post" class="flex gap-2 pt-1 m-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <label for="qa-ans-${qa.id}" class="sr-only">Câu trả lời cho câu hỏi #${qa.id}</label>
                                    <input id="qa-ans-${qa.id}" name="answer" type="text" required aria-label="Câu trả lời kỹ thuật cho câu hỏi #${qa.id}" placeholder="Nhập câu trả lời kỹ thuật..."
                                           class="flex-1 h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-on-surface">
                                    <button type="submit" class="h-8 px-3 rounded-lg bg-primary text-white text-[11px] font-semibold border-0 shrink-0">Đăng</button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:forEach>
            </div>
        </aside>
    </div>
</div>
</body>
</html>
