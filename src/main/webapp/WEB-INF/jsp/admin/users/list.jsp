<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Quản trị Nhân sự &amp; Tài khoản - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <!-- Page Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
            <h1 class="text-xl sm:text-2xl font-headline font-bold text-on-surface tracking-tight mb-1">
                Nhân sự chi nhánh &amp; Tài khoản người dùng
            </h1>
            <p class="text-xs text-on-surface-variant mb-0">
                Quản lý tài khoản Quản trị viên, Nhân viên showroom và Khách hàng.
            </p>
        </div>
        <c:if test="${empty currentUser || currentUser.role == 'ADMIN'}">
            <button type="button" id="open-create-staff-btn" data-open-modal="admin-create-staff-modal"
                    class="h-10 px-4 rounded-xl bg-primary hover:bg-primary-container text-white text-xs font-semibold inline-flex items-center gap-1.5 border-0 shadow-sm shrink-0 self-start sm:self-auto"
                    style="cursor:pointer;">
                <span class="material-symbols-outlined text-[18px]" aria-hidden="true">person_add</span>
                <span>Thêm nhân sự STAFF</span>
            </button>
        </c:if>
    </div>

    <!-- Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072 -->
    <c:if test="${not empty error || not empty message}">
        <div class="ux u072">
            <ul class="u072-list">
                <c:if test="${not empty error}">
                    <li class="u072-it">
                        <div>
                            <div class="u072-a" role="alert" style="--c:var(--ux-danger)">
                                <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 4.5v4M8 11.2h.01"/></svg></span>
                                <div class="u072-tx"><b>Không thể thực hiện</b><p><c:out value="${error}"/></p></div>
                                <button class="u072-x" type="button" aria-label="Đóng thông báo lỗi"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button>
                            </div>
                        </div>
                    </li>
                </c:if>
                <c:if test="${not empty message}">
                    <li class="u072-it">
                        <div>
                            <div class="u072-a" role="status" style="--c:var(--ux-mint)">
                                <span class="u072-ic" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M4 8.4l2.6 2.6L12 5.5"/></svg></span>
                                <div class="u072-tx"><b>Cập nhật thành công</b><p><c:out value="${message}"/></p></div>
                                <button class="u072-x" type="button" aria-label="Đóng thông báo thành công"><svg viewBox="0 0 13 13"><path d="M3 3l7 7M10 3l-7 7"/></svg></button>
                            </div>
                        </div>
                    </li>
                </c:if>
            </ul>
        </div>
    </c:if>

    <!-- Staff-only read-only notice -->
    <c:if test="${not empty currentUser && currentUser.role != 'ADMIN'}">
        <section class="p-4 rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high flex items-center gap-3">
            <div class="w-10 h-10 rounded-xl bg-primary-fixed text-primary flex items-center justify-center shrink-0">
                <span class="material-symbols-outlined text-[20px]">badge</span>
            </div>
            <div>
                <div class="text-xs font-headline font-bold text-on-surface">Chế độ Nhân viên vận hành chi nhánh (STAFF)</div>
                <div class="text-[11px] text-on-surface-variant">Bạn có quyền tra cứu danh sách tài khoản. Thao tác tạo mới hoặc khóa tài khoản chỉ dành cho Quản trị viên (ADMIN).</div>
            </div>
        </section>
    </c:if>

    <!-- Data Table Container + Lucian #039 Role Filter Tabs -->
    <section class="rounded-2xl bg-surface-container-lowest shadow-sm border border-surface-container-high overflow-hidden flex flex-col">
        <div class="p-4 sm:p-5 border-b border-surface-container flex flex-col md:flex-row md:items-center justify-between gap-3">
            <div class="flex items-center gap-2.5">
                <h2 class="text-base font-headline font-bold text-on-surface mb-0">Danh sách tài khoản</h2>
                <span class="text-xs font-mono px-2 py-0.5 rounded-full bg-surface-container-low text-on-surface-variant">
                    <span id="users-visible-count"><c:out value="${not empty users ? users.size() : 0}"/></span>
                </span>
            </div>

            <!-- Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039 -->
            <div class="ux u039" data-filter-target=".admin-user-row" data-filter-attr="role" data-count-target="#users-visible-count">
                <div class="u039-tabs" role="tablist" aria-label="Lọc tài khoản theo vai trò">
                    <span class="u039-pill" aria-hidden="true"></span>
                    <button class="u039-tab" type="button" role="tab" aria-selected="true" data-filter-value="ALL">Tất cả</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="ADMIN">ADMIN</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="STAFF">STAFF</button>
                    <button class="u039-tab" type="button" role="tab" aria-selected="false" data-filter-value="CUSTOMER">Khách hàng</button>
                </div>
            </div>
        </div>

        <div class="overflow-x-auto">
            <table class="w-full text-left text-xs mb-0">
                <thead>
                <tr class="bg-surface-container-low text-on-surface-variant font-label text-[11px] uppercase tracking-wider font-semibold">
                    <th class="py-3 px-4 pl-6" scope="col">ID</th>
                    <th class="py-3 px-4" scope="col">Họ và tên &amp; Email</th>
                    <th class="py-3 px-4" scope="col">Vai trò</th>
                    <th class="py-3 px-4" scope="col">Chi nhánh phụ trách</th>
                    <th class="py-3 px-4" scope="col">Trạng thái</th>
                    <th class="py-3 px-4 pr-6 text-right" scope="col">Thao tác</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-surface-container">
                <c:forEach var="u" items="${users}">
                    <tr class="admin-user-row hover:bg-surface-container-low/60 transition-colors" data-role="<c:out value='${u.role}'/>">
                        <td class="py-3.5 px-4 pl-6 font-mono font-semibold text-primary">#<c:out value="${u.id}"/></td>
                        <td class="py-3.5 px-4">
                            <div class="font-headline font-semibold text-on-surface"><c:out value="${u.fullName}"/></div>
                            <div class="text-[11px] text-on-surface-variant font-mono"><c:out value="${u.email}"/></div>
                        </td>
                        <td class="py-3.5 px-4">
                            <c:choose>
                                <c:when test="${u.role == 'ADMIN'}">
                                    <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-[11px] font-mono font-bold tc-branch-chip">ADMIN</span>
                                </c:when>
                                <c:when test="${u.role == 'STAFF'}">
                                    <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-[11px] font-mono font-bold tc-mint-pill">STAFF</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-[11px] font-mono font-semibold bg-surface-container-low text-on-surface-variant"><c:out value="${u.role}"/></span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="py-3.5 px-4">
                            <c:choose>
                                <c:when test="${not empty u.storeId}">
                                    <c:set var="matchedStoreName" value=""/>
                                    <c:forEach var="st" items="${stores}">
                                        <c:if test="${st.id == u.storeId}">
                                            <c:set var="matchedStoreName" value="${st.code} (${st.name})"/>
                                        </c:if>
                                    </c:forEach>
                                    <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-lg text-[11px] font-mono bg-surface-container-low text-on-surface-variant">
                                        <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                                        <c:out value="${not empty matchedStoreName ? matchedStoreName : 'Chi nhánh #'.concat(u.storeId)}"/>
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-on-surface-variant">—</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="py-3.5 px-4">
                            <c:choose>
                                <c:when test="${u.enabled}">
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-medium tc-mint-pill whitespace-nowrap">
                                        <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                                        Hoạt động
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-medium bg-error-container text-on-error-container whitespace-nowrap">
                                        <span class="w-1.5 h-1.5 rounded-full bg-error"></span>
                                        Đã khóa
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="py-3.5 px-4 pr-6 text-right">
                            <c:choose>
                                <c:when test="${not empty currentUser && currentUser.id == u.id}">
                                    <span class="px-2.5 py-1 rounded-lg text-[11px] font-mono bg-surface-container-low text-on-surface-variant whitespace-nowrap">Đang đăng nhập</span>
                                </c:when>
                                <c:when test="${empty currentUser || currentUser.role == 'ADMIN'}">
                                    <form action="${pageContext.request.contextPath}/admin/users/${u.id}/toggle-status" method="post" class="inline"
                                          <c:if test="${u.enabled}">data-ux-confirm-title="Khóa tài khoản này?" data-ux-confirm-body="Người dùng sẽ không thể đăng nhập cho đến khi quản trị viên mở khóa lại." data-ux-confirm-ok="Khóa tài khoản"</c:if>>
                                        <c:if test="${not empty _csrf}">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        </c:if>
                                        <button type="submit"
                                                class="px-3 py-1.5 rounded-lg text-[11px] font-semibold transition-colors border-0 whitespace-nowrap ${u.enabled ? 'bg-surface-container-low hover:bg-error-container hover:text-on-error-container text-on-surface-variant' : 'tc-mint-pill hover:bg-secondary hover:text-white'}">
                                            <c:out value="${u.enabled ? 'Khóa tài khoản' : 'Mở khóa'}"/>
                                        </button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-[11px] font-mono text-on-surface-variant">Chỉ xem</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </section>
