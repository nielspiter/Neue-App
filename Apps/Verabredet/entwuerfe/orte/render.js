const {chromium}=require('/opt/node22/lib/node_modules/playwright');const fs=require('fs'),d=process.argv[2];
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1200,height:1020}});
for(const f of fs.readdirSync(d).filter(f=>f.endsWith('.svg'))){await p.setContent('<body style="margin:0">'+fs.readFileSync(d+'/'+f,'utf8'));await p.screenshot({path:d+'/'+f.replace('.svg','.png')});}
await b.close()})()
