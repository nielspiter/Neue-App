const { chromium } = require('playwright');
const jobs = require(process.argv[2]);
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  for (const [src, out] of jobs) { await p.goto('file://' + src, { waitUntil: 'networkidle' }); await p.screenshot({ path: out }); }
  await b.close(); console.log('ok', jobs.length);
})();
