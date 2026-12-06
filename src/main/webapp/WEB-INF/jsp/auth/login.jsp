<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đăng nhập tài khoản - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="relative space-y-5">
    <div>
        <h1 class="text-xl sm:text-2xl font-headline font-bold tracking-tight text-on-surface mb-1">Đăng nhập TechCommerce</h1>
        <p class="text-xs text-on-surface-variant mb-0">Theo dõi đơn hàng, tồn kho chi nhánh và đặt giữ máy sau 15 phút</p>
    </div>

    <!-- Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072 -->
    <c:if test="${not empty error || not empty message}">
        <div class="ux u072">
            <ul class="u072-list">
                <c:if test="${not empty error}">
                    <li class="u072-it">
                        <div>
                            <div class="u072-a" role="alert" style="--c:var(--ux-danger)">
                                <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 4.5v4M8 11.2h.01"/></svg></span>
                                <div class="u072-tx"><b>Đăng nhập thất bại</b><p><c:out value="${error}"/></p></div>
                                <button class="u072-x" type="button" aria-label="Đóng thông báo lỗi"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button>
                            </div>
                        </div>
                    </li>
                </c:if>
                <c:if test="${not empty message}">
                    <li class="u072-it">
                        <div>
                            <div class="u072-a" role="status" style="--c:var(--ux-mint)">
                                <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M4 8.4l2.6 2.6L12 5.5"/></svg></span>
                                <div class="u072-tx"><b>Thông báo</b><p><c:out value="${message}"/></p></div>
                                <button class="u072-x" type="button" aria-label="Đóng thông báo"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button>
                            </div>
                        </div>
                    </li>
                </c:if>
            </ul>
        </div>
    </c:if>

    <!-- Lucian UX/UI Prompt #403 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#403 -->
    <div class="ux u403" data-initial-error="${not empty error ? 'true' : 'false'}">
        <form id="loginForm" class="u403-form" action="${ctx}/auth/login" method="post" novalidate>
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>

            <div class="u403-f">
                <input id="email" name="email" class="u403-in" type="email" required autocomplete="email" inputmode="email" spellcheck="false"
                       value="<c:out value='${email}'/>">
                <label for="email">Email đăng nhập</label>
            </div>

            <div class="u403-f u403-pw">
                <input id="password" name="password" class="u403-in" type="password" required autocomplete="current-password">
                <label for="password">Mật khẩu</label>
                <button type="button" id="togglePwdBtn" class="u403-eye" aria-label="Hiện mật khẩu" aria-pressed="false">
                    <svg viewBox="0 0 20 20" aria-hidden="true">
                        <g class="lid"><path d="M2 10s3-5.2 8-5.2S18 10 18 10s-3 5.2-8 5.2S2 10 2 10z"/><circle cx="10" cy="10" r="2.4"/></g>
                        <g class="lash"><path d="M3 10.4c2 2.4 4.4 3.4 7 3.4s5-1 7-3.4M6 13l-1 1.6M10 14v1.8M14 13l1 1.6"/></g>
                    </svg>
                </button>
            </div>

            <div class="u403-meta">
                <p id="u403-msg" class="u403-msg" aria-live="polite">Vui lòng kiểm tra thông tin đăng nhập</p>
                <a class="text-xs font-medium text-primary hover:underline text-decoration-none shrink-0"
                   href="${ctx}/auth/forgot-password">Quên mật khẩu?</a>
            </div>

            <button type="submit" id="loginSubmitBtn" class="u403-go">
                <span>Đăng nhập</span>
                <i aria-hidden="true"></i>
                <svg viewBox="0 0 22 22" aria-hidden="true"><path d="M5.5 11.5l4 4L17 7.5"/></svg>
            </button>
        </form>
        <p class="u403-live" role="status"></p>
    </div>

    <div class="relative flex items-center">
        <div class="flex-grow h-px bg-surface-container"></div>
        <span class="px-3 text-xs font-medium text-on-surface-variant">hoặc</span>
        <div class="flex-grow h-px bg-surface-container"></div>
    </div>

    <!-- Lucian UX/UI Prompt #401 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#401 -->
    <div class="ux u401">
        <button type="button" class="u401-b" data-oauth-href="${ctx}/oauth2/authorization/google">
            <span class="u401-ic" aria-hidden="true">
                <svg class="u401-g" viewBox="0 0 48 48"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>
                <svg class="u401-arc" viewBox="0 0 20 20"><g><circle cx="10" cy="10" r="8" stroke="#EA4335" stroke-dashoffset="0"/><circle cx="10" cy="10" r="8" stroke="#4285F4" stroke-dashoffset="-12.57"/><circle cx="10" cy="10" r="8" stroke="#34A853" stroke-dashoffset="-25.13"/><circle cx="10" cy="10" r="8" stroke="#FBBC05" stroke-dashoffset="-37.7"/></g></svg>
                <svg class="u401-ck" viewBox="0 0 20 20"><path d="M4.8 10.4l3.4 3.4 7-7.4"/></svg>
            </span>
            <span class="u401-lb">
                <span class="s0">Tiếp tục với Google</span>
                <span class="s1" aria-hidden="true">Đang kết nối…</span>
                <span class="s2" aria-hidden="true">Đã đăng nhập</span>
            </span>
        </button>
        <p class="u401-live" role="status"></p>
    </div>

    <!-- Quick-Fill Demo Accounts -->
    <div class="p-3.5 rounded-xl bg-surface-container-low">
        <div class="flex items-center justify-between gap-2 mb-2.5">
            <div class="flex items-center gap-1.5">
                <span class="material-symbols-outlined text-primary text-[16px]">bolt</span>
                <span class="text-xs font-semibold text-on-surface">Điền nhanh tài khoản mẫu</span>
            </div>
            <span class="px-2 py-0.5 rounded bg-surface-container-lowest text-on-surface-variant font-mono text-[11px] font-medium">Password123!</span>
        </div>
        <div class="grid grid-cols-2 gap-2">
            <button type="button" onclick="fillDemoLogin('admin@techcommerce.store')"
                    class="px-3 py-2 rounded-lg bg-surface-container-lowest hover:bg-primary-fixed text-on-surface text-xs font-medium transition-all flex items-center justify-between border-0">
                <span>Admin chuỗi</span><span class="font-mono text-[10px] text-primary font-semibold">ALL</span>
            </button>
            <button type="button" onclick="fillDemoLogin('staff.hn@techcommerce.store')"
                    class="px-3 py-2 rounded-lg bg-surface-container-lowest hover:bg-primary-fixed text-on-surface text-xs font-medium transition-all flex items-center justify-between border-0">
                <span>Staff HN-01</span><span class="font-mono text-[10px] text-tertiary font-semibold">HN</span>
            </button>
            <button type="button" onclick="fillDemoLogin('staff.hcm@techcommerce.store')"
                    class="px-3 py-2 rounded-lg bg-surface-container-lowest hover:bg-primary-fixed text-on-surface text-xs font-medium transition-all flex items-center justify-between border-0">
                <span>Staff HCM-01</span><span class="font-mono text-[10px] text-tertiary font-semibold">HCM</span>
            </button>
            <button type="button" onclick="fillDemoLogin('customer@techcommerce.store')"
                    class="px-3 py-2 rounded-lg bg-surface-container-lowest hover:bg-primary-fixed text-on-surface text-xs font-medium transition-all flex items-center justify-between border-0">
                <span>Khách hàng</span><span class="font-mono text-[10px] text-on-surface-variant font-semibold">USER</span>
            </button>
        </div>
    </div>

    <p class="text-center text-xs text-on-surface-variant mb-0">
        Chưa có tài khoản?
        <a class="font-semibold text-primary hover:underline text-decoration-none ml-1" href="${ctx}/auth/register">Đăng ký ngay</a>
    </p>
</div>

<script>
    function fillDemoLogin(email) {
        var em = document.getElementById('email');
        var pw = document.getElementById('password');
        if (em) { em.value = email; em.dispatchEvent(new Event('input', { bubbles: true })); }
        if (pw) { pw.value = 'Password123!'; pw.dispatchEvent(new Event('input', { bubbles: true })); }
    }
</script>
</body>
</html>
