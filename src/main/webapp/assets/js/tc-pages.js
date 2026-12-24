(function () {
    'use strict';

    function submitForm(form) {
        if (!form) return;
        if (typeof form.requestSubmit === 'function') {
            form.requestSubmit();
        } else {
            form.submit();
        }
    }

    // --- Admin sidebar & modal helpers ---
    function toggleAdminSidebar(open) {
        var s = document.getElementById('admin-sidebar');
        var b = document.getElementById('admin-backdrop');
        if (!s) return;
        if (open) {
            s.classList.remove('hidden');
            s.classList.add('flex');
            if (b) b.classList.remove('hidden');
        } else {
            s.classList.add('hidden');
            s.classList.remove('flex');
            if (b) b.classList.add('hidden');
        }
    }
    window.toggleAdminSidebar = toggleAdminSidebar;

    function closeAdminModal(m) {
        if (!m) return;
        m.classList.remove('is-open');
        m.hidden = true;
        document.body.style.overflow = '';
        if (window.location.search.indexOf('selectedId=') !== -1
                && (m.id === 'admin-order-modal' || m.id === 'admin-return-modal')) {
            var url = new URL(window.location.href);
            url.searchParams.delete('selectedId');
            window.history.replaceState({}, '', url.pathname + (url.search || ''));
        }
    }

    function openAdminModal(m) {
        if (!m) return;
        m.hidden = false;
        m.classList.add('is-open');
        document.body.style.overflow = 'hidden';
    }
    window.tcCloseAdminModal = closeAdminModal;
    window.tcOpenAdminModal = openAdminModal;

    // --- Global delegated click / change / submit / keydown handlers ---
    document.addEventListener('click', function (e) {
        var sidebarBtn = e.target.closest('[data-admin-sidebar-toggle]');
        if (sidebarBtn) {
            toggleAdminSidebar(sidebarBtn.getAttribute('data-admin-sidebar-toggle') === 'open');
            return;
        }

        var toggleHiddenBtn = e.target.closest('[data-toggle-hidden]');
        if (toggleHiddenBtn) {
            var targetId = toggleHiddenBtn.getAttribute('data-toggle-hidden');
            var targetEl = targetId ? document.getElementById(targetId) : null;
            if (targetEl) {
                var isHidden = targetEl.classList.toggle('hidden');
                if (toggleHiddenBtn.hasAttribute('aria-expanded')) {
                    toggleHiddenBtn.setAttribute('aria-expanded', String(!isHidden));
                }
            }
            return;
        }

        var scrollBtn = e.target.closest('[data-scroll-to]');
        if (scrollBtn) {
            var scrollEl = document.getElementById(scrollBtn.getAttribute('data-scroll-to'));
            if (scrollEl) scrollEl.scrollIntoView({ behavior: 'smooth', block: 'center' });
            return;
        }

        var galleryBtn = e.target.closest('[data-gallery-src]');
        if (galleryBtn) {
            var mainImg = document.getElementById('detail-main-img');
            var src = galleryBtn.getAttribute('data-gallery-src');
            if (mainImg && src) mainImg.src = src;
            return;
        }

        var qtyStepBtn = e.target.closest('[data-qty-step]');
        if (qtyStepBtn) {
            var qtyInput = document.getElementById('detail-qty-input');
            if (qtyInput) {
                var delta = parseInt(qtyStepBtn.getAttribute('data-qty-step'), 10) || 0;
                var next = Math.max(1, Math.min(20, (parseInt(qtyInput.value, 10) || 1) + delta));
                qtyInput.value = next;
                document.querySelectorAll('.js-detail-qty').forEach(function (el) { el.value = next; });
            }
            return;
        }

        var variantBtn = e.target.closest('#variant-selector .variant-pill');
        if (variantBtn && window.tcSelectVariant) {
            window.tcSelectVariant(variantBtn);
            return;
        }

        var specsEditBtn = e.target.closest('.js-edit-product-specs');
        if (specsEditBtn && window.tcOpenProductSpecsModal) {
            window.tcOpenProductSpecsModal(specsEditBtn);
            return;
        }

        var clearBucketBtn = e.target.closest('[data-filter-action="clear-price-bucket"]');
        if (clearBucketBtn && clearBucketBtn.form) {
            clearBucketBtn.form.querySelectorAll('input[name="priceRange"]').forEach(function (el) {
                el.checked = false;
            });
            return;
        }

        var closeBtn = e.target.closest('[data-close-modal]');
        if (closeBtn) {
            e.preventDefault();
            closeAdminModal(document.getElementById(closeBtn.getAttribute('data-close-modal')));
            return;
        }

        var openBtn = e.target.closest('[data-open-modal]');
        if (openBtn) {
            e.preventDefault();
            openAdminModal(document.getElementById(openBtn.getAttribute('data-open-modal')));
            return;
        }

        if (e.target.classList && (e.target.classList.contains('tc-admin-modal-overlay')
                || e.target.classList.contains('tc-admin-specs-overlay'))) {
            closeAdminModal(e.target);
        }
    });

    document.addEventListener('change', function (e) {
        var el = e.target;
        if (!el || !el.form) return;

        var action = el.getAttribute('data-filter-action');
        if (action === 'reset-category') {
            el.form.querySelectorAll('input[data-cat-dep]').forEach(function (inp) { inp.checked = false; });
            el.form.querySelectorAll('input[name="priceRange"]').forEach(function (inp) { inp.checked = inp.value === ''; });
            submitForm(el.form);
            return;
        }
        if (action === 'select-price-bucket') {
            var minEl = document.getElementById('filter-min-price');
            var maxEl = document.getElementById('filter-max-price');
            if (minEl) minEl.value = '';
            if (maxEl) maxEl.value = '';
            submitForm(el.form);
            return;
        }
        if (el.hasAttribute('data-auto-submit')) {
            submitForm(el.form);
        }
    });

    document.addEventListener('submit', function (e) {
        var form = e.target;
        if (!form || form.tagName !== 'FORM') return;

        var confirmMsg = form.getAttribute('data-native-confirm');
        if (confirmMsg && !window.confirm(confirmMsg)) {
            e.preventDefault();
            return;
        }
        if (form.getAttribute('data-paid-cancel-confirm') === 'true') {
            var statusField = form.elements && form.elements.status;
            if (statusField && statusField.value === 'CANCELLED') {
                if (!window.confirm('Đơn hàng này đã thanh toán. Bạn chắc chắn muốn hủy và chuyển sang trạng thái chờ hoàn tiền?')) {
                    e.preventDefault();
                }
            }
        }
    });

    document.addEventListener('keydown', function (e) {
        if (e.key !== 'Escape') return;
        document.querySelectorAll('.tc-admin-modal-overlay.is-open, .tc-admin-specs-overlay.is-open').forEach(closeAdminModal);
    });

    // --- Auth layout scroll restore ---
    if (document.getElementById('auth-main-content')) {
        (function () {
            var key = 'tc_scroll_' + location.pathname + location.search;
            var saved = sessionStorage.getItem(key);
            if (saved !== null) {
                sessionStorage.removeItem(key);
                var y = parseInt(saved, 10) || 0;
                window.scrollTo({ top: y, behavior: 'instant' });
                requestAnimationFrame(function () { window.scrollTo({ top: y, behavior: 'instant' }); });
            }
            function saveScroll() { sessionStorage.setItem(key, String(window.scrollY)); }
            document.addEventListener('submit', function (e) { if (!e.defaultPrevented) saveScroll(); });
            window.addEventListener('pagehide', saveScroll);
        })();
    }

    // --- Register confirm password match + visibility toggle ---
    (function () {
        var p1 = document.getElementById('password');
        var p2 = document.getElementById('confirmPassword');
        var hint = document.getElementById('confirm-pwd-hint');
        var toggleConfirmBtn = document.getElementById('toggle-confirm-pwd');
        if (toggleConfirmBtn && p2) {
            toggleConfirmBtn.addEventListener('click', function () {
                var show = p2.type === 'password';
                p2.type = show ? 'text' : 'password';
                toggleConfirmBtn.setAttribute('aria-pressed', String(show));
                toggleConfirmBtn.setAttribute('aria-label', show ? 'Ẩn mật khẩu xác nhận' : 'Hiện mật khẩu xác nhận');
            });
        }
        if (p1 && p2 && hint) {
            function checkMatch() {
                if (!p2.value) {
                    hint.textContent = '';
                    hint.className = 'text-[11px] mt-1 mb-0 min-h-[16px]';
                    p2.setCustomValidity('');
                    return;
                }
                if (p1.value === p2.value) {
                    hint.textContent = 'Mật khẩu xác nhận khớp.';
                    hint.className = 'text-[11px] mt-1 mb-0 min-h-[16px] text-secondary font-medium';
                    p2.setCustomValidity('');
                } else {
                    hint.textContent = 'Mật khẩu xác nhận chưa khớp.';
                    hint.className = 'text-[11px] mt-1 mb-0 min-h-[16px] text-error font-medium';
                    p2.setCustomValidity('Mật khẩu xác nhận chưa khớp.');
                }
            }
            p1.addEventListener('input', checkMatch);
            p2.addEventListener('input', checkMatch);
        }
    })();

    // --- Checkout fulfillment toggle ---
    (function () {
        var group = document.getElementById('checkout-address-group');
        var input = document.getElementById('checkout-address');
        var radios = document.querySelectorAll('input[name="fulfillmentType"]');
        if (!group || !input || !radios.length) return;
        function syncFulfillment() {
            var checked = document.querySelector('input[name="fulfillmentType"]:checked');
            var isDelivery = checked && checked.value === 'DELIVERY';
            group.hidden = !isDelivery;
            input.required = isDelivery;
        }
        radios.forEach(function (r) { r.addEventListener('change', syncFulfillment); });
        syncFulfillment();
    })();

    // --- Compare diff-only toggle & Compare/Wishlist tab URL sync ---
    (function () {
        var cwTabs = document.getElementById('cw-tabs');
        if (cwTabs) {
            var ctx = cwTabs.dataset.ctx || '';
            var tabButtons = cwTabs.querySelectorAll('.u039-tab');
            function syncReturnTab(val) {
                var upper = (val || '').toUpperCase();
                document.querySelectorAll('.js-cw-return-tab').forEach(function (input) {
                    input.value = upper === 'ALL' ? 'ALL' : (input.dataset.defaultTab || upper);
                });
                if (window.history && window.history.replaceState) {
                    var nextUrl = upper === 'WISHLIST' ? (ctx + '/wishlist')
                        : upper === 'ALL' ? (ctx + '/compare?tab=ALL')
                        : (ctx + '/compare');
                    window.history.replaceState(null, '', nextUrl);
                }
            }
            tabButtons.forEach(function (btn) {
                btn.addEventListener('click', function () {
                    syncReturnTab(btn.dataset.filterValue);
                });
            });
        }

        var toggle = document.getElementById('tc-compare-diff-only');
        var tbody = document.getElementById('tc-compare-tbody');
        if (!toggle || !tbody) return;
        function applyDiff() {
            var onlyDiff = toggle.checked;
            tbody.querySelectorAll('tr[data-compare-row="spec"]').forEach(function (tr) {
                var cells = Array.prototype.slice.call(tr.querySelectorAll('td'), 1);
                var vals = cells.map(function (td) { return (td.textContent || '').trim().toLowerCase(); });
                var isDiff = new Set(vals).size > 1;
                tr.classList.toggle('is-diff-highlight', isDiff);
                tr.classList.toggle('is-diff-hidden', onlyDiff && !isDiff);
            });
            tbody.querySelectorAll('tr[data-compare-row="group"]').forEach(function (groupTr) {
                var groupId = groupTr.dataset.compareGroup;
                var visibleChild = tbody.querySelector('tr[data-compare-row="spec"][data-compare-group="' + groupId + '"]:not(.is-diff-hidden)');
                groupTr.classList.toggle('is-diff-hidden', onlyDiff && !visibleChild);
            });
        }
        toggle.addEventListener('change', applyDiff);
        applyDiff();
    })();

    // --- CellphoneS-style Compare Checkbox + Floating Bottom Compare Tray ---
    (function () {
        var bar = document.getElementById('tc-compare-bar');
        var itemsWrap = document.getElementById('tc-compare-bar-items');
        var countEl = document.getElementById('tc-compare-bar-count');
        var catEl = document.getElementById('tc-compare-bar-cat');
        var noticeEl = document.getElementById('tc-compare-bar-notice');
        var collapseBtn = document.getElementById('tc-compare-bar-collapse');
        var pill = document.getElementById('tc-compare-pill');
        var pillLabel = document.getElementById('tc-compare-pill-label');
        if (!bar || !itemsWrap) return;

        var ctx = bar.dataset.ctx || '';
        var collapsed = false;
        var noticeTimer = 0;

        function readInitialItems() {
            var arr = [];
            itemsWrap.querySelectorAll('.tc-compare-slot').forEach(function (slot) {
                var img = slot.querySelector('img');
                var link = slot.querySelector('.tc-compare-slot-link');
                var nameSpan = slot.querySelector('.tc-compare-slot-link span');
                arr.push({
                    id: Number(slot.dataset.productId),
                    name: nameSpan ? nameSpan.textContent : '',
                    slug: link ? (link.getAttribute('href') || '').replace(ctx + '/products/', '') : '',
                    imageUrl: img ? img.getAttribute('src') : ''
                });
            });
            return arr;
        }

        var state = {
            items: readInitialItems(),
            categoryId: bar.dataset.categoryId ? Number(bar.dataset.categoryId) : null,
            categoryName: bar.dataset.categoryName || ''
        };

        function isCompareRoute() {
            var p = window.location.pathname || '';
            return /\/(compare|wishlist)$/.test(p);
        }

        function escHtml(s) {
            return String(s == null ? '' : s).replace(/[&<>"]/g, function (c) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c];
            });
        }

        function showNotice(msg) {
            if (!noticeEl) return;
            clearTimeout(noticeTimer);
            if (!msg) {
                noticeEl.hidden = true;
                noticeEl.textContent = '';
                return;
            }
            noticeEl.textContent = msg;
            noticeEl.hidden = false;
            noticeTimer = setTimeout(function () {
                noticeEl.hidden = true;
            }, 4000);
        }

        function syncCheckboxes() {
            var selectedIds = new Set(state.items.map(function (it) { return Number(it.id); }));
            var lockedCat = state.categoryId;
            var lockedName = state.categoryName;
            var full = selectedIds.size >= 4;
            document.querySelectorAll('.js-compare-checkbox').forEach(function (cb) {
                var pid = Number(cb.dataset.productId);
                var cid = cb.dataset.categoryId ? Number(cb.dataset.categoryId) : null;
                var checked = selectedIds.has(pid);
                var mismatch = !checked && lockedCat !== null && cid !== null && cid !== lockedCat;
                var disableFull = !checked && full;
                cb.checked = checked;
                cb.disabled = mismatch || disableFull;
                var label = cb.closest('.tc-compare-check');
                if (label) {
                    label.classList.toggle('is-checked', checked);
                    label.classList.toggle('is-disabled', cb.disabled);
                    if (mismatch) {
                        label.title = 'Chỉ so sánh sản phẩm cùng loại (' + lockedName + ')';
                    } else if (disableFull) {
                        label.title = 'Đã chọn tối đa 4 sản phẩm để so sánh';
                    } else {
                        label.title = 'Chọn để so sánh cấu hình';
                    }
                }
            });
        }

        function renderBar() {
            var count = state.items.length;
            if (count === 0 || isCompareRoute()) {
                bar.hidden = true;
                if (pill) pill.hidden = true;
                collapsed = false;
                syncCheckboxes();
                return;
            }
            itemsWrap.innerHTML = state.items.map(function (it) {
                return '<div class="tc-compare-slot" data-product-id="' + escHtml(it.id) + '">' +
                    '<button type="button" class="tc-compare-slot-remove js-compare-bar-remove" data-product-id="' + escHtml(it.id) + '"' +
                    ' aria-label="Bỏ so sánh ' + escHtml(it.name) + '" title="Bỏ so sánh">×</button>' +
                    '<a href="' + escHtml(ctx + '/products/' + it.slug) + '" class="tc-compare-slot-link">' +
                    '<img src="' + escHtml(it.imageUrl) + '" alt="' + escHtml(it.name) + '" width="44" height="44" loading="lazy"/>' +
                    '<span>' + escHtml(it.name) + '</span>' +
                    '</a></div>';
            }).join('');
            if (countEl) countEl.textContent = 'Đã chọn ' + count + ' sản phẩm';
            if (catEl) {
                catEl.textContent = state.categoryName ? ('Cùng loại: ' + state.categoryName) : '';
                catEl.hidden = !state.categoryName;
            }
            if (pillLabel) pillLabel.textContent = 'So sánh (' + count + ')';
            bar.hidden = collapsed;
            if (pill) pill.hidden = !collapsed;
            syncCheckboxes();
        }

        async function toggleCompareId(productId) {
            var body = new URLSearchParams();
            body.append('productId', String(productId));
            var headers = {
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            };
            var csrfMeta = document.querySelector('meta[name="_csrf"]');
            var csrfHeader = document.querySelector('meta[name="_csrf_header"]');
            if (csrfMeta && csrfHeader) headers[csrfHeader.content] = csrfMeta.content;

            try {
                var res = await fetch(ctx + '/compare/toggle', {
                    method: 'POST',
                    headers: headers,
                    body: body.toString(),
                    credentials: 'same-origin'
                });
                if (!res.ok) {
                    window.location.reload();
                    return;
                }
                var data = await res.json();
                state.items = Array.isArray(data.items) ? data.items : [];
                state.categoryId = data.categoryId != null ? Number(data.categoryId) : null;
                state.categoryName = data.categoryName || '';
                if (data.result === 'ADDED') {
                    collapsed = false;
                    showNotice('');
                } else if (data.result === 'CATEGORY_MISMATCH' || data.result === 'FULL') {
                    collapsed = false;
                    showNotice(data.message || '');
                } else {
                    showNotice('');
                }
                renderBar();
            } catch (_) {
                syncCheckboxes();
            }
        }

        document.addEventListener('change', function (e) {
            var cb = e.target && e.target.closest ? e.target.closest('.js-compare-checkbox') : null;
            if (!cb) return;
            var pid = cb.dataset.productId;
            if (!pid) return;
            toggleCompareId(pid);
        });

        bar.addEventListener('click', function (e) {
            var rmBtn = e.target && e.target.closest ? e.target.closest('.js-compare-bar-remove') : null;
            if (!rmBtn) return;
            var pid = rmBtn.dataset.productId;
            if (pid) toggleCompareId(pid);
        });

        if (collapseBtn) {
            collapseBtn.addEventListener('click', function () {
                collapsed = true;
                renderBar();
            });
        }
        if (pill) {
            pill.addEventListener('click', function () {
                collapsed = false;
                renderBar();
            });
        }

        document.addEventListener('tc:main-swapped', function () {
            renderBar();
        });
        syncCheckboxes();
    })();

    // --- Product Detail Page (PDP): qty input, specs modal, variant selector ---
    (function () {
        var qtyInput = document.getElementById('detail-qty-input');
        if (qtyInput) {
            function clampQty(writeBack) {
                var v = Math.max(1, Math.min(20, parseInt(qtyInput.value, 10) || 1));
                if (writeBack) qtyInput.value = v;
                document.querySelectorAll('.js-detail-qty').forEach(function (el) { el.value = v; });
            }
            qtyInput.addEventListener('input', function () { clampQty(false); });
            qtyInput.addEventListener('blur', function () { clampQty(true); });
        }

        var modal = document.getElementById('specs-detail-modal');
        var openBtn = document.getElementById('open-specs-modal-btn');
        var closeBtn = document.getElementById('close-specs-modal-btn');
        var closeFooterBtn = document.getElementById('close-specs-modal-footer-btn');
        if (modal && openBtn) {
            function openModal() {
                modal.classList.add('is-open');
                document.body.style.overflow = 'hidden';
                if (closeBtn) closeBtn.focus();
            }
            function closeModal() {
                modal.classList.remove('is-open');
                document.body.style.overflow = '';
                openBtn.focus();
            }
            openBtn.addEventListener('click', openModal);
            if (closeBtn) closeBtn.addEventListener('click', closeModal);
            if (closeFooterBtn) closeFooterBtn.addEventListener('click', closeModal);
            modal.addEventListener('click', function (e) { if (e.target === modal) closeModal(); });
            document.addEventListener('keydown', function (e) {
                if (e.key === 'Escape' && modal.classList.contains('is-open')) closeModal();
            });
        }

        var sourcePills = Array.prototype.slice.call(document.querySelectorAll('#variant-selector .variant-pill'));
        if (!sourcePills.length) return;

        window.tcSelectVariant = function (btn) {
            if (!btn) return;
            document.querySelectorAll('#variant-selector .variant-pill').forEach(function (el) {
                el.classList.remove('is-active');
                el.setAttribute('aria-pressed', 'false');
            });
            btn.classList.add('is-active');
            btn.setAttribute('aria-pressed', 'true');
            document.querySelectorAll('.js-variant-id').forEach(function (el) { el.value = btn.getAttribute('data-id'); });
            var sku = btn.getAttribute('data-sku');
            var color = (btn.getAttribute('data-color') || '').trim();
            var storage = (btn.getAttribute('data-storage') || '').trim();
            var price = btn.getAttribute('data-price');
            var priceRaw = Number(btn.getAttribute('data-price-raw') || 0);
            var img = btn.getAttribute('data-image');
            var specsRaw = btn.getAttribute('data-specs');
            var titleEl = document.getElementById('detail-product-title');
            if (titleEl) {
                var baseName = titleEl.getAttribute('data-base-name') || titleEl.textContent || '';
                var normalizedStorage = storage.replace(/\s*\/\s*/g, '/');
                var nextTitle = baseName;
                if (normalizedStorage) {
                    var storageRegex = /\b\d+\s*GB\s*\/\s*\d+\s*(?:GB|TB)\b/i;
                    if (storageRegex.test(baseName)) {
                        nextTitle = baseName.replace(storageRegex, normalizedStorage);
                    } else if (baseName.toLowerCase().indexOf(normalizedStorage.toLowerCase()) < 0) {
                        nextTitle = baseName + ' · ' + normalizedStorage;
                    }
                }
                if (color && nextTitle.toLowerCase().indexOf(color.toLowerCase()) < 0) {
                    nextTitle = nextTitle + ' (' + color + ')';
                }
                titleEl.textContent = nextTitle;
            }
            var priceEl = document.getElementById('detail-price-display');
            if (priceEl && price) priceEl.textContent = price;
            var origEl = document.getElementById('detail-original-price');
            var discEl = document.getElementById('detail-discount-badge');
            if (origEl) {
                var origRaw = Number(origEl.getAttribute('data-original-price') || 0);
                var hasDiscount = origRaw > 0 && priceRaw > 0 && priceRaw < origRaw;
                origEl.hidden = !hasDiscount;
                if (discEl) {
                    discEl.hidden = !hasDiscount;
                    if (hasDiscount) {
                        discEl.textContent = 'Giảm ' + Math.round(((origRaw - priceRaw) * 100) / origRaw) + '%';
                    }
                }
            }
            var skuEl = document.getElementById('detail-spec-sku');
            if (skuEl && sku) skuEl.textContent = sku;
            var skuCopy = document.getElementById('detail-sku-copy');
            if (skuCopy && sku) {
                skuCopy.setAttribute('data-copy-value', sku);
                var cmdEl = skuCopy.querySelector('.u008-cmd');
                if (cmdEl) cmdEl.textContent = sku;
            }
            var imgEl = document.getElementById('detail-main-img');
            if (imgEl && img) imgEl.src = img;
            var specsBox = document.getElementById('variant-extra-specs');
            if (specsBox && specsRaw) {
                var labelMap = {
                    cpu: 'Vi xử lý (CPU)', ram: 'Dung lượng RAM', ssd: 'Ổ cứng lưu trữ',
                    storage: 'Bộ nhớ lưu trữ', display: 'Màn hình', gpu: 'Card đồ họa (GPU)',
                    battery: 'Pin', weight: 'Trọng lượng', os: 'Hệ điều hành', color: 'Màu sắc'
                };
                var rowMatchers = {
                    cpu: /cpu|vi xử lý|chip/i,
                    ram: /\bram\b|bộ nhớ(?!.*lưu trữ)/i,
                    ssd: /ổ cứng|ssd|lưu trữ|bộ nhớ trong/i,
                    storage: /ổ cứng|ssd|lưu trữ|bộ nhớ trong/i,
                    display: /màn hình|kích thước màn hình|hiển thị/i,
                    gpu: /gpu|đồ họa/i
                };
                try {
                    var obj = JSON.parse(specsRaw);
                    var keys = Object.keys(obj || {});
                    var specRows = Array.prototype.slice.call(document.querySelectorAll('.tc-specs-row'));
                    specsBox.innerHTML = '';
                    var extraCount = 0;
                    keys.forEach(function (k) {
                        var val = String(obj[k] || '').trim();
                        if (!val) return;
                        var lk = k.toLowerCase();
                        var matched = false;
                        if (rowMatchers[lk]) {
                            specRows.forEach(function (sr) {
                                var spans = sr.querySelectorAll('span');
                                if (spans.length >= 2 && rowMatchers[lk].test(spans[0].textContent || '')) {
                                    spans[1].textContent = val;
                                    matched = true;
                                }
                            });
                        }
                        if (!matched) {
                            var row = document.createElement('div');
                            row.className = 'flex justify-between gap-4';
                            var dt = document.createElement('span');
                            dt.className = 'text-on-surface-variant text-[11px]';
                            dt.textContent = labelMap[lk] || (k.charAt(0).toUpperCase() + k.slice(1));
                            var dd = document.createElement('span');
                            dd.className = 'font-medium text-on-surface text-right';
                            dd.textContent = val;
                            row.appendChild(dt);
                            row.appendChild(dd);
                            specsBox.appendChild(row);
                            extraCount++;
                        }
                    });
                    specsBox.hidden = extraCount === 0;
                } catch (err) {
                    specsBox.hidden = true;
                }
            }
        };

        var splitUi = document.getElementById('variant-split-ui');
        var fallbackWrap = document.getElementById('variant-fallback-wrap');
        var storageSection = document.getElementById('variant-storage-section');
        var storageList = document.getElementById('variant-storage-list');
        var colorSection = document.getElementById('variant-color-section');
        var colorList = document.getElementById('variant-color-list');
        if (!splitUi || !storageList || !colorList) return;

        var checkSvg = '<span class="tc-variant-check" aria-hidden="true"><svg width="9" height="9" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.2 6.3 4.8 8.9 9.8 3.2"/></svg></span>';
        var items = sourcePills.map(function (el) {
            return {
                el: el,
                id: el.getAttribute('data-id'),
                color: (el.getAttribute('data-color') || '').trim(),
                storage: (el.getAttribute('data-storage') || '').trim(),
                price: el.getAttribute('data-price') || '',
                image: el.getAttribute('data-image') || ''
            };
        });

        var storages = [];
        var colors = [];
        var colorThumbs = {};
        items.forEach(function (it) {
            if (it.storage && storages.indexOf(it.storage) < 0) storages.push(it.storage);
            if (it.color) {
                if (colors.indexOf(it.color) < 0) colors.push(it.color);
                if (!colorThumbs[it.color] && it.image) colorThumbs[it.color] = it.image;
            }
        });

        var selectedStorage = '';
        var selectedColor = '';
        var activeAxis = '';
        var reqHint = document.getElementById('variant-required-hint');

        function clearVariantId() {
            document.querySelectorAll('.js-variant-id').forEach(function (el) { el.value = ''; });
        }

        function syncMatchedVariant() {
            var match = null;
            if (storages.length > 0 && colors.length > 0) {
                if (selectedStorage && selectedColor) {
                    match = items.find(function (x) { return x.storage === selectedStorage && x.color === selectedColor; });
                }
            } else if (storages.length > 0 && selectedStorage) {
                match = items.find(function (x) { return x.storage === selectedStorage; });
            } else if (colors.length > 0 && selectedColor) {
                match = items.find(function (x) { return x.color === selectedColor; });
            }
            if (match) {
                window.tcSelectVariant(match.el);
                if (reqHint) reqHint.hidden = true;
            } else {
                clearVariantId();
            }
        }

        document.querySelectorAll('.js-pdp-cart-form').forEach(function (f) {
            f.addEventListener('submit', function (e) {
                var vidInput = f.querySelector('.js-variant-id');
                if (vidInput && !vidInput.value) {
                    e.preventDefault();
                    if (reqHint) reqHint.hidden = false;
                    if (splitUi) splitUi.scrollIntoView({ behavior: 'smooth', block: 'center' });
                }
            });
        });

        function renderSplit() {
            storageList.innerHTML = '';
            colorList.innerHTML = '';

            if (storages.length > 0) {
                storageSection.hidden = false;
                storages.forEach(function (st) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    var active = selectedStorage === st;
                    var availableForColor = !selectedColor || items.some(function (x) {
                        return x.storage === st && x.color === selectedColor;
                    });
                    var showUnavailable = activeAxis === 'color' && selectedColor && !availableForColor;
                    btn.className = 'tc-variant-pill' + (active ? ' is-active' : '') + (showUnavailable ? ' is-unavailable' : '');
                    btn.style.padding = '7px 16px';
                    btn.style.minWidth = '0';
                    btn.setAttribute('aria-pressed', String(active));
                    if (showUnavailable) btn.title = 'Không có phiên bản ' + st + ' với màu ' + selectedColor;
                    btn.innerHTML = checkSvg + '<span class="tc-variant-label"></span>';
                    btn.querySelector('.tc-variant-label').textContent = st;
                    btn.addEventListener('click', function () {
                        activeAxis = 'storage';
                        selectedStorage = st;
                        if (selectedColor && !items.some(function (x) { return x.storage === st && x.color === selectedColor; })) {
                            selectedColor = '';
                        }
                        syncMatchedVariant();
                        renderSplit();
                    });
                    storageList.appendChild(btn);
                });
            } else {
                storageSection.hidden = true;
            }

            if (colors.length > 0) {
                colorSection.hidden = false;
                colors.forEach(function (colorName) {
                    var exactMatch = selectedStorage
                        ? items.find(function (x) { return x.color === colorName && x.storage === selectedStorage; })
                        : null;
                    var active = selectedColor === colorName;
                    var availableForStorage = !selectedStorage || Boolean(exactMatch);
                    var showUnavailable = activeAxis === 'storage' && selectedStorage && !availableForStorage;
                    var thumbUrl = (exactMatch && exactMatch.image) || colorThumbs[colorName] || '';

                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'tc-variant-pill' + (active ? ' is-active' : '') + (showUnavailable ? ' is-unavailable' : '');
                    btn.style.minWidth = '104px';
                    btn.setAttribute('aria-pressed', String(active));
                    if (showUnavailable) btn.title = 'Không có màu ' + colorName + ' ở phiên bản ' + selectedStorage;
                    btn.innerHTML = checkSvg
                        + '<img class="tc-variant-thumb" width="36" height="36" alt="" loading="eager"/>'
                        + '<span class="tc-variant-label"></span>';
                    btn.querySelector('.tc-variant-thumb').src = thumbUrl;
                    btn.querySelector('.tc-variant-label').textContent = colorName;
                    btn.addEventListener('click', function () {
                        activeAxis = 'color';
                        selectedColor = colorName;
                        if (selectedStorage && !items.some(function (x) { return x.color === colorName && x.storage === selectedStorage; })) {
                            selectedStorage = '';
                        }
                        var imgEl = document.getElementById('detail-main-img');
                        if (imgEl && thumbUrl) imgEl.src = thumbUrl;
                        syncMatchedVariant();
                        renderSplit();
                    });
                    colorList.appendChild(btn);
                });
            } else {
                colorSection.hidden = true;
            }
        }

        splitUi.hidden = false;
        if (fallbackWrap) fallbackWrap.hidden = true;
        var forceChoose = new URLSearchParams(window.location.search).has('chooseVariant');
        if (!forceChoose && items.length > 0) {
            selectedStorage = items[0].storage || '';
            selectedColor = items[0].color || '';
            syncMatchedVariant();
        } else {
            clearVariantId();
        }
        renderSplit();
    })();

    // --- Admin Support Chat & Q&A Answer modal ---
    (function () {
        var threadList = document.getElementById('tc-thread-list');
        var popup = document.getElementById('tc-messenger-popup');
        var popupClose = document.getElementById('tc-messenger-close-btn');
        var stream = document.getElementById('tc-chat-stream');
        var chatInput = document.getElementById('chat-reply-message');

        var qaModal = document.getElementById('admin-qa-answer-modal');
        var qaForm = document.getElementById('admin-qa-answer-form');
        var qaProduct = document.getElementById('admin-qa-modal-product');
        var qaQuestion = document.getElementById('admin-qa-modal-question');
        var qaAnswer = document.getElementById('admin-qa-modal-answer');
        if (!threadList && !qaModal) return;

        var ctx = (qaForm && qaForm.getAttribute('data-ctx')) || '';

        if (threadList && popup) {
            threadList.addEventListener('click', function (e) {
                if (!e.target.closest('[data-thread-btn]')) return;
                popup.hidden = false;
                setTimeout(function () {
                    if (stream) stream.scrollTop = stream.scrollHeight;
                    if (chatInput) chatInput.focus();
                }, 30);
            });
        }
        if (popupClose && popup) {
            popupClose.addEventListener('click', function () { popup.hidden = true; });
        }
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && popup && !popup.hidden) popup.hidden = true;
        });

        document.addEventListener('click', function (e) {
            var btn = e.target.closest('.js-open-qa-answer-modal');
            if (!btn) return;
            var id = btn.getAttribute('data-qa-id') || '';
            if (qaForm) qaForm.action = ctx + '/admin/questions/' + encodeURIComponent(id) + '/answer';
            if (qaProduct) qaProduct.textContent = btn.getAttribute('data-qa-product') || '';
            if (qaQuestion) qaQuestion.textContent = btn.getAttribute('data-qa-question') || '';
            if (qaAnswer) qaAnswer.value = '';
            if (window.tcOpenAdminModal) {
                window.tcOpenAdminModal(qaModal);
            } else if (qaModal) {
                qaModal.hidden = false;
                qaModal.classList.add('is-open');
            }
            if (qaAnswer) qaAnswer.focus();
        });
    })();

    // --- Admin Catalog specs builder + Create/Edit product modals ---
    (function () {
        var createModal = document.getElementById('admin-create-product-modal');
        var modal = document.getElementById('admin-product-specs-modal');
        if (!createModal && !modal) return;

        var SPEC_OPTIONS = {
            'Dung lượng RAM': ['8GB', '12GB', '16GB', '18GB', '24GB', '32GB', '36GB', '64GB'],
            'RAM': ['8GB', '12GB', '16GB', '18GB', '24GB', '32GB', '36GB', '64GB'],
            'Ổ cứng': ['256GB SSD NVMe', '512GB SSD NVMe', '1TB SSD NVMe', '2TB SSD NVMe', '4TB SSD NVMe'],
            'Bộ nhớ trong': ['128GB', '256GB', '512GB', '1TB'],
            'Tần số quét': ['60Hz', '90Hz', '120Hz', '144Hz', '165Hz', '240Hz'],
            'Độ phân giải': ['Full HD (1920×1080)', '2K QHD (2560×1440)', '2.8K OLED', '4K UHD (3840×2160)', 'Liquid Retina XDR'],
            'Tấm nền': ['IPS', 'OLED', 'AMOLED', 'Mini-LED', 'VA'],
            'Hệ điều hành': ['Windows 11 Home', 'Windows 11 Pro', 'macOS Sequoia', 'iOS 18', 'Android 14 / 15'],
            'Bảo hành': ['12 tháng chính hãng', '24 tháng chính hãng', '36 tháng chính hãng']
        };

        function getPresetForCategory(catName) {
            var c = (catName || '').toLowerCase();
            if (/điện thoại|phone|tablet/.test(c)) {
                return [
                    { group: 'Màn hình', items: [{ label: 'Kích thước', value: '' }, { label: 'Tấm nền', value: '' }, { label: 'Tần số quét', value: '' }] },
                    { group: 'Cấu hình', items: [{ label: 'Vi xử lý (CPU)', value: '' }, { label: 'Dung lượng RAM', value: '' }, { label: 'Bộ nhớ trong', value: '' }, { label: 'Hệ điều hành', value: '' }] },
                    { group: 'Camera & Pin', items: [{ label: 'Camera sau', value: '' }, { label: 'Dung lượng pin', value: '' }, { label: 'Sạc nhanh', value: '' }] }
                ];
            }
            if (/màn hình|monitor/.test(c)) {
                return [
                    { group: 'Hiển thị', items: [{ label: 'Kích thước', value: '' }, { label: 'Độ phân giải', value: '' }, { label: 'Tấm nền', value: '' }, { label: 'Tần số quét', value: '' }] },
                    { group: 'Kết nối & Bảo hành', items: [{ label: 'Cổng kết nối', value: '' }, { label: 'Độ phủ màu', value: '' }, { label: 'Bảo hành', value: '' }] }
                ];
            }
            if (/linh kiện|phụ kiện/.test(c)) {
                return [
                    { group: 'Thông số chính', items: [{ label: 'Chuẩn kết nối', value: '' }, { label: 'Công suất / Tốc độ', value: '' }, { label: 'Tương thích', value: '' }, { label: 'Bảo hành', value: '' }] }
                ];
            }
            return [
                { group: 'Vi xử lý & Bộ nhớ', items: [{ label: 'Vi xử lý (CPU)', value: '' }, { label: 'Dung lượng RAM', value: '' }, { label: 'Ổ cứng', value: '' }, { label: 'Card đồ họa (GPU)', value: '' }] },
                { group: 'Màn hình', items: [{ label: 'Kích thước', value: '' }, { label: 'Độ phân giải', value: '' }, { label: 'Tấm nền', value: '' }, { label: 'Tần số quét', value: '' }] },
                { group: 'Pin & Hệ điều hành', items: [{ label: 'Dung lượng pin', value: '' }, { label: 'Trọng lượng', value: '' }, { label: 'Hệ điều hành', value: '' }, { label: 'Bảo hành', value: '' }] }
            ];
        }

        function createValueControl(labelText, initialValue) {
            var wrap = document.createElement('div');
            wrap.className = 'space-y-1 js-spec-val-wrap';
            var opts = SPEC_OPTIONS[labelText];
            var inp = document.createElement('input');
            inp.type = 'text';
            inp.className = 'w-full h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-xs text-on-surface js-spec-val-input';
            inp.placeholder = 'Nhập giá trị…';
            inp.value = initialValue || '';

            if (opts && opts.length > 0) {
                var sel = document.createElement('select');
                sel.className = 'w-full h-8 px-2 rounded-lg border border-outline-variant bg-surface text-xs text-on-surface js-spec-val-select';
                var emptyOpt = document.createElement('option');
                emptyOpt.value = '';
                emptyOpt.textContent = '-- Chọn hoặc nhập tay --';
                sel.appendChild(emptyOpt);
                opts.forEach(function (o) {
                    var op = document.createElement('option');
                    op.value = o;
                    op.textContent = o;
                    sel.appendChild(op);
                });
                var customOpt = document.createElement('option');
                customOpt.value = '__CUSTOM__';
                customOpt.textContent = 'Nhập tay…';
                sel.appendChild(customOpt);

                var hasPresetMatch = initialValue && opts.indexOf(initialValue) >= 0;
                if (hasPresetMatch) {
                    sel.value = initialValue;
                    inp.hidden = true;
                } else if (initialValue) {
                    sel.value = '__CUSTOM__';
                    inp.hidden = false;
                } else {
                    sel.value = '';
                    inp.hidden = true;
                }
                sel.addEventListener('change', function () {
                    if (sel.value === '__CUSTOM__') {
                        inp.hidden = false;
                        inp.focus();
                    } else {
                        inp.hidden = true;
                        inp.value = sel.value;
                    }
                });
                wrap.appendChild(sel);
            }
            wrap.appendChild(inp);
            return wrap;
        }

        function appendItemRow(itemsWrap, label, value) {
            var row = document.createElement('div');
            row.className = 'tc-spec-item-row js-spec-item';

            var labelInp = document.createElement('input');
            labelInp.type = 'text';
            labelInp.className = 'w-full h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-xs text-on-surface font-medium js-spec-label';
            labelInp.placeholder = 'Tên thông số (VD: RAM)';
            labelInp.value = label || '';

            var valHolder = document.createElement('div');
            valHolder.appendChild(createValueControl(label || '', value || ''));

            labelInp.addEventListener('change', function () {
                var curVal = valHolder.querySelector('.js-spec-val-input').value || '';
                valHolder.innerHTML = '';
                valHolder.appendChild(createValueControl(labelInp.value.trim(), curVal));
            });

            var delBtn = document.createElement('button');
            delBtn.type = 'button';
            delBtn.textContent = '×';
            delBtn.setAttribute('aria-label', 'Xóa thông số');
            delBtn.className = 'w-8 h-8 rounded-lg border border-outline-variant bg-surface text-error hover:bg-error-container text-sm font-bold shrink-0';
            delBtn.style.cursor = 'pointer';
            delBtn.addEventListener('click', function () { row.remove(); });

            row.appendChild(labelInp);
            row.appendChild(valHolder);
            row.appendChild(delBtn);
            itemsWrap.appendChild(row);
        }

        function appendGroupCard(container, groupData) {
            var card = document.createElement('div');
            card.className = 'tc-spec-group-card space-y-2.5 js-spec-group';

            var head = document.createElement('div');
            head.className = 'flex items-center gap-2';

            var gName = document.createElement('input');
            gName.type = 'text';
            gName.className = 'flex-1 h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-xs font-bold text-on-surface js-spec-group-name';
            gName.placeholder = 'Tên nhóm (VD: Màn hình)';
            gName.value = (groupData && groupData.group) || '';

            var addRowBtn = document.createElement('button');
            addRowBtn.type = 'button';
            addRowBtn.textContent = '+ Dòng';
            addRowBtn.className = 'h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-[11px] font-semibold text-primary shrink-0';
            addRowBtn.style.cursor = 'pointer';

            var delGroupBtn = document.createElement('button');
            delGroupBtn.type = 'button';
            delGroupBtn.textContent = 'Xóa nhóm';
            delGroupBtn.className = 'h-8 px-2.5 rounded-lg border border-outline-variant bg-surface text-[11px] font-semibold text-error shrink-0';
            delGroupBtn.style.cursor = 'pointer';

            head.appendChild(gName);
            head.appendChild(addRowBtn);
            head.appendChild(delGroupBtn);

            var itemsWrap = document.createElement('div');
            itemsWrap.className = 'space-y-2';

            var initItems = (groupData && Array.isArray(groupData.items) && groupData.items.length > 0)
                ? groupData.items
                : [{ label: '', value: '' }];
            initItems.forEach(function (it) {
                appendItemRow(itemsWrap, it.label || '', it.value || '');
            });

            addRowBtn.addEventListener('click', function () { appendItemRow(itemsWrap, '', ''); });
            delGroupBtn.addEventListener('click', function () { card.remove(); });

            card.appendChild(head);
            card.appendChild(itemsWrap);
            container.appendChild(card);
        }

        function renderSpecsBuilder(container, groups) {
            container.innerHTML = '';
            (Array.isArray(groups) ? groups : []).forEach(function (g) {
                appendGroupCard(container, g);
            });
        }

        function serializeSpecsBuilder(container) {
            var result = [];
            container.querySelectorAll('.js-spec-group').forEach(function (card) {
                var gName = (card.querySelector('.js-spec-group-name').value || '').trim();
                if (!gName) return;
                var items = [];
                card.querySelectorAll('.js-spec-item').forEach(function (row) {
                    var label = (row.querySelector('.js-spec-label').value || '').trim();
                    var valInput = row.querySelector('.js-spec-val-input');
                    var val = valInput ? (valInput.value || '').trim() : '';
                    if (label && val) items.push({ label: label, value: val });
                });
                if (items.length > 0) result.push({ group: gName, items: items });
            });
            return JSON.stringify(result);
        }

        var openCreateBtn = document.getElementById('open-create-product-btn');
        var closeCreateBtn = document.getElementById('admin-create-prod-close');
        var cancelCreateBtn = document.getElementById('admin-create-prod-cancel');
        var createForm = document.getElementById('admin-create-product-form');
        var createCatSel = document.getElementById('cat-prod-category');
        var createBuilder = document.getElementById('create-specs-builder');
        var createHidden = document.getElementById('create-specs-json-hidden');
        var createAddGroupBtn = document.getElementById('create-add-spec-group-btn');

        function loadCreatePreset() {
            if (!createBuilder) return;
            var opt = createCatSel && createCatSel.options[createCatSel.selectedIndex];
            var catName = opt ? (opt.getAttribute('data-cat-name') || opt.textContent || '') : '';
            renderSpecsBuilder(createBuilder, getPresetForCategory(catName));
        }
        function closeCreateModal() {
            if (!createModal) return;
            createModal.classList.remove('is-open');
            document.body.style.overflow = '';
            if (openCreateBtn) openCreateBtn.focus();
        }
        if (openCreateBtn && createModal) {
            openCreateBtn.addEventListener('click', function () {
                loadCreatePreset();
                createModal.hidden = false;
                createModal.classList.add('is-open');
                document.body.style.overflow = 'hidden';
                var skuEl = document.getElementById('cat-prod-sku');
                if (skuEl) skuEl.focus();
            });
        }
        if (createCatSel) createCatSel.addEventListener('change', loadCreatePreset);
        if (createAddGroupBtn) createAddGroupBtn.addEventListener('click', function () { appendGroupCard(createBuilder, { group: '', items: [] }); });
        if (createForm) createForm.addEventListener('submit', function () { createHidden.value = serializeSpecsBuilder(createBuilder); });
        if (closeCreateBtn) closeCreateBtn.addEventListener('click', closeCreateModal);
        if (cancelCreateBtn) cancelCreateBtn.addEventListener('click', closeCreateModal);
        if (createModal) createModal.addEventListener('click', function (e) { if (e.target === createModal) closeCreateModal(); });

        var form = document.getElementById('admin-product-specs-form');
        var subtitle = document.getElementById('admin-specs-modal-subtitle');
        var hiddenInput = document.getElementById('admin-specs-json-input');
        var editBuilder = document.getElementById('edit-specs-builder');
        var editAddGroupBtn = document.getElementById('edit-add-spec-group-btn');
        var closeBtn = document.getElementById('admin-specs-close-btn');
        var cancelBtn = document.getElementById('admin-specs-cancel-btn');
        var lastTrigger = null;
        var ctx = (form && form.getAttribute('data-ctx')) || '';

        function closeEditModal() {
            if (!modal) return;
            modal.classList.remove('is-open');
            document.body.style.overflow = '';
            if (lastTrigger) lastTrigger.focus();
        }

        window.tcOpenProductSpecsModal = function (btn) {
            if (!btn || !modal || !form || !editBuilder) return;
            lastTrigger = btn;
            var id = btn.getAttribute('data-id') || '';
            var sku = btn.getAttribute('data-sku') || '';
            var name = btn.getAttribute('data-name') || '';
            var catName = btn.getAttribute('data-category') || '';
            var raw = btn.getAttribute('data-specs') || '[]';
            form.action = ctx + '/admin/catalog/products/' + encodeURIComponent(id) + '/specs';
            subtitle.textContent = sku + ' · ' + name;
            var parsed = [];
            try { parsed = JSON.parse(raw); } catch (err) { parsed = []; }
            if (!Array.isArray(parsed) || parsed.length === 0) {
                parsed = getPresetForCategory(catName);
            }
            renderSpecsBuilder(editBuilder, parsed);
            modal.hidden = false;
            modal.classList.add('is-open');
            document.body.style.overflow = 'hidden';
        };

        if (editAddGroupBtn) editAddGroupBtn.addEventListener('click', function () { appendGroupCard(editBuilder, { group: '', items: [] }); });
        if (form) form.addEventListener('submit', function () { hiddenInput.value = serializeSpecsBuilder(editBuilder); });
        if (closeBtn) closeBtn.addEventListener('click', closeEditModal);
        if (cancelBtn) cancelBtn.addEventListener('click', closeEditModal);
        if (modal) modal.addEventListener('click', function (e) { if (e.target === modal) closeEditModal(); });

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                if (modal && modal.classList.contains('is-open')) closeEditModal();
                if (createModal && createModal.classList.contains('is-open')) closeCreateModal();
            }
        });
    })();
})();
