// Draws the visitor's current year, one dot per day, and lights up to today.
(() => {
    const grid = document.getElementById('year');
    const reading = document.getElementById('reading');
    const DAY = 86400000;
    const longDate = new Intl.DateTimeFormat('en', { weekday: 'long', month: 'long', day: 'numeric', timeZone: 'UTC' });
    const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
    let year, total, today;

    const date = (n) => longDate.format(new Date(Date.UTC(year, 0, n)));
    const count = (n) => `${n} day${n === 1 ? '' : 's'}`;

    function describe(n) {
        if (n === today) return `Today is ${date(n)}. Day ${n} of ${total}.`;
        return n < today ? `${date(n)}, ${count(today - n)} ago.` : `${date(n)}, ${count(n - today)} from now.`;
    }

    function draw(animate) {
        // Whole days in UTC, so a clock change can never shift the count.
        const now = new Date();
        year = now.getFullYear();
        total = (Date.UTC(year + 1, 0, 1) - Date.UTC(year, 0, 1)) / DAY;
        today = (Date.UTC(year, now.getMonth(), now.getDate()) - Date.UTC(year, 0, 1)) / DAY + 1;

        grid.replaceChildren(...Array.from({ length: total }, () => document.createElement('i')));
        grid.setAttribute('aria-label', `${year} as ${total} dots, one for each day. ${describe(today)}`);
        reading.textContent = describe(today);

        const light = (i) => { grid.children[i].className = i + 1 === today ? 'today' : 'past'; };
        if (!animate) {
            for (let i = 0; i < today; i++) light(i);
        } else {
            const start = performance.now();
            const length = 1600;
            let done = 0;
            requestAnimationFrame(function step(time) {
                const k = Math.min(1, Math.max(0, time - start) / length);
                const target = Math.round(today * (1 - (1 - k) ** 3));
                while (done < target) light(done++);
                if (k < 1) requestAnimationFrame(step);
            });
        }

        const midnight = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1);
        setTimeout(() => draw(false), midnight - now + 500);
    }

    grid.addEventListener('pointerover', (event) => {
        const i = [...grid.children].indexOf(event.target);
        if (i >= 0) reading.textContent = describe(i + 1);
    });
    grid.addEventListener('pointerleave', () => { reading.textContent = describe(today); });

    draw(!calm);
})();
