// Übersicht + Probebild Startbildschirm (60 px) je Logo. NODE_PATH=$(npm root -g) node render_logos.js
const { chromium } = require('playwright'); const fs = require('fs');
const keys = ['A','B','C','D'];
const svg = (k,m) => 'data:image/svg+xml;base64,' + Buffer.from(fs.readFileSync(`logo/claude-${k}-${m}.svg`)).toString('base64');
const others = ['#2F9E5B','#E8B400','#7A3FD1','#D9363E','#1D9BF0','#FF7A00','#3C3C43','#00A3A3','#C2185B','#5D7B2A','#8E6E53'];
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1100, height: 560 } });
  let h = '<body style="margin:0;font:14px sans-serif;display:flex;gap:24px;padding:24px;background:#ddd">';
  for (const k of keys) h += `<div style="text-align:center"><b>${k}</b><br><img src="${svg(k,'hell')}" width=180 style="border-radius:40px"><br><img src="${svg(k,'dunkel')}" width=180 style="border-radius:40px"><br><img src="${svg(k,'hell')}" width=60 style="border-radius:13px"> <img src="${svg(k,'dunkel')}" width=60 style="border-radius:13px"></div>`;
  await p.setContent(h + '</body>'); await p.screenshot({ path: 'logo/uebersicht.png' });
  await p.setViewportSize({ width: 390, height: 420 });
  for (const k of keys) for (const m of ['hell','dunkel']) {
    let g = `<body style="margin:0;background:${m=='hell'?'linear-gradient(#9fb7d9,#c8d3e6)':'#111'};padding:28px 22px;display:grid;grid-template-columns:repeat(4,60px);gap:30px 33px;font:11px -apple-system,sans-serif;color:${m=='hell'?'#111':'#eee'}">`;
    for (let i = 0; i < 12; i++) g += i == 5 ? `<div style="text-align:center"><img src="${svg(k,m)}" width=60 style="border-radius:13px;display:block"><span>Recallo</span></div>` : `<div style="text-align:center"><div style="width:60px;height:60px;border-radius:13px;background:${others[i%11]}"></div><span>App</span></div>`;
    await p.setContent(g + '</body>'); await p.screenshot({ path: `logo/start-${k}-${m}.png` });
  }
  await b.close();
})();
