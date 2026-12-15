const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
(async () => { const dir = path.join(__dirname, 'html'); const out = path.join(__dirname, 'png'); fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const only = process.argv[2];
  for (const f of fs.readdirSync(dir).filter(f => f.endsWith('.html') && (!only || f.startsWith(only)))) {
    await p.goto('file://' + path.join(dir, f)); await p.waitForTimeout(80);
    await p.locator('.ph').screenshot({ path: path.join(out, f.replace('.html', '.png')) }); }
  await b.close(); })();
