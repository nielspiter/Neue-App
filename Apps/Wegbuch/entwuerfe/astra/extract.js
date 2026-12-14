// Zieht Grundstil und 14 HTML-Varianten aus Astras Antwort. Aufruf: node extract.js <astra.md> <zielordner>
const fs=require('fs'),path=require('path');
const src=fs.readFileSync(process.argv[2],'utf8');const out=process.argv[3];
const css=src.match(/```css\n([\s\S]*?)```/)[1];
const fonts='<link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@500;600;700&family=IBM+Plex+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">';
const doc=(title,body)=>`<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=390">
<title>${title}</title>
${fonts}
<style>
${css}
html,body{margin:0;padding:0;background:var(--bg)}
*{box-sizing:border-box}
</style></head><body>
${body}
</body></html>
`;
const re=/### (\d)-([ab]) ([^:]+):[^\n]*\n\n```html\n([\s\S]*?)```/g;let m,list=[];
while((m=re.exec(src))){const n=m[2]==='a'?1:2;const f=`s${m[1]}-astra${n}.html`;fs.writeFileSync(path.join(out,f),doc(`Astra ${m[1]}-${m[2]} ${m[3].trim()}`,m[4]));list.push([f,m[3].trim()]);}
// Stilblatt
const vars=[...css.matchAll(/--([\w-]+):\s*([^;]+);/g)];
const sw=vars.filter(v=>v[2].trim().startsWith('#')).map(v=>`<div style="display:flex;align-items:center;gap:12px;padding:8px 0;border-bottom:var(--hair)"><div style="width:44px;height:44px;background:${v[2]};border:var(--hair)"></div><div><b style="font:600 15px var(--font-num)">--${v[1]}</b><div style="font-size:14px;color:var(--sub)">${v[2]}</div></div></div>`).join('');
const tab=src.match(/\| Gestaltungsmittel[\s\S]*?\n\n/)[0].trim().split('\n').slice(2).map(r=>{const c=r.split('|').map(s=>s.trim());return `<div style="padding:8px 0;border-bottom:var(--hair)"><b style="font-size:15px">${c[1].replace(/\*\*/g,'')}</b><div style="font-size:14px;color:var(--sub);margin-top:2px">${c[2]}</div></div>`}).join('');
const body=`<div style="width:390px;min-height:844px;padding:48px 20px 24px;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="font:700 36px/44px var(--font-head)">Kilometersatz</div>
<div style="font-size:15px;color:var(--sub);margin-top:2px">Grundstil Astra · IBM Plex Sans + Plex Mono</div>
<div style="margin-top:16px;border-top:var(--rule);padding-top:12px;display:flex;justify-content:space-between;align-items:center">
<span style="font-size:23px;font-weight:700">Bonn → Siegburg</span><span style="background:var(--ac);color:var(--onac);padding:7px 8px;font:700 17px var(--font-num)">18 km</span></div>
<div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin-top:12px;text-align:center;font:600 17px/33px var(--font-num)">
<div style="background:var(--ac);border-bottom:var(--rule)">14</div><div style="border-bottom:var(--hair);color:var(--sub)">15</div><div style="background:var(--tint);border-bottom:var(--rule)">16</div><div style="border-bottom:var(--hair);color:var(--sub)">17</div><div style="border-bottom:var(--hair);color:var(--sub)">18</div><div style="background:var(--tint);border-bottom:var(--rule)">19</div><div style="border-bottom:var(--hair);color:var(--sub)">20</div></div>
<div style="margin-top:14px;font:700 15px var(--font-num)">ABCDEFG 0123456789 · 35.186 km</div>
<div style="margin-top:12px;border-top:var(--rule)">${sw}</div>
<div style="margin-top:12px;border-top:var(--rule)">${tab}</div></div>`;
fs.writeFileSync(path.join(out,'stil-astra.html'),doc('Astra Grundstil Kilometersatz',body));
console.log(JSON.stringify(list));
