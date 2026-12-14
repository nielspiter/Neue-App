// node render.js jobs.json  -> jobs: [{out, vars, fonts, html, gray}]
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const jobs=JSON.parse(fs.readFileSync(process.argv[2]));const b=await chromium.launch();
const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});
for(const j of jobs){const v=Object.entries(j.vars).map(([k,x])=>k+':'+x).join(';');
const doc=`<!doctype html><html><head><meta charset="utf-8"><link href="https://fonts.googleapis.com/css2?${j.fonts}&display=swap" rel="stylesheet"><style>:root{${v}}body{margin:0}${j.gray?'html{filter:grayscale(1)}':''}</style></head><body>${j.html}</body></html>`;
await p.setContent(doc,{waitUntil:'networkidle',timeout:20000}).catch(()=>{});await p.evaluate(()=>document.fonts.ready);
const o={path:j.out,clip:{x:0,y:0,width:390,height:844}};if(j.out.endsWith('.jpg')){o.type='jpeg';o.quality=70}
await p.screenshot(o);}
await b.close()})();
