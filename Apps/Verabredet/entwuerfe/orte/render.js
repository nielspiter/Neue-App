const {chromium}=require('/opt/node22/lib/node_modules/playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1200,height:660}});
for(const f of fs.readdirSync('szenen').filter(f=>f.endsWith('.svg'))){await p.setContent('<body style="margin:0">'+fs.readFileSync('szenen/'+f,'utf8'));await p.screenshot({path:'szenen/'+f.replace('.svg','.png')});}
await b.close()})()
