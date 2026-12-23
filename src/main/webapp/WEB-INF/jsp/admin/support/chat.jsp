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
<c:set var="firstThread" value="${not empty threads ? threads[0] : null}"/>
<c:set var="allStoreIdsCsv" value=""/>
<c:forEach var="stItem" items="${activeStores}" varStatus="stLoop">
    <c:set var="allStoreIdsCsv" value="${allStoreIdsCsv}${stLoop.first ? '' : ','}${stItem.id}"/>
</c:forEach>

<div id="tc-admin-chat-root"
     data-ctx="${ctx}"
     data-role="${currentUser.role}"
     data-store-id="${currentUser.storeId}"
     data-all-store-ids="${allStoreIdsCsv}"
     class="space-y-6">

    <!-- Top Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
                Chat hỗ trợ &amp; Hỏi đáp Q&amp;A
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Hội thoại trực tuyến theo chi nhánh và phản hồi câu hỏi công khai lên trang sản phẩm.
            </p>
        </div>
    </div>

    <!-- SECTION 1: LIVE BRANCH CHAT CARD -->
    <section class="rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden grid grid-cols-1 lg:grid-cols-12 shadow-sm" style="min-height: 460px;">

        <!-- Left Thread List (4 cols) -->
        <div class="lg:col-span-4 border-b lg:border-b-0 lg:border-r border-outline-variant/60 flex flex-col">
            <div class="h-14 px-5 border-b border-outline-variant/60 flex items-center justify-between shrink-0">
                <span class="text-xs font-headline font-bold text-on-surface">Hội thoại trực tuyến</span>
                <span class="text-xs text-on-surface-variant font-mono"><c:out value="${fn:length(threads)}"/> phiên</span>
            </div>

            <div id="tc-thread-list" class="divide-y divide-outline-variant/40 flex-1 overflow-y-auto max-h-[380px] lg:max-h-[420px]">
                <c:forEach var="th" items="${threads}" varStatus="thSt">
                    <button type="button"
                            data-thread-btn="<c:out value='${th.threadCode()}'/>"
                            data-thread-title="<c:out value='${th.customerName()}'/> · <c:out value='${th.storeCode()}'/> · <c:out value='${th.productRef()}'/>"
                            class="w-full text-left px-5 py-3.5 hover:bg-surface-container-low transition-colors block border-0 bg-transparent ${thSt.first ? 'tc-thread-active' : ''}">
                        <div class="flex items-center justify-between gap-2 mb-1">
                            <div class="flex items-center gap-2 min-w-0">
                                <span class="w-2 h-2 rounded-full bg-primary shrink-0"></span>
                                <span class="text-xs font-semibold text-on-surface truncate"><c:out value="${th.customerName()}"/></span>
                            </div>
                            <span class="font-mono text-[10px] font-bold px-2 py-0.5 rounded-full tc-branch-chip shrink-0">
                                <c:out value="${th.storeCode()}"/>
                            </span>
                        </div>
                        <p class="text-xs text-on-surface-variant truncate mb-0 tc-thread-preview">
                            <c:out value="${not empty th.productRef() ? th.productRef() : th.threadCode()}"/>
                        </p>
                    </button>
                </c:forEach>
                <c:if test="${empty threads}">
                    <div class="p-6 text-center text-xs text-on-surface-variant">
                        Chưa có phiên hội thoại nào tại chi nhánh này.
                    </div>
                </c:if>
            </div>
        </div>

        <!-- Right Active Chat Window (8 cols) -->
        <div class="lg:col-span-8 flex flex-col justify-between">
            <div class="h-14 px-6 border-b border-outline-variant/60 flex items-center justify-between gap-4 shrink-0">
                <div id="tc-active-thread-title" class="text-xs sm:text-sm font-semibold text-on-surface truncate">
                    <c:choose>
                        <c:when test="${not empty firstThread}">
                            <c:out value="${firstThread.customerName()}"/> · <c:out value="${firstThread.storeCode()}"/> · <c:out value="${firstThread.productRef()}"/>
                        </c:when>
                        <c:otherwise>Chờ hội thoại mới từ khách hàng</c:otherwise>
                    </c:choose>
                </div>
                <button type="button" id="open-chat-reply-modal-btn"
                        class="h-8 px-3.5 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0 transition-colors"
                        style="cursor:pointer;">
                    Trả lời khách
                </button>
            </div>

            <!-- Chat Bubbles Stream -->
            <div id="tc-chat-stream" class="flex-1 p-5 space-y-3 overflow-y-auto max-h-[380px]">
                <c:if test="${not empty messages}">
                    <c:set var="msgCount" value="${fn:length(messages)}"/>
                    <c:forEach var="idx" begin="1" end="${msgCount}">
                        <c:set var="msg" value="${messages[msgCount - idx]}"/>
                        <div data-msg-thread="<c:out value='${msg.threadCode}'/>"
                             data-msg-id="${msg.id}"
                             class="flex ${msg.senderRole == 'STAFF' ? 'justify-end' : 'justify-start'} ${not empty firstThread && msg.threadCode != firstThread.threadCode() ? 'hidden' : ''}">
                            <div class="max-w-[78%] px-4 py-2.5 text-xs space-y-1 ${msg.senderRole == 'STAFF' ? 'tc-chat-bubble-out' : 'tc-chat-bubble-in'}">
                                <div class="text-[10px] opacity-80 font-semibold">
                                    <c:out value="${msg.senderRole == 'STAFF' ? 'Nhân viên hỗ trợ' : msg.customerName}"/>
                                    · <c:out value="${msg.createdAtFormatted}"/>
                                </div>
                                <div><c:out value="${msg.message}"/></div>
                            </div>
                        </div>
                    </c:forEach>
                </c:if>
                <div id="tc-stream-empty" class="${not empty messages ? 'hidden' : ''} py-10 text-center text-xs text-on-surface-variant">
                    Chưa có tin nhắn hỗ trợ nào trong phạm vi chi nhánh này.
                </div>
            </div>
        </div>
    </section>

    <!-- SECTION 2: PRODUCT Q&A MODERATION CARD -->
    <section class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-6 shadow-sm space-y-4">
        <div class="flex items-center justify-between gap-2">
            <h2 class="text-sm sm:text-base font-headline font-bold text-on-surface mb-0">
                Câu hỏi Q&amp;A trên trang sản phẩm (<c:out value="${fn:length(questions)}"/>)
            </h2>
            <span class="font-mono text-[11px] text-on-surface-variant">Đồng bộ /products/{slug}</span>
        </div>

        <div class="divide-y divide-outline-variant/40 text-xs">
            <c:forEach var="qa" items="${questions}">
                <div class="py-4 first:pt-0 last:pb-0 space-y-2.5">
                    <div class="flex flex-wrap items-center justify-between gap-2">
                        <div class="flex items-center gap-2 flex-wrap min-w-0">
                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full tc-branch-chip text-[11px] font-semibold">
                                <c:out value="${qa.product.name}"/>
                            </span>
                            <span class="font-medium text-on-surface">
                                “<c:out value="${qa.question}"/>”
                            </span>
                        </div>
                        <div class="flex items-center gap-2 shrink-0">
                            <span class="text-[11px] text-on-surface-variant">
                                <c:out value="${qa.customerName}"/>
                            </span>
                            <span class="px-2 py-0.5 rounded-full ${qa.answered ? 'tc-mint-pill' : 'tc-branch-chip'} text-[10px] font-semibold">
                                ${qa.answered ? 'Đã trả lời' : 'Chờ trả lời'}
                            </span>
                            <c:if test="${!qa.answered}">
                                <button type="button"
                                        class="js-open-qa-answer-modal px-2.5 py-1 rounded-lg bg-secondary hover:opacity-95 text-white text-[11px] font-semibold border-0"
                                        style="cursor:pointer;"
                                        data-qa-id="${qa.id}"
                                        data-qa-product="<c:out value='${qa.product.name}'/>"
                                        data-qa-question="<c:out value='${qa.question}'/>">
                                    Trả lời
                                </button>
                            </c:if>
                            <c:if test="${currentUser.role == 'ADMIN'}">
                                <form action="${ctx}/admin/questions/${qa.id}/delete" method="post" class="m-0 inline"
                                      data-ux-confirm-title="Xóa câu hỏi Q&amp;A?"
                                      data-ux-confirm-body="Câu hỏi này sẽ bị gỡ khỏi trang chi tiết sản phẩm."
                                      data-ux-confirm-ok="Xóa">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <button type="submit" aria-label="Xóa câu hỏi #${qa.id}"
                                            class="px-2 py-1 rounded-lg bg-error-container text-error text-[11px] font-semibold border-0">
                                        Xóa
                                    </button>
                                </form>
                            </c:if>
                        </div>
                    </div>

                    <c:if test="${qa.answered}">
                        <div class="p-3 rounded-xl bg-surface-container-low flex items-start gap-2">
                            <span class="px-2 py-0.5 rounded-full tc-branch-chip text-[10px] font-semibold shrink-0">
                                Nhân viên TechCommerce
                            </span>
                            <span class="text-on-surface"><c:out value="${qa.answer}"/></span>
                        </div>
                    </c:if>
                </div>
            </c:forEach>
            <c:if test="${empty questions}">
                <div class="py-4 text-center text-on-surface-variant">Chưa có câu hỏi Q&amp;A nào.</div>
            </c:if>
        </div>
    </section>
