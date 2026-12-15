// Rendert die Nachbildungen der eingebauten Bildschirme als PNG (390 × 844, 1×). Aufruf: node Apps/Startbahn/entwuerfe/gebaut/render.js [name …]
const { chromium } = require('playwright');
const all = ['start', 'add', 'detail', 'rechte', 'logbuch', 'ich'];
(async () => {
  const names = process.argv.slice(2).length ? process.argv.slice(2) : all;
  const b = await chromium.launch();
  const pg = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  for (const n of names) {
    await pg.goto('file://' + __dirname + `/${n}.html`, { waitUntil: 'networkidle' });
    await pg.evaluate(() => document.fonts.ready);
    const missing = await pg.evaluate(() => ['400 12px Onest', '600 12px Onest', '300 12px Outfit', '500 12px Outfit']
      .filter(f => !document.fonts.check(f)));
    if (missing.length) console.warn(n + ': Schrift fehlt: ' + missing.join(', '));
    await pg.waitForTimeout(300);
    await pg.screenshot({ path: __dirname + `/${n}.png` });
    console.log('ok ' + n);
  }
  await b.close();
})();
