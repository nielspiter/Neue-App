const fs=require('fs'),{chromium}=require('playwright');
const fn=fs.readFileSync('src/Wiederwert/Apps/Wiederwert/Sources/MarketWindow.swift','utf8').match(/fillFunction = #"""\n([\s\S]*?)\n    """#/)[1];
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
(async()=>{const b=await chromium.launch();
 for(const[n,h]of Object.entries(T)){const g=await b.newPage();await g.setContent('<body>'+h);let r;try{r=await g.evaluate(js)}catch(e){r='FEHLER '+e.message.split('\n')[0]}
  const ex=await g.evaluate(()=>({start:document.getElementById('start')?.value,sofort:document.getElementById('sofort')?.value,sub:document.getElementById('u')?.value,ship:document.getElementById('v')?.value,html:document.querySelector('.ql-editor,.ProseMirror')?.innerHTML}));
  console.log((['title','description','price','photos'].filter(x=>!r.split(',').includes(x)).join(' ')||'alles')==='alles'?'OK    ':'FEHLT ',n,'→',r||'(nichts)','| fehlt:',['title','description','price','photos'].filter(x=>!r.split(',').includes(x)).join(' '),JSON.stringify(ex));await g.close();}
 // Mehrstufig + spaet, mit der Zeitfolge der App: 8 Versuche je 1 s nach dem Laden
 const g=await b.newPage();
 const lauf=async(name,html)=>{await g.setContent('<body>'+html);let last='',all=false;for(let i=0;i<8;i++){await g.waitForTimeout(1000);if(all)break;last=await g.evaluate(js)||last;all=['title','description','price','photos'].every(x=>last.split(',').includes(x));}
  await g.waitForTimeout(4500);const vals=await g.evaluate(()=>[...document.querySelectorAll('input:not([type=file]),textarea')].map(e=>e.value));console.log(name,'→ nach 8 Versuchen:',last||'(nichts)','| Felder danach:',JSON.stringify(vals), '| Knopf:', await g.evaluate(js));};
 await lauf('Feld erscheint nach 5 s',`<div id=r></div><script>setTimeout(()=>r.innerHTML=\`${F}\`,5000)</script>`);
 await lauf('Feld erscheint nach 10 s (Anmeldung/Kategorie ohne neue Seite)',`<div id=r></div><script>setTimeout(()=>r.innerHTML=\`${F}\`,10000)</script>`);
 await lauf('Mehrstufig: Titel, nach 10 s Schritt 2',`<div id=r><label>Titel<input></label></div><script>setTimeout(()=>r.innerHTML='<label>Beschreibung<textarea></textarea></label><label>Preis<input></label><input type=file>',10000)</script>`);
 // Kleinanzeigen: Nutzlast wie die App sie baut (Titel leer)
 await g.setContent('<body><input id=ad-title><textarea id=ad-description></textarea><input id=ad-price-amount><input type=file>');
 const K={...P,title:'',ids:{title:'ad-title',description:'ad-description',price:'ad-price-amount'}};
 console.log('Kleinanzeigen mit echter Nutzlast →',await g.evaluate('('+fn+')('+JSON.stringify(K)+')'),'| Titel im Formular:',JSON.stringify(await g.evaluate(()=>document.getElementById('ad-title').value)));
 await b.close()})();
