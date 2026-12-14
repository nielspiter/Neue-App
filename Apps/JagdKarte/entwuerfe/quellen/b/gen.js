const fs = require('fs');
const OUT = '/home/user/Neue-App/Apps/JagdKarte/entwuerfe/quellen/b/';

const T1 = {
  id: 'b1', fonts: 'family=Fraunces:opsz,wght@9..144,600;9..144,700&family=Source+Sans+3:wght@400;600;700',
  head: "'Fraunces',Georgia,serif", body: "'Source Sans 3','Helvetica Neue',Arial,sans-serif",
  bg: '#F2EDE0', surf: '#FFFCF4', surf2: '#E9E3D0', ink: '#1F2B23', mut: '#58675C', pri: '#2F5D46', priInk: '#FFFFFF',
  acc: '#B5482F', line: '#D8D0BB', ok: '#2F8F52', warn: '#E0A81B', bad: '#C23B2E', kill: '#7A2E63', sight: '#2A6FB0', fac: '#8A6A3B',
  okBg: '#DCEEDD', okTx: '#1D6A3A', warnBg: '#FBEBBB', warnTx: '#6E4D00', badBg: '#F6D9D4', badTx: '#9A2A1E',
  r: 16, halo: '#FFFFFF', shadow: '0 4px 14px rgba(40,50,40,.22)', scrim: 'rgba(25,35,28,.45)',
  map: { base: '#E8E5C6', forest: '#9DBB8C', forest2: '#86A877', field: '#F1E9B8', field2: '#D9DCA6', water: '#8DBBD3', waterL: '#B7D7E6', path: '#FFFFFF', pathEdge: '#C9C29A', dim: 'rgba(40,50,40,.18)', txt: '#1F2B23', txtHalo: '#FFFFFF' }
};
const T2 = {
  id: 'b2', fonts: 'family=Space+Grotesk:wght@400;500;600;700',
  head: "'Space Grotesk','Helvetica Neue',Arial,sans-serif", body: "'Space Grotesk','Helvetica Neue',Arial,sans-serif",
  bg: '#0C1622', surf: '#152337', surf2: '#1D2F49', ink: '#E9F0F8', mut: '#9BADC4', pri: '#59E0C5', priInk: '#04211B',
  acc: '#8FA8FF', line: '#2B3F5E', ok: '#4ADE80', warn: '#FACC15', bad: '#FF6B7A', kill: '#FF8AD1', sight: '#8FA8FF', fac: '#E7C58B',
  okBg: 'rgba(74,222,128,.16)', okTx: '#6EEBA0', warnBg: 'rgba(250,204,21,.16)', warnTx: '#FDE068', badBg: 'rgba(255,107,122,.18)', badTx: '#FF9AA5',
  r: 10, halo: '#0C1622', shadow: '0 6px 18px rgba(0,0,0,.45)', scrim: 'rgba(4,9,16,.62)',
  map: { base: '#1B2B33', forest: '#173A2C', forest2: '#122F23', field: '#2A3A2E', field2: '#25394A', water: '#2B6A94', waterL: '#3A86B5', path: '#51667C', pathEdge: '#16222A', dim: 'rgba(0,0,0,.38)', txt: '#E9F0F8', txtHalo: '#0C1622' }
};

const P = {
  karte: '<path d="M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2z"/><path d="M9 4v14M15 6v14"/>',
  strecke: '<path d="M9 6h11M9 12h11M9 18h11"/><path d="M4 6h.01M4 12h.01M4 18h.01" stroke-width="3"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  ansitz: '<path d="M7 15a5 5 0 0110 0"/><path d="M12 4v3M4.5 8l2 2M19.5 8l-2 2M2 18h20M6 21h12"/>',
  ich: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.5 3.5-7 8-7s8 2.5 8 7"/>',
  layers: '<path d="M12 3l9 5-9 5-9-5z"/><path d="M3 13l9 5 9-5"/>',
  locate: '<circle cx="12" cy="12" r="4"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  compass: '<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5l-2 5-5 2 2-5z"/>',
  share: '<path d="M12 15V3M8 7l4-4 4 4"/><path d="M5 12v8h14v-8"/>',
  chev: '<path d="M6 9l6 6 6-6"/>', chevr: '<path d="M9 6l6 6-6 6"/>',
  close: '<path d="M6 6l12 12M18 6L6 18"/>', check: '<path d="M5 12l5 5 9-10"/>',
  eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
  target: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="2.5"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  tower: '<path d="M4 9l8-5 8 5"/><rect x="6" y="9" width="12" height="5"/><path d="M8 14l-2 7M16 14l2 7M12 14v7"/>',
  draw: '<path d="M5 17L7 6l11-2 2 11-9 5z"/><circle cx="5" cy="17" r="1.6"/><circle cx="7" cy="6" r="1.6"/><circle cx="18" cy="4" r="1.6"/><circle cx="20" cy="15" r="1.6"/>',
  camera: '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="4"/>',
  shield: '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M9 12l2 2 4-4"/>',
  pin: '<path d="M12 21s7-6 7-11a7 7 0 10-14 0c0 5 7 11 7 11z"/><circle cx="12" cy="10" r="2.5"/>',
  moon: '<path d="M20 14A8 8 0 1110 4a7 7 0 0010 10z"/>',
  wind: '<path d="M3 9h11a3 3 0 10-3-3M3 15h15a3 3 0 11-3 3M3 12h7"/>',
  tray: '<path d="M12 16V4M8 8l4-4 4 4M5 14v6h14v-6"/>',
  globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
  card: '<rect x="3" y="6" width="18" height="13" rx="2"/><path d="M3 10h18"/>',
  minus: '<path d="M5 12h14"/>', note: '<path d="M6 3h9l4 4v14H6z"/><path d="M9 12h7M9 16h7"/>',
  lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 018 0v3"/>',
  doc: '<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/>',
  table: '<rect x="3" y="5" width="18" height="14" rx="1"/><path d="M3 10h18M9 5v14"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/>'
};
const ic = (n, s = 24, c = 'currentColor', sw = 1.9) =>
  `<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="${c}" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round" style="flex:none">${P[n]}</svg>`;

