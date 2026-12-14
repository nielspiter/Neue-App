// Rendert Entwürfe zu PNG: node render.js [stilIndex=0] [muster=.*]  -> entwuerfe/bilder/<datei>-s<stil>.png
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const dir = __dirname, stile = JSON.parse(fs.readFileSync(path.join(dir, 'stile.json'), 'utf8'));
const si = parseInt(process.argv[2] || '0', 10), re = new RegExp(process.argv[3] || '.*');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  fs.mkdirSync(path.join(dir, 'bilder'), { recursive: true });
  const st = stile[si], vars = Object.entries(st.vars).map(([k, v]) => `${k}:${v}`).join(';');
  for (const f of fs.readdirSync(path.join(dir, 'html')).filter(f => f.endsWith('.html') && re.test(f)).sort()) {
    const body = fs.readFileSync(path.join(dir, 'html', f), 'utf8');
    await p.setContent(`<!doctype html><html><head><meta charset="utf-8">${st.fonts || ''}<style>:root{${vars}}html,body{margin:0;background:var(--bg)}.s{width:390px;height:844px;overflow:hidden;position:relative;background:var(--bg);color:var(--fg);font-family:var(--font)}</style></head><body>${body}</body></html>`, { waitUntil: 'networkidle' }).catch(() => {});
    await p.waitForTimeout(150);
    await p.screenshot({ path: path.join(dir, 'bilder', f.replace('.html', `-s${si + 1}.png`)) });
    console.log('ok', f, fs.statSync(path.join(dir, 'html', f)).size);
  }
  await b.close();
})();
