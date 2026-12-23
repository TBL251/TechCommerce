(function () {
    function getCsrfHeaders() {
        const token = document.querySelector('meta[name="_csrf"]')?.content;
        const header = document.querySelector('meta[name="_csrf_header"]')?.content;
        const headers = { 'Content-Type': 'application/json' };
        if (token && header) {
            headers[header] = token;
        }
        return headers;
    }

    function withStomp(callback) {
        if (window._tcStompConnected && window._tcStompClient) {
            callback(window._tcStompClient);
        }
        document.addEventListener('tc:stomp-connected', function (e) {
            if (e.detail && e.detail.client) {
                callback(e.detail.client);
            }
        });
    }

    /* 1. Storefront Floating Support Widget (.u450) Realtime Upgrade */
    function initStorefrontWidget() {
        const widget = document.querySelector('.u450[data-authenticated="true"]');
        if (!widget) return;

        const ctx = widget.dataset.ctx || '';
        const msgsEl = widget.querySelector('.u450-msgs');
        const formEl = widget.querySelector('.u450-f');
        const inputEl = widget.querySelector('.u450-in');
        const openBtn = widget.querySelector('.u450-open');
        const titleEl = widget.querySelector('.u450-title') || widget.querySelector('.u450-hd b');
        const subTitleEl = widget.querySelector('.u450-sub') || widget.querySelector('.u450-hd span:last-child');
        const modeBtns = widget.querySelectorAll('.u450-mode[data-chat-mode]');
        const branchBarEl = widget.querySelector('.u450-branch-bar');
        const branchSelectEl = widget.querySelector('.u450-branch-select');
        if (!msgsEl || !formEl || !inputEl) return;

        function readSelectedOption() {
            if (!branchSelectEl || branchSelectEl.selectedIndex < 0) return null;
            const opt = branchSelectEl.options[branchSelectEl.selectedIndex];
            return opt ? { id: Number(opt.value) || null, code: opt.dataset.code || '' } : null;
        }

        const initialOpt = readSelectedOption();
        let currentStoreId = widget.dataset.storeId ? Number(widget.dataset.storeId) : (initialOpt ? initialOpt.id : null);
        let currentStoreCode = widget.dataset.storeCode || (initialOpt && initialOpt.code ? initialOpt.code : 'HN-01');
        let chatMode = 'ai';
        let activeThreadCode = null;
        let historyLoaded = false;
        let subscribedCode = null;
        let activeSubscription = null;
        const renderedIds = new Set();

        function appendStaffNotice(code) {
            const note = document.createElement('p');
            note.className = 'u450-bb';
            const badge = document.createElement('span');
            badge.className = 'u450-role';
            badge.textContent = 'Nhân viên chi nhánh ' + code;
            note.appendChild(badge);
            note.appendChild(document.createTextNode('Bạn đang kết nối trực tiếp với nhân viên chi nhánh ' + code + '. Hãy gửi câu hỏi bên dưới, nhân viên sẽ phản hồi ngay.'));
            msgsEl.appendChild(note);
            msgsEl.scrollTop = msgsEl.scrollHeight;
        }

        function setChatMode(nextMode, announce) {
            chatMode = nextMode === 'staff' ? 'staff' : 'ai';
            widget.dataset.chatMode = chatMode;
            modeBtns.forEach(function (btn) {
                const active = btn.dataset.chatMode === chatMode;
                btn.classList.toggle('is-active', active);
                btn.setAttribute('aria-selected', String(active));
            });
            if (branchBarEl) {
                branchBarEl.hidden = chatMode !== 'staff';
            }
            if (chatMode === 'staff') {
                if (titleEl) titleEl.textContent = 'Nhân viên chi nhánh ' + currentStoreCode;
                if (subTitleEl) subTitleEl.textContent = 'Trực tuyến · ' + currentStoreCode;
                inputEl.placeholder = 'Nhắn trực tiếp nhân viên chi nhánh ' + currentStoreCode + '…';
                loadHistory(false).then(function () {
                    if (announce && msgsEl.querySelectorAll('.u450-bb').length === 0) {
                        appendStaffNotice(currentStoreCode);
                    }
                });
                inputEl.focus({ preventScroll: true });
            } else {
                if (titleEl) titleEl.textContent = 'Trợ lý AI TechCommerce';
                if (subTitleEl) subTitleEl.textContent = 'Trả lời tự động 24/7 · Hỗ trợ chi nhánh';
                inputEl.placeholder = 'Hỏi AI về sản phẩm, tồn kho, đơn hàng…';
            }
        }

        async function switchStore(nextStoreId, nextStoreCode) {
            const parsedId = nextStoreId ? Number(nextStoreId) : null;
            if (!parsedId) return;
            const changed = parsedId !== currentStoreId;
            currentStoreId = parsedId;
            if (nextStoreCode) {
                currentStoreCode = nextStoreCode;
            } else if (branchSelectEl) {
                const matchOpt = Array.from(branchSelectEl.options).find(function (o) { return Number(o.value) === parsedId; });
                if (matchOpt && matchOpt.dataset.code) currentStoreCode = matchOpt.dataset.code;
            }
            widget.dataset.storeId = String(currentStoreId);
            widget.dataset.storeCode = currentStoreCode;
            if (branchSelectEl && String(branchSelectEl.value) !== String(currentStoreId)) {
                branchSelectEl.value = String(currentStoreId);
            }
            if (!changed && historyLoaded) return;

            if (activeSubscription) {
                try { activeSubscription.unsubscribe(); } catch (_) {}
                activeSubscription = null;
            }
            subscribedCode = null;
            activeThreadCode = null;
            historyLoaded = false;
            renderedIds.clear();
            msgsEl.innerHTML = '';

            if (chatMode === 'staff') {
                if (titleEl) titleEl.textContent = 'Nhân viên chi nhánh ' + currentStoreCode;
                if (subTitleEl) subTitleEl.textContent = 'Trực tuyến · ' + currentStoreCode;
                inputEl.placeholder = 'Nhắn trực tiếp nhân viên chi nhánh ' + currentStoreCode + '…';
            }
            await loadHistory(true);
            if (chatMode === 'staff' && msgsEl.querySelectorAll('.u450-bb').length === 0) {
                appendStaffNotice(currentStoreCode);
            }
        }

        modeBtns.forEach(function (btn) {
            btn.addEventListener('click', function () {
                setChatMode(btn.dataset.chatMode, true);
            });
        });

        if (branchSelectEl) {
            branchSelectEl.addEventListener('change', function () {
                const sel = readSelectedOption();
                if (sel && sel.id) {
                    switchStore(sel.id, sel.code);
                }
            });
        }

        document.addEventListener('tc:store-changed', function (e) {
            const detail = e.detail || {};
            if (detail.storeId) {
                switchStore(detail.storeId, detail.storeCode || '');
            }
        });

        function appendWidgetBubble(msg) {
            if (msg.id && renderedIds.has(msg.id)) return;
            if (msg.id) renderedIds.add(msg.id);

            const p = document.createElement('p');
            const role = (msg.senderRole || '').toUpperCase();
            const isCustomer = role === 'CUSTOMER';
            const isAi = role === 'AI';
            p.className = 'u450-bb' + (isCustomer ? ' is-me' : (isAi ? ' is-ai' : ''));
            if (!isCustomer) {
                const badge = document.createElement('span');
                badge.className = 'u450-role';
                badge.textContent = isAi ? 'Trợ lý AI' : 'Nhân viên chi nhánh';
                p.appendChild(badge);
            }
            p.appendChild(document.createTextNode(msg.message || ''));
            msgsEl.appendChild(p);
            msgsEl.scrollTop = msgsEl.scrollHeight;
        }

        function subscribeThread(client) {
            if (!client || !activeThreadCode || subscribedCode === activeThreadCode) return;
            if (activeSubscription) {
                try { activeSubscription.unsubscribe(); } catch (_) {}
                activeSubscription = null;
            }
            subscribedCode = activeThreadCode;
            if (subTitleEl && chatMode === 'staff') {
                subTitleEl.textContent = 'Trực tuyến · ' + currentStoreCode;
            }
            const subThreadCode = activeThreadCode;
            activeSubscription = client.subscribe('/topic/chat/thread/' + subThreadCode, function (frame) {
                if (subThreadCode !== activeThreadCode) return;
                try {
                    appendWidgetBubble(JSON.parse(frame.body));
                } catch (_) {}
            });
        }

        async function loadHistory(force) {
            if (historyLoaded && !force) return;
            historyLoaded = true;
            try {
                const q = currentStoreId ? ('?storeId=' + encodeURIComponent(currentStoreId)) : '';
                const res = await fetch(ctx + '/api/chat/thread' + q, { credentials: 'same-origin' });
                if (!res.ok) return;
                const data = await res.json();
                activeThreadCode = data.threadCode;
                if (data.storeId) {
                    currentStoreId = Number(data.storeId);
                    widget.dataset.storeId = String(currentStoreId);
                }
                if (data.storeCode) {
                    currentStoreCode = data.storeCode;
                    widget.dataset.storeCode = currentStoreCode;
                }
                if (branchSelectEl && currentStoreId) {
                    branchSelectEl.value = String(currentStoreId);
                }
                if (Array.isArray(data.messages) && data.messages.length > 0) {
                    msgsEl.innerHTML = '';
                    renderedIds.clear();
                    data.messages.forEach(appendWidgetBubble);
                } else if (force) {
                    msgsEl.innerHTML = '';
                    renderedIds.clear();
                }
                if (window._tcStompConnected && window._tcStompClient) {
                    subscribeThread(window._tcStompClient);
                }
            } catch (_) {}
        }

        if (openBtn) {
            openBtn.addEventListener('click', function () { loadHistory(false); });
        }

        document.querySelectorAll('[data-open-branch-chat]').forEach(function (trigger) {
            trigger.addEventListener('click', function () {
                const prodRef = trigger.dataset.productRef || '';
                if (prodRef) {
                    widget.dataset.productRef = prodRef;
                }
                if (!widget.classList.contains('is-open') && openBtn) {
                    openBtn.click();
                } else {
                    loadHistory();
                    inputEl.focus();
                }
                setChatMode('staff', true);
            });
        });

        withStomp(function (client) {
            loadHistory().then(function () {
                subscribeThread(client);
            });
        });

        formEl.addEventListener('submit', async function (e) {
            e.preventDefault();
            const text = inputEl.value.trim();
            if (!text) return;
            inputEl.value = '';
            const payload = {
                threadCode: activeThreadCode,
                storeId: currentStoreId,
                productRef: widget.dataset.productRef || document.title.replace(' - TechCommerce', ''),
                message: text
            };

            if (window._tcStompConnected && window._tcStompClient && activeThreadCode) {
                window._tcStompClient.send('/app/chat.send', {}, JSON.stringify(payload));
            } else {
                try {
                    const res = await fetch(ctx + '/api/chat/send', {
                        method: 'POST',
                        headers: getCsrfHeaders(),
                        credentials: 'same-origin',
                        body: JSON.stringify(payload)
                    });
                    if (res.ok) {
                        const saved = await res.json();
                        activeThreadCode = saved.threadCode;
                        appendWidgetBubble(saved);
                    }
                } catch (_) {}
            }

            if (chatMode === 'staff') {
                return;
            }

            const typing = document.createElement('p');
            typing.className = 'u450-bb is-ai u450-typing';
            typing.textContent = 'Trợ lý AI đang trả lời…';
            msgsEl.appendChild(typing);
            msgsEl.scrollTop = msgsEl.scrollHeight;

            try {
                const aiRes = await fetch(ctx + '/api/chat/ai', {
                    method: 'POST',
                    headers: getCsrfHeaders(),
                    credentials: 'same-origin',
                    body: JSON.stringify(payload)
                });
                if (typing.isConnected) typing.remove();
                const aiData = await aiRes.json().catch(function () { return null; });
                if (aiRes.ok && aiData) {
                    if (aiData.message) {
                        activeThreadCode = aiData.message.threadCode || activeThreadCode;
                        appendWidgetBubble(aiData.message);
                    } else if (aiData.reply) {
                        appendWidgetBubble({ senderRole: 'AI', message: aiData.reply });
                    }
                } else if (aiData && aiData.error) {
                    appendWidgetBubble({ senderRole: 'AI', message: aiData.error });
                }
            } catch (_) {
                if (typing.isConnected) typing.remove();
            }
        });
    }

    /* 2. Stitch Screen 22 Admin / Staff Live Branch Chat (/admin/chat) */
    function initAdminChat() {
        const root = document.getElementById('tc-admin-chat-root');
        if (!root) return;

        const ctx = root.dataset.ctx || '';
        const role = root.dataset.role || '';
        const storeId = root.dataset.storeId || '';
        const wsBadgeText = document.getElementById('tc-ws-status-label');
        const threadListEl = document.getElementById('tc-thread-list');
        const streamEl = document.getElementById('tc-chat-stream');
        const headerTitleEl = document.getElementById('tc-active-thread-title');
        const threadInputEl = document.getElementById('tc-reply-thread-code');
        const replyForm = document.getElementById('tc-admin-reply-form');
        const replyInput = document.getElementById('chat-reply-message');
        const renderedIds = new Set();

        let activeThread = threadInputEl ? threadInputEl.value : '';

        function filterStreamByThread(threadCode) {
            activeThread = threadCode;
            if (threadInputEl) threadInputEl.value = threadCode;

            if (threadListEl) {
                threadListEl.querySelectorAll('[data-thread-btn]').forEach(function (btn) {
                    const selected = btn.dataset.threadBtn === threadCode;
                    btn.classList.toggle('tc-thread-active', selected);
                    if (selected && headerTitleEl) {
                        headerTitleEl.textContent = btn.dataset.threadTitle || threadCode;
                    }
                });
            }

            if (streamEl) {
                let visibleCount = 0;
                streamEl.querySelectorAll('[data-msg-thread]').forEach(function (row) {
                    const match = !threadCode || row.dataset.msgThread === threadCode;
                    row.classList.toggle('hidden', !match);
                    if (match) visibleCount++;
                    if (row.dataset.msgId) renderedIds.add(Number(row.dataset.msgId));
                });
                const emptyEl = document.getElementById('tc-stream-empty');
                if (emptyEl) emptyEl.classList.toggle('hidden', visibleCount > 0);
                streamEl.scrollTop = streamEl.scrollHeight;
            }
        }

        function ensureThreadButton(msg) {
            if (!threadListEl || !msg.threadCode) return;
            let btn = threadListEl.querySelector('[data-thread-btn="' + CSS.escape(msg.threadCode) + '"]');
            if (!btn) {
                btn = document.createElement('button');
                btn.type = 'button';
                btn.dataset.threadBtn = msg.threadCode;
                btn.dataset.threadTitle = (msg.customerName || 'Khách hàng') + ' · ' + (msg.productRef || msg.storeCode || '');
                btn.className = 'w-full text-left px-5 py-3.5 hover:bg-surface-container-low transition-colors block border-0 bg-transparent';

                const top = document.createElement('div');
                top.className = 'flex items-center justify-between gap-2 mb-1';

                const nameWrap = document.createElement('div');
                nameWrap.className = 'flex items-center gap-2 min-w-0';

                const dot = document.createElement('span');
                dot.className = 'w-2 h-2 rounded-full bg-primary shrink-0';

                const name = document.createElement('span');
                name.className = 'text-xs font-semibold text-on-surface truncate';
                name.textContent = msg.customerName || 'Khách hàng';

                const time = document.createElement('span');
                time.className = 'font-mono text-[11px] text-on-surface-variant shrink-0 tc-thread-time';
                time.textContent = msg.createdAtFormatted || '';

                const preview = document.createElement('p');
                preview.className = 'text-xs text-on-surface-variant truncate mb-0 tc-thread-preview';
                preview.textContent = msg.message || '';

                nameWrap.appendChild(dot);
                nameWrap.appendChild(name);
                top.appendChild(nameWrap);
                top.appendChild(time);
                btn.appendChild(top);
                btn.appendChild(preview);
                threadListEl.prepend(btn);
            } else {
                const preview = btn.querySelector('.tc-thread-preview');
                const time = btn.querySelector('.tc-thread-time');
                if (preview) preview.textContent = msg.message || '';
                if (time) time.textContent = msg.createdAtFormatted || '';
            }
            if (!activeThread) {
                filterStreamByThread(msg.threadCode);
            }
        }

        function appendStreamMessage(msg) {
            if (!streamEl || (msg.id && renderedIds.has(Number(msg.id)))) return;
            if (msg.id) renderedIds.add(Number(msg.id));
            ensureThreadButton(msg);

            const isStaff = (msg.senderRole || '').toUpperCase() === 'STAFF';
            const row = document.createElement('div');
            row.dataset.msgThread = msg.threadCode;
            if (msg.id) row.dataset.msgId = String(msg.id);
            row.className = 'flex ' + (isStaff ? 'justify-end' : 'justify-start')
                + (activeThread && msg.threadCode !== activeThread ? ' hidden' : '');

            const bubble = document.createElement('div');
            bubble.className = 'max-w-[78%] px-4 py-2.5 text-xs space-y-1 '
                + (isStaff ? 'tc-chat-bubble-out' : 'tc-chat-bubble-in');

            const meta = document.createElement('div');
            meta.className = 'text-[10px] opacity-80 font-semibold';
            meta.textContent = (isStaff ? 'Nhân viên hỗ trợ' : (msg.customerName || 'Khách hàng'))
                + ' · ' + (msg.createdAtFormatted || '');

            const text = document.createElement('div');
            text.textContent = msg.message || '';

            bubble.appendChild(meta);
            bubble.appendChild(text);
            row.appendChild(bubble);
            streamEl.appendChild(row);

            if (!activeThread || msg.threadCode === activeThread) {
                const emptyEl = document.getElementById('tc-stream-empty');
                if (emptyEl) emptyEl.classList.add('hidden');
                streamEl.scrollTop = streamEl.scrollHeight;
            }
        }

        if (threadListEl) {
            threadListEl.addEventListener('click', function (e) {
                const btn = e.target.closest('[data-thread-btn]');
                if (btn) {
                    filterStreamByThread(btn.dataset.threadBtn);
                }
            });
        }

        filterStreamByThread(activeThread);

        withStomp(function (client) {
            if (wsBadgeText) {
                wsBadgeText.textContent = 'WebSocket đang kết nối';
            }
            const subscribedStores = new Set();
            if (storeId) {
                subscribedStores.add(String(storeId));
                client.subscribe('/topic/store/' + storeId + '/chat', function (frame) {
                    try { appendStreamMessage(JSON.parse(frame.body)); } catch (_) {}
                });
            }
            if (role === 'ADMIN') {
                (root.dataset.allStoreIds || '').split(',').filter(Boolean).forEach(function (sid) {
                    if (subscribedStores.has(sid)) return;
                    subscribedStores.add(sid);
                    client.subscribe('/topic/store/' + sid + '/chat', function (frame) {
                        try { appendStreamMessage(JSON.parse(frame.body)); } catch (_) {}
                    });
                });
            }
        });

        if (replyForm && replyInput) {
            replyForm.addEventListener('submit', async function (e) {
                if (!activeThread) return;
                e.preventDefault();
                e.stopImmediatePropagation();
                const text = replyInput.value.trim();
                if (!text) return;
                replyInput.value = '';

                const payload = { threadCode: activeThread, message: text };
                if (window._tcStompConnected && window._tcStompClient) {
                    window._tcStompClient.send('/app/chat.send', {}, JSON.stringify(payload));
                } else {
                    try {
                        const res = await fetch(ctx + '/api/chat/send', {
                            method: 'POST',
                            headers: getCsrfHeaders(),
                            credentials: 'same-origin',
                            body: JSON.stringify(payload)
                        });
                        if (res.ok) {
                            appendStreamMessage(await res.json());
                        }
                    } catch (_) {}
                }
            }, true);
        }
    }

    initStorefrontWidget();
    initAdminChat();
})();
