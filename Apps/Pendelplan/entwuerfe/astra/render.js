// Rendert Astras Entwürfe zu PNG: node astra/render.js [stilQuelle=astra|claude] [stilIndex=0] [muster=.*]
//   -> entwuerfe/astra/bilder/<datei>-<stilname>.png  (stilQuelle claude = ../stile.json, astra = ./stile.json)
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const dir = __dirname, quelle = process.argv[2] || 'astra';
const stile = JSON.parse(fs.readFileSync(path.join(dir, quelle === 'claude' ? '../stile.json' : 'stile.json'), 'utf8'));
const si = parseInt(process.argv[3] || '0', 10), re = new RegExp(process.argv[4] || '.*');
const slug = s => s.toLowerCase().replace(/ä/g, 'ae').replace(/ö/g, 'oe').replace(/ü/g, 'ue').replace(/ß/g, 'ss').replace(/[^a-z0-9]+/g, '');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  fs.mkdirSync(path.join(dir, 'bilder'), { recursive: true });
  const st = stile[si], vars = Object.entries(st.vars).map(([k, v]) => `${k}:${v}`).join(';');
  for (const f of fs.readdirSync(path.join(dir, 'html')).filter(f => f.endsWith('.html') && re.test(f)).sort()) {
    const body = fs.readFileSync(path.join(dir, 'html', f), 'utf8');
    await p.setContent(`<!doctype html><html><head><meta charset="utf-8">${st.fonts || ''}<style>:root{${vars}}html,body{margin:0;background:var(--bg)}.s{width:390px;height:844px;overflow:hidden;position:relative;background:var(--bg);color:var(--fg);font-family:var(--font)}</style></head><body>${body}</body></html>`, { waitUntil: 'networkidle' }).catch(() => {});
    await p.waitForTimeout(150);
    // Prüfung: läuft Inhalt über (abgeschnitten)?
    const over = await p.evaluate(() => [...document.querySelectorAll('.s, .s *')].filter(e => e.scrollHeight > e.clientHeight + 2 && getComputedStyle(e).overflowY !== 'visible').map(e => `${e.tagName.toLowerCase()}${e.className ? '.' + e.className : ''}:${e.scrollHeight - e.clientHeight}px`));
    await p.screenshot({ path: path.join(dir, 'bilder', f.replace('.html', `-${slug(st.name)}.png`)) });
    console.log('ok', f, st.name, over.length ? 'UEBERLAUF ' + over.join(' ') : '');
  }
  await b.close();
})();
