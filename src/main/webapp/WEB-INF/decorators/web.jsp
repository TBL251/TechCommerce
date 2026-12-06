<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#F8FAFC">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%233B82F6'/%3E%3Cpath d='M9 11h14v3h-5.5v10h-3V14H9z' fill='%23fff'/%3E%3Ccircle cx='23' cy='22' r='3' fill='%2314B8A6'/%3E%3C/svg%3E">
    <title><sitemesh:write property="title" default="TechCommerce - Thiết bị công nghệ chính hãng"/></title>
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
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:ital,wght@0,400;0,500;0,600;0,700;1,400&family=JetBrains+Mono:wght@400;500;600&family=Public+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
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
                        "on-primary-fixed-variant": "#2563EB",
                        "on-primary-container": "#FFFFFF",
                        "secondary": "#14B8A6",
                        "secondary-container": "#F0FDFA",
                        "secondary-fixed": "#CCFBF1",
                        "secondary-fixed-dim": "#99F6E4",
                        "on-secondary": "#FFFFFF",
                        "on-secondary-container": "#0F766E",
                        "on-secondary-fixed": "#0F766E",
                        "on-secondary-fixed-variant": "#115E59",
                        "tertiary": "#0F766E",
                        "tertiary-container": "#14B8A6",
                        "tertiary-fixed": "#CCFBF1",
                        "tertiary-fixed-dim": "#5EEAD4",
                        "on-tertiary": "#FFFFFF",
                        "on-tertiary-fixed": "#0F766E",
                        "on-tertiary-container": "#FFFFFF",
                        "surface": "#F8FAFC",
                        "surface-bright": "#F8FAFC",
                        "surface-container-lowest": "#FFFFFF",
                        "surface-container-low": "#F1F5F9",
                        "surface-container": "#E2E8F0",
                        "surface-container-high": "#E2E8F0",
                        "surface-container-highest": "#CBD5E1",
                        "background": "#F8FAFC",
                        "on-surface": "#0F172A",
                        "on-surface-variant": "#475569",
                        "on-background": "#0F172A",
                        "outline": "#64748B",
                        "outline-variant": "#CBD5E1",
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
<body class="bg-surface font-body text-on-surface min-h-screen flex flex-col antialiased">
<a href="#main-content" class="skip-link visually-hidden-focusable">Chuyển tới nội dung chính</a>

