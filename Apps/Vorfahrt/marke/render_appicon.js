// Erzeugt das App-Symbol (AppIcon) aus den SVG-Quellen in diesem Ordner.
// Quelle: logo-platz1-etappen-e.svg (hell), -dunkel.svg (dunkel), -getoent.svg (getönt, iOS 18). Symbol „Etappen-E“ (Astra Runde 1 + Claude-Blindbewertung, Feinschliff).
// Aufruf: node Apps/Vorfahrt/marke/render_appicon.js
// Danach Alphakanal entfernen (Apple verlangt RGB ohne Transparenz):
//   python3 -c "from PIL import Image;import glob;[Image.open(p).convert('RGB').save(p) for p in glob.glob('Apps/Vorfahrt/Resources/Assets.xcassets/AppIcon.appiconset/*.png')]"
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const dir = __dirname;
const ziel = path.join(dir, '..', 'Resources', 'Assets.xcassets', 'AppIcon.appiconset');
const paare = [['logo-platz1-etappen-e.svg', 'icon.png'], ['logo-platz1-etappen-e-dunkel.svg', 'icon-dark.png'], ['logo-platz1-etappen-e-getoent.svg', 'icon-tinted.png']];
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1024, height: 1024 }, deviceScaleFactor: 1 });
  for (const [svg, png] of paare) {
    const uri = 'data:image/svg+xml;base64,' + Buffer.from(fs.readFileSync(path.join(dir, svg), 'utf8')).toString('base64');
    await page.setContent(`<!doctype html><html><body style="margin:0;background:#000"><img src="${uri}" style="display:block;width:1024px;height:1024px"></body></html>`);
    await page.waitForFunction(() => document.images[0].complete);
    await page.screenshot({ path: path.join(ziel, png), clip: { x: 0, y: 0, width: 1024, height: 1024 } });
    console.log('gespeichert:', png);
  }
  await browser.close();
})();
