// Rendert v2-Entwürfe: node render.js -> bilder/<datei>-<stil>.png (alle Stile aus stile.json)
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const dir = __dirname, stile = JSON.parse(fs.readFileSync(path.join(dir, 'stile.json'), 'utf8'));
const css = fs.readFileSync(path.join(dir, 'basis.css'), 'utf8');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  fs.mkdirSync(path.join(dir, 'bilder'), { recursive: true });
  for (const st of stile) {
    const vars = Object.entries(st.vars).map(([k, v]) => `${k}:${v}`).join(';');
    for (const f of fs.readdirSync(path.join(dir, 'html')).filter(f => f.endsWith('.html')).sort()) {
      const body = fs.readFileSync(path.join(dir, 'html', f), 'utf8');
      await p.setContent(`<!doctype html><html><head><meta charset="utf-8"><style>:root{${vars}}html,body{margin:0}${css}</style></head><body>${body}</body></html>`);
      await p.screenshot({ path: path.join(dir, 'bilder', f.replace('.html', `-${st.id}.png`)) });
    }
  }
  await b.close(); console.log('fertig');
})();
