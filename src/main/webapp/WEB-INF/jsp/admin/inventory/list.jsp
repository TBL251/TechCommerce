<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Tồn kho SKU Chi nhánh - TechCommerce Admin</title>
</head>
<body>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Quản lý tồn kho SKU theo chi nhánh</h1>
            <p class="text-xs text-on-surface-variant mb-0">Kiểm tra mức tồn từng cơ sở và điều chỉnh nhanh số lượng khi nhập hàng hoặc xuất quầy.</p>
        </div>

        <!-- Lucian #039 Branch Stock Filter -->
        <div class="ux u039" data-filter-target=".inv-branch-col" data-filter-attr="branch">
            <div class="u039-tabs" role="tablist" aria-label="Chọn chi nhánh kiểm kho">
                <span class="u039-pill" aria-hidden="true"></span>
                <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả CN</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="HN-01">HN-01</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="HCM-01">HCM-01</button>
                <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="DN-01">DN-01</button>
            </div>
        </div>
    </div>

    <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high overflow-hidden shadow-sm">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[680px] text-xs">
                <thead>
                <tr class="border-b border-surface-container bg-surface-container-low/60 text-on-surface-variant">
                    <th class="py-3 px-4 font-semibold">SKU / Sản phẩm</th>
                    <th class="inv-branch-col py-3 px-4 font-semibold text-center" data-branch="HN-01">HN-01 (Hà Nội)</th>
                    <th class="inv-branch-col py-3 px-4 font-semibold text-center" data-branch="HCM-01">HCM-01 (TP.HCM)</th>
                    <th class="inv-branch-col py-3 px-4 font-semibold text-center" data-branch="DN-01">DN-01 (Đà Nẵng)</th>
                    <th class="py-3 px-4 font-semibold text-right">Cập nhật nhanh</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-surface-container">
                <c:forEach var="p" items="${products}">
                    <tr class="hover:bg-surface-container-low/40">
                        <td class="py-3 px-4">
                            <div class="font-semibold text-on-surface"><c:out value="${p.name()}"/></div>
                            <div class="font-mono text-[11px] text-primary mt-0.5"><c:out value="${p.sku()}"/></div>
                        </td>
                        <td class="inv-branch-col py-3 px-4 text-center font-mono font-bold" data-branch="HN-01">
                            <span class="px-2.5 py-0.5 rounded-full ${p.stockHn() <= 5 ? 'bg-error-container text-on-error-container' : 'tc-mint-pill'}" data-stock-val="${p.stockHn()}">${p.stockHn()}</span>
                        </td>
                        <td class="inv-branch-col py-3 px-4 text-center font-mono font-bold" data-branch="HCM-01">
                            <span class="px-2.5 py-0.5 rounded-full tc-branch-chip">${p.stockHcm()}</span>
                        </td>
                        <td class="inv-branch-col py-3 px-4 text-center font-mono font-bold" data-branch="DN-01">
                            <span class="px-2.5 py-0.5 rounded-full ${p.stockDn() <= 3 ? 'bg-error-container text-on-error-container' : 'tc-mint-pill'}">${p.stockDn()}</span>
                        </td>
                        <td class="py-3 px-4 text-right">
                            <button type="button"
                                    onclick="var tr=this.closest('tr'); var sp=tr.querySelector('[data-stock-val]'); var n=Number(sp.textContent)+1; sp.textContent=n; this.textContent='Đã +1 ('+n+')';"
                                    class="px-3 py-1 rounded-lg bg-primary-fixed hover:bg-primary-container hover:text-white text-primary text-[11px] font-semibold border-0 transition-colors">
                                +1 nhập kho
                            </button>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>
