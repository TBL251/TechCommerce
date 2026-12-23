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
    <link rel="preconnect" href="https://cdn.jsdelivr.net" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600&family=Public+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..24,400..600,0..1,0&icon_names=account_circle,add_circle,add_location_alt,add_shopping_cart,admin_panel_settings,arrow_back,arrow_forward,assignment_return,badge,bar_chart,bolt,call,category,chat,chat_bubble,check_circle,close,compare_arrows,computer,confirmation_number,delete,desktop_windows,devices,error,expand_more,favorite,forum,grid_view,group,headphones,hourglass_top,image,info,inventory_2,keyboard,laptop_mac,location_on,lock,lock_reset,logout,mail,mark_email_unread,memory,menu,mouse,notifications,open_in_new,package_2,payments,person,person_add,photo_camera,qr_code_2,receipt_long,refresh,router,schedule,shield_lock,shopping_cart,smartphone,speaker,sports_esports,star,storefront,tablet_mac,verified_user,videocam,warning,watch&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/tailwind.min.css?v=6.1" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/main.css?v=6.1" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/lucian-tokens.css?v=6.0" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/lucian-components.css?v=6.4" rel="stylesheet">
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
<c:set var="isAdminOrStaff" value="${not empty currentUser && (currentUser.role == 'ADMIN' || currentUser.role == 'STAFF')}"/>
<c:set var="staffStoreCode" value=""/>
<c:if test="${not empty currentUser && currentUser.role == 'STAFF' && not empty currentUser.storeId}">
    <c:forEach var="st" items="${activeStores}">
        <c:if test="${st.id == currentUser.storeId}"><c:set var="staffStoreCode" value="${st.code}"/></c:if>
    </c:forEach>
</c:if>
<c:set var="navActive" value="bg-primary-fixed text-primary font-semibold"/>
<c:set var="navIdle" value="text-on-surface-variant hover:bg-surface-container-low hover:text-on-surface"/>

<c:if test="${isAdminOrStaff}">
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
</c:if>

<div class="${isAdminOrStaff ? 'lg:pl-[256px]' : ''} min-h-screen flex flex-col min-w-0">
    <!-- Unified Light Top Workspace Bar -->
    <header class="sticky top-0 h-16 tc-shell-bar border-b z-30 px-4 sm:px-6 flex items-center justify-between gap-3">
        <div class="flex items-center gap-2.5 min-w-0">
            <c:if test="${isAdminOrStaff}">
                <button type="button" onclick="toggleAdminSidebar(true)" aria-label="Mở menu quản trị"
                        class="lg:hidden inline-flex items-center justify-center w-9 h-9 rounded-lg bg-surface-container-low text-on-surface border-0 shrink-0">
                    <span class="material-symbols-outlined text-[20px]">menu</span>
                </button>
                <span class="text-sm font-headline font-semibold text-on-surface whitespace-nowrap"><span class="sm:hidden">Quản trị</span><span class="hidden sm:inline">Trung tâm quản trị</span></span>
            </c:if>
            <c:if test="${!isAdminOrStaff}">
                <a href="${ctx}/" class="font-headline font-bold tracking-tight text-base text-on-surface text-decoration-none" translate="no">TechCommerce<span class="tc-brand-dot">.</span></a>
            </c:if>
        </div>

        <div class="flex items-center gap-2.5 shrink-0">
            <c:if test="${isAdminOrStaff}">
                <span class="hidden sm:inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold ${currentUser.role == 'ADMIN' ? 'tc-branch-chip' : 'tc-mint-pill'}">
                    <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                    <span><c:out value="${currentUser.role == 'ADMIN' ? 'Toàn chuỗi' : (not empty staffStoreCode ? staffStoreCode : 'Chi nhánh')}"/></span>
                </span>
            </c:if>

            <c:if test="${isAdminOrStaff}">
                <div id="tc-notification-root"
                     data-ctx="${ctx}"
                     data-user-id="${currentUser.id}"
                     data-role="${currentUser.role}"
                     data-store-id="${currentUser.storeId}"
                     class="dropdown">
                    <button type="button" data-bs-toggle="dropdown" aria-expanded="false" aria-label="Thông báo vận hành"
                            class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-surface-container-low hover:bg-surface-container text-on-surface border-0 relative transition-colors">
                        <span class="relative inline-flex">
                            <span class="material-symbols-outlined text-[18px]">notifications</span>
                            <span id="tc-notif-dot" class="hidden absolute -top-0.5 -right-0.5 w-2 h-2 rounded-full bg-secondary"></span>
                        </span>
                        <span id="tc-notif-badge"
                              class="hidden inline-flex items-center justify-center min-w-[18px] h-[18px] px-1 rounded-full bg-primary text-white font-mono text-[10px] font-bold">0</span>
                    </button>
                    <div class="dropdown-menu dropdown-menu-end shadow-xl border rounded-2xl p-0 mt-2 overflow-hidden" style="width: 340px;">
                        <div class="px-4 py-3 border-b border-surface-container flex items-center justify-between">
                            <div class="flex items-center gap-2">
                                <span class="text-xs font-semibold text-on-surface">Thông báo chi nhánh</span>
                                <span id="tc-notif-new-pill" class="hidden px-2 py-0.5 rounded-full tc-branch-chip text-[10px] font-semibold">0 mới</span>
                            </div>
                            <button id="tc-notif-mark-all" type="button"
                                    class="text-[11px] font-semibold text-primary hover:underline border-0 bg-transparent p-0">
                                Đánh dấu đã đọc
                            </button>
                        </div>
                        <div id="tc-notif-list" class="max-h-80 overflow-y-auto divide-y divide-outline-variant/40">
                            <div class="px-4 py-6 text-center text-xs text-on-surface-variant">Chưa có thông báo mới.</div>
                        </div>
                        <div class="px-4 py-2.5 border-t border-surface-container bg-surface-container-low/50 text-center">
                            <a href="${ctx}/admin/orders" class="text-xs font-semibold text-primary hover:underline text-decoration-none">Quản lý đơn hàng chi nhánh</a>
                        </div>
                    </div>
                </div>
            </c:if>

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

    <main id="admin-main-content" class="flex-1 bg-surface p-4 sm:p-6 md:p-8 max-w-[1400px] w-full mx-auto min-w-0 overflow-x-hidden">
        <c:if test="${not empty message || not empty error}">
            <div class="mb-5">
                <div class="ux u072">
                    <ul class="u072-list">
                        <c:if test="${not empty message}">
                            <li class="u072-it"><div><div class="u072-a" role="status" style="--c:var(--ux-mint)"><span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M3.5 8.5l3 3 6-7"/></svg></span><div class="u072-tx"><p><c:out value="${message}"/></p></div><button class="u072-x" type="button" aria-label="Đóng"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button></div></div></li>
                        </c:if>
                        <c:if test="${not empty error}">
                            <li class="u072-it"><div><div class="u072-a" role="alert" style="--c:#EF4444"><span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 5v4M8 11.5h.01"/></svg></span><div class="u072-tx"><p><c:out value="${error}"/></p></div><button class="u072-x" type="button" aria-label="Đóng"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button></div></div></li>
                        </c:if>
                    </ul>
                </div>
            </div>
        </c:if>
        <sitemesh:write property="body"/>
    </main>
