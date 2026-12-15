// Runde 2: Finalisten auf bunten, realistischen Startbildschirmen (Astra-Hinweis Runde 1). Aufruf: node render2.js
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const dir = __dirname; const K = ['D','D2','D3','E'];
const uri = f => 'data:image/svg+xml;base64,' + fs.readFileSync(path.join(dir, f)).toString('base64');
const ic = (src, s) => `<img src="${src}" style="width:${s}px;height:${s}px;border-radius:${s*0.2237}px;display:block">`;
const grid = `<html><body style="margin:0;background:#fff;font:600 22px -apple-system,Helvetica,Arial">` + K.map((k,i) =>
 `<div style="display:flex;align-items:center;gap:28px;padding:22px 30px;border-bottom:1px solid #ddd"><div style="width:40px">${'PQRS'[i]}</div>` +
 [180,60,29].map(s=>ic(uri(`etapio-${k}-hell.svg`),s)).join('') +
 `<div style="display:flex;align-items:center;gap:28px;background:#111;padding:20px;border-radius:12px">` + [180,60,29].map(s=>ic(uri(`etapio-${k}-dunkel.svg`),s)).join('') + `</div></div>`).join('') + `</body></html>`;
// Bunte Nachbarn wie echte Apps: kräftige Flächen mit einfachem weißem Zeichen.
const nb = [['#FF3B30','c'],['#34C759','r'],['#007AFF','t'],['#FF9500','c'],['#5856D6','r'],['#FFFFFF','tk'],['#000000','c'],['#FFCC00','tk'],['#AF52DE','t'],['#30B0C7','r'],['#FF2D55','c'],['#1C1C1E','t'],['#E5E5EA','rk'],['#0A84FF','c'],['#64D2FF','r'],['#8E8E93','t']];
const glyph = ([bg,g]) => { const col = g.endsWith('k') ? '#222' : '#fff'; const s = g[0];
 const inner = s==='c' ? `<circle cx="30" cy="30" r="13" fill="none" stroke="${col}" stroke-width="5"/>` : s==='r' ? `<rect x="17" y="19" width="26" height="22" rx="4" fill="${col}"/>` : `<path d="M30 15 L45 43 H15 Z" fill="${col}"/>`;
 return `<svg width="60" height="60" style="border-radius:13.4px;background:${bg};display:block">${inner}</svg>`; };
const start = (k, dark) => `<html><body style="margin:0;width:390px;height:520px;background:${dark?'linear-gradient(160deg,#1b2233,#3a2a3f)':'linear-gradient(160deg,#f7c9a8,#9cc3e8)'};font:500 12px -apple-system,Helvetica,Arial;color:#fff">
<div style="padding:50px 24px 0;display:grid;grid-template-columns:repeat(4,60px);gap:30px 26px;justify-content:center">` +
 Array.from({length:16},(_,i)=>{ const me = i===6;
 return `<div style="text-align:center">${me?ic(uri(`etapio-${k}-${dark?'dunkel':'hell'}.svg`),60):glyph(nb[i])}<div style="margin-top:5px;text-shadow:0 1px 2px #0006">${me?'Etapio':'App'}</div></div>`}).join('') + `</div></body></html>`;
(async () => { const b = await chromium.launch(); const p = await b.newPage({viewport:{width:1000,height:900}});
 await p.setContent(grid); await p.screenshot({path: path.join(dir,'logo-etapio-r2-entwuerfe.png'), fullPage:true});
 await p.setViewportSize({width:390,height:520});
 for (const [i,k] of K.entries()) for (const dark of [false,true]) { await p.setContent(start(k,dark)); await p.screenshot({path: path.join(dir,`logo-etapio-r2-start-${'PQRS'[i]}-${dark?'dunkel':'hell'}.png`)}); }
 await b.close(); })();
