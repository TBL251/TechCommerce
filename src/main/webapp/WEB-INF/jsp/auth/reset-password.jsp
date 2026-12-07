<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <title>Đặt mật khẩu mới - TechCommerce</title>
        </head>

        <body>
            <div class="relative">
                <div class="mb-5">
                    <h1 class="text-xl sm:text-2xl font-headline font-bold tracking-tight text-on-surface mb-1">Thiết
                        lập mật khẩu mới</h1>
                    <p class="text-xs text-on-surface-variant mb-0">Nhập mật khẩu mới tối thiểu 8 ký tự cho tài khoản
                        của bạn</p>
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
                                        <div class="u072-tx"><b>Không thể cập nhật</b>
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

                <c:choose>
                    <c:when test="${tokenInvalid}">
                        <div class="pt-2 space-y-3">
                            <a href="${pageContext.request.contextPath}/auth/forgot-password"
                               class="w-full h-11 rounded-xl bg-primary hover:bg-primary-container text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 text-decoration-none">
                                <span class="material-symbols-outlined text-[18px]">lock_reset</span>
                                <span>Yêu cầu liên kết đặt lại mật khẩu mới</span>
                            </a>
                            <div class="text-center">
                                <a href="${pageContext.request.contextPath}/auth/login"
                                   class="text-xs font-semibold text-primary text-decoration-none hover:underline">Quay lại đăng nhập</a>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                <form action="${pageContext.request.contextPath}/auth/reset-password" method="post" class="space-y-4">
                    <c:if test="${not empty _csrf}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                    </c:if>
                    <input type="hidden" name="token" value="<c:out value='${token}'/>" />

                    <!-- Lucian UX/UI Prompt #036 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#036 -->
                    <div class="ux u036">
                        <label class="u036-lab" for="newPassword">Mật khẩu mới</label>
                        <div class="u036-box">
                            <input id="newPassword" name="newPassword" class="u036-in" type="password" minlength="8"
                                required autocomplete="new-password" placeholder="Tối thiểu 8 ký tự"
                                aria-describedby="reset-pwd-rules">
                            <button class="u036-eye" type="button" aria-label="Hiện mật khẩu" aria-pressed="false">
                                <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <g class="u036-lid">
                                        <path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z" />
                                    </g>
                                    <circle class="u036-pupil" cx="12" cy="12" r="3" />
                                    <path class="u036-slash" d="M4 4l16 16" />
                                </svg>
                            </button>
                        </div>
                        <div class="u036-meter" aria-hidden="true"><i></i><i></i><i></i><i></i></div>
                        <p class="u036-lv"><span>Độ mạnh</span><b class="u036-word" aria-live="polite"></b></p>
                        <ul id="reset-pwd-rules" class="u036-rules">
                            <li class="u036-r" data-r="len"><i aria-hidden="true"><svg viewBox="0 0 20 20">
                                        <path d="M5.5 10.5l3 3 6-6.5" />
                                    </svg></i>Từ 8 ký tự</li>
                            <li class="u036-r" data-r="up"><i aria-hidden="true"><svg viewBox="0 0 20 20">
                                        <path d="M5.5 10.5l3 3 6-6.5" />
                                    </svg></i>Chữ in hoa</li>
                            <li class="u036-r" data-r="num"><i aria-hidden="true"><svg viewBox="0 0 20 20">
                                        <path d="M5.5 10.5l3 3 6-6.5" />
                                    </svg></i>Có chữ số</li>
                            <li class="u036-r" data-r="sym"><i aria-hidden="true"><svg viewBox="0 0 20 20">
                                        <path d="M5.5 10.5l3 3 6-6.5" />
                                    </svg></i>Ký tự đặc biệt</li>
                        </ul>
                    </div>

                    <div>
                        <label class="block text-xs font-semibold text-on-surface mb-1.5" for="confirmPassword">Xác nhận
                            mật khẩu mới</label>
                        <div class="relative flex items-center">
                            <span
                                class="material-symbols-outlined absolute left-3.5 text-outline text-[19px] pointer-events-none">lock_reset</span>
                            <input
                                class="w-full h-11 pl-10 pr-4 rounded-xl bg-surface-container-low text-sm text-on-surface placeholder:text-outline focus:outline-none focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] transition-all border-0"
                                id="confirmPassword" name="confirmPassword" type="password" minlength="8" required
                                autocomplete="new-password" placeholder="Nhập lại mật khẩu mới" />
                        </div>
                    </div>

                    <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
                    <div class="ux u438" data-busy-text="Đang lưu mật khẩu mới…">
                        <button type="submit" class="u438-b" data-s="idle">
                            <span class="u438-l"><span
                                    class="material-symbols-outlined text-[18px]">check_circle</span><span>Lưu mật khẩu
                                    mới</span></span>
                            <i class="u438-sp" aria-hidden="true"></i>
                            <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true">
                                <path d="m5.5 12.5 4.5 4.5 8.5-9.5" />
                            </svg>
                            <i class="u438-ring" aria-hidden="true"></i>
                        </button>
                        <p class="u438-live" role="status"></p>
                    </div>
                </form>
                    </c:otherwise>
                </c:choose>
            </div>
        </body>

        </html>