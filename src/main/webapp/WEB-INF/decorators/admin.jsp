<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html class="h-full" lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#F8FAFC">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%233B82F6'/%3E%3Cpath d='M9 11h14v3h-5.5v10h-3V14H9z' fill='%23fff'/%3E%3Ccircle cx='23' cy='22' r='3' fill='%2314B8A6'/%3E%3C/svg%3E">
    <title><sitemesh:write property="title" default="Quản trị hệ thống - TechCommerce"/></title>
    <script>
        (function () {
            try {
                var t = localStorage.getItem('tc-theme');
                if (t === 'dark') {
                    document.documentElement.setAttribute('data-theme', 'dark');
                    document.documentElement.classList.add('dark');
                }
            } catch (_) {}
        })();
    </script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600&family=Public+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            darkMode: "class",
            theme: {
                extend: {
                    colors: {
                        "primary": "#2563EB",
                        "primary-container": "#3B82F6",
                        "on-primary": "#FFFFFF",
                        "primary-fixed": "#EFF6FF",
                        "primary-fixed-dim": "#DBEAFE",
                        "on-primary-fixed": "#1D4ED8",
                        "secondary": "#14B8A6",
                        "secondary-container": "#F0FDFA",
                        "secondary-fixed": "#CCFBF1",
                        "on-secondary": "#FFFFFF",
                        "on-secondary-container": "#0F766E",
                        "tertiary": "#0F766E",
                        "tertiary-container": "#14B8A6",
                        "tertiary-fixed": "#CCFBF1",
                        "tertiary-fixed-dim": "#5EEAD4",
                        "on-tertiary": "#FFFFFF",
                        "on-tertiary-fixed": "#0F766E",
                        "surface": "#F8FAFC",
                        "surface-bright": "#F8FAFC",
                        "surface-container-lowest": "#FFFFFF",
                        "surface-container-low": "#F1F5F9",
                        "surface-container": "#E2E8F0",
                        "surface-container-high": "#E2E8F0",
                        "background": "#F8FAFC",
                        "on-surface": "#0F172A",
                        "on-surface-variant": "#475569",
                        "outline": "#64748B",
                        "error": "#EF4444",
                        "error-container": "#FEF2F2",
                        "on-error": "#FFFFFF",
                        "on-error-container": "#B91C1C"
                    },
                    fontFamily: {
                        headline: ["Be Vietnam Pro", "sans-serif"],
                        display: ["Be Vietnam Pro", "sans-serif"],
                        body: ["Be Vietnam Pro", "sans-serif"],
                        label: ["Public Sans", "sans-serif"],
                        mono: ["JetBrains Mono", "monospace"]
                    }
                }
            }
        };
    </script>
    <link href="${pageContext.request.contextPath}/assets/css/main.css?v=4.0" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/lucian-tokens.css?v=4.0" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/lucian-components.css?v=4.0" rel="stylesheet">
    <c:if test="${not empty _csrf}">
        <meta name="_csrf" content="${_csrf.token}"/>
        <meta name="_csrf_header" content="${_csrf.headerName}"/>
    </c:if>
    <sitemesh:write property="head"/>
</head>
<body class="bg-surface font-body text-on-surface antialiased">
<a href="#admin-main-content" class="skip-link visually-hidden-focusable">Chuyển tới nội dung chính</a>

<c:set var="reqUri" value="${not empty requestScope['jakarta.servlet.forward.request_uri'] ? requestScope['jakarta.servlet.forward.request_uri'] : pageContext.request.requestURI}"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="bg-primary-fixed text-primary font-semibold"/>
<c:set var="navIdle" value="text-on-surface-variant hover:bg-surface-container-low hover:text-on-surface"/>

<!-- Mobile Backdrop -->
<div id="admin-backdrop" onclick="toggleAdminSidebar(false)" class="fixed inset-0 bg-slate-900/35 z-40 hidden lg:hidden"></div>

