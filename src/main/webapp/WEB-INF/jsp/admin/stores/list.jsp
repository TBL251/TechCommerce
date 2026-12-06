<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Hệ thống Chi nhánh - TechCommerce Admin</title>
</head>
<body>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Quản lý hệ thống chi nhánh</h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Tổng <strong class="font-mono text-on-surface"><c:out value="${fn:length(stores)}"/></strong> showroom đang đồng bộ dữ liệu tồn kho và nhận hàng tại quầy.
            </p>
        </div>
        <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full tc-mint-pill text-xs font-semibold self-start">
            <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
            Dữ liệu trực tiếp từ DB
        </span>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        <!-- Live Branch Table -->
        <div class="xl:col-span-8 rounded-2xl bg-surface-container-lowest border border-surface-container-high overflow-hidden shadow-sm">
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse min-w-[600px] text-xs">
                    <thead>
                    <tr class="border-b border-surface-container bg-surface-container-low/60 text-on-surface-variant">
                        <th class="py-3 px-4 font-semibold">Mã CN</th>
                        <th class="py-3 px-4 font-semibold">Tên &amp; Địa chỉ showroom</th>
                        <th class="py-3 px-4 font-semibold">Giờ mở cửa</th>
                        <th class="py-3 px-4 font-semibold">Hotline</th>
                        <th class="py-3 px-4 font-semibold text-right">Trạng thái</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-surface-container">
                    <c:forEach var="st" items="${stores}">
                        <tr class="hover:bg-surface-container-low/40 transition-colors">
                            <td class="py-3.5 px-4 font-mono font-bold text-primary"><c:out value="${st.code}"/></td>
                            <td class="py-3.5 px-4">
                                <div class="font-semibold text-on-surface"><c:out value="${st.name}"/></div>
                                <div class="text-[11px] text-on-surface-variant mt-0.5"><c:out value="${st.address}"/></div>
                            </td>
                            <td class="py-3.5 px-4 font-mono text-on-surface-variant"><c:out value="${st.openingHours}"/></td>
                            <td class="py-3.5 px-4 font-mono font-medium text-on-surface"><c:out value="${st.phone}"/></td>
                            <td class="py-3.5 px-4 text-right">
                                <span class="px-2.5 py-0.5 rounded-full ${st.active ? 'tc-mint-pill' : 'bg-surface-container text-on-surface-variant'} text-[11px] font-semibold">
                                    ${st.active ? 'Hoạt động' : 'Tạm đóng'}
                                </span>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Compact Add/Edit Branch Form -->
        <aside class="xl:col-span-4 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-4 shadow-sm">
            <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Thông tin chi nhánh nhanh</h2>
            <div class="space-y-3 text-xs">
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Mã chi nhánh</label>
                    <input type="text" placeholder="VD: CT-01" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
                </div>
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Tên showroom</label>
                    <input type="text" placeholder="Chi nhánh Cần Thơ" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface text-on-surface">
                </div>
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Địa chỉ chi tiết</label>
                    <input type="text" placeholder="Đường 30/4, Ninh Kiều, Cần Thơ" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface text-on-surface">
                </div>
                <div class="grid grid-cols-2 gap-2.5">
                    <div>
                        <label class="block font-semibold text-on-surface mb-1">Giờ mở cửa</label>
                        <input type="text" value="08:30 - 21:30" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
                    </div>
                    <div>
                        <label class="block font-semibold text-on-surface mb-1">Hotline</label>
                        <input type="text" placeholder="1900 6868" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
                    </div>
                </div>
                <button type="button" onclick="this.textContent='Đã lưu nháp chi nhánh'; this.disabled=true;"
                        class="w-full h-10 rounded-xl bg-primary-container hover:bg-primary text-white font-semibold border-0 transition-colors">
                    Lưu cấu hình chi nhánh
                </button>
            </div>
        </aside>
    </div>
</div>
</body>
</html>
