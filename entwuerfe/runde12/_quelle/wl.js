const {chromium}=require('/opt/node-tools/node_modules/playwright'),fs=require('fs');const OUT='/tmp/ez/entwuerfe12/Wortlaut/';
const css=`
@font-face{font-family:D;font-weight:300;src:url(file:///usr/share/fonts/opentype/inter/InterDisplay-Light.otf)}
@font-face{font-family:D;font-weight:600;src:url(file:///usr/share/fonts/opentype/inter/InterDisplay-SemiBold.otf)}
@font-face{font-family:D;font-weight:700;src:url(file:///usr/share/fonts/opentype/inter/InterDisplay-Bold.otf)}
*{box-sizing:border-box;margin:0;padding:0}body{background:#FAFAFB;color:#111827;font:17px/23px Inter,sans-serif;letter-spacing:-.2px;-webkit-font-smoothing:antialiased;font-feature-settings:"tnum"}
#s{position:relative;width:100vw;height:100vh;overflow:hidden}.a{position:absolute}.row{display:flex;align-items:center}.m{color:#5B6270}.sem{font-weight:600}.nw{white-space:nowrap}svg{display:block}
h1{font:700 34px/40px D;letter-spacing:-.6px}.pill{height:56px;border-radius:28px;background:#111827;color:#fff;font-weight:600;font-size:18px;display:flex;align-items:center;justify-content:center}
.txt{height:48px;display:flex;align-items:center;justify-content:center;font-weight:600;font-size:16px}
.rb{width:44px;height:44px;border-radius:22px;background:#fff;box-shadow:0 0 0 1px #E6E7EB;display:flex;align-items:center;justify-content:center;flex:none}
.st b{position:absolute;left:54px;top:18px;font:600 17px/21px D}.isl{position:absolute;left:147px;top:11px;width:126px;height:37px;border-radius:19px;background:#000}.sr{position:absolute;right:31px;top:22px;display:flex;gap:7px;align-items:center}.hi{position:absolute;left:140px;bottom:8px;width:140px;height:5px;border-radius:3px;background:#111827}
.se .isl,.se .hi{display:none}.se .st b{left:0;right:0;text-align:center;top:2px;font-size:13px;line-height:16px}.se .sr{right:10px;top:4px;transform:scale(.8);transform-origin:right top}
.nr{position:absolute;left:0;width:30px;height:30px;border-radius:15px;background:#8C1C9A;color:#fff;font:600 16px/30px D;text-align:center}
.card{background:#fff;border:1px solid #E6E7EB;border-radius:18px}`;
const seite=()=>{const se=innerWidth<400,W=innerWidth,z=document.body.dataset.z,L=W-40;
const sv=(d,s=22,w=1.8)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
const X='<path d="M6 6l12 12M18 6L6 18"/>',status=STATUS;
let h='';
if(z=='z1'){
 // Schritte mit dem Faden: oben Haken-Start, unten Ende im roten Aufnahmepunkt
 const y0=se?0:0,A=se?56:72,B=se?134:156,hs=se?246:290;
 const y2=A,y3=A+B;
 h=`<div class="a" style="right:20px;top:${se?26:64}px"><span class="rb">${sv(X,20,2)}</span></div>
 <div class="a" style="left:20px;right:20px;top:${se?28:124}px"><h1 style="${se?'font-size:27px;line-height:32px;padding-right:60px':''}">Das Mikrofon ist<br>noch gesperrt</h1>
 <div class="m" style="margin-top:${se?8:12}px;${se?'font-size:16px;line-height:21px':'font-size:18px;line-height:25px'}">Ohne Mikrofon keine Aufnahme.<br>Ton und Text bleiben auf diesem iPhone.</div>
 <div style="position:relative;margin-top:${se?20:38}px;height:${hs}px">
  <svg class="a" style="left:0;top:0;overflow:visible" width="30" height="${hs}"><path d="M15 15V${y3+15}" stroke="#8C1C9A" stroke-width="3"/></svg>
  <i class="nr" style="top:0">1</i><div class="a" style="left:46px;top:3px;font-size:18px;line-height:24px">Einstellungen öffnen</div>
  <i class="nr" style="top:${y2}px">2</i><div class="a" style="left:46px;right:0;top:${y2+3}px;font-size:18px;line-height:24px">Mikrofon einschalten
   <div class="card row" style="margin-top:${se?8:12}px;height:${se?58:64}px;padding:0 14px;gap:12px;font-size:17px"><img src="a/icon.png" width="36" height="36" style="border-radius:9px;border:1px solid #E6E7EB"><span style="flex:1;line-height:20px"><span class="sem">Mikrofon</span><br><span class="m" style="font-size:14px">Fonotinta</span></span><span style="width:52px;height:32px;border-radius:16px;background:#D5D8DE;position:relative"><i class="a" style="left:2px;top:2px;width:28px;height:28px;border-radius:14px;background:#fff;box-shadow:0 1px 4px rgba(0,0,0,.2)"></i></span></div></div>
  <i class="nr" style="top:${y3}px">3</i><div class="a" style="left:46px;right:0;top:${y3+3}px;font-size:18px;line-height:24px">Zurück zu Fonotinta und auf <span class="row nw" style="display:inline-flex;gap:6px;vertical-align:bottom"><i style="width:12px;height:12px;border-radius:6px;background:#D92D20"></i><b class="sem">Aufnehmen</b></span> tippen</div>
 </div></div>
 <div class="a" style="left:20px;right:20px;bottom:${se?8:34}px"><div class="pill">Einstellungen öffnen</div><div class="txt">Tonaufnahme übernehmen</div></div>`;
}else{
 const H=se?56:84,dot=L-22,mid=H/2;let sd=11;const r=()=>(sd=(sd*16807)%2147483647)/2147483647;let b='';
 // Pegel-Verlauf: Sprechen in Gruppen, dazwischen Pausen
 let env=0,left=0;for(let x=2;x<dot-14;x+=6){if(left--<=0){env=env>.2?.05:.55+r()*.45;left=env>.2?6+r()*9:1+r()*2}const v=Math.max(4,H*env*(.45+.55*r()));b+=`<rect x="${x}" y="${mid-v/2}" width="3.5" height="${v}" rx="1.75" fill="${x>dot-60?'#6A7280':'#B4B9C3'}"/>`}
 const T=se?26:64;
 h=`<div class="a row" style="left:20px;right:20px;top:${T}px;height:44px"><span class="row" style="flex:1;gap:10px;font:600 23px/29px D"><i style="width:13px;height:13px;border-radius:7px;background:#D92D20"></i>Nimmt auf</span><span class="rb">${sv('<path d="M5.500 12h.01M12 12h.01M18.500 12h.01" stroke-width="3"/>',22)}</span></div>
 <div class="a" style="left:18px;top:${T+48}px;font:300 ${se?50:60}px/${se?54:64}px D;letter-spacing:-1.6px">06:14</div>
 <div class="a row m" style="left:20px;top:${T+(se?104:116)}px;gap:6px;font-size:15px;line-height:20px">${sv('<path d="M5 12.500l4.500 4.500L19 7.500"/>',16,2.6)}Alle sind einverstanden</div>
 <svg class="a" style="left:20px;top:${T+(se?142:172)}px;overflow:visible" width="${L}" height="${H}">${b}<circle cx="${dot}" cy="${mid}" r="20" fill="#D92D20" opacity=".14"/><circle cx="${dot}" cy="${mid}" r="10" fill="#D92D20"/></svg>
 <div class="a" style="left:20px;right:20px;top:${T+(se?214:304)}px"><div style="font:600 ${se?23:28}px/${se?28:35}px D;letter-spacing:-.4px">Der Ton läuft.<br>Der Text kommt danach.</div>
 <div style="position:relative;margin-top:${se?14:24}px"><i class="a" style="left:14px;top:12px;bottom:${se?24:28}px;width:3px;background:#8C1C9A"></i>${['Sprechen Sie zu Ende, dann <b class="sem">Stopp</b>',`Spracherkennung in den Einstellungen des iPhones erlauben`,`Im Gespräch <b class="sem">Abschrift neu erstellen</b>`].map((t,i)=>`<div class="row" style="position:relative;min-height:30px;padding-left:46px;margin-bottom:${se?10:18}px;${se?'font-size:16px;line-height:20px':'font-size:18px;line-height:24px'}"><i class="nr" style="top:50%;margin-top:-15px">${i+1}</i><span>${t}</span></div>`).join('')}</div></div>
 <div class="a row" style="left:0;right:0;bottom:${se?10:42}px;justify-content:center;gap:${se?22:28}px;font-size:14px;line-height:18px">${[['Markieren',64,'<path d="M7 21V4M7 5l11 4-11 4"/>'],['Stopp',se?76:84,0],['Pause',64,'<path d="M9 6v12M15 6v12" stroke-width="2.600"/>']].map(([t,s,i])=>`<div style="width:88px;display:flex;flex-direction:column;align-items:center;gap:6px"><div style="height:${se?76:84}px;display:flex;align-items:center"><div style="width:${s}px;height:${s}px;border-radius:50%;display:flex;align-items:center;justify-content:center;${i?'background:#fff;box-shadow:0 0 0 1px #E6E7EB':'background:#111827'}">${i?sv(i,25):'<i style="width:26px;height:26px;border-radius:6px;background:#fff"></i>'}</div></div>${t}</div>`).join('')}</div>`;
}
const s=document.getElementById('s');s.innerHTML=status+h+'<div class="hi"></div>';if(se)s.classList.add('se')};
(async()=>{const q=fs.readFileSync('/tmp/z12/q/teile.js','utf8').match(/const status=t=>(`.*?`);\n/)[1].replace('${t}','9:41');const b=await chromium.launch();for(const z of ['z1','z2']){
fs.writeFileSync(OUT+z+'.html',`<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Fonotinta ${z}</title><style>${css}</style><body data-z="${z}"><div id="s"></div><script>const STATUS=${q};(${seite})()</script></body></html>`);await require('./shot')(b,OUT,z)}await b.close()})()