</div>

<c:if test="${empty currentUser || currentUser.role == 'ADMIN'}">
<div id="admin-create-staff-modal" role="dialog" aria-modal="true" aria-labelledby="admin-create-staff-title"
     class="tc-admin-modal-overlay" hidden>
    <div class="tc-admin-modal-dialog border border-outline-variant" style="max-width:540px;">
        <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-3 shrink-0">
            <h2 id="admin-create-staff-title" class="text-base font-headline font-bold text-on-surface mb-0">Cấp tài khoản Nhân viên chi nhánh (STAFF)</h2>
            <button type="button" data-close-modal="admin-create-staff-modal" aria-label="Đóng"
                    class="w-8 h-8 rounded-lg inline-flex items-center justify-center text-on-surface-variant hover:bg-surface-container-low border-0 bg-transparent text-lg leading-none shrink-0"
                    style="cursor:pointer;">×</button>
        </div>
        <form action="${pageContext.request.contextPath}/admin/users/staff" method="post" class="p-5 space-y-3.5 text-xs m-0 overflow-y-auto">
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>
            <div>
                <label class="block font-semibold text-on-surface mb-1" for="staffFullName">Họ và tên nhân viên</label>
                <input id="staffFullName" name="fullName" type="text" required autocomplete="off"
                       placeholder="Lê Hoàng Nam"
                       class="w-full h-10 px-3.5 text-xs rounded-xl border border-outline-variant bg-surface text-on-surface"/>
            </div>
            <div>
                <label class="block font-semibold text-on-surface mb-1" for="staffEmail">Email công vụ</label>
                <input id="staffEmail" name="email" type="email" required autocomplete="off" inputmode="email" spellcheck="false"
                       placeholder="staff.dn@techcommerce.store"
                       class="w-full h-10 px-3.5 text-xs font-mono rounded-xl border border-outline-variant bg-surface text-on-surface"/>
            </div>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                    <label class="block font-semibold text-on-surface mb-1" for="staffPassword">Mật khẩu khởi tạo</label>
                    <input id="staffPassword" name="password" type="password" minlength="8" required autocomplete="new-password"
                           placeholder="Tối thiểu 8 ký tự"
                           class="w-full h-10 px-3.5 text-xs rounded-xl border border-outline-variant bg-surface text-on-surface"/>
                </div>
                <div>
                    <label class="block font-semibold text-on-surface mb-1" for="staffStoreId">Chi nhánh làm việc</label>
                    <select id="staffStoreId" name="storeId" required
                            class="w-full h-10 px-3 text-xs rounded-xl border border-outline-variant bg-surface text-on-surface">
                        <option value="">Chọn chi nhánh…</option>
                        <c:forEach var="st" items="${stores}">
                            <option value="${st.id}"><c:out value="${st.code}"/> · <c:out value="${st.name}"/></option>
                        </c:forEach>
                    </select>
                </div>
            </div>
            <div class="flex items-center justify-end gap-2 pt-2">
                <button type="button" data-close-modal="admin-create-staff-modal"
                        class="h-10 px-4 rounded-xl border border-outline-variant bg-surface text-on-surface font-semibold" style="cursor:pointer;">Hủy</button>
                <!-- Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438 -->
                <div class="ux u438" data-busy-text="Đang tạo tài khoản…">
                    <button type="submit" class="u438-b" data-s="idle" style="height:40px; padding:0 18px;">
                        <span class="u438-l"><span class="material-symbols-outlined text-[17px]">person_add</span><span>Tạo STAFF</span></span>
                        <i class="u438-sp" aria-hidden="true"></i>
                        <svg class="u438-ck" viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-9.5"/></svg>
                        <i class="u438-ring" aria-hidden="true"></i>
                    </button>
                    <p class="u438-live" role="status"></p>
                </div>
            </div>
        </form>
    </div>
</div>
</c:if>
</body>
</html>
