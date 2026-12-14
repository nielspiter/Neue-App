// Rendert jede Variante einzeln als Bild (390x844) je Grundstil: node render.js [stil|alle]
const {chromium}=require('playwright');const fs=require('fs');const path=require('path');
const D=JSON.parse(fs.readFileSync(path.join(__dirname,'varianten.json')));
const want=process.argv[2]||'grundriss';const out=path.join(__dirname,'bilder');fs.mkdirSync(out,{recursive:true});
const fonts=D.stile.map(s=>s.fonts).join('&family=');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});
for(const st of D.stile){ if(want!=='alle'&&st.key!==want)continue;
 const vars=Object.entries(st.vars).map(([k,v])=>k+':'+v).join(';');
 for(const v of D.varianten){ if(v.marke==='marktfuehrer'&&st.key!=='grundriss')continue;
  const html=`<!doctype html><html><head><meta charset=utf-8><link href="https://fonts.googleapis.com/css2?family=${fonts}&display=swap" rel=stylesheet><style>body{margin:0}</style></head><body><div style="${vars}">${v.html}</div></body></html>`;
  await p.setContent(html,{waitUntil:'networkidle'}).catch(()=>{});await p.waitForTimeout(150);
  const name=(v.marke==='marktfuehrer'?'':st.key+'-')+v.bildschirm.replace(/[^A-Za-zÄÖÜäöü]/g,'')+'-'+v.kuerzel+'.jpg';
  await p.screenshot({path:path.join(out,name),type:'jpeg',quality:80,clip:{x:0,y:0,width:390,height:844}});}}
await b.close();})();
