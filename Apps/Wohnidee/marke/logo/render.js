// Rendert Logo-Übersicht (hell|dunkel in 180/60/29 px) und je Entwurf einen erfundenen Startbildschirm. Aufruf: node render.js
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const dir = __dirname; const K = ['A','B','C','D'];
const uri = f => 'data:image/svg+xml;base64,' + fs.readFileSync(path.join(dir, f)).toString('base64');
const ic = (src, s) => `<img src="${src}" style="width:${s}px;height:${s}px;border-radius:${s*0.2237}px;display:block">`;
const grid = `<html><body style="margin:0;background:#fff;font:600 22px -apple-system,Helvetica,Arial">` + K.map(k =>
 `<div style="display:flex;align-items:center;gap:28px;padding:22px 30px;border-bottom:1px solid #ddd"><div style="width:40px">${k}</div>` +
 [180,60,29].map(s=>ic(uri(`etapio-${k}-hell.svg`),s)).join('') +
 `<div style="display:flex;align-items:center;gap:28px;background:#111;padding:20px;border-radius:12px">` + [180,60,29].map(s=>ic(uri(`etapio-${k}-dunkel.svg`),s)).join('') + `</div></div>`).join('') + `</body></html>`;
const neutral = ['#d9dde3','#c9d3cf','#e3d9d2','#d2d5e3','#dedede','#cfd8dc','#e0dbe6','#d6e0d6','#e6e0cf','#d5d5d5','#dcd3d3'];
const start = k => `<html><body style="margin:0;width:390px;height:844px;background:linear-gradient(160deg,#a9b8c9,#d9d2c8);font:500 12px -apple-system,Helvetica,Arial;color:#fff">
<div style="padding:70px 24px 0;display:grid;grid-template-columns:repeat(4,60px);gap:30px 26px;justify-content:center">` +
 Array.from({length:16},(_,i)=>{ const me = i===6; const src = me ? uri(`etapio-${k}-hell.svg`) : null;
 return `<div style="text-align:center">${me?ic(src,60):`<div style="width:60px;height:60px;border-radius:13.4px;background:${neutral[i%neutral.length]}"></div>`}<div style="margin-top:5px;text-shadow:0 1px 2px #0005">${me?'Etapio':'App'}</div></div>`}).join('') + `</div></body></html>`;
(async () => { const b = await chromium.launch(); const p = await b.newPage({viewport:{width:1000,height:900}, deviceScaleFactor:1});
 await p.setContent(grid); await p.screenshot({path: path.join(dir,'logo-etapio-entwuerfe.png'), fullPage:true});
 for (const k of K) { await p.setViewportSize({width:390,height:844}); await p.setContent(start(k)); await p.screenshot({path: path.join(dir,`logo-etapio-start-${k}.png`)}); }
 await b.close(); })();
