// Macht aus den Entwurfs-HTML-Seiten JPG-Bilder (Playwright). Aufruf: node tools/bilder.js <htmlOrdner> <bildOrdner>
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const [src, out] = process.argv.slice(2);
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 2050, height: 800 }, deviceScaleFactor: 1 });
  for (const f of fs.readdirSync(src).filter(f => f.endsWith('.html')).sort()) {
    await p.goto('file://' + path.resolve(src, f));
    const one = /-v\d\.html$/.test(f);
    const el = one ? await p.$('.ph') : await p.$('body');
    await el.screenshot({ path: path.join(out, f.replace('.html', '.jpg')), type: 'jpeg', quality: 82 });
  }
  await b.close();
})();
