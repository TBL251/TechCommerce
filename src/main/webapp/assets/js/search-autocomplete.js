(function () {
    "use strict";

    var debounceTimer = null;

    function getContextPath(input) {
        var form = input ? input.closest("form") : null;
        if (form && form.getAttribute("action")) {
            var action = form.getAttribute("action");
            var idx = action.indexOf("/products");
            if (idx > 0) {
                return action.substring(0, idx);
            }
        }
        return "";
    }

    function hideSuggestions() {
        var container = document.getElementById("search-suggestions");
        if (container) {
            container.classList.add("d-none");
            container.innerHTML = "";
        }
    }

    function formatCurrency(val) {
        var num = Number(val || 0);
        return num.toLocaleString("vi-VN") + "₫";
    }

    function escapeHtml(str) {
        if (!str) return "";
        return String(str)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#39;");
    }

    function renderSuggestions(items, contextPath) {
        var container = document.getElementById("search-suggestions");
        if (!container) return;
        if (!items || items.length === 0) {
            hideSuggestions();
            return;
        }
        var html = "";
        for (var i = 0; i < items.length; i++) {
            var item = items[i];
            var url = contextPath + "/products/" + encodeURIComponent(item.slug);
            html += '<a href="' + url + '" class="list-group-item list-group-item-action d-flex align-items-center justify-content-between py-2 px-3 text-decoration-none">'
                + '<div class="d-flex flex-column">'
                + '<span class="fw-semibold text-dark small">' + escapeHtml(item.name) + '</span>'
                + '<span class="text-muted" style="font-size:11px;">' + escapeHtml(item.brandName) + ' · ' + escapeHtml(item.categoryName) + '</span>'
                + '</div>'
                + '<span class="fw-bold text-primary font-monospace small ms-2">' + formatCurrency(item.price) + '</span>'
                + '</a>';
        }
        container.innerHTML = html;
        container.classList.remove("d-none");
    }

    // Event delegation on document so autocomplete survives SiteMesh/swapLayout header swaps
    document.addEventListener("input", function (e) {
        if (!e.target || e.target.id !== "search-input") {
            return;
        }
        var input = e.target;
        var q = (input.value || "").trim();
        if (debounceTimer) {
            clearTimeout(debounceTimer);
        }
        if (q.length < 2) {
            hideSuggestions();
            return;
        }
        var ctx = getContextPath(input);
        debounceTimer = setTimeout(function () {
            fetch(ctx + "/api/products/suggest?q=" + encodeURIComponent(q), {
                headers: { "Accept": "application/json" }
            })
                .then(function (res) { return res.ok ? res.json() : []; })
                .then(function (items) { renderSuggestions(items, ctx); })
                .catch(hideSuggestions);
        }, 300);
    });

    document.addEventListener("click", function (e) {
        var input = document.getElementById("search-input");
        var container = document.getElementById("search-suggestions");
        if (!input || !container) return;
        if (!input.contains(e.target) && !container.contains(e.target)) {
            hideSuggestions();
        }
    });
})();