<!-- Unified 256px Light Admin & Staff Sidebar (9 consistent modules) -->
<aside id="admin-sidebar" class="fixed left-0 top-0 h-full w-[256px] tc-shell-bar border-r z-50 hidden lg:flex flex-col justify-between">
    <div class="flex flex-col flex-1 overflow-y-auto">
        <div class="h-16 px-5 flex items-center justify-between border-b border-surface-container-high shrink-0">
            <a href="${ctx}${currentUser.role == 'ADMIN' ? '/admin/dashboard' : '/admin/orders'}"
               class="flex items-center gap-2 text-on-surface text-decoration-none" translate="no">
                <span class="font-headline font-bold tracking-tight text-base">TechCommerce<span class="tc-brand-dot">.</span></span>
                <span class="px-2 py-0.5 text-[10px] font-mono font-bold rounded-full ${currentUser.role == 'ADMIN' ? 'tc-branch-chip' : 'tc-mint-pill'}">
                    <c:out value="${not empty currentUser ? currentUser.role : 'ADMIN'}"/>
                </span>
            </a>
            <button type="button" onclick="toggleAdminSidebar(false)" aria-label="Đóng menu"
                    class="lg:hidden w-8 h-8 rounded-lg bg-surface-container-low text-on-surface inline-flex items-center justify-center border-0">
                <span class="material-symbols-outlined text-[18px]">close</span>
            </button>
        </div>

        <nav class="flex-1 px-3 py-4 space-y-1" aria-label="Danh mục quản trị">
            <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/dashboard') ? navActive : navIdle} text-decoration-none transition-colors"
               href="${ctx}/admin/dashboard">
                <span class="material-symbols-outlined text-[19px]">bar_chart</span>Báo cáo &amp; Doanh thu
            </a>
            <c:if test="${empty currentUser || currentUser.role == 'ADMIN'}">
                <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/users') ? navActive : navIdle} text-decoration-none transition-colors"
                   href="${ctx}/admin/users">
                    <span class="material-symbols-outlined text-[19px]">group</span>Nhân sự
                </a>
                <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/stores') ? navActive : navIdle} text-decoration-none transition-colors"
                   href="${ctx}/admin/stores">
                    <span class="material-symbols-outlined text-[19px]">storefront</span>Hệ thống chi nhánh
                </a>
                <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/catalog') ? navActive : navIdle} text-decoration-none transition-colors"
                   href="${ctx}/admin/catalog">
                    <span class="material-symbols-outlined text-[19px]">category</span>Danh mục &amp; Sản phẩm
                </a>
            </c:if>
            <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/inventory') ? navActive : navIdle} text-decoration-none transition-colors"
               href="${ctx}/admin/inventory">
                <span class="material-symbols-outlined text-[19px]">inventory_2</span>Tồn kho SKU
            </a>
            <c:if test="${empty currentUser || currentUser.role == 'ADMIN'}">
                <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/vouchers') ? navActive : navIdle} text-decoration-none transition-colors"
                   href="${ctx}/admin/vouchers">
                    <span class="material-symbols-outlined text-[19px]">confirmation_number</span>Mã giảm giá
                </a>
            </c:if>
            <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/orders') ? navActive : navIdle} text-decoration-none transition-colors"
               href="${ctx}/admin/orders">
                <span class="material-symbols-outlined text-[19px]">receipt_long</span>Đơn hàng chi nhánh
            </a>
            <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/returns') ? navActive : navIdle} text-decoration-none transition-colors"
               href="${ctx}/admin/returns">
                <span class="material-symbols-outlined text-[19px]">assignment_return</span>Yêu cầu đổi trả
            </a>
            <a class="flex items-center gap-3 px-3 py-2.5 text-xs rounded-xl ${fn:startsWith(reqUri, ctx += '/admin/chat') || fn:startsWith(reqUri, ctx += '/admin/questions') ? navActive : navIdle} text-decoration-none transition-colors"
               href="${ctx}/admin/chat">
                <span class="material-symbols-outlined text-[19px]">chat_bubble</span>Chat &amp; Hỏi đáp
            </a>
        </nav>
    </div>

    <!-- Unified Compact Sidebar User Footer -->
    <div class="p-3 border-t border-surface-container-high flex items-center justify-between gap-2">
        <div class="min-w-0">
            <div class="text-xs font-semibold text-on-surface truncate">
                <c:out value="${not empty currentUser ? currentUser.fullName : 'Quản trị viên'}"/>
            </div>
            <div class="text-[11px] font-mono text-on-surface-variant truncate">
                <c:out value="${not empty currentUser ? currentUser.email : 'admin@techcommerce.store'}"/>
            </div>
        </div>
        <form action="${ctx}/auth/logout" method="post" class="shrink-0">
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>
            <button type="submit" aria-label="Đăng xuất" title="Đăng xuất"
                    class="w-8 h-8 rounded-lg hover:bg-error-container text-on-surface-variant hover:text-error inline-flex items-center justify-center border-0 bg-transparent transition-colors">
                <span class="material-symbols-outlined text-[18px]">logout</span>
            </button>
        </form>
    </div>
</aside>

