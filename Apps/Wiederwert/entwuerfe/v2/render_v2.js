// Rendert html/*.html zu bilder/*.png und Übersichten (stil-N.jpg je Stil, bildschirm-N.jpg je Bildschirm). Aufruf: node render_v2.js
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const H = path.join(__dirname, 'html'), B = path.join(__dirname, 'bilder'); fs.mkdirSync(B, { recursive: true });
(async () => {
  const br = await chromium.launch(); const pg = await br.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const files = fs.readdirSync(H).filter(f => f.endsWith('.html')).sort();
  for (const f of files) { await pg.goto('file://' + path.join(H, f)); await pg.waitForTimeout(150); await pg.screenshot({ path: path.join(B, f.replace('.html', '.png')) }); }
  const names = [...new Set(files.map(f => f.slice(2, -5)))], styles = [...new Set(files.map(f => f[0]))];
  const sheet = async (imgs, labels, out) => {
    await pg.setViewportSize({ width: 410 * imgs.length + 20, height: 900 });
    await pg.setContent(`<body style="margin:10px;display:flex;gap:20px;background:#D1D5DB;font:600 16px Inter">${imgs.map((im, i) => `<div><img src="file://${im}" width="390"><p>${labels[i]}</p></div>`).join('')}</body>`);
    await pg.waitForTimeout(300); await pg.screenshot({ path: out, type: 'jpeg', quality: 85, fullPage: true });
  };
  for (const [i, st] of styles.entries()) await sheet(names.map(n => path.join(B, `${st}-${n}.png`)), names, path.join(B, `stil-${i + 1}.jpg`));
  for (const [i, n] of names.entries()) await sheet(styles.map(st => path.join(B, `${st}-${n}.png`)), styles.map((_, j) => `Stil ${j + 1}`), path.join(B, `bildschirm-${i + 1}.jpg`));
  await br.close(); console.log('ok');
})();
