// usage: node render.js jobs.json   jobs: [{html, vars, fonts, out, family, w, h}]
// Prüft je Bild, ob die Google-Schrift wirklich geladen ist (sonst Ersatz 'Segoe UI'/system-ui) und ob Text überläuft.
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const jobs=JSON.parse(fs.readFileSync(process.argv[2]));const b=await chromium.launch();
const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});const fontLog={};
for(const j of jobs){const w=j.w||390,h=j.h||844;await p.setViewportSize({width:w,height:h});
const css=Object.entries(j.vars||{}).map(([k,v])=>k+':'+v).join(';');
await p.setContent(`<!doctype html><html><head><meta charset="utf-8">${j.fonts}<style>:root{${css}}body{margin:0;background:#fff}</style></head><body>${j.html}</body></html>`,{waitUntil:'networkidle'});
await p.evaluate(()=>document.fonts.ready);
if(j.family){const ok=await p.evaluate(f=>[300,400,600].map(w=>document.fonts.check(w+' 20px "'+f+'"')&&[...document.fonts].some(x=>x.family.replace(/"/g,'')===f&&x.status==='loaded')),j.family);fontLog[j.family]=ok;}
const ov=await p.evaluate(([W,H])=>{const out=[];document.querySelectorAll('body *').forEach(e=>{if(e.closest('svg'))return;const r=e.getBoundingClientRect();
 if(e.children.length===0&&e.textContent.trim()){if(r.right>W+1||r.bottom>H+1)out.push('page:'+e.textContent.trim().slice(0,30));
 if(e.scrollWidth>e.clientWidth+1&&getComputedStyle(e).display!=='inline')out.push('wide:'+e.textContent.trim().slice(0,30));}});return out},[w,h]);
if(ov.length)console.log('OVERFLOW',j.out,ov.slice(0,5));
await p.screenshot({path:j.out,type:'jpeg',quality:82,clip:{x:0,y:0,width:w,height:h}});}
console.log('FONTS',JSON.stringify(fontLog));await b.close();})();
