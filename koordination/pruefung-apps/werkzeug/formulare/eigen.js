const fs=require('fs'),{chromium}=require('playwright');
const src=fs.readFileSync(__dirname+'/MarketWindow.swift','utf8');
const teil=n=>src.match(new RegExp(n+' = #"""\\n([\\s\\S]*?)\\n    """#'))[1];
const fn=teil('fillFunction'),watch=teil('watchFunction');
const px=Buffer.from([0xff,0xd8,0xff,0xd9]).toString('base64');
const P={title:"Levi's 501 Jeans W32",description:"Zeile 1 lang genug\nZeile 2 ok",price:'1299',photos:[px,px],ids:{},condition:'Sehr gut',priceKind:'',location:'1010'};
const T={
'A Suchergebnis mit Preisfilter von/bis':`<header><input name=q placeholder="Suche"></header><aside><h3>Preis</h3><input name=priceFrom placeholder="von"><input name=priceTo placeholder="bis"><h3>PLZ</h3><input name=zip placeholder="PLZ"></aside><main>Treffer</main>`,
'B Nachricht an Verkaeufer':`<h1>Fahrrad</h1><label>Nachricht<textarea name=body></textarea></label><label>Dein Preisvorschlag<input id=offer></label>`,
'C Vinted-Art (Titel, Beschreibe, Preis 0,00 €)':`<label for=title>Titel</label><input id=title name=title placeholder="z. B. Weisses COS Oberteil"><label for=description>Beschreibe deinen Artikel</label><textarea id=description name=description></textarea><label for=price>Preis</label><input id=price name=price placeholder="0,00 €"><input type=file multiple accept="image/*" style="display:none">`,
'D React-gesteuert (Wert wird bei input uebernommen, Preis formatiert)':`<label>Titel<input id=a></label><label>Beschreibung<textarea></textarea></label><label>Preis<input id=c></label><input type=file><script>c.addEventListener('blur',()=>{c.value='1.299,00 €'})</script>`,
'E Preis in zwei Feldern Euro/Cent':`<label>Titel<input></label><label>Beschreibung<textarea></textarea></label><label>Preis Euro<input id=c maxlength=6></label><label>Cent<input id=d maxlength=2></label><input type=file>`,
'F Titel mit Zaehler, Marke davor':`<label>Marke<input id=m></label><label>Titel (0/50)<input id=a maxlength=10></label><label>Beschreibung<textarea></textarea></label><label>Preis<input></label><input type=file>`,
'G Franz. Ricardo':`<label>Titre de l'annonce<input></label><label>Description<textarea></textarea></label><label>Prix de départ<input id=s></label><label>Frais d'expédition - prix<input id=v></label><input type=file>`,
'H Verkaufspreis nach Neupreis':`<label>Titel<input></label><label>Beschreibung<textarea></textarea></label><label>Neupreis<input id=n></label><label>Verkaufspreis<input id=c></label><input type=file>`,
'I Versandkosten-Preis zuerst':`<label>Titel<input></label><label>Beschreibung<textarea></textarea></label><fieldset><legend>Versand</legend><label>Preis<input id=vk></label></fieldset><label>Preis<input id=c></label><input type=file>`,
'J fieldset disabled + aria-hidden Kopie':`<fieldset disabled><label>Titel<input id=x></label></fieldset><label>Titel<input id=a></label><label>Beschreibung<textarea></textarea></label><label>Preis<input></label><input type=file>`,
'K Gewerblich: Beschreibung als input':`<label>Titel<input></label><label>Kurzbeschreibung<input id=k></label><label>Beschreibung<textarea></textarea></label><label>Preis<input></label><input type=file>`,
'L input type=text title mit Suchvorschlag role=combobox':`<label>Titel<input role=combobox aria-autocomplete=list></label><label>Beschreibung<textarea></textarea></label><label>Preis<input inputmode=decimal pattern="[0-9]*"></label><input type=file>`,
};
(async()=>{const b=await chromium.launch();
for(const[n,h]of Object.entries(T)){for(const watchMode of [false]){const g=await b.newPage();await g.setContent('<body>'+h);const js='('+fn+')('+JSON.stringify(P)+')';const r1=await g.evaluate(js),r2=await g.evaluate(js);
const v=await g.evaluate(()=>[...document.querySelectorAll('input:not([type=file]),textarea,select')].map(e=>(e.closest('label')?.firstChild?.textContent||e.name||e.id||'?')+'='+JSON.stringify(e.value)).join(' | '));
console.log('\n'+n,'\n  1:',r1||'(nichts)','2:',r2,'\n ',v);await g.close();}}
// Einseiten-App: zweite Anzeige im selben Fenster, Fotos; und Preisverschlag formatiert "1 299"
let g=await b.newPage();await g.setContent('<body><div id=r></div>');
const form='<label>Titel<input></label><label>Beschreibung<textarea></textarea></label><label>Preis<input></label><input type=file multiple>';
const js='('+fn+')('+JSON.stringify(P)+')';
await g.evaluate(f=>{r.innerHTML=f},form);console.log('SPA 1',await g.evaluate(js));await g.evaluate(f=>{r.innerHTML=f},form);console.log('SPA verworfen, neues Formular',await g.evaluate(js),'Fotos',await g.evaluate(()=>document.querySelector('input[type=file]').files.length),'Knopf',await g.evaluate('('+fn+')('+JSON.stringify({...P,again:true})+')'),'Fotos',await g.evaluate(()=>document.querySelector('input[type=file]').files.length));
// Rich-Text: Editor formatiert + Zeilen, zweiter Lauf
await g.setContent('<body><div aria-label=Beschreibung contenteditable=true style="min-height:60px"></div>');console.log('RTE',await g.evaluate(js),await g.evaluate(js),JSON.stringify(await g.evaluate(()=>document.querySelector('[contenteditable]').innerText)));
// Nutzer ändert Beschreibung im Editor/Preis nachträglich -> bleibt?
await g.setContent('<body>'+form);await g.evaluate(watch.replace('window.webkit.messageHandlers.wwFormular.postMessage','(()=>{})'));await g.evaluate(js);await g.fill('textarea','eigener Text');console.log('eigener Text',await g.evaluate('('+fn+')('+JSON.stringify({...P,again:true})+')'),await g.evaluate(()=>document.querySelector('textarea').value));
await b.close()})();
