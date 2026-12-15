// Rendert Astras Taktlinie-Entwürfe (frage-design-flugtracker-2) als Bilder. Aufruf: node entwuerfe/astra/render.js
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const pg = await b.newPage({ viewport: { width: 390, height: 844 } });
  for (const n of ['start', 'rechte']) {
    await pg.goto('file://' + __dirname + `/taktlinie-${n}.html`); await pg.waitForTimeout(2000);
    await pg.screenshot({ path: __dirname + `/../bilder/taktlinie-${n}.png` });
  }
  await b.close();
})();
