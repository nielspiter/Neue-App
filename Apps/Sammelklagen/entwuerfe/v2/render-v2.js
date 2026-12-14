// node render-v2.js [ordner-für-alle]  – Empfehlungen je Bildschirm (Grundstil 1) + Start je Grundstil nach bilder/
const { chromium } = require('playwright');
const path = require('path'), fs = require('fs');
const W = __dirname, OUT = path.join(W, 'bilder');
const EMPF = {1:['fristen',5],2:['pruefen',4],3:['verfahren',2],4:['fall',2],5:['akten',3],6:['bezahlseite',2],7:['ich',2]};
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1800, height: 1200 }, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(W, 'auswahl-v2.html'), { waitUntil: 'networkidle' });
  await page.evaluate(() => document.fonts.ready);
  const alle = process.argv[2];
  if (alle) {
    fs.mkdirSync(alle, { recursive: true });
    for (let s = 1; s <= 7; s++) for (let v = 1; v <= 5; v++)
      if (await page.locator(`#p${s}-${v}`).count()) await page.locator(`#p${s}-${v}`).screenshot({ path: path.join(alle, `${s}-${v}.png`) });
  } else {
    for (const [s, [n, v]] of Object.entries(EMPF))
      if (await page.locator(`#p${s}-${v}`).count()) await page.locator(`#p${s}-${v}`).screenshot({ path: path.join(OUT, `${s}-${n}.png`) });
    for (let i = 0; i < 5; i++) {
      await page.evaluate(i => setStil(i), i);
      await page.waitForTimeout(150);
      await page.locator('#p1-5').screenshot({ path: path.join(OUT, `grundstil-${i + 1}.png`) });
    }
  }
  // Überlauf-Prüfung: Inhalt höher als sichtbarer Bereich?
  const over = await page.evaluate(() => [...document.querySelectorAll('.scr')].map((e, k) => {
    const id = e.closest('[id^=p]').id; let max = 0;
    const top = e.getBoundingClientRect().top;
    e.querySelectorAll('*').forEach(c => { const r = c.getBoundingClientRect(); if (r.height) max = Math.max(max, r.bottom - top); });
    const wide = [...e.querySelectorAll('*')].some(c => c.getBoundingClientRect().right > e.getBoundingClientRect().right + 1);
    return max > e.clientHeight + 1 || wide ? `${id}: ${Math.round(max)} > ${e.clientHeight}${wide ? ' (breit)' : ''}` : null;
  }).filter(Boolean));
  console.log(over.length ? 'Überlauf: ' + over.join(' | ') : 'kein Überlauf');
  await browser.close();
})();
