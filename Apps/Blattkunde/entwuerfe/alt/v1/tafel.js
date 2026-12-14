// Übersichtstafel: mehrere PNGs nebeneinander (für Prüfer und Projektseite)
const { chromium } = require('playwright'); const fs = require('fs');
const [out, ...imgs] = process.argv.slice(2);
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 400 * imgs.length, height: 870 } });
  const h = imgs.map((f, i) => `<div style="display:inline-block;margin:4px;text-align:center;font:12px sans-serif"><img width="390" src="data:image/png;base64,${fs.readFileSync(f).toString('base64')}"><div>${i + 1}</div></div>`).join('');
  await p.setContent(`<body style="margin:0;background:#888;white-space:nowrap">${h}</body>`); await p.screenshot({ path: out, fullPage: true }); await b.close();
})();
