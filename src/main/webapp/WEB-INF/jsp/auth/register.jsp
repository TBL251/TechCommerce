<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đăng ký tài khoản - TechCommerce</title>
</head>
<body>
<div class="relative">
    <!-- Step 1 Progress Bar -->
    <div class="flex flex-col gap-2 mb-5">
        <div class="flex items-center justify-between text-xs font-label">
            <span class="font-bold uppercase tracking-wider text-primary flex items-center gap-1.5">
                <span class="w-5 h-5 rounded-full bg-primary-container text-white flex items-center justify-center text-[11px] font-mono">1</span>
                Thông tin tài khoản
            </span>
            <span class="text-on-surface-variant flex items-center gap-1">
                <span>Bước 2: OTP Email</span>
                <span class="material-symbols-outlined text-[14px]">arrow_forward</span>
            </span>
        </div>
        <div class="w-full h-1.5 bg-surface-container rounded-full overflow-hidden">
            <div class="w-1/2 h-full bg-primary-container rounded-full"></div>
        </div>
    </div>

    <div class="mb-5">
        <h1 class="text-xl sm:text-2xl font-headline font-bold tracking-tight text-on-surface mb-1">Tạo tài khoản mới</h1>
        <p class="text-xs text-on-surface-variant mb-0">Điền thông tin để nhận mã OTP 6 chữ số xác thực qua email</p>
    </div>

    <!-- Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072 -->
    <c:if test="${not empty error}">
        <div class="ux u072 mb-3">
            <ul class="u072-list">
                <li class="u072-it">
                    <div>
                        <div class="u072-a" role="alert" style="--c:var(--ux-danger)">
                            <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 4.5v4M8 11.2h.01"/></svg></span>
                            <div class="u072-tx"><b>Không thể đăng ký</b><p><c:out value="${error}"/></p></div>
                            <button class="u072-x" type="button" aria-label="Đóng thông báo lỗi"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button>
                        </div>
                    </div>
                </li>
            </ul>
        </div>
    </c:if>

    <form action="${pageContext.request.contextPath}/auth/register/send-otp" method="post" class="space-y-4">
        <c:if test="${not empty _csrf}">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        </c:if>

        <div>
            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="fullName">Họ và tên</label>
            <div class="relative flex items-center">
                <span class="material-symbols-outlined absolute left-3.5 text-outline text-[19px] pointer-events-none">person</span>
                <input class="w-full h-11 pl-10 pr-4 bg-surface-container-low rounded-xl text-sm text-on-surface placeholder:text-outline focus:bg-surface-container-lowest focus:outline-none focus:shadow-[0_0_0_2px_#3B82F6] transition-all border-0"
                       id="fullName" name="fullName" type="text" required autocomplete="name"
                       value="<c:out value='${fullName}'/>" placeholder="Nguyễn Văn A"/>
            </div>
        </div>

        <div>
            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="email">Địa chỉ email nhận OTP</label>
            <div class="relative flex items-center">
                <span class="material-symbols-outlined absolute left-3.5 text-outline text-[19px] pointer-events-none">mail</span>
                <input class="w-full h-11 pl-10 pr-4 bg-surface-container-low rounded-xl text-sm font-mono text-on-surface placeholder:text-outline focus:bg-surface-container-lowest focus:outline-none focus:shadow-[0_0_0_2px_#3B82F6] transition-all border-0"
                       id="email" name="email" type="email" required autocomplete="email" inputmode="email" spellcheck="false"
                       value="<c:out value='${email}'/>" placeholder="tenban@gmail.com"/>
            </div>
        </div>

        <div>
            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="phone">Số điện thoại</label>
            <div class="relative flex items-center">
                <span class="material-symbols-outlined absolute left-3.5 text-outline text-[19px] pointer-events-none">smartphone</span>
                <input class="w-full h-11 pl-10 pr-4 bg-surface-container-low rounded-xl text-sm font-mono text-on-surface placeholder:text-outline focus:bg-surface-container-lowest focus:outline-none focus:shadow-[0_0_0_2px_#3B82F6] transition-all border-0"
                       id="phone" name="phone" type="tel" autocomplete="tel" inputmode="tel"
                       value="<c:out value='${phone}'/>" placeholder="0901234567"/>
            </div>
        </div>

        <!-- Lucian UX/UI Prompt #036 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#036 -->
        <div class="ux u036">
            <label class="u036-lab" for="password">Mật khẩu</label>
            <div class="u036-box">
                <input id="password" name="password" class="u036-in" type="password" minlength="8" required
                       autocomplete="new-password" placeholder="Tối thiểu 8 ký tự" aria-describedby="reg-pwd-rules">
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
            <ul id="reg-pwd-rules" class="u036-rules">
                <li class="u036-r" data-r="len"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Từ 8 ký tự</li>
                <li class="u036-r" data-r="up"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Chữ in hoa</li>
                <li class="u036-r" data-r="num"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Có chữ số</li>
                <li class="u036-r" data-r="sym"><i aria-hidden="true"><svg viewBox="0 0 20 20"><path d="M5.5 10.5l3 3 6-6.5"/></svg></i>Ký tự đặc biệt</li>
            </ul>
        </div>

        <div>
            <label class="block text-xs font-semibold text-on-surface mb-1.5" for="confirmPassword">Nhập lại mật khẩu</label>
            <div class="relative flex items-center">
                <span class="material-symbols-outlined absolute left-3.5 text-outline text-[18px] pointer-events-none" aria-hidden="true">lock_reset</span>
                <input class="w-full h-11 pl-10 pr-11 bg-surface-container-low rounded-xl text-sm text-on-surface placeholder:text-outline focus:bg-surface-container-lowest focus:outline-none focus:shadow-[0_0_0_2px_#3B82F6] transition-all border-0"
                       id="confirmPassword" name="confirmPassword" type="password" minlength="8" required autocomplete="new-password"
                       placeholder="Nhập lại mật khẩu" aria-describedby="confirm-pwd-hint"/>
                <button type="button" id="toggle-confirm-pwd" aria-label="Hiện mật khẩu xác nhận" aria-pressed="false"
                        onclick="var i=document.getElementById('confirmPassword');var show=i.type==='password';i.type=show?'text':'password';this.setAttribute('aria-pressed',String(show));this.setAttribute('aria-label',show?'Ẩn mật khẩu xác nhận':'Hiện mật khẩu xác nhận');"
                        class="absolute right-2.5 w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:text-primary border-0 bg-transparent">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/></svg>
                </button>
            </div>
            <p id="confirm-pwd-hint" class="text-[11px] mt-1 mb-0 min-h-[16px]" aria-live="polite"></p>
        </div>
        <script>
            (function () {
                var p1 = document.getElementById('password');
                var p2 = document.getElementById('confirmPassword');
                var hint = document.getElementById('confirm-pwd-hint');
                if (!p1 || !p2 || !hint) return;
                function checkMatch() {
                    if (!p2.value) { hint.textContent = ''; hint.className = 'text-[11px] mt-1 mb-0 min-h-[16px]'; p2.setCustomValidity(''); return; }
                    if (p1.value === p2.value) {
                        hint.textContent = 'Mật khẩu xác nhận khớp.';
                        hint.className = 'text-[11px] mt-1 mb-0 min-h-[16px] text-secondary font-medium';
                        p2.setCustomValidity('');
                    } else {
                        hint.textContent = 'Mật khẩu xác nhận chưa khớp.';
                        hint.className = 'text-[11px] mt-1 mb-0 min-h-[16px] text-error font-medium';
                        p2.setCustomValidity('Mật khẩu xác nhận chưa khớp.');
                    }
                }
                p1.addEventListener('input', checkMatch);
                p2.addEventListener('input', checkMatch);
            })();
        </script>

        <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
        <div class="ux u438 mt-2" data-busy-text="Đang gửi mã OTP…">
            <button type="submit" class="u438-b" data-s="idle">
                <span class="u438-l"><span>Gửi mã xác nhận qua email</span><span class="material-symbols-outlined text-[18px]">arrow_forward</span></span>
                <i class="u438-sp" aria-hidden="true"></i>
                <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-9.5"/></svg>
                <i class="u438-ring" aria-hidden="true"></i>
            </button>
            <p class="u438-live" role="status"></p>
        </div>
    </form>

    <p class="mt-5 text-center text-xs text-on-surface-variant mb-0">
        Đã có tài khoản?
        <a class="font-semibold text-primary hover:underline text-decoration-none ml-1"
           href="${pageContext.request.contextPath}/auth/login">
            Đăng nhập ngay
        </a>
    </p>
</div>
</body>
</html>
