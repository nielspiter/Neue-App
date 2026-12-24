// SVG → JPG in den Bilder-Katalog. Aufruf: node render.js <SVG-Ordner> <Assets.xcassets>
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
(async () => { const [src, assets] = process.argv.slice(2); const b = await chromium.launch(); const pg = await b.newPage({ viewport: { width: 900, height: 675 } });
  for (const f of fs.readdirSync(src).filter(f => f.endsWith('.svg'))) { const n = path.basename(f, '.svg');
    await pg.setContent(`<body style="margin:0">${fs.readFileSync(path.join(src, f), 'utf8').replace('width="1200" height="900"', 'width="900" height="675"')}</body>`);
    const d = path.join(assets, n + '.imageset'); fs.mkdirSync(d, { recursive: true });
    await pg.screenshot({ path: path.join(d, n + '.jpg'), type: 'jpeg', quality: 86 });
    fs.writeFileSync(path.join(d, 'Contents.json'), JSON.stringify({ images: [{ filename: n + '.jpg', idiom: 'universal' }], info: { author: 'xcode', version: 1 } }, null, 2) + '\n'); }
  await b.close(); })();
