<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đặt hàng thành công - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<section class="w-full py-10 px-4 sm:px-6 lg:px-8 bg-surface">
    <div class="max-w-2xl mx-auto">
        <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high p-6 sm:p-8 space-y-6 shadow-sm">
            <div class="text-center space-y-3">
                <div class="w-14 h-14 mx-auto rounded-2xl tc-mint-pill inline-flex items-center justify-center">
                    <span class="material-symbols-outlined text-[32px]">check_circle</span>
                </div>
                <div class="space-y-1">
                    <span class="inline-flex px-3 py-0.5 rounded-full tc-branch-chip font-mono text-xs font-bold">
                        MÃ ĐƠN: <c:out value="${orderCode}"/>
                    </span>
                    <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface mb-0">
                        Thanh toán VNPay &amp; giữ máy thành công
                    </h1>
                    <p class="text-xs text-on-surface-variant mb-0">
                        Chi nhánh đã nhận thông tin và đang chuẩn bị thiết bị nguyên seal tại quầy.
                    </p>
                </div>
            </div>

            <div class="rounded-xl bg-surface-container-low p-4 grid grid-cols-1 sm:grid-cols-3 gap-3 text-xs">
                <div>
                    <div class="text-on-surface-variant">Hình thức</div>
                    <div class="font-semibold text-on-surface mt-0.5">Nhận tại quầy (15')</div>
                </div>
                <div>
                    <div class="text-on-surface-variant">Chi nhánh giữ máy</div>
                    <div class="font-mono font-semibold text-on-surface mt-0.5">
                        <c:out value="${not empty currentStore ? currentStore.code : 'HN-01'}"/> · Cầu Giấy
                    </div>
                </div>
                <div>
                    <div class="text-on-surface-variant">Hạn giữ đơn</div>
                    <div class="font-mono font-semibold text-secondary mt-0.5">24 giờ (Miễn phí)</div>
                </div>
            </div>

            <div class="border-t border-b border-surface-container py-4 space-y-2.5 text-xs">
                <c:forEach var="item" items="${orderItems}">
                    <div class="flex items-center justify-between gap-3">
                        <div>
                            <div class="font-semibold text-on-surface"><c:out value="${item.name()}"/></div>
                            <div class="font-mono text-[11px] text-on-surface-variant"><c:out value="${item.sku()}"/> × 1</div>
                        </div>
                        <span class="font-mono font-bold text-primary"><c:out value="${item.priceText()}"/></span>
                    </div>
                </c:forEach>
            </div>

            <div class="flex flex-col sm:flex-row items-center justify-center gap-3">
                <a href="${ctx}/orders"
                   class="w-full sm:w-auto px-5 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold inline-flex items-center justify-center gap-2 text-decoration-none transition-colors">
                    <span class="material-symbols-outlined text-[18px]">package_2</span>
                    <span>Theo dõi đơn hàng</span>
                </a>
                <a href="${ctx}/products"
                   class="w-full sm:w-auto px-5 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface text-xs font-semibold inline-flex items-center justify-center text-decoration-none transition-colors">
                    Tiếp tục mua sắm
                </a>
            </div>
        </div>
    </div>
</section>
</body>
</html>
