// Wie shot.js, aber mit doppelter Auflösung, Warten auf die Schriften und JPEG unter 200 KB.
// Aufruf: node shot-v3.js <abs. html> <abs. ordner>
const { chromium } = require('playwright');
const fs = require('fs');
const FAMILIES = ['Sofia Sans Condensed', 'Atkinson Hyperlegible', 'Oxanium', 'IBM Plex Sans', 'Martian Mono', 'Zilla Slab',
  'Public Sans', 'Anybody', 'Inter Tight', 'Young Serif', 'Figtree'];
const MAX = 200 * 1024;

async function shoot(el, path) {
  for (let q = 85; q >= 30; q -= 5) {
    const buf = await el.screenshot({ type: 'jpeg', quality: q });
    if (buf.length < MAX || q === 30) { fs.writeFileSync(path, buf); return [q, buf.length]; }
  }
}

(async () => {
  const file = process.argv[2];
  const out = process.argv[3];
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1400, height: 1000 }, deviceScaleFactor: 2 });
  await p.goto('file://' + file, { waitUntil: 'networkidle' });
  await p.evaluate(() => document.fonts.ready);
  const status = await p.evaluate(async (fams) => {
    const r = {};
    for (const f of fams) {
      try { await document.fonts.load('700 20px "' + f + '"'); } catch (e) {}
      r[f] = document.fonts.check('700 20px "' + f + '"') && [...document.fonts].some(x => x.family.replace(/"/g, '') === f && x.status === 'loaded');
    }
    return r;
  }, FAMILIES);
  const missing = Object.keys(status).filter(k => !status[k]);
  console.log(missing.length ? 'SCHRIFTEN FEHLEN: ' + missing.join(', ') : 'Alle Schriften geladen');
  await p.waitForTimeout(300);
  const secs = ['heute', 'fang', 'leiste', 'liste', 'statistik', 'beiss', 'ich'];
  let count = 0;
  for (const s of secs) {
    const devs = await p.$$('#s-' + s + ' .dev');
    for (let i = 0; i < devs.length; i++) {
      const [q, n] = await shoot(devs[i], out + '/' + s + '-' + (i + 1) + '.jpg');
      console.log(s + '-' + (i + 1), 'q' + q, Math.round(n / 1024) + ' KB');
      count++;
    }
  }
  // Die Grunddesign-Übersicht ist sehr groß: erst doppelte Auflösung, sonst etwas kleiner, bis sie unter 200 KB passt.
  for (const dsf of [2, 1.5, 1.25, 1]) {
    const gp = await b.newPage({ viewport: { width: 1400, height: 1000 }, deviceScaleFactor: dsf });
    await gp.goto('file://' + file, { waitUntil: 'networkidle' });
    await gp.evaluate(() => document.fonts.ready);
    await gp.waitForTimeout(300);
    const g = await gp.$('#grunddesign');
    let done = false;
    for (let q = 85; q >= (dsf === 1 ? 35 : 60) && g; q -= 5) {
      const buf = await g.screenshot({ type: 'jpeg', quality: q });
      if (buf.length < MAX) { fs.writeFileSync(out + '/grunddesign.jpg', buf); console.log('grunddesign', 'x' + dsf, 'q' + q, Math.round(buf.length / 1024) + ' KB'); done = true; break; }
    }
    await gp.close();
    if (done) break;
  }
  console.log(count);
  await b.close();
})();
