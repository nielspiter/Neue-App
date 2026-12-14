// usage: node render.js jobs.json   jobs: [{html, vars, fonts, out, gray}]
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const jobs=JSON.parse(fs.readFileSync(process.argv[2]));const b=await chromium.launch();
const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});
for(const j of jobs){const css=Object.entries(j.vars).map(([k,v])=>k+':'+v).join(';');
await p.setContent(`<!doctype html><html><head><meta charset="utf-8">${j.fonts}<style>:root{${css}}body{margin:0}${j.gray?'body{filter:grayscale(1)}':''}</style></head><body>${j.html}</body></html>`,{waitUntil:'networkidle'});
await p.evaluate(()=>document.fonts.ready);
const ov=await p.evaluate(()=>{const r=document.body.firstElementChild;const out=[];r.querySelectorAll('*').forEach(e=>{const b=e.getBoundingClientRect();if(e.children.length===0&&e.textContent.trim()&&(b.right>391||b.bottom>845))out.push(e.textContent.trim().slice(0,30))});return out});
if(ov.length)console.log('OVERFLOW',j.out,ov.slice(0,5));
await p.screenshot({path:j.out,type:'jpeg',quality:70,clip:{x:0,y:0,width:390,height:844}});}
await b.close();})();
