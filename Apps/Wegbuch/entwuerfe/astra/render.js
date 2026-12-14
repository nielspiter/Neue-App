// Rendert alle HTML-Dateien in <ordner> nach <ordner>/bilder (390x844, Faktor 1). Aufruf: node render.js $(pwd)
const {chromium}=require('playwright');const fs=require('fs'),path=require('path');
const dir=process.argv[2];
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});
for(const f of fs.readdirSync(dir).filter(f=>f.endsWith('.html')).sort()){
 await p.goto('file://'+path.join(dir,f),{waitUntil:'networkidle'});await p.evaluate(()=>document.fonts.ready);
 const ok=await p.evaluate(()=>document.fonts.check('16px "IBM Plex Sans"'));
 const over=await p.evaluate(()=>{const r=[];document.querySelectorAll('.ph *').forEach(e=>{if(e.scrollWidth>e.clientWidth+1&&getComputedStyle(e).overflow!=='visible')r.push(e.tagName)});return document.documentElement.scrollWidth});
 await p.screenshot({path:path.join(dir,'bilder',f.replace('.html','.png')),fullPage:f.startsWith('stil')});
 console.log(f,'font',ok,'docW',over);}
await b.close();})();
