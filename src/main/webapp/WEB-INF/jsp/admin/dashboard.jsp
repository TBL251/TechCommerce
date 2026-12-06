<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Báo cáo Doanh thu &amp; Vận hành - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <!-- Filter & User Context Row (Stitch 14 + Real Auth Context) -->
    <section class="p-5 rounded-2xl bg-surface-container-lowest shadow-sm border border-outline-variant/60 flex flex-wrap items-center justify-between gap-4">
        <div class="space-y-1">
            <div class="flex items-center gap-2 flex-wrap">
                <span class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full tc-branch-chip text-[11px] font-mono font-bold">
                    <span class="material-symbols-outlined text-[14px]">verified_user</span>
                    <span>VAI TRÒ: <c:out value="${currentUser.role}"/></span>
                </span>
                <span class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-surface-container-low text-on-surface-variant text-[11px]">
                    <span class="material-symbols-outlined text-[14px] text-primary">calendar_today</span>
                    <span>01/12/2026 - 06/12/2026</span>
                </span>
            </div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-0">
                Báo cáo Doanh thu &amp; Vận hành
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Xin chào <strong><c:out value="${currentUser.fullName}"/></strong> (<span class="font-mono"><c:out value="${currentUser.email}"/></span>).
                <c:if test="${not empty currentUser.storeId}">
                    <c:forEach var="st" items="${stores}">
                        <c:if test="${st.id == currentUser.storeId}">
                            Chi nhánh phân công: <strong><c:out value="${st.code}"/> · <c:out value="${st.name}"/></strong>.
                        </c:if>
                    </c:forEach>
                </c:if>
            </p>
        </div>

        <div class="flex items-center gap-2.5 flex-wrap">
            <button id="export-csv-btn" type="button"
                    class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-surface-container-lowest border border-primary/40 text-primary hover:bg-primary-fixed/40 text-xs font-semibold transition-colors">
                <span class="material-symbols-outlined text-[18px]">download</span>
                <span>Xuất CSV</span>
            </button>
            <c:if test="${currentUser.role == 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/admin/users"
                   class="inline-flex items-center justify-center gap-2 px-4 py-2 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold text-decoration-none shadow-sm transition-colors">
                    <span class="material-symbols-outlined text-[18px]">person_add</span>
                    <span>Quản lý Nhân sự</span>
                </a>
            </c:if>
        </div>
    </section>

    <!-- 4 Stitch KPI Cards (Screen 14) -->
    <section aria-label="Chỉ số tổng quan" class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-5">
        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-primary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Doanh thu ròng</span>
                    <div class="w-9 h-9 rounded-full bg-primary-fixed text-primary flex items-center justify-center">
                        <span class="material-symbols-outlined text-[20px]">payments</span>
                    </div>
                </div>
                <div>
                    <p class="font-mono text-lg xl:text-xl font-bold text-on-surface tracking-tight mb-0">1.248.500.000₫</p>
                    <div class="mt-2">
                        <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-label-sm">+14.2%</span>
                    </div>
                </div>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-secondary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Đơn hoàn tất</span>
                    <div class="w-9 h-9 rounded-full bg-secondary-container text-secondary flex items-center justify-center">
                        <span class="material-symbols-outlined text-[20px]">check_circle</span>
                    </div>
                </div>
                <p class="font-mono text-2xl font-bold text-on-surface mb-0">142</p>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-tertiary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Đơn chờ xử lý</span>
                    <div class="w-9 h-9 rounded-full bg-tertiary-fixed text-tertiary flex items-center justify-center">
                        <span class="material-symbols-outlined text-[20px]">hourglass_top</span>
                    </div>
                </div>
                <p class="font-mono text-2xl font-bold text-on-surface mb-0">18</p>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-primary-fixed"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Yêu cầu đổi trả</span>
                    <div class="w-9 h-9 rounded-full bg-primary-fixed text-on-primary-fixed-variant flex items-center justify-center">
                        <span class="material-symbols-outlined text-[20px]">assignment_return</span>
                    </div>
                </div>
                <p class="font-mono text-2xl font-bold text-on-surface mb-0">4</p>
            </div>
        </div>
    </section>

    <!-- 2-Column Analytics Row (7:5 ratio from Stitch 14) -->
    <section class="grid grid-cols-1 lg:grid-cols-12 gap-6">
        <div class="lg:col-span-7 bg-surface-container-lowest border border-outline-variant/60 rounded-xl p-6 flex flex-col justify-between shadow-sm">
            <div class="flex flex-wrap items-start justify-between gap-4 mb-6">
                <div>
                    <h2 class="font-title-md text-title-md text-on-surface mb-0">Doanh thu theo ngày</h2>
                    <p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5 mb-0">Đơn vị: triệu đồng</p>
                </div>
                <div class="flex items-center gap-4 font-label-sm text-label-sm text-on-surface-variant">
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-primary-fixed-dim inline-block"></span>Ngày thường</span>
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-secondary inline-block"></span>Cao điểm (05/12)</span>
                </div>
            </div>
            <div class="h-60 flex items-end justify-between gap-3 sm:gap-4 pt-6 pb-2 px-2 border-b border-outline-variant/50">
                <div class="flex-1 flex flex-col items-center gap-2 group h-full justify-end">
                    <span class="font-mono text-[11px] text-on-surface-variant opacity-0 group-hover:opacity-100 transition-opacity">165</span>
                    <div class="w-full max-w-[44px] bg-primary-fixed-dim hover:bg-primary-container rounded-t-lg transition-colors" style="height: 55%;"></div>
                    <span class="font-mono text-[11px] text-on-surface-variant">01/12</span>
                </div>
                <div class="flex-1 flex flex-col items-center gap-2 group h-full justify-end">
                    <span class="font-mono text-[11px] text-on-surface-variant opacity-0 group-hover:opacity-100 transition-opacity">192</span>
                    <div class="w-full max-w-[44px] bg-primary-fixed-dim hover:bg-primary-container rounded-t-lg transition-colors" style="height: 64%;"></div>
                    <span class="font-mono text-[11px] text-on-surface-variant">02/12</span>
                </div>
                <div class="flex-1 flex flex-col items-center gap-2 group h-full justify-end">
                    <span class="font-mono text-[11px] text-on-surface-variant opacity-0 group-hover:opacity-100 transition-opacity">178</span>
                    <div class="w-full max-w-[44px] bg-primary-fixed-dim hover:bg-primary-container rounded-t-lg transition-colors" style="height: 59%;"></div>
                    <span class="font-mono text-[11px] text-on-surface-variant">03/12</span>
                </div>
                <div class="flex-1 flex flex-col items-center gap-2 group h-full justify-end">
                    <span class="font-mono text-[11px] text-on-surface-variant opacity-0 group-hover:opacity-100 transition-opacity">224</span>
                    <div class="w-full max-w-[44px] bg-primary-fixed-dim hover:bg-primary-container rounded-t-lg transition-colors" style="height: 75%;"></div>
                    <span class="font-mono text-[11px] text-on-surface-variant">04/12</span>
                </div>
                <div class="flex-1 flex flex-col items-center gap-2 group h-full justify-end">
                    <span class="font-mono text-[11px] text-secondary font-semibold">286</span>
                    <div class="w-full max-w-[44px] bg-secondary rounded-t-lg transition-colors" style="height: 95%;"></div>
                    <span class="font-mono text-[11px] text-secondary font-semibold">05/12</span>
                </div>
                <div class="flex-1 flex flex-col items-center gap-2 group h-full justify-end">
                    <span class="font-mono text-[11px] text-on-surface-variant opacity-0 group-hover:opacity-100 transition-opacity">203</span>
                    <div class="w-full max-w-[44px] bg-primary-fixed-dim hover:bg-primary-container rounded-t-lg transition-colors" style="height: 68%;"></div>
                    <span class="font-mono text-[11px] text-on-surface-variant">06/12</span>
                </div>
            </div>
        </div>

        <div class="lg:col-span-5 bg-surface-container-lowest border border-outline-variant/60 rounded-xl p-6 shadow-sm">
            <h2 class="font-title-md text-title-md text-on-surface mb-4">Top 5 sản phẩm bán chạy</h2>
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant font-label-sm text-label-sm">
                        <th class="py-2.5 pr-3 w-10">#</th>
                        <th class="py-2.5 px-2">Sản phẩm</th>
                        <th class="py-2.5 pl-2 text-right">Doanh thu</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40 text-xs sm:text-sm">
                    <tr>
                        <td class="py-3 pr-3"><span class="w-6 h-6 rounded-full bg-primary-fixed text-primary font-mono text-xs font-bold inline-flex items-center justify-center">1</span></td>
                        <td class="py-3 px-2 text-on-surface">MacBook Air M3 13" 16GB</td>
                        <td class="py-3 pl-2 text-right font-mono font-semibold text-primary">342.000.000₫</td>
                    </tr>
                    <tr>
                        <td class="py-3 pr-3"><span class="w-6 h-6 rounded-full bg-primary-fixed text-primary font-mono text-xs font-bold inline-flex items-center justify-center">2</span></td>
                        <td class="py-3 px-2 text-on-surface">iPhone 16 Pro Max 256GB</td>
                        <td class="py-3 pl-2 text-right font-mono font-semibold text-primary">289.500.000₫</td>
                    </tr>
                    <tr>
                        <td class="py-3 pr-3"><span class="w-6 h-6 rounded-full bg-primary-fixed text-primary font-mono text-xs font-bold inline-flex items-center justify-center">3</span></td>
                        <td class="py-3 px-2 text-on-surface">iPad Pro M4 11" Wi-Fi</td>
                        <td class="py-3 pl-2 text-right font-mono font-semibold text-primary">198.400.000₫</td>
                    </tr>
                    <tr>
                        <td class="py-3 pr-3"><span class="w-6 h-6 rounded-full bg-primary-fixed text-primary font-mono text-xs font-bold inline-flex items-center justify-center">4</span></td>
                        <td class="py-3 px-2 text-on-surface">Sony WH-1000XM5</td>
                        <td class="py-3 pl-2 text-right font-mono font-semibold text-primary">124.600.000₫</td>
                    </tr>
                    <tr>
                        <td class="py-3 pr-3"><span class="w-6 h-6 rounded-full bg-primary-fixed text-primary font-mono text-xs font-bold inline-flex items-center justify-center">5</span></td>
                        <td class="py-3 px-2 text-on-surface">Logitech MX Master 3S</td>
                        <td class="py-3 pl-2 text-right font-mono font-semibold text-primary">86.200.000₫</td>
                    </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <!-- Role Provisioning Notice (Lucian #072) -->
    <div class="ux u072">
        <ul class="u072-list">
            <li class="u072-it">
                <div>
                    <div class="u072-a" role="status" style="--c:var(--ux-accent)">
                        <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 7.5v4M8 4.8h.01"/></svg></span>
                        <div class="u072-tx">
                            <b>Quy định phân quyền tài khoản</b>
                            <p>Trang đăng ký công khai (<span class="font-mono">/auth/register</span>) và Google OAuth2 chỉ tạo tài khoản <span class="font-mono">CUSTOMER</span>. Tài khoản <span class="font-mono">STAFF</span> do <span class="font-mono">ADMIN</span> cấp và gán chi nhánh trực tiếp.</p>
                        </div>
                        <button class="u072-x" type="button" aria-label="Đóng thông báo">
                            <svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg>
                        </button>
                    </div>
                </div>
            </li>
        </ul>
    </div>
</div>

<div class="fixed bottom-5 right-5 bg-surface-container-lowest border border-outline-variant text-on-surface px-4 py-2.5 rounded-lg text-xs flex items-center gap-2 opacity-0 pointer-events-none transition-opacity duration-200 shadow-lg z-50" id="csv-toast">
    <span class="material-symbols-outlined text-[18px] text-secondary">check_circle</span>
    <span>Đã xuất báo cáo doanh thu (CSV).</span>
</div>
<script>
    (function () {
        var exportBtn = document.getElementById('export-csv-btn');
        var toast = document.getElementById('csv-toast');
        if (exportBtn && toast) {
            exportBtn.addEventListener('click', function () {
                toast.classList.remove('opacity-0', 'pointer-events-none');
                setTimeout(function () { toast.classList.add('opacity-0', 'pointer-events-none'); }, 2500);
            });
        }
    })();
</script>
</body>
</html>
