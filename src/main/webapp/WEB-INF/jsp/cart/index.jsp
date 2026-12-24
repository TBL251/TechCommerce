<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Giỏ hàng - TechCommerce</title>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Stitch 10 Shopping Cart Layout wired to Real Session Cart + Live DB Vouchers -->
<div class="w-full max-w-7xl mx-auto px-4 sm:px-6 py-6 sm:py-8 space-y-6">
    <!-- Lucian UX/UI Prompt #444 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#444 -->
    <div class="max-w-lg mx-auto">
        <div class="ux u444" data-steps="Giỏ hàng|Thanh toán|Hoàn tất" data-current="0" data-links="${ctx}/cart|${ctx}/checkout|">
            <ol class="u444-st" aria-label="Tiến trình đặt hàng"></ol>
            <p class="u444-live" role="status"></p>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        <!-- Left Cart Items + Saved For Later (8 cols) -->
        <div class="lg:col-span-8 space-y-5">
            <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant overflow-hidden">
                <div class="px-5 py-4 border-b border-outline-variant/60 flex items-center justify-between gap-2 flex-wrap">
                    <h1 class="text-base sm:text-lg font-headline font-bold text-on-surface mb-0">
                        Giỏ hàng của bạn (<c:out value="${fn:length(cartLines)}"/> sản phẩm<c:if test="${not empty currentStore}"> · Chi nhánh <c:out value="${currentStore.code}"/></c:if>)
                    </h1>
                    <a href="${ctx}/products" class="text-xs font-semibold text-primary text-decoration-none hover:underline">+ Thêm sản phẩm</a>
                </div>

                <c:choose>
                    <c:when test="${empty cartLines}">
                        <!-- Lucian UX/UI Prompt #440 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#440 -->
                        <div class="ux u440 py-10">
                            <div class="u440-ill" aria-hidden="true">
                                <svg class="u440-il" viewBox="0 0 160 120">
                                    <ellipse class="sh" cx="80" cy="116" rx="50" ry="5"/>
                                    <path class="sp" d="M138 22l1.8 4.4 4.4 1.8-4.4 1.8-1.8 4.4-1.8-4.4-4.4-1.8 4.4-1.8z"/>
                                    <path class="sp" d="M20 40l1.4 3.4 3.4 1.4-3.4 1.4-1.4 3.4-1.4-3.4-3.4-1.4 3.4-1.4z"/>
                                    <path class="sp" d="M128 70l1 2.5 2.5 1-2.5 1-1 2.5-1-2.5-2.5-1 2.5-1z"/>
                                    <g class="fol">
                                        <path class="bk" d="M28 34a8 8 0 0 1 8-8h22a6 6 0 0 1 4.6 2.2l4.6 5.8H124a8 8 0 0 1 8 8v58a8 8 0 0 1-8 8H36a8 8 0 0 1-8-8z"/>
                                        <g class="doc"><rect class="p" x="50" y="24" width="60" height="58" rx="6"/><rect class="hd" x="57" y="31" width="20" height="5" rx="2.5"/><rect class="ln" x="57" y="42" width="44" height="3.5" rx="1.75"/><rect class="ln" x="57" y="50" width="36" height="3.5" rx="1.75"/></g>
                                        <path class="fr" d="M22 56a8 8 0 0 1 8-8h100a8 8 0 0 1 8 8.6l-4.4 44a8 8 0 0 1-8 7.4H34.4a8 8 0 0 1-8-7.4z"/>
                                        <path class="fh" d="M30 48h100a8 8 0 0 1 8 8.6l-.3 3H22.1l-.1-3.6A8 8 0 0 1 30 48z"/>
                                    </g>
                                </svg>
                                <span class="u440-burst"><i style="--a:-60deg;--c:var(--ux-warn)"></i><i style="--a:-25deg;--c:var(--ux-mint)"></i><i style="--a:10deg;--c:var(--ux-accent-2)"></i><i style="--a:45deg;--c:var(--ux-warn)"></i><i style="--a:-95deg;--c:var(--ux-accent)"></i><i style="--a:80deg;--c:var(--ux-mint)"></i></span>
                            </div>
                            <p class="u440-h">Giỏ hàng của bạn đang trống</p>
                            <p class="u440-sub">Chọn thiết bị công nghệ chính hãng và đặt giữ máy tại quầy sau 15 phút.</p>
                            <a href="${ctx}/products" class="u440-go">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
                                <span>Khám phá sản phẩm</span>
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="divide-y divide-outline-variant/40">
                            <c:forEach var="line" items="${cartLines}">
                                <div class="p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                                    <div class="flex items-center gap-4 min-w-0">
                                        <img src="<c:out value='${line.imageUrl}'/>" alt="<c:out value='${line.product().name}'/>" width="80" height="80"
                                             class="w-20 h-20 object-contain p-1 rounded-xl bg-white border border-outline-variant/60 shrink-0"/>
                                        <div class="min-w-0 space-y-1">
                                            <a href="${ctx}/products/${line.product().slug}" class="block text-sm font-headline font-bold text-on-surface hover:text-primary text-decoration-none truncate">
                                                <c:out value="${line.product().name}"/>
                                            </a>
                                            <div class="font-mono text-[11px] text-on-surface-variant">SKU: <c:out value="${line.sku}"/></div>
                                            <c:if test="${not empty line.variantLabel}"><div class="text-[11px] text-on-surface-variant"><c:out value="${line.variantLabel}"/></div></c:if>
                                            <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full tc-mint-pill text-[11px] font-semibold">
                                                <span class="w-1.5 h-1.5 rounded-full bg-secondary"></span>
                                                Còn ${line.branchStock()} máy
                                            </span>
                                        </div>
                                    </div>

                                    <div class="flex flex-wrap sm:flex-col items-center sm:items-end justify-between gap-2.5 shrink-0">
                                        <div id="cart-line-total-${line.product().id}-${line.variantId}" class="font-mono text-base font-bold text-primary"><c:out value="${line.lineTotalFormatted}"/></div>
                                        <!-- Lucian UX/UI Prompt #018 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#018 -->
                                        <div class="ux u018" data-product-id="${line.product().id}" data-variant-id="${line.variantId}" data-qty="${line.quantity()}" data-unit-price="${line.unitPrice}"
                                             data-max="${line.branchStock() > 0 ? line.branchStock() : 12}" data-update-url="${ctx}/cart/update"
                                             data-total-target="#cart-line-total-${line.product().id}-${line.variantId}">
                                            <div class="u018-step" role="group" aria-label="Số lượng sản phẩm">
                                                <button class="u018-b mi" type="button" aria-label="Giảm 1"><svg viewBox="0 0 20 20"><path d="M5 10h10"/></svg></button>
                                                <span class="u018-num" aria-live="polite" aria-atomic="true"><span class="u018-sr"><c:out value="${line.quantity()}"/> sản phẩm</span><span class="u018-col" aria-hidden="true"></span><span class="u018-col" aria-hidden="true"></span></span>
                                                <button class="u018-b pl" type="button" aria-label="Tăng 1"><svg viewBox="0 0 20 20"><path d="M10 5v10M5 10h10"/></svg></button>
                                            </div>
                                        </div>
                                        <div class="flex items-center gap-1.5 text-[11px] text-on-surface-variant">
                                            <form action="${ctx}/cart/save-later" method="post" class="m-0">
                                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                                <input type="hidden" name="productId" value="${line.product().id}"/>
                                                <input type="hidden" name="variantId" value="${line.variantId}"/>
                                                <button type="submit" class="min-h-[28px] px-2 rounded-lg inline-flex items-center justify-center border-0 bg-transparent text-on-surface-variant hover:text-primary hover:bg-surface-container-low transition-colors">Lưu mua sau</button>
                                            </form>
                                            <span aria-hidden="true">·</span>
                                            <form action="${ctx}/cart/remove" method="post" class="m-0">
                                                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                                <input type="hidden" name="productId" value="${line.product().id}"/>
                                                <input type="hidden" name="variantId" value="${line.variantId}"/>
                                                <button type="submit" aria-label="Xóa <c:out value='${line.product().name}'/> khỏi giỏ hàng" class="min-h-[28px] min-w-[28px] px-2 rounded-lg inline-flex items-center justify-center border-0 bg-transparent text-on-surface-variant hover:text-error hover:bg-error-container transition-colors">Xóa</button>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Saved For Later -->
            <c:if test="${not empty savedItems}">
                <div class="rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-3">
                    <h2 class="text-sm font-headline font-bold text-on-surface mb-0">Đã lưu mua sau (<c:out value="${fn:length(savedItems)}"/>)</h2>
                    <div class="space-y-3">
                        <c:forEach var="sv" items="${savedItems}">
                            <div class="flex items-center justify-between gap-3 pt-2 border-t border-outline-variant/40 first:border-0 first:pt-0">
                                <div class="flex items-center gap-3 min-w-0">
                                    <img src="<c:out value='${sv.imageUrl}'/>" alt="<c:out value='${sv.product().name}'/>" class="w-12 h-12 rounded-lg object-contain p-1 bg-white border border-outline-variant/50 shrink-0"/>
                                    <div class="min-w-0">
                                        <div class="text-xs font-semibold text-on-surface truncate"><c:out value="${sv.product().name}"/></div>
                                        <c:if test="${not empty sv.variantLabel}"><div class="text-[11px] text-on-surface-variant"><c:out value="${sv.variantLabel}"/></div></c:if>
                                        <div class="font-mono text-xs font-bold text-primary"><c:out value="${sv.unitPriceFormatted}"/></div>
                                    </div>
                                </div>
                                <form action="${ctx}/cart/add" method="post" class="m-0 shrink-0">
                                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                                    <input type="hidden" name="productId" value="${sv.product().id}"/>
                                    <input type="hidden" name="variantId" value="${sv.variantId}"/>
                                    <button type="submit" class="px-3 py-1.5 rounded-xl tc-mint-pill text-xs font-semibold border-0">Chuyển lại giỏ hàng</button>
                                </form>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>
        </div>

        <!-- Right Order Summary & Real DB Voucher Form (4 cols) -->
        <aside class="lg:col-span-4 rounded-2xl bg-surface-container-lowest border border-outline-variant p-5 space-y-4">
            <h2 class="text-base font-headline font-bold text-on-surface mb-0">Tóm tắt đơn hàng</h2>

            <form action="${ctx}/cart/voucher" method="post" class="space-y-2 m-0">
                <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                <div class="flex gap-2">
                    <label for="voucher-code-input" class="sr-only">Mã giảm giá</label>
                    <input id="voucher-code-input" name="code" type="text" required aria-label="Mã giảm giá" value="<c:out value='${appliedVoucher}'/>" placeholder="Nhập mã giảm giá..." ${empty cartLines ? 'disabled' : ''}
                           class="flex-1 min-w-0 h-10 px-3 rounded-xl border border-outline-variant bg-surface font-mono text-xs uppercase text-on-surface focus:outline-none focus:border-primary disabled:opacity-50 disabled:cursor-not-allowed">
                    <button type="submit" ${empty cartLines ? 'disabled' : ''} class="h-10 px-4 rounded-xl border border-primary text-primary hover:bg-primary-fixed text-xs font-semibold bg-transparent whitespace-nowrap shrink-0 disabled:opacity-50 disabled:cursor-not-allowed">Áp dụng</button>
                </div>
                <c:if test="${not empty voucherCondition}"><p class="text-[11px] text-on-surface-variant mb-0"><c:out value="${voucherCondition}"/></p></c:if>
                <c:if test="${not empty availableVouchers && not empty cartLines}">
                    <!-- Lucian UX/UI Prompt #008 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#008 -->
                    <div class="flex flex-wrap gap-2 pt-1">
                        <c:forEach var="av" items="${availableVouchers}" end="2">
                            <div class="ux u008 is-sm" data-copy-value="<c:out value='${av.code}'/>" data-fill-target="#voucher-code-input" data-copied-label="Đã điền mã">
                                <div class="u008-box">
                                    <code class="u008-code"><b class="u008-cmd"><c:out value="${av.code}"/></b> <em><c:out value="${av.discountLabel}"/></em></code>
                                    <button class="u008-btn" type="button" aria-label="Sao chép và điền mã <c:out value='${av.code}'/>">
                                        <svg class="u008-cp" viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11" height="11" rx="2.5"/><path d="M15.5 8.5V6.5a2 2 0 0 0-2-2h-7a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h2"/></svg>
                                        <svg class="u008-ok" viewBox="0 0 24 24" aria-hidden="true"><path d="M5.5 12.5l4.2 4.2L18.5 8"/></svg>
                                    </button>
                                    <span class="u008-tip" role="status"></span>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                    <c:if test="${fn:length(availableVouchers) > 3}">
                        <details class="pt-1">
                            <summary class="text-xs font-semibold text-primary cursor-pointer select-none">Xem thêm ${fn:length(availableVouchers) - 3} mã giảm giá khác</summary>
                            <div class="flex flex-wrap gap-2 pt-2">
                                <c:forEach var="av" items="${availableVouchers}" begin="3">
                                    <div class="ux u008 is-sm" data-copy-value="<c:out value='${av.code}'/>" data-fill-target="#voucher-code-input" data-copied-label="Đã điền mã">
                                        <div class="u008-box">
                                            <code class="u008-code"><b class="u008-cmd"><c:out value="${av.code}"/></b> <em><c:out value="${av.discountLabel}"/></em></code>
                                            <button class="u008-btn" type="button" aria-label="Sao chép và điền mã <c:out value='${av.code}'/>">
                                                <svg class="u008-cp" viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11" height="11" rx="2.5"/><path d="M15.5 8.5V6.5a2 2 0 0 0-2-2h-7a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h2"/></svg>
                                                <svg class="u008-ok" viewBox="0 0 24 24" aria-hidden="true"><path d="M5.5 12.5l4.2 4.2L18.5 8"/></svg>
                                            </button>
                                            <span class="u008-tip" role="status"></span>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </details>
                    </c:if>
                </c:if>
            </form>
            <c:if test="${not empty appliedVoucher && not empty cartLines}">
                <form action="${ctx}/cart/voucher" method="post" class="flex items-center justify-between gap-2 rounded-xl bg-primary-fixed/40 px-3 py-2 text-xs m-0">
                    <c:if test="${not empty _csrf}"><input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/></c:if>
                    <input type="hidden" name="code" value=""/>
                    <input type="hidden" name="remove" value="true"/>
                    <span class="font-mono font-semibold text-primary">Đang áp dụng: <c:out value="${appliedVoucher}"/></span>
                    <button type="submit" class="px-2.5 py-1 rounded-lg text-[11px] font-semibold text-error hover:bg-error-container border-0 bg-transparent">Gỡ mã</button>
                </form>
            </c:if>

            <dl class="space-y-2.5 text-xs pt-3 border-t border-outline-variant/50 mb-0">
                <div class="flex justify-between"><dt class="text-on-surface-variant font-normal">Tạm tính</dt><dd class="font-mono font-semibold text-on-surface mb-0"><c:out value="${subtotalFormatted}"/></dd></div>
                <div class="flex justify-between"><dt class="text-on-surface-variant font-normal">Giảm giá</dt><dd class="font-mono font-semibold text-secondary mb-0">-${discountFormatted}</dd></div>
                <div class="flex justify-between pt-3 border-t border-outline-variant/50 text-base">
                    <dt class="font-headline font-bold text-on-surface">Tổng cộng</dt>
                    <dd class="font-mono font-bold text-primary mb-0"><c:out value="${totalFormatted}"/></dd>
                </div>
            </dl>

            <c:choose>
                <c:when test="${empty cartLines}">
                    <button type="button" disabled
                            class="w-full h-11 rounded-xl bg-primary/50 text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 border-0 cursor-not-allowed">
                        <span>Tiến hành đặt hàng →</span>
                    </button>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/checkout"
                       class="w-full h-11 rounded-xl bg-primary hover:bg-primary-container text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-2 text-decoration-none shadow-sm transition-colors">
                        <span>Tiến hành đặt hàng →</span>
                    </a>
                </c:otherwise>
            </c:choose>
        </aside>
    </div>
</div>
</body>
</html>