function css(t) {
  return `
:root{--bg:${t.bg};--surf:${t.surf};--surf2:${t.surf2};--ink:${t.ink};--mut:${t.mut};--pri:${t.pri};--priInk:${t.priInk};--acc:${t.acc};--line:${t.line};--ok:${t.ok};--warn:${t.warn};--bad:${t.bad};--r:${t.r}px;--head:${t.head};--okBg:${t.okBg};--okTx:${t.okTx};--warnBg:${t.warnBg};--warnTx:${t.warnTx};--badBg:${t.badBg};--badTx:${t.badTx};--shadow:${t.shadow}}
*{box-sizing:border-box;margin:0;padding:0}
body{background:var(--bg);font-family:${t.body};color:var(--ink);-webkit-font-smoothing:antialiased}
.scr{position:relative;width:390px;height:844px;overflow:hidden;background:var(--bg);flex:none}
.abs{position:absolute}
.sb{position:absolute;top:0;left:0;right:0;height:47px;display:flex;justify-content:space-between;align-items:center;padding:6px 30px 0 34px;font-weight:700;font-size:15px;z-index:5}
.sb .i{display:flex;gap:6px;align-items:center}
.home{position:absolute;bottom:8px;left:128px;width:134px;height:5px;border-radius:3px;background:var(--ink);opacity:.8;z-index:30}
.card{background:var(--surf);border:1px solid var(--line);border-radius:var(--r)}
.chip{display:inline-flex;align-items:center;gap:6px;height:44px;padding:0 16px;border-radius:999px;border:1px solid var(--line);background:var(--surf);font-size:15px;font-weight:600;white-space:nowrap;color:var(--ink)}
.chip.sel{background:var(--pri);color:var(--priInk);border-color:var(--pri)}
.seg{display:flex;background:var(--surf2);border-radius:calc(var(--r) + 2px);padding:3px;min-height:50px}
.seg>div{flex:1;display:flex;align-items:center;justify-content:center;font-weight:600;font-size:15px;border-radius:var(--r);min-height:44px;color:var(--mut);text-align:center;line-height:1.1}
.seg>div.sel{background:var(--pri);color:var(--priInk)}
.lbl{font-size:12px;color:var(--mut);font-weight:600;letter-spacing:.03em;margin-bottom:5px}
.fld{min-height:48px;border-radius:var(--r);background:var(--surf);border:1px solid var(--line);display:flex;align-items:center;justify-content:space-between;gap:8px;padding:0 14px;font-size:16px;font-weight:600}
.pill{display:inline-flex;align-items:center;gap:5px;height:26px;padding:0 10px;border-radius:999px;font-size:12px;font-weight:700;white-space:nowrap}
.ok{background:var(--okBg);color:var(--okTx)}.warn{background:var(--warnBg);color:var(--warnTx)}.bad{background:var(--badBg);color:var(--badTx)}
.dot{width:12px;height:12px;border-radius:50%;flex:none}
.btn{display:flex;align-items:center;justify-content:center;gap:8px;height:54px;border-radius:calc(var(--r) + 2px);background:var(--pri);color:var(--priInk);font-weight:700;font-size:17px}
.btn.ghost{background:transparent;border:1.5px solid var(--line);color:var(--ink)}
.fab{position:absolute;width:48px;height:48px;border-radius:${t.id === 'b1' ? '50%' : '12px'};background:var(--surf);border:1px solid var(--line);box-shadow:var(--shadow);display:flex;align-items:center;justify-content:center;color:var(--ink);z-index:6}
.h1{font-family:var(--head);font-weight:700;font-size:${t.id === 'b1' ? '32px' : '30px'};letter-spacing:${t.id === 'b1' ? '-.01em' : '-.02em'}}
.muted{color:var(--mut)}
.scrim{position:absolute;inset:0;background:${t.scrim};z-index:20}
.row{display:flex;align-items:center}
`;
}

function page(t, title, w, inner, extra = '') {
  return `<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=${w}"><title>${title}</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?${t.fonts}&display=swap" rel="stylesheet">
<style>${css(t)}${extra}</style></head><body>${inner}</body></html>`;
}

const statusbar = () => `<div class="sb"><span>9:41</span><span class="i"><svg width="18" height="12" viewBox="0 0 18 12" fill="currentColor"><rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="2.5" width="3" height="9.5" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/></svg><svg width="26" height="12" viewBox="0 0 26 12"><rect x=".5" y=".5" width="22" height="11" rx="3.5" fill="none" stroke="currentColor" opacity=".6"/><rect x="2" y="2" width="17" height="8" rx="2" fill="currentColor"/><rect x="23.5" y="4" width="2" height="4" rx="1" fill="currentColor" opacity=".6"/></svg></span></div>`;

// ---------- Karte ----------
const SITZ = [
  { n: 'Eichenkanzel', x: 115, y: 235, st: 'ok' }, { n: 'Wiesenleiter', x: 255, y: 200, st: 'warn' },
  { n: 'Bachbock', x: 292, y: 340, st: 'bad' }, { n: 'Fichtenschirm', x: 170, y: 445, st: 'ok' }, { n: 'Erdsitz Hang', x: 105, y: 365, st: 'warn' }
];
const KILLS = [[150, 300], [275, 420], [210, 505]];
const SIGHT = [[210, 255], [325, 255], [85, 310], [240, 372]];
const BOUND = 'M45,150 L150,128 L335,140 L360,330 L330,520 L150,548 L35,430 Z';

function mapSVG(t, o = {}) {
  const m = t.map, vb = o.vb || [0, 0, 390, 844], sh = o.shift || [0, 0];
  const col = k => t[k];
  const glyph = (st) => (t.id === 'b1' && st !== 'warn') ? '#fff' : '#10201A';
  let s = `<svg width="${o.w || 390}" height="${o.h || 844}" viewBox="${vb.join(' ')}" preserveAspectRatio="xMidYMid slice" style="display:block"><g transform="translate(${sh[0]},${sh[1]})">`;
  s += `<rect x="-200" y="-200" width="800" height="1300" fill="${m.base}"/>`;
  const F1 = ['M-30,80 C60,40 140,70 170,130 C190,180 120,200 90,190 C40,180 20,230 -30,240Z', 'M300,60 C360,70 420,60 430,120 L430,300 C380,290 330,250 320,200 C310,150 280,100 300,60Z',
    'M-30,420 C40,400 100,430 130,480 C150,540 90,600 -30,610Z', 'M240,520 C300,490 360,520 430,500 L430,740 C360,760 280,720 250,650 C230,590 220,550 240,520Z', 'M140,650 C200,630 240,690 200,750 C160,800 80,780 100,710Z',
    'M-30,-60 L440,-60 L440,40 C300,20 180,40 -30,30Z', 'M-30,800 L440,780 L440,950 L-30,950Z'];
  F1.forEach((d, i) => s += `<path d="${d}" fill="${i % 2 ? m.forest2 : m.forest}"/>`);
  ['M175,92 L262,70 L278,152 L192,172Z', 'M200,330 L300,296 L332,398 L218,432Z', 'M178,468 L268,450 L290,545 L188,562Z', 'M-20,500 L40,490 L50,590 L-10,600Z'].forEach((d, i) => s += `<path d="${d}" fill="${i % 2 ? m.field2 : m.field}"/>`);
  ['M60,282 L150,262 L172,350 L82,372Z', 'M290,570 L370,552 L388,640 L300,660Z', 'M30,690 L110,670 L124,740 L40,760Z'].forEach(d => s += `<path d="${d}" fill="${m.field2}"/>`);
  const w1 = 'M-10,330 C60,310 100,360 170,350 S270,290 330,330 S400,400 430,380';
  s += `<path d="${w1}" fill="none" stroke="${m.water}" stroke-width="9" stroke-linecap="round"/><path d="${w1}" fill="none" stroke="${m.waterL}" stroke-width="3.5" stroke-linecap="round"/>`;
  ['M-10,470 C90,440 150,420 220,400 S340,430 430,410', 'M200,-10 C190,100 210,200 190,330 S200,500 230,700 L240,860'].forEach(d => s += `<path d="${d}" fill="none" stroke="${m.pathEdge}" stroke-width="7" stroke-linecap="round"/><path d="${d}" fill="none" stroke="${m.path}" stroke-width="4" stroke-linecap="round"/>`);
  s += `<path fill-rule="evenodd" fill="${m.dim}" d="M-300,-300H800V1300H-300Z ${BOUND}"/>`;
  s += `<path d="${BOUND}" fill="${t.pri}" fill-opacity=".07" stroke="${t.id === 'b1' ? t.pri : t.pri}" stroke-width="3.5" stroke-dasharray="11 6" stroke-linejoin="round"/>`;
  if (o.markers !== false) {
    if (o.sel) {
      const c = SITZ.find(z => z.n === o.sel);
      [50, 100, 150].forEach((r, i) => s += `<circle cx="${c.x}" cy="${c.y}" r="${r}" fill="none" stroke="${t.id === 'b1' ? '#2F5D46' : '#59E0C5'}" stroke-width="1.8" stroke-dasharray="5 5" opacity="${i < 2 ? .9 : .55}"/>`);
    }
    // loc
    KILLS.forEach(([x, y]) => s += `<g transform="translate(${x},${y})"><rect x="-10" y="-10" width="20" height="20" rx="4" transform="rotate(45)" fill="${t.kill}" stroke="${t.halo}" stroke-width="2.5"/><path d="M-4,-4L4,4M4,-4L-4,4" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/></g>`);
    SIGHT.forEach(([x, y]) => s += `<g transform="translate(${x},${y})"><circle r="11" fill="${t.sight}" stroke="${t.halo}" stroke-width="2.5"/><circle r="3.6" fill="#fff"/></g>`);
    s += `<g transform="translate(250,480)"><rect x="-12" y="-12" width="24" height="24" rx="7" fill="${t.fac}" stroke="${t.halo}" stroke-width="2.5"/><circle r="4" fill="${t.id === 'b1' ? '#fff' : '#10201A'}"/></g>`;
    SITZ.forEach(z => {
      const c = col(z.st);
      s += `<g transform="translate(${z.x},${z.y})">`;
      if (o.sel === z.n) s += `<circle r="25" fill="none" stroke="${t.pri}" stroke-width="3.5"/>`;
      s += `<g transform="rotate(45)"><path d="M0,-40 L10,-25 L4,-25 L4,-17 L-4,-17 L-4,-25 L-10,-25Z" fill="${c}" stroke="${t.halo}" stroke-width="2" stroke-linejoin="round"/></g>`;
      s += `<circle r="16" fill="${c}" stroke="${t.halo}" stroke-width="3"/><g transform="translate(-9,-9) scale(.75)" fill="none" stroke="${glyph(z.st)}" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">${P.tower}</g>`;
      if (o.labels !== false) s += `<text y="34" text-anchor="middle" font-size="12.5" font-weight="700" font-family="Arial,sans-serif" fill="${m.txt}" stroke="${m.txtHalo}" stroke-width="3.5" paint-order="stroke" stroke-linejoin="round">${z.n}</text>`;
      s += `</g>`;
    });
    if (o.loc !== false) s += `<g transform="translate(190,388)"><circle r="26" fill="#3B82F6" opacity=".18"/><circle r="9" fill="#3B82F6" stroke="#fff" stroke-width="3.5"/></g>`;
  }
  return s + '</g></svg>';
}