<c:set var="reqUri" value="${not empty requestScope['jakarta.servlet.forward.request_uri'] ? requestScope['jakarta.servlet.forward.request_uri'] : pageContext.request.requestURI}"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Unified Light Storefront Header (Soft Sky & Mint) -->
<header class="sticky top-0 left-0 right-0 w-full z-50 tc-shell-bar border-b">
    <div class="h-16 max-w-7xl mx-auto px-2.5 sm:px-6 lg:px-8 flex items-center justify-between gap-1.5 sm:gap-4">
        <!-- 1. Brand + Branch Selector Pill -->
        <div class="flex items-center gap-1.5 sm:gap-3 shrink-0 min-w-0">
            <a class="flex items-center text-on-surface text-decoration-none hover:opacity-90 transition-opacity shrink-0"
               href="${ctx}/" translate="no">
                <span class="text-base sm:text-lg font-headline font-bold tracking-tight">TechCommerce<span class="tc-brand-dot">.</span></span>
            </a>

            <div class="dropdown shrink-0">
                <button class="h-8 sm:h-9 px-2 sm:px-3 rounded-full tc-branch-chip text-[11px] sm:text-xs font-medium inline-flex items-center gap-1 sm:gap-1.5 transition-colors"
                        type="button" data-bs-toggle="dropdown" aria-expanded="false" aria-label="Chọn chi nhánh mua sắm">
                    <span class="w-1.5 h-1.5 rounded-full bg-secondary shrink-0"></span>
                    <span class="truncate max-w-[60px] sm:max-w-[130px]">
                        <c:choose>
                            <c:when test="${not empty currentStore}">
                                <c:out value="${currentStore.code}"/> · <c:out value="${currentStore.city}"/>
                            </c:when>
                            <c:otherwise>Toàn quốc</c:otherwise>
                        </c:choose>
                    </span>
                    <span class="material-symbols-outlined text-[15px]">expand_more</span>
                </button>
                <ul class="dropdown-menu shadow-xl border rounded-xl py-2 mt-2" style="min-width: 240px;">
                    <li>
                        <a class="dropdown-item flex items-center justify-between px-3 py-2 text-xs font-medium ${empty currentStore ? 'active' : ''}"
                           href="${ctx}/stores/select?code=ALL">
                            <span>Toàn hệ thống</span>
                            <span class="font-mono text-[11px] opacity-75">ALL</span>
                        </a>
                    </li>
                    <c:forEach var="storeItem" items="${activeStores}">
                        <li>
                            <a class="dropdown-item flex items-center justify-between px-3 py-2 text-xs font-medium ${not empty currentStore and currentStore.id == storeItem.id ? 'active' : ''}"
                               href="${ctx}/stores/select?storeId=${storeItem.id}">
                                <span><c:out value="${storeItem.city}"/> (<c:out value="${storeItem.name}"/>)</span>
                                <span class="font-mono text-[11px] opacity-75"><c:out value="${storeItem.code}"/></span>
                            </a>
                        </li>
                    </c:forEach>
                    <c:if test="${empty activeStores}">
                        <li><a class="dropdown-item text-xs py-2" href="${ctx}/stores/select?code=HN-01">Hà Nội (HN-01)</a></li>
                        <li><a class="dropdown-item text-xs py-2" href="${ctx}/stores/select?code=HCM-01">TP.HCM (HCM-01)</a></li>
                        <li><a class="dropdown-item text-xs py-2" href="${ctx}/stores/select?code=DN-01">Đà Nẵng (DN-01)</a></li>
                    </c:if>
                    <li><hr class="dropdown-divider my-1"></li>
                    <li>
                        <a class="dropdown-item flex items-center justify-between px-3 py-2 text-xs font-semibold text-primary"
                           href="${ctx}/stores">
                            <span>Hệ thống chi nhánh</span>
                            <span class="material-symbols-outlined text-[15px]">arrow_forward</span>
                        </a>
                    </li>
                </ul>
            </div>
        </div>

        <!-- 2. Unified Storefront Nav Links (Desktop) -->
        <nav class="hidden xl:flex items-center gap-4 shrink-0" aria-label="Điều hướng cửa hàng">
            <a href="${ctx}/products"
               class="text-xs font-medium text-decoration-none transition-colors whitespace-nowrap ${fn:startsWith(reqUri, ctx += '/products') ? 'text-primary font-semibold' : 'text-on-surface-variant hover:text-primary'}">
                Sản phẩm
            </a>
            <a href="${ctx}/stores"
               class="text-xs font-medium text-decoration-none transition-colors whitespace-nowrap ${fn:startsWith(reqUri, ctx += '/stores') ? 'text-primary font-semibold' : 'text-on-surface-variant hover:text-primary'}">
                Chi nhánh
            </a>
            <a href="${ctx}/orders"
               class="text-xs font-medium text-decoration-none transition-colors whitespace-nowrap ${fn:startsWith(reqUri, ctx += '/orders') ? 'text-primary font-semibold' : 'text-on-surface-variant hover:text-primary'}">
                Đơn hàng
            </a>
        </nav>

        <!-- 3. Lucian #429 Search Autocomplete (Desktop / Tablet) -->
        <!-- Lucian UX/UI Prompt #429 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#429 -->
        <form class="hidden md:block flex-1 min-w-[160px] max-w-[260px] 2xl:max-w-xs my-0" action="${ctx}/products" method="get" role="search">
            <div class="ux u429" data-context-path="${ctx}">
                <div class="u429-w">
                    <label class="u429-f">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6.5"/><path d="m20 20-4.2-4.2"/></svg>
                        <input id="search-input" name="q" class="u429-in" type="text" role="combobox"
                               aria-expanded="false" aria-autocomplete="list" aria-label="Tìm sản phẩm, SKU"
                               placeholder="Tìm sản phẩm, SKU..." value="<c:out value='${param.q}'/>"
                               autocomplete="off" spellcheck="false">
                        <kbd class="u429-kb" aria-hidden="true">Ctrl K</kbd>
                    </label>
                    <div class="u429-dd">
                        <i class="u429-pill" aria-hidden="true"></i>
                        <div class="u429-lb" role="listbox"></div>
                    </div>
                </div>
                <p class="u429-live" role="status"></p>
            </div>
        </form>

        <!-- 4. Utility Actions + Lucian #447 Theme Switch -->
        <div class="flex items-center gap-1 sm:gap-2 shrink-0">
            <a class="hidden lg:inline-flex items-center gap-1.5 px-2 py-2 rounded-lg text-xs font-medium text-decoration-none transition-colors ${fn:startsWith(reqUri, ctx += '/wishlist') ? 'text-primary bg-primary-fixed' : 'text-on-surface-variant hover:bg-surface-container-low'}"
               href="${ctx}/wishlist" aria-label="Yêu thích" title="Yêu thích">
                <span class="material-symbols-outlined text-[19px]">favorite</span>
                <span class="hidden 2xl:inline">Yêu thích</span>
            </a>

            <a class="inline-flex items-center gap-1 px-1.5 sm:px-2 py-2 rounded-lg text-xs font-medium text-decoration-none transition-colors ${fn:startsWith(reqUri, ctx += '/cart') ? 'text-primary bg-primary-fixed' : 'text-on-surface-variant hover:bg-surface-container-low'}"
               href="${ctx}/cart" aria-label="Giỏ hàng">
                <span class="material-symbols-outlined text-[20px]">shopping_cart</span>
                <span class="hidden lg:inline">Giỏ hàng</span>
                <span id="cart-badge" class="inline-flex items-center justify-center min-w-[20px] h-5 px-1.5 rounded-full bg-primary-container text-white font-mono text-[11px] font-bold">
                    <c:out value="${not empty cartCount ? cartCount : 0}"/>
                </span>
            </a>

            <!-- Lucian UX/UI Prompt #447 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#447 -->
            <div class="ux u447 hidden sm:inline-block" title="Chuyển chế độ Sáng / Tối">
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

            <c:choose>
                <c:when test="${not empty currentUser}">
                    <div class="dropdown">
                        <button class="h-9 px-2.5 sm:px-3 rounded-lg bg-surface-container-low hover:bg-surface-container text-on-surface text-xs font-medium inline-flex items-center gap-1.5 border-0 transition-colors"
                                type="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <span class="material-symbols-outlined text-[19px] text-primary">account_circle</span>
                            <span class="hidden sm:inline truncate max-w-[100px]"><c:out value="${currentUser.fullName}"/></span>
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end shadow-xl border rounded-xl mt-2 py-2" style="min-width: 230px;">
                            <li class="px-3 py-2 border-b border-surface-container">
                                <div class="font-semibold text-xs text-on-surface"><c:out value="${currentUser.fullName}"/></div>
                                <div class="text-on-surface-variant font-mono text-[11px] truncate"><c:out value="${currentUser.email}"/></div>
                            </li>
                            <c:if test="${currentUser.role == 'ADMIN' || currentUser.role == 'STAFF'}">
                                <li>
                                    <a class="dropdown-item flex items-center gap-2 py-2 text-xs font-semibold text-primary"
                                       href="${ctx}${currentUser.role == 'ADMIN' ? '/admin/users' : '/admin/dashboard'}">
                                        <span class="material-symbols-outlined text-[18px]">admin_panel_settings</span>
                                        <span>Trung tâm quản trị</span>
                                    </a>
                                </li>
                                <li><hr class="dropdown-divider my-1"></li>
                            </c:if>
                            <li>
                                <a class="dropdown-item flex items-center gap-2 py-2 text-xs" href="${ctx}/profile">
                                    <span class="material-symbols-outlined text-[18px]">badge</span>
                                    <span>Hồ sơ &amp; Sổ địa chỉ</span>
                                </a>
                            </li>
                            <li>
                                <a class="dropdown-item flex items-center gap-2 py-2 text-xs" href="${ctx}/orders">
                                    <span class="material-symbols-outlined text-[18px]">package_2</span>
                                    <span>Đơn hàng của tôi</span>
                                </a>
                            </li>
                            <li><hr class="dropdown-divider my-1"></li>
                            <li>
                                <form action="${ctx}/auth/logout" method="post" class="px-2 py-1">
                                    <c:if test="${not empty _csrf}">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    </c:if>
                                    <button type="submit" class="w-full px-2.5 py-1.5 rounded-lg text-xs font-medium text-error hover:bg-error-container flex items-center gap-2 border-0 bg-transparent">
                                        <span class="material-symbols-outlined text-[18px]">logout</span>
                                        <span>Đăng xuất</span>
                                    </button>
                                </form>
                            </li>
                        </ul>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/auth/login"
                       aria-label="Đăng nhập tài khoản"
                       class="h-8 sm:h-9 px-2 sm:px-3 rounded-lg bg-primary-container hover:bg-primary text-white text-xs font-semibold inline-flex items-center gap-1.5 text-decoration-none transition-colors shrink-0">
                        <span class="material-symbols-outlined text-[17px]">person</span>
                        <span class="hidden sm:inline">Tài khoản</span>
                    </a>
                </c:otherwise>
            </c:choose>

            <!-- Mobile Menu Button -->
            <button type="button"
                    onclick="document.getElementById('mobile-nav-drawer').classList.toggle('hidden')"
                    aria-label="Mở menu điều hướng"
                    class="xl:hidden inline-flex items-center justify-center w-9 h-9 rounded-lg bg-surface-container-low text-on-surface border-0">
                <span class="material-symbols-outlined text-[20px]">menu</span>
            </button>
        </div>
    </div>

    <!-- Mobile Responsive Drawer (375px-friendly, zero horizontal overflow) -->
    <div id="mobile-nav-drawer" class="hidden xl:hidden border-t border-surface-container-high tc-shell-bar px-4 py-3 space-y-3">
        <form class="md:hidden my-0" action="${ctx}/products" method="get" role="search">
            <div class="ux u429" data-context-path="${ctx}">
                <div class="u429-w">
                    <label class="u429-f">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6.5"/><path d="m20 20-4.2-4.2"/></svg>
                        <input name="q" class="u429-in" type="text" role="combobox"
                               aria-expanded="false" aria-autocomplete="list" aria-label="Tìm sản phẩm"
                               placeholder="Tìm sản phẩm, SKU..." value="<c:out value='${param.q}'/>"
                               autocomplete="off" spellcheck="false">
                    </label>
                    <div class="u429-dd">
                        <i class="u429-pill" aria-hidden="true"></i>
                        <div class="u429-lb" role="listbox"></div>
                    </div>
                </div>
                <p class="u429-live" role="status"></p>
            </div>
        </form>
        <div class="grid grid-cols-2 gap-2 text-xs font-medium">
            <a href="${ctx}/products" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Sản phẩm</a>
            <a href="${ctx}/stores" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Chi nhánh</a>
            <a href="${ctx}/orders" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Đơn hàng</a>
            <a href="${ctx}/wishlist" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Yêu thích</a>
        </div>
        <div class="sm:hidden flex items-center justify-between pt-2 border-t border-surface-container text-xs font-medium text-on-surface-variant">
            <span>Giao diện Sáng / Tối</span>
            <div class="ux u447" title="Chuyển chế độ Sáng / Tối">
                <div class="u447-stage">
                    <button type="button" class="u447-b" role="switch" aria-checked="false" aria-label="Chuyển chế độ sáng tối (di động)">
                        <span class="u447-sky"></span>
                        <span class="u447-ngt"></span>
                        <svg class="u447-sr" viewBox="0 0 90 58" aria-hidden="true"><path d="M14 9Q14 14 19 14Q14 14 14 19Q14 14 9 14Q14 14 14 9Z"/><path d="M42 6Q42 10 46 10Q42 10 42 14Q42 10 38 10Q42 10 42 6Z"/><path d="M28 31Q28 35 32 35Q28 35 28 39Q28 35 24 35Q28 35 28 31Z"/><path d="M60 23Q60 26 63 26Q60 26 60 29Q60 26 57 26Q60 26 60 23Z"/><circle cx="7" cy="31" r="1.3"/><circle cx="50" cy="42" r="1.1"/><circle cx="68" cy="10" r="1.3"/><circle cx="36" cy="51" r="1"/><circle cx="76" cy="38" r="1"/></svg>
                        <span class="u447-halo"><i></i><i></i><i></i></span>
                        <svg class="u447-cl" viewBox="0 0 136 68" aria-hidden="true"><g fill="#CFE7FF"><circle cx="34" cy="46" r="18"/><circle cx="58" cy="36" r="20"/><circle cx="86" cy="40" r="18"/><circle cx="110" cy="28" r="21"/><circle cx="132" cy="40" r="18"/></g><g fill="#FFFFFF"><circle cx="22" cy="60" r="16"/><circle cx="46" cy="52" r="18"/><circle cx="74" cy="56" r="18"/><circle cx="98" cy="46" r="19"/><circle cx="124" cy="54" r="19"/></g></svg>
                        <span class="u447-th"><svg viewBox="0 0 62 62" aria-hidden="true"><circle cx="22" cy="24" r="6.5"/><circle cx="40" cy="38" r="8"/><circle cx="39" cy="18" r="3.6"/></svg></span>
                    </button>
                </div>
            </div>
        </div>
    </div>
