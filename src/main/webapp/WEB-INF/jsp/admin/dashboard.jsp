<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Báo cáo Doanh thu &amp; Vận hành - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <!-- Filter & User Context Row (Stitch 14 + Real CSV Download) -->
    <section class="p-5 rounded-2xl bg-surface-container-lowest shadow-sm border border-outline-variant/60 flex flex-wrap items-center justify-between gap-4">
        <div class="space-y-1">
            <div class="flex items-center gap-2 flex-wrap">
                <span class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full tc-branch-chip text-[11px] font-mono font-bold">
                    <span class="material-symbols-outlined text-[14px]">verified_user</span>
                    <span>VAI TRÒ: <c:out value="${currentUser.role}"/></span>
                </span>
                <span class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">
                    Dữ liệu thực từ DB
                </span>
            </div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-0">Báo cáo Doanh thu &amp; Vận hành</h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Xin chào <strong><c:out value="${currentUser.fullName}"/></strong> (<span class="font-mono"><c:out value="${currentUser.email}"/></span>).
            </p>
        </div>

        <div class="flex items-center gap-2.5 flex-wrap">
            <a href="${ctx}/admin/dashboard/export.csv"
               class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-surface-container-lowest border border-primary/40 text-primary hover:bg-primary-fixed/40 text-xs font-semibold text-decoration-none transition-colors">
                <span class="material-symbols-outlined text-[18px]">download</span>
                <span>Xuất CSV thật</span>
            </a>
            <c:if test="${currentUser.role == 'ADMIN'}">
                <a href="${ctx}/admin/users"
                   class="inline-flex items-center justify-center gap-2 px-4 py-2 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold text-decoration-none shadow-sm transition-colors">
                    <span class="material-symbols-outlined text-[18px]">person_add</span>
                    <span>Quản lý Nhân sự</span>
                </a>
            </c:if>
        </div>
    </section>

    <!-- 4 Real DB KPI Cards (Stitch 14) -->
    <section aria-label="Chỉ số tổng quan" class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-5">
        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-primary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Doanh thu ghi nhận</span>
                    <div class="w-9 h-9 rounded-full bg-primary-fixed text-primary flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">payments</span></div>
                </div>
                <div>
                    <p class="font-mono text-lg xl:text-xl font-bold text-on-surface tracking-tight mb-0"><c:out value="${not empty stats ? stats.netRevenueFormatted : '0₫'}"/></p>
                    <span class="mt-2 inline-flex px-2.5 py-0.5 rounded-full tc-mint-pill font-label-sm text-label-sm">Đồng bộ tự động</span>
                </div>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-secondary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Đơn hoàn tất</span>
                    <div class="w-9 h-9 rounded-full tc-mint-pill flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">check_circle</span></div>
                </div>
                <p class="font-mono text-2xl font-bold text-on-surface mb-0"><c:out value="${not empty stats ? stats.completedOrders() : 0}"/></p>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-tertiary-fixed-dim"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Đơn đang xử lý</span>
                    <div class="w-9 h-9 rounded-full bg-tertiary-fixed text-tertiary flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">hourglass_top</span></div>
                </div>
                <p class="font-mono text-2xl font-bold text-on-surface mb-0"><c:out value="${not empty stats ? stats.pendingOrders() : 0}"/></p>
            </div>
        </div>

        <div class="bg-surface-container-lowest border border-outline-variant/60 rounded-xl overflow-hidden flex flex-col shadow-sm">
            <div class="h-1 bg-primary-fixed"></div>
            <div class="p-5 flex-1 flex flex-col justify-between gap-4">
                <div class="flex items-center justify-between">
                    <span class="font-label-md text-label-md text-on-surface-variant">Đổi trả chờ duyệt</span>
                    <div class="w-9 h-9 rounded-full bg-primary-fixed text-primary flex items-center justify-center"><span class="material-symbols-outlined text-[20px]">assignment_return</span></div>
                </div>
                <div>
                    <p class="font-mono text-2xl font-bold text-on-surface mb-0"><c:out value="${not empty stats ? stats.pendingReturns() : 0}"/></p>
                    <p class="text-[11px] text-on-surface-variant mt-1 mb-0">Cảnh báo tồn thấp: <strong class="font-mono"><c:out value="${not empty stats ? stats.lowStockCount() : 0}"/></strong> dòng kho</p>
                </div>
            </div>
        </div>
    </section>

    <!-- 2-Column Analytics Row (7:5 ratio from Stitch 14 + Real Top 5 Table) -->
    <section class="grid grid-cols-1 lg:grid-cols-12 gap-6">
        <div class="lg:col-span-7 bg-surface-container-lowest border border-outline-variant/60 rounded-xl p-6 flex flex-col justify-between shadow-sm">
            <div class="flex flex-wrap items-start justify-between gap-4 mb-6">
                <div>
                    <h2 class="font-title-md text-title-md text-on-surface mb-0">Biểu đồ nhịp doanh thu tuần</h2>
                    <p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5 mb-0">Đơn vị: triệu đồng</p>
                </div>
                <div class="flex items-center gap-4 text-[11px] text-on-surface-variant">
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-primary-fixed-dim inline-block"></span>Ngày thường</span>
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-[#14B8A6] inline-block"></span>Cao điểm</span>
                </div>
            </div>
            <div class="h-56 flex items-end justify-between gap-3 sm:gap-4 pt-6 pb-2 px-2 border-b border-outline-variant/50">
                <div class="flex-1 flex flex-col items-center gap-2 h-full justify-end"><div class="w-full max-w-[44px] bg-primary-fixed-dim rounded-t-lg" style="height: 55%;"></div><span class="font-mono text-[11px] text-on-surface-variant">01/12</span></div>
                <div class="flex-1 flex flex-col items-center gap-2 h-full justify-end"><div class="w-full max-w-[44px] bg-primary-fixed-dim rounded-t-lg" style="height: 64%;"></div><span class="font-mono text-[11px] text-on-surface-variant">02/12</span></div>
                <div class="flex-1 flex flex-col items-center gap-2 h-full justify-end"><div class="w-full max-w-[44px] bg-primary-fixed-dim rounded-t-lg" style="height: 59%;"></div><span class="font-mono text-[11px] text-on-surface-variant">03/12</span></div>
                <div class="flex-1 flex flex-col items-center gap-2 h-full justify-end"><div class="w-full max-w-[44px] bg-primary-fixed-dim rounded-t-lg" style="height: 75%;"></div><span class="font-mono text-[11px] text-on-surface-variant">04/12</span></div>
                <div class="flex-1 flex flex-col items-center gap-2 h-full justify-end"><div class="w-full max-w-[44px] bg-[#14B8A6] rounded-t-lg" style="height: 95%;"></div><span class="font-mono text-[11px] text-[#0F766E] font-bold">05/12</span></div>
                <div class="flex-1 flex flex-col items-center gap-2 h-full justify-end"><div class="w-full max-w-[44px] bg-primary-fixed-dim rounded-t-lg" style="height: 72%;"></div><span class="font-mono text-[11px] text-on-surface-variant">06/12</span></div>
            </div>
        </div>

        <div class="lg:col-span-5 bg-surface-container-lowest border border-outline-variant/60 rounded-xl p-6 shadow-sm">
            <h2 class="font-title-md text-title-md text-on-surface mb-4">Top sản phẩm theo doanh thu đơn hàng</h2>
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                    <tr class="border-b border-outline-variant/60 text-on-surface-variant text-[11px]">
                        <th class="py-2 pr-2 w-8">#</th>
                        <th class="py-2 px-2">Sản phẩm</th>
                        <th class="py-2 pl-2 text-right">Doanh thu</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40 text-xs">
                    <c:forEach var="tp" items="${stats.topProducts()}" varStatus="st">
                        <tr>
                            <td class="py-2.5 pr-2"><span class="w-6 h-6 rounded-full bg-primary-fixed text-primary font-mono text-[11px] font-bold inline-flex items-center justify-center">${st.index + 1}</span></td>
                            <td class="py-2.5 px-2 text-on-surface font-medium"><c:out value="${tp.productName()}"/> <span class="text-on-surface-variant">(${tp.units()})</span></td>
                            <td class="py-2.5 pl-2 text-right font-mono font-semibold text-primary"><c:out value="${tp.revenueFormatted}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <!-- Role Notice (Lucian #072) -->
    <div class="ux u072">
        <ul class="u072-list">
            <li class="u072-it"><div><div class="u072-a" role="status" style="--c:var(--ux-accent)"><span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 7.5v4M8 4.8h.01"/></svg></span><div class="u072-tx"><b>Quy định phân quyền tài khoản</b><p>Đăng ký công khai và Google OAuth2 chỉ tạo tài khoản <span class="font-mono">CUSTOMER</span>. Tài khoản <span class="font-mono">STAFF</span> do <span class="font-mono">ADMIN</span> cấp và gán chi nhánh trực tiếp.</p></div><button class="u072-x" type="button" aria-label="Đóng"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button></div></div></li>
        </ul>
    </div>
</div>
</body>
</html>
