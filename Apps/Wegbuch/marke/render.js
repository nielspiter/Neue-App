// Rendert die Claude-Symbole: je Symbol PNG 1024 + 60-px-Probe (hell/dunkel), Vergleichsbogen, Startbildschirm-Probe.
// Aufruf: node Apps/Wegbuch/marke/render.js
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const dir = __dirname, out = path.join(dir, 'bilder');
const NAME = 'Kilovia';
const svg = f => fs.readFileSync(path.join(dir, f), 'utf8');
const uri = f => 'data:image/svg+xml;base64,' + Buffer.from(svg(f)).toString('base64');
const ids = [1, 2, 3];
// 11 neutrale Platzhalter (flach, gedeckte Farben, einfache Formen)
const ph = [
  ['#E9573F', 'circle', 'Kalender'], ['#3BAF6A', 'square', 'Nachrichten'], ['#F2F2F2', 'tri', 'Fotos'],
  ['#4A90D9', 'circle', 'Wetter'], ['#2C2C2E', 'bars', 'Aktien'], ['#F5A623', 'square', 'Notizen'],
  ['#8E8E93', 'ring', 'Einstellungen'], ['#5856D6', 'tri', 'Podcasts'], ['#30B0C7', 'bars', 'Karten'],
  ['#FF2D55', 'ring', 'Musik'], ['#6D8A3D', 'circle', 'Gesundheit'],
];
const shape = (c, s) => {
  const fg = c === '#F2F2F2' ? '#9A9A9F' : 'rgba(255,255,255,.9)';
  const m = { circle: `<circle cx="50" cy="50" r="22" fill="${fg}"/>`, square: `<rect x="30" y="30" width="40" height="40" fill="${fg}"/>`,
    tri: `<path d="M50 26 L76 72 H24Z" fill="${fg}"/>`, ring: `<circle cx="50" cy="50" r="20" fill="none" stroke="${fg}" stroke-width="9"/>`,
    bars: `<rect x="28" y="50" width="10" height="24" fill="${fg}"/><rect x="45" y="36" width="10" height="38" fill="${fg}"/><rect x="62" y="28" width="10" height="46" fill="${fg}"/>` };
  return 'data:image/svg+xml;base64,' + Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect width="100" height="100" fill="${c}"/>${m[s]}</svg>`).toString('base64');
};
const home = (file, dark) => {
  const cells = ph.map(([c, s, l]) => [shape(c, s), l]);
  cells.splice(5, 0, [uri(file), NAME]);
  const bg = dark ? '#111418' : '#B9C3CC';
  const lab = dark ? '#F2F2F7' : '#FFFFFF';
  return `<!doctype html><html><head><meta charset="utf-8"><style>
  body{margin:0;width:390px;height:844px;background:${bg};font-family:-apple-system,"Helvetica Neue",Arial,sans-serif;position:relative;overflow:hidden}
  .bar{display:flex;justify-content:space-between;padding:16px 30px 0;color:${lab};font-weight:600;font-size:16px}
  .g{display:grid;grid-template-columns:repeat(4,64px);justify-content:space-between;row-gap:26px;padding:56px 27px 0}
  .c{display:flex;flex-direction:column;align-items:center;width:64px}
  .c img{width:60px;height:60px;border-radius:13.5px;display:block}
  .c span{margin-top:5px;font-size:11.5px;color:${lab};white-space:nowrap;text-shadow:${dark ? 'none' : '0 0 2px rgba(0,0,0,.35)'}}
  .dock{position:absolute;left:12px;right:12px;bottom:14px;height:92px;border-radius:30px;background:${dark ? 'rgba(60,60,67,.55)' : 'rgba(255,255,255,.35)'}}
  </style></head><body><div class="bar"><span>9:41</span><span>▮▮▮ 86 %</span></div>
  <div class="g">${cells.map(([u, l]) => `<div class="c"><img src="${u}"><span>${l}</span></div>`).join('')}</div>
  <div class="dock"></div></body></html>`;
};
(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage();
  for (const n of ids) for (const v of ['', '-dunkel']) {
    const f = `logo-claude-${n}${v}.svg`;
    for (const s of [1024, 60]) {
      await p.setViewportSize({ width: s, height: s });
      await p.setContent(`<html><body style="margin:0"><img src="${uri(f)}" style="width:${s}px;height:${s}px;display:block"></body></html>`);
      await p.screenshot({ path: path.join(out, `logo-claude-${n}${v}-${s}.png`) });
    }
    await p.setViewportSize({ width: 390, height: 844 });
    await p.setContent(home(f, v === '-dunkel'));
    await p.screenshot({ path: path.join(out, `startbildschirm-claude-${n}${v}.png`) });
  }
  // Vergleichsbogen: alle Symbole in 180/60/40/29 px, hell und dunkel, mit iOS-Ecken
  const row = (v) => ids.map(n => `<div class="s"><div class="h" style="color:${v ? '#fff' : '#000'}">Symbol ${n}${v ? ' dunkel' : ''}</div>${[180, 60, 40, 29].map(z => `<img src="${uri(`logo-claude-${n}${v}.svg`)}" style="width:${z}px;height:${z}px;border-radius:${z * 0.225}px">`).join('')}</div>`).join('');
  await p.setViewportSize({ width: 1120, height: 600 });
  await p.setContent(`<html><body style="margin:0;padding:20px;background:#D5DADF;font:600 15px Arial,sans-serif">
   <style>.r{display:flex;gap:30px;margin-bottom:24px}.s{display:flex;flex-wrap:wrap;align-items:flex-end;gap:14px;width:340px}.h{width:100%}</style>
   <div style="margin-bottom:10px">${NAME}: Claude-Symbole 1–3 in 180 / 60 / 40 / 29 px</div>
   <div class="r">${row('')}</div><div class="r" style="background:#111418;padding:10px">${row('-dunkel')}</div></body></html>`);
  await p.screenshot({ path: path.join(out, 'vergleich-claude-symbole.png'), fullPage: true });
  await b.close();
})();
