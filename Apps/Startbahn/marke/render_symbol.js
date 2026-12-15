// Rendert marke/symbol-avinota.svg (Idee Astra 3.1 „Klappanzeigen-A“, leicht umgesetzt) als App-Symbol 1024 px. Aufruf: node marke/render_symbol.js
const { chromium } = require('playwright'); const fs = require('fs'); const p = require('path');
(async () => {
  const H = p.join(__dirname, '..'); const svg = fs.readFileSync(p.join(__dirname, 'symbol-avinota.svg'), 'utf8');
  const html = p.join(__dirname, '_symbol.html');
  fs.writeFileSync(html, `<style>@font-face{font-family:Outfit;font-weight:300;src:url(../Resources/Fonts/Outfit-Light.ttf)}body{margin:0}</style>${svg}`);
  const b = await chromium.launch(); const pg = await b.newPage({ viewport: { width: 1024, height: 1024 } });
  await pg.goto('file://' + html); await pg.evaluate(() => document.fonts.ready); await pg.waitForTimeout(300);
  await pg.locator('svg').screenshot({ path: p.join(H, 'Resources/Assets.xcassets/AppIcon.appiconset/icon.png') });
  await b.close(); fs.unlinkSync(html);
})();
