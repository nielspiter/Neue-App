// Rendert marke/logo-*.svg zu PNG (1024) und baut Probebilder „iPhone-Startbildschirm“ (Symbole 60 px, hell + dunkel).
// Aufruf: node render_marke.js <marke-ordner> [beschriftung]
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const dir = path.resolve(process.argv[2]); const label = process.argv[3] || 'Lucevia';
const PH = ['#8E8E93', '#A2A7B0', '#C7CAD1', '#9AA3AE', '#B8B2A8', '#A9B4A4', '#B4A9B8', '#9FB0BC', '#C2B8AE', '#A7A7A7', '#B0B6C2'];
const SHAPES = ['circle', 'square', 'tri', 'bar', 'ring', 'circle', 'square', 'bar', 'tri', 'ring', 'circle'];
function ph(i, dark) {
  const c = PH[i % PH.length], s = SHAPES[i % SHAPES.length], f = dark ? '#2A2B31' : '#FFFFFF';
  const shape = { circle: `<circle cx="30" cy="30" r="13" fill="${f}"/>`, square: `<rect x="18" y="18" width="24" height="24" rx="4" fill="${f}"/>`,
    tri: `<path d="M30 16 L44 42 L16 42 Z" fill="${f}"/>`, bar: `<rect x="14" y="26" width="32" height="8" rx="4" fill="${f}"/>`,
    ring: `<circle cx="30" cy="30" r="12" fill="none" stroke="${f}" stroke-width="5"/>` }[s];
  return `<svg viewBox="0 0 60 60" width="60" height="60"><rect width="60" height="60" fill="${dark ? '#3A3B42' : c}"/>${shape}</svg>`;
}
function home(svgFile, dark, lbl) {
  const icon = fs.readFileSync(svgFile, 'utf8').replace('<svg ', '<svg width="60" height="60" ').replace(/width="1024" height="1024"/, '');
  let cells = ''; let k = 0;
  for (let i = 0; i < 12; i++) {
    const mine = i === 5; const inner = mine ? icon : ph(k++, dark);
    cells += `<div class="c"><div class="i">${inner}</div><div class="l">${mine ? lbl : ['Fotos', 'Karten', 'Wetter', 'Notizen', 'Uhr', 'Musik', 'Mail', 'Kalender', 'Bücher', 'Podcasts', 'Dateien'][k - 1]}</div></div>`;
  }
  const bg = dark ? 'linear-gradient(#1b1d26,#0e0f14)' : 'linear-gradient(#dfe6f2,#c9d3e6)';
  return `<html><body style="margin:0;width:390px;height:520px;background:${bg};font-family:-apple-system,Helvetica,Arial,sans-serif">
<div style="display:grid;grid-template-columns:repeat(4,60px);gap:34px 27px;padding:60px 27px">${cells}</div>
<style>.i{width:60px;height:60px;border-radius:13.5px;overflow:hidden}.i svg{display:block;width:60px;height:60px}
.l{font-size:11px;text-align:center;margin-top:5px;color:${dark ? '#EDEDF2' : '#1C1C1E'};white-space:nowrap}</style></body></html>`;
}
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1024, height: 1024 } });
  const svgs = fs.readdirSync(dir).filter(f => /^logo-.*\.svg$/.test(f));
  for (const f of svgs) {
    await p.setViewportSize({ width: 1024, height: 1024 });
    await p.setContent(`<html><body style="margin:0">${fs.readFileSync(path.join(dir, f), 'utf8')}</body></html>`);
    await p.screenshot({ path: path.join(dir, f.replace('.svg', '.png')) });
    const m = f.match(/^logo-(.*)-(hell|dunkel)\.svg$/); if (!m) continue;
    await p.setViewportSize({ width: 390, height: 520 });
    await p.setContent(home(path.join(dir, f), m[2] === 'dunkel', label));
    await p.screenshot({ path: path.join(dir, `startbildschirm-${m[1]}-${m[2]}.png`) });
  }
  await b.close();
})();
