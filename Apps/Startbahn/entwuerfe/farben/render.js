// Farb-Alternativen zum eingebauten Stand: Start und Rechte mit anderem Akzent. Aufruf: node Apps/Startbahn/entwuerfe/farben/render.js
const { chromium } = require('playwright');
const path = require('path');
const farben = {
  gruen:    { accent: '#2F7A14', tint: '#EEF6E9' }, // gewählt: Rollfeld-Grün
  schwarz:  { accent: '#111418', tint: '#EEF0F3' }, // Monochrom
  fuchsia:  { accent: '#C0177A', tint: '#FBE8F2' }, // schmale freie Lücke 302–328°
  bernstein:{ accent: '#B45309', tint: '#FDF1E4' }, // Orange-Gelb-Lücke
};
(async () => {
  const b = await chromium.launch();
  const pg = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  for (const [name, f] of Object.entries(farben)) for (const s of ['start', 'rechte']) {
    await pg.goto('file://' + path.join(__dirname, '..', 'gebaut', s + '.html'), { waitUntil: 'networkidle' });
    await pg.addStyleTag({ content: `:root{--accent:${f.accent} !important;--good:${f.accent} !important;--tint:${f.tint} !important;}` });
    await pg.evaluate(() => document.fonts.ready);
    await pg.waitForTimeout(250);
    await pg.screenshot({ path: path.join(__dirname, `${s}-${name}.png`) });
    console.log('ok', s, name);
  }
  await b.close();
})();
