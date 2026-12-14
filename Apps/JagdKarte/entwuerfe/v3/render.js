const {chromium}=require('playwright');const fs=require('fs');
const base='/home/user/Neue-App/Apps/JagdKarte/entwuerfe/v3/';
const st=JSON.parse(fs.readFileSync(base+'stile.json'));
const sc=[...JSON.parse(fs.readFileSync(base+'screens-1.json')),...JSON.parse(fs.readFileSync(base+'screens-2.json'))];
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:6*400+20,height:900}});
for(const [i,s] of st.entries()){
 const vars=Object.entries(s.vars).map(([k,v])=>`${k}:${v}`).join(';');
 const cells=sc.map(x=>{const v=x.varianten.find(v=>v.marke=='empfehlung');return `<div style="display:inline-block;vertical-align:top;margin:4px">${v.html}</div>`}).join('');
 await p.setContent(`<html><head>${s.fonts||''}</head><body style="margin:0;background:#888"><div style="${vars};white-space:nowrap">${cells}</div></body></html>`,{waitUntil:'networkidle'});
 await p.screenshot({path:`stil${i+1}.png`});}
// all variants of each screen in recommended style
const r=st.find(s=>s.marke=='empfehlung');const vars=Object.entries(r.vars).map(([k,v])=>`${k}:${v}`).join(';');
for(const [j,x] of sc.entries()){await p.setViewportSize({width:5*400+20,height:900});
 await p.setContent(`<html><head>${r.fonts||''}</head><body style="margin:0;background:#888"><div style="${vars};white-space:nowrap">${x.varianten.map(v=>`<div style="display:inline-block;vertical-align:top;margin:4px">${v.html}</div>`).join('')}</div></body></html>`,{waitUntil:'networkidle'});
 await p.screenshot({path:`bs${j+1}.png`});}
await b.close();})();
