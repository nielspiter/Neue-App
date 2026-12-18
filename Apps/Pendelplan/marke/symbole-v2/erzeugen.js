// Symbole v2 (Projektstandard leicht): node erzeugen.js -> <name>.svg, <name>-1024.png, <name>-60.png, uebersicht.png
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const A = '#F47B3B', B = '#4F6BED', INK = '#111318';
const svg = (bg, body) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><rect width="1024" height="1024" fill="${bg}"/>${body}</svg>`;
const S = {
  pendel: (bg, ink) => svg(bg, `<defs><clipPath id="c"><rect x="120" y="392" width="784" height="240" rx="120"/></clipPath></defs>
<g clip-path="url(#c)"><rect x="120" y="392" width="440" height="240" fill="${A}"/><rect x="560" y="392" width="344" height="240" fill="${B}"/></g>
<rect x="544" y="312" width="32" height="400" rx="16" fill="${ink}"/>`),
  zweikreise: (bg, ink) => svg(bg, `<circle cx="402" cy="512" r="230" fill="${A}"/><circle cx="622" cy="512" r="230" fill="${B}" fill-opacity=".92"/>
<path d="M512 310 A230 230 0 0 1 512 714 A230 230 0 0 1 512 310Z" fill="${ink}" opacity=".0"/>`),
  wochen: (bg, ink) => svg(bg, [0,1,2,3,4,5,6].map(i => `<rect x="${172+i*100}" y="372" width="80" height="280" rx="40" fill="${i<3?A:B}"/>`).join('') + `<rect x="${172+3*100-17}" y="322" width="14" height="380" rx="7" fill="${ink}"/>`),
};
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1024, height: 1024 } });
  const shots = [];
  for (const [n, f] of Object.entries(S)) for (const [suf, bg, ink] of [['', '#FFFFFF', INK], ['-dunkel', '#0E0F13', '#F2F3F5']]) {
    const s = f(bg, ink); fs.writeFileSync(path.join(__dirname, `${n}${suf}.svg`), s);
    await p.setViewportSize({ width: 1024, height: 1024 }); await p.setContent(`<body style="margin:0">${s}</body>`);
    await p.screenshot({ path: path.join(__dirname, `${n}${suf}-1024.png`) });
    shots.push(`${n}${suf}-1024.png`);
  }
  await p.setViewportSize({ width: 1100, height: 420 });
  await p.setContent(`<body style="margin:0;background:#E9EAEE;display:flex;flex-wrap:wrap;gap:20px;padding:20px">${shots.map(s => `<div style="text-align:center;font:13px sans-serif"><img src="data:image/png;base64,${fs.readFileSync(path.join(__dirname, s)).toString('base64')}" style="width:160px;border-radius:36px"><br>${s.replace('-1024.png','')}<br><img src="data:image/png;base64,${fs.readFileSync(path.join(__dirname, s)).toString('base64')}" style="width:60px;border-radius:14px"></div>`).join('')}</body>`);
  await p.screenshot({ path: path.join(__dirname, 'uebersicht.png'), fullPage: true });
  await b.close(); console.log('ok');
})();
