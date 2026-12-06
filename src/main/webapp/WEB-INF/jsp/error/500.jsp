<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <title>500 - Lỗi hệ thống</title>
        </head>

        <body>
            <div class="max-w-lg mx-auto py-12 px-4">
                <!-- Lucian UX/UI Prompt #090 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#090 -->
                <div class="ux u090" data-s="wait">
                    <div class="u090-h">
                        <i aria-hidden="true"><svg viewBox="0 0 17 17">
                                <path d="M3 14V9M8.5 14V4M14 14v-7" />
                            </svg></i>
                        <b>TechCommerce Server</b>
                        <span class="u090-pill" role="status" style="--c:var(--ux-danger)">Lỗi 500</span>
                    </div>
                    <div class="u090-stage">
                        <svg class="u090-plug" viewBox="0 0 220 70" aria-hidden="true">
                            <g class="u090-L">
                                <path class="u090-cord" d="M-14 54C24 54 40 35 72 35" />
                                <path class="u090-pr" d="M100 28h14M100 42h14" />
                                <rect class="u090-bd" x="68" y="19" width="34" height="32" rx="8" />
                            </g>
                            <g class="u090-spark">
                                <path d="M121 20l-2-7M129 24l5-5M113 24l-5-5M121 50l-2 7M129 46l5 5M113 46l-5 5" />
                            </g>
                            <g class="u090-R">
                                <rect class="u090-bd" x="124" y="17" width="38" height="36" rx="9" />
                                <path class="u090-hole" d="M124 28h6M124 42h6" />
                                <circle class="u090-led" cx="153" cy="25" r="3" />
                                <path class="u090-cord" d="M162 35C188 35 194 16 236 16" />
                            </g>
                        </svg>
                        <h1 class="u090-t">Kết nối hệ thống bị gián đoạn</h1>
                        <p class="u090-s">
                            <c:out
                                value="${not empty errorMessage ? errorMessage : 'Hệ thống đang bận, vui lòng thử kết nối lại sau giây lát.'}" />
                        </p>
                        <button class="u090-more" type="button" aria-expanded="false">Chi tiết kỹ thuật<svg
                                viewBox="0 0 12 12" aria-hidden="true">
                                <path d="M3 4.5l3 3 3-3" />
                            </svg></button>
                        <div class="u090-det">
                            <div>
                                <code>HTTP 500 Internal Server Error&#10;<c:out value="${not empty errorMessage ? errorMessage : 'Unexpected server exception'}"/></code>
                            </div>
                        </div>
                    </div>
                    <div class="u090-actions">
                        <button class="u090-go" type="button" data-retry="true">
                            <svg class="u090-ring" viewBox="0 0 20 20" aria-hidden="true">
                                <circle cx="10" cy="10" r="8" />
                                <circle cx="10" cy="10" r="8" pathLength="100" />
                            </svg>
                            <span>Thử kết nối lại</span>
                        </button>
                        <a href="${pageContext.request.contextPath}/" class="u090-go is-sec">Về trang chủ</a>
                    </div>
                </div>
            </div>
        </body>

        </html>