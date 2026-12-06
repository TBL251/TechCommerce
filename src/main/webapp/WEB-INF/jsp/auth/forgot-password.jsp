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

                <form action="${pageContext.request.contextPath}/auth/forgot-password" method="post" class="space-y-4">
                    <c:if test="${not empty _csrf}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                    </c:if>
                    <div>
                        <label class="block text-xs font-semibold text-on-surface mb-1.5" for="email">Email tài
                            khoản</label>
                        <div class="relative flex items-center">
                            <span
                                class="material-symbols-outlined absolute left-3.5 text-outline text-[19px] pointer-events-none">mail</span>
                            <input
                                class="w-full h-11 pl-10 pr-4 rounded-xl bg-surface-container-low text-sm text-on-surface placeholder:text-outline focus:outline-none focus:bg-surface-container-lowest focus:shadow-[0_0_0_2px_#3B82F6] transition-all border-0"
                                id="email" name="email" type="email" required autocomplete="email" inputmode="email"
                                spellcheck="false" placeholder="tenban@example.com" />
                        </div>
                    </div>
                    <button type="submit"
                        class="w-full h-11 rounded-xl bg-primary-container hover:bg-primary text-white font-semibold text-sm shadow-sm transition-all flex items-center justify-center gap-2 border-0">
                        <span>Gửi liên kết đặt lại mật khẩu</span>
                        <span class="material-symbols-outlined text-[18px]">send</span>
                    </button>
                </form>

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