</header>

<main id="main-content" class="flex-1 w-full bg-surface">
    <sitemesh:write property="body"/>
</main>

<!-- Unified 1-Line Light Storefront Footer -->
<footer class="w-full tc-shell-bar border-t py-5 mt-auto">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex flex-col sm:flex-row items-center justify-between gap-3 text-xs text-on-surface-variant">
        <div class="flex items-center gap-2">
            <span class="font-headline font-bold text-on-surface" translate="no">TechCommerce<span class="tc-brand-dot">.</span></span>
            <span>© 2026 TechCommerce</span>
        </div>
        <div class="flex flex-wrap items-center justify-center gap-4">
            <a href="${ctx}/products" class="text-on-surface-variant hover:text-primary text-decoration-none">Sản phẩm</a>
            <a href="${ctx}/stores" class="text-on-surface-variant hover:text-primary text-decoration-none">Hệ thống chi nhánh</a>
            <a href="${ctx}/orders" class="text-on-surface-variant hover:text-primary text-decoration-none">Đổi trả 7 ngày</a>
            <a href="${ctx}/profile" class="text-on-surface-variant hover:text-primary text-decoration-none">Hỗ trợ</a>
        </div>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/assets/js/lucian-components.js?v=4.0"></script>
<script>
    (function () {
        function swapLayout(html) {
            const doc = new DOMParser().parseFromString(html, 'text/html');
            const newMain = doc.querySelector('main'), curMain = document.querySelector('main');
            if (newMain && curMain) curMain.innerHTML = newMain.innerHTML;
            const newHeader = doc.querySelector('header'), curHeader = document.querySelector('header');
            if (newHeader && curHeader) curHeader.innerHTML = newHeader.innerHTML;
            if (window.TechCommerceLucian) window.TechCommerceLucian.init(document);
        }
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
                    swapLayout(await res.text());
                } else {
                    location.assign(res.url);
                }
            } catch (_) {
                form.submit();
            } finally {
                if (btn) btn.disabled = false;
            }
        });
        document.addEventListener('click', async function (e) {
            const a = e.target.closest('a[href*="/stores/select"]');
            if (!a) return;
            e.preventDefault();
            try {
                const res = await fetch(a.href, { credentials: 'same-origin' });
                if (res.ok && new URL(res.url, location.origin).pathname === location.pathname) {
                    swapLayout(await res.text());
                } else {
                    location.assign(res.url);
                }
            } catch (_) {
                location.assign(a.href);
            }
        });
    })();
</script>
</body>
</html>