<div class="lg:pl-[256px] min-h-screen flex flex-col">
    <!-- Unified Light Top Workspace Bar -->
    <header class="sticky top-0 h-16 tc-shell-bar border-b z-30 px-4 sm:px-6 flex items-center justify-between gap-3">
        <div class="flex items-center gap-2.5 min-w-0">
            <button type="button" onclick="toggleAdminSidebar(true)" aria-label="Mở menu quản trị"
                    class="lg:hidden inline-flex items-center justify-center w-9 h-9 rounded-lg bg-surface-container-low text-on-surface border-0 shrink-0">
                <span class="material-symbols-outlined text-[20px]">menu</span>
            </button>
            <span class="text-sm font-headline font-semibold text-on-surface truncate">Trung tâm quản trị</span>
        </div>

        <div class="flex items-center gap-2.5 shrink-0">
            <span class="hidden sm:inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold ${currentUser.role == 'ADMIN' ? 'tc-branch-chip' : 'tc-mint-pill'}">
                <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                <span><c:out value="${currentUser.role == 'ADMIN' ? 'Toàn chuỗi' : 'Chi nhánh'}"/></span>
            </span>

            <!-- Lucian UX/UI Prompt #447 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#447 -->
            <div class="ux u447" title="Chuyển chế độ Sáng / Tối">
                <div class="u447-stage">
                    <button type="button" class="u447-b" role="switch" aria-checked="false" aria-label="Chuyển chế độ sáng tối">
                        <span class="u447-sky"></span>
                        <span class="u447-ngt"></span>
                        <svg class="u447-sr" viewBox="0 0 90 58" aria-hidden="true"><path d="M14 9Q14 14 19 14Q14 14 14 19Q14 14 9 14Q14 14 14 9Z"/><path d="M42 6Q42 10 46 10Q42 10 42 14Q42 10 38 10Q42 10 42 6Z"/><path d="M28 31Q28 35 32 35Q28 35 28 39Q28 35 24 35Q28 35 28 31Z"/><path d="M60 23Q60 26 63 26Q60 26 60 29Q60 26 57 26Q60 26 60 23Z"/><circle cx="7" cy="31" r="1.3"/><circle cx="50" cy="42" r="1.1"/><circle cx="68" cy="10" r="1.3"/><circle cx="36" cy="51" r="1"/><circle cx="76" cy="38" r="1"/></svg>
                        <span class="u447-halo"><i></i><i></i><i></i></span>
                        <svg class="u447-cl" viewBox="0 0 136 68" aria-hidden="true"><g fill="#CFE7FF"><circle cx="34" cy="46" r="18"/><circle cx="58" cy="36" r="20"/><circle cx="86" cy="40" r="18"/><circle cx="110" cy="28" r="21"/><circle cx="132" cy="40" r="18"/></g><g fill="#FFFFFF"><circle cx="22" cy="60" r="16"/><circle cx="46" cy="52" r="18"/><circle cx="74" cy="56" r="18"/><circle cx="98" cy="46" r="19"/><circle cx="124" cy="54" r="19"/></g></svg>
                        <span class="u447-th"><svg viewBox="0 0 62 62" aria-hidden="true"><circle cx="22" cy="24" r="6.5"/><circle cx="40" cy="38" r="8"/><circle cx="39" cy="18" r="3.6"/></svg></span>
                    </button>
                </div>
            </div>

            <a href="${ctx}/"
               class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-surface-container-low hover:bg-surface-container text-xs font-medium text-on-surface text-decoration-none transition-colors">
                <span class="hidden sm:inline">Xem cửa hàng</span>
                <span class="material-symbols-outlined text-[16px]">open_in_new</span>
            </a>
        </div>
    </header>

    <main id="admin-main-content" class="flex-1 bg-surface p-4 sm:p-6 md:p-8 max-w-[1400px] w-full mx-auto">
        <sitemesh:write property="body"/>
    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/assets/js/lucian-components.js?v=4.0"></script>
<script>
    function toggleAdminSidebar(open) {
        var s = document.getElementById('admin-sidebar');
        var b = document.getElementById('admin-backdrop');
        if (!s) return;
        if (open) {
            s.classList.remove('hidden'); s.classList.add('flex');
            if (b) b.classList.remove('hidden');
        } else {
            s.classList.add('hidden'); s.classList.remove('flex');
            if (b) b.classList.add('hidden');
        }
    }
    (function () {
        document.addEventListener('submit', async function (e) {
            const form = e.target;
            if (e.defaultPrevented || !form || (form.method || '').toLowerCase() !== 'post' || form.action.includes('/auth/')) return;
            e.preventDefault();
            const btn = e.submitter || form.querySelector('button[type="submit"]');
            if (btn) btn.disabled = true;
            try {
                const body = form.enctype === 'multipart/form-data' ? new FormData(form) : new URLSearchParams(new FormData(form));
                const res = await fetch(form.action, { method: 'POST', body: body, credentials: 'same-origin' });
                if (res.ok && new URL(res.url, location.origin).pathname === location.pathname) {
                    const doc = new DOMParser().parseFromString(await res.text(), 'text/html');
                    const newMain = doc.querySelector('main'), curMain = document.querySelector('main');
                    if (newMain && curMain) {
                        curMain.innerHTML = newMain.innerHTML;
                        if (window.TechCommerceLucian) window.TechCommerceLucian.init(curMain);
                    }
                } else {
                    location.assign(res.url);
                }
            } catch (_) {
                form.submit();
            } finally {
                if (btn) btn.disabled = false;
            }
        });
    })();
</script>
</body>
</html>
