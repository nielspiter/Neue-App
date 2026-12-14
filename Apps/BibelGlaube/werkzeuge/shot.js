const {chromium}=require('playwright');const fs=require('fs');const path=require('path');
(async()=>{const [src,out]=process.argv.slice(2);fs.mkdirSync(out,{recursive:true});const b=await chromium.launch();
for(const f of fs.readdirSync(src).filter(f=>f.endsWith('.html'))){const w=f.startsWith('Gesamtbild')?1170:390;
const p=await b.newPage({viewport:{width:w,height:844},deviceScaleFactor:1});await p.goto('file://'+path.join(src,f));await p.waitForTimeout(700);
await p.screenshot({path:path.join(out,f.replace('.html','.png'))});await p.close();}await b.close();})();
