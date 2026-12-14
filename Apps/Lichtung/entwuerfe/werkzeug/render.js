const {chromium} = require('playwright');
const R = require(__dirname + '/renders.json');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({viewport: {width: 390, height: 844}, deviceScaleFactor: 1});
  let lastFonts = null;
  for (const r of R) {
    await p.setContent(`<!doctype html><html><head><meta charset="utf-8">${r.fonts}<style>:root{${r.css}}body{margin:0}</style></head><body>${r.html}</body></html>`, {waitUntil: 'networkidle'});
    await p.evaluate(() => document.fonts.ready);
    await p.locator('body > div').first().screenshot({path: r.file, type: 'jpeg', quality: 80});
  }
  await b.close();
  console.log('rendered', R.length);
})();