// ---------- Leiste ----------
function tabbar(t, active, open) {
  const items = [['karte', 'Karte'], ['strecke', 'Strecke'], ['plus', ''], ['ansitz', 'Ansitz'], ['ich', 'Ich']];
  const b1 = t.id === 'b1';
  let h = b1
    ? `<nav class="abs" style="left:0;right:0;bottom:0;height:84px;background:var(--surf);border-top:1px solid var(--line);display:grid;grid-template-columns:repeat(5,1fr);padding-top:6px;z-index:25">`
    : `<nav class="abs" style="left:14px;right:14px;bottom:24px;height:68px;background:var(--surf);border:1px solid var(--line);border-radius:24px;display:grid;grid-template-columns:repeat(5,1fr);align-items:center;box-shadow:var(--shadow);z-index:25">`;
  items.forEach(([k, l]) => {
    if (k === 'plus') {
      h += b1
        ? `<div style="display:flex;justify-content:center"><div style="width:58px;height:58px;border-radius:50%;background:${open ? t.ink : t.pri};color:${open ? t.surf : '#fff'};display:flex;align-items:center;justify-content:center;margin-top:-26px;box-shadow:0 4px 12px rgba(30,60,40,.4);border:4px solid var(--bg)">${ic(open ? 'close' : 'plus', 28, 'currentColor', 2.6)}</div></div>`
        : `<div style="display:flex;justify-content:center"><div style="width:52px;height:52px;border-radius:16px;background:${open ? t.ink : t.pri};color:${open ? t.bg : t.priInk};display:flex;align-items:center;justify-content:center">${ic(open ? 'close' : 'plus', 28, 'currentColor', 2.6)}</div></div>`;
    } else {
      const a = k === active && !open;
      const c = a ? t.pri : t.mut;
      h += `<div style="display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;height:56px;color:${b1 ? c : (a ? t.pri : t.mut)};font-size:12px;font-weight:${a ? 700 : 600}">${ic(k, 26, 'currentColor', a ? 2.3 : 1.8)}<span>${l}</span>${!b1 && a ? `<i style="position:absolute;margin-top:56px;width:5px;height:5px;border-radius:50%;background:${t.pri}"></i>` : ''}</div>`;
    }
  });
  return h + '</nav><div class="home"></div>';
}

function plusMenu(t, variant) {
  const it = [['target', 'Abschuss', 'Erlegtes Stück eintragen'], ['eye', 'Sichtung', 'Wild gesehen'], ['tower', 'Einrichtung', 'Hochsitz, Kirrung …'], ['draw', 'Revier zeichnen', 'Grenze setzen']];
  if (variant === 1) {
    let h = `<div class="scrim"></div><div class="abs" style="left:50px;right:50px;bottom:112px;display:flex;flex-direction:column;gap:10px;z-index:26">`;
    it.slice().reverse().forEach(([k, l, s], i) => h += `<div style="display:flex;align-items:center;gap:14px;height:62px;background:var(--surf);border-radius:31px;padding:0 22px 0 8px;box-shadow:var(--shadow);border:1px solid var(--line)"><div style="width:46px;height:46px;border-radius:50%;background:${i === 3 ? t.pri : t.surf2};color:${i === 3 ? '#fff' : t.pri};display:flex;align-items:center;justify-content:center">${ic(k, 24)}</div><div><div style="font-weight:700;font-size:17px">${l}</div><div class="muted" style="font-size:12.5px">${s}</div></div></div>`);
    return h + '</div>';
  }
  let h = `<div class="scrim"></div><div class="abs" style="left:14px;right:14px;bottom:104px;background:var(--surf);border:1px solid var(--line);border-radius:22px;padding:14px;z-index:26;box-shadow:var(--shadow)"><div class="muted" style="font-size:12px;font-weight:600;letter-spacing:.08em;margin:2px 4px 10px">NEU ANLEGEN</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">`;
  it.forEach(([k, l, s], i) => h += `<div style="height:104px;border-radius:14px;background:${i === 0 ? t.pri : t.surf2};color:${i === 0 ? t.priInk : t.ink};padding:14px;display:flex;flex-direction:column;justify-content:space-between">${ic(k, 28)}<div><div style="font-weight:700;font-size:16px">${l}</div><div style="font-size:12px;opacity:.8">${s}</div></div></div>`);
  return h + '</div></div>';
}

