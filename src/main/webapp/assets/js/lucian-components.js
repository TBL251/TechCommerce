/* TechCommerce Lucian UX/UI Interactive Runtime
 * License attributions for ported components:
 * - Lucian UX/UI Prompt #447 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#447
 * - Lucian UX/UI Prompt #429 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#429
 * - Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039
 * - Lucian UX/UI Prompt #406 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#406
 * - Lucian UX/UI Prompt #036 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#036
 * - Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072
 * - Lucian UX/UI Prompt #403 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#403
 * - Lucian UX/UI Prompt #401 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#401
 * - Lucian UX/UI Prompt #405 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#405
 * - Lucian UX/UI Prompt #433 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#433
 * - Lucian UX/UI Prompt #008 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#008
 * - Lucian UX/UI Prompt #022 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#022
 * - Lucian UX/UI Prompt #004 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#004
 * - Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438
 * - Lucian UX/UI Prompt #450 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#450
 * - Lucian UX/UI Prompt #436 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#436
 * - Lucian UX/UI Prompt #018 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#018
 * - Lucian UX/UI Prompt #443 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#443
 * - Lucian UX/UI Prompt #444 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#444
 * - Lucian UX/UI Prompt #089 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#089
 * - Lucian UX/UI Prompt #090 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#090
 * - Lucian UX/UI Prompt #092 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#092
 * - Lucian UX/UI Prompt #440 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#440
 * - Lucian UX/UI Prompt #095 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#095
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
      component: '<rect x="6" y="6" width="12" height="12" rx="2"/><path d="M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4"/>',
      phone: '<rect x="6.5" y="2.5" width="11" height="19" rx="2.5"/><path d="M11 18.5h2"/>',
      monitor: '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M8 20h8M12 16v4"/>',
      category: '<rect x="3.5" y="3.5" width="7.5" height="7.5" rx="2"/><rect x="13" y="3.5" width="7.5" height="7.5" rx="2"/><rect x="3.5" y="13" width="7.5" height="7.5" rx="2"/><rect x="13" y="13" width="7.5" height="7.5" rx="2"/>',
      store: '<path d="M12 21s6.5-5.6 6.5-11a6.5 6.5 0 1 0-13 0c0 5.4 6.5 11 6.5 11z"/><circle cx="12" cy="10" r="2.2"/>',
      recent: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5v4.8l3 1.8"/>'
    };
    var RECENT_KEY = 'tc_recent_searches';
    var HOT_QUERIES = [
      'MacBook Pro M4',
      'iPhone 16 Pro',
      'RTX 4070',
      'Màn hình 4K',
      'Sony WH-1000XM5',
      'Keychron Q1'
    ];
    function getRecent() {
      try {
        var raw = localStorage.getItem(RECENT_KEY);
        var arr = raw ? JSON.parse(raw) : [];
        return Array.isArray(arr) ? arr.filter(Boolean).slice(0, 6) : [];
      } catch (_) { return []; }
    }
    function saveRecent(term) {
      var clean = String(term || '').trim();
      if (!clean) return;
      try {
        var next = [clean].concat(getRecent().filter(function (x) { return x.toLowerCase() !== clean.toLowerCase(); })).slice(0, 6);
        localStorage.setItem(RECENT_KEY, JSON.stringify(next));
      } catch (_) {}
    }
    function clearRecent() {
      try { localStorage.removeItem(RECENT_KEY); } catch (_) {}
    }
    function iconForCategory(cat, meta) {
      var s = ((cat || '') + ' ' + (meta || '')).toLowerCase();
      if (/linh-kien|linh kiện|gpu|rtx|cpu|nguồn|ram|ssd|pc/.test(s)) return 'component';
      if (/dien-thoai|điện thoại|phone|tablet/.test(s)) return 'phone';
      if (/man-hinh|màn hình|monitor/.test(s)) return 'monitor';
      return 'product';
    }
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
        act = -1;
        paint(true);
        if (live) live.textContent = list.length ? list.length + ' gợi ý' : 'Không có gợi ý nhanh';
      }
      function drawDiscovery() {
        var recents = getRecent();
        list = recents.map(function (term) {
          return ['recent', term, 'Gần đây', '/products?q=' + encodeURIComponent(term)];
        });
        var html = '';
        if (recents.length) {
          html += '<div class="u429-sec-hd"><span>Tìm kiếm gần đây</span><button type="button" class="u429-clear-btn" data-clear-recent="1">Xóa</button></div>';
          html += list.map(function (d, i) {
            var ic = '<span class="u429-ic" aria-hidden="true"><svg viewBox="0 0 24 24">' + P.recent + '</svg></span>';
            return '<div class="u429-o" role="option" id="' + uid + i + '" aria-selected="false" data-opt-idx="' + i + '" style="--i:' + i + '">' +
              ic + '<span class="u429-t">' + esc(d[1]) + '</span><span class="u429-m">Gần đây</span><span class="u429-en" aria-hidden="true">↵</span></div>';
          }).join('');
        }
        html += '<div class="u429-sec-hd"><span>Tìm kiếm đang hot</span></div>';
        html += '<div class="u429-hot-chips">' + HOT_QUERIES.map(function (term) {
          return '<button type="button" class="u429-hot-chip" data-hot-query="' + esc(term) + '">🔥 ' + esc(term) + '</button>';
        }).join('') + '</div>';
        lb.innerHTML = html;
        setOpen(true);
        act = -1;
        paint(true);
      }
      function render() {
        var raw = input.value.trim();
        var t = raw.toLowerCase();
        if (!t) { drawDiscovery(); return; }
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
              return [iconForCategory(item.category, item.meta), item.name, item.meta, item.url];
            });
            drawList(t);
          })
          .catch(function () {});
      }
      function choose(i) {
        var d = list[i];
        if (!d) return;
        saveRecent(d[1]);
        input.value = d[1];
        setOpen(false);
        if (d[3]) window.location.assign(ctx + d[3]);
        else if (form) form.submit();
      }
      if (form) {
        form.addEventListener('submit', function () {
          if (input.value.trim()) saveRecent(input.value.trim());
        });
      }
      input.addEventListener('input', render);
      input.addEventListener('focus', function () { render(); });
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
        var opts = lb.querySelectorAll('.u429-o');
        var i = Array.prototype.indexOf.call(opts, o);
        if (i !== act) { act = i; paint(false); }
      });
      lb.addEventListener('click', function (e) {
        if (e.target.closest('[data-clear-recent]')) {
          e.preventDefault();
          clearRecent();
          drawDiscovery();
          return;
        }
        var hot = e.target.closest('[data-hot-query]');
        if (hot) {
          e.preventDefault();
          var term = hot.getAttribute('data-hot-query');
          saveRecent(term);
          input.value = term;
          setOpen(false);
          window.location.assign(ctx + '/products?q=' + encodeURIComponent(term));
          return;
        }
        var o = e.target.closest('.u429-o');
        if (o) {
          var opts = lb.querySelectorAll('.u429-o');
          choose(Array.prototype.indexOf.call(opts, o));
        }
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
          var allowed = val.toUpperCase().split(',');
          var match = val === 'ALL' || allowed.indexOf(itemVal) !== -1;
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
        var emptyEl = root.dataset.emptyTarget ? document.querySelector(root.dataset.emptyTarget) : null;
        if (emptyEl) emptyEl.hidden = visible > 0;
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
      if (document.fonts && document.fonts.ready) {
        document.fonts.ready.then(function () { movePill(false); });
      }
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
      ['Nhập mật khẩu', 'var(--ux-ink-2)'],
      ['Yếu', '#DC2626'],
      ['Trung bình', '#B45309'],
      ['Khá mạnh', '#2563EB'],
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

  /* #403 Email sign-in form (floating labels, realistic blinking eye, shake validation, morph submit) */
  function initEmailSignInForm(scope) {
    scope.querySelectorAll('.u403').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var form = root.querySelector('.u403-form');
      var fs = Array.prototype.slice.call(root.querySelectorAll('.u403-f'));
      var ins = root.querySelectorAll('.u403-in');
      var em = ins[0], pw = ins[1];
      var eye = root.querySelector('.u403-eye');
      var go = root.querySelector('.u403-go');
      var msg = root.querySelector('.u403-msg');
      var live = root.querySelector('.u403-live');
      if (!form || !em || !pw || !go) return;

      function sync() {
        fs.forEach(function (f, k) {
          f.classList.toggle('is-up', f.classList.contains('is-f') || !!ins[k].value);
        });
      }
      root._tcSync = sync;
      root.addEventListener('pointerdown', function (e) {
        fs.forEach(function (f) { f.classList.toggle('is-f', f.contains(e.target)); });
        sync();
      });
      [em, pw].forEach(function (inp, k) {
        inp.addEventListener('focus', function () { fs[k].classList.add('is-f'); sync(); });
        inp.addEventListener('blur', function () { fs[k].classList.remove('is-f'); sync(); });
        inp.addEventListener('input', function () {
          if (fs[k].classList.contains('is-err')) {
            fs[k].classList.remove('is-err');
            if (msg) msg.classList.remove('is-on');
            inp.removeAttribute('aria-invalid');
          }
          sync();
        });
      });
      if (eye) {
        eye.addEventListener('click', function () {
          var show = eye.getAttribute('aria-pressed') !== 'true';
          eye.setAttribute('aria-pressed', String(show));
          eye.setAttribute('aria-label', show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
          pw.type = show ? 'text' : 'password';
        });
      }
      if (root.dataset.initialError === 'true') {
        fs[1].classList.add('is-err', 'is-shake');
        pw.setAttribute('aria-invalid', 'true');
      }
      form.addEventListener('submit', function (e) {
        if (go.classList.contains('is-busy')) { e.preventDefault(); return; }
        var emailOk = /\S+@\S+\.\S+/.test((em.value || '').trim());
        var pwOk = !!(pw.value && pw.value.length > 0);
        if (!emailOk || !pwOk) {
          e.preventDefault();
          var idx = !emailOk ? 0 : 1;
          var targetField = fs[idx], targetInput = idx === 0 ? em : pw;
          targetField.classList.remove('is-shake');
          void targetField.offsetWidth;
          targetField.classList.add('is-err', 'is-shake');
          targetInput.setAttribute('aria-invalid', 'true');
          if (msg) {
            msg.textContent = idx === 0 ? 'Vui lòng nhập email hợp lệ' : 'Vui lòng nhập mật khẩu';
            msg.classList.add('is-on');
          }
          targetInput.focus({ preventScroll: true });
          return;
        }
        fs.forEach(function (f) { f.classList.remove('is-f'); });
        sync();
        go.classList.add('is-busy');
        go.setAttribute('aria-busy', 'true');
        if (live) live.textContent = 'Đang kiểm tra tài khoản';
      });
      sync();
      setTimeout(sync, 250);
    });
  }

  /* #401 Google sign-in button (light/dark adaptive + 4-color spinning arc before OAuth redirect) */
  function initGoogleSignInButton(scope) {
    scope.querySelectorAll('.u401').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var b = root.querySelector('.u401-b');
      var lb = root.querySelector('.u401-lb');
      var live = root.querySelector('.u401-live');
      if (!b || !lb) return;
      var sp = lb.querySelectorAll('span');
      var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
      function fit(k) {
        var w = sp[k] ? sp[k].offsetWidth : 0;
        lb.style.width = w ? w + 'px' : '';
      }
      b.addEventListener('click', function () {
        if (b.classList.contains('is-busy')) return;
        fit(0); void lb.offsetWidth;
        b.classList.add('is-busy');
        b.setAttribute('aria-busy', 'true');
        fit(1);
        if (live) live.textContent = 'Đang kết nối Google';
        var href = b.dataset.oauthHref;
        if (href) {
          setTimeout(function () { window.location.assign(href); }, rm ? 40 : 320);
        }
      });
    });
  }

  /* #405 Password reset (floating email field, paper-plane launch, envelope + resend countdown) */
  function initPasswordReset(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u405').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var form = root.querySelector('.u405-a'), b = root.querySelector('.u405-b'), f = root.querySelector('.u405-f'), inp = root.querySelector('.u405-in');
      var send = root.querySelector('.u405-send'), plane = root.querySelector('.u405-plane'), em = root.querySelector('.u405-em');
      var re = root.querySelector('.u405-re'), rl = root.querySelector('.u405-rl'), pr = root.querySelector('.u405-ring .pr'), num = root.querySelector('.u405-ring em'), live = root.querySelector('.u405-live');
      if (!form || !f || !inp || !send) return;
      var COOL = 20, tick = 0, left = 0, gen = 0, sending = false;
      function later(fn, ms) { var g = gen; setTimeout(function () { if (root.isConnected && g === gen) fn(); }, ms); }
      function up() { f.classList.toggle('is-up', f.classList.contains('is-f') || !!inp.value); }
      root.addEventListener('pointerdown', function (e) { f.classList.toggle('is-f', f.contains(e.target)); up(); });
      inp.addEventListener('focus', function () { f.classList.add('is-f'); up(); });
      inp.addEventListener('blur', function () { f.classList.remove('is-f'); up(); });
      inp.addEventListener('input', function () { f.classList.remove('is-err'); inp.removeAttribute('aria-invalid'); up(); });
      function fly(from) {
        if (rm || !plane || !plane.animate) return;
        var box = root.querySelector('.u405-box'), r = from.getBoundingClientRect(), bb = box.getBoundingClientRect(), k = box.offsetWidth / (bb.width || 1);
        var x = (r.left + r.width / 2 - bb.left - bb.width / 2) * k, y = (r.top + r.height / 2 - bb.top - bb.height / 2) * k;
        plane.animate([
          { opacity: 0, transform: 'translate(' + x + 'px,' + y + 'px) rotate(10deg) scale(.6)' },
          { opacity: 1, transform: 'translate(' + (x + 10) + 'px,' + (y - 18) + 'px) rotate(-6deg) scale(1.1)', offset: 0.2 },
          { opacity: 1, transform: 'translate(' + (x + 70) + 'px,' + (y - 70) + 'px) rotate(-18deg) scale(1)', offset: 0.6 },
          { opacity: 0, transform: 'translate(' + (x + 150) + 'px,' + (y - 150) + 'px) rotate(-30deg) scale(.55)' }
        ], { duration: 1000, easing: 'cubic-bezier(.3,.1,.4,1)' });
      }
      function cool() {
        if (!re || !pr || !num || !rl) return;
        clearInterval(tick); left = COOL;
        re.disabled = true; re.classList.remove('is-ready');
        pr.style.transition = 'none'; pr.style.strokeDashoffset = '0'; void pr.offsetWidth; pr.style.transition = '';
        num.textContent = left; rl.textContent = 'Gửi lại mã'; re.setAttribute('aria-label', 'Gửi lại sau ' + left + ' giây');
        tick = setInterval(function () {
          if (!root.isConnected) { clearInterval(tick); return; }
          left -= 1;
          pr.style.strokeDashoffset = (62.8 * (1 - left / COOL)).toFixed(1);
          num.textContent = Math.max(0, left);
          if (left <= 0) { clearInterval(tick); re.disabled = false; re.classList.add('is-ready'); re.removeAttribute('aria-label'); pr.style.strokeDashoffset = '0'; }
          else re.setAttribute('aria-label', 'Gửi lại sau ' + left + ' giây');
        }, 1000);
      }
      form.addEventListener('submit', function (e) {
        if (sending) return;
        var v = (inp.value || '').trim();
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) {
          e.preventDefault();
          f.classList.remove('is-shake'); void f.offsetWidth; f.classList.add('is-err', 'is-shake');
          inp.setAttribute('aria-invalid', 'true');
          if (live) live.textContent = 'Vui lòng kiểm tra địa chỉ email';
          inp.focus();
          return;
        }
        e.preventDefault();
        sending = true;
        gen += 1; f.classList.remove('is-f'); up();
        fly(send);
        if (live) live.textContent = 'Đang gửi liên kết đặt lại mật khẩu';
        later(function () { form.submit(); }, rm ? 20 : 380);
      });
      if (re) {
        re.addEventListener('click', function () {
          if (re.disabled) return;
          fly(re);
          if (inp.value && form.action) { sending = true; later(function () { form.submit(); }, rm ? 20 : 350); }
          else cool();
        });
      }
      var chg = root.querySelector('.u405-chg');
      if (chg && b) {
        chg.addEventListener('click', function () {
          gen += 1; clearInterval(tick); sending = false;
          root.classList.remove('is-sent'); form.inert = false; b.inert = true;
          later(function () { inp.focus({ preventScroll: true }); inp.select(); }, rm ? 0 : 280);
        });
      }
      if (root.dataset.initialSent === 'true' && b) {
        if (em) em.textContent = root.dataset.sentEmail || 'hộp thư của bạn';
        root.classList.add('is-sent');
        form.inert = true; b.inert = false;
        cool();
      } else if (b) {
        b.inert = true;
      }
      up();
    });
  }

  /* #433 Checkbox, radio and switch (stretchy press state for switches) */
  function initFormControls(scope) {
    scope.querySelectorAll('.u433-sw-row').forEach(function (sw) {
      if (sw.dataset.uxBound) return;
      sw.dataset.uxBound = '1';
      var inp = sw.querySelector('input');
      sw.addEventListener('pointerdown', function (e) { if (e.button === 0) sw.classList.add('is-press'); });
      ['pointerup', 'pointerleave', 'pointercancel'].forEach(function (t) {
        sw.addEventListener(t, function () { sw.classList.remove('is-press'); });
      });
      if (inp) {
        inp.addEventListener('keydown', function (e) { if (e.key === ' ') sw.classList.add('is-press'); });
        inp.addEventListener('keyup', function () { sw.classList.remove('is-press'); });
      }
    });
  }

  /* #008 Copy button that turns into a check */
  function initCopyButtons(scope) {
    function writeClip(text) {
      try {
        if (navigator.clipboard && window.isSecureContext) {
          return navigator.clipboard.writeText(text).catch(function () {});
        }
      } catch (_) {}
      try {
        var ta = document.createElement('textarea');
        ta.value = text; ta.style.position = 'fixed'; ta.style.opacity = '0';
        document.body.appendChild(ta); ta.select(); document.execCommand('copy'); ta.remove();
      } catch (_) {}
      return Promise.resolve();
    }
    scope.querySelectorAll('.u008').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var btn = root.querySelector('.u008-btn');
      var tip = root.querySelector('.u008-tip');
      if (!btn) return;
      var t = 0;
      if (tip) tip.textContent = '';
      btn.addEventListener('click', function () {
        var val = root.dataset.copyValue || (root.querySelector('.u008-cmd') ? root.querySelector('.u008-cmd').textContent.trim() : '');
        if (!val) return;
        writeClip(val);
        if (root.dataset.fillTarget) {
          var field = document.querySelector(root.dataset.fillTarget);
          if (field) { field.value = val; field.focus({ preventScroll: true }); }
        }
        clearTimeout(t);
        root.classList.remove('is-copied');
        void root.offsetWidth;
        root.classList.add('is-copied');
        if (tip) tip.textContent = root.dataset.copiedLabel || 'Đã sao chép';
        t = setTimeout(function () {
          if (root.isConnected) { root.classList.remove('is-copied'); if (tip) tip.textContent = ''; }
        }, 1800);
      });
    });
  }

  /* #022 Heart burst like (wired to /wishlist/toggle with CSRF) */
  function initHeartBurst(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u022').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var btn = root.querySelector('.u022-btn');
      var roll = root.querySelector('.u022-roll');
      var outline = root.querySelector('.u022-o');
      var grad = root.querySelector('linearGradient');
      var fillPath = root.querySelector('.u022-f');
      if (!btn) return;
      if (grad && fillPath) {
        var gid = 'u022-g-' + Math.random().toString(36).slice(2, 7);
        grad.id = gid;
        fillPath.style.fill = 'url(#' + gid + ')';
      }
      var n = parseInt(root.dataset.count || '0', 10) || 0;
      var on = root.classList.contains('is-on');
      if (on && outline) outline.style.stroke = 'transparent';
      var ci = 0, t = 0;
      function rollTo(v, up) {
        if (!roll || roll.children.length < 2) return;
        var cur = roll.children[ci], nxt = roll.children[1 - ci];
        nxt.style.transition = 'none';
        nxt.textContent = String(v);
        nxt.style.transform = 'translateY(' + (up ? 100 : -100) + '%)'; nxt.style.opacity = '0';
        void nxt.offsetWidth;
        nxt.style.transition = '';
        nxt.style.transform = 'none'; nxt.style.opacity = '1';
        cur.style.transform = 'translateY(' + (up ? -100 : 100) + '%)'; cur.style.opacity = '0';
        ci = 1 - ci;
      }
      btn.addEventListener('click', function () {
        on = !on;
        n = Math.max(0, n + (on ? 1 : -1));
        root.classList.toggle('is-on', on);
        btn.setAttribute('aria-pressed', String(on));
        if (outline) outline.style.stroke = on ? 'transparent' : '';
        rollTo(n, on);
        root.classList.remove('is-pop');
        clearTimeout(t);
        if (on && !rm) {
          void root.offsetWidth;
          root.classList.add('is-pop');
          t = setTimeout(function () { root.classList.remove('is-pop'); }, 900);
        }
        var url = root.dataset.toggleUrl, pid = root.dataset.productId;
        if (url && pid) {
          var body = new URLSearchParams();
          body.append('productId', pid);
          var headers = { 'Content-Type': 'application/x-www-form-urlencoded' };
          var csrfMeta = document.querySelector('meta[name="_csrf"]');
          var csrfHeader = document.querySelector('meta[name="_csrf_header"]');
          if (csrfMeta && csrfHeader) headers[csrfHeader.content] = csrfMeta.content;
          fetch(url, { method: 'POST', headers: headers, body: body.toString(), credentials: 'same-origin' }).catch(function () {});
        }
      });
    });
  }

  /* #004 Progress download button (real CSV export trigger + progress morph) */
  function initDownloadButtons(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u004').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var btn = root.querySelector('.u004-btn');
      var pct = root.querySelector('.u004-pct');
      var eta = root.querySelector('.u004-eta');
      var live = root.querySelector('.u004-live');
      if (!btn || !pct || !eta) return;
      var raf = 0, timers = [], t0 = 0, DUR = rm ? 300 : 1200;
      function later(fn, ms) { timers.push(setTimeout(function () { if (root.isConnected) fn(); }, ms)); }
      function clear() { timers.forEach(clearTimeout); timers = []; cancelAnimationFrame(raf); raf = 0; }
      function set(v) {
        btn.style.setProperty('--p', v.toFixed(4));
        pct.textContent = Math.round(v * 100) + '%';
      }
      function step(now) {
        if (!root.isConnected) return;
        var x = Math.min(1, (now - t0) / DUR);
        set(Math.min(1, x + Math.sin(x * Math.PI * 2) * 0.04 * (1 - x)));
        eta.textContent = x < 0.85 ? 'Đang tạo CSV' : 'Hoàn tất';
        if (x < 1) raf = requestAnimationFrame(step);
        else finish();
      }
      function finish() {
        root.dataset.state = 'fold';
        if (live) live.textContent = 'Đã tải xuống báo cáo CSV';
        later(function () { root.dataset.state = 'done'; }, rm ? 80 : 480);
        later(reset, rm ? 1400 : 2800);
      }
      function reset() { clear(); root.dataset.state = 'idle'; set(0); if (live) live.textContent = ''; }
      btn.addEventListener('click', function () {
        var s = root.dataset.state || 'idle';
        if (s !== 'idle') return;
        clear(); set(0);
        root.dataset.state = 'run';
        if (live) live.textContent = 'Đang xuất báo cáo CSV';
        var url = root.dataset.downloadUrl;
        if (url) {
          var a = document.createElement('a');
          a.href = url; a.setAttribute('download', '');
          document.body.appendChild(a); a.click(); a.remove();
        }
        later(function () { t0 = performance.now(); raf = requestAnimationFrame(step); }, rm ? 0 : 160);
      });
    });
  }

  /* #438 Loading to done button (submit morph on owning form) */
  function initLoadingButtons(scope) {
    scope.querySelectorAll('.u438').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var b = root.querySelector('.u438-b'), live = root.querySelector('.u438-live');
      if (!b) return;
      var form = root.closest('form');
      b.addEventListener('pointerdown', function (e) {
        if (e.button === 0 && !b.disabled && b.dataset.s === 'idle') b.classList.add('is-down');
      });
      ['pointerup', 'pointerleave', 'pointercancel'].forEach(function (t) {
        b.addEventListener(t, function () { b.classList.remove('is-down'); });
      });
      if (form && b.type === 'submit') {
        form.addEventListener('submit', function (e) {
          if (e.defaultPrevented || b.dataset.s !== 'idle') return;
          var curW = Math.ceil(b.getBoundingClientRect().width);
          if (curW > 48) b.style.setProperty('--w', curW + 'px');
          void b.offsetWidth;
          b.classList.remove('is-down', 'is-grow');
          b.dataset.s = 'busy';
          b.setAttribute('aria-busy', 'true');
          b.style.setProperty('--w', '44px');
          if (live) live.textContent = root.dataset.busyText || 'Đang xử lý';
        });
      }
    });
  }

  /* #450 Back to top + support buttons (real scroll ring + quick support drawer) */
  function initFloatingSupport(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u450').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var top = root.querySelector('.u450-top'), ob = root.querySelector('.u450-open'), p = root.querySelector('.u450-p');
      var x = root.querySelector('.u450-x'), form = root.querySelector('.u450-f'), inp = root.querySelector('.u450-in'), msgs = root.querySelector('.u450-msgs');
      if (!top || !ob || !p) return;
      var uid = 'u450' + Math.random().toString(36).slice(2, 7);
      p.id = uid; ob.setAttribute('aria-controls', uid); p.inert = true;

      function syncScroll() {
        var doc = document.documentElement;
        var max = Math.max(1, doc.scrollHeight - window.innerHeight);
        var ratio = Math.max(0, Math.min(1, window.scrollY / max));
        top.style.setProperty('--p', ratio.toFixed(3));
        top.classList.toggle('is-hide', window.scrollY < 140);
      }
      syncScroll();
      window.addEventListener('scroll', syncScroll, { passive: true });
      window.addEventListener('resize', syncScroll, { passive: true });

      top.addEventListener('click', function () {
        top.classList.remove('is-fly'); void top.offsetWidth; top.classList.add('is-fly');
        window.scrollTo({ top: 0, behavior: rm ? 'auto' : 'smooth' });
        setTimeout(function () { top.classList.remove('is-fly'); }, 750);
      });
      function open() {
        root.classList.add('is-open'); ob.setAttribute('aria-expanded', 'true'); p.inert = false;
        setTimeout(function () { if (root.classList.contains('is-open') && inp) inp.focus({ preventScroll: true }); }, rm ? 0 : 60);
      }
      function close() {
        if (!root.classList.contains('is-open')) return;
        root.classList.remove('is-open'); ob.setAttribute('aria-expanded', 'false'); p.inert = true;
        ob.focus({ preventScroll: true });
      }
      ob.addEventListener('click', function () {
        if (root.classList.contains('is-open')) close();
        else open();
      });
      if (new URLSearchParams(window.location.search).get('support') === 'open') {
        open();
      }
      if (x) x.addEventListener('click', close);
      document.addEventListener('keydown', function (e) {
        if (!root.classList.contains('is-open')) return;
        if (e.key === 'Escape') {
          e.preventDefault();
          e.stopPropagation();
          close();
          return;
        }
        if (e.key === 'Tab') {
          var focusables = Array.prototype.slice.call(p.querySelectorAll('button:not([disabled]), a[href], input:not([disabled])'));
          if (!focusables.length) return;
          var first = focusables[0], last = focusables[focusables.length - 1];
          if (e.shiftKey && document.activeElement === first) {
            e.preventDefault();
            last.focus({ preventScroll: true });
          } else if (!e.shiftKey && document.activeElement === last) {
            e.preventDefault();
            first.focus({ preventScroll: true });
          }
        }
      });
      root.querySelectorAll('.u450-chip').forEach(function (chip) {
        chip.addEventListener('click', function () {
          if (!inp || !form) return;
          inp.value = chip.dataset.prompt || chip.textContent.trim();
          if (form.requestSubmit) form.requestSubmit();
          else form.dispatchEvent(new Event('submit', { cancelable: true }));
        });
      });
      if (form && inp && msgs && root.dataset.authenticated !== 'true') {
        var guestBranchBar = root.querySelector('.u450-branch-bar');
        var guestBranchSel = root.querySelector('.u450-branch-select');
        var guestModeBtns = root.querySelectorAll('.u450-mode[data-chat-mode]');
        if (guestBranchSel) {
          guestBranchSel.addEventListener('change', function () {
            var opt = guestBranchSel.options[guestBranchSel.selectedIndex];
            if (opt) {
              root.dataset.storeId = opt.value;
              root.dataset.storeCode = opt.dataset.code || 'HN-01';
            }
          });
        }
        guestModeBtns.forEach(function (mBtn) {
          mBtn.addEventListener('click', function () {
            var mode = mBtn.dataset.chatMode === 'staff' ? 'staff' : 'ai';
            guestModeBtns.forEach(function (b) {
              var on = b.dataset.chatMode === mode;
              b.classList.toggle('is-active', on);
              b.setAttribute('aria-selected', String(on));
            });
            if (guestBranchBar) guestBranchBar.hidden = mode !== 'staff';
            if (mode === 'staff') {
              var ctx = root.dataset.ctx || '';
              var storeCode = root.dataset.storeCode || 'HN-01';
              var notice = document.createElement('p');
              notice.className = 'u450-bb';
              var badge = document.createElement('span');
              badge.className = 'u450-role';
              badge.textContent = 'Nhân viên chi nhánh ' + storeCode;
              notice.appendChild(badge);
              notice.appendChild(document.createTextNode('Vui lòng đăng nhập để trò chuyện trực tiếp với nhân viên chi nhánh. '));
              var link = document.createElement('a');
              link.href = ctx + '/auth/login';
              link.textContent = 'Đăng nhập ngay →';
              link.style.cssText = 'color:var(--ux-accent);font-weight:600;text-decoration:underline';
              notice.appendChild(link);
              msgs.appendChild(notice);
              msgs.scrollTop = msgs.scrollHeight;
            }
          });
        });
        form.addEventListener('submit', function (e) {
          e.preventDefault();
          var v = inp.value.trim(); if (!v) return;
          var m = document.createElement('p'); m.className = 'u450-bb is-me'; m.textContent = v; msgs.appendChild(m);
          inp.value = '';
          var typing = document.createElement('p');
          typing.className = 'u450-bb is-ai u450-typing';
          typing.textContent = 'Trợ lý AI đang trả lời…';
          msgs.appendChild(typing);
          msgs.scrollTop = msgs.scrollHeight;

          var ctx = root.dataset.ctx || '';
          var storeId = root.dataset.storeId ? Number(root.dataset.storeId) : null;
          var headers = { 'Content-Type': 'application/json' };
          var csrfMeta = document.querySelector('meta[name="_csrf"]');
          var csrfHeader = document.querySelector('meta[name="_csrf_header"]');
          if (csrfMeta && csrfHeader) headers[csrfHeader.content] = csrfMeta.content;

          fetch(ctx + '/api/chat/ai', {
            method: 'POST',
            headers: headers,
            credentials: 'same-origin',
            body: JSON.stringify({
              storeId: storeId,
              productRef: root.dataset.productRef || document.title.replace(' - TechCommerce', ''),
              message: v
            })
          })
            .then(function (res) {
              return res.json().catch(function () { return null; }).then(function (data) {
                return { ok: res.ok, data: data };
              });
            })
            .then(function (result) {
              if (typing.isConnected) typing.remove();
              var r = document.createElement('p');
              r.className = 'u450-bb is-ai';
              var badge = document.createElement('span');
              badge.className = 'u450-role';
              badge.textContent = 'Trợ lý AI';
              r.appendChild(badge);
              var text = result.ok
                ? ((result.data && result.data.reply) || 'Xin lỗi, trợ lý đang bận. Bạn vui lòng thử lại hoặc gọi hotline 1900 6868.')
                : ((result.data && result.data.error) || 'Không thể xử lý câu hỏi lúc này. Vui lòng thử lại sau giây lát.');
              r.appendChild(document.createTextNode(text));
              msgs.appendChild(r);
              msgs.scrollTop = msgs.scrollHeight;
            })
            .catch(function () {
              if (typing.isConnected) typing.remove();
              var r = document.createElement('p');
              r.className = 'u450-bb is-ai';
              r.textContent = 'Không thể kết nối máy chủ hỗ trợ lúc này. Vui lòng thử lại sau giây lát.';
              msgs.appendChild(r);
              msgs.scrollTop = msgs.scrollHeight;
            });
        });
      }
    });
  }

  /* #436 Delete confirmation modal (replaces window.confirm on data-ux-confirm-title forms) */
  function initDeleteConfirm() {
    var backdrop = document.getElementById('ux-confirm-backdrop');
    if (!backdrop || backdrop.dataset.uxBound) return;
    backdrop.dataset.uxBound = '1';
    var root = backdrop.querySelector('.u436');
    var d = root.querySelector('.u436-d'), ic = root.querySelector('.u436-ic');
    var h3 = d.querySelector('.u436-title') || d.querySelector('h3');
    var desc = d.querySelector('.u436-desc') || d.querySelector('p:not(.u436-title)');
    var no = root.querySelector('.u436-no'), ok = root.querySelector('.u436-ok'), live = root.querySelector('.u436-live');
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var uid = 'u436' + Math.random().toString(36).slice(2, 7);
    h3.id = uid + 't'; desc.id = uid + 'p';
    d.setAttribute('aria-labelledby', uid + 't'); d.setAttribute('aria-describedby', uid + 'p');
    ic.innerHTML = '<svg viewBox="0 0 32 32"><defs><clipPath id="' + uid + 'c"><rect x="-10" y="-30" width="52" height="40.5"/></clipPath></defs>' +
      '<g clip-path="url(#' + uid + 'c)"><g class="doc"><path d="M12.5 -1.5h5l3 3v8h-8z"/><path d="M14.5 3.5h3.5M14.5 6h3.5" stroke-width="1.2"/></g></g>' +
      '<g class="lid"><path d="M5.5 9.5h21"/><path d="M12.5 9V7a1.5 1.5 0 0 1 1.5-1.5h4A1.5 1.5 0 0 1 19.5 7v2"/></g>' +
      '<g class="bd"><path d="M8 10.5l1.3 14.6a2.4 2.4 0 0 0 2.4 2.2h8.6a2.4 2.4 0 0 0 2.4-2.2L24 10.5"/><path d="M13.5 15v7.5M18.5 15v7.5"/></g></svg>';
    var busy = false, pendingForm = null, returnFocus = null;
    function lock(v) { [ok, no].forEach(function (b) { if (v) b.setAttribute('aria-disabled', 'true'); else b.removeAttribute('aria-disabled'); }); }
    function openModal(form, trigger) {
      pendingForm = form; returnFocus = trigger || document.activeElement; busy = false; lock(false);
      h3.textContent = form.dataset.uxConfirmTitle || 'Xác nhận thao tác?';
      desc.textContent = form.dataset.uxConfirmBody || 'Hành động này sẽ cập nhật trực tiếp dữ liệu của bạn.';
      ok.textContent = form.dataset.uxConfirmOk || 'Xác nhận';
      root.classList.remove('is-gone', 'is-del');
      root.classList.add('is-pre');
      backdrop.hidden = false;
      void d.offsetWidth;
      root.classList.remove('is-pre');
      no.focus({ preventScroll: true });
    }
    function closeModal() {
      root.classList.add('is-gone');
      setTimeout(function () {
        backdrop.hidden = true;
        root.classList.remove('is-gone', 'is-del');
        busy = false; lock(false); pendingForm = null;
        if (returnFocus && returnFocus.focus) returnFocus.focus({ preventScroll: true });
      }, rm ? 30 : 280);
    }
    no.addEventListener('click', function () { if (!busy) closeModal(); });
    backdrop.addEventListener('click', function (e) { if (e.target === backdrop && !busy) closeModal(); });
    ok.addEventListener('click', function () {
      if (busy || !pendingForm) return;
      busy = true; lock(true);
      root.classList.add('is-del');
        var formToSubmit = pendingForm;
        var submitterToUse = returnFocus && formToSubmit.contains(returnFocus) ? returnFocus : null;
        setTimeout(function () {
          if (live) live.textContent = 'Đã xác nhận';
          backdrop.hidden = true;
          root.classList.remove('is-del', 'is-gone');
          busy = false; lock(false); pendingForm = null;
          formToSubmit.dataset.uxConfirmed = '1';
          if (formToSubmit.requestSubmit) formToSubmit.requestSubmit(submitterToUse || undefined);
          else formToSubmit.submit();
        }, rm ? 80 : 950);
    });
    backdrop.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && !busy) { e.preventDefault(); closeModal(); return; }
      if (e.key === 'Tab') {
        var a = document.activeElement;
        if (e.shiftKey && a === no) { e.preventDefault(); ok.focus({ preventScroll: true }); }
        else if (!e.shiftKey && a === ok) { e.preventDefault(); no.focus({ preventScroll: true }); }
      }
    });
    document.addEventListener('submit', function (e) {
      var form = e.target;
      if (!form || !form.dataset || !form.dataset.uxConfirmTitle) return;
      if (form.dataset.uxConfirmed === '1') { delete form.dataset.uxConfirmed; return; }
      e.preventDefault();
      e.stopImmediatePropagation();
      openModal(form, e.submitter);
    }, true);
  }

  /* #018 Rolling quantity stepper (odometer reel synced to POST /cart/update) */
  function initQtySteppers(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u018').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var step = root.querySelector('.u018-step');
      var mi = root.querySelector('.mi'), pl = root.querySelector('.pl');
      var cols = root.querySelectorAll('.u018-col'), sr = root.querySelector('.u018-sr');
      var totalEl = root.dataset.totalTarget ? document.querySelector(root.dataset.totalTarget) : null;
      if (!step || !mi || !pl || cols.length < 2) return;
      var unitPrice = parseInt(root.dataset.unitPrice || '0', 10) || 0;
      var MIN = 1, MAX = Math.max(1, Math.min(99, parseInt(root.dataset.max || '12', 10) || 12));
      var q = Math.max(MIN, Math.min(MAX, parseInt(root.dataset.qty || '1', 10) || 1));
      var shown = q * unitPrice, raf = 0, syncTimer = 0;

      Array.prototype.forEach.call(cols, function (c) {
        c.innerHTML = '';
        for (var d = 0; d < 10; d++) { var s = document.createElement('span'); s.textContent = String(d); c.appendChild(s); }
        c.style.width = '11px';
      });
      function fmtVnd(v) { return Math.round(v).toLocaleString('vi-VN') + '₫'; }
      function countTo(target) {
        if (!totalEl || !unitPrice) return;
        cancelAnimationFrame(raf);
        var from = shown, t0 = performance.now(), D = rm ? 1 : 450;
        (function f(now) {
          var x = Math.min(1, (now - t0) / D);
          shown = Math.round(from + (target - from) * (1 - Math.pow(1 - x, 3)));
          totalEl.textContent = fmtVnd(shown);
          if (x < 1 && root.isConnected) raf = requestAnimationFrame(f);
        })(t0);
      }
      function render(animateTotal) {
        var tens = Math.floor(q / 10), ones = q % 10;
        cols[0].style.transform = 'translateY(' + (-tens * 24) + 'px)';
        cols[0].classList.toggle('is-hide', tens === 0);
        cols[1].style.transform = 'translateY(' + (-ones * 24) + 'px)';
        mi.setAttribute('aria-disabled', String(q <= MIN));
        pl.setAttribute('aria-disabled', String(q >= MAX));
        if (sr) sr.textContent = q + ' sản phẩm';
        if (animateTotal) countTo(q * unitPrice);
      }
      function syncServer() {
        var url = root.dataset.updateUrl, pid = root.dataset.productId;
        if (!url || !pid) return;
        clearTimeout(syncTimer);
        syncTimer = setTimeout(function () {
          var body = new URLSearchParams();
          body.append('productId', pid);
          if (root.dataset.variantId) body.append('variantId', root.dataset.variantId);
          body.append('quantity', String(q));
          var headers = { 'Content-Type': 'application/x-www-form-urlencoded' };
          var csrfMeta = document.querySelector('meta[name="_csrf"]');
          var csrfHeader = document.querySelector('meta[name="_csrf_header"]');
          if (csrfMeta && csrfHeader) headers[csrfHeader.content] = csrfMeta.content;
          fetch(url, { method: 'POST', headers: headers, body: body.toString(), credentials: 'same-origin' })
            .then(function (r) { if (r.ok) window.location.reload(); })
            .catch(function () {});
        }, 420);
      }
      function bump(d) {
        var n = q + d;
        if (n < MIN || n > MAX) {
          step.classList.remove('is-shake'); void step.offsetWidth; step.classList.add('is-shake');
          return;
        }
        q = n;
        render(true);
        syncServer();
      }
      mi.addEventListener('click', function () { bump(-1); });
      pl.addEventListener('click', function () { bump(1); });
      step.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowUp' || e.key === 'ArrowRight') { e.preventDefault(); bump(1); }
        if (e.key === 'ArrowDown' || e.key === 'ArrowLeft') { e.preventDefault(); bump(-1); }
      });
      render(false);
    });
  }

  /* #443 Payment & Fulfillment radio cards (sliding selection ring) */
  function initRadioCards(scope) {
    scope.querySelectorAll('.u443').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var ring = root.querySelector('.u443-ring');
      var cards = root.querySelectorAll('.u443-c');
      var radios = root.querySelectorAll('.u443-c input[type="radio"]');
      if (!ring || !cards.length) return;
      function sync() {
        radios.forEach(function (r, i) {
          cards[i].classList.toggle('is-sel', r.checked);
          if (r.checked) {
            ring.style.setProperty('--y', cards[i].offsetTop + 'px');
            ring.style.setProperty('--h', cards[i].offsetHeight + 'px');
          }
        });
      }
      radios.forEach(function (r) { r.addEventListener('change', sync); });
      window.addEventListener('resize', sync, { passive: true });
      sync();
      setTimeout(sync, 120);
    });
  }

  /* #444 Checkout & Order tracking steps */
  function initCheckoutSteps(scope) {
    var CHECK = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4 4 9-9.5"/></svg>';
    scope.querySelectorAll('.u444').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var st = root.querySelector('.u444-st');
      if (!st) return;
      var steps = (root.dataset.steps || 'Giỏ hàng|Thanh toán|Hoàn tất').split('|');
      var links = (root.dataset.links || '').split('|');
      var cur = Math.max(0, Math.min(steps.length, parseInt(root.dataset.current || '0', 10) || 0));
      var readonly = root.dataset.readonly === 'true';
      st.innerHTML = '';
      var lines = [], items = [];
      steps.forEach(function (label, i) {
        if (i) {
          var ln = document.createElement('li');
          ln.className = 'u444-ln' + (i <= cur ? ' is-on' : '');
          ln.setAttribute('aria-hidden', 'true');
          ln.innerHTML = '<i></i>';
          st.appendChild(ln);
          lines.push(ln);
        }
        var done = i < cur || cur >= steps.length;
        var isCur = !done && i === cur;
        var li = document.createElement('li');
        li.className = 'u444-s' + (done ? ' is-done' : '') + (isCur ? ' is-cur' : '');
        if (isCur) li.setAttribute('aria-current', 'step');
        var clickable = !readonly && done && links[i];
        li.innerHTML = '<button type="button" class="u444-dot"' + (clickable ? '' : ' disabled') + '><b>' + (i + 1) + '</b>' + CHECK + '</button><span></span>';
        li.querySelector('span').textContent = label;
        var btn = li.querySelector('.u444-dot');
        btn.setAttribute('aria-label', label + (done ? ', đã hoàn tất' : isCur ? ', bước hiện tại' : ''));
        if (clickable) {
          btn.addEventListener('click', function () { window.location.assign(links[i]); });
        }
        st.appendChild(li);
        items.push(li);
      });
      function layoutLines() {
        var n = items.length;
        if (n < 2) return;
        var w = st.clientWidth;
        var slot = w / n;
        var gap = root.classList.contains('is-compact') ? 16 : 21;
        lines.forEach(function (ln, idx) {
          ln.style.left = (slot * idx + slot / 2 + gap) + 'px';
          ln.style.width = Math.max(0, slot - gap * 2) + 'px';
        });
      }
      layoutLines();
      window.addEventListener('resize', layoutLines, { passive: true });
    });
  }

  /* #089 404 that fixes the typo (real route redirect + compass physics) */
  function initError404(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var ARROW = '<path d="M3 8h10M9 4l4 4-4 4"/>', CHECK = '<path d="M3.2 8.4l3 3L12.8 4.8"/>';
    scope.querySelectorAll('.u089').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var num = root.querySelector('.u089-num'), cols = root.querySelectorAll('.u089-col'), cp = root.querySelector('.u089-cp'), nd = root.querySelector('.u089-nd');
      var path = root.querySelector('.u089-url b'), title = root.querySelector('.u089-t'), sub = root.querySelector('.u089-s'), sug = root.querySelector('.u089-sug');
      if (!num || !cp || !nd || !path || !sug) return;
      var ctx = root.dataset.contextPath || '';
      var badPath = window.location.pathname || '/khong-tim-thay';
      path.textContent = badPath;
      var P = [
        ['/products', 'Danh mục sản phẩm', 0.94],
        ['/stores', 'Hệ thống chi nhánh', 0.72],
        ['/', 'Trang chủ TechCommerce', 0.58]
      ];
      var rows = P.map(function (p, i) {
        var li = document.createElement('li');
        li.innerHTML = '<button class="u089-row" type="button"><code></code><small></small><span class="u089-m" aria-hidden="true"><i style="--m:' + p[2] + '"></i></span><svg viewBox="0 0 16 16" aria-hidden="true">' + ARROW + '</svg></button>';
        var b = li.firstChild;
        b.querySelector('code').textContent = p[0]; b.querySelector('small').textContent = p[1];
        b.addEventListener('click', function () { go(i); });
        b.addEventListener('focus', function () { aimAt(b); });
        sug.appendChild(li);
        return b;
      });
      var a = 0, v = 0, tgt = 0, raf = 0, last = 0, busy = false;
      function step(now) {
        raf = 0;
        if (!root.isConnected) return;
        var dt = Math.min(0.032, (now - last) / 1000); last = now;
        if (rm) { a = tgt; v = 0; } else { v += (220 * (tgt - a) - 17 * v) * dt; a += v * dt; }
        nd.style.transform = 'rotate(' + a.toFixed(2) + 'deg)';
        if (Math.abs(v) > 0.05 || Math.abs(tgt - a) > 0.05) raf = requestAnimationFrame(step);
      }
      function kick() { if (!raf) { last = performance.now(); raf = requestAnimationFrame(step); } }
      function aim(deg) { tgt = a + ((((deg - a) % 360) + 540) % 360) - 180; kick(); }
      function toward(x, y) {
        var r = cp.getBoundingClientRect(), dx = x - (r.left + r.width / 2), dy = y - (r.top + r.height / 2);
        aim(Math.atan2(dx, -dy) * 180 / Math.PI);
        num.style.setProperty('--r', Math.max(-1, Math.min(1, dx / (root.getBoundingClientRect().width / 2))).toFixed(3));
      }
      function aimAt(el) { if (busy || root.classList.contains('found')) return; root.classList.add('trk'); var r = el.getBoundingClientRect(); toward(r.left + r.width / 2, r.top + r.height / 2); }
      root.addEventListener('pointermove', function (e) { if (busy || root.classList.contains('found')) return; root.classList.add('trk'); toward(e.clientX, e.clientY); });
      root.addEventListener('pointerleave', function () { if (root.contains(document.activeElement)) return; root.classList.remove('trk'); num.style.setProperty('--r', 0); aim(0); });
      function go(i) {
        if (busy) return;
        busy = true;
        rows.forEach(function (b, k) { b.disabled = k !== i; });
        rows[i].classList.add('on');
        root.classList.add('fixing');
        var from = path.textContent, to = P[i][0], k = from.length;
        (function del() {
          if (k > 1 && !rm) { path.textContent = from.slice(0, --k); return setTimeout(del, 24); }
          var j = rm ? to.length : 1;
          (function type() {
            path.textContent = to.slice(0, j);
            if (j < to.length) { j++; return setTimeout(type, 36); }
            root.classList.remove('fixing', 'trk');
            root.classList.add('found');
            num.style.setProperty('--r', 0);
            cols[0].style.setProperty('--v', 2); cols[1].style.setProperty('--v', 0);
            tgt = a - (((a % 360) + 360) % 360) + 720; kick();
            rows[i].querySelector('svg').innerHTML = CHECK;
            if (title) title.textContent = 'Đang chuyển trang…';
            if (sub) sub.textContent = 'Mở ' + P[i][1];
            setTimeout(function () { window.location.assign(ctx + to); }, rm ? 40 : 520);
          })();
        })();
      }
    });
  }

  /* #090 Error widget that plugs back in (500 page interactive retry + details toggle) */
  function initError500(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u090').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var more = root.querySelector('.u090-more'), go = root.querySelector('.u090-go[data-retry]');
      var pill = root.querySelector('.u090-pill');
      if (more) {
        more.addEventListener('click', function () {
          more.setAttribute('aria-expanded', String(more.getAttribute('aria-expanded') !== 'true'));
        });
      }
      if (go) {
        go.addEventListener('click', function () {
          root.setAttribute('data-s', 'try');
          if (pill) { pill.textContent = 'Đang kết nối lại'; pill.style.setProperty('--c', 'var(--ux-warn)'); }
          setTimeout(function () { window.location.reload(); }, rm ? 50 : 650);
        });
      }
    });
  }

  /* #440 First-run empty state (drop + bounce + sparkle before navigating/focusing) */
  function initEmptyState(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u440').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var go = root.querySelector('.u440-go');
      if (!go) return;
      go.addEventListener('click', function (e) {
        var href = go.getAttribute('href') || go.dataset.href;
        var focusTarget = go.dataset.focusTarget;
        if (href && !rm) {
          e.preventDefault();
          root.classList.add('is-done');
          setTimeout(function () { window.location.assign(href); }, 520);
        } else if (focusTarget) {
          e.preventDefault();
          root.classList.add('is-done');
          var el = document.querySelector(focusTarget);
          if (el) { el.scrollIntoView({ behavior: rm ? 'auto' : 'smooth', block: 'center' }); el.focus({ preventScroll: true }); }
        }
      });
    });
  }

  /* #095 Bar chart that changes shape (admin revenue analytics in VND) */
  function initBarChart(scope) {
    var rm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    scope.querySelectorAll('.u095').forEach(function (root) {
      if (root.dataset.uxBound) return;
      root.dataset.uxBound = '1';
      var lab = root.querySelector('.u095-lab'), big = root.querySelector('.u095-v b'), dl = root.querySelector('.u095-dl');
      var segs = root.querySelectorAll('.u095-seg button');
      var grid = root.querySelector('.u095-grid'), bars = root.querySelector('.u095-bars'), avg = root.querySelector('.u095-avg');
      var tip = root.querySelector('.u095-tip'), ch = root.querySelector('.u095-ch');
      if (!bars || !grid || !avg || !tip || !big) return;
      function nums(s) { return (s || '').split(',').map(function (x) { return (Number(x) || 0) / 1000000; }); }
      var prev = nums(root.dataset.prev), week = nums(root.dataset.week), month = nums(root.dataset.month), year = nums(root.dataset.year);
      var D = [
        { t: 'Tuần này', p: 'so với cả tuần trước', b: prev[0], v: week, l: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'], f: ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ nhật'] },
        { t: root.dataset.monthLabel, p: 'so với cả tháng trước', b: prev[1], v: month, l: month.map(function (_, i) { return 'T' + (i + 1); }), f: month.map(function (_, i) { return 'Tuần ' + (i + 1); }) },
        { t: root.dataset.yearLabel, p: 'so với cả năm trước', b: prev[2], v: year, l: year.map(function (_, i) { return String(i + 1); }), f: year.map(function (_, i) { return 'Tháng ' + (i + 1); }) }
      ];
      bars.innerHTML = ''; grid.innerHTML = '';
      var B = [];
      for (var i = 0; i < 12; i++) {
        var b = document.createElement('button');
        b.type = 'button'; b.className = 'u095-b off'; b.tabIndex = -1;
        b.innerHTML = '<i></i><em></em>';
        bars.appendChild(b); B.push(b);
      }
      var G = [0, 1, 2, 3].map(function (k) { var g = document.createElement('div'); g.className = 'u095-gl'; g.style.bottom = (k / 3 * 100).toFixed(3) + '%'; g.innerHTML = '<span></span>'; grid.appendChild(g); return g; });
      var set = 0, act = -1, pin = -1, shown = 0, tw = 0;
      function fmt(v) { return v >= 1000 ? (v / 1000).toFixed(2).replace('.', ',') + ' Tỷ' : String(+v.toFixed(v < 10 ? 2 : 1)).replace('.', ',') + ' Tr₫'; }
      function axis(v) { return !v ? '0' : v >= 1000 ? (v / 1000).toFixed(1) + 'T' : +v.toFixed(1) + 'Tr'; }
      function nice(m) { var p = Math.pow(10, Math.floor(Math.log10(Math.max(1, m / 3)))), s = [1, 2, 2.5, 5, 10].map(function (k) { return k * p; }).filter(function (k) { return k * 3 >= m; })[0] || p * 10; return s * 3; }
      function roll(to) {
        cancelAnimationFrame(tw);
        var from = shown, t0 = performance.now(), dur = rm ? 1 : 420;
        (function f(n) {
          if (!root.isConnected) return;
          var k = Math.min(1, (n - t0) / dur), e = 1 - Math.pow(1 - k, 3);
          shown = from + (to - from) * e; big.textContent = fmt(shown);
          if (k < 1) tw = requestAnimationFrame(f);
        })(t0);
      }
      function pct(a, b) { if (!a || !b) return ''; var r = (a - b) / b; return (r >= 0 ? '+' : '−') + Math.abs(Math.round(r * 100)) + '%'; }
      function header() {
        var d = D[set], idx = act >= 0 ? act : pin;
        if (idx >= 0) {
          lab.textContent = d.f[idx];
          roll(d.v[idx]);
          var step = idx ? pct(d.v[idx], d.v[idx - 1]) : '';
          dl.textContent = step && step + ' so với kỳ trước';
          dl.classList.toggle('dn', idx > 0 && d.v[idx] < d.v[idx - 1]);
        } else {
          var sum = d.v.reduce(function (a, b) { return a + b; }, 0);
          lab.textContent = d.t; roll(sum);
          var change = pct(sum, d.b);
          dl.textContent = change && change + ' ' + d.p;
          dl.classList.toggle('dn', sum < d.b);
        }
      }
      function draw(k, first) {
        set = k; act = -1; pin = -1;
        var d = D[k], n = d.v.length, max = nice(Math.max.apply(null, d.v)), mean = d.v.reduce(function (a, b) { return a + b; }, 0) / n;
        segs.forEach(function (s, j) { s.setAttribute('aria-pressed', String(j === k)); });
        root.querySelector('.u095-seg').style.setProperty('--k', k);
        B.forEach(function (b, j) {
          var on = j < n;
          b.hidden = !on;
          b.setAttribute('aria-hidden', String(!on));
          b.classList.toggle('off', !on); b.classList.remove('on', 'pin');
          b.classList.toggle('last', j === n - 1);
          b.style.setProperty('--d', j);
          b.style.setProperty('--pad', n > 8 ? '2.5px' : '5px');
          if (on) {
            b.querySelector('em').textContent = d.l[j];
            b.setAttribute('aria-label', d.f[j] + ' ' + fmt(d.v[j]));
            b.style.setProperty('--h', first ? 0 : (d.v[j] / max).toFixed(3));
          } else {
            b.setAttribute('aria-label', 'Không áp dụng');
            b.style.setProperty('--h', 0);
          }
          b.tabIndex = on && j === n - 1 ? 0 : -1;
        });
        if (first) requestAnimationFrame(function () { requestAnimationFrame(function () { B.forEach(function (b, j) { if (j < n) b.style.setProperty('--h', (d.v[j] / max).toFixed(3)); }); }); });
        G.forEach(function (g, j) { g.firstChild.textContent = axis(max * j / 3); g.firstChild.style.opacity = Math.abs(j / 3 - mean / max) < 0.08 ? 0 : 1; });
        avg.style.setProperty('--a', (mean / max).toFixed(3));
        avg.firstChild.textContent = 'TB';
        root.classList.remove('has');
        header();
      }
      function show(j) {
        act = j;
        B.forEach(function (b, k) { b.classList.toggle('on', k === j || (j < 0 && k === pin)); });
        var idx = j >= 0 ? j : pin;
        root.classList.toggle('has', idx >= 0);
        if (idx >= 0) {
          var d = D[set], b = B[idx];
          tip.firstChild.textContent = fmt(d.v[idx]);
          var sm = tip.querySelector('small');
          sm.textContent = idx ? pct(d.v[idx], d.v[idx - 1]) : '';
          sm.classList.toggle('dn', idx > 0 && d.v[idx] < d.v[idx - 1]);
          var cw = ch.clientWidth, tw2 = tip.offsetWidth, cx = b.offsetLeft + b.offsetWidth / 2;
          var hh = parseFloat(b.style.getPropertyValue('--h')) * (ch.clientHeight - 26);
          tip.style.setProperty('--tx', Math.max(0, Math.min(cw - tw2, cx - tw2 / 2)).toFixed(1) + 'px');
          tip.style.setProperty('--ty', Math.max(-6, ch.clientHeight - 26 - hh - 34).toFixed(1) + 'px');
        }
        header();
      }
      function idxAt(x) {
        var n = D[set].v.length, best = 0;
        for (var j = 0; j < n; j++) { var r = B[j].getBoundingClientRect(); if (x >= r.left) best = j; }
        return best;
      }
      bars.addEventListener('pointermove', function (e) { show(idxAt(e.clientX)); });
      bars.addEventListener('pointerdown', function (e) { if (e.pointerType !== 'mouse') { bars.setPointerCapture(e.pointerId); show(idxAt(e.clientX)); } });
      bars.addEventListener('pointerleave', function () { show(-1); });
      bars.addEventListener('click', function (e) {
        var b = e.target.closest('.u095-b'); if (!b) return;
        var j = B.indexOf(b);
        pin = pin === j ? -1 : j;
        B.forEach(function (x, k) { x.classList.toggle('pin', k === pin); });
        show(j);
      });
      bars.addEventListener('keydown', function (e) {
        var n = D[set].v.length, j = B.indexOf(document.activeElement);
        var to = e.key === 'ArrowRight' ? j + 1 : e.key === 'ArrowLeft' ? j - 1 : e.key === 'Home' ? 0 : e.key === 'End' ? n - 1 : null;
        if (to === null) return;
        e.preventDefault();
        to = Math.max(0, Math.min(n - 1, to));
        B.forEach(function (b, k) { b.tabIndex = k === to ? 0 : -1; });
        B[to].focus(); show(to);
      });
      bars.addEventListener('focusin', function (e) { var j = B.indexOf(e.target); if (j >= 0) show(j); });
      bars.addEventListener('focusout', function (e) { if (!bars.contains(e.relatedTarget)) show(-1); });
      segs.forEach(function (s, k) { s.addEventListener('click', function () { if (k !== set) draw(k, false); }); });
      draw(0, !rm);
    });
  }

  /* Unified soft-action handler: avoids full page reload and scroll reset on same-page POST/GET actions */
  function initSoftActions() {
    if (document.__tcSoftActionsBound || !document.querySelector('main')) return;
    document.__tcSoftActionsBound = true;

    function isExcludedPath(pathname) {
      return pathname.indexOf('/auth/') === 0 ||
        pathname === '/checkout' ||
        pathname.indexOf('/oauth2/') === 0 ||
        pathname.indexOf('/payments/') === 0 ||
        /\/export\.csv$/i.test(pathname) ||
        /\/orders\/[^/]+\/pay$/i.test(pathname);
    }

    function closeOpenDropdowns() {
      if (!window.bootstrap || !window.bootstrap.Dropdown) return;
      document.querySelectorAll('[data-bs-toggle="dropdown"].show').forEach(function (el) {
        try { window.bootstrap.Dropdown.getOrCreateInstance(el).hide(); } catch (_) {}
      });
    }

    function swapFromHtml(html, finalUrl, pushHistory) {
      var doc = new DOMParser().parseFromString(html, 'text/html');
      var newMain = doc.querySelector('main');
      var curMain = document.querySelector('main');
      if (!newMain || !curMain) {
        window.location.assign(finalUrl);
        return;
      }
      var keepY = window.scrollY;
      curMain.innerHTML = newMain.innerHTML;

      // Sync header cart badge, store selector, user label, and CSRF meta token if changed
      var newBadge = doc.getElementById('cart-badge');
      var curBadge = document.getElementById('cart-badge');
      if (newBadge && curBadge) curBadge.textContent = newBadge.textContent;

      var newStoreBtn = doc.querySelector('[aria-label="Chọn chi nhánh mua sắm"]');
      var curStoreBtn = document.querySelector('[aria-label="Chọn chi nhánh mua sắm"]');
      if (newStoreBtn && curStoreBtn) {
        curStoreBtn.innerHTML = newStoreBtn.innerHTML;
        var newMenu = newStoreBtn.parentElement && newStoreBtn.parentElement.querySelector('.dropdown-menu');
        var curMenu = curStoreBtn.parentElement && curStoreBtn.parentElement.querySelector('.dropdown-menu');
        if (newMenu && curMenu) curMenu.innerHTML = newMenu.innerHTML;
      }

      var newUserBtn = doc.querySelector('header .dropdown button[data-bs-toggle="dropdown"] span.truncate');
      var curUserBtn = document.querySelector('header .dropdown button[data-bs-toggle="dropdown"] span.truncate');
      if (newUserBtn && curUserBtn) curUserBtn.textContent = newUserBtn.textContent;

      var newCsrf = doc.querySelector('meta[name="_csrf"]');
      var curCsrf = document.querySelector('meta[name="_csrf"]');
      if (newCsrf && curCsrf) curCsrf.content = newCsrf.content;

      var newSupport = doc.querySelector('.u450');
      var curSupport = document.querySelector('.u450');
      if (newSupport && curSupport) {
        var nextSid = newSupport.dataset.storeId || '';
        var nextCode = newSupport.dataset.storeCode || 'HN-01';
        if (curSupport.dataset.storeId !== nextSid || curSupport.dataset.storeCode !== nextCode) {
          curSupport.dataset.storeId = nextSid;
          curSupport.dataset.storeCode = nextCode;
          var sel = curSupport.querySelector('.u450-branch-select');
          if (sel && nextSid) sel.value = nextSid;
          document.dispatchEvent(new CustomEvent('tc:store-changed', {
            detail: { storeId: nextSid ? Number(nextSid) : null, storeCode: nextCode }
          }));
        }
      }

      if (doc.title) document.title = doc.title;
      closeOpenDropdowns();
      initAll(curMain);
      document.dispatchEvent(new CustomEvent('tc:main-swapped'));

      if (finalUrl && finalUrl !== window.location.href) {
        try {
          if (pushHistory) window.history.pushState({ tcSoft: true }, '', finalUrl);
          else window.history.replaceState({ tcSoft: true }, '', finalUrl);
        } catch (_) {}
      }
      if (pushHistory) {
        window.scrollTo(0, 0);
      } else if (Math.abs(window.scrollY - keepY) > 2) {
        window.scrollTo(0, keepY);
      }
    }

    async function softGet(url, pushHistory) {
      try {
        var res = await fetch(url, { credentials: 'same-origin' });
        var finalUrl = new URL(res.url, window.location.origin);
        var ct = res.headers.get('content-type') || '';
        if (res.ok && finalUrl.origin === window.location.origin &&
            finalUrl.pathname === window.location.pathname && ct.indexOf('text/html') !== -1) {
          swapFromHtml(await res.text(), finalUrl.href, pushHistory);
        } else {
          window.location.assign(res.url);
        }
      } catch (_) {
        window.location.assign(url);
      }
    }

    // Block oversized photos before upload, so the rest of the form is not lost
    document.addEventListener('change', function (e) {
      var input = e.target;
      if (!input || input.type !== 'file') return;
      var tooBig = Array.prototype.some.call(input.files, function (f) { return f.size > 5 * 1024 * 1024; });
      input.setCustomValidity(tooBig ? 'Ảnh vượt quá 5MB. Vui lòng chọn ảnh nhỏ hơn.' : '');
      if (tooBig) input.reportValidity();
    });

    document.addEventListener('submit', async function (e) {
      var form = e.target;
      if (e.defaultPrevented || !form || form.hasAttribute('data-no-ajax') || form.target === '_blank') return;
      var method = (form.method || 'get').toLowerCase();
      var actionUrl;
      try { actionUrl = new URL(form.getAttribute('action') || window.location.href, window.location.href); }
      catch (_) { return; }
      if (actionUrl.origin !== window.location.origin || isExcludedPath(actionUrl.pathname)) return;

      if (method === 'get') {
        if (actionUrl.pathname !== window.location.pathname) return;
        e.preventDefault();
        var qs = new URLSearchParams(new FormData(form)).toString();
        actionUrl.search = qs;
        await softGet(actionUrl.href, true);
        return;
      }

      if (method !== 'post') return;
      e.preventDefault();
      var submitter = e.submitter;
      var fd = submitter ? new FormData(form, submitter) : new FormData(form);
      if (submitter && submitter.name && !fd.has(submitter.name)) {
        fd.append(submitter.name, submitter.value);
      }
      var btn = submitter || form.querySelector('button[type="submit"]');
      if (btn) btn.disabled = true;
      try {
        var body = form.enctype === 'multipart/form-data' ? fd : new URLSearchParams(fd);
        var res = await fetch(actionUrl.href, { method: 'POST', body: body, credentials: 'same-origin' });
        var finalUrl = new URL(res.url, window.location.origin);
        var ct = res.headers.get('content-type') || '';
        if (res.ok && finalUrl.origin === window.location.origin &&
            finalUrl.pathname === window.location.pathname && ct.indexOf('text/html') !== -1) {
          swapFromHtml(await res.text(), finalUrl.href, false);
        } else if (res.redirected) {
          window.location.assign(res.url);
        } else if (!res.ok) {
          // Never navigate via GET to a POST action URL (e.g. /wishlist/toggle).
          window.location.reload();
        } else {
          window.location.assign(res.url);
        }
      } catch (_) {
        form.submit();
      } finally {
        if (btn && btn.isConnected) btn.disabled = false;
      }
    });

    document.addEventListener('click', function (e) {
      if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      var link = e.target && e.target.closest ? e.target.closest('a[href]') : null;
      if (!link || link.target === '_blank' || link.hasAttribute('download') || link.hasAttribute('data-no-ajax')) return;
      var rawHref = link.getAttribute('href');
      if (!rawHref || rawHref.charAt(0) === '#') return;
      var hrefUrl;
      try { hrefUrl = new URL(rawHref, window.location.href); } catch (_) { return; }
      if (hrefUrl.origin !== window.location.origin || isExcludedPath(hrefUrl.pathname)) return;
      var isStoreSwitch = hrefUrl.pathname.endsWith('/stores/select');
      if (hrefUrl.pathname !== window.location.pathname && !isStoreSwitch) return;
      e.preventDefault();
      softGet(hrefUrl.href, !isStoreSwitch);
    });

    window.addEventListener('popstate', function () {
      softGet(window.location.href, false);
    });
  }

  function initMediaUploadGuard(scope) {
    scope.querySelectorAll('input[type="file"][data-media-guard]').forEach(function (inp) {
      if (inp.dataset.mediaGuardBound) return;
      inp.dataset.mediaGuardBound = '1';
      var hint = document.createElement('p');
      hint.className = 'text-[11px] mt-1 mb-0 text-on-surface-variant';
      hint.setAttribute('aria-live', 'polite');
      hint.textContent = 'Khuyến nghị tỷ lệ 1:1 hoặc 4:3 (từ 2:5 đến 5:2, tối thiểu 200×200px) để hiển thị đầy đủ sản phẩm.';
      inp.insertAdjacentElement('afterend', hint);

      inp.addEventListener('change', function () {
        var file = inp.files && inp.files[0];
        inp.setCustomValidity('');
        if (!file) {
          hint.className = 'text-[11px] mt-1 mb-0 text-on-surface-variant';
          hint.textContent = 'Khuyến nghị tỷ lệ 1:1 hoặc 4:3 (từ 2:5 đến 5:2, tối thiểu 200×200px) để hiển thị đầy đủ sản phẩm.';
          return;
        }
        var url = URL.createObjectURL(file);
        var validateDims = function (w, h, label) {
          URL.revokeObjectURL(url);
          if (!w || !h) return;
          var ratio = w / h;
          if (w < 200 || h < 200) {
            var msgSmall = label + ' quá nhỏ (' + w + '×' + h + 'px). Vui lòng chọn tệp tối thiểu 200×200px.';
            inp.setCustomValidity(msgSmall);
            hint.className = 'text-[11px] mt-1 mb-0 text-error font-medium';
            hint.textContent = msgSmall;
            inp.value = '';
          } else if (ratio < 0.4 || ratio > 2.5) {
            var msgRatio = 'Tỷ lệ ' + label.toLowerCase() + ' (' + w + '×' + h + 'px) quá dài/hẹp, dễ làm co giãn khung sản phẩm. Vui lòng chọn tỷ lệ từ 2:5 đến 5:2 (khuyến nghị 1:1 hoặc 4:3).';
            inp.setCustomValidity(msgRatio);
            hint.className = 'text-[11px] mt-1 mb-0 text-error font-medium';
            hint.textContent = msgRatio;
            inp.value = '';
          } else {
            inp.setCustomValidity('');
            hint.className = 'text-[11px] mt-1 mb-0 text-secondary font-medium';
            hint.textContent = label + ' hợp lệ (' + w + '×' + h + 'px) — hiển thị đầy đủ đúng tỷ lệ.';
          }
        };
        if (file.type && file.type.indexOf('video/') === 0) {
          var v = document.createElement('video');
          v.preload = 'metadata';
          v.onloadedmetadata = function () { validateDims(v.videoWidth, v.videoHeight, 'Video'); };
          v.onerror = function () { URL.revokeObjectURL(url); };
          v.src = url;
        } else if (file.type && file.type.indexOf('image/') === 0) {
          var im = new Image();
          im.onload = function () { validateDims(im.naturalWidth, im.naturalHeight, 'Ảnh'); };
          im.onerror = function () { URL.revokeObjectURL(url); };
          im.src = url;
        } else {
          URL.revokeObjectURL(url);
        }
      });
    });
  }

  function initAll(scope) {
    var root = scope || document;
    initMediaUploadGuard(root);
    initThemeToggles(root);
    initSearchAutocomplete(root);
    initSlidingTabs(root);
    initVerificationCode(root);
    initPasswordMeters(root);
    initCollapsingAlerts(root);
    initEmailSignInForm(root);
    initGoogleSignInButton(root);
    initPasswordReset(root);
    initFormControls(root);
    initCopyButtons(root);
    initHeartBurst(root);
    initDownloadButtons(root);
    initLoadingButtons(root);
    initFloatingSupport(root);
    initDeleteConfirm();
    initSoftActions();
    initQtySteppers(root);
    initRadioCards(root);
    initCheckoutSteps(root);
    initError404(root);
    initError500(root);
    initEmptyState(root);
    initBarChart(root);
  }

  window.TechCommerceLucian = { init: initAll, applyTheme: applyTheme };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function () { initAll(document); });
  } else {
    initAll(document);
  }
})();
