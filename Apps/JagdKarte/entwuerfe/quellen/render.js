const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const [src, out, filter] = process.argv.slice(2);
  const b = await chromium.launch();
  for (const f of fs.readdirSync(src).filter(f => f.endsWith('.html') && (!filter || f.includes(filter)))) {
    const wide = f.startsWith('Gesamtbild');
    const pg = await b.newPage({ viewport: { width: wide ? 1200 : 390, height: 844 }, deviceScaleFactor: 1 });
    await pg.goto('file://' + path.resolve(src, f), { waitUntil: 'networkidle' }).catch(()=>{});
    await pg.waitForTimeout(300);
    await pg.screenshot({ path: path.join(out, f.replace('.html', '.jpg')), type: 'jpeg', quality: 80 });
    await pg.close();
  }
  await b.close();
})();