// ---------- Karte-Bildschirme ----------
function karte1(t, withMenu, noCard) {
  return `<div class="scr">${mapSVG(t, { sel: 'Eichenkanzel' })}${statusbar()}
<div class="abs row" style="top:52px;left:12px;right:12px;gap:8px;z-index:6">
 <div class="row" style="height:48px;padding:0 16px;border-radius:24px;background:var(--surf);box-shadow:var(--shadow);gap:8px;font-weight:700;font-size:16px;border:1px solid var(--line)">${ic('pin', 20, t.pri)}Revier Eichgrund${ic('chev', 18)}</div>
 <div style="flex:1"></div>
 <div class="fab" style="position:static;">${ic('layers', 24)}</div></div>
<div class="fab" style="right:12px;top:116px">${ic('locate', 24, '#3B82F6')}</div>
<div class="fab" style="right:12px;top:172px"><svg width="30" height="30" viewBox="0 0 30 30"><path d="M15 3l5 12h-10z" fill="${t.bad}"/><path d="M15 27l-5-12h10z" fill="${t.mut}"/><text x="15" y="12" font-size="0"> </text></svg></div>
<div class="abs" style="${noCard ? 'display:none;' : ''}left:12px;right:12px;bottom:96px;z-index:6;background:var(--surf);border-radius:22px;padding:14px 16px;box-shadow:0 -2px 22px rgba(30,40,30,.3);border:1px solid var(--line)">
 <div class="row" style="gap:12px"><div style="width:48px;height:48px;border-radius:14px;background:var(--okBg);display:flex;align-items:center;justify-content:center">${ic('tower', 28, t.okTx)}</div>
  <div style="flex:1"><div style="font-family:var(--head);font-weight:700;font-size:21px">Eichenkanzel</div><div class="muted" style="font-size:13px">Kanzel · geprüft 02.12.2026</div></div><span class="pill ok">${ic('check', 14, 'currentColor', 3)}Wind passt</span></div>
 <div class="row" style="gap:12px;margin-top:12px;padding:10px;border-radius:14px;background:var(--surf2)">
  <svg width="54" height="54" viewBox="0 0 54 54"><circle cx="27" cy="27" r="25" fill="${t.surf}" stroke="${t.line}" stroke-width="1.5"/><g transform="translate(27,27) rotate(45)"><path d="M0,-21 L8,-5 L2.5,-5 L2.5,13 L-2.5,13 L-2.5,-5 L-8,-5Z" fill="${t.ok}"/></g><text x="27" y="10" font-size="9" font-weight="700" text-anchor="middle" fill="${t.mut}" font-family="Arial">N</text></svg>
  <div style="font-size:14px;line-height:1.3"><b>Wind heute SW, 14 km/h</b><br><span class="muted">Dein Geruch zieht nach NO. Gute Seiten: W · SW · S</span></div></div>
 <div class="row" style="gap:8px;margin-top:12px"><span class="chip sel" style="padding:0 13px">100 m</span><span class="chip sel" style="padding:0 13px">200 m</span><span class="chip" style="padding:0 13px">300 m</span><div style="flex:1"></div><span class="chip" style="padding:0 13px">${ic('target', 18)}Abschuss</span></div>
 <div class="muted" style="font-size:12.5px;margin-top:10px">Zuletzt hier: Ricke 28.11. · 2 Stück Schwarzwild gesehen 08.12.</div></div>
${tabbar(t, 'karte', withMenu)}${withMenu ? plusMenu(t, 1) : ''}</div>`;
}

function karte2(t) {
  const tg = (l, on, i) => `<div class="row" style="height:44px;border-radius:10px;background:${on ? t.surf2 : 'transparent'};padding:0 10px;gap:8px;font-size:14px;font-weight:600;justify-content:space-between;border:1px solid ${on ? t.pri : t.line}"><span class="row" style="gap:8px">${i}${l}</span><span style="width:34px;height:20px;border-radius:10px;background:${on ? t.pri : t.line};position:relative"><i style="position:absolute;top:2px;${on ? 'right:2px' : 'left:2px'};width:16px;height:16px;border-radius:50%;background:${on ? t.priInk : '#9BADC4'}"></i></span></div>`;
  return `<div class="scr">${mapSVG(t, { shift: [0, 150], labels: true })}${statusbar()}
<div class="abs row" style="top:52px;left:12px;right:12px;gap:8px;z-index:6">
 <div class="row" style="height:48px;padding:0 14px;border-radius:12px;background:var(--surf);border:1px solid var(--line);gap:8px;font-weight:700;font-size:15px;flex:1">${ic('pin', 20, t.pri)}Eichgrund<span style="flex:1"></span>${ic('chev', 18, t.mut)}</div>
 <div class="row" style="height:48px;padding:0 12px;border-radius:12px;background:var(--surf);border:1px solid var(--line);gap:6px;font-weight:700;font-size:14px">${ic('wind', 20, t.pri)}SW 14</div>
 <div class="fab" style="position:static;background:${t.pri};color:${t.priInk};border-color:${t.pri}">${ic('layers', 24)}</div></div>
<div class="abs" style="top:106px;left:12px;right:12px;z-index:7;background:var(--surf);border:1px solid var(--line);border-radius:14px;padding:10px;box-shadow:var(--shadow)">
 <div class="seg" style="min-height:46px;margin-bottom:8px"><div>Standard</div><div class="sel">Hybrid</div><div>Satellit</div></div>
 <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">${tg('Sitze', true, ic('tower', 18))}${tg('Grenze', true, ic('draw', 18))}${tg('Abschüsse', true, ic('target', 18))}${tg('Sichtungen', false, ic('eye', 18))}</div></div>
<div class="fab" style="right:12px;top:318px">${ic('locate', 24, '#7DB1FF')}</div>
<div class="abs" style="left:12px;right:12px;bottom:104px;height:68px;z-index:6;background:var(--surf);border:1px solid var(--line);border-radius:14px;padding:0 14px;display:flex;align-items:center;gap:12px;box-shadow:var(--shadow)">
 <div style="flex:1"><div style="font-weight:700;font-size:16px">Heute 2 von 5 Sitzen gut</div><div class="muted" style="font-size:12.5px">Büchsenlicht bis 16:55 · Wind SW</div></div>
 <div class="row" style="gap:5px"><i class="dot" style="background:var(--ok)"></i><i class="dot" style="background:var(--ok)"></i><i class="dot" style="background:var(--warn)"></i><i class="dot" style="background:var(--warn)"></i><i class="dot" style="background:var(--bad)"></i></div>${ic('chevr', 20, t.mut)}</div>
${tabbar(t, 'karte')}</div>`;
}

// ---------- Kopfzeile ----------
function header(t, title, right, sub) {
  if (t.id === 'b1') return `<div class="abs" style="top:47px;left:0;right:0;padding:8px 20px 10px;display:flex;align-items:center;justify-content:space-between"><div><div class="h1">${title}</div>${sub ? `<div class="muted" style="font-size:14px;margin-top:1px">${sub}</div>` : ''}</div>${right || ''}</div>`;
  return `<div class="abs" style="top:47px;left:0;right:0;padding:8px 16px 10px;display:flex;align-items:flex-end;justify-content:space-between"><div><div class="muted" style="font-size:12px;font-weight:700;letter-spacing:.1em">${sub || ''}</div><div class="h1" style="margin-top:2px">${title}</div></div>${right || ''}</div>`;
}
const reviersw = (t) => `<div class="row" style="height:44px;padding:0 14px;border-radius:${t.id === 'b1' ? '22px' : '10px'};background:var(--surf);border:1px solid var(--line);gap:6px;font-weight:700;font-size:14px">${ic('pin', 18, t.pri)}Eichgrund${ic('chev', 16)}</div>`;

