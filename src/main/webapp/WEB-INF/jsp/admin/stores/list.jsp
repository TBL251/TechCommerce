<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Hệ thống chi nhánh - TechCommerce</title>
</head>
<body>
<div class="space-y-6">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl font-headline font-bold text-on-surface mb-1">Hệ thống chi nhánh</h1>
            <p class="text-xs text-on-surface-variant mb-0">Quản lý danh sách showroom, giờ hoạt động và hình ảnh chi nhánh</p>
        </div>
    </div>

    <c:if test="${not empty successMessage}">
        <div class="alert alert-success py-2.5 px-4 rounded-xl text-xs font-medium"><c:out value="${successMessage}"/></div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger py-2.5 px-4 rounded-xl text-xs font-medium"><c:out value="${errorMessage}"/></div>
    </c:if>

    <!-- Form thêm chi nhánh mới -->
    <div class="rounded-2xl bg-surface-container-lowest p-5 border border-surface-container-high shadow-sm">
        <h2 class="text-sm font-headline font-bold text-on-surface mb-3">Thêm chi nhánh mới</h2>
        <form action="${pageContext.request.contextPath}/admin/stores" method="post" enctype="multipart/form-data" class="row g-3">
            <c:if test="${not empty _csrf}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            </c:if>
            <div class="col-md-2">
                <label class="form-label text-xs font-semibold">Mã chi nhánh</label>
                <input type="text" name="code" class="form-control form-control-sm tc-mono" placeholder="CT-01" required>
            </div>
            <div class="col-md-3">
                <label class="form-label text-xs font-semibold">Tên chi nhánh</label>
                <input type="text" name="name" class="form-control form-control-sm" placeholder="TechCommerce Cần Thơ" required>
            </div>
            <div class="col-md-2">
                <label class="form-label text-xs font-semibold">Tỉnh / Thành</label>
                <input type="text" name="city" class="form-control form-control-sm" placeholder="Cần Thơ" required>
            </div>
            <div class="col-md-5">
                <label class="form-label text-xs font-semibold">Địa chỉ</label>
                <input type="text" name="address" class="form-control form-control-sm" placeholder="Số 10 Đại lộ Hòa Bình, Quận Ninh Kiều" required>
            </div>
            <div class="col-md-3">
                <label class="form-label text-xs font-semibold">Hotline</label>
                <input type="text" name="phone" class="form-control form-control-sm tc-mono" placeholder="02923888999" required>
            </div>
            <div class="col-md-3">
                <label class="form-label text-xs font-semibold">Giờ mở cửa</label>
                <input type="text" name="openingHours" class="form-control form-control-sm tc-mono" value="08:00 - 21:30" required>
            </div>
            <div class="col-md-4">
                <label class="form-label text-xs font-semibold">Ảnh showroom</label>
                <input type="file" name="imageFile" class="form-control form-control-sm" accept="image/jpeg,image/png,image/webp">
            </div>
            <div class="col-md-2 d-flex align-items-end">
                <button type="submit" class="btn btn-primary btn-sm w-100 fw-semibold">Thêm chi nhánh</button>
            </div>
        </form>
    </div>

    <!-- Danh sách chi nhánh -->
    <div class="rounded-2xl bg-surface-container-lowest border border-surface-container-high shadow-sm overflow-hidden">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0 text-xs">
                <thead class="bg-surface-container-low">
                <tr>
                    <th class="px-4 py-3">Mã</th>
                    <th class="py-3">Tên showroom</th>
                    <th class="py-3">Thành phố</th>
                    <th class="py-3">Địa chỉ</th>
                    <th class="py-3">Hotline</th>
                    <th class="py-3">Giờ mở cửa</th>
                    <th class="py-3">Trạng thái</th>
                    <th class="px-4 py-3 text-end">Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="st" items="${stores}">
                    <tr>
                        <td class="px-4 font-mono fw-bold"><c:out value="${st.code}"/></td>
                        <td class="fw-semibold"><c:out value="${st.name}"/></td>
                        <td><c:out value="${st.city}"/></td>
                        <td><c:out value="${st.address}"/></td>
                        <td class="font-mono"><c:out value="${st.phone}"/></td>
                        <td class="font-mono"><c:out value="${st.openingHours}"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${st.active}">
                                    <span class="badge bg-success-subtle text-success rounded-pill px-2.5 py-1">Hoạt động</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge bg-secondary-subtle text-secondary rounded-pill px-2.5 py-1">Tạm ẩn</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-4 text-end">
                            <form action="${pageContext.request.contextPath}/admin/stores/${st.id}/toggle" method="post" class="d-inline">
                                <c:if test="${not empty _csrf}">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                </c:if>
                                <button type="submit" class="btn btn-outline-secondary btn-sm text-xs">
                                    <c:out value="${st.active ? 'Tạm ẩn' : 'Kích hoạt'}"/>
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
</body>
</html>
