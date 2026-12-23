// Prüft das Ausfüllen (Sources/MarketWindow.swift, `fillFunction`) in einem echten Browser an NACHGEBAUTEN Formularen.
// Beweist nicht, dass die echten Seiten der Börsen genauso aussehen. Aufruf: node qa/boersen-formulare.js Sources/MarketWindow.swift
const fs=require('fs'),{chromium}=require('playwright');
const src=fs.readFileSync(process.argv[2],'utf8'); const m=src.match(/fillFunction = #"""\n([\s\S]*?)\n    """#/); const fn=m[1];
const px=Buffer.from([0xff,0xd8,0xff,0xd9]).toString('base64');
const P={title:'Levi\'s "501" Jeans W32',description:"Zeile 1\nZeile 2 'ok'",price:'28,50',photos:[px,px,px],ids:{},condition:'Sehr gut',priceKind:'VB',location:'1010'};
const KA={title:'ad-title',description:'ad-description',price:'ad-price-amount',priceKind:'ad-price-type',location:'ad-zip-code'};
const kopf='<header><input id=s placeholder="Was suchst du? Titel, Beschreibung"></header>';
const F={
 'Feste Kennungen (Kleinanzeigen-Art)':[kopf+'<input id=ad-title><textarea id=ad-description></textarea><input id=ad-price-amount><select id=ad-price-type><option value=F>Festpreis<option value=V>VB</select><input id=ad-zip-code><input type=file multiple accept="image/*">',{...P,ids:KA},'title,description,price,location,priceKind,photos'],
 'Nur Beschriftungen':[kopf+'<label for=a>Titel*</label><input id=a><label>Untertitel<input id=u></label><label for=b>Beschreibung</label><textarea id=b></textarea><label>Versandpreis<input id=v></label><label>Verkaufspreis<input id=c type=number step=0.01></label><label>Zustand<select id=z><option>Bitte wählen<option>Sehr gut</select></label><input type=file multiple>',P,'title,description,price,condition,photos'],
 'Baukasten-Seite mit Textfeld ohne Eingabefeld':[kopf+'<span id=l1>Titel der Anzeige</span><input aria-labelledby=l1><span id=l2>Beschreibung</span><div contenteditable=true aria-labelledby=l2 style="min-height:40px;white-space:pre-wrap"></div><input aria-label="Preis in €"><input type=file accept="image/png,image/jpeg">',P,'title,description,price,photos'],
 'Anmeldeseite':['<input name=email aria-label="E-Mail oder Titel"><input type=password>',P,'login'],
 'Nur Suchfeld':[kopf+'<input type=search name=title>',P,''],
 'Schon vom Nutzer ausgefüllt':['<input name=title value="Mein eigener Titel"><textarea name=description></textarea><input name=price>',P,'description,price'],
 'Ohne Preis: Preisfeld bleibt leer (Runde 4)':['<input name=title><textarea name=description></textarea><input id=v name=price>',{...P,price:'',priceOpen:true},'title,description'],
 'Eigene Wahl in Listen bleibt (Runde 4)':['<input name=title><textarea name=description></textarea><label>Zustand<select id=w data-ww-nutzer=1><option>Bitte wählen<option selected>Gut<option>Sehr gut</select></label>',P,'title,description'],
 'Titel mit Längengrenze':['<input name=title maxlength=15><textarea name=description></textarea>',P,'title,description'],
};
(async()=>{const b=await chromium.launch();let bad=0;
 for(const[n,[html,p,want]]of Object.entries(F)){const g=await b.newPage();await g.setContent('<body>'+html+'<button id=los onclick="window.X=1">Absenden</button>');
  // Baukasten-Seiten merken sich den Wert über einen eigenen Setter und hören auf „input“
  await g.evaluate(()=>{window.gehoert=0;document.addEventListener('input',()=>window.gehoert++)});
  const js='('+fn+')('+JSON.stringify(p)+')';const r1=await g.evaluate(js),r2=await g.evaluate(js);
  const st=await g.evaluate(()=>({s:document.querySelector('header input')?.value||'',x:!!window.X,u:document.getElementById('u')?.value||'',v:document.getElementById('v')?.value||'',fotos:document.querySelector('input[type=file]')?.files.length,g:window.gehoert,t:document.querySelector('[name=title]')?.value,w:document.getElementById('w')?.value}));
  const srt=x=>x.split(',').sort().join();const ok=srt(r1)===srt(want)&&srt(r2)===srt(want)&&!st.s&&!st.x&&!st.u&&!st.v&&(!st.w||st.w==='Gut')&&(n[0]!=='S'||st.t==='Mein eigener Titel');if(!ok)bad++;console.log(ok?'OK    ':'FEHLER',n,'→',r1||'(nichts)',ok?'':JSON.stringify({r2,st,want}));await g.close();}
 await b.close();process.exit(bad?1:0)})();
