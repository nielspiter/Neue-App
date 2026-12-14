// Rendert astra/html/*.html zu astra/bilder/*.jpg (390×844) und eine Übersichtstafel je Stil.
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
(async () => {
  const H = path.join(__dirname, 'html'), O = path.join(__dirname, 'bilder'); fs.mkdirSync(O, { recursive: true });
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  for (const f of fs.readdirSync(H).filter(f => f.endsWith('.html')).sort()) {
    await p.goto('file://' + path.join(H, f)); await p.waitForTimeout(400);
    await p.screenshot({ path: path.join(O, f.replace('.html', '.jpg')), type: 'jpeg', quality: 85 });
  }
  for (const stil of ['luftlinie', 'stillgrau']) {
    const imgs = fs.readdirSync(O).filter(f => f.endsWith('-' + stil + '.jpg') && !f.startsWith('tafel')).sort();
    const html = '<body style="margin:0;background:#E5E7EB;display:grid;grid-template-columns:repeat(7,390px);gap:16px;padding:16px;font:14px sans-serif">' +
      imgs.map(i => `<div><div>${i.split('-' + stil)[0]}</div><img src="file://${path.join(O, i)}" width=390></div>`).join('') + '</body>';
    const t = await b.newPage({ viewport: { width: 7 * 406 + 16, height: 2 * 880 + 40 }, deviceScaleFactor: 0.5 }); fs.writeFileSync(path.join(O,'_t.html'),html); await t.goto('file://'+path.join(O,'_t.html')); await t.waitForTimeout(500);
    await t.screenshot({ path: path.join(O, 'tafel-' + stil + '.jpg'), type: 'jpeg', quality: 70, fullPage: true }); await t.close(); fs.unlinkSync(path.join(O,'_t.html'));
  }
  await b.close();
})();