// ---------- Abschuss ----------
function abschuss1(t) {
  const f = (l, c) => `<div style="flex:1"><div class="lbl">${l}</div>${c}</div>`;
  const chips = ['Rehwild', 'Schwarzwild', 'Fuchs', 'Rotwild', 'Dachs'];
  return `<div class="scr">${statusbar()}
<div class="abs row" style="top:47px;left:0;right:0;height:56px;padding:0 16px;justify-content:space-between"><div class="row" style="height:44px;font-weight:600;color:var(--mut);font-size:16px">Abbrechen</div><div style="font-family:var(--head);font-weight:700;font-size:19px">Abschuss eintragen</div><div style="width:76px"></div></div>
<div class="abs" style="top:100px;left:16px;right:16px;display:flex;flex-direction:column;gap:8px">
 ${f('WILDART', `<div class="row" style="gap:8px;margin-right:-16px;overflow:hidden">${chips.map((c, i) => `<span class="chip ${i === 0 ? 'sel' : ''}">${c}</span>`).join('')}</div>`)}
 <div class="row" style="gap:12px">${f('GESCHLECHT', '<div class="seg"><div class="sel">Männlich</div><div>Weiblich</div></div>')}</div>
 ${f('ALTERSKLASSE (REHWILD)', '<div class="seg"><div>Kitz</div><div>Jährling</div><div class="sel">Ab 2 Jahre</div></div>')}
 <div class="row" style="gap:12px">${f('GEWICHT AUFGEBROCHEN', `<div class="fld"><span style="width:34px;height:34px;border-radius:50%;background:var(--surf2);display:flex;align-items:center;justify-content:center">${ic('minus', 16)}</span>17,5 kg<span style="width:34px;height:34px;border-radius:50%;background:var(--surf2);display:flex;align-items:center;justify-content:center">${ic('plus', 16)}</span></div>`)}</div>
 <div class="row" style="gap:12px">${f('DATUM', '<div class="fld">14.12.2026</div>')}${f('UHRZEIT', '<div class="fld">06:42</div>')}</div>
 ${f('ORT UND SITZ', `<div class="row card" style="padding:8px;gap:12px;overflow:hidden"><div style="width:96px;height:70px;border-radius:10px;overflow:hidden;position:relative">${mapSVG(t, { w: 96, h: 70, vb: [40, 170, 150, 110], labels: false, loc: false, sel: null })}</div><div style="flex:1"><div style="font-weight:700;font-size:16px">Eichenkanzel</div><div class="muted" style="font-size:13px">Standort übernommen<br>Tippen, um zu ändern</div></div>${ic('chevr', 20, t.mut)}</div>`)}
 ${f('JAGDART', '<div class="seg"><div class="sel">Ansitz</div><div>Pirsch</div><div>Drückjagd</div></div>')}
 <div class="row" style="gap:12px">${f('FOTO (NUR AUF DEM GERÄT)', `<div class="fld" style="color:var(--mut);justify-content:flex-start">${ic('camera', 22)}Foto hinzufügen</div>`)}${f('NOTIZ', '<div class="fld" style="color:var(--mut);font-weight:400">Optional …</div>')}</div>
</div>
<div class="abs" style="left:16px;right:16px;bottom:26px"><div class="btn" style="height:50px">${ic('check', 22, 'currentColor', 2.8)}Abschuss speichern</div></div><div class="home"></div></div>`;
}

function abschuss2(t) {
  const g = (l, v, ico) => `<div><div class="lbl">${l}</div><div class="fld"><span>${v}</span>${ico ? ic(ico, 18, t.mut) : ''}</div></div>`;
  const w = [['Reh', 1], ['Sau', 0], ['Fuchs', 0], ['Rot', 0], ['Dam', 0], ['Mehr', 0]];
  return `<div class="scr"><div class="abs" style="left:0;right:0;top:0;height:230px">${mapSVG(t, { w: 390, h: 230, vb: [0, 120, 390, 230], markers: true, labels: false, loc: false, shift: [0, 0] })}</div>${statusbar()}
<div class="fab" style="left:12px;top:54px;width:44px;height:44px">${ic('close', 22)}</div>
<div class="abs row" style="top:54px;right:12px;height:44px;padding:0 14px;border-radius:12px;background:var(--surf);border:1px solid var(--line);gap:8px;font-weight:700;font-size:14px;z-index:6">${ic('locate', 18, '#7DB1FF')}GPS · 6 m</div>
<div class="abs" style="top:215px;left:0;right:0;bottom:0;background:var(--bg);border-radius:24px 24px 0 0;border-top:1px solid var(--line);padding:12px 16px 0;box-shadow:0 -10px 30px rgba(0,0,0,.4)">
 <div style="width:40px;height:5px;border-radius:3px;background:var(--line);margin:0 auto 10px"></div>
 <div class="row" style="justify-content:space-between;margin-bottom:12px"><div class="h1" style="font-size:24px">Abschuss</div><span class="pill ok" style="background:var(--surf2);color:var(--mut)">Do 14.12. · 06:42</span></div>
 <div class="lbl">WILDART</div>
 <div style="display:grid;grid-template-columns:repeat(6,1fr);gap:6px;margin-bottom:12px">${w.map(([n, s]) => `<div style="height:56px;border-radius:10px;background:${s ? t.pri : t.surf};color:${s ? t.priInk : t.ink};border:1px solid ${s ? t.pri : t.line};display:flex;align-items:center;justify-content:center;font-weight:700;font-size:13px">${n}</div>`).join('')}</div>
 <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px 12px">
  ${g('GESCHLECHT', 'Weiblich', 'chev')}${g('ALTERSKLASSE', 'Ab 2 Jahre', 'chev')}
  ${g('GEWICHT (KG, OPTIONAL)', '19,5', 'minus')}${g('JAGDART', 'Ansitz', 'chev')}
  ${g('SITZ', 'Eichenkanzel', 'chev')}${g('FOTO (NUR LOKAL)', '<span style="color:var(--mut)">Hinzufügen</span>', 'camera')}
 </div>
 <div style="margin-top:10px"><div class="lbl">NOTIZ</div><div class="fld" style="color:var(--mut);font-weight:400">Optional …</div></div>
 <div class="btn" style="margin-top:14px;height:56px;border-radius:12px">Speichern</div></div><div class="home"></div></div>`;
}

// ---------- Strecke ----------
const LIST = [
  ['Dezember 2026', [['12', 'Überläufer', 'weiblich · 38 kg', 'Drückjagd', 'Bachbock'], ['07', 'Fuchs', 'Rüde · 6,2 kg', 'Ansitz', 'Wiesenleiter']]],
  ['November 2026', [['28', 'Ricke', 'ab 2 Jahre · 19,5 kg', 'Ansitz', 'Eichenkanzel'], ['19', 'Kitz', 'weiblich · 9,8 kg', 'Pirsch', 'Fichtenschirm']]],
  ['Oktober 2026', [['12', 'Rehbock', 'Jährling · 14,8 kg', 'Pirsch', 'ohne Sitz']]]
];
function strecke1(t, withMenu) {
  const rows = LIST.map(([m, r]) => `<div class="muted" style="font-size:12.5px;font-weight:700;letter-spacing:.06em;margin:12px 0 6px">${m.toUpperCase()}</div>` + r.map(x => `<div class="row" style="height:64px;gap:12px;padding:0 12px;background:var(--surf);border:1px solid var(--line);border-radius:14px;margin-bottom:6px"><div style="width:44px;text-align:center;font-family:var(--head);font-weight:700;font-size:22px;line-height:1">${x[0]}<div class="muted" style="font-size:11px;font-family:inherit;font-weight:600;margin-top:2px">${m.slice(0, 3)}.</div></div><div style="flex:1"><div style="font-weight:700;font-size:16px">${x[1]} <span style="font-weight:400;font-size:14px" class="muted">· ${x[2]}</span></div><div class="muted" style="font-size:13px">${x[4]}</div></div><span class="pill" style="background:var(--surf2);color:var(--mut)">${x[3]}</span></div>`).join('')).join('');
  return `<div class="scr">${statusbar()}${header(t, 'Strecke', reviersw(t), 'Jagdjahr 2026/27 (1.4. bis 31.3.)')}
<div class="abs" style="top:128px;left:16px;right:16px">
 <div class="seg"><div class="sel">Abschüsse · 14</div><div>Sichtungen · 37</div></div>
 <div class="row card" style="margin-top:12px;padding:14px;gap:14px"><div><div style="font-family:var(--head);font-weight:700;font-size:44px;line-height:1;color:var(--pri)">14</div><div class="muted" style="font-size:13px;font-weight:600">Stück</div></div><div style="flex:1;display:flex;flex-direction:column;gap:6px">${[['Rehwild', 8, 100], ['Schwarzwild', 3, 38], ['Fuchs', 3, 38]].map(([n, c, p]) => `<div class="row" style="gap:8px;font-size:13px;font-weight:600"><span style="width:84px">${n}</span><div style="flex:1;height:9px;border-radius:5px;background:var(--surf2)"><div style="width:${p}%;height:100%;border-radius:5px;background:var(--pri)"></div></div><b style="width:16px;text-align:right">${c}</b></div>`).join('')}</div></div>
 <div class="row" style="gap:8px;margin-top:12px"><span class="chip">Alle Wildarten${ic('chev', 16)}</span><span class="chip">Eichgrund${ic('chev', 16)}</span></div>
 <div style="margin-top:2px">${rows}</div></div>
<div class="abs" style="left:0;right:0;bottom:84px;height:76px;background:linear-gradient(to bottom,transparent,var(--bg) 30%)"></div><div class="abs" style="left:16px;right:16px;bottom:96px"><div class="btn" style="box-shadow:var(--shadow)">${ic('share', 22)}Streckenliste teilen</div></div>
${tabbar(t, 'strecke', withMenu)}${withMenu ? plusMenu(t, 1) : ''}</div>`;
}

