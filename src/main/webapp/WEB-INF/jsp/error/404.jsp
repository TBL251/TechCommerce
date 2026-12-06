<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>404 - Không tìm thấy trang</title>
</head>
<body>
<div class="max-w-lg mx-auto py-12 px-4">
    <!-- Lucian UX/UI Prompt #089 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#089 -->
    <div class="ux u089" data-context-path="${pageContext.request.contextPath}">
        <div class="u089-url">
            <svg viewBox="0 0 14 14" aria-hidden="true"><circle cx="7" cy="7" r="5.6"/><path d="M1.6 7h10.8M7 1.4c1.8 1.6 1.8 9.6 0 11.2M7 1.4c-1.8 1.6-1.8 9.6 0 11.2"/></svg>
            <span>techcommerce.store<b>/404</b></span>
        </div>
        <div class="u089-num" role="img" aria-label="Lỗi 404">
            <span class="u089-d" aria-hidden="true"><span class="u089-col" style="--v:4"><span>0</span><span>1</span><span>2</span><span>3</span><span>4</span></span></span>
            <span class="u089-cp" aria-hidden="true"><svg viewBox="0 0 72 72"><circle class="u089-ring" cx="36" cy="36" r="30.5"/><path class="u089-tk" d="M36 14v3M36 55v3M14 36h3M55 36h3"/><g class="u089-wob"><g class="u089-nd"><path d="M36 15.5l5.5 20.5h-11z" fill="#EF4444"/><path d="M36 56.5l-5.5-20.5h11z" fill="var(--ux-ink-3)"/></g></g><circle class="u089-hub" cx="36" cy="36" r="3.4"/></svg></span>
            <span class="u089-d" aria-hidden="true"><span class="u089-col" style="--v:4"><span>0</span><span>1</span><span>2</span><span>3</span><span>4</span></span></span>
        </div>
        <h1 class="u089-t" aria-live="polite">Không tìm thấy trang</h1>
        <p class="u089-s"><c:out value="${not empty errorMessage ? errorMessage : 'Đường dẫn có thể sai chính tả hoặc trang đã di chuyển.'}"/></p>
        <div class="u089-lab"><span>Đường dẫn gợi ý</span></div>
        <ul class="u089-sug"></ul>
    </div>
</div>
</body>
</html>
