/* KD-Binoculars · scope overlay · Koma Development */
(() => {
'use strict';
const $ = (s) => document.querySelector(s);
const scope = $('#scope');
const svgNS = 'http://www.w3.org/2000/svg';
let S = { zoom: [2, 10], loc: {}, hd: 0, open: false };
const L = (k) => S.loc[k] || k;

/* ── lens geometry (scales with the screen) ────────── */
function layout() {
    const W = innerWidth, H = innerHeight;
    const r = H * 0.43, cy = H * 0.5, dx = r * 0.72;
    const set = (id, cx, rr) => { const el = document.getElementById(id); el.setAttribute('cx', cx); el.setAttribute('cy', cy); el.setAttribute('r', rr); };
    for (const [l, rr] of [['h', r], ['r', r], ['i', r * 0.86]]) { set(l + 'L', W / 2 - dx, rr); set(l + 'R', W / 2 + dx, rr); }
    document.querySelector('#soft feGaussianBlur').setAttribute('stdDeviation', Math.max(3, H * 0.006));
    document.querySelector('#wide feGaussianBlur').setAttribute('stdDeviation', H * 0.05);
    buildTape();
}

/* ── reticle: crosshair, mil scale, rangefinder box ── */
function el(tag, attrs, parent) { const e = document.createElementNS(svgNS, tag); for (const k in attrs) e.setAttribute(k, attrs[k]); parent.appendChild(e); return e; }
function buildReticle() {
    const r = $('#reticle');
    r.innerHTML = '';
    const g = 7;
    el('line', { x1: -92, y1: 0, x2: -g, y2: 0, class: 'thin' }, r);
    el('line', { x1: g, y1: 0, x2: 92, y2: 0, class: 'thin' }, r);
    el('line', { x1: 0, y1: g, x2: 0, y2: 70, class: 'thin' }, r);
    el('line', { x1: 0, y1: -70, x2: 0, y2: -g, class: 'thin' }, r);
    el('line', { x1: -0.9, y1: 0, x2: 0.9, y2: 0, class: 'thick' }, r);
    for (let i = 10; i <= 80; i += 10) {
        const big = i % 50 === 0, h = big ? 5 : 2.6;
        for (const s of [-1, 1]) {
            el('line', { x1: s * i, y1: -h, x2: s * i, y2: h, class: 'thin' }, r);
            if (i <= 60) el('line', { x1: -h * 0.8, y1: s * i, x2: h * 0.8, y2: s * i, class: 'thin' }, r);
        }
        if (big) { const t = el('text', { x: i, y: -8, 'text-anchor': 'middle' }, r); t.textContent = i / 10; const t2 = el('text', { x: -i, y: -8, 'text-anchor': 'middle' }, r); t2.textContent = i / 10; }
    }
    // rangefinder brackets
    const b = 13, k = 4.5;
    const grp = el('g', { class: 'rf' }, r);
    for (const [sx, sy] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) {
        el('path', { d: `M${sx * b} ${sy * (b - k)} L${sx * b} ${sy * b} L${sx * (b - k)} ${sy * b}`, class: 'thick' }, grp);
    }
}

/* ── compass tape ──────────────────────────────────── */
let ppd = 5, lastHd = 0;
function buildTape() {
    const tape = $('#tape'), H = innerHeight;
    ppd = H * 0.0048;
    const cards = (L('cardinals') || 'N,NE,E,SE,S,SW,W,NW').split(',');
    let html = '';
    for (let d = -180; d <= 540; d += 5) {
        const x = (d + 180) * ppd, n = ((d % 360) + 360) % 360;
        if (d % 15 === 0) {
            const isCard = n % 45 === 0;
            html += `<span class="${isCard ? 'card' : ''}" style="left:${x}px">${isCard ? cards[n / 45] : String(n).padStart(3, '0')}</span>`;
            html += `<i class="mid" style="left:${x}px"></i>`;
        } else html += `<i style="left:${x}px"></i>`;
    }
    tape.innerHTML = html;
    setHeading(S.hd, true);
}
function setHeading(hd, jump) {
    const wrap = $('.tape-wrap'), tape = $('#tape');
    if (Math.abs(hd - lastHd) > 180) jump = true;
    lastHd = hd;
    tape.style.transition = jump ? 'none' : '';
    tape.style.transform = `translateX(${wrap.clientWidth / 2 - (hd + 180) * ppd}px)`;
    $('#heading').textContent = String(Math.round(hd) % 360).padStart(3, '0') + '°';
}

/* ── zoom tick (soft mechanical click) ─────────────── */
let actx = null, lastTick = 0;
function tick() {
    const now = performance.now();
    if (now - lastTick < 45) return;
    lastTick = now;
    try {
        actx = actx || new AudioContext();
        const len = Math.floor(actx.sampleRate * 0.025), buf = actx.createBuffer(1, len, actx.sampleRate), d = buf.getChannelData(0);
        for (let i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 6);
        const src = actx.createBufferSource(), f = actx.createBiquadFilter(), g = actx.createGain();
        src.buffer = buf; f.type = 'bandpass'; f.frequency.value = 2400; f.Q.value = 1.4; g.gain.value = 0.18;
        src.connect(f); f.connect(g); g.connect(actx.destination); src.start();
    } catch (e) {}
}

/* ── hints ─────────────────────────────────────────── */
function buildHints(modes, sway) {
    const k = (key, label) => `<div><kbd>${key}</kbd>${label}</div>`;
    $('#hints').innerHTML = [
        k(L('key_scroll'), L('hint_zoom')),
        k(L('key_mouse'), L('hint_look')),
        modes > 1 ? k('E', L('hint_mode')) : '',
        sway ? k('SHIFT', L('hint_breath')) : '',
        k('H', L('hint_hide')),
        k(L('key_rmb'), L('hint_close')),
    ].join('');
}

/* ── messages ──────────────────────────────────────── */
let closeT = null;
const handlers = {
    open(m) {
        clearTimeout(closeT);
        S = Object.assign(S, { zoom: m.zoom || [2, 10], loc: m.loc || {}, hd: 0 });
        document.documentElement.style.setProperty('--c', m.color || '#ff4a3a');
        const hex = (m.color || '#ff4a3a').replace('#', '');
        const rgb = [0, 2, 4].map((i) => parseInt(hex.substr(i, 2), 16));
        document.documentElement.style.setProperty('--glow', `rgba(${rgb.join(',')},0.55)`);
        scope.classList.toggle('has-rf', !!m.rangefinder);
        scope.classList.toggle('no-compass', m.compass === false);
        scope.classList.toggle('no-sway', m.sway === false);
        $('#reticle').style.display = m.reticle === false ? 'none' : '';
        $('#hud').classList.remove('off');
        $('#modeLbl').textContent = '';
        $('#rfLbl').textContent = L('range');
        $('#dist').textContent = L('target_none');
        $('#kind').textContent = '';
        $('#zMax').textContent = S.zoom[1] + '×';
        $('#zMin').textContent = S.zoom[0] + '×';
        handlers.mode({ mode: (m.modes || ['normal'])[0] });
        buildHints((m.modes || []).length, m.sway !== false);
        scope.classList.remove('hidden', 'closing', 'open');
        layout(); buildReticle();
        handlers.u({ mag: S.zoom[0], hd: 0, pt: 0, br: 1 });
        requestAnimationFrame(() => requestAnimationFrame(() => scope.classList.add('open')));
    },
    close() { scope.classList.add('closing'); scope.classList.remove('open'); },
    done() { scope.classList.add('hidden'); scope.classList.remove('closing'); },
    u(m) {
        $('#mag').textContent = m.mag.toFixed(1) + '×';
        const [a, b] = S.zoom;
        const pct = Math.max(0, Math.min(1, Math.log(m.mag / a) / Math.log(b / a)));
        $('#zoomFill').style.height = pct * 100 + '%';
        S.hd = m.hd; setHeading(m.hd);
        $('#pitch').textContent = (m.pt >= 0 ? '+' : '−') + Math.abs(m.pt).toFixed(1) + '°';
        const br = $('#breath');
        br.classList.toggle('show', m.hold || m.br < 0.98);
        br.firstElementChild.style.width = Math.max(0, m.br) * 100 + '%';
    },
    range(m) {
        const d = $('#dist');
        d.textContent = m.dist != null ? `${m.dist} ${S.unit || 'm'}` : L('target_none');
        d.classList.remove('flash'); void d.offsetWidth; d.classList.add('flash');
        $('#kind').textContent = m.kind && m.kind !== 'none' ? L('target_' + m.kind) : '';
    },
    mode(m) { $('#mode').textContent = L('mode_' + m.mode); },
    hud(m) { $('#hud').classList.toggle('off', !!m.hidden); $('#hints').style.opacity = m.hidden ? 0 : 1; },
    tick() { tick(); },
};
window.addEventListener('message', (e) => {
    const m = e.data;
    if (!m || !m.a || !handlers[m.a]) return;
    if (m.a === 'open') S.unit = m.unit;
    handlers[m.a](m);
});
window.addEventListener('resize', () => { if (!scope.classList.contains('hidden')) layout(); });

/* Browser preview: open web/index.html?preview=1 */
if (new URLSearchParams(location.search).get('preview')) {
    const q = new URLSearchParams(location.search);
    document.body.style.background = `#222 url(${q.get('bg') || ''}) center/cover`;
    const loc = q.get('lang') === 'en'
        ? { mode_normal: 'DAY', mode_night: 'NIGHT', mode_thermal: 'THERMAL', target_none: '---', target_vehicle: 'VEHICLE', target_ped: 'PERSON', target_ground: 'TERRAIN', hint_zoom: 'Zoom', hint_look: 'Look', hint_mode: 'Mode', hint_breath: 'Hold breath', hint_hide: 'Hide display', hint_close: 'Put away', range: 'RANGE', cardinals: 'N,NE,E,SE,S,SW,W,NW', key_mouse: 'MOUSE', key_scroll: 'SCROLL', key_rmb: 'RMB' }
        : { mode_normal: 'DAG', mode_night: 'NAT', mode_thermal: 'TERMISK', target_none: '---', target_vehicle: 'KØRETØJ', target_ped: 'PERSON', target_ground: 'TERRÆN', hint_zoom: 'Zoom', hint_look: 'Kig', hint_mode: 'Tilstand', hint_breath: 'Hold vejret', hint_hide: 'Skjul visning', hint_close: 'Læg væk', range: 'AFSTAND', cardinals: 'N,NØ,Ø,SØ,S,SV,V,NV', key_mouse: 'MUS', key_scroll: 'SCROLL', key_rmb: 'HØJREKLIK' };
    S.unit = 'm';
    handlers.open({ color: q.get('color') || '#ff4a3a', rangefinder: true, compass: true, reticle: true, sway: true, modes: ['normal', 'night', 'thermal'], zoom: [2, 16], loc });
    let hd = 312, t = 0;
    setInterval(() => { t += 0.05; hd = (hd + 0.15) % 360; handlers.u({ mag: 7.4, hd, pt: 2.3 + Math.sin(t) * 0.2, br: 0.62, hold: true }); }, 50);
    setTimeout(() => handlers.range({ dist: 243, kind: 'vehicle' }), 300);
}
})();
