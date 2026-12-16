// Zeichnet die gebauten Platz-1-Varianten im leichten Grundstil (v5/stil.json): node v5/render.js
const {chromium}=require('playwright');const fs=require('fs');const path=require('path');
const S=JSON.parse(fs.readFileSync(path.join(__dirname,'stil.json')));
const V4=JSON.parse(fs.readFileSync(path.join(__dirname,'..','v4','varianten.json'))).varianten;
const AS=JSON.parse(fs.readFileSync(path.join(__dirname,'..','astra','astra.json'))).varianten;
const pick=[['Startseite','M',V4],['Stil und Budget','Astra-A1',AS],['Ergebnis','P1',V4],['Menüleiste','P1',V4],['Meine Räume','Astra-A1',AS],['Fahrplan','M',V4],['Profil','V2',V4]];
const css=`body{margin:0}`;
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:390,height:844}});
const vars=Object.entries(S.vars).map(([k,v])=>k+':'+v).join(';');
for(const [scr,k,src] of pick){const v=src.find(x=>x.bildschirm===scr&&x.kuerzel===k);if(!v){console.log('fehlt',scr,k);continue}
 // Großbuchstaben-Etiketten und Schreibmaschinen-Optik abschalten (Standard: keine Versalien-Etiketten)
 const html=v.html.replace(/text-transform:\s*uppercase/g,'text-transform:none').replace(/letter-spacing:[^;"]+/g,'letter-spacing:0');
 await p.setContent(`<!doctype html><html><head><meta charset=utf-8><link href="https://fonts.googleapis.com/css2?family=${S.fonts}&display=swap" rel=stylesheet><style>${css}</style></head><body><div style="${vars}">${html}</div></body></html>`,{waitUntil:'networkidle'}).catch(()=>{});
 await p.waitForTimeout(200);await p.screenshot({path:path.join(__dirname,'bilder',`leicht-${scr.replace(/[^A-Za-zÄÖÜäöü]/g,'')}-${k}.jpg`),type:'jpeg',quality:82});}
await b.close();})();
