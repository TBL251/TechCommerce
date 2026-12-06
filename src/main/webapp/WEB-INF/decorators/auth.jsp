<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#F8FAFC">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%233B82F6'/%3E%3Cpath d='M9 11h14v3h-5.5v10h-3V14H9z' fill='%23fff'/%3E%3Ccircle cx='23' cy='22' r='3' fill='%2314B8A6'/%3E%3C/svg%3E">
    <title><sitemesh:write property="title" default="Tài khoản - TechCommerce"/></title>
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
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600&family=Public+Sans:wght@400;500;600&display=swap" rel="stylesheet">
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
                        "on-secondary": "#FFFFFF",
                        "tertiary": "#0F766E",
                        "tertiary-container": "#14B8A6",
                        "tertiary-fixed": "#CCFBF1",
                        "on-tertiary": "#FFFFFF",
                        "on-tertiary-fixed": "#0F766E",
                        "surface": "#F8FAFC",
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
    <sitemesh:write property="head"/>
</head>
<body class="bg-surface font-body text-on-surface min-h-screen flex flex-col antialiased">
<a href="#auth-main-content" class="skip-link visually-hidden-focusable">Chuyển tới biểu mẫu</a>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Unified Light Auth Header -->
<header class="sticky top-0 w-full z-50 tc-shell-bar border-b">
    <div class="h-16 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex items-center justify-between gap-2">
        <a class="flex items-center text-on-surface text-decoration-none" href="${ctx}/" translate="no">
            <span class="text-lg font-headline font-bold tracking-tight">TechCommerce<span class="tc-brand-dot">.</span></span>
        </a>
        <div class="flex items-center gap-2 sm:gap-3">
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
            <a class="hidden sm:inline-flex items-center px-3 py-2 rounded-lg text-xs font-medium text-on-surface-variant hover:bg-surface-container-low text-decoration-none transition-colors"
               href="${ctx}/stores">
                Hệ thống chi nhánh
            </a>
            <a class="inline-flex items-center gap-1 px-3 py-2 rounded-lg text-xs font-semibold text-primary hover:bg-primary-fixed text-decoration-none transition-colors"
               href="${ctx}/">
                <span class="material-symbols-outlined text-[16px]">arrow_back</span>
                <span>Về trang chủ</span>
            </a>
        </div>
    </div>
</header>

<main id="auth-main-content" class="w-full flex-1 flex items-center justify-center bg-surface px-4 sm:px-6 py-8 sm:py-10 relative overflow-hidden">
    <div class="absolute -top-24 -left-24 w-80 h-80 bg-primary-fixed/70 rounded-full blur-3xl pointer-events-none"></div>
    <div class="absolute -bottom-24 -right-24 w-80 h-80 bg-tertiary-fixed/60 rounded-full blur-3xl pointer-events-none"></div>

    <div class="w-full max-w-md mx-auto relative z-10">
        <div class="relative overflow-hidden rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high p-5 sm:p-8">
            <sitemesh:write property="body"/>
        </div>
    </div>
</main>

<footer class="w-full tc-shell-bar border-t py-4 mt-auto">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-on-surface-variant">
        <span>© 2026 TechCommerce</span>
        <div class="flex flex-wrap items-center justify-center gap-4">
            <a href="${ctx}/products" class="text-on-surface-variant hover:text-primary text-decoration-none">Sản phẩm</a>
            <a href="${ctx}/stores" class="text-on-surface-variant hover:text-primary text-decoration-none">Hệ thống chi nhánh</a>
            <a href="${ctx}/orders" class="text-on-surface-variant hover:text-primary text-decoration-none">Đổi trả 7 ngày</a>
        </div>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/assets/js/lucian-components.js?v=4.0"></script>
<script>
    (function () {
        const key = 'tc_scroll_' + location.pathname + location.search;
        const saved = sessionStorage.getItem(key);
        if (saved !== null) {
            sessionStorage.removeItem(key);
            const y = parseInt(saved, 10) || 0;
            window.scrollTo({ top: y, behavior: 'instant' });
            requestAnimationFrame(function () { window.scrollTo({ top: y, behavior: 'instant' }); });
        }
        function saveScroll() { sessionStorage.setItem(key, String(window.scrollY)); }
        document.addEventListener('submit', function (e) { if (!e.defaultPrevented) saveScroll(); });
        window.addEventListener('pagehide', saveScroll);
    })();
</script>
</body>
</html>
