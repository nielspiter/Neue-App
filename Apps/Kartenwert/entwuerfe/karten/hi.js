const {chromium}=require('/opt/node22/lib/node_modules/playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:945,height:1320},deviceScaleFactor:4});
await p.setContent('<body style="margin:0">'+fs.readFileSync('sample-1.svg','utf8')+'</body>');await p.screenshot({path:'hi1.png'});await b.close()})()
