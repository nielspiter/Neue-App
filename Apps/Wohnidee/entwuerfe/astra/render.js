// Rendert Astras Varianten (astra.json) im eigenen Stil „Webkante“ und im Grundstil „Grundriss“: node astra/render.js
const {chromium}=require('playwright');const fs=require('fs');const path=require('path');
const A=JSON.parse(fs.readFileSync(path.join(__dirname,'astra.json')));
const G=JSON.parse(fs.readFileSync(path.join(__dirname,'..','v4','varianten.json'))).stile.find(s=>s.key==='grundriss');
const out=path.join(__dirname,'bilder');fs.mkdirSync(out,{recursive:true});
const fam=f=>(Array.isArray(f)?f.map(x=>x.replace(/ /g,'+')).join('&family='):String(f));
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:390,height:844}});
for(const st of [Object.assign({},A.stil),G]){const vars=Object.entries(st.vars).map(([k,v])=>k+':'+v).join(';');
 for(const v of A.varianten){const html=`<!doctype html><html><head><meta charset=utf-8><link href="https://fonts.googleapis.com/css2?family=${fam(st.fonts)}&display=swap" rel=stylesheet><style>body{margin:0}</style></head><body><div style="${vars}">${v.html}</div></body></html>`;
  await p.setContent(html,{waitUntil:'networkidle'}).catch(()=>{});await p.waitForTimeout(150);
  const name=st.key+'-'+v.bildschirm.replace(/[^A-Za-zÄÖÜäöü]/g,'')+'-'+v.kuerzel+'.jpg';
  await p.screenshot({path:path.join(out,name),type:'jpeg',quality:80,clip:{x:0,y:0,width:390,height:844}});}}
await b.close();})();