</div>

<!-- Modal: Chat Reply -->
<div id="admin-chat-reply-modal" role="dialog" aria-modal="true" aria-labelledby="admin-chat-reply-title"
     class="tc-admin-modal-overlay">
    <div class="tc-admin-modal-dialog border border-outline-variant" style="max-width:520px;">
        <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
            <h2 id="admin-chat-reply-title" class="text-sm font-headline font-bold text-on-surface mb-0">Trả lời khách hàng</h2>
            <button type="button" data-close-modal="admin-chat-reply-modal" aria-label="Đóng"
                    class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                    style="cursor:pointer;">×</button>
        </div>
        <form id="tc-admin-reply-form" action="${ctx}/admin/chat/reply" method="post" class="p-5 space-y-3 text-xs m-0">
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>
            <div>
                <label for="tc-reply-thread-code" class="block font-semibold text-on-surface mb-1">Hội thoại</label>
                <select id="tc-reply-thread-code" name="threadCode" aria-label="Chọn hội thoại khách hàng"
                        class="w-full h-10 px-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface font-mono">
                    <c:forEach var="th" items="${threads}">
                        <option value="<c:out value='${th.threadCode()}'/>">
                            <c:out value="${th.threadCode()}"/> · <c:out value="${th.customerName()}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div>
                <label for="chat-reply-message" class="block font-semibold text-on-surface mb-1">Nội dung phản hồi</label>
                <textarea id="chat-reply-message" name="message" rows="3" required
                          aria-label="Nội dung phản hồi khách hàng"
                          placeholder="Nhập tin nhắn trả lời khách hàng..."
                          class="w-full p-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-primary"></textarea>
            </div>
            <div class="flex items-center justify-end gap-2 pt-1">
                <button type="button" data-close-modal="admin-chat-reply-modal"
                        class="h-10 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Hủy</button>
                <button type="submit"
                        class="h-10 px-5 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold border-0 shrink-0 transition-colors">
                    Gửi
                </button>
            </div>
        </form>
    </div>
