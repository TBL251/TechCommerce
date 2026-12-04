<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Mã giảm giá (Voucher) - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <!-- Header -->
    <div>
        <h1 class="text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
            Quản lý Mã giảm giá &amp; Khuyến mãi (Voucher)
        </h1>
        <p class="text-xs text-on-surface-variant mb-0">
            Cấu hình mã giảm giá theo phần trăm (PERCENT) hoặc số tiền cố định (FIXED), giới hạn chi nhánh áp dụng và kiểm soát lượt dùng nguyên tử.
        </p>
    </div>

    <c:if test="${not empty error}">
        <div class="p-3 rounded-xl bg-error-container text-on-error-container text-xs font-medium flex items-center gap-2" role="alert">
            <span class="material-symbols-outlined text-[18px] shrink-0">error</span>
            <span><c:out value="${error}"/></span>
        </div>
    </c:if>
    <c:if test="${not empty message}">
        <div class="p-3 rounded-xl bg-tertiary-fixed/40 text-tertiary text-xs font-medium flex items-center gap-2" role="status">
            <span class="material-symbols-outlined text-[18px] shrink-0">check_circle</span>
            <span><c:out value="${message}"/></span>
        </div>
    </c:if>

    <!-- Create Voucher Card -->
    <section class="p-6 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high space-y-4">
        <div class="flex items-center gap-2">
            <span class="material-symbols-outlined text-primary-container text-[22px]">confirmation_number</span>
            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Tạo mã giảm giá mới</h2>
        </div>

        <form action="${pageContext.request.contextPath}/admin/vouchers" method="post" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-12 gap-3 items-end">
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>
            <div class="lg:col-span-2">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vCode">Mã Voucher</label>
                <input id="vCode" name="code" type="text" required placeholder="TECH500K"
                       class="w-full h-10 px-3.5 text-xs font-mono uppercase rounded-lg bg-surface-container-low text-on-surface border-0"/>
            </div>
            <div class="lg:col-span-4">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vDesc">Mô tả ưu đãi</label>
                <input id="vDesc" name="description" type="text" required placeholder="Giảm 500.000đ cho đơn từ 15 triệu"
                       class="w-full h-10 px-3.5 text-xs rounded-lg bg-surface-container-low text-on-surface border-0"/>
            </div>
            <div class="lg:col-span-2">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vType">Loại giảm</label>
                <select id="vType" name="discountType" required
                        class="w-full h-10 px-3 text-xs rounded-lg bg-surface-container-low text-on-surface border-0">
                    <option value="FIXED">Số tiền (FIXED)</option>
                    <option value="PERCENT">Phần trăm (PERCENT)</option>
                </select>
            </div>
            <div class="lg:col-span-2">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vVal">Giá trị giảm</label>
                <input id="vVal" name="discountValue" type="number" min="1" step="any" required placeholder="500000"
                       class="w-full h-10 px-3 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
            </div>
            <div class="lg:col-span-2">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vMin">Đơn tối thiểu (VNĐ)</label>
                <input id="vMin" name="minOrderAmount" type="number" min="0" step="1000" value="0"
                       class="w-full h-10 px-3 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
            </div>

            <div class="lg:col-span-2">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vMax">Giảm tối đa (VNĐ)</label>
                <input id="vMax" name="maxDiscountAmount" type="number" min="0" step="1000" placeholder="Không giới hạn"
                       class="w-full h-10 px-3 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
            </div>
            <div class="lg:col-span-3">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vStore">Phạm vi chi nhánh</label>
                <select id="vStore" name="storeId"
                        class="w-full h-10 px-3 text-xs rounded-lg bg-surface-container-low text-on-surface border-0">
                    <option value="">Toàn hệ thống (3 miền)</option>
                    <c:forEach var="st" items="${stores}">
                        <option value="${st.id}"><c:out value="${st.code}"/> · <c:out value="${st.name}"/></option>
                    </c:forEach>
                </select>
            </div>
            <div class="lg:col-span-2">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vLimit">Giới hạn lượt dùng</label>
                <input id="vLimit" name="usageLimit" type="number" min="1" value="100" required
                       class="w-full h-10 px-3 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
            </div>
            <div class="lg:col-span-3">
                <label class="block text-xs font-semibold text-on-surface mb-1" for="vEnd">Ngày hết hạn</label>
                <input id="vEnd" name="endsAtDate" type="date"
                       class="w-full h-10 px-3 text-xs font-mono rounded-lg bg-surface-container-low text-on-surface border-0"/>
            </div>
            <div class="lg:col-span-2">
                <button type="submit"
                        class="w-full h-10 px-4 rounded-lg bg-primary-container hover:bg-primary text-on-primary text-xs font-semibold shadow-sm border-0">
                    + Tạo Voucher
                </button>
            </div>
        </form>
    </section>

    <!-- Vouchers Table -->
    <section class="rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high overflow-hidden flex flex-col">
        <div class="p-5 border-b border-surface-container flex items-center justify-between">
            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Danh sách Mã giảm giá</h2>
            <span class="text-xs font-mono text-on-surface-variant">Tổng: <c:out value="${not empty vouchers ? vouchers.size() : 0}"/></span>
        </div>

        <div class="overflow-x-auto">
            <table class="w-full text-left text-xs mb-0">
                <thead>
                <tr class="bg-surface-container text-on-surface-variant font-label text-[11px] uppercase tracking-wider font-semibold">
                    <th class="py-3 px-4 pl-6">Mã Code</th>
                    <th class="py-3 px-4">Mô tả &amp; Điều kiện</th>
                    <th class="py-3 px-4">Mức giảm</th>
                    <th class="py-3 px-4">Chi nhánh</th>
                    <th class="py-3 px-4">Đã dùng / Giới hạn</th>
                    <th class="py-3 px-4">Trạng thái</th>
                    <th class="py-3 px-4 pr-6 text-right">Thao tác</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-surface-container-low">
                <c:forEach var="v" items="${vouchers}">
                    <tr class="hover:bg-surface-container-low/60 transition-colors">
                        <td class="py-3.5 px-4 pl-6">
                            <span class="px-2.5 py-1 rounded-lg bg-primary-fixed text-primary font-mono font-bold text-xs">
                                <c:out value="${v.code}"/>
                            </span>
                        </td>
                        <td class="py-3.5 px-4">
                            <div class="font-semibold text-on-surface"><c:out value="${v.description}"/></div>
                            <div class="text-[11px] text-on-surface-variant font-mono">
                                Đơn tối thiểu: <fmt:formatNumber value="${v.minOrderAmount}" type="number" groupingUsed="true"/>₫
                            </div>
                        </td>
                        <td class="py-3.5 px-4 font-mono font-bold text-primary-container">
                            <c:choose>
                                <c:when test="${v.discountType == 'PERCENT'}">
                                    -<c:out value="${v.discountValue}"/>%
                                    <c:if test="${not empty v.maxDiscountAmount}">
                                        <div class="text-[10px] font-normal text-on-surface-variant">
                                            Tối đa <fmt:formatNumber value="${v.maxDiscountAmount}" type="number" groupingUsed="true"/>₫
                                        </div>
                                    </c:if>
                                </c:when>
                                <c:otherwise>
                                    -<fmt:formatNumber value="${v.discountValue}" type="number" groupingUsed="true"/>₫
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="py-3.5 px-4">
                            <c:choose>
                                <c:when test="${not empty v.storeId}">
                                    <span class="font-mono text-[11px] text-on-surface">Chi nhánh #<c:out value="${v.storeId}"/></span>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-[11px] font-semibold text-tertiary">Toàn hệ thống</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="py-3.5 px-4 font-mono">
                            <strong><c:out value="${v.usedCount}"/></strong> / <c:out value="${v.usageLimit}"/>
                        </td>
                        <td class="py-3.5 px-4">
                            <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold ${v.active ? 'bg-tertiary-fixed/40 text-tertiary' : 'bg-error-container text-on-error-container'}">
                                <c:out value="${v.active ? 'Đang mở' : 'Tạm khóa'}"/>
                            </span>
                        </td>
                        <td class="py-3.5 px-4 pr-6 text-right">
                            <form action="${pageContext.request.contextPath}/admin/vouchers/${v.id}/toggle" method="post" class="inline">
                                <c:if test="${not empty _csrf}">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                </c:if>
                                <button type="submit"
                                        class="px-3 py-1.5 rounded-lg text-[11px] font-semibold bg-surface-container hover:bg-error-container hover:text-on-error-container text-on-surface-variant border-0">
                                    <c:out value="${v.active ? 'Tạm khóa' : 'Kích hoạt'}"/>
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </section>
</div>
</body>
</html>
