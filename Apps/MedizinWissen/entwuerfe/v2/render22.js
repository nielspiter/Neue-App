const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1702,height:900},deviceScaleFactor:1});
const d=process.argv[2];await p.goto('file://'+d+'/v22.html');await p.screenshot({path:d+'/v22.png'});await b.close()})();