</div>

<!-- Modal: Q&A Answer -->
<div id="admin-qa-answer-modal" role="dialog" aria-modal="true" aria-labelledby="admin-qa-answer-title"
     class="tc-admin-modal-overlay">
    <div class="tc-admin-modal-dialog border border-outline-variant" style="max-width:520px;">
        <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
            <h2 id="admin-qa-answer-title" class="text-sm font-headline font-bold text-on-surface mb-0">Trả lời câu hỏi Q&amp;A</h2>
            <button type="button" data-close-modal="admin-qa-answer-modal" aria-label="Đóng"
                    class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                    style="cursor:pointer;">×</button>
        </div>
        <form id="admin-qa-answer-form" action="${ctx}/admin/questions/0/answer" method="post" class="p-5 space-y-3 text-xs m-0">
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>
            <div class="p-3 rounded-xl bg-surface-container-low space-y-1">
                <div id="admin-qa-modal-product" class="font-semibold text-primary"></div>
                <div id="admin-qa-modal-question" class="text-on-surface"></div>
            </div>
            <div>
                <label for="admin-qa-modal-answer" class="block font-semibold text-on-surface mb-1">Câu trả lời công khai</label>
                <textarea id="admin-qa-modal-answer" name="answer" rows="3" required
                          placeholder="Nhập câu trả lời công khai trên trang sản phẩm..."
                          class="w-full p-3 rounded-xl border border-outline-variant bg-surface text-xs text-on-surface focus:outline-none focus:border-secondary"></textarea>
            </div>
            <div class="flex items-center justify-end gap-2 pt-1">
                <button type="button" data-close-modal="admin-qa-answer-modal"
                        class="h-10 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Hủy</button>
                <button type="submit"
                        class="h-10 px-5 rounded-xl bg-secondary hover:opacity-95 text-white text-xs font-semibold border-0 shrink-0">
                    Đăng trả lời
                </button>
            </div>
        </form>
    </div>