function streckeBody2(t) {
  const rows = LIST.slice(0, 2).map(([m, r]) => `<div class="muted" style="font-size:12px;font-weight:700;letter-spacing:.1em;margin:10px 0 4px">${m.toUpperCase()}</div>` + r.map(x => `<div class="row" style="height:56px;gap:12px;border-bottom:1px solid var(--line)"><div style="width:30px;font-weight:700;font-size:18px">${x[0]}</div><div style="flex:1"><div style="font-weight:700;font-size:15.5px">${x[1]} <span class="muted" style="font-weight:500;font-size:13.5px">${x[2]}</span></div><div class="muted" style="font-size:12.5px">${x[3]} · ${x[4]}</div></div>${ic('chevr', 18, t.mut)}</div>`).join('')).join('');
  return `${statusbar()}${header(t, 'Strecke', reviersw(t), 'JAGDJAHR 2026/27')}
<div class="abs" style="top:128px;left:16px;right:16px">
 <div class="seg"><div class="sel">Abschüsse</div><div>Sichtungen</div></div>
 <div style="display:grid;grid-template-columns:1fr 1fr 1fr 1fr;gap:8px;margin-top:12px">${[['14', 'Stück'], ['8', 'Rehwild'], ['3', 'Sauen'], ['3', 'Füchse']].map(([n, l], i) => `<div style="border-radius:10px;padding:10px 4px;text-align:center;background:${i === 0 ? t.pri : t.surf};color:${i === 0 ? t.priInk : t.ink};border:1px solid ${i === 0 ? t.pri : t.line}"><div style="font-weight:700;font-size:26px;line-height:1">${n}</div><div style="font-size:12px;font-weight:600;opacity:.85;margin-top:3px">${l}</div></div>`).join('')}</div>
 <div class="row" style="gap:8px;margin-top:12px"><span class="chip" style="border-radius:10px">Wildart${ic('chev', 16)}</span><span class="chip" style="border-radius:10px">Revier${ic('chev', 16)}</span><div style="flex:1"></div><span class="chip" style="border-radius:10px;border-color:${t.pri};color:${t.pri}">${ic('share', 18)}Teilen</span></div>
 ${rows}</div>`;
}
function strecke2(t, withMenu) {
  return `<div class="scr">${streckeBody2(t)}${tabbar(t, 'strecke', withMenu)}${withMenu ? plusMenu(t, 2) : ''}</div>`;
}
function streckeShare(t) {
  return `<div class="scr">${streckeBody2(t)}${tabbar(t, 'strecke')}<div class="scrim" style="z-index:28"></div>
<div class="abs" style="left:0;right:0;bottom:0;z-index:29;background:var(--surf);border-radius:24px 24px 0 0;border-top:1px solid var(--line);padding:12px 16px 34px">
 <div style="width:40px;height:5px;border-radius:3px;background:var(--line);margin:0 auto 12px"></div>
 <div class="h1" style="font-size:22px">Streckenliste teilen</div><div class="muted" style="font-size:14px;margin:2px 0 12px">Jagdjahr 2026/27 · 14 Stück, nach Wildart, Geschlecht und Alter</div>
 <div class="row" style="height:64px;gap:12px;padding:0 12px;border-radius:12px;background:var(--surf2);margin-bottom:8px"><div style="width:44px;height:44px;border-radius:10px;background:var(--pri);color:var(--priInk);display:flex;align-items:center;justify-content:center">${ic('doc', 24)}</div><div style="flex:1"><div style="font-weight:700;font-size:16px">Als Text</div><div class="muted" style="font-size:12.5px">Zum Einfügen in Mail oder Nachricht</div></div>${ic('chevr', 20, t.mut)}</div>
 <div class="row" style="height:64px;gap:12px;padding:0 12px;border-radius:12px;background:var(--surf2);margin-bottom:12px"><div style="width:44px;height:44px;border-radius:10px;background:var(--bg);color:var(--ink);display:flex;align-items:center;justify-content:center;border:1px solid var(--line)">${ic('table', 24)}</div><div style="flex:1"><div style="font-weight:700;font-size:16px">Als Tabelle (CSV)</div><div class="muted" style="font-size:12.5px">Für Excel und Numbers</div></div><span class="pill" style="background:${t.pri};color:${t.priInk}">${ic('lock', 13, 'currentColor', 2.5)}Premium</span></div>
 <div class="muted" style="font-size:12.5px;line-height:1.4">Das ist eine Vorlage für die amtliche Meldung. Die App meldet nichts an Behörden. Bitte selbst melden.</div></div></div>`;
}

// ---------- Ansitz ----------
const SUNARC = (t, w, h) => {
  const X = hh => 10 + (hh - 6) / 14 * (w - 20);
  const sr = 8.22, ss = 16.33, now = 14.17;
  const bx = hh => { const u = (hh - sr) / (ss - sr); return [X(hh), h - 14 - Math.sin(Math.PI * u) * (h - 40)]; };
  let pth = ''; for (let i = 0; i <= 40; i++) { const hh = sr + (ss - sr) * i / 40; const [x, y] = bx(hh); pth += (i ? 'L' : 'M') + x.toFixed(1) + ',' + y.toFixed(1); }
  const [nx, ny] = bx(now);
  return `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><line x1="0" y1="${h - 14}" x2="${w}" y2="${h - 14}" stroke="${t.line}" stroke-width="2"/><line x1="${X(7.63)}" y1="${h - 14}" x2="${X(16.92)}" y2="${h - 14}" stroke="${t.pri}" stroke-width="6" stroke-linecap="round"/><path d="${pth}" fill="none" stroke="${t.warn}" stroke-width="3" stroke-dasharray="1 0"/><circle cx="${nx}" cy="${ny}" r="9" fill="${t.warn}" stroke="${t.halo}" stroke-width="3"/></svg>`;
};
const COMPASS = (t, s) => `<svg width="${s}" height="${s}" viewBox="0 0 80 80"><circle cx="40" cy="40" r="37" fill="${t.surf2}" stroke="${t.line}" stroke-width="1.5"/><g font-family="Arial" font-size="11" font-weight="700" fill="${t.mut}" text-anchor="middle"><text x="40" y="14">N</text><text x="68" y="44">O</text><text x="40" y="74">S</text><text x="12" y="44">W</text></g><g transform="translate(40,40) rotate(45)"><path d="M0,-23 L9,-6 L3,-6 L3,17 L-3,17 L-3,-6 L-9,-6Z" fill="${t.pri}"/></g></svg>`;

const SITZL = [['Eichenkanzel', 'ok', 'Gut. Wind SW passt (W · SW · S)'], ['Fichtenschirm', 'ok', 'Gut. Wind passt (SW · S)'], ['Wiesenleiter', 'warn', 'Knapp. Böen bis 24 km/h'], ['Erdsitz Hang', 'warn', 'Knapp. Braucht W oder NW'], ['Bachbock', 'bad', 'Nicht heute. Braucht Wind aus N']];
const stLbl = { ok: 'Gut', warn: 'Knapp', bad: 'Nicht heute' };
const JZ = [['Schwarzwild', 'offen'], ['Fuchs', 'offen'], ['Ricke, Schmalreh, Kitz', 'bis 31.01.'], ['Rehbock', 'zu']];

