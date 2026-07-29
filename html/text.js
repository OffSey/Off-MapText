(function () {
    const q = new URLSearchParams(location.search);

    const w = parseInt(q.get('w')) || 1024;
    const h = parseInt(q.get('h')) || 1024;

    const canvas = document.getElementById('c');
    canvas.width = w;
    canvas.height = h;
    const ctx = canvas.getContext('2d');
    let labels = {};

    function draw() {
        ctx.clearRect(0, 0, w, h);

        for (const id in labels) {
            const l = labels[id];

            ctx.save();
            ctx.translate(l.x, l.y);
            if (l.rot) {
                ctx.rotate(l.rot * Math.PI / 180);
            }

            ctx.font = `${l.bold ? 'bold ' : ''}${l.size}px ${l.font}`;
            ctx.textAlign = l.align || 'center';
            ctx.textBaseline = 'middle';

            if (l.outline && l.outlineWidth > 0) {
                const oc = l.outlineColor;
                ctx.lineWidth = l.outlineWidth;
                ctx.lineJoin = 'round';
                ctx.miterLimit = 2;
                ctx.strokeStyle = `rgba(${oc[0]},${oc[1]},${oc[2]},${l.outlineAlpha / 255})`;
                ctx.strokeText(l.text, 0, 0);
            }

            const c = l.color;
            ctx.fillStyle = `rgba(${c[0]},${c[1]},${c[2]},${l.alpha / 255})`;
            ctx.fillText(l.text, 0, 0);

            ctx.restore();
        }
    }

    window.addEventListener('message', function (e) {
        const d = e.data;
        if (!d || !d.action) return;

        if (d.action === 'set') {
            labels[d.id] = {
                text: d.text,
                x: d.x,
                y: d.y,
                font: d.font,
                size: d.size,
                bold: d.bold,
                color: d.color,
                alpha: d.alpha,
                align: d.align,
                rot: d.rot,
                outline: d.outline,
                outlineColor: d.outlineColor,
                outlineAlpha: d.outlineAlpha,
                outlineWidth: d.outlineWidth,
            };
            draw();
        } else if (d.action === 'remove') {
            delete labels[d.id];
            draw();
        } else if (d.action === 'clear') {
            labels = {};
            draw();
        }
    });

    draw();
})();
