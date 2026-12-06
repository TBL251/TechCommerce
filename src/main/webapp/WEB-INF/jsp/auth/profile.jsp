<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Hồ sơ cá nhân &amp; Sổ địa chỉ - TechCommerce</title>
</head>
<body>
<div class="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6 sm:py-8 space-y-6">
    <!-- Soft Sky-to-Mint Profile Summary Banner -->
    <section class="w-full rounded-2xl tc-soft-hero overflow-hidden">
        <div class="p-5 sm:p-6 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
            <div class="flex items-center gap-4">
                <div class="w-14 h-14 rounded-2xl bg-primary-container flex items-center justify-center text-white shadow-sm shrink-0">
                    <span class="material-symbols-outlined text-2xl">person</span>
                </div>
                <div>
                    <div class="flex flex-wrap items-center gap-2">
                        <h1 class="text-lg sm:text-xl font-headline font-bold text-on-surface mb-0"><c:out value="${user.fullName}"/></h1>
                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-[11px] font-semibold tc-branch-chip">
                            <c:out value="${user.role}"/>
                        </span>
                        <span class="inline-flex items-center px-2 py-0.5 rounded-full text-[11px] font-mono bg-surface-container-lowest text-on-surface-variant border border-surface-container-high">
                            <c:out value="${not empty user.authProvider ? user.authProvider : 'LOCAL'}"/>
                        </span>
                    </div>
                    <p class="font-mono text-xs text-primary font-medium mb-0 mt-1"><c:out value="${user.email}"/></p>
                </div>
            </div>
        </div>
    </section>

    <!-- Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072 -->
    <c:if test="${not empty error || not empty message}">
        <div class="ux u072">
            <ul class="u072-list">
                <c:if test="${not empty error}">
                    <li class="u072-it">
                        <div>
                            <div class="u072-a" role="alert" style="--c:var(--ux-danger)">
                                <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 4.5v4M8 11.2h.01"/></svg></span>
                                <div class="u072-tx"><b>Không thể cập nhật</b><p><c:out value="${error}"/></p></div>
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
                                <div class="u072-tx"><b>Đã lưu thay đổi</b><p><c:out value="${message}"/></p></div>
                                <button class="u072-x" type="button" aria-label="Đóng thông báo"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button>
                            </div>
                        </div>
                    </li>
                </c:if>
            </ul>
        </div>
    </c:if>

    <!-- 12-Column Two-Panel Workspace -->
    <div class="grid grid-cols-12 gap-6">
        <!-- LEFT COLUMN (5 cols) -->
        <div class="col-span-12 lg:col-span-5 space-y-6">
            <!-- Card 1: Thông tin tài khoản -->
            <div class="bg-surface-container-lowest rounded-2xl shadow-sm border border-surface-container-high p-5 sm:p-6 space-y-5">
                <div class="flex items-center gap-2.5">
                    <div class="w-8 h-8 rounded-lg bg-primary-fixed flex items-center justify-center text-primary">
                        <span class="material-symbols-outlined text-lg">badge</span>
                    </div>
                    <h2 class="text-base font-headline font-bold text-on-surface mb-0">Thông tin tài khoản</h2>
                </div>

                <form action="${pageContext.request.contextPath}/profile/update" method="post" class="space-y-4">
                    <c:if test="${not empty _csrf}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    </c:if>
                    <div>
                        <label class="block text-xs font-semibold text-on-surface mb-1.5" for="profileEmail">Email đăng nhập</label>
                        <div class="relative">
                            <input id="profileEmail" type="email" readonly value="<c:out value='${user.email}'/>"
                                   class="w-full h-11 px-3.5 pr-10 rounded-xl bg-surface-container-low text-on-surface-variant font-mono text-xs cursor-not-allowed outline-none border-0"/>
                            <span class="material-symbols-outlined absolute right-3 top-3 text-outline text-lg">lock</span>
                        </div>
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-on-surface mb-1.5" for="fullName">Họ và tên</label>
                        <input id="fullName" name="fullName" type="text" required autocomplete="name"
                               value="<c:out value='${user.fullName}'/>"
                               class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-on-surface mb-1.5" for="phone">Số điện thoại</label>
                        <input id="phone" name="phone" type="tel" autocomplete="tel" inputmode="tel"
                               value="<c:out value='${user.phone}'/>" placeholder="0901234567"
                               class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface font-mono text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                    </div>
                    <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
                    <div class="ux u438" data-busy-text="Đang lưu hồ sơ…">
                        <button type="submit" class="u438-b" data-s="idle">
                            <span class="u438-l"><span class="material-symbols-outlined text-base">check_circle</span><span>Lưu thông tin hồ sơ</span></span>
                            <i class="u438-sp" aria-hidden="true"></i>
                            <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-9.5"/></svg>
                            <i class="u438-ring" aria-hidden="true"></i>
                        </button>
                        <p class="u438-live" role="status"></p>
                    </div>
                </form>
            </div>

            <!-- Card 2: Bảo mật & Mật khẩu (Lucian #036) -->
            <div class="bg-surface-container-lowest rounded-2xl shadow-sm border border-surface-container-high p-5 sm:p-6 space-y-5">
                <div class="flex items-center gap-2.5">
                    <div class="w-8 h-8 rounded-lg tc-mint-pill flex items-center justify-center">
                        <span class="material-symbols-outlined text-lg">shield_lock</span>
                    </div>
                    <h2 class="text-base font-headline font-bold text-on-surface mb-0">
                        <c:choose>
                            <c:when test="${not empty user.passwordHash}">Đổi mật khẩu</c:when>
                            <c:otherwise>Thiết lập mật khẩu</c:otherwise>
                        </c:choose>
                    </h2>
                </div>

                <form action="${pageContext.request.contextPath}/profile/change-password" method="post" class="space-y-4">
                    <c:if test="${not empty _csrf}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    </c:if>
                    <c:if test="${not empty user.passwordHash}">
                        <div>
                            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="currentPassword">Mật khẩu hiện tại</label>
                            <input id="currentPassword" name="currentPassword" type="password" required autocomplete="current-password"
                                   placeholder="••••••••••••"
                                   class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                        </div>
                    </c:if>

                    <!-- Lucian UX/UI Prompt #036 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#036 -->
                    <div class="ux u036">
                        <label class="u036-lab" for="newPassword">Mật khẩu mới</label>
                        <div class="u036-box">
                            <input id="newPassword" name="newPassword" class="u036-in" type="password" minlength="8" required
                                   autocomplete="new-password" placeholder="Tối thiểu 8 ký tự" aria-describedby="profile-pwd-rules">
                            <button class="u036-eye" type="button" aria-label="Hiện mật khẩu" aria-pressed="false">
                                <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <g class="u036-lid"><path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/></g>
                                    <circle class="u036-pupil" cx="12" cy="12" r="3"/>
                                    <path class="u036-slash" d="M4 4l16 16"/>
                                </svg>
                            </button>
                        </div>
                        <div class="u036-meter" aria-hidden="true"><i></i><i></i><i></i><i></i></div>
                        <p class="u036-lv"><span>Độ mạnh</span><b class="u036-word" aria-live="polite"></b></p>
                        <ul id="profile-pwd-rules" class="u036-rules">
                            <li class="u036-r" data-r="len"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Từ 8 ký tự</li>
                            <li class="u036-r" data-r="up"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Chữ in hoa</li>
                            <li class="u036-r" data-r="num"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Có chữ số</li>
                            <li class="u036-r" data-r="sym"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Ký tự đặc biệt</li>
                        </ul>
                    </div>

                    <div>
                        <label class="block text-xs font-semibold text-on-surface mb-1.5" for="confirmPassword">Xác nhận mật khẩu mới</label>
                        <input id="confirmPassword" name="confirmPassword" type="password" minlength="8" required autocomplete="new-password"
                               placeholder="Nhập lại mật khẩu mới"
                               class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                    </div>
                    <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
                    <div class="ux u438 is-mint" data-busy-text="Đang cập nhật mật khẩu…">
                        <button type="submit" class="u438-b" data-s="idle">
                            <span class="u438-l"><span class="material-symbols-outlined text-base">lock_reset</span><span>Cập nhật mật khẩu</span></span>
                            <i class="u438-sp" aria-hidden="true"></i>
                            <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-9.5"/></svg>
                            <i class="u438-ring" aria-hidden="true"></i>
                        </button>
                        <p class="u438-live" role="status"></p>
                    </div>
                </form>
            </div>
        </div>

        <!-- RIGHT COLUMN (7 cols) -->
        <div class="col-span-12 lg:col-span-7 space-y-6">
            <!-- Card 3: Sổ địa chỉ nhận hàng -->
            <div class="bg-surface-container-lowest rounded-2xl shadow-sm border border-surface-container-high p-5 sm:p-6 space-y-5">
                <div class="flex items-center justify-between gap-2">
                    <div class="flex items-center gap-2.5">
                        <div class="w-8 h-8 rounded-lg tc-mint-pill flex items-center justify-center">
                            <span class="material-symbols-outlined text-lg">location_on</span>
                        </div>
                        <h2 class="text-base font-headline font-bold text-on-surface mb-0">Sổ địa chỉ nhận hàng</h2>
                    </div>
                    <span class="text-xs font-mono px-2.5 py-1 rounded-full bg-surface-container-low font-medium text-on-surface-variant">
                        Tối đa 5 địa chỉ
                    </span>
                </div>

                <c:choose>
                    <c:when test="${empty addresses}">
                        <!-- Lucian UX/UI Prompt #440 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#440 -->
                        <div class="ux u440 rounded-xl bg-surface-container-low">
                            <div class="u440-ill" aria-hidden="true">
                                <svg class="u440-il" viewBox="0 0 160 120">
                                    <ellipse class="sh" cx="80" cy="116" rx="50" ry="5"/>
                                    <path class="sp" d="M138 22l1.8 4.4 4.4 1.8-4.4 1.8-1.8 4.4-1.8-4.4-4.4-1.8 4.4-1.8z"/>
                                    <path class="sp" d="M20 40l1.4 3.4 3.4 1.4-3.4 1.4-1.4 3.4-1.4-3.4-3.4-1.4 3.4-1.4z"/>
                                    <path class="sp" d="M128 70l1 2.5 2.5 1-2.5 1-1 2.5-1-2.5-2.5-1 2.5-1z"/>
                                    <g class="fol">
                                        <path class="bk" d="M28 34a8 8 0 0 1 8-8h22a6 6 0 0 1 4.6 2.2l4.6 5.8H124a8 8 0 0 1 8 8v58a8 8 0 0 1-8 8H36a8 8 0 0 1-8-8z"/>
                                        <g class="doc"><rect class="p" x="50" y="24" width="60" height="58" rx="6"/><rect class="hd" x="57" y="31" width="20" height="5" rx="2.5"/><rect class="ln" x="57" y="42" width="44" height="3.5" rx="1.75"/><rect class="ln" x="57" y="50" width="36" height="3.5" rx="1.75"/></g>
                                        <path class="fr" d="M22 56a8 8 0 0 1 8-8h100a8 8 0 0 1 8 8.6l-4.4 44a8 8 0 0 1-8 7.4H34.4a8 8 0 0 1-8-7.4z"/>
                                        <path class="fh" d="M30 48h100a8 8 0 0 1 8 8.6l-.3 3H22.1l-.1-3.6A8 8 0 0 1 30 48z"/>
                                    </g>
                                </svg>
                                <span class="u440-burst"><i style="--a:-60deg;--c:var(--ux-warn)"></i><i style="--a:-25deg;--c:var(--ux-mint)"></i><i style="--a:10deg;--c:var(--ux-accent-2)"></i><i style="--a:45deg;--c:var(--ux-warn)"></i><i style="--a:-95deg;--c:var(--ux-accent)"></i><i style="--a:80deg;--c:var(--ux-mint)"></i></span>
                            </div>
                            <p class="u440-h">Chưa có địa chỉ nhận hàng</p>
                            <p class="u440-sub">Thêm địa chỉ giao hàng mặc định để thanh toán nhanh hơn.</p>
                            <button type="button" class="u440-go" data-focus-target="#recipientName">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
                                <span>Thêm địa chỉ đầu tiên</span>
                            </button>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="space-y-3">
                            <c:forEach var="addr" items="${addresses}">
                                <div class="p-4 rounded-xl bg-surface-container-low relative overflow-hidden flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                                    <c:if test="${addr.defaultAddress}">
                                        <div class="absolute left-0 top-0 bottom-0 w-1 bg-secondary"></div>
                                    </c:if>
                                    <div class="space-y-1">
                                        <div class="flex flex-wrap items-center gap-2">
                                            <span class="font-headline font-bold text-sm text-on-surface"><c:out value="${addr.recipientName}"/></span>
                                            <span class="font-mono text-xs text-on-surface-variant font-semibold"><c:out value="${addr.phone}"/></span>
                                            <c:if test="${addr.defaultAddress}">
                                                <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[11px] font-semibold tc-mint-pill">
                                                    <span class="material-symbols-outlined text-[13px]">check_circle</span>
                                                    Mặc định
                                                </span>
                                            </c:if>
                                        </div>
                                        <p class="text-xs text-on-surface-variant mb-0">
                                            <c:out value="${addr.addressLine}"/>, <strong class="text-on-surface"><c:out value="${addr.city}"/></strong>
                                        </p>
                                    </div>
                                    <div class="flex items-center gap-2 shrink-0">
                                        <c:if test="${not addr.defaultAddress}">
                                            <form action="${pageContext.request.contextPath}/profile/addresses/${addr.id}/default" method="post">
                                                <c:if test="${not empty _csrf}">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                                </c:if>
                                                <button type="submit"
                                                        class="px-3 py-1.5 rounded-lg bg-primary-fixed hover:bg-primary text-primary hover:text-white transition-all text-xs font-medium border-0">
                                                    Đặt mặc định
                                                </button>
                                            </form>
                                        </c:if>
                                        <form action="${pageContext.request.contextPath}/profile/addresses/${addr.id}/delete" method="post"
                                              data-ux-confirm-title="Xóa địa chỉ nhận hàng?"
                                              data-ux-confirm-body="Địa chỉ nhận hàng đã chọn sẽ bị xóa khỏi sổ địa chỉ của bạn. Thao tác này không thể hoàn tác."
                                              data-ux-confirm-ok="Xóa địa chỉ">
                                            <c:if test="${not empty _csrf}">
                                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                            </c:if>
                                            <button type="submit"
                                                    class="px-3 py-1.5 rounded-lg bg-error-container text-xs font-medium text-on-error-container hover:bg-error hover:text-white transition-colors flex items-center gap-1 border-0">
                                                <span class="material-symbols-outlined text-xs">delete</span>
                                                <span>Xóa</span>
                                            </button>
                                        </form>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Card 4: Thêm địa chỉ nhận hàng mới -->
            <div class="bg-surface-container-lowest rounded-2xl shadow-sm border border-surface-container-high p-5 sm:p-6 space-y-5">
                <div class="flex items-center gap-2.5">
                    <div class="w-8 h-8 rounded-lg bg-primary-fixed flex items-center justify-center text-primary">
                        <span class="material-symbols-outlined text-lg">add_location_alt</span>
                    </div>
                    <h2 class="text-base font-headline font-bold text-on-surface mb-0">Thêm địa chỉ nhận hàng mới</h2>
                </div>

                <form action="${pageContext.request.contextPath}/profile/addresses" method="post" class="space-y-4">
                    <c:if test="${not empty _csrf}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    </c:if>
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                        <div>
                            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="recipientName">Họ tên người nhận</label>
                            <input id="recipientName" name="recipientName" type="text" required autocomplete="name"
                                   placeholder="Nguyễn Văn A"
                                   class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                        </div>
                        <div>
                            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="addrPhone">Số điện thoại nhận hàng</label>
                            <input id="addrPhone" name="phone" type="tel" required autocomplete="tel" inputmode="tel"
                                   placeholder="0901234567"
                                   class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface font-mono text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                        </div>
                    </div>
                    <div class="grid grid-cols-1 sm:grid-cols-12 gap-4">
                        <div class="sm:col-span-8">
                            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="addressLine">Địa chỉ chi tiết</label>
                            <input id="addressLine" name="addressLine" type="text" required autocomplete="street-address"
                                   placeholder="Số nhà, đường, phường/xã, quận/huyện"
                                   class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                        </div>
                        <div class="sm:col-span-4">
                            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="city">Tỉnh / Thành phố</label>
                            <input id="city" name="city" type="text" required autocomplete="address-level1"
                                   placeholder="Hà Nội"
                                   class="w-full h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface text-sm focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] outline-none transition-all border-0"/>
                        </div>
                    </div>
                    <!-- Lucian UX/UI Prompt #433 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#433 -->
                    <div class="ux u433">
                        <label class="u433-row">
                            <input id="defaultAddress" name="defaultAddress" value="true" type="checkbox" class="u433-in"/>
                            <span class="u433-cb" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="m5.5 12.5 4 4 9-9.5"/></svg></span>
                            <span>Đặt làm địa chỉ nhận hàng mặc định</span>
                        </label>
                    </div>
                    <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
                    <div class="ux u438 is-inline" data-busy-text="Đang lưu địa chỉ…">
                        <button type="submit" class="u438-b" data-s="idle">
                            <span class="u438-l"><span class="material-symbols-outlined text-base">add_circle</span><span>Lưu vào sổ địa chỉ</span></span>
                            <i class="u438-sp" aria-hidden="true"></i>
                            <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-9.5"/></svg>
                            <i class="u438-ring" aria-hidden="true"></i>
                        </button>
                        <p class="u438-live" role="status"></p>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
</body>
</html>
