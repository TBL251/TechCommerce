<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#F8FAFC">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%232563EB'/%3E%3Cpath d='M9 11h14v3h-5.5v10h-3V14H9z' fill='%23fff'/%3E%3Ccircle cx='23' cy='22' r='3' fill='%2314B8A6'/%3E%3C/svg%3E">
    <title><sitemesh:write property="title" default="TechCommerce - Thiết bị công nghệ chính hãng"/></title>
    <script src="${pageContext.request.contextPath}/assets/js/theme-init.js?v=1.0"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="preconnect" href="https://cdn.jsdelivr.net" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:ital,wght@0,400;0,500;0,600;0,700;1,400&family=JetBrains+Mono:wght@400;500;600&family=Public+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..24,400..600,0..1,0&icon_names=account_circle,add_circle,add_location_alt,add_shopping_cart,admin_panel_settings,arrow_back,arrow_forward,assignment_return,badge,bar_chart,bolt,call,category,chat,chat_bubble,check_circle,close,compare_arrows,computer,confirmation_number,delete,desktop_windows,devices,error,expand_more,favorite,forum,grid_view,group,headphones,hourglass_top,image,info,inventory_2,keyboard,laptop_mac,location_on,lock,lock_reset,logout,mail,mark_email_unread,memory,menu,mouse,notifications,open_in_new,package_2,payments,person,person_add,photo_camera,qr_code_2,receipt_long,refresh,router,schedule,shield_lock,shopping_cart,smartphone,speaker,sports_esports,star,storefront,tablet_mac,tune,verified_user,videocam,warning,watch&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/tailwind.min.css?v=6.1" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/main.css?v=6.2" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/lucian-tokens.css?v=6.0" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/lucian-components.css?v=6.4" rel="stylesheet">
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

