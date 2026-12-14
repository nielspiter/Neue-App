// Erzeugt die Claude-Symbolentwürfe (SVG hell/dunkel) für die Top-3-Namen und rendert sie:
// PNG 1024 + 60 px, Startbildschirm-Probe je Symbol (hell/dunkel), Vergleichsbogen, anonymer Bogen für Astra.
// Aufruf: node Apps/Heimtunnel/marke/logo/render.js [Zielordner-für-Astra-Bogen]
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const dir = __dirname, out = path.join(dir, 'bilder');

// Grundstil „Statuslampen“ – Rollen hell/dunkel (platz1-fuer-bau.md)
const PAL = {
  hell:   { bg: '#DDE0E3', fg: '#16181A', card: '#ECEEF0', off: '#4A5056', hole: '#DDE0E3', ok: '#1E9E4A', warn: '#B3241D' },
  dunkel: { bg: '#17191B', fg: '#E9ECEE', card: '#232629', off: '#A3AAB1', hole: '#17191B', ok: '#1E9E4A', warn: '#FF5A4E' },
};
const wrap = (p, body) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">\n<rect width="1024" height="1024" fill="${p.bg}"/>\n${body}\n</svg>\n`;

const LOGOS = {
  // Homevia – „der Weg über Zuhause“
  'homevia-1': p => `<!-- Leitung: offene Station (iPhone) unten links, Leitung um die Ecke zur gefüllten Station (Zuhause) mit grüner Leuchte -->
<rect x="178" y="654" width="216" height="216" fill="${p.card}" stroke="${p.fg}" stroke-width="56"/>
<path d="M394 762 H724 V450" fill="none" stroke="${p.fg}" stroke-width="72" stroke-linecap="square"/>
<rect x="574" y="150" width="300" height="300" fill="${p.fg}"/>
<circle cx="724" cy="300" r="74" fill="${p.ok}"/>`,
  'homevia-2': p => `<!-- Gerät mit Dach: Router-Gehäuse als Haus, zwei Leuchten aus, eine grün an -->
<path d="M152 452 L512 168 L872 452" fill="none" stroke="${p.fg}" stroke-width="76" stroke-linejoin="miter" stroke-linecap="square"/>
<rect x="196" y="500" width="632" height="320" rx="20" fill="${p.fg}"/>
<circle cx="330" cy="660" r="44" fill="${p.bg}" opacity="0.35"/>
<circle cx="466" cy="660" r="44" fill="${p.bg}" opacity="0.35"/>
<circle cx="672" cy="660" r="78" fill="${p.ok}"/>`,
  'homevia-3': p => `<!-- H-Monogramm: zwei Pfosten, der Querstrich ist die Leitung, darauf die Leuchte -->
<rect x="220" y="196" width="150" height="632" fill="${p.fg}"/>
<rect x="654" y="196" width="150" height="632" fill="${p.fg}"/>
<rect x="370" y="470" width="284" height="84" fill="${p.fg}"/>
<circle cx="512" cy="512" r="92" fill="${p.bg}"/>
<circle cx="512" cy="512" r="64" fill="${p.ok}"/>`,
  // Lumidom – „Licht von Zuhause“
  'lumidom-1': p => `<!-- Hausumriss als Fassung, darin eine große grüne Leuchte -->
<path d="M512 176 L838 446 V850 H186 V446 Z" fill="${p.card}" stroke="${p.fg}" stroke-width="80" stroke-linejoin="miter"/>
<circle cx="512" cy="616" r="150" fill="${p.ok}"/>`,
  'lumidom-2': p => `<!-- Kontrollleuchte von vorn: schwarze Fassung, Linse in Hausform -->
<circle cx="512" cy="512" r="360" fill="${p.fg}"/>
<path d="M512 282 L702 440 V700 H322 V440 Z" fill="${p.ok}"/>`,
  'lumidom-3': p => `<!-- Statuszeilen: oben Leuchte aus (rot umrandet) mit kurzer Zeile, unten grün an mit langer Zeile = jetzt zuhause -->
<rect x="140" y="214" width="744" height="596" rx="22" fill="${p.card}" stroke="${p.fg}" stroke-width="40"/>
<circle cx="292" cy="388" r="62" fill="none" stroke="${p.warn}" stroke-width="28"/>
<rect x="404" y="364" width="230" height="48" fill="${p.off}"/>
<circle cx="292" cy="636" r="78" fill="${p.ok}"/>
<rect x="404" y="606" width="372" height="60" fill="${p.fg}"/>`,
  // Domovia – „Heimweg für Daten“
  'domovia-1': p => `<!-- Strecke diagonal: rot gestrichelt (offen) bis zur Weiche, dann schwarz durchgezogen bis ins Haus mit Leuchte -->
<path d="M170 854 L404 620" fill="none" stroke="${p.warn}" stroke-width="64" stroke-dasharray="70 54" stroke-linecap="butt"/>
<path d="M404 620 L640 384" fill="none" stroke="${p.fg}" stroke-width="72" stroke-linecap="square"/>
<path d="M664 168 L868 336 V560 H460 V336 Z" fill="${p.fg}"/>
<circle cx="664" cy="430" r="66" fill="${p.ok}"/>`,
  'domovia-2': p => `<!-- D als Tunnelmund: schwarze D-Form, innen die Öffnung mit grüner Leuchte -->
<path d="M262 190 H500 A322 322 0 0 1 500 834 H262 Z" fill="${p.fg}"/>
<path d="M402 330 H500 A182 182 0 0 1 500 694 H402 Z" fill="${p.bg}"/>
<circle cx="528" cy="512" r="74" fill="${p.ok}"/>`,
  'domovia-3': p => `<!-- Dach und Leitung: Leitung kommt von unten, endet unter dem Dach an der Leuchte -->
<path d="M196 540 L512 262 L828 540" fill="none" stroke="${p.fg}" stroke-width="92" stroke-linecap="square" stroke-linejoin="miter"/>
<path d="M512 880 V612" fill="none" stroke="${p.fg}" stroke-width="76" stroke-linecap="square"/>
<circle cx="512" cy="500" r="74" fill="${p.ok}"/>`,
};
const NAMES = { homevia: 'Homevia', lumidom: 'Lumidom', domovia: 'Domovia' };
// Anonymer Bogen für Astra (Zuordnung steht nur in marke/logo/LOGO.md)
const BLIND = { A: 'lumidom-2', B: 'homevia-3', C: 'domovia-1', D: 'homevia-1', E: 'lumidom-1', F: 'domovia-3', G: 'homevia-2', H: 'domovia-2', I: 'lumidom-3' };

