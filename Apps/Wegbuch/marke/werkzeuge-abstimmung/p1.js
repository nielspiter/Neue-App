const { chromium } = require('playwright');const fs=require('fs');
const M='/home/user/Neue-App/Apps/Wegbuch/marke/';
const f=['logo-platz1-strassenbuch.svg','logo-platz1-strassenbuch-schwarz.svg','logo-platz1-strassenbuch-dunkel.svg','logo-platz1-strassenbuch-getoent.svg','logo-astra-A.svg','logo-claude-1.svg'];
const uri=x=>'data:image/svg+xml;base64,'+Buffer.from(fs.readFileSync(M+x)).toString('base64');
const html=`<!doctype html><body style="margin:0;padding:16px;background:#C9D1D8;font:14px Arial;width:740px">`+f.map(x=>`<div style="display:flex;gap:16px;align-items:center;margin:8px 0">${[180,60,40,29].map(s=>`<img src="${uri(x)}" style="width:${s}px;border-radius:${s*.2237}px">`).join('')}<span style="background:#111;padding:8px;display:flex;gap:10px">${[60,29].map(s=>`<img src="${uri(x)}" style="width:${s}px;border-radius:${s*.2237}px">`).join('')}</span><small>${x}</small></div>`).join('');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:780,height:300}});await p.setContent(html);await p.waitForTimeout(200);
await p.screenshot({path:M+'bilder/vergleich-platz1-strassenbuch.png',fullPage:true});await b.close();})();
