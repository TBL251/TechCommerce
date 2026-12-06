<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>404 - Không tìm thấy trang</title>
</head>
<body>
<div class="max-w-md mx-auto py-16 px-4 text-center">
    <div class="rounded-2xl bg-surface-container-lowest p-8 shadow-sm border border-surface-container-high">
        <span class="inline-flex px-3 py-1 rounded-full text-xs font-mono font-bold tc-branch-chip mb-3">404</span>
        <h1 class="text-xl font-headline font-bold text-on-surface mb-2">Không tìm thấy trang</h1>
        <p class="text-xs text-on-surface-variant mb-5">
            <c:out value="${not empty errorMessage ? errorMessage : 'Trang bạn tìm không tồn tại hoặc đã được di chuyển.'}"/>
        </p>
        <div class="flex items-center justify-center gap-2.5 flex-wrap">
            <a href="${pageContext.request.contextPath}/"
               class="inline-flex items-center justify-center gap-1.5 px-5 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold text-decoration-none transition-colors">
                <span>Về trang chủ</span>
            </a>
            <a href="${pageContext.request.contextPath}/products"
               class="inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface text-xs font-semibold text-decoration-none transition-colors">
                <span>Xem sản phẩm</span>
            </a>
        </div>
    </div>
</div>
</body>
</html>
