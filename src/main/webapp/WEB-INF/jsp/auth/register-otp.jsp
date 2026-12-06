<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <title>Xác thực mã OTP Email - TechCommerce</title>
        </head>

        <body>
            <div class="relative">
                <!-- Step 2 Progress Bar -->
                <div class="flex flex-col gap-2 mb-5">
                    <div class="flex items-center justify-between text-xs font-label">
                        <span class="font-bold uppercase tracking-wider text-primary flex items-center gap-1.5">
                            <span
                                class="w-5 h-5 rounded-full bg-secondary text-white flex items-center justify-center text-[11px] font-mono">2</span>
                            Xác thực email OTP
                        </span>
                        <span
                            class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-mono font-bold">
                            10 PHÚT
                        </span>
                    </div>
                    <div class="w-full h-1.5 bg-surface-container rounded-full overflow-hidden">
                        <div class="w-full h-full bg-secondary rounded-full"></div>
                    </div>
                </div>

                <div class="flex flex-col items-center text-center gap-2 mb-5">
                    <div class="w-14 h-14 rounded-2xl bg-primary-fixed flex items-center justify-center text-primary">
                        <span class="material-symbols-outlined text-[28px]">mark_email_unread</span>
                    </div>
                    <h1 class="text-xl font-headline font-bold text-on-surface mb-0">Xác thực mã OTP Email</h1>
                    <p class="text-xs text-on-surface-variant mb-0">
                        Mã 6 chữ số đã gửi tới <strong class="font-mono text-on-surface">
                            <c:out value="${maskedEmail}" />
                        </strong>
                    </p>
                </div>

                <!-- Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072 -->
                <c:if test="${not empty error}">
                    <div class="ux u072 mb-3">
                        <ul class="u072-list">
                            <li class="u072-it">
                                <div>
                                    <div class="u072-a" role="alert" style="--c:var(--ux-danger)">
                                        <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16">
                                                <path d="M8 4.5v4M8 11.2h.01" />
                                            </svg></span>
                                        <div class="u072-tx"><b>Mã OTP không hợp lệ</b>
                                            <p>
                                                <c:out value="${error}" />
                                            </p>
                                        </div>
                                        <button class="u072-x" type="button" aria-label="Đóng thông báo lỗi"><svg
                                                viewBox="0 0 13 13">
                                                <path d="M3 3l7 7M10 3l-7 7" />
                                            </svg></button>
                                    </div>
                                </div>
                            </li>
                        </ul>
                    </div>
                </c:if>

                <form id="otpForm" action="${pageContext.request.contextPath}/auth/register/verify-otp" method="post"
                    autocomplete="off" class="space-y-5">
                    <c:if test="${not empty _csrf}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                    </c:if>
                    <input type="hidden" name="email" value="<c:out value='${email}'/>" />
                    <input type="hidden" id="otp" name="otp" value="" />

                    <!-- Lucian UX/UI Prompt #406 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#406 -->
                    <div>
                        <p class="text-xs font-semibold text-on-surface-variant mb-2 text-center">Nhập hoặc dán 6 chữ số
                            xác thực</p>
                        <div class="ux u406" data-hidden-target="otp" data-initial-error="${not empty error}">
                            <div class="u406-wrap">
                                <div class="u406-row" id="otp-boxes" role="group" aria-label="Mã xác thực 6 chữ số">
                                </div>
                                <svg class="u406-ck" viewBox="0 0 60 60" aria-hidden="true">
                                    <circle cx="30" cy="30" r="30" />
                                    <path d="M18 30.5l8 8L42.5 22" />
                                </svg>
                            </div>
                            <p class="u406-live" role="status"></p>
                        </div>
                    </div>

                    <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
                    <div class="ux u438 is-mint" data-busy-text="Đang xác thực mã OTP…">
                        <button type="submit" class="u438-b" data-s="idle">
                            <span class="u438-l"><span class="material-symbols-outlined text-[19px]">verified_user</span><span>Xác nhận và tạo tài khoản</span></span>
                            <i class="u438-sp" aria-hidden="true"></i>
                            <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-9.5"/></svg>
                            <i class="u438-ring" aria-hidden="true"></i>
                        </button>
                        <p class="u438-live" role="status"></p>
                    </div>
                </form>

                <p class="mt-5 text-center text-xs text-on-surface-variant mb-0">
                    Chưa nhận được mã?
                    <a class="font-semibold text-primary hover:underline text-decoration-none ml-1"
                        href="${pageContext.request.contextPath}/auth/register">
                        Đăng ký lại để nhận mã mới
                    </a>
                </p>
            </div>
        </body>

        </html>