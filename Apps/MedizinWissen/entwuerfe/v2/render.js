// Rendert den Nachbau in drei Akzentfarben (A Himmelblau = bisher, B Klee, C Orchidee).
const {chromium}=require('playwright');const fs=require('fs');
const V={a:{blue:'#1A8FE3',soft:'#E6F3FC',sh:'rgba(26,143,227,.35)'},b:{blue:'#12A150',soft:'#E3F5EA',sh:'rgba(18,161,80,.35)'},c:{blue:'#C2309F',soft:'#FAE6F5',sh:'rgba(194,48,159,.35)'}};
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1286,height:900},deviceScaleFactor:1});
const src=fs.readFileSync(__dirname+'/nachbau.html','utf8');
for(const [k,v] of Object.entries(V)){
 const html=src.replace('--blue:#1A8FE3',`--blue:${v.blue}`).replace('--soft:#E6F3FC',`--soft:${v.soft}`).replace('rgba(26,143,227,.35)',v.sh);
 fs.writeFileSync(`${__dirname}/nachbau-${k}.html`,html);
 await p.goto(`file://${__dirname}/nachbau-${k}.html`);await p.screenshot({path:`${__dirname}/variante-${k}.png`});}
await b.close()})();
