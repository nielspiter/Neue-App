// Rendert alle quellen/*.html zu bilder/*.jpg (390×844, deviceScaleFactor 1) und Graustufen-Bilder für die Gegenprobe.
// Aufruf: node render.js <entwuerfe-ordner> [grau-liste: datei1,datei2,...]
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
(async () => {
  const dir = path.resolve(process.argv[2]);
  const grau = (process.argv[3] || '').split(',').filter(Boolean);
  fs.mkdirSync(dir + '/bilder/grau', { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const files = fs.readdirSync(dir + '/quellen').filter(f => f.endsWith('.html')).sort();
  for (const f of files) {
    await p.goto('file://' + dir + '/quellen/' + f, { waitUntil: 'networkidle' });
    await p.evaluate(() => document.fonts.ready);
    const n = f.replace('.html', '');
    await p.screenshot({ path: dir + '/bilder/' + n + '.jpg', type: 'jpeg', quality: 82, clip: { x: 0, y: 0, width: 390, height: 844 } });
    if (grau.includes(n)) {
      await p.addStyleTag({ content: 'html{filter:grayscale(1)}' });
      await p.screenshot({ path: dir + '/bilder/grau/' + n + '-grau.jpg', type: 'jpeg', quality: 82, clip: { x: 0, y: 0, width: 390, height: 844 } });
    }
  }
  await b.close();
  console.log(files.length + ' Bilder');
})();
