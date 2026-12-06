<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Báo cáo &amp; Vận hành Chi nhánh - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <!-- Header Banner -->
    <section class="p-5 sm:p-6 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div class="space-y-1">
            <div class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full tc-branch-chip text-[11px] font-mono font-bold">
                <span class="material-symbols-outlined text-[14px]">verified_user</span>
                <span>VAI TRÒ: <c:out value="${currentUser.role}"/></span>
            </div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-0">
                Báo cáo &amp; Vận hành Chi nhánh
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Xin chào <strong><c:out value="${currentUser.fullName}"/></strong> (<span class="font-mono"><c:out value="${currentUser.email}"/></span>).
                <c:if test="${not empty currentUser.storeId}">
                    <c:forEach var="st" items="${stores}">
                        <c:if test="${st.id == currentUser.storeId}">
                            Chi nhánh phân công: <strong><c:out value="${st.code}"/> · <c:out value="${st.name}"/></strong> (<c:out value="${st.address}"/>).
                        </c:if>
                    </c:forEach>
                </c:if>
            </p>
        </div>

        <c:if test="${currentUser.role == 'ADMIN'}">
            <a href="${pageContext.request.contextPath}/admin/users"
               class="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold text-decoration-none shadow-sm transition-colors shrink-0">
                <span class="material-symbols-outlined text-[18px]">person_add</span>
                <span>Quản lý Nhân sự</span>
            </a>
        </c:if>
    </section>

    <!-- Role Provisioning Notice (Lucian #072 Collapsing Alert) -->
    <!-- Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072 -->
    <div class="ux u072">
        <ul class="u072-list">
            <li class="u072-it">
                <div>
                    <div class="u072-a" role="status" style="--c:var(--ux-accent)">
                        <span class="u072-ic" aria-hidden="true">
                            <svg viewBox="0 0 16 16"><path d="M8 7.5v4M8 4.8h.01"/></svg>
                        </span>
                        <div class="u072-tx">
                            <b>Quy định phân quyền tài khoản</b>
                            <p>Trang đăng ký công khai (<span class="font-mono">/auth/register</span>) và Google OAuth2 chỉ tạo tài khoản Khách hàng (<span class="font-mono">CUSTOMER</span>). Tài khoản Nhân viên (<span class="font-mono">STAFF</span>) do Quản trị viên (<span class="font-mono">ADMIN</span>) cấp và gán chi nhánh trực tiếp.</p>
                        </div>
                        <button class="u072-x" type="button" aria-label="Đóng thông báo phân quyền">
                            <svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg>
                        </button>
                    </div>
                </div>
            </li>
        </ul>
    </div>

    <!-- 4 Minimalist KPI Cards (Stitch 14) -->
    <section class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <div class="p-4 sm:p-5 rounded-2xl bg-surface-container-lowest border border-surface-container-high border-t-2 border-t-[#3B82F6] shadow-sm space-y-1">
            <div class="text-xs font-medium text-on-surface-variant">Doanh thu tháng</div>
            <div class="font-mono text-xl font-bold text-on-surface">1,48 tỷ ₫</div>
            <div class="text-[11px] font-semibold text-secondary">+14,2% so với tháng trước</div>
        </div>
        <div class="p-4 sm:p-5 rounded-2xl bg-surface-container-lowest border border-surface-container-high border-t-2 border-t-[#14B8A6] shadow-sm space-y-1">
            <div class="text-xs font-medium text-on-surface-variant">Đơn nhận quầy 15'</div>
            <div class="font-mono text-xl font-bold text-on-surface">68 đơn</div>
            <div class="text-[11px] text-on-surface-variant">96% đúng hẹn tại 3 CN</div>
        </div>
        <div class="p-4 sm:p-5 rounded-2xl bg-surface-container-lowest border border-surface-container-high border-t-2 border-t-[#06B6D4] shadow-sm space-y-1">
            <div class="text-xs font-medium text-on-surface-variant">SKU cảnh báo tồn thấp</div>
            <div class="font-mono text-xl font-bold text-on-surface">05 SKU</div>
            <div class="text-[11px] text-primary font-medium">Ưu tiên bổ sung DN-01</div>
        </div>
        <div class="p-4 sm:p-5 rounded-2xl bg-surface-container-lowest border border-surface-container-high border-t-2 border-t-[#6366F1] shadow-sm space-y-1">
            <div class="text-xs font-medium text-on-surface-variant">Đổi trả 7 ngày chờ duyệt</div>
            <div class="font-mono text-xl font-bold text-on-surface">03 phiếu</div>
            <div class="text-[11px] text-on-surface-variant">Tỷ lệ hoàn toàn chuỗi 0,8%</div>
        </div>
    </section>

    <!-- Revenue Chart & Top 5 SKUs (Stitch 14) -->
    <section class="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div class="xl:col-span-7 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 shadow-sm space-y-4">
            <div class="flex items-center justify-between gap-2">
                <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Doanh thu 7 ngày gần nhất</h2>
                <span class="font-mono text-[11px] text-on-surface-variant">Đơn vị: triệu ₫</span>
            </div>
            <div class="grid grid-cols-7 gap-2 items-end h-40 pt-4 text-center">
                <div class="flex flex-col items-center gap-1.5 h-full justify-end">
                    <div class="w-full max-w-[32px] rounded-t-lg bg-primary-fixed-dim" style="height: 52%;"></div>
                    <span class="font-mono text-[10px] text-on-surface-variant">T2</span>
                </div>
                <div class="flex flex-col items-center gap-1.5 h-full justify-end">
                    <div class="w-full max-w-[32px] rounded-t-lg bg-primary-fixed-dim" style="height: 64%;"></div>
                    <span class="font-mono text-[10px] text-on-surface-variant">T3</span>
                </div>
                <div class="flex flex-col items-center gap-1.5 h-full justify-end">
                    <div class="w-full max-w-[32px] rounded-t-lg bg-primary-container" style="height: 78%;"></div>
                    <span class="font-mono text-[10px] text-on-surface-variant">T4</span>
                </div>
                <div class="flex flex-col items-center gap-1.5 h-full justify-end">
                    <div class="w-full max-w-[32px] rounded-t-lg bg-primary-fixed-dim" style="height: 60%;"></div>
                    <span class="font-mono text-[10px] text-on-surface-variant">T5</span>
                </div>
                <div class="flex flex-col items-center gap-1.5 h-full justify-end">
                    <div class="w-full max-w-[32px] rounded-t-lg bg-primary-container" style="height: 86%;"></div>
                    <span class="font-mono text-[10px] text-on-surface-variant">T6</span>
                </div>
                <div class="flex flex-col items-center gap-1.5 h-full justify-end">
                    <div class="w-full max-w-[32px] rounded-t-lg bg-[#14B8A6]" style="height: 100%;"></div>
                    <span class="font-mono text-[10px] font-bold text-[#0F766E]">T7</span>
                </div>
                <div class="flex flex-col items-center gap-1.5 h-full justify-end">
                    <div class="w-full max-w-[32px] rounded-t-lg bg-primary-container" style="height: 74%;"></div>
                    <span class="font-mono text-[10px] text-on-surface-variant">CN</span>
                </div>
            </div>
        </div>

        <div class="xl:col-span-5 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 shadow-sm space-y-3">
            <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Top 5 sản phẩm bán chạy</h2>
            <div class="divide-y divide-surface-container text-xs">
                <div class="py-2 flex items-center justify-between gap-2">
                    <span class="font-medium text-on-surface truncate">MacBook Pro 14 M4 16GB</span>
                    <span class="font-mono font-bold text-primary shrink-0">42 máy</span>
                </div>
                <div class="py-2 flex items-center justify-between gap-2">
                    <span class="font-medium text-on-surface truncate">iPhone 16 Pro 256GB Titan</span>
                    <span class="font-mono font-bold text-primary shrink-0">38 máy</span>
                </div>
                <div class="py-2 flex items-center justify-between gap-2">
                    <span class="font-medium text-on-surface truncate">Dell UltraSharp U2723QE 4K</span>
                    <span class="font-mono font-bold text-primary shrink-0">29 máy</span>
                </div>
                <div class="py-2 flex items-center justify-between gap-2">
                    <span class="font-medium text-on-surface truncate">ASUS Dual RTX 4070 SUPER</span>
                    <span class="font-mono font-bold text-primary shrink-0">24 máy</span>
                </div>
                <div class="py-2 flex items-center justify-between gap-2">
                    <span class="font-medium text-on-surface truncate">MacBook Air 13 M3 16GB</span>
                    <span class="font-mono font-bold text-primary shrink-0">21 máy</span>
                </div>
            </div>
        </div>
    </section>

    <!-- Branch Operations Grid -->
    <section class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
        <a href="${pageContext.request.contextPath}/admin/orders"
           class="p-5 rounded-2xl bg-surface-container-lowest shadow-sm hover:shadow-md border border-surface-container-high border-t-2 border-t-[#3B82F6] text-decoration-none transition-all flex flex-col justify-between gap-3">
            <div class="flex items-center justify-between">
                <div class="w-10 h-10 rounded-xl bg-primary-fixed text-primary flex items-center justify-center">
                    <span class="material-symbols-outlined text-[22px]">receipt_long</span>
                </div>
                <span class="font-mono text-[11px] text-on-surface-variant">STAFF / ADMIN</span>
            </div>
            <div>
                <h2 class="text-base font-headline font-bold text-on-surface mb-1">Đơn hàng chi nhánh</h2>
                <p class="text-xs text-on-surface-variant mb-0">Tiếp nhận, xác nhận thanh toán và xử lý đơn nhận tại quầy 15 phút.</p>
            </div>
        </a>

        <a href="${pageContext.request.contextPath}/admin/inventory"
           class="p-5 rounded-2xl bg-surface-container-lowest shadow-sm hover:shadow-md border border-surface-container-high border-t-2 border-t-[#14B8A6] text-decoration-none transition-all flex flex-col justify-between gap-3">
            <div class="flex items-center justify-between">
                <div class="w-10 h-10 rounded-xl tc-mint-pill flex items-center justify-center">
                    <span class="material-symbols-outlined text-[22px]">inventory_2</span>
                </div>
                <span class="font-mono text-[11px] text-on-surface-variant">STAFF / ADMIN</span>
            </div>
            <div>
                <h2 class="text-base font-headline font-bold text-on-surface mb-1">Tồn kho SKU chi nhánh</h2>
                <p class="text-xs text-on-surface-variant mb-0">Kiểm tra và cập nhật số lượng tồn kho thực tế tại showroom phụ trách.</p>
            </div>
        </a>

        <a href="${pageContext.request.contextPath}/admin/returns"
           class="p-5 rounded-2xl bg-surface-container-lowest shadow-sm hover:shadow-md border border-surface-container-high border-t-2 border-t-[#06B6D4] text-decoration-none transition-all flex flex-col justify-between gap-3">
            <div class="flex items-center justify-between">
                <div class="w-10 h-10 rounded-xl bg-[#ECFEFF] text-[#0891B2] flex items-center justify-center">
                    <span class="material-symbols-outlined text-[22px]">assignment_return</span>
                </div>
                <span class="font-mono text-[11px] text-on-surface-variant">STAFF / ADMIN</span>
            </div>
            <div>
                <h2 class="text-base font-headline font-bold text-on-surface mb-1">Yêu cầu đổi trả 7 ngày</h2>
                <p class="text-xs text-on-surface-variant mb-0">Thẩm định tình trạng thiết bị và duyệt yêu cầu đổi trả tại chi nhánh.</p>
            </div>
        </a>
    </section>
</div>
</body>
</html>
