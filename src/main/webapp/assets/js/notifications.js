(function () {
    const root = document.getElementById('tc-notification-root');
    if (!root) return;

    const ctx = root.dataset.ctx || '';
    const userId = root.dataset.userId || '';
    const role = root.dataset.role || '';
    const storeId = root.dataset.storeId || '';
    const badgeEl = document.getElementById('tc-notif-badge');
    const dotEl = document.getElementById('tc-notif-dot');
    const headerCountEl = document.getElementById('tc-notif-new-pill');
    const listEl = document.getElementById('tc-notif-list');
    const markAllBtn = document.getElementById('tc-notif-mark-all');

    function getCsrfHeaders() {
        const token = document.querySelector('meta[name="_csrf"]')?.content;
        const header = document.querySelector('meta[name="_csrf_header"]')?.content;
        const headers = { 'Content-Type': 'application/json' };
        if (token && header) {
            headers[header] = token;
        }
        return headers;
    }

    function updateBadge(count) {
        const num = Number(count) || 0;
        const label = num > 99 ? '99+' : String(num);
        if (badgeEl) {
            badgeEl.textContent = label;
            badgeEl.classList.toggle('hidden', num <= 0);
        }
        if (dotEl) {
            dotEl.classList.toggle('hidden', num <= 0);
        }
        if (headerCountEl) {
            headerCountEl.textContent = label + ' mới';
            headerCountEl.classList.toggle('hidden', num <= 0);
        }
    }

    function renderItems(items) {
        if (!listEl) return;
        listEl.innerHTML = '';
        if (!items || items.length === 0) {
            const empty = document.createElement('div');
            empty.className = 'px-4 py-6 text-center text-xs text-on-surface-variant';
            empty.textContent = 'Chưa có thông báo mới.';
            listEl.appendChild(empty);
            return;
        }

        items.forEach(function (item) {
            const link = document.createElement('a');
            link.href = item.link ? (ctx + item.link) : (ctx + '/orders');
            link.dataset.notifId = String(item.id);
            link.className = 'tc-notif-item block px-4 py-3 text-decoration-none transition-colors '
                + (item.read ? 'hover:bg-surface-container-low' : 'tc-notif-unread');

            const row = document.createElement('div');
            row.className = 'flex items-start gap-2.5';

            const dot = document.createElement('span');
            dot.className = 'w-2 h-2 rounded-full mt-1.5 shrink-0 ' + (item.read ? 'opacity-0' : 'bg-primary');

            const body = document.createElement('div');
            body.className = 'min-w-0 flex-1';

            const top = document.createElement('div');
            top.className = 'flex items-center justify-between gap-2';

            const title = document.createElement('span');
            title.className = 'text-xs ' + (item.read ? 'font-medium' : 'font-semibold') + ' text-on-surface truncate';
            title.textContent = item.title || 'Thông báo';

            const time = document.createElement('span');
            time.className = 'font-mono text-[11px] text-on-surface-variant shrink-0';
            time.textContent = item.createdAtFormatted || '';

            const msg = document.createElement('p');
            msg.className = 'text-xs text-on-surface-variant mt-0.5 mb-0';
            msg.textContent = item.message || '';

            top.appendChild(title);
            top.appendChild(time);
            body.appendChild(top);
            body.appendChild(msg);
            row.appendChild(dot);
            row.appendChild(body);
            link.appendChild(row);
            listEl.appendChild(link);
        });
    }

    async function loadNotifications() {
        try {
            const res = await fetch(ctx + '/api/notifications?limit=15', { credentials: 'same-origin' });
            if (!res.ok) return;
            const data = await res.json();
            updateBadge(data.unreadCount);
            renderItems(data.items);
        } catch (_) {}
    }

    if (listEl) {
        listEl.addEventListener('click', function (e) {
            const item = e.target.closest('.tc-notif-item');
            if (!item || !item.dataset.notifId) return;
            fetch(ctx + '/api/notifications/' + encodeURIComponent(item.dataset.notifId) + '/read', {
                method: 'POST',
                headers: getCsrfHeaders(),
                credentials: 'same-origin',
                keepalive: true
            }).catch(function () {});
        });
    }

    if (markAllBtn) {
        markAllBtn.addEventListener('click', async function (e) {
            e.preventDefault();
            e.stopPropagation();
            try {
                const res = await fetch(ctx + '/api/notifications/read-all', {
                    method: 'POST',
                    headers: getCsrfHeaders(),
                    credentials: 'same-origin'
                });
                if (res.ok) {
                    loadNotifications();
                }
            } catch (_) {}
        });
    }

    function connectWebSocket() {
        if (!userId || typeof Stomp === 'undefined') {
            return;
        }
        try {
            let stompClient;
            if (typeof WebSocket !== 'undefined') {
                const proto = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
                stompClient = Stomp.client(proto + '//' + window.location.host + ctx + '/ws/websocket');
            } else if (typeof SockJS !== 'undefined') {
                stompClient = Stomp.over(new SockJS(ctx + '/ws'));
            } else {
                return;
            }
            stompClient.debug = null;
            window._tcStompClient = stompClient;

            stompClient.connect({}, function () {
                window._tcStompConnected = true;
                document.dispatchEvent(new CustomEvent('tc:stomp-connected', { detail: { client: stompClient } }));
                stompClient.subscribe('/user/queue/notifications', function () {
                    loadNotifications();
                });
                if ((role === 'STAFF' || role === 'ADMIN') && storeId) {
                    stompClient.subscribe('/topic/store/' + storeId + '/orders', function () {
                        loadNotifications();
                    });
                }
            }, function () {
                window._tcStompConnected = false;
                document.dispatchEvent(new CustomEvent('tc:stomp-disconnected'));
            });
        } catch (_) {}
    }

    loadNotifications();
    connectWebSocket();
})();
