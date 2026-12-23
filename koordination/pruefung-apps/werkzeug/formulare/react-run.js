const fs=require('fs'),{chromium}=require('playwright');
const pick=(s,n)=>s.match(new RegExp(n+' = #"""\\n([\\s\\S]*?)\\n    """#'))[1];
const src=fs.readFileSync('../MarketWindow.swift','utf8');const fn=pick(src,'fillFunction'),watch=pick(src,'watchFunction');
const px=Buffer.from([255,216,255,217]).toString('base64');const P={title:"Levi's 501",description:"Zeile 1 lang genug",price:'28',photos:[px,px],ids:{},condition:'',priceKind:'',location:''};
(async()=>{const b=await chromium.launch();for(const delay of [0,1500,3000]){const g=await b.newPage();let runs=[];
await g.exposeFunction('wwMeldung',async()=>{runs.push(await g.evaluate('('+fn+')('+JSON.stringify(P)+')'))});
await g.setContent('<body><div id=root>'+fs.readFileSync('html.txt','utf8').trim()+'</div>');await g.addScriptTag({path:'client.js'});
await g.evaluate(()=>{window.webkit={messageHandlers:{wwFormular:{postMessage:()=>window.wwMeldung()}}}});
if(!delay)await g.evaluate('start()');await g.evaluate(watch);if(delay){await g.waitForTimeout(delay);await g.evaluate('start()');}
await g.waitForTimeout(3000);await g.click('#k');await g.waitForTimeout(6000);
const st=()=>g.evaluate(()=>({sichtbar:[t.value,d.value,p.value,f.files.length],seite:o.textContent}));
console.log('React startet nach',delay,'ms; Meldungen',runs,await st());
await g.evaluate('('+fn+')('+JSON.stringify({...P,again:true})+')');await g.waitForTimeout(300);console.log('  nach Knopf',await st());await g.close();}
await b.close()})()