const file = (id, v) => `${id}${v === 'dunkel' ? '-dunkel' : ''}.svg`;
for (const id of Object.keys(LOGOS)) for (const v of ['hell', 'dunkel']) fs.writeFileSync(path.join(dir, file(id, v)), wrap(PAL[v], LOGOS[id](PAL[v])));
const uri = f => 'data:image/svg+xml;base64,' + fs.readFileSync(path.join(dir, f)).toString('base64');

// neutrale, erfundene Nachbar-Symbole
const ph = [['#E9573F', 'circle', 'Kalender'], ['#3BAF6A', 'square', 'Nachrichten'], ['#F2F2F2', 'tri', 'Fotos'], ['#4A90D9', 'circle', 'Wetter'],
  ['#2C2C2E', 'bars', 'Aktien'], ['#F5A623', 'square', 'Notizen'], ['#8E8E93', 'ring', 'Einstellungen'], ['#5856D6', 'tri', 'Podcasts'],
  ['#30B0C7', 'bars', 'Karten'], ['#FF2D55', 'ring', 'Musik'], ['#6D8A3D', 'circle', 'Gesundheit']];
const shape = (c, s) => {
  const fg = c === '#F2F2F2' ? '#9A9A9F' : 'rgba(255,255,255,.9)';
  const m = { circle: `<circle cx="50" cy="50" r="22" fill="${fg}"/>`, square: `<rect x="30" y="30" width="40" height="40" fill="${fg}"/>`,
    tri: `<path d="M50 26 L76 72 H24Z" fill="${fg}"/>`, ring: `<circle cx="50" cy="50" r="20" fill="none" stroke="${fg}" stroke-width="9"/>`,
    bars: `<rect x="28" y="50" width="10" height="24" fill="${fg}"/><rect x="45" y="36" width="10" height="38" fill="${fg}"/><rect x="62" y="28" width="10" height="46" fill="${fg}"/>` };
  return 'data:image/svg+xml;base64,' + Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect width="100" height="100" fill="${c}"/>${m[s]}</svg>`).toString('base64');
};
const home = (f, label, dark) => {
  const cells = ph.map(([c, s, l]) => [shape(c, s), l]);
  cells.splice(5, 0, [uri(f), label]);
  const bg = dark ? '#111418' : '#B9C3CC', lab = dark ? '#F2F2F7' : '#FFFFFF';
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
const sheet = (items, title) => `<html><body style="margin:0;padding:20px;background:#C9CED3;font:600 15px Arial,sans-serif">
  <div style="margin-bottom:12px">${title}</div>
  <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:18px">${items.map(([lab, id]) => `<div style="background:#fff;padding:10px;display:flex;flex-wrap:wrap;align-items:flex-end;gap:10px">
   <div style="width:100%">${lab}</div>${['hell', 'dunkel'].map(v => [180, 60, 29].map(z => `<img src="${uri(file(id, v))}" style="width:${z}px;height:${z}px;border-radius:${z * 0.225}px">`).join('')).join('<span style="width:8px"></span>')}</div>`).join('')}</div></body></html>`;

(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(), p = await b.newPage();
  for (const id of Object.keys(LOGOS)) for (const v of ['hell', 'dunkel']) {
    const f = file(id, v), base = f.replace('.svg', '');
    for (const s of [1024, 60]) {
      await p.setViewportSize({ width: s, height: s });
      await p.setContent(`<html><body style="margin:0"><img src="${uri(f)}" style="width:${s}px;height:${s}px;display:block"></body></html>`);
      await p.screenshot({ path: path.join(out, `${base}-${s}.png`) });
    }
    await p.setViewportSize({ width: 390, height: 844 });
    await p.setContent(home(f, NAMES[id.split('-')[0]], v === 'dunkel'));
    await p.screenshot({ path: path.join(out, `startbildschirm-${base}.png`) });
  }
  await p.setViewportSize({ width: 1200, height: 600 });
  await p.setContent(sheet(Object.keys(LOGOS).map(id => [`${NAMES[id.split('-')[0]]} ${id.split('-')[1]}`, id]), 'Heimtunnel: Claude-Symbole je Name, hell | dunkel in 180 / 60 / 29 px'));
  await p.screenshot({ path: path.join(out, 'vergleich-claude-symbole.png'), fullPage: true });
  const astra = process.argv[2];
  if (astra) {
    fs.mkdirSync(astra, { recursive: true });
    await p.setContent(sheet(Object.entries(BLIND), 'Entwürfe A–I, hell | dunkel in 180 / 60 / 29 px (Urheber und Name ungenannt)'));
    await p.screenshot({ path: path.join(astra, 'logo-vpn-entwuerfe.png'), fullPage: true });
    // Startbildschirm-Probe für die Blind-Bewertung: alle 9 in einer Reihe von Startbildschirmen, ohne Namen
    await p.setViewportSize({ width: 390, height: 844 });
    for (const [k, id] of Object.entries(BLIND)) {
      await p.setContent(home(file(id, 'hell'), `Entwurf ${k}`, false));
      await p.screenshot({ path: path.join(astra, `logo-vpn-start-${k}.png`) });
    }
  }
  await b.close();
})();
