const {chromium}=require('playwright');const R=require(process.argv[2]);
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});
for(const r of R){await p.setContent(`<!doctype html><html><head><meta charset="utf-8"><link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"><style>:root{${r.css}}body{margin:0}${r.base}</style></head><body>${r.html}</body></html>`,{waitUntil:'networkidle'});
await p.evaluate(()=>document.fonts.ready);await p.locator('body > div').first().screenshot({path:r.file,type:'jpeg',quality:82});}
await b.close();console.log('ok',R.length)})();
