// Rendert alle 7 Bildschirme je Grundstil als PNG nach bilder/<stil>-<n>-<name>.png
// Aufruf: node render.js   (braucht playwright)
const { chromium } = require('playwright');
const path = require('path');
const NAMEN = ['eingang', 'einordnen', 'plus', 'fahrten', 'bericht', 'mehr', 'ersteinrichtung'];
const STILE = ['kobalt', 'mittelstreifen', 'kappe'];
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 3200, height: 1100 }, deviceScaleFactor: 1 });
  const url = 'file://' + path.join(__dirname, 'index.html');
  for (const s of STILE) {
    await page.goto(url + '?stil=' + s);
    await page.waitForTimeout(150);
    for (let i = 0; i < 7; i++) {
      const el = await page.$('#s' + (i + 1));
      await el.screenshot({ path: path.join(__dirname, 'bilder', `${s}-${i + 1}-${NAMEN[i]}.png`) });
    }
  }
  await browser.close();
})();
