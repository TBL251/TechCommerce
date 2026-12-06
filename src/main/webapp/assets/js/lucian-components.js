/* TechCommerce Lucian UX/UI Interactive Runtime
 * License attributions for ported components:
 * - Lucian UX/UI Prompt #447 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#447
 * - Lucian UX/UI Prompt #429 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#429
 * - Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039
 * - Lucian UX/UI Prompt #406 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#406
 * - Lucian UX/UI Prompt #036 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#036
 * - Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072
 */
(function () {
  function applyTheme(theme) {
    var dark = theme === 'dark';
    document.documentElement.setAttribute('data-theme', dark ? 'dark' : 'light');
    document.documentElement.classList.toggle('dark', dark);
    try { localStorage.setItem('tc-theme', dark ? 'dark' : 'light'); } catch (_) {}
    document.querySelectorAll('.u447-b').forEach(function (b) {
      b.setAttribute('aria-checked', String(dark));
    });
  }

  /* #447 Day-night dark mode toggle */
  function initThemeToggles(scope) {
    var dark = document.documentElement.getAttribute('data-theme') === 'dark';
    scope.querySelectorAll('.u447').forEach(function (root) {
      var b = root.querySelector('.u447-b');
      if (!b) return;
      b.setAttribute('aria-checked', String(dark));
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      b.addEventListener('click', function () {
        var nextDark = b.getAttribute('aria-checked') !== 'true';
        applyTheme(nextDark ? 'dark' : 'light');
      });
    });
  }

  /* #429 Search autocomplete */
  function initSearchAutocomplete(scope) {
    var mac = /Mac|iPhone|iPad/.test(navigator.platform || navigator.userAgent || '');
    var P = {
      product: '<rect x="3.5" y="4.5" width="17" height="12" rx="2.5"/><path d="M2 19.5h20"/>',
      category: '<rect x="3.5" y="3.5" width="7.5" height="7.5" rx="2"/><rect x="13" y="3.5" width="7.5" height="7.5" rx="2"/><rect x="3.5" y="13" width="7.5" height="7.5" rx="2"/><rect x="13" y="13" width="7.5" height="7.5" rx="2"/>',
      store: '<path d="M12 21s6.5-5.6 6.5-11a6.5 6.5 0 1 0-13 0c0 5.4 6.5 11 6.5 11z"/><circle cx="12" cy="10" r="2.2"/>'
    };
    var DATA = [
      ['product', 'MacBook Pro 14 M4', 'Laptop · HN-01', '/products?q=MacBook+Pro+14'],
      ['product', 'MacBook Air 13 M3 16GB', 'Laptop', '/products?q=MacBook+Air+M3'],
      ['product', 'iPhone 16 Pro 256GB Titan', 'Điện thoại', '/products?q=iPhone+16+Pro'],
      ['product', 'Dell UltraSharp U2723QE 4K', 'Màn hình', '/products?q=Dell+UltraSharp'],
      ['product', 'ASUS Dual RTX 4070 SUPER', 'Linh kiện PC', '/products?q=RTX+4070'],
      ['category', 'Laptop & Workstation', 'Danh mục', '/products?q=laptop'],
      ['category', 'Điện thoại & Tablet', 'Danh mục', '/products?q=dien+thoai'],
      ['store', 'Chi nhánh HN-01 · Hà Nội', 'Cửa hàng', '/stores'],
      ['store', 'Chi nhánh HCM-01 · TP.HCM', 'Cửa hàng', '/stores'],
      ['store', 'Chi nhánh DN-01 · Đà Nẵng', 'Cửa hàng', '/stores']
    ];
    function esc(s) {
      return String(s).replace(/[&<>"]/g, function (c) {
        return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c];
      });
    }
    function hl(s, t) {
      var i = s.toLowerCase().indexOf(t);
      return i < 0 ? esc(s) : esc(s.slice(0, i)) + '<mark>' + esc(s.slice(i, i + t.length)) + '</mark>' + esc(s.slice(i + t.length));
    }

    scope.querySelectorAll('.u429').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var q = function (s) { return root.querySelector(s); };
      var input = q('.u429-in'), kbd = q('.u429-kb'), pill = q('.u429-pill'), lb = q('.u429-lb'), live = q('.u429-live');
      if (!input || !lb || !pill) return;
      var form = root.closest('form');
      var ctx = root.dataset.contextPath || '';
      var uid = 'u429' + Math.random().toString(36).slice(2, 7);
      lb.id = uid + 'lb';
      input.setAttribute('aria-controls', lb.id);
      if (kbd) kbd.textContent = mac ? '⌘K' : 'Ctrl K';
      var list = [], act = -1;

      function setOpen(v) {
        root.classList.toggle('is-open', v);
        input.setAttribute('aria-expanded', v ? 'true' : 'false');
        if (!v) input.removeAttribute('aria-activedescendant');
      }
      function paint(jump) {
        Array.prototype.forEach.call(lb.querySelectorAll('.u429-o'), function (o, i) {
          o.setAttribute('aria-selected', i === act ? 'true' : 'false');
        });
        if (jump) { pill.style.transition = 'none'; void pill.offsetWidth; }
        pill.style.setProperty('--py', (Math.max(0, act) * 40) + 'px');
        pill.style.setProperty('--po', act >= 0 ? 1 : 0);
        if (jump) { void pill.offsetWidth; pill.style.transition = ''; }
        if (act >= 0) input.setAttribute('aria-activedescendant', uid + act);
        else input.removeAttribute('aria-activedescendant');
      }
      var reqSeq = 0;
      function drawList(t) {
        lb.innerHTML = list.length ? list.map(function (d, i) {
          var ic = '<span class="u429-ic" aria-hidden="true"><svg viewBox="0 0 24 24">' + P[d[0]] + '</svg></span>';
          return '<div class="u429-o" role="option" id="' + uid + i + '" aria-selected="false" style="--i:' + i + '">' +
            ic + '<span class="u429-t">' + hl(d[1], t) + '</span><span class="u429-m">' + esc(d[2]) +
            '</span><span class="u429-en" aria-hidden="true">↵</span></div>';
        }).join('') : '<div class="u429-no">Nhấn Enter để tìm “' + esc(input.value.trim()) + '”</div>';
        var was = root.classList.contains('is-open');
        setOpen(true);
        if (!was) {
          Array.prototype.forEach.call(lb.children, function (o) {
            o.style.animation = 'none'; void o.offsetWidth; o.style.animation = '';
          });
        }
        act = list.length ? 0 : -1;
        paint(true);
        if (live) live.textContent = list.length ? list.length + ' gợi ý' : 'Không có gợi ý nhanh';
      }
      function render() {
        var raw = input.value.trim();
        var t = raw.toLowerCase();
        if (!t) { list = []; setOpen(false); return; }
        list = DATA.filter(function (d) {
          return d[1].toLowerCase().indexOf(t) >= 0 || d[2].toLowerCase().indexOf(t) >= 0;
        }).slice(0, 4);
        drawList(t);
        var mySeq = ++reqSeq;
        fetch(ctx + '/api/products/suggest?q=' + encodeURIComponent(raw), { credentials: 'same-origin' })
          .then(function (r) { return r.ok ? r.json() : null; })
          .then(function (rows) {
            if (mySeq !== reqSeq || !Array.isArray(rows) || !rows.length) return;
            list = rows.slice(0, 5).map(function (item) {
              return ['product', item.name, item.meta, item.url];
            });
            drawList(t);
          })
          .catch(function () {});
      }
      function choose(i) {
        var d = list[i];
        if (!d) return;
        input.value = d[1];
        setOpen(false);
        if (d[3]) window.location.assign(ctx + d[3]);
        else if (form) form.submit();
      }
      input.addEventListener('input', render);
      input.addEventListener('focus', function () { if (input.value.trim()) render(); });
      input.addEventListener('keydown', function (e) {
        var open = root.classList.contains('is-open');
        if ((e.key === 'ArrowDown' || e.key === 'ArrowUp') && list.length) {
          e.preventDefault();
          if (!open) { render(); return; }
          act = (act + (e.key === 'ArrowDown' ? 1 : -1) + list.length) % list.length;
          paint(false);
        } else if (e.key === 'Enter' && open && act >= 0) {
          e.preventDefault();
          choose(act);
        } else if (e.key === 'Escape' && open) {
          e.preventDefault();
          e.stopPropagation();
          setOpen(false);
        }
      });
      q('.u429-dd').addEventListener('mousedown', function (e) { e.preventDefault(); });
      lb.addEventListener('pointermove', function (e) {
        var o = e.target.closest('.u429-o');
        if (!o) return;
        var i = Array.prototype.indexOf.call(lb.children, o);
        if (i !== act) { act = i; paint(false); }
      });
      lb.addEventListener('click', function (e) {
        var o = e.target.closest('.u429-o');
        if (o) choose(Array.prototype.indexOf.call(lb.children, o));
      });
      root.addEventListener('focusout', function (e) {
        if (!e.relatedTarget || !root.contains(e.relatedTarget)) setOpen(false);
      });
    });

    if (!window._tcSearchShortcutBound) {
      window._tcSearchShortcutBound = true;
      document.addEventListener('keydown', function (e) {
        if ((e.metaKey || e.ctrlKey) && (e.key === 'k' || e.key === 'K')) {
          var target = document.querySelector('header .u429-in');
          if (target) { e.preventDefault(); target.focus({ preventScroll: true }); target.select(); }
        }
      });
    }
  }

  /* #039 Sliding pill tabs (live region / role filtering) */
  function initSlidingTabs(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u039').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var tabs = Array.prototype.slice.call(root.querySelectorAll('.u039-tab'));
      var pill = root.querySelector('.u039-pill');
      var targetSel = root.dataset.filterTarget;
      var attrName = root.dataset.filterAttr || 'filterKey';
      var countEl = root.dataset.countTarget ? document.querySelector(root.dataset.countTarget) : null;
      if (!tabs.length || !pill) return;
      var cur = tabs.findIndex(function (t) { return t.getAttribute('aria-selected') === 'true'; });
      if (cur < 0) cur = 0;

      function movePill(animate) {
        var t = tabs[cur];
        if (!t) return;
        if (!animate) pill.style.transition = 'none';
        pill.style.setProperty('--x', t.offsetLeft + 'px');
        pill.style.setProperty('--w', t.offsetWidth + 'px');
        if (!animate) { void pill.offsetWidth; pill.style.transition = ''; }
      }
      function applyFilter(dir, animateItems) {
        if (!targetSel) return;
        var val = tabs[cur].dataset.filterValue || 'ALL';
        var items = document.querySelectorAll(targetSel);
        var visible = 0;
        items.forEach(function (el) {
          var itemVal = (el.dataset[attrName] || '').toUpperCase();
          var match = val === 'ALL' || itemVal === val.toUpperCase();
          el.hidden = !match;
          el.classList.remove('u039-item-enter');
          if (match) {
            if (animateItems && !rm) {
              el.style.setProperty('--dir', dir);
              el.style.setProperty('--stagger', visible);
              void el.offsetWidth;
              el.classList.add('u039-item-enter');
            }
            visible++;
          }
        });
        if (countEl) countEl.textContent = String(visible);
      }
      function select(i, focus) {
        var dir = i >= cur ? 1 : -1;
        cur = i;
        tabs.forEach(function (t, k) {
          t.setAttribute('aria-selected', String(k === i));
          t.tabIndex = k === i ? 0 : -1;
        });
        if (focus) tabs[i].focus();
        movePill(true);
        applyFilter(dir, true);
      }
      tabs.forEach(function (t, i) {
        t.tabIndex = i === cur ? 0 : -1;
        t.addEventListener('click', function () { select(i, false); });
        t.addEventListener('keydown', function (e) {
          var d = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0;
          if (d) { e.preventDefault(); select((i + d + tabs.length) % tabs.length, true); }
        });
      });
      movePill(false);
      applyFilter(1, false);
      window.addEventListener('resize', function () { movePill(false); });
    });
  }

  /* #406 Verification code (6-box OTP bound to hidden input & real form) */
  function initVerificationCode(scope) {
    scope.querySelectorAll('.u406').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var row = root.querySelector('.u406-row'), live = root.querySelector('.u406-live');
      var hiddenId = root.dataset.hiddenTarget || 'otp';
      var hiddenOtp = document.getElementById(hiddenId);
      var form = root.closest('form');
      if (!row) return;
      row.innerHTML = '';
      var vals = ['', '', '', '', '', ''], bs = [], ins = [], gs = [];

      for (var k = 0; k < 6; k++) {
        var b = document.createElement('div');
        b.className = 'u406-b';
        b.style.setProperty('--i', k);
        b.style.setProperty('--mx', ((2.5 - k) * 50) + 'px');
        b.style.setProperty('--d', Math.abs(2.5 - k) * 2);
        b.innerHTML = '<input id="otp-box-' + k + '" class="u406-in otp-digit" inputmode="numeric" pattern="[0-9]*" maxlength="6" autocomplete="' +
          (k ? 'off' : 'one-time-code') + '"' + (k === 0 ? ' autofocus' : '') + '><span class="u406-g" aria-hidden="true"></span>';
        b.querySelector('input').setAttribute('aria-label', 'Chữ số OTP thứ ' + (k + 1));
        row.appendChild(b);
        bs.push(b); ins.push(b.querySelector('input')); gs.push(b.querySelector('.u406-g'));
      }

      function syncHidden() {
        if (hiddenOtp) hiddenOtp.value = vals.join('');
      }
      function render(popAt) {
        ins.forEach(function (d, j) {
          d.value = vals[j];
          bs[j].classList.toggle('is-fill', !!vals[j]);
          if (gs[j].textContent !== vals[j]) {
            gs[j].textContent = vals[j];
            if (vals[j] && popAt && popAt.indexOf(j) >= 0) {
              gs[j].classList.remove('is-pop');
              void gs[j].offsetWidth;
              gs[j].classList.add('is-pop');
            }
          }
        });
        syncHidden();
      }
      function cur(j) {
        bs.forEach(function (b, n) { b.classList.toggle('is-cur', n === j); });
        if (j >= 0 && ins[j]) ins[j].focus({ preventScroll: true });
      }
      function fill(i, text) {
        var ds = String(text).replace(/\D/g, '').split('');
        if (!ds.length) return;
        if (ds.length >= 6) i = 0;
        var changed = [];
        ds.forEach(function (c, j) { if (i + j < 6) { vals[i + j] = c; changed.push(i + j); } });
        row.classList.remove('is-err');
        render(changed);
        var next = vals.indexOf('');
        if (next < 0) { cur(-1); if (live) live.textContent = 'Đã nhập đủ 6 chữ số OTP'; }
        else cur(Math.max(next, Math.min(5, i + ds.length)));
      }
      function shakeErr() {
        row.classList.add('is-err');
        row.classList.remove('is-shake');
        void row.offsetWidth;
        row.classList.add('is-shake');
        if (live) live.textContent = 'Vui lòng nhập đủ 6 chữ số xác thực';
      }

      ins.forEach(function (d, i) {
        d.addEventListener('focus', function () { bs.forEach(function (b, n) { b.classList.toggle('is-cur', n === i); }); });
        d.addEventListener('blur', function () { bs[i].classList.remove('is-cur'); });
        d.addEventListener('input', function () {
          var v = d.value.replace(/\D/g, ''), old = vals[i];
          if (!v) { vals[i] = ''; render(); return; }
          var add = v;
          if (old && v.length > 1) add = v.indexOf(old) === 0 ? v.slice(old.length) : v.slice(0, v.length - old.length) || v;
          fill(i, add);
        });
        d.addEventListener('paste', function (e) {
          var t = e.clipboardData && e.clipboardData.getData('text');
          if (!t) return;
          e.preventDefault();
          fill(i, t);
        });
        d.addEventListener('keydown', function (e) {
          if (e.key === 'Backspace') {
            e.preventDefault();
            if (vals[i]) { vals[i] = ''; render(); cur(i); }
            else if (i > 0) { vals[i - 1] = ''; render(); cur(i - 1); }
          } else if (e.key === 'ArrowLeft' && i > 0) { e.preventDefault(); cur(i - 1); }
          else if (e.key === 'ArrowRight' && i < 5) { e.preventDefault(); cur(i + 1); }
        });
      });

      if (root.dataset.initialError === 'true') shakeErr();

      if (form) {
        var submitting = false;
        form.addEventListener('submit', function (e) {
          syncHidden();
          if (!hiddenOtp || hiddenOtp.value.length !== 6 || submitting) {
            e.preventDefault();
            if (!submitting) { shakeErr(); cur(Math.max(0, vals.indexOf(''))); }
            return;
          }
          submitting = true;
          row.classList.add('is-busy');
          var btn = form.querySelector('button[type="submit"]');
          if (btn) btn.disabled = true;
        });
      }
    });
  }

  /* #036 Password strength meter */
  function initPasswordMeters(scope) {
    var TEST = {
      len: function (v) { return v.length >= 8; },
      up: function (v) { return /[A-Z]/.test(v); },
      num: function (v) { return /\d/.test(v); },
      sym: function (v) { return /[^A-Za-z0-9]/.test(v); }
    };
    var LV = [
      ['Nhập mật khẩu', 'var(--ux-line-2)'],
      ['Yếu', '#EF4444'],
      ['Trung bình', '#F59E0B'],
      ['Khá mạnh', '#3B82F6'],
      ['Mạnh', 'var(--ux-mint)']
    ];
    scope.querySelectorAll('.u036').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var input = root.querySelector('.u036-in');
      var eye = root.querySelector('.u036-eye');
      var segs = root.querySelectorAll('.u036-meter i');
      var word = root.querySelector('.u036-word');
      var rules = Array.prototype.slice.call(root.querySelectorAll('.u036-r'));
      if (!input) return;

      function update() {
        var v = input.value, n = 0;
        rules.forEach(function (r) {
          var ok = TEST[r.dataset.r] ? TEST[r.dataset.r](v) : false;
          r.classList.toggle('ok', ok);
          if (ok) n++;
        });
        var lv = v ? Math.max(1, n) : 0;
        root.style.setProperty('--lv', LV[lv][1]);
        Array.prototype.forEach.call(segs, function (s, i) { s.classList.toggle('on', i < lv); });
        if (word) word.textContent = LV[lv][0];
      }
      input.addEventListener('input', update);
      if (eye) {
        eye.addEventListener('click', function () {
          var show = input.type === 'password';
          input.type = show ? 'text' : 'password';
          root.classList.toggle('is-show', show);
          eye.setAttribute('aria-pressed', String(show));
          eye.setAttribute('aria-label', show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
        });
      }
      update();
    });
  }

  /* #072 Collapsing inline alerts */
  function initCollapsingAlerts(scope) {
    scope.querySelectorAll('.u072').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var its = Array.prototype.slice.call(root.querySelectorAll('.u072-it'));
      its.forEach(function (it, i) {
        var closeBtn = it.querySelector('.u072-x');
        if (!closeBtn) return;
        closeBtn.addEventListener('click', function () {
          it.classList.add('gone');
          it.inert = true;
          var rest = its.filter(function (x) { return !x.classList.contains('gone'); });
          var next = rest.filter(function (x) { return its.indexOf(x) > i; })[0] || rest[rest.length - 1];
          if (next && next.querySelector('.u072-x')) {
            next.querySelector('.u072-x').focus({ preventScroll: true });
          }
        });
      });
    });
  }

  function initAll(scope) {
    var root = scope || document;
    initThemeToggles(root);
    initSearchAutocomplete(root);
    initSlidingTabs(root);
    initVerificationCode(root);
    initPasswordMeters(root);
    initCollapsingAlerts(root);
  }

  window.TechCommerceLucian = { init: initAll, applyTheme: applyTheme };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function () { initAll(document); });
  } else {
    initAll(document);
  }
})();
