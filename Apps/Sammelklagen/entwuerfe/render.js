// node render.js [alle]  – rendert Empfehlungen (und Grundstil-Starts) nach bilder/
const { chromium } = require('playwright');
const path = require('path'), fs = require('fs');
const W = __dirname, OUT = path.join(W, 'bilder');
const EMPF = {1:['fristen',2],2:['pruefen',2],3:['verfahren',2],4:['fall',2],5:['akten',2],6:['bezahlen',2],7:['ich',2]};
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 2200, height: 1200 }, deviceScaleFactor: 1 });
  const url = 'file://' + path.join(W, 'auswahl.html');
  await page.goto(url, { waitUntil: 'networkidle' });
  await page.evaluate(() => document.fonts.ready);
  const alle = process.argv[2];
  if (alle) {
    for (let s = 1; s <= 7; s++) for (let v = 1; v <= 5; v++)
      await page.locator(`#p${s}-${v}`).screenshot({ path: path.join(alle, `${s}-${v}.png`) });
  } else {
    for (const [s, [n, v]] of Object.entries(EMPF))
      await page.locator(`#p${s}-${v}`).screenshot({ path: path.join(OUT, `${s}-${n}.png`) });
    for (let i = 0; i < 5; i++) {
      await page.click(`.stil[data-stil="${i}"]`);
      await page.waitForTimeout(150);
      await page.locator('#p1-2').screenshot({ path: path.join(OUT, `grundstil-${i + 1}.png`) });
    }
  }
  await browser.close();
})();
