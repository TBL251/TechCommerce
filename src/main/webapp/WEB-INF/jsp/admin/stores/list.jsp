<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Hệ thống Chi nhánh - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">Quản trị hệ thống chi nhánh</h1>
            <p class="text-xs text-on-surface-variant mb-0">Quản lý <strong class="font-mono text-on-surface">${fn:length(stores)}</strong> showroom thực tế trong DB (thêm mới, chỉnh sửa, bật/tắt chi nhánh).</p>
        </div>
        <button type="button" id="open-create-store-btn"
                class="h-10 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold inline-flex items-center gap-1.5 border-0 shadow-sm shrink-0 self-start sm:self-auto"
                style="cursor:pointer;">
            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">add_location_alt</span>
            <span>Thêm chi nhánh</span>
        </button>
    </div>

    <div class="w-full rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden shadow-sm">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[640px] text-xs">
                <thead>
                <tr class="border-b border-outline-variant/60 bg-surface-container-low/60 text-on-surface-variant">
                    <th class="py-3 px-4 font-semibold">Mã CN</th>
                    <th class="py-3 px-4 font-semibold">Tên &amp; Địa chỉ showroom</th>
                    <th class="py-3 px-4 font-semibold">Giờ mở cửa</th>
                    <th class="py-3 px-4 font-semibold">Hotline</th>
                    <th class="py-3 px-4 font-semibold text-right">Trạng thái</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-outline-variant/40">
                <c:forEach var="st" items="${stores}">
                    <tr class="hover:bg-surface-container-low/40">
                        <td class="py-3.5 px-4 font-mono font-bold text-primary"><c:out value="${st.code}"/></td>
                        <td class="py-3.5 px-4">
                            <div class="flex items-center gap-2.5">
                                <c:if test="${not empty st.imageUrl}">
                                    <img src="<c:out value='${st.imageUrl}'/>" alt="<c:out value='${st.name}'/>" class="w-9 h-9 rounded-lg object-contain p-0.5 bg-white border border-outline-variant/50 shrink-0"/>
                                </c:if>
                                <div>
                                    <div class="font-semibold text-on-surface"><c:out value="${st.name}"/> (<c:out value="${st.city}"/>)</div>
                                    <div class="text-[11px] text-on-surface-variant mt-0.5"><c:out value="${st.address}"/></div>
                                </div>
                            </div>
                        </td>
                        <td class="py-3.5 px-4 font-mono text-on-surface-variant"><c:out value="${st.openingHours}"/></td>
                        <td class="py-3.5 px-4 font-mono text-on-surface"><c:out value="${st.phone}"/></td>
                        <td class="py-3.5 px-4 text-right">
                            <form action="${ctx}/admin/stores/${st.id}/toggle" method="post" class="inline m-0">
                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                <button type="submit" class="px-2.5 py-1 rounded-full ${st.active ? 'tc-mint-pill' : 'bg-surface-container text-on-surface-variant'} text-[11px] font-semibold border-0">
                                    ${st.active ? 'Đang mở' : 'Tạm đóng'}
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<div id="admin-create-store-modal" role="dialog" aria-modal="true" aria-labelledby="admin-create-store-title"
     class="tc-admin-modal-overlay">
    <div class="tc-admin-modal-dialog border border-outline-variant" style="max-width:560px;">
        <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
            <h2 id="admin-create-store-title" class="text-base font-headline font-bold text-on-surface mb-0">Thêm / Cập nhật chi nhánh</h2>
            <button type="button" data-close-modal="admin-create-store-modal" aria-label="Đóng"
                    class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                    style="cursor:pointer;">×</button>
        </div>
        <form action="${ctx}/admin/stores" method="post" enctype="multipart/form-data" class="p-5 space-y-3 text-xs m-0 overflow-y-auto">
            <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
            <div class="grid grid-cols-2 gap-2.5">
                <div>
                    <label for="store-code" class="block font-semibold text-on-surface mb-1">Mã chi nhánh</label>
                    <input id="store-code" name="code" type="text" required placeholder="VD: CT-01" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono uppercase text-on-surface">
                </div>
                <div>
                    <label for="store-city" class="block font-semibold text-on-surface mb-1">Thành phố</label>
                    <input id="store-city" name="city" type="text" required placeholder="Cần Thơ" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
                </div>
            </div>
            <div>
                <label for="store-name" class="block font-semibold text-on-surface mb-1">Tên showroom</label>
                <input id="store-name" name="name" type="text" required placeholder="TechCommerce Cần Thơ" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
            </div>
            <div>
                <label for="store-address" class="block font-semibold text-on-surface mb-1">Địa chỉ chi tiết</label>
                <input id="store-address" name="address" type="text" required placeholder="88 Đường 30/4, Ninh Kiều" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface text-on-surface">
            </div>
            <div class="grid grid-cols-2 gap-2.5">
                <div>
                    <label for="store-hours" class="block font-semibold text-on-surface mb-1">Giờ mở cửa</label>
                    <input id="store-hours" name="openingHours" type="text" placeholder="08:30 - 21:30" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface">
                </div>
                <div>
                    <label for="store-phone" class="block font-semibold text-on-surface mb-1">Hotline</label>
                    <input id="store-phone" name="phone" type="text" placeholder="02923888999" class="w-full h-9 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-on-surface">
                </div>
            </div>
            <div>
                <label for="store-image-file" class="block font-semibold text-on-surface mb-1">Ảnh showroom (JPG, PNG, WEBP ≤ 5MB)</label>
                <input id="store-image-file" name="imageFile" type="file" accept="image/jpeg,image/png,image/webp" data-media-guard="true" class="w-full text-[11px] text-on-surface-variant file:mr-2 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:bg-primary-fixed file:text-primary file:font-semibold">
            </div>
            <div class="flex items-center justify-end gap-2 pt-2">
                <button type="button" data-close-modal="admin-create-store-modal"
                        class="h-10 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Hủy</button>
                <button type="submit" class="h-10 px-5 rounded-xl bg-primary hover:bg-primary-container text-white font-semibold border-0 transition-colors">
                    Lưu chi nhánh vào DB
                </button>
            </div>
        </form>
    </div>
</div>

<script>
(function () {
    var modal = document.getElementById('admin-create-store-modal');
    var openBtn = document.getElementById('open-create-store-btn');
    if (!modal || !openBtn) return;
    function open() { modal.classList.add('is-open'); }
    function close() { modal.classList.remove('is-open'); }
    openBtn.addEventListener('click', open);
    modal.addEventListener('click', function (e) {
        if (e.target === modal || e.target.closest('[data-close-modal="admin-create-store-modal"]')) close();
    });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && modal.classList.contains('is-open')) close();
    });
})();
</script>
</body>
</html>
