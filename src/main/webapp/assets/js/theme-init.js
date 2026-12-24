(function () {
    try {
        var t = localStorage.getItem('tc-theme');
        if (t === 'dark') {
            document.documentElement.setAttribute('data-theme', 'dark');
            document.documentElement.classList.add('dark');
        }
    } catch (_) {}
})();
