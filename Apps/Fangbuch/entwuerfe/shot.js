const { chromium } = require('playwright');
(async () => {
  const file = process.argv[2];
  const out = process.argv[3];
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1400, height: 1000 }, deviceScaleFactor: 1 });
  await p.goto('file://' + file);
  await p.waitForTimeout(500);
  const secs = ['heute', 'fang', 'leiste', 'liste', 'statistik', 'beiss', 'ich'];
  let count = 0;
  for (const s of secs) {
    const devs = await p.$$('#s-' + s + ' .dev');
    for (let i = 0; i < devs.length; i++) {
      await devs[i].screenshot({ path: out + '/' + s + '-' + (i + 1) + '.jpg', type: 'jpeg', quality: 80 });
      count++;
    }
  }
  const g = await p.$('#grunddesign');
  if (g) await g.screenshot({ path: out + '/grunddesign.jpg', type: 'jpeg', quality: 80 });
  console.log(count);
  await b.close();
})();
