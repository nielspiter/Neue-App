// node Apps/Vorfahrt/marke/render.js  – erzeugt 1024/60-px-Bilder, Vergleich und Startbildschirm-Probe
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const dir = __dirname, out = path.join(dir, 'bilder'); fs.mkdirSync(out, { recursive: true });
const name = process.argv[2] || 'Name';
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ deviceScaleFactor: 1 });
  const svgs = fs.readdirSync(dir).filter(f => /^logo-.*\.svg$/.test(f));
  for (const f of svgs) {
    const svg = fs.readFileSync(path.join(dir, f), 'utf8');
    for (const s of [1024, 60]) {
      await p.setViewportSize({ width: s, height: s });
      await p.setContent(`<body style="margin:0">${svg.replace('<svg ', `<svg width="${s}" height="${s}" `)}</body>`);
      await p.screenshot({ path: path.join(out, f.replace('.svg', `-${s}.png`)) });
    }
  }
  const icon = (f, s) => `<div style="width:${s}px;height:${s}px;border-radius:${s*0.225}px;overflow:hidden">${fs.readFileSync(path.join(dir,f),'utf8').replace('<svg ',`<svg width="${s}" height="${s}" `)}</div>`;
  const rows = svgs.filter(f=>!f.includes('-hell')).sort().map(f => `<div style="display:flex;gap:24px;align-items:end;margin:16px">${[180,60,40,29].map(s=>icon(f,s)).join('')}${[180,60,40,29].map(s=>icon(f.replace('.svg','-hell.svg'),s)).join('')}<span style="color:#888;font:14px sans-serif">${f}</span></div>`).join('');
  await p.setViewportSize({ width: 1100, height: 700 });
  await p.setContent(`<body style="margin:0;background:#fff">${rows}</body>`); await p.screenshot({ path: path.join(out, 'vergleich-claude-symbole.png'), fullPage: true });
  for (const f of svgs.filter(f=>!f.includes('-hell'))) {
    const ph = ['#5B8DEF','#E9A23B','#53B87A','#D95D5D','#8E6FD8','#4AB3C4','#C9C9C9','#E46FA8','#7A8B99','#F0C94A','#6CC3A0'];
    let cells = ph.map((c,i)=>`<div style="text-align:center"><div style="width:60px;height:60px;border-radius:13.5px;background:${c};opacity:.85"></div><div style="font:11px -apple-system,sans-serif;color:#fff;margin-top:5px">App ${i+1}</div></div>`);
    cells.splice(5,0,`<div style="text-align:center">${icon(f,60)}<div style="font:11px -apple-system,sans-serif;color:#fff;margin-top:5px">${name}</div></div>`);
    await p.setViewportSize({ width: 390, height: 520 });
    await p.setContent(`<body style="margin:0;background:linear-gradient(#24344d,#4a3a5e);height:520px"><div style="display:grid;grid-template-columns:repeat(4,60px);gap:28px 30px;padding:70px 27px">${cells.join('')}</div></body>`);
    await p.screenshot({ path: path.join(out, f.replace('logo-','startbildschirm-').replace('.svg','.png')) });
  }
  await b.close();
})();