</div>

<script>
(function () {
    var ctx = '${ctx}';
    var chatModal = document.getElementById('admin-chat-reply-modal');
    var openChatBtn = document.getElementById('open-chat-reply-modal-btn');
    var chatForm = document.getElementById('tc-admin-reply-form');
    var chatInput = document.getElementById('chat-reply-message');

    var qaModal = document.getElementById('admin-qa-answer-modal');
    var qaForm = document.getElementById('admin-qa-answer-form');
    var qaProduct = document.getElementById('admin-qa-modal-product');
    var qaQuestion = document.getElementById('admin-qa-modal-question');
    var qaAnswer = document.getElementById('admin-qa-modal-answer');

    function closeModal(m) { if (m) m.classList.remove('is-open'); }
    function wireBackdrop(m, id) {
        if (!m) return;
        m.addEventListener('click', function (e) {
            if (e.target === m || e.target.closest('[data-close-modal="' + id + '"]')) closeModal(m);
        });
    }
    wireBackdrop(chatModal, 'admin-chat-reply-modal');
    wireBackdrop(qaModal, 'admin-qa-answer-modal');

    if (openChatBtn && chatModal) {
        openChatBtn.addEventListener('click', function () {
            chatModal.classList.add('is-open');
            if (chatInput) chatInput.focus();
        });
    }
    if (chatForm && chatModal) {
        chatForm.addEventListener('submit', function () {
            setTimeout(function () { closeModal(chatModal); }, 50);
        });
    }

    document.querySelectorAll('.js-open-qa-answer-modal').forEach(function (btn) {
        btn.addEventListener('click', function () {
            var id = btn.getAttribute('data-qa-id');
            if (qaForm) qaForm.action = ctx + '/admin/questions/' + id + '/answer';
            if (qaProduct) qaProduct.textContent = btn.getAttribute('data-qa-product') || '';
            if (qaQuestion) qaQuestion.textContent = btn.getAttribute('data-qa-question') || '';
            if (qaAnswer) qaAnswer.value = '';
            if (qaModal) qaModal.classList.add('is-open');
            if (qaAnswer) qaAnswer.focus();
        });
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeModal(chatModal);
            closeModal(qaModal);
        }
    });
})();
</script>
</body>
</html>
