const { chromium } = require('playwright');
const fs=require('fs'), path=require('path');
const M='/home/user/Neue-App/Apps/Wegbuch/marke/';
// blinde Zuordnung (Seed fest): X-Nummer -> Datei
const map={X1:'logo-astra-C.svg',X2:'logo-claude-2.svg',X3:'logo-astra-A.svg',X4:'logo-claude-1.svg',X5:'logo-astra-D.svg',X6:'logo-claude-3.svg',X7:'logo-astra-B.svg'};
fs.writeFileSync(process.argv[2]+'/sym-zuordnung.json',JSON.stringify(map,null,1));
const uri=f=>'data:image/svg+xml;base64,'+Buffer.from(fs.readFileSync(M+f,'utf8').replace(/<title>.*?<\/title>/s,'').replace(/<!--.*?-->/gs,'')).toString('base64');
const row=(k,f)=>`<div class=r><b>${k}</b>${[180,60,40,29].map(s=>`<img src="${uri(f)}" style="width:${s}px;height:${s}px;border-radius:${s*0.2237}px">`).join('')}
<span class=d>${[60,40].map(s=>`<img src="${uri(f)}" style="width:${s}px;height:${s}px;border-radius:${s*0.2237}px">`).join('')}</span></div>`;
const html=`<!doctype html><meta charset=utf-8><style>body{margin:0;padding:20px;font:20px Arial;background:#C9D1D8;width:760px}
.r{display:flex;align-items:center;gap:18px;margin:10px 0}.r b{width:44px}.d{background:#111418;padding:10px;display:flex;gap:14px;align-items:center}</style>
${Object.entries(map).map(([k,f])=>row(k,f)).join('')}`;
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:800,height:300}});await p.setContent(html);
await p.screenshot({path:process.argv[2]+'/symbole-blind.png',fullPage:true});await b.close();})();
