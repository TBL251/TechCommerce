<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <title>Quên mật khẩu - TechCommerce</title>
        </head>

        <body>
            <div class="relative">
                <div class="mb-5">
                    <h1 class="text-xl sm:text-2xl font-headline font-bold tracking-tight text-on-surface mb-1">Khôi
                        phục mật khẩu</h1>
                    <p class="text-xs text-on-surface-variant mb-0">Nhập email để nhận liên kết đặt lại mật khẩu (hiệu
                        lực 15&nbsp;phút)</p>
                </div>

                <!-- Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072 -->
                <c:if test="${not empty error || not empty message}">
                    <div class="ux u072 mb-3">
                        <ul class="u072-list">
                            <c:if test="${not empty error}">
                                <li class="u072-it">
                                    <div>
                                        <div class="u072-a" role="alert" style="--c:var(--ux-danger)">
                                            <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16">
                                                    <path d="M8 4.5v4M8 11.2h.01" />
                                                </svg></span>
                                            <div class="u072-tx"><b>Không thể gửi yêu cầu</b>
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
                            </c:if>
                            <c:if test="${not empty message}">
                                <li class="u072-it">
                                    <div>
                                        <div class="u072-a" role="status" style="--c:var(--ux-mint)">
                                            <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16">
                                                    <path d="M4 8.4l2.6 2.6L12 5.5" />
                                                </svg></span>
                                            <div class="u072-tx"><b>Đã gửi liên kết</b>
                                                <p>
                                                    <c:out value="${message}" />
                                                </p>
                                            </div>
                                            <button class="u072-x" type="button" aria-label="Đóng thông báo"><svg
                                                    viewBox="0 0 13 13">
                                                    <path d="M3 3l7 7M10 3l-7 7" />
                                                </svg></button>
                                        </div>
                                    </div>
                                </li>
                            </c:if>
                        </ul>
                    </div>
                </c:if>

                <!-- Lucian UX/UI Prompt #405 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#405 -->
                <div class="ux u405" data-initial-sent="${not empty message ? 'true' : 'false'}" data-sent-email="<c:out value='${email}'/>">
                    <div class="u405-box">
                        <form class="u405-a" action="${pageContext.request.contextPath}/auth/forgot-password" method="post" novalidate>
                            <c:if test="${not empty _csrf}">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                            </c:if>
                            <div class="u405-f">
                                <input id="email" name="email" class="u405-in" type="email" required autocomplete="email" inputmode="email"
                                       spellcheck="false" value="<c:out value='${email}'/>" />
                                <label for="email">Email tài khoản</label>
                            </div>
                            <button type="submit" class="u405-send">Gửi liên kết đặt lại mật khẩu</button>
                        </form>
                        <div class="u405-b">
                            <svg class="u405-env" viewBox="0 0 72 60" aria-hidden="true">
                                <rect class="bk" x="6" y="16" width="60" height="40" rx="6"/>
                                <g class="letter"><rect class="lt" x="14" y="6" width="44" height="34" rx="4"/><path class="ln" d="M21 15h22M21 21h30M21 27h18"/></g>
                                <path class="fr" d="M6 22v28a6 6 0 0 0 6 6h48a6 6 0 0 0 6-6V22L38.6 40.6a4.5 4.5 0 0 1-5.2 0z"/>
                                <path class="fl" d="M8 17.5c-1.2-.9-.6-1.5.9-1.5h54.2c1.5 0 2.1.6.9 1.5L38.4 37a4 4 0 0 1-4.8 0z"/>
                            </svg>
                            <b>Kiểm tra hộp thư của bạn</b>
                            <span class="u405-to"><span class="u405-em"></span><button type="button" class="u405-chg" aria-label="Đổi địa chỉ email">Đổi email</button></span>
                            <button type="button" class="u405-re" disabled>
                                <span class="u405-ring" aria-hidden="true"><svg viewBox="0 0 26 26"><circle class="tr" cx="13" cy="13" r="10"/><circle class="pr" cx="13" cy="13" r="10"/></svg><em></em><i></i></span>
                                <span class="u405-rl">Gửi lại liên kết</span>
                            </button>
                        </div>
                        <span class="u405-plane" aria-hidden="true"><svg viewBox="0 0 30 30"><path class="p1" d="M3 14.2 27 4l-7.6 21.6-5.4-6.2z"/><path class="p2" d="M14 19.4 27 4 11.2 17.6l1.6 6.4z"/></svg></span>
                    </div>
                    <p class="u405-live" role="status"></p>
                </div>

                <p class="mt-5 text-center text-xs mb-0">
                    <a href="${pageContext.request.contextPath}/auth/login"
                        class="font-semibold text-primary hover:underline text-decoration-none inline-flex items-center gap-1">
                        <span class="material-symbols-outlined text-[16px]">arrow_back</span>
                        <span>Quay lại đăng nhập</span>
                    </a>
                </p>
            </div>
        </body>

        </html>