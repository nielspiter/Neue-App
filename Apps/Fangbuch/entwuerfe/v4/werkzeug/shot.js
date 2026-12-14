// Rendert jeden Bildschirm aus ../index.html als JPG nach ../bilder/<stil>-<nr>.jpg (390x844, deviceScaleFactor 1).
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');
(async () => {
  const dir = path.join(__dirname, '..');
  fs.mkdirSync(path.join(dir, 'bilder'), { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1400, height: 1000 }, deviceScaleFactor: 1 });
  await p.goto('file://' + path.join(dir, 'index.html'));
  await p.waitForLoadState('networkidle');
  await p.evaluate(() => document.fonts.ready);
  await p.evaluate(() => document.body.classList.add('shot'));
  const over = [];
  for (const s of ['a', 'b', 'c']) for (let i = 1; i <= 5; i++) {
    const el = p.locator('#' + s + '-' + i);
    await el.screenshot({ path: path.join(dir, 'bilder', `${s}-${i}.jpg`), type: 'jpeg', quality: 90 });
    // Prueft, ob Inhalt unten in die Menueleiste oder ueber den Rand laeuft
    const o = await el.evaluate((ph) => {
      const pr = ph.getBoundingClientRect(); const tb = ph.querySelector('.tb');
      const limit = tb ? tb.getBoundingClientRect().top : pr.bottom - 20;
      let worst = 0;
      ph.querySelectorAll('.pad > *').forEach(n => { const r = n.getBoundingClientRect(); worst = Math.max(worst, r.bottom - limit); });
      let wide = 0; ph.querySelectorAll('*').forEach(n => { const r = n.getBoundingClientRect(); if (r.width) wide = Math.max(wide, r.right - pr.right); });
      return { worst: Math.round(worst), wide: Math.round(wide) };
    });
    over.push(`${s}-${i} unten:${o.worst} rechts:${o.wide}`);
  }
  console.log(over.join('\n'));
  await b.close();
})();
