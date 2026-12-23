/* TechCommerce Motion Core — GPU-only (transform/opacity), respects prefers-reduced-motion */
(function () {
    'use strict';

    var reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    /* 1. Scroll-elevated sticky header */
    var header = document.querySelector('header.tc-shell-bar');
    if (header) {
        var onScrollHeader = function () {
            header.classList.toggle('is-scrolled', window.scrollY > 12);
        };
        onScrollHeader();
        window.addEventListener('scroll', onScrollHeader, { passive: true });
    }

    /* 2. One-shot IntersectionObserver scroll reveal */
    var reveals = document.querySelectorAll('[data-reveal]');
    if (reveals.length) {
        if (reduced || !('IntersectionObserver' in window)) {
            reveals.forEach(function (el) { el.classList.add('is-revealed'); });
        } else {
            var io = new IntersectionObserver(function (entries) {
                entries.forEach(function (entry) {
                    if (!entry.isIntersecting) return;
                    var el = entry.target;
                    var delay = el.getAttribute('data-reveal-delay');
                    if (delay) el.style.transitionDelay = delay + 'ms';
                    el.classList.add('is-revealed');
                    io.unobserve(el);
                });
            }, { rootMargin: '0px 0px -36px 0px', threshold: 0.05 });
            reveals.forEach(function (el) { io.observe(el); });
        }
    }

    /* 3. Spring tap feedback for wishlist/cart icon buttons */
    if (!reduced) {
        document.addEventListener('click', function (e) {
            var btn = e.target.closest('[data-spring-tap]');
            if (!btn) return;
            btn.classList.remove('tc-spring-pop');
            void btn.offsetWidth;
            btn.classList.add('tc-spring-pop');
        });
    }

    /* 4. Sticky Buy Bar on Product Detail Page */
    var stickyBar = document.getElementById('tc-pdp-sticky-bar');
    var primaryCta = document.getElementById('pdp-primary-cta');
    if (stickyBar && primaryCta && 'IntersectionObserver' in window) {
        var ctaObserver = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                var show = !entry.isIntersecting && entry.boundingClientRect.top < 0;
                stickyBar.classList.toggle('is-visible', show);
                stickyBar.setAttribute('aria-hidden', String(!show));
            });
        }, { threshold: 0 });
        ctaObserver.observe(primaryCta);
    }

    /* 5. Auth error subtle shake on initial load */
    if (!reduced && document.getElementById('auth-main-content')) {
        document.querySelectorAll('#auth-main-content [role="alert"]').forEach(function (el) {
            el.classList.add('tc-shake');
        });
    }
})();