function ansitz1(t) {
  const sitz = SITZL.slice(0, 4).map(([n, s, d]) => `<div class="row" style="height:50px;gap:12px;padding:0 12px;border-bottom:1px solid var(--line)"><i class="dot" style="background:var(--${s});width:18px;height:18px"></i><div style="flex:1"><div style="font-weight:700;font-size:15.5px">${n}</div><div class="muted" style="font-size:12.5px">${d}</div></div><span class="pill ${s}">${stLbl[s]}</span></div>`).join('');
  return `<div class="scr">${statusbar()}${header(t, 'Ansitz', `<div class="pill" style="background:var(--surf2);color:var(--ink);height:32px;font-size:13px">Mo 14.12.2026</div>`, null)}
<div class="abs" style="top:104px;left:16px;right:16px">
 <div class="card" style="padding:12px 14px 8px"><div class="row" style="justify-content:space-between"><div><div class="lbl" style="margin:0">BÜCHSENLICHT</div><div style="font-family:var(--head);font-weight:700;font-size:24px">07:38 – 16:55</div></div><div style="text-align:right;font-size:13px" class="muted">Aufgang <b style="color:var(--ink)">08:13</b><br>Untergang <b style="color:var(--ink)">16:20</b></div></div><div style="margin-top:4px">${SUNARC(t, 340, 54)}</div></div>
 <div class="row" style="gap:10px;margin-top:10px">
  <div class="card row" style="flex:1;padding:10px;gap:10px;align-items:center">${COMPASS(t, 66)}<div style="font-size:13px;line-height:1.3"><b style="font-size:15px">Wind SW</b><br>14 km/h<br><span class="muted">Böen 24</span></div></div>
  <div class="card row" style="flex:1;padding:10px;gap:10px;align-items:center"><div style="width:50px;height:50px;border-radius:50%;background:var(--surf2);display:flex;align-items:center;justify-content:center">${ic('moon', 28, t.pri)}</div><div style="font-size:13px;line-height:1.3"><b style="font-size:15px">Zunehmend</b><br>24 % hell<br><span class="muted">Auf 10:05</span></div></div></div>
 <div class="row" style="justify-content:space-between;margin:8px 2px 5px"><div style="font-family:var(--head);font-weight:700;font-size:19px">Welcher Sitz passt heute?</div></div>
 <div class="card" style="overflow:hidden">${sitz}</div>
 <div class="card" style="margin-top:10px;padding:10px 12px"><div class="row" style="justify-content:space-between"><b style="font-size:15px">Jagdzeiten heute · Niedersachsen</b></div><div class="row" style="flex-wrap:wrap;gap:6px;margin-top:8px">${JZ.map(([n, s]) => `<span class="pill ${s === 'zu' ? 'bad' : 'ok'}" style="height:28px">${n} · ${s}</span>`).join('')}</div><div class="muted" style="font-size:11.5px;margin-top:6px">Geprüft 01.12.2026, ohne Gewähr, Landesrecht geht vor.</div></div>
</div>${tabbar(t, 'ansitz')}</div>`;
}

function ansitz2(t) {
  const X = hh => hh / 24 * 342;
  const day = `<svg width="342" height="60" viewBox="0 0 342 60"><rect y="14" width="342" height="22" rx="6" fill="#0A1018"/><rect x="${X(7.63)}" y="14" width="${X(8.22) - X(7.63)}" height="22" fill="#2F4F7F"/><rect x="${X(8.22)}" y="14" width="${X(16.33) - X(8.22)}" height="22" fill="#E8C86A"/><rect x="${X(16.33)}" y="14" width="${X(16.92) - X(16.33)}" height="22" fill="#2F4F7F"/><rect x="${X(7.63)}" y="12" width="${X(16.92) - X(7.63)}" height="26" rx="6" fill="none" stroke="${t.pri}" stroke-width="3"/><line x1="${X(14.17)}" y1="6" x2="${X(14.17)}" y2="44" stroke="#fff" stroke-width="3"/><g font-family="Space Grotesk,Arial" font-size="11" font-weight="600" fill="${t.mut}" text-anchor="middle"><text x="${X(0)+8}" y="56">0</text><text x="${X(6)}" y="56">6</text><text x="${X(12)}" y="56">12</text><text x="${X(18)}" y="56">18</text><text x="${X(24)-8}" y="56">24</text></g></svg>`;
  const sitz = SITZL.map(([n, s, d]) => `<div class="row" style="height:46px;gap:10px;padding:0 12px;border-radius:10px;background:var(--surf);border:1px solid var(--line);border-left:6px solid var(--${s});margin-bottom:6px"><div style="flex:1;font-weight:700;font-size:15.5px">${n}</div><span class="pill ${s}">${stLbl[s]}</span></div>`).join('');
  return `<div class="scr">${statusbar()}${header(t, 'Ansitz heute', '', 'MO 14.12.2026 · EICHGRUND')}
<div class="abs" style="top:112px;left:16px;right:16px">
 <div class="row" style="justify-content:space-between;margin-bottom:6px"><div style="font-weight:700;font-size:17px">Welcher Sitz passt heute?</div><span class="muted" style="font-size:13px">Wind SW 14</span></div>
 ${sitz}
 <div class="card" style="padding:12px 14px;margin-top:10px"><div class="row" style="justify-content:space-between"><b style="font-size:15px">Büchsenlicht 07:38 – 16:55</b><span class="muted" style="font-size:12.5px">jetzt 14:10</span></div>${day}</div>
 <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin-top:8px">
  <div class="card" style="padding:10px"><div class="row" style="gap:6px;color:var(--warn)">${ic('sun', 20)}</div><div style="font-weight:700;font-size:15px;margin-top:4px">08:13</div><div class="muted" style="font-size:12px">Aufgang</div><div style="font-weight:700;font-size:15px;margin-top:2px">16:20</div><div class="muted" style="font-size:12px">Untergang</div></div>
  <div class="card" style="padding:10px"><div style="color:var(--acc)">${ic('moon', 20)}</div><div style="font-weight:700;font-size:15px;margin-top:4px">24 %</div><div class="muted" style="font-size:12px">zunehmend</div><div style="font-weight:700;font-size:15px;margin-top:2px">10:05</div><div class="muted" style="font-size:12px">Aufgang</div></div>
  <div class="card" style="padding:10px;display:flex;flex-direction:column;align-items:center">${COMPASS(t, 62)}<div style="font-weight:700;font-size:13px;margin-top:2px">SW 14 km/h</div></div></div>
 <div class="card" style="padding:10px 12px;margin-top:8px"><div class="row" style="justify-content:space-between"><b style="font-size:14px">Offen heute · Niedersachsen</b><span class="muted" style="font-size:11.5px">geprüft 01.12.</span></div><div style="font-size:13.5px;margin-top:4px;line-height:1.4">Schwarzwild, Fuchs, Ricke, Schmalreh, Kitz <span class="muted">(bis 31.01.)</span>. <span style="color:${t.badTx}">Rehbock zu.</span></div></div>
</div>${tabbar(t, 'ansitz')}</div>`;
}