<!-- Unified Storefront Header (Stitch Soft Sky & Mint + Requested Action Bar Buttons) -->
<header class="sticky top-0 left-0 right-0 w-full z-50 tc-shell-bar border-b">
    <nav aria-label="Điều hướng chính" class="h-16 max-w-7xl mx-auto px-1.5 sm:px-6 flex items-center justify-between gap-1 sm:gap-3">
        <!-- 1. Brand Icon + TechCommerce -->
        <div class="flex items-center gap-1 sm:gap-2.5 shrink-0 min-w-0">
            <a class="flex items-center gap-1 sm:gap-2 text-on-surface text-decoration-none hover:opacity-90 transition-opacity shrink-0"
               href="${ctx}/" translate="no" aria-label="Trang chủ TechCommerce">
                <span class="w-6 h-6 sm:w-8 sm:h-8 rounded-lg sm:rounded-xl bg-primary text-white inline-flex items-center justify-center shadow-sm shrink-0">
                    <span class="material-symbols-outlined text-[15px] sm:text-[19px]" aria-hidden="true">memory</span>
                </span>
                <span class="tc-brand-label text-[12px] sm:text-lg font-headline font-bold tracking-tight">TechCommerce<span class="tc-brand-dot">.</span></span>
            </a>

            <!-- 2. Nút Danh mục (Dropdown danh mục thật từ DB) -->
            <div class="dropdown hidden lg:block shrink-0">
                <button class="h-9 px-3 rounded-xl border border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low text-on-surface text-xs font-semibold inline-flex items-center gap-1.5 transition-colors"
                        type="button" data-bs-toggle="dropdown" aria-expanded="false">
                    <span class="material-symbols-outlined text-[17px] text-primary" aria-hidden="true">grid_view</span>
                    <span>Danh mục</span>
                    <span class="material-symbols-outlined text-[16px] text-on-surface-variant" aria-hidden="true">expand_more</span>
                </button>
                <ul class="dropdown-menu shadow-xl border rounded-xl py-2 mt-2" style="min-width: 240px;">
                    <c:forEach var="cat" items="${navCategories}">
                        <li>
                            <a class="dropdown-item flex items-center gap-2.5 px-3 py-2 text-xs font-medium"
                               href="${ctx}/products?category=${cat.slug}">
                                <span class="material-symbols-outlined text-[17px] text-primary"><c:out value="${cat.icon}"/></span>
                                <span><c:out value="${cat.name}"/></span>
                            </a>
                        </li>
                    </c:forEach>
                    <li><hr class="dropdown-divider my-1"></li>
                    <li>
                        <a class="dropdown-item flex items-center justify-between px-3 py-2 text-xs font-semibold text-primary" href="${ctx}/products">
                            <span>Tất cả sản phẩm</span>
                            <span class="material-symbols-outlined text-[15px]">arrow_forward</span>
                        </a>
                    </li>
                    <li>
                        <a class="dropdown-item flex items-center gap-2 px-3 py-2 text-xs" href="${ctx}/compare">
                            <span class="material-symbols-outlined text-[16px] text-secondary">compare_arrows</span>
                            <span>So sánh cấu hình</span>
                        </a>
                    </li>
                    <li>
                        <a class="dropdown-item flex items-center gap-2 px-3 py-2 text-xs" href="${ctx}/wishlist">
                            <span class="material-symbols-outlined text-[16px] text-primary">favorite</span>
                            <span>Danh sách yêu thích</span>
                        </a>
                    </li>
                    <li>
                        <a class="dropdown-item flex items-center gap-2 px-3 py-2 text-xs" href="${ctx}/orders">
                            <span class="material-symbols-outlined text-[16px] text-on-surface-variant">package_2</span>
                            <span>Đơn hàng &amp; Đổi trả</span>
                        </a>
                    </li>
                </ul>
            </div>

            <!-- 3. Nút Chọn Chi nhánh / Khu vực (Hà Nội v) -->
            <div class="dropdown shrink-0">
                <button class="h-8 sm:h-9 px-1.5 sm:px-3 rounded-xl border border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low text-on-surface text-[11px] sm:text-xs font-semibold inline-flex items-center gap-1 sm:gap-1.5 transition-colors"
                        type="button" data-bs-toggle="dropdown" aria-expanded="false">
                    <span class="material-symbols-outlined text-[15px] sm:text-[16px] text-secondary shrink-0" aria-hidden="true">location_on</span>
                    <span class="tc-store-label truncate max-w-[64px] sm:max-w-[115px]">
                        <c:choose>
                            <c:when test="${not empty currentStore}">
                                <c:out value="${currentStore.city}"/>
                            </c:when>
                            <c:otherwise>Toàn hệ thống</c:otherwise>
                        </c:choose>
                    </span>
                    <span class="sr-only">Chọn chi nhánh mua sắm</span>
                    <span class="hidden sm:inline material-symbols-outlined text-[15px] text-on-surface-variant" aria-hidden="true">expand_more</span>
                </button>
                <ul class="dropdown-menu shadow-xl border rounded-xl py-2 mt-2" style="min-width: 270px;">
                    <li>
                        <a class="dropdown-item flex items-center justify-between gap-3 px-3 py-2 text-xs font-medium ${empty currentStore ? 'active' : ''}"
                           href="${ctx}/stores/select?code=ALL">
                            <span>Toàn hệ thống</span>
                            <span class="font-mono text-[11px] opacity-75 shrink-0">ALL</span>
                        </a>
                    </li>
                    <c:forEach var="storeItem" items="${activeStores}">
                        <li>
                            <a class="dropdown-item flex items-center justify-between gap-3 px-3 py-2 text-xs font-medium ${not empty currentStore and currentStore.id == storeItem.id ? 'active' : ''}"
                               href="${ctx}/stores/select?storeId=${storeItem.id}">
                                <span><c:out value="${storeItem.city}"/> (<c:out value="${storeItem.name}"/>)</span>
                                <span class="font-mono text-[11px] opacity-75 shrink-0"><c:out value="${storeItem.code}"/></span>
                            </a>
                        </li>
                    </c:forEach>
                    <li><hr class="dropdown-divider my-1"></li>
                    <li>
                        <a class="dropdown-item flex items-center justify-between px-3 py-2 text-xs font-semibold text-primary" href="${ctx}/stores">
                            <span>Hệ thống chi nhánh</span>
                            <span class="material-symbols-outlined text-[15px]">arrow_forward</span>
                        </a>
                    </li>
                </ul>
            </div>
        </div>

        <!-- 4. Thanh tìm kiếm bo tròn ("Bạn muốn mua gì hôm nay?" + Lucian #429 live DB suggest) -->
        <!-- Lucian UX/UI Prompt #429 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#429 -->
        <form class="hidden lg:block flex-1 min-w-[200px] max-w-md my-0" action="${ctx}/products" method="get" role="search">
            <div class="ux u429" data-context-path="${ctx}">
                <div class="u429-w">
                    <label class="u429-f">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6.5"/><path d="m20 20-4.2-4.2"/></svg>
                        <input id="search-input" name="q" class="u429-in" type="text" role="combobox"
                               aria-expanded="false" aria-autocomplete="list" aria-label="Bạn muốn mua gì hôm nay?"
                               placeholder="Bạn muốn mua gì hôm nay?" value="<c:out value='${param.q}'/>"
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

        <!-- 5. Giỏ hàng + Đăng nhập / Tài khoản + Lucian #447 Sáng/Tối -->
        <div class="flex items-center gap-1 sm:gap-2.5 shrink-0">
            <a class="inline-flex items-center gap-0.5 sm:gap-1 px-1 sm:px-2.5 py-1.5 sm:py-2 rounded-xl text-xs font-semibold text-decoration-none transition-colors ${fn:startsWith(reqUri, ctx += '/cart') ? 'text-primary bg-primary-fixed' : 'text-on-surface hover:bg-surface-container-low'}"
               href="${ctx}/cart">
                <span class="hidden xl:inline">Giỏ hàng</span>
                <span class="sr-only xl:hidden">Giỏ hàng</span>
                <span class="relative inline-flex items-center">
                    <span class="material-symbols-outlined text-[19px] sm:text-[20px]" aria-hidden="true">shopping_cart</span>
                    <span id="cart-badge" class="ml-0.5 sm:ml-1 inline-flex items-center justify-center min-w-[18px] h-[18px] px-1 rounded-full bg-primary text-white font-mono text-[10px] font-bold">
                        <c:out value="${not empty cartCount ? cartCount : 0}"/>
                    </span>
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
                    <div id="tc-notification-root"
                         data-ctx="${ctx}"
                         data-user-id="${currentUser.id}"
                         data-role="${currentUser.role}"
                         data-store-id="${currentUser.storeId}"
                         class="dropdown">
                        <button class="h-8 sm:h-9 px-2 rounded-xl border border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low text-on-surface inline-flex items-center gap-1 transition-colors relative"
                                type="button" data-bs-toggle="dropdown" aria-expanded="false" aria-label="Thông báo">
                            <span class="relative inline-flex">
                                <span class="material-symbols-outlined text-[19px]">notifications</span>
                                <span id="tc-notif-dot" class="hidden absolute -top-0.5 -right-0.5 w-2 h-2 rounded-full bg-secondary"></span>
                            </span>
                            <span id="tc-notif-badge"
                                  class="hidden inline-flex items-center justify-center min-w-[18px] h-[18px] px-1 rounded-full bg-primary text-white font-mono text-[10px] font-bold">0</span>
                        </button>
                        <div class="dropdown-menu dropdown-menu-end shadow-xl border rounded-2xl p-0 mt-2 overflow-hidden" style="width: 340px;">
                            <div class="px-4 py-3 border-b border-surface-container flex items-center justify-between">
                                <div class="flex items-center gap-2">
                                    <span class="text-xs font-semibold text-on-surface">Thông báo</span>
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
                                <a href="${ctx}/orders" class="text-xs font-semibold text-primary hover:underline text-decoration-none">Xem đơn hàng của tôi</a>
                            </div>
                        </div>
                    </div>

                    <div class="dropdown">
                        <button class="h-8 sm:h-9 px-2 sm:px-3 rounded-xl border border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low text-on-surface text-xs font-semibold inline-flex items-center gap-1.5 transition-colors"
                                type="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <span class="hidden sm:inline truncate max-w-[100px]"><c:out value="${currentUser.fullName}"/></span>
                            <span class="material-symbols-outlined text-[19px] text-primary">account_circle</span>
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end shadow-xl border rounded-xl mt-2 py-2" style="min-width: 230px;">
                            <li class="px-3 py-2 border-b border-surface-container">
                                <div class="font-semibold text-xs text-on-surface"><c:out value="${currentUser.fullName}"/></div>
                                <div class="text-on-surface-variant font-mono text-[11px] truncate"><c:out value="${currentUser.email}"/></div>
                            </li>
                            <c:if test="${currentUser.role == 'ADMIN' || currentUser.role == 'STAFF'}">
                                <li>
                                    <a class="dropdown-item flex items-center gap-2 py-2 text-xs font-semibold text-primary"
                                       href="${ctx}/admin/dashboard">
                                        <span class="material-symbols-outlined text-[18px]">admin_panel_settings</span>
                                        <span>Trung tâm quản trị</span>
                                    </a>
                                </li>
                                <li><hr class="dropdown-divider my-1"></li>
                            </c:if>
                            <li><a class="dropdown-item flex items-center gap-2 py-2 text-xs" href="${ctx}/profile"><span class="material-symbols-outlined text-[18px]">badge</span><span>Hồ sơ &amp; Sổ địa chỉ</span></a></li>
                            <li><a class="dropdown-item flex items-center gap-2 py-2 text-xs" href="${ctx}/orders"><span class="material-symbols-outlined text-[18px]">package_2</span><span>Đơn hàng của tôi</span></a></li>
                            <li><a class="dropdown-item flex items-center gap-2 py-2 text-xs" href="${ctx}/wishlist"><span class="material-symbols-outlined text-[18px]">favorite</span><span>Sản phẩm yêu thích</span></a></li>
                            <li><hr class="dropdown-divider my-1"></li>
                            <li>
                                <form action="${ctx}/auth/logout" method="post" class="px-2 py-1">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <button type="submit" class="w-full px-2.5 py-1.5 rounded-lg text-xs font-medium text-error hover:bg-error-container flex items-center gap-2 border-0 bg-transparent">
                                        <span class="material-symbols-outlined text-[18px]">logout</span><span>Đăng xuất</span>
                                    </button>
                                </form>
                            </li>
                        </ul>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/auth/login"
                       aria-label="Đăng nhập"
                       class="h-8 sm:h-9 px-2 sm:px-3.5 rounded-xl border border-outline-variant bg-surface-container-lowest hover:border-primary hover:text-primary text-on-surface text-xs font-semibold inline-flex items-center gap-1.5 text-decoration-none transition-colors shrink-0">
                        <span class="hidden sm:inline">Đăng nhập</span>
                        <span class="material-symbols-outlined text-[18px] text-primary">account_circle</span>
                    </a>
                </c:otherwise>
            </c:choose>

            <!-- Mobile Drawer Toggle -->
            <button type="button"
                    data-toggle-hidden="mobile-nav-drawer"
                    aria-label="Mở menu điều hướng"
                    class="lg:hidden inline-flex items-center justify-center w-8 h-8 sm:w-9 sm:h-9 rounded-xl border border-outline-variant bg-surface-container-lowest text-on-surface shrink-0">
                <span class="material-symbols-outlined text-[19px]" aria-hidden="true">menu</span>
            </button>
        </div>
    </nav>

    <!-- Mobile Responsive Drawer -->
    <div id="mobile-nav-drawer" class="hidden lg:hidden border-t border-surface-container-high tc-shell-bar px-4 py-3 space-y-3">
        <form class="my-0" action="${ctx}/products" method="get" role="search">
            <div class="ux u429" data-context-path="${ctx}">
                <div class="u429-w">
                    <label class="u429-f">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6.5"/><path d="m20 20-4.2-4.2"/></svg>
                        <input name="q" class="u429-in" type="text" role="combobox" aria-expanded="false" aria-autocomplete="list"
                               aria-label="Bạn muốn mua gì hôm nay?" placeholder="Bạn muốn mua gì hôm nay?" value="<c:out value='${param.q}'/>" autocomplete="off">
                    </label>
                    <div class="u429-dd"><i class="u429-pill" aria-hidden="true"></i><div class="u429-lb" role="listbox"></div></div>
                </div>
                <p class="u429-live" role="status"></p>
            </div>
        </form>
        <div class="grid grid-cols-2 gap-2 text-xs font-medium">
            <a href="${ctx}/products" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Tất cả sản phẩm</a>
            <a href="${ctx}/stores" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Hệ thống chi nhánh</a>
            <a href="${ctx}/compare" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">So sánh cấu hình</a>
            <a href="${ctx}/wishlist" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Yêu thích</a>
            <a href="${ctx}/orders" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Đơn hàng của tôi</a>
            <a href="${ctx}/profile" class="px-3 py-2 rounded-lg bg-surface-container-low text-on-surface text-decoration-none">Hồ sơ cá nhân</a>
        </div>
        <div class="sm:hidden flex items-center justify-between pt-2 border-t border-surface-container text-xs font-medium text-on-surface-variant">
            <span>Giao diện Sáng / Tối</span>
            <div class="ux u447"><div class="u447-stage"><button type="button" class="u447-b" role="switch" aria-checked="false" aria-label="Chuyển sáng tối di động"><span class="u447-sky"></span><span class="u447-ngt"></span><svg class="u447-sr" viewBox="0 0 90 58" aria-hidden="true"><circle cx="7" cy="31" r="1.3"/><circle cx="50" cy="42" r="1.1"/></svg><span class="u447-halo"><i></i><i></i><i></i></span><svg class="u447-cl" viewBox="0 0 136 68" aria-hidden="true"><g fill="#FFFFFF"><circle cx="46" cy="52" r="18"/><circle cx="98" cy="46" r="19"/></g></svg><span class="u447-th"><svg viewBox="0 0 62 62" aria-hidden="true"><circle cx="22" cy="24" r="6.5"/></svg></span></button></div></div>
        </div>
    </div>
</header>

<main id="main-content" class="flex-1 w-full bg-surface overflow-x-clip">
    <c:if test="${not empty message || not empty error}">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 pt-4">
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

<!-- Unified 1-Line Stitch Storefront Footer -->
<footer class="w-full tc-shell-bar border-t py-5 pb-20 sm:pb-6 mt-auto">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 pr-20 sm:pr-24 flex flex-col sm:flex-row items-center justify-between gap-3 text-xs text-on-surface-variant">
        <div class="flex items-center gap-2">
            <span class="font-headline font-bold text-on-surface" translate="no">TechCommerce<span class="tc-brand-dot">.</span></span>
            <span>© 2026 TechCommerce</span>
        </div>
        <nav aria-label="Điều hướng chân trang" class="flex flex-wrap items-center justify-center gap-4">
            <a href="${ctx}/products" class="min-h-[28px] inline-flex items-center text-on-surface-variant hover:text-primary text-decoration-none">Sản phẩm</a>
            <a href="${ctx}/stores" class="min-h-[28px] inline-flex items-center text-on-surface-variant hover:text-primary text-decoration-none">Hệ thống chi nhánh</a>
            <a href="${ctx}/orders" class="min-h-[28px] inline-flex items-center text-on-surface-variant hover:text-primary text-decoration-none">Đổi trả 7 ngày</a>
            <a href="${ctx}/support" class="min-h-[28px] inline-flex items-center text-on-surface-variant hover:text-primary text-decoration-none">Hỗ trợ</a>
        </nav>
    </div>
</footer>

<!-- Lucian UX/UI Prompt #450 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#450 -->
<div class="ux u450"
     data-ctx="${ctx}"
     data-authenticated="${not empty currentUser}"
     data-user-id="${not empty currentUser ? currentUser.id : ''}"
     data-store-id="${not empty currentStore ? currentStore.id : ''}"
     data-store-code="${not empty currentStore ? currentStore.code : 'HN-01'}">
    <button type="button" class="u450-top is-hide" aria-label="Lên đầu trang">
        <svg class="rg" viewBox="0 0 44 44" aria-hidden="true"><circle class="tr" cx="22" cy="22" r="19.5"/><circle class="pr" cx="22" cy="22" r="19.5"/></svg>
        <svg class="ar" viewBox="0 0 18 18" aria-hidden="true"><path d="M9 14.5V4M4.5 8 9 3.5 13.5 8"/></svg>
    </button>
    <div class="u450-fab">
        <button type="button" class="u450-open" aria-label="Mở hỗ trợ khách hàng" aria-expanded="false">
            <svg viewBox="0 0 26 26" aria-hidden="true"><path d="M13 3.5c5.8 0 10.5 3.9 10.5 8.8s-4.7 8.8-10.5 8.8c-1.2 0-2.4-.2-3.5-.5L4.6 22.4l1.3-4.3C4 16.5 2.5 14.5 2.5 12.3 2.5 7.4 7.2 3.5 13 3.5z"/><circle cx="8.6" cy="12.4" r="1.4"/><circle cx="13" cy="12.4" r="1.4"/><circle cx="17.4" cy="12.4" r="1.4"/></svg>
        </button>
        <div class="u450-p" role="dialog" aria-label="Hỗ trợ TechCommerce">
            <div class="u450-hd" style="--i:0">
                <span class="u450-av" aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M4 11V9.5a6 6 0 0 1 12 0V11"/><rect x="2.6" y="10.2" width="3.4" height="5" rx="1.4"/><rect x="14" y="10.2" width="3.4" height="5" rx="1.4"/><path d="M15.7 15.2c0 1.6-1.6 2.6-4.2 2.6"/></svg></span>
                <div><b class="u450-title">Trợ lý AI TechCommerce</b><span class="u450-sub">Trả lời tự động 24/7 · Hỗ trợ chi nhánh</span></div>
                <button type="button" class="u450-x" aria-label="Đóng hộp hỗ trợ"><svg viewBox="0 0 14 14" aria-hidden="true"><path d="M3 3l8 8M11 3l-8 8"/></svg></button>
            </div>
            <div class="u450-modes" role="tablist" aria-label="Chế độ trò chuyện" style="--i:0">
                <button type="button" class="u450-mode is-active" role="tab" aria-selected="true" data-chat-mode="ai">Trợ lý AI</button>
                <button type="button" class="u450-mode" role="tab" aria-selected="false" data-chat-mode="staff">Chat với nhân viên chi nhánh</button>
            </div>
            <div class="u450-branch-bar" hidden style="--i:0">
                <label for="u450-branch-select" class="u450-branch-lab">Chi nhánh:</label>
                <select id="u450-branch-select" class="u450-branch-select" aria-label="Chọn chi nhánh trò chuyện">
                    <c:forEach var="st" items="${activeStores}" varStatus="stLoop">
                        <option value="${st.id}" data-code="<c:out value='${st.code}'/>"
                                ${(not empty currentStore and currentStore.id == st.id) || (empty currentStore and stLoop.first) ? 'selected' : ''}>
                            <c:out value="${st.code}"/> · <c:out value="${st.city}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="u450-msgs" style="--i:1">
                <p class="u450-bb is-ai"><span class="u450-role">Trợ lý AI</span>Xin chào! Bạn cần kiểm tra giá bán, tồn kho chi nhánh, mã giảm giá hay chính sách đổi trả? Nhắn câu hỏi ngay bên dưới để mình trả lời tức thì.</p>
                <div class="u450-chips">
                    <button type="button" class="u450-chip" data-prompt="MacBook Pro 14 M4 còn hàng không?">MacBook Pro 14 M4 còn hàng?</button>
                    <button type="button" class="u450-chip" data-prompt="Hiện có mã giảm giá nào?">Mã giảm giá hiện có</button>
                    <button type="button" class="u450-chip" data-prompt="Chính sách đổi trả 7 ngày như thế nào?">Đổi trả 7 ngày</button>
                </div>
                <div class="u450-links">
                    <a href="${ctx}/stores">Chi nhánh gần nhất</a>
                    <a href="${ctx}/orders">Theo dõi đơn hàng</a>
                </div>
            </div>
            <form class="u450-f" style="--i:2">
                <input class="u450-in" type="text" aria-label="Nội dung cần hỗ trợ" placeholder="Hỏi AI về sản phẩm, tồn kho, đơn hàng…" autocomplete="off">
                <button type="submit" class="u450-sd" aria-label="Gửi"><svg viewBox="0 0 16 16" aria-hidden="true"><path d="M8 13V3.5M3.8 7.4 8 3.2l4.2 4.2"/></svg></button>
            </form>
        </div>
    </div>
</div>

<!-- Floating Compare Tray (CellphoneS-style bottom bar) -->
<c:set var="reqPath" value="${pageContext.request.requestURI}"/>
<c:set var="hideCompareTray" value="${fn:endsWith(reqPath, '/compare') or fn:endsWith(reqPath, '/wishlist')}"/>
<div id="tc-compare-bar" class="tc-compare-bar" data-ctx="${ctx}" data-category-id="${compareCategoryId}" data-category-name="<c:out value='${compareCategoryName}'/>"
     ${empty compareBarItems or hideCompareTray ? 'hidden' : ''}>
    <div id="tc-compare-bar-items" class="tc-compare-bar-items">
        <c:forEach var="ci" items="${compareBarItems}">
            <div class="tc-compare-slot" data-product-id="${ci.id}">
                <button type="button" class="tc-compare-slot-remove js-compare-bar-remove" data-product-id="${ci.id}"
                        aria-label="Bỏ so sánh <c:out value='${ci.name}'/>" title="Bỏ so sánh">×</button>
                <a href="${ctx}/products/${ci.slug}" class="tc-compare-slot-link">
                    <img src="<c:out value='${ci.imageUrl}'/>" alt="<c:out value='${ci.name}'/>" width="44" height="44" loading="lazy"/>
                    <span><c:out value="${ci.name}"/></span>
                </a>
            </div>
        </c:forEach>
    </div>
    <div class="tc-compare-bar-actions">
        <div class="tc-compare-bar-meta">
            <span id="tc-compare-bar-count">Đã chọn ${fn:length(compareBarItems)} sản phẩm</span>
            <span id="tc-compare-bar-cat" class="tc-compare-bar-cat" ${empty compareCategoryName ? 'hidden' : ''}>Cùng loại: <c:out value="${compareCategoryName}"/></span>
        </div>
        <div class="tc-compare-bar-btns">
            <button type="button" id="tc-compare-bar-collapse" class="tc-compare-btn-ghost">Thu gọn</button>
            <a href="${ctx}/compare" id="tc-compare-bar-go" class="tc-compare-btn-primary">So sánh</a>
        </div>
    </div>
    <p id="tc-compare-bar-notice" class="tc-compare-bar-notice" role="status" hidden></p>
</div>
<button type="button" id="tc-compare-pill" class="tc-compare-pill" hidden aria-label="Mở thanh so sánh sản phẩm">
    <span class="material-symbols-outlined text-[18px]" aria-hidden="true">compare_arrows</span>
    <span id="tc-compare-pill-label">So sánh (${fn:length(compareBarItems)})</span>
</button>

<!-- Lucian UX/UI Prompt #436 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#436 -->
<div id="ux-confirm-backdrop" class="u436-backdrop" hidden>
    <div class="ux u436">
        <div class="u436-d" role="alertdialog" aria-modal="true" tabindex="-1">
            <div class="u436-ic" aria-hidden="true"></div>
            <p class="u436-title">Xác nhận xóa?</p>
            <p class="u436-desc">Hành động này không thể hoàn tác.</p>
            <div class="u436-bs">
                <button type="button" class="u436-no">Hủy</button>
                <button type="button" class="u436-ok">Xóa</button>
            </div>
        </div>
        <p class="u436-live" role="status"></p>
    </div>
</div>

<script defer src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script defer src="${ctx}/assets/js/lucian-components.js?v=7.1"></script>
<script defer src="${ctx}/assets/js/tc-motion.js?v=1.1"></script>
<script defer src="${ctx}/assets/js/tc-pages.js?v=1.2"></script>
<c:if test="${not empty currentUser}">
    <script defer src="https://cdn.jsdelivr.net/npm/stompjs@2.3.3/lib/stomp.min.js"></script>
    <script defer src="${ctx}/assets/js/notifications.js?v=1.1"></script>
    <script defer src="${ctx}/assets/js/chat-realtime.js?v=1.3"></script>
</c:if>
</body>
</html>
