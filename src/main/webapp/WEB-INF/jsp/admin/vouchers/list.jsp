<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Mã giảm giá - TechCommerce Admin</title>
</head>
<body>
<div class="space-y-6">
    <div>
        <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Quản lý mã giảm giá (Voucher)</h1>
        <p class="text-xs text-on-surface-variant mb-0">Tạo mã ưu đãi cho đơn nhận tại quầy 15 phút, thanh toán VNPay hoặc chiến dịch khai trương chi nhánh.</p>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        <!-- Create Form -->
        <aside class="xl:col-span-4 rounded-2xl bg-surface-container-lowest border border-surface-container-high p-5 space-y-3.5 shadow-sm text-xs">
            <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Tạo mã ưu đãi mới</h2>
            <div>
                <label class="block font-semibold text-on-surface mb-1">Mã voucher</label>
                <input type="text" placeholder="VD: TET2026" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono uppercase text-on-surface">
            </div>
            <div class="grid grid-cols-2 gap-2.5">
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Mức giảm</label>
                    <input type="text" placeholder="500.000đ" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
                </div>
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Đơn tối thiểu</label>
                    <input type="text" placeholder="10.000.000đ" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
                </div>
            </div>
            <div class="grid grid-cols-2 gap-2.5">
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Giới hạn lượt</label>
                    <input type="number" value="200" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
                </div>
                <div>
                    <label class="block font-semibold text-on-surface mb-1">Hạn sử dụng</label>
                    <input type="text" value="31/12/2026" class="w-full h-9 px-3 rounded-xl border border-surface-container-high bg-surface font-mono text-on-surface">
                </div>
            </div>
            <button type="button" onclick="this.textContent='Đã phát hành voucher'; this.disabled=true;"
                    class="w-full h-10 rounded-xl bg-primary-container hover:bg-primary text-white font-semibold border-0 transition-colors">
                Phát hành mã giảm giá
            </button>
        </aside>

        <!-- Voucher Table -->
        <div class="xl:col-span-8 rounded-2xl bg-surface-container-lowest border border-surface-container-high overflow-hidden shadow-sm">
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse min-w-[580px] text-xs">
                    <thead>
                    <tr class="border-b border-surface-container bg-surface-container-low/60 text-on-surface-variant">
                        <th class="py-3 px-4 font-semibold">Mã</th>
                        <th class="py-3 px-4 font-semibold">Ưu đãi &amp; Điều kiện</th>
                        <th class="py-3 px-4 font-semibold">Đã dùng</th>
                        <th class="py-3 px-4 font-semibold">Hạn dùng</th>
                        <th class="py-3 px-4 font-semibold text-right">Trạng thái</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-surface-container">
                    <c:forEach var="v" items="${vouchers}">
                        <tr class="hover:bg-surface-container-low/40">
                            <td class="py-3.5 px-4 font-mono font-bold text-primary"><c:out value="${v.code()}"/></td>
                            <td class="py-3.5 px-4">
                                <div class="font-semibold text-on-surface"><c:out value="${v.discountText()}"/> · <c:out value="${v.minOrderText()}"/></div>
                                <div class="text-[11px] text-on-surface-variant mt-0.5"><c:out value="${v.description()}"/></div>
                            </td>
                            <td class="py-3.5 px-4 font-mono text-on-surface"><c:out value="${v.usageText()}"/></td>
                            <td class="py-3.5 px-4 font-mono text-on-surface-variant"><c:out value="${v.validUntil()}"/></td>
                            <td class="py-3.5 px-4 text-right">
                                <span class="px-2.5 py-0.5 rounded-full ${v.statusKey() == 'ACTIVE' ? 'tc-mint-pill' : 'bg-surface-container text-on-surface-variant'} text-[11px] font-semibold">
                                    <c:out value="${v.statusLabel()}"/>
                                </span>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
</body>
</html>
