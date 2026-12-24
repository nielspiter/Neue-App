// Schwierige NACHGEBAUTE Formulare (Nachprüfung 22.12.2026, N1/N3/N4): iframe, Shadow DOM, Textfelder ohne Beschriftung, späte und
// mehrstufige Formulare. Der Beobachter der App (`watchFunction`) stößt das Ausfüllen an, wie im Fenster.
// Beweist nicht, dass die echten Seiten der Börsen genauso aussehen. Aufruf: node qa/schwere-formulare.js Sources/MarketWindow.swift
const fs=require('fs'),{chromium}=require('playwright');
const src=fs.readFileSync(process.argv[2],'utf8');
const teil=n=>src.match(new RegExp(n+' = #"""\\n([\\s\\S]*?)\\n    """#'))[1];
const fn=teil('fillFunction'),watch=teil('watchFunction');
const px=Buffer.from([0xff,0xd8,0xff,0xd9]).toString('base64');
const P={title:'Levi\'s 501 Jeans W32',description:"Zeile 1 lang genug\nZeile 2 ok",price:'28,50',photos:[px,px],ids:{},condition:'Sehr gut',priceKind:'',location:''};
const js='('+fn+')('+JSON.stringify(P)+')';
const F='<label>Titel<input id=a></label><label>Beschreibung<textarea id=b></textarea></label><label>Preis<input id=c></label><input type=file multiple>';
const T={
'iframe gleiche Herkunft':`<iframe srcdoc='${F}' width=400 height=400></iframe>`,
'Shadow DOM offen':`<div id=h></div><script>h.attachShadow({mode:'open'}).innerHTML='${F}'</script>`,
'Rich-Text ohne Beschriftung am Feld (Quill-Art)':`<label>Titel<input></label><label>Beschreibung</label><div class=ql-container><div class=ql-editor contenteditable=true style="min-height:60px"><p><br></p></div></div><label>Preis<input></label><input type=file>`,
'Rich-Text role=textbox mit aria-label (ProseMirror-Art)':`<label>Titel<input></label><div role=textbox aria-label=Beschreibung class=ProseMirror contenteditable=true style="min-height:60px"><p><br></p></div><label>Preis<input></label><input type=file>`,
'contenteditable=plaintext-only':`<label>Titel<input></label><div aria-label=Beschreibung contenteditable=plaintext-only style="min-height:60px"></div><label>Preis<input></label><input type=file>`,
'Englisch':`<label>Title<input></label><label>Subtitle<input id=u></label><label>Description<textarea></textarea></label><label>Shipping price<input id=v></label><label>Price<input type=number step=.01></label><label>Condition<select><option>Choose<option>Sehr gut</select></label><input type=file multiple accept="image/*">`,
'Englisch, Titel heisst "Item name"':`<label>Item name<input></label><label>Tell buyers about it<textarea></textarea></label><label>Price<input></label><input type=file>`,
'Hinweis enthaelt "suchen" (eBay-Art)':`<label for=t>Titel</label><input id=t aria-describedby=x placeholder="Woerter, nach denen Kaeufer suchen"><label>Beschreibung<textarea></textarea></label><label>Preis<input></label><input type=file>`,
'Beschriftung als span ohne Verknuepfung':`<div><span>Titel</span><input class=f></div><div><span>Beschreibung</span><textarea class=f></textarea></div><div><span>Preis</span><input class=f></div><input type=file>`,
'Preis vorbelegt 0,00':`<label>Titel<input></label><label>Beschreibung<textarea></textarea></label><label>Preis<input value="0,00"></label><input type=file>`,
'Mindestgebot vor Preis (Auktion)':`<label>Titel<input></label><label>Beschreibung<textarea></textarea></label><label>Startpreis<input id=start></label><label>Sofort-Kaufen-Preis<input id=sofort></label><input type=file>`,
};
(async()=>{const b=await chromium.launch();let bad=0;
 const pruef=(ok,...m)=>{if(!ok)bad++;console.log(ok?'OK    ':'FEHLER',...m)};
 const vier=['title','description','price','photos'];
 for(const[n,h]of Object.entries(T)){const g=await b.newPage();await g.setContent('<body>'+h);let r;try{r=await g.evaluate(js)}catch(e){r='FEHLER '+e.message.split('\n')[0]}
  const ex=await g.evaluate(()=>({sub:document.getElementById('u')?.value,ship:document.getElementById('v')?.value}));
  const fehlt=vier.filter(x=>!r.split(',').includes(x));pruef(!fehlt.length&&!ex.sub&&!ex.ship,n,'→',r||'(nichts)',fehlt.length?'fehlt: '+fehlt.join(' '):'');await g.close();}
 // Mit dem Beobachter der App: `messageHandlers` wie in WebKit, danach füllt das Fenster.
 const seite=async(html,p=P)=>{const g=await b.newPage();g.laeufe=0;await g.exposeFunction('wwMeldung',async()=>{g.laeufe++;await g.evaluate('('+fn+')('+JSON.stringify(p)+')').catch(()=>{})});
  await g.setContent('<body>'+html);await g.evaluate(()=>{window.webkit={messageHandlers:{wwFormular:{postMessage:()=>window.wwMeldung()}}}});await g.evaluate(watch);return g;};
 const werte=g=>g.evaluate(()=>[...document.querySelectorAll('input:not([type=file]),textarea')].map(e=>e.value));
 const fotos=g=>g.evaluate(()=>document.querySelector('input[type=file]')?.files.length||0);
 const soll=[P.title,P.description,P.price],gleich=(a,b)=>JSON.stringify(a)===JSON.stringify(b);
 let g=await seite(`<div id=r></div><script>setTimeout(()=>r.innerHTML=\`${F}\`,10000)</script>`);await g.waitForTimeout(13000);
 pruef(gleich(await werte(g),soll)&&await fotos(g)===2,'Feld erscheint nach 10 s, ohne Tipp',JSON.stringify(await werte(g)));await g.close();
 g=await seite(`<div id=r><label>Titel<input></label></div><script>setTimeout(()=>r.innerHTML='<label>Beschreibung<textarea></textarea></label><label>Preis<input></label><input type=file multiple>',10000)</script>`);
 await g.waitForTimeout(2500);const s1=await werte(g);await g.waitForTimeout(10500);const s2=await werte(g);
 pruef(s1[0]===P.title&&gleich(s2,soll.slice(1))&&await fotos(g)===2,'Mehrstufig: Schritt 2 nach 10 s, ohne Tipp',JSON.stringify([s1,s2]));await g.close();
 g=await seite(`<div id=h></div><script>setTimeout(()=>h.attachShadow({mode:'open'}).innerHTML='${F}',4000)</script>`);await g.waitForTimeout(7500);
 pruef(await g.evaluate(()=>document.getElementById('h').shadowRoot.querySelector('input').value)===P.title,'Shadow DOM erscheint spät');await g.close();
 // Die Seite tauscht das Foto-Feld nach dem Hochladen aus: Fotos dürfen nicht doppelt kommen.
 g=await seite(`<label>Titel<input></label><div id=f><input type=file multiple></div><script>window.n=0;f.addEventListener('change',e=>{n+=e.target.files.length;f.innerHTML='<input type=file multiple>'})</script>`);await g.waitForTimeout(6000);
 pruef(await g.evaluate(()=>window.n)===2,'Foto-Feld wird ersetzt: Fotos nur einmal','Fotos: '+await g.evaluate(()=>window.n)+', Läufe: '+g.laeufe);await g.close();
 // Der Nutzer leert ein ausgefülltes Feld oder tippt selbst: nichts überschreibt ihn.
 g=await seite(F);await g.waitForTimeout(1500);await g.fill('#a','');await g.click('#c');await g.keyboard.press('Control+a');await g.keyboard.type('19');await g.waitForTimeout(4500);
 pruef(gleich(await werte(g),['',P.description,'19']),'Geleertes und selbst getipptes Feld bleibt',JSON.stringify(await werte(g)));
 await g.evaluate('('+fn+')('+JSON.stringify({...P,again:true})+')');pruef((await werte(g))[0]===P.title,'Knopf füllt das geleerte Feld wieder');await g.close();
 // Nachprüfung 23.12.2026, M1: Das Programm der Seite startet spät und leert alles (wie React mit fertiger Server-Seite; mit
 // echtem React 18 geprüft außerhalb des Repos). Danach stehen alle Texte da, und die Seite hat die Fotos genau einmal gehört.
 const schau=g=>g.evaluate('('+fn+')('+JSON.stringify({...P,check:true})+')');
 const spaet=F+`<script>window.kennt={};window.fotos=0;setTimeout(()=>{document.querySelectorAll('input,textarea').forEach((e,i)=>{e['__reactProps$x']={};
  e.addEventListener(e.type==='file'?'change':'input',()=>{if(e.type==='file')window.fotos+=e.files.length;else window.kennt[i]=e.value});if(e.type!=='file')e.value=''})},2500)</script>`;
 g=await seite(spaet);await g.waitForTimeout(6000);
 pruef(gleich(await g.evaluate(()=>Object.values(window.kennt)),soll)&&await g.evaluate(()=>window.fotos)===2&&await schau(g)==='title,description,price,photos,#2','Seite leert alles beim Start: Texte und Fotos wieder da',await schau(g));await g.close();
 g=await seite(F+`<script>setInterval(()=>document.querySelectorAll('input:not([type=file]),textarea').forEach(e=>{e.value=''}),100)</script>`);await g.waitForTimeout(5000);
 pruef((await schau(g)).split(',').every(x=>x[0]==='!')&&await g.evaluate(()=>+document.querySelector('#a').getAttribute('data-ww'))<=4,'Seite leert immer wieder: nicht als eingetragen gemeldet, höchstens 3-mal nachgefüllt',await schau(g));await g.close();
 g=await seite(`<div id=r>${F}</div>`);await g.waitForTimeout(1500);await g.evaluate(f=>{document.getElementById('r').innerHTML=f},F);const leer=await schau(g);await g.waitForTimeout(3000);
 pruef(leer==='!title,!description,!price,!photos'&&gleich(await werte(g),soll)&&await fotos(g)===2,'Neues leeres Formular auf derselben Seite: Texte und Fotos',leer);await g.close();
 g=await seite(F);await g.waitForTimeout(1200);await g.click('#a');await g.keyboard.type(' eigen');pruef((await schau(g)).startsWith('?title,description'),'Eigener Text des Nutzers zählt weder als eingetragen noch als offen',await schau(g));await g.close();
 g=await seite(`<div id=f><input type=file multiple></div><label>Titel<input></label><script>f.addEventListener('change',e=>{f.innerHTML='<input type=file multiple><img width=20 height=20 src="data:image/gif;base64,R0lGODlhAQABAAAAACw=">'})</script>`);await g.waitForTimeout(3000);
 pruef((await schau(g))==='title,photos,#2','Foto-Feld ersetzt, Seite zeigt Bilder: Fotos gelten als da',await schau(g));await g.evaluate('('+fn+')('+JSON.stringify({...P,again:true})+')');
 pruef(await g.evaluate(()=>document.querySelector('input[type=file]').files.length)===0,'… und der Knopf schickt sie nicht doppelt');await g.close();
 // Runde 4 (23.12.2026), F4. Das Wiederholen nach einer verlorenen Antwort steht in Swift (`tries`) und wird dort geprüft.
 // Wechsel innerhalb der Seite (Adresse ändert sich, nichts lädt neu): erst Kategorie, dann das Formular.
 g=await seite(`<div id=r><button id=k>Kategorie wählen</button></div><script>k.onclick=()=>{location.hash='formular';r.innerHTML=\`${F}\`}</script>`);
 await g.waitForTimeout(1500);await g.click('#k');await g.waitForTimeout(2500);
 pruef(gleich(await werte(g),soll)&&await fotos(g)===2,'Kategorie zuerst, Formular danach ohne Neuladen',JSON.stringify(await werte(g)));await g.close();
 // Foto-Feld erst nach einem Tipp.
 g=await seite(`<label>Titel<input></label><div id=f><button id=k>Fotos</button></div><script>k.onclick=()=>{f.innerHTML='<input type=file multiple>'}</script>`);
 await g.waitForTimeout(1500);await g.click('#k');await g.waitForTimeout(3000);pruef(await fotos(g)===2,'Foto-Feld erst nach einem Tipp','Fotos: '+await fotos(g));await g.close();
 // Nur ein Foto erlaubt: Die Antwort nennt, wie viele wirklich drin sind.
 g=await b.newPage();await g.setContent('<body><label>Titel<input></label><input type=file>');await g.evaluate(js);
 pruef((await schau(g))==='title,photos,#1','Einzelnes Foto-Feld: „1 von 2“ statt „Fotos“',await schau(g));await g.close();
 // F4: Eine Wahl des Nutzers in einer Liste bleibt, auch beim Tipp auf den Knopf; ebenso ein gekürzter Titel nach spätem Start.
 g=await seite(`<label>Titel<input id=a></label><label>Zustand<select id=z><option value="">Bitte wählen<option value=1>Neu<option value=2>Sehr gut</select></label>`);await g.waitForTimeout(1500);
 const vor=await g.evaluate(()=>document.getElementById('z').value);await g.focus('#z');await g.keyboard.type('Neu');await g.waitForTimeout(300);
 await g.evaluate(()=>document.getElementById('z').setAttribute('data-ww-nutzer','1'));await g.evaluate(()=>{document.getElementById('z').value='1'});
 await g.evaluate('('+fn+')('+JSON.stringify({...P,again:true})+')');pruef(vor==='2'&&await g.evaluate(()=>document.getElementById('z').value)==='1','Knopf ändert die Wahl des Nutzers nicht');
 await g.click('#a');await g.keyboard.press('End');for(let i=0;i<4;i++)await g.keyboard.press('Backspace');const kurz=(await werte(g))[0];
 await g.evaluate(()=>{const e=document.getElementById('a');e['__reactProps$x']={};e.setAttribute('data-ww-frei','1')});await g.evaluate(js);pruef((await werte(g))[0]===kurz,'Gekürzter Titel des Nutzers bleibt',kurz);await g.close();
 // F2: Kein Preis im Teil: Das Fenster nennt ihn als offen, bis der Nutzer selbst einen einträgt; eingetragen wird nichts.
 const sieh=g=>g.evaluate('('+fn+')('+JSON.stringify({...P,price:'',priceOpen:true,check:true})+')');
 g=await seite(F,{...P,price:'',priceOpen:true});await g.waitForTimeout(1500);const offen=await sieh(g),leerPreis=(await werte(g))[2];await g.click('#c');await g.keyboard.type('19');
 pruef(leerPreis===''&&offen.split(',').includes('!price')&&(await sieh(g)).split(',').includes('?price'),'Preis fehlt: erst offen, nach eigener Eingabe nicht mehr',offen+' / '+await sieh(g));await g.close();
 // Runde 5 (24.12.2026), G4: Felder, die den Betrag anders schreiben oder das Komma verschlucken. Nie bleibt ein falscher Betrag stehen.
 const nochmal=(g,x={})=>g.evaluate('('+fn+')('+JSON.stringify({...P,...x})+')');
 const preis=(nur,ms)=>`<label>Titel<input></label><label>Preis<input id=c></label><script>c.addEventListener('input',()=>{const f=()=>{c.value=c.value.replace(${nur},'')};${ms?'setTimeout(f,'+ms+')':'f()'}})</script>`;
 g=await seite(preis('/\\D/g',0));await g.waitForTimeout(1500);await nochmal(g);
 pruef((await werte(g))[1]===''&&(await schau(g)).split(',').includes('!price'),'Preisfeld nur mit Ziffern: leer statt 2850, als offen genannt',JSON.stringify(await werte(g))+' '+await schau(g));
 await nochmal(g,{again:true});pruef((await werte(g))[1]==='','… auch nach dem Knopf');await g.close();
 g=await seite(preis('/\\D/g',80));await g.waitForTimeout(1500);const spaetFalsch=await schau(g);await nochmal(g);await g.waitForTimeout(400);await nochmal(g);await g.waitForTimeout(400);
 pruef(spaetFalsch.split(',').includes('!price')&&(await werte(g))[1]==='','Preisfeld kürzt verzögert auf Ziffern: erkannt und geleert',spaetFalsch+' '+JSON.stringify(await werte(g)));await g.close();
 g=await seite(preis('/[^\\d.]/g',0));await g.waitForTimeout(1500);
 pruef((await werte(g))[1]==='28.50'&&(await schau(g)).split(',').includes('price'),'Preisfeld nur mit Punkt: 28.50',JSON.stringify(await werte(g)));await g.close();
 g=await seite(preis('/\\D/g',0));await g.waitForTimeout(1500);await g.click('#c');await g.keyboard.type('2850');await nochmal(g);await nochmal(g,{again:true});await g.waitForTimeout(1500);
 pruef((await werte(g))[1]==='2850'&&(await schau(g)).split(',').includes('?price'),'Selbst getippter Betrag bleibt, auch wenn er wie der verstümmelte aussieht',JSON.stringify(await werte(g)));await g.close();
 // G5: Hochladen ohne Vorschau; der Knopf schickt die Fotos nicht noch einmal. Sind sie nachweislich weg, kommen sie wieder.
 g=await seite(`<div id=r></div><script>window.n=0;window.neu=()=>{r.innerHTML='<label>Titel<input></label><div id=f><input type=file multiple></div>';const h=document.getElementById('f');h.addEventListener('change',e=>{n+=e.target.files.length;h.innerHTML='<input type=file multiple>'})};neu()</script>`);
 await g.waitForTimeout(1500);await nochmal(g,{again:true});await nochmal(g,{again:true});
 pruef(await g.evaluate(()=>window.n)===2,'Hochladen ohne Vorschau, dann der Knopf: Fotos nur einmal','Fotos: '+await g.evaluate(()=>window.n));
 await g.evaluate(()=>{window.n=0;window.neu()});await nochmal(g,{again:true});await g.waitForTimeout(1500);
 pruef(await g.evaluate(()=>window.n)===2,'… nach einem neuen leeren Formular kommen sie wieder, einmal','Fotos: '+await g.evaluate(()=>window.n));await g.close();
 // M2: Felder, die nicht zum Inserat gehören.
 const nur={...P,price:'1299',location:'1010'};
 for(const[n,h,soll2]of[
  ['Preisfilter und PLZ auf der Suchseite','<aside><h3>Preis</h3><input name=priceFrom placeholder=von><input name=priceTo placeholder=bis><h3>PLZ</h3><input name=zip placeholder=PLZ></aside>',['','','']],
  ['Preisfilter neben Titelfeld','<label>Titel<input></label><label>Preis von<input></label><label>Preis (€) bis<input></label><label>Preis<input></label>',[P.title,'','','1299']],
  ['Versandpreis in eigener Gruppe','<label>Titel<input></label><fieldset><legend>Versand</legend><label>Preis<input></label></fieldset><fieldset><legend>Preis und Versand</legend><label>Preis<input></label></fieldset>',[P.title,'','1299']],
  ['Nachricht mit Preisvorschlag und Anhang','<label>Nachricht<textarea name=body></textarea></label><label>Dein Preisvorschlag<input></label><input type=file aria-label=Anhang>',['','']]]){
  g=await b.newPage();await g.setContent('<body>'+h);await g.evaluate('('+fn+')('+JSON.stringify(nur)+')');pruef(gleich(await werte(g),soll2)&&(await fotos(g))===0,n,JSON.stringify(await werte(g)));await g.close();}
 // M3: Der Beobachter meldet eigene Eingaben im Formular, nicht die bei Anmeldung oder Suche.
 for(const[n,h,ja]of[['eigene Eingabe ohne erkanntes Feld','<input id=x aria-label=Bezeichnung>',true],['Suchfeld','<header><input id=x></header>',false],['Anmeldung','<input id=x type=email>',false],['Anmeldung mit Passwort','<input id=x><input type=password>',false]]){
  g=await b.newPage();await g.setContent('<body>'+h);await g.evaluate(()=>{window.m=[];window.webkit={messageHandlers:{wwFormular:{postMessage:x=>window.m.push(x)}}}});await g.evaluate(watch);
  await g.click('#x');await g.keyboard.type('abc');pruef((await g.evaluate(()=>window.m.filter(x=>x==='eingabe').length))===(ja?1:0),'Meldung „eingabe“: '+n);await g.close();}
 // Kleinanzeigen: feste Kennungen, Titel aus der App (bis 22.12.2026 blieb er leer).
 g=await b.newPage();await g.setContent('<body><input id=ad-title><textarea id=ad-description></textarea><input id=ad-price-amount><input type=file>');
 const K={...P,ids:{title:'ad-title',description:'ad-description',price:'ad-price-amount'}};const rk=await g.evaluate('('+fn+')('+JSON.stringify(K)+')');
 pruef(vier.every(x=>rk.split(',').includes(x))&&await g.evaluate(()=>document.getElementById('ad-title').value)===P.title,'Kleinanzeigen, feste Kennungen →',rk);
 await b.close();process.exit(bad?1:0)})();