// ---------- Ich ----------
function ich1(t) {
  const li = (ico, ti, su, right) => `<div class="row" style="min-height:58px;gap:12px;padding:8px 14px;border-bottom:1px solid var(--line)"><div style="width:36px;height:36px;border-radius:50%;background:var(--surf2);display:flex;align-items:center;justify-content:center;color:var(--pri)">${ic(ico, 20)}</div><div style="flex:1"><div style="font-weight:700;font-size:15.5px">${ti}</div>${su ? `<div class="muted" style="font-size:12.5px">${su}</div>` : ''}</div>${right || ic('chevr', 18, t.mut)}</div>`;
  return `<div class="scr">${statusbar()}${header(t, 'Ich', '', null)}
<div class="abs" style="top:104px;left:16px;right:16px">
 <div class="lbl" style="margin-left:4px">MEINE REVIERE</div>
 <div class="card" style="overflow:hidden">${li('pin', 'Eichgrund', '142 ha · 11 Einrichtungen', `<span class="pill ok">aktiv</span>`)}${li('pin', 'Bachtal (Begehungsschein)', '64 ha · 4 Einrichtungen')}${li('draw', 'Revier zeichnen', '')}</div>
 <div class="lbl" style="margin:12px 0 5px 4px">JAGD</div>
 <div class="card" style="overflow:hidden">${li('globe', 'Region', 'Niedersachsen · Jagdzeiten geprüft 01.12.2026')}${li('tower', 'Einrichtungsarten', '13 Arten, z. B. Kanzel, Kirrung')}${li('tray', 'Daten sichern und teilen', 'Sicherung als Datei, nur von dir')}</div>
 <div class="lbl" style="margin:12px 0 5px 4px">ABO</div>
 <div class="card" style="padding:12px 14px"><div class="row" style="justify-content:space-between"><div><b style="font-size:16px">Premium · 22,99 €/Jahr</b><div class="muted" style="font-size:12.5px">Verlängert sich am 08.03.2027</div></div><span class="pill ok">aktiv</span></div>
  <div class="row" style="gap:8px;margin-top:10px"><div class="btn ghost" style="flex:1;height:46px;font-size:15px">Abo verwalten</div><div class="btn ghost" style="flex:1;height:46px;font-size:15px;color:${t.badTx}">Kündigen</div></div></div>
 <div class="card row" style="margin-top:12px;padding:12px 14px;gap:12px"><div style="color:var(--pri)">${ic('shield', 28)}</div><div style="flex:1"><b style="font-size:15px">Datenschutz</b><div class="muted" style="font-size:12.5px">Alles liegt nur auf diesem iPhone. Kein Konto.</div></div>${ic('chevr', 18, t.mut)}</div>
</div>${tabbar(t, 'ich')}</div>`;
}

function ich2(t) {
  const li = (ico, ti, su) => `<div class="row" style="min-height:58px;gap:12px;padding:6px 0;border-bottom:1px solid var(--line)"><div style="color:var(--pri)">${ic(ico, 22)}</div><div style="flex:1"><div style="font-weight:700;font-size:15.5px">${ti}</div>${su ? `<div class="muted" style="font-size:12.5px">${su}</div>` : ''}</div>${ic('chevr', 18, t.mut)}</div>`;
  return `<div class="scr">${statusbar()}${header(t, 'Ich', '', 'EINSTELLUNGEN')}
<div class="abs" style="top:116px;left:16px;right:16px">
 <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px">${[['2', 'Reviere'], ['15', 'Einrichtungen'], ['51', 'Einträge']].map(([n, l]) => `<div style="border-radius:10px;background:var(--surf);border:1px solid var(--line);padding:10px 4px;text-align:center"><div style="font-size:28px;font-weight:700;color:var(--pri);line-height:1">${n}</div><div class="muted" style="font-size:12px;font-weight:600;margin-top:3px">${l}</div></div>`).join('')}</div>
 <div class="row" style="justify-content:space-between;margin:14px 0 6px"><b style="font-size:16px">Reviere</b><span style="color:var(--pri);font-size:14px;font-weight:700">+ Revier zeichnen</span></div>
 <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px"><div class="card" style="padding:10px;border-color:${t.pri}"><div style="height:46px;border-radius:8px;overflow:hidden;position:relative">${mapSVG(t, { w: 150, h: 46, vb: [40, 190, 320, 100], markers: false })}</div><div style="font-weight:700;margin-top:6px">Eichgrund</div><div class="muted" style="font-size:12px">142 ha · aktiv</div></div><div class="card" style="padding:10px"><div style="height:46px;border-radius:8px;overflow:hidden">${mapSVG(t, { w: 150, h: 46, vb: [0, 520, 320, 100], markers: false })}</div><div style="font-weight:700;margin-top:6px">Bachtal</div><div class="muted" style="font-size:12px">64 ha · Begehungsschein</div></div></div>
 <div style="margin-top:10px">${li('globe', 'Region', 'Niedersachsen · Jagdzeiten geprüft 01.12.')}${li('tray', 'Daten sichern', 'Als Datei auf dem Gerät oder per Teilen')}</div>
 <div class="card" style="padding:12px 14px;margin-top:12px;background:linear-gradient(135deg,var(--surf2),var(--surf))"><div class="row" style="justify-content:space-between"><b style="font-size:16px">Premium</b><span class="pill ok">aktiv</span></div><div style="font-size:14px;margin-top:2px">22,99 € im Jahr · nächste Zahlung 08.03.2027</div><div class="row" style="gap:8px;margin-top:10px"><div class="btn" style="flex:1;height:46px;font-size:15px;border-radius:10px">Abo verwalten</div><div class="btn ghost" style="flex:1;height:46px;font-size:15px;border-radius:10px">Kündigen</div></div><div class="muted" style="font-size:12px;margin-top:6px">Kündigen jederzeit in den Apple-Einstellungen.</div></div>
 <div class="row" style="gap:12px;margin-top:10px;padding:10px 0"><div style="color:var(--pri)">${ic('shield', 26)}</div><div style="flex:1"><b style="font-size:15px">Datenschutz</b><div class="muted" style="font-size:12.5px">Alle Daten nur auf diesem iPhone. Kein Konto, keine Analyse.</div></div>${ic('chevr', 18, t.mut)}</div>
</div>${tabbar(t, 'ich')}</div>`;
}

// ---------- Leiste ----------
const leiste1 = t => karte1(t, true, true);   // B1: Plus-Menü als Liste über der Karte
const leiste2 = t => strecke2(t, true); // B2: Plus-Menü als Kacheln über der Strecke

// ---------- Gesamt ----------
function gesamt(t, screens, title) {
  const inner = `<div style="width:1200px;height:844px;display:flex;justify-content:space-between;background:${t.id === 'b1' ? '#D9D2BC' : '#050B13'}">${screens.map(s => `<div style="outline:1px solid ${t.line}">${s}</div>`).join('')}</div>`;
  return page(t, title, 1200, inner);
}

const one = (t, name, scr) => fs.writeFileSync(OUT + name + '.html', page(t, name.replace('-', ' '), 390, scr));
one(T1, 'Karte-B1', karte1(T1)); one(T2, 'Karte-B2', karte2(T2));
one(T1, 'Abschuss-B1', abschuss1(T1)); one(T2, 'Abschuss-B2', abschuss2(T2));
one(T1, 'Leiste-B1', leiste1(T1)); one(T2, 'Leiste-B2', leiste2(T2));
one(T1, 'Strecke-B1', strecke1(T1)); one(T2, 'Strecke-B2', streckeShare(T2));
one(T1, 'Ansitz-B1', ansitz1(T1)); one(T2, 'Ansitz-B2', ansitz2(T2));
one(T1, 'Ich-B1', ich1(T1)); one(T2, 'Ich-B2', ich2(T2));
fs.writeFileSync(OUT + 'Gesamtbild-B1.html', gesamt(T1, [karte1(T1), ansitz1(T1), strecke1(T1)], 'Gesamtbild B1'));
fs.writeFileSync(OUT + 'Gesamtbild-B2.html', gesamt(T2, [karte2(T2), abschuss2(T2), ansitz2(T2)], 'Gesamtbild B2'));
console.log('ok');