</div>

<!-- Lucian UX/UI Prompt #436 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#436 -->
<div id="ux-confirm-backdrop" class="u436-backdrop" hidden>
    <div class="ux u436">
        <div class="u436-d" role="alertdialog" aria-modal="true" tabindex="-1">
            <div class="u436-ic" aria-hidden="true"></div>
            <p class="u436-title">Xác nhận thao tác?</p>
            <p class="u436-desc">Thay đổi sẽ được áp dụng ngay lập tức.</p>
            <div class="u436-bs">
                <button type="button" class="u436-no">Hủy</button>
                <button type="button" class="u436-ok">Xác nhận</button>
            </div>
        </div>
        <p class="u436-live" role="status"></p>
    </div>
</div>

<script defer src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script defer src="${ctx}/assets/js/lucian-components.js?v=6.8"></script>
<script defer src="${ctx}/assets/js/tc-motion.js?v=1.1"></script>
<c:if test="${not empty currentUser}">
    <script defer src="https://cdn.jsdelivr.net/npm/sockjs-client@1/dist/sockjs.min.js"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/stompjs@2.3.3/lib/stomp.min.js"></script>
    <script defer src="${ctx}/assets/js/notifications.js?v=1.0"></script>
    <script defer src="${ctx}/assets/js/chat-realtime.js?v=1.3"></script>
</c:if>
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
        function closeAdminModal(m) {
            if (!m) return;
            m.classList.remove('is-open');
            m.hidden = true;
            document.body.style.overflow = '';
            if (window.location.search.indexOf('selectedId=') !== -1 && (m.id === 'admin-order-modal' || m.id === 'admin-return-modal')) {
                var url = new URL(window.location.href);
                url.searchParams.delete('selectedId');
                window.history.replaceState({}, '', url.pathname + (url.search || ''));
            }
        }
        function openAdminModal(m) {
            if (!m) return;
            m.hidden = false;
            m.classList.add('is-open');
            document.body.style.overflow = 'hidden';
        }
        window.tcCloseAdminModal = closeAdminModal;
        window.tcOpenAdminModal = openAdminModal;

        document.addEventListener('click', function (e) {
            var closeBtn = e.target.closest('[data-close-modal]');
            if (closeBtn) {
                e.preventDefault();
                closeAdminModal(document.getElementById(closeBtn.getAttribute('data-close-modal')));
                return;
            }
            var openBtn = e.target.closest('[data-open-modal]');
            if (openBtn) {
                e.preventDefault();
                openAdminModal(document.getElementById(openBtn.getAttribute('data-open-modal')));
                return;
            }
            if (e.target.classList && (e.target.classList.contains('tc-admin-modal-overlay') || e.target.classList.contains('tc-admin-specs-overlay'))) {
                closeAdminModal(e.target);
            }
        });

        document.addEventListener('keydown', function (e) {
            if (e.key !== 'Escape') return;
            document.querySelectorAll('.tc-admin-modal-overlay.is-open, .tc-admin-specs-overlay.is-open').forEach(closeAdminModal);
        });
    })();
</script>
</body>
</html>
