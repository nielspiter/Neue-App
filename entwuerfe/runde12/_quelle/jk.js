const {chromium}=require('/opt/node-tools/node_modules/playwright'),fs=require('fs');const rd=f=>fs.readFileSync(f,'utf8'),Q=__dirname+'/q/',OUT='/tmp/ez/entwuerfe12/JagdKarte/';
const css=rd('/tmp/entwurf/JagdKarte/neun/quelle/stil.css')+`
body{background:#fff}.s{width:100vw;height:100vh}.isl{left:147px}.se .isl,.se .hi{display:none}.hi{left:140px}
.se .st b{left:0;right:0;text-align:center;top:2px;font-size:13px;line-height:16px}.se .st{height:20px}.se .sr{right:12px;top:4px;transform:scale(.8);transform-origin:right top}
.se .bar{height:62px;border-top:1px solid var(--line)}.pan{z-index:10}.txt{color:var(--ink)}
.li{display:flex;align-items:center;justify-content:space-between;min-height:48px;border-top:1px solid var(--line)}`;
const bau=rd('/tmp/entwurf/JagdKarte/neun/quelle/bau.js'),filt=bau.match(/<svg width="0"[\s\S]*?<\/svg>/)[0];
const seite=()=>{
 const se=innerWidth<400,W=innerWidth,BAR=se?62:84,zu=document.body.dataset.z;
 const pod=`<div class="a sh" style="z-index:6;right:20px;top:${se?24:58}px;width:46px;height:92px;border-radius:23px;display:flex;flex-direction:column;align-items:center;justify-content:space-around">${I('layers',22)}<div style="width:26px;height:1px;background:var(--line)"></div>${I('loc',22)}</div>`;
 const fade=y=>`<div class="a" style="left:0;right:0;top:0;height:${y}px;background:linear-gradient(#fff 62%,#fff0)"></div>`;
 const kopf=u=>`<div class="a" style="z-index:5;left:20px;top:${se?26:62}px"><h1 class="nw row" style="gap:10px;${se?'font-size:26px;line-height:30px':''}">Hirschberg ${I('down',20,2.2)}</h1>${u||''}</div>`;
 let h='';
 if(zu=='z1'){
  const cx=W/2,cy=se?238:372,Ra=se?160:192,b=se?46:50,Ri=Ra-b,oy=se?226:330;
  const over=()=>{let s=`<path fill-rule="evenodd" d="M-50-50H${W+50}V900H-50ZM${cx-Ri} ${oy}a${Ri} ${Ri} 0 1 0 ${2*Ri} 0a${Ri} ${Ri} 0 1 0 ${-2*Ri} 0Z" fill="#fff" opacity=".35"/>`;
   s+=`<circle cx="${cx}" cy="${oy+4}" r="${(Ra+Ri)/2}" fill="none" stroke="#111827" stroke-opacity=".10" stroke-width="${b+6}" style="filter:blur(7px)"/><circle cx="${cx}" cy="${oy}" r="${(Ra+Ri)/2}" fill="none" stroke="#fff" stroke-width="${b}"/>`;
   for(const [t,g] of Object.entries(GR)){const p=pol(cx,oy,Ri+4,g+22.5),q=pol(cx,oy,Ra-4,g+22.5);s+=`<path d="M${p}L${q}" stroke="#DDE1E5" stroke-width="1.5"/>`;
    const m=pol(cx,oy,Ri+b*(t.length>1?.70:.62),g);s+=`<text x="${m[0]}" y="${m[1]+6.5}" text-anchor="middle" font-size="${(se?18:20)-(t.length>1?2:0)}" font-weight="650" fill="#111214">${t}</text>`;
    s+=`<path transform="translate(${pol(cx,oy,Ri+(t.length>1?4:7),g)}) rotate(${g})" d="M-5 -2.500L0 2.500L5 -2.500" fill="none" stroke="#111214" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>`}
   return s};
  const sitz=X=>Object.values(D.sitze).map(z=>{const [x,y]=X(z.p),r=se?12:14;return `<circle cx="${x}" cy="${y+1}" r="${r+2}" fill="#111214" opacity=".14"/><circle cx="${x}" cy="${y}" r="${r}" fill="#fff" stroke="#111214" stroke-width="1.8"/>${seatG(x,y,r*1.25,'#111214',2)}`}).join('');
  h=`<div class="a" style="left:0;top:${cy-oy}px">${karte(se?'r1s':'r1',{bw:2,over:X=>over()+sitz(X)})}</div>${fade(se?70:130)}${kopf()}${pod}
  <div class="pan" style="bottom:${BAR}px;padding:${se?16:22}px 20px ${se?4:10}px"><h2 class="nw" style="${se?'font-size:24px;line-height:28px':'font-size:28px;line-height:34px'}">Woher kommt der Wind jetzt?</h2>
  <div class="mut" style="margin:${se?4:6}px 0 ${se?10:16}px;${se?'font-size:16px;line-height:21px':''}">Tippe im Ring auf die Richtung. Dann siehst du, welcher Sitz passt.</div>
  <div class="li"><span>Wind aus Apple Wetter</span><span class="mut">${I('chev',18,2)}</span></div>
  <div class="li"><span class="row" style="gap:10px"><i style="width:22px;height:8px;border-radius:4px;background:var(--ylw)"></i>Büchsenlicht bis 16:59</span></div></div>`;
 }else{
  const n=se?'r2s':'r2',cy=se?200:333,oy=se?206:322;
  const over=(X,s)=>{const E=Object.entries(D.sitze);let r=E.map(([k,z])=>plume(...X(z.p),laenge(3)*s*.95,GR.O-180,F[fit(z.gut,'O')],k=='meadow'?1:.55)).join('');
   return r+E.map(([k,z])=>{const [x,y]=X(z.p),f=fit(z.gut,'O');
    if(k=='meadow'){const R=se?15:21;return `<circle cx="${x}" cy="${y}" r="${R+6}" fill="#fff" stroke="#111214" stroke-width="3"/>`+pinG(x,y,f,R)+lab(x-(se?2:0),y+R+(se?23:27),z.n,se?14:17)}
    return kleinG(x,y,f,se?8:10)+lab(x-(se&&k=='oak'?8:0),y+(se?26:31),z.n,14)+(se?'':lab(x,y+48,gross(grund(z.gut,'O')),13,500,'middle','#4A515C'))}).join('')};
  const mr=(r=>{const w=9,c=r+w/2+8;let s=`<circle cx="${c}" cy="${c}" r="${r}" fill="none" stroke="#DDE1E5" stroke-width="${w}"/>`;const a=pol(c,c,r,-22.5),e=pol(c,c,r,67.5);s+=`<path d="M${a}A${r} ${r} 0 0 1 ${e}" fill="none" stroke="${F.good}" stroke-width="${w}"/>`;
   const t=pol(c,c,r-13,90),d=pol(c,c,r+10,90);s+=`<path d="M${d[0]} ${c-8}L${t[0]} ${c}L${d[0]} ${c+8}Z" fill="#111214" stroke="#fff" stroke-width="2" stroke-linejoin="round"/>`;s+=`<text x="${c}" y="${c+5.5}" font-size="15" font-weight="700" text-anchor="middle" fill="#111214">O</text>`;return `<svg width="${2*c}" height="${2*c}" style="flex:none;margin:-4px -4px -4px -8px">${s}</svg>`})(se?27:33);
  h=`<div class="a" style="left:0;top:${cy-oy}px">${karte(n,{over,bw:se?2:2.4})}</div>${fade(se?84:150)}${kopf(`<div class="${se?'t15':''}" style="margin-top:2px"><span class="mut">Wind O 3 Bft</span></div>`)}${pod}
  <div class="pan" style="bottom:${BAR}px;padding:${se?14:22}px 20px ${se?2:6}px"><h2 style="${se?'font-size:24px;line-height:28px':'font-size:28px;line-height:34px'}">Jetzt passt kein Sitz</h2>
  <div class="mut ${se?'t15':''}" style="margin-top:2px">Büchsenlicht bis 16:59</div>
  <div class="row" style="gap:14px;margin:${se?10:16}px 0 ${se?12:18}px">${mr}<div><div class="mut t15">Am nächsten dran</div><div class="sem" style="font-size:20px;line-height:26px">Wiesenleiter</div><div class="row t15" style="gap:7px;margin-top:2px">${S('knapp',17)}<span><b class="sem" style="color:#8F3A00">Knapp.</b> Gut bei N und NO</span></div></div></div>
  <div class="btn" ${se?'style="height:50px"':''}>Wiesenleiter ansehen</div><div class="txt">Wann passt einer? Vorhersage holen</div></div>`;
 }
 document.getElementById('s').innerHTML=status('9:41')+h+bar('Karte')+'<div class="hi" style="z-index:30"></div>';if(se)document.getElementById('s').classList.add('se');
};
(async()=>{const b=await chromium.launch();for(const z of ['z1','z2']){
 fs.writeFileSync(OUT+z+'.html',`<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>VentoMap ${z}</title><style>${css}</style><body data-z="${z}">${filt}<div class="s" id="s"></div><script>const ANSICHTEN=${JSON.stringify(rd(Q+'ansichten.json'))};\n${['helfer.js','welt.js','daten.js','teile.js'].map(f=>rd(Q+f)).join('\n')}\n(${seite})()</script></body></html>`);
 await require('./shot')(b,OUT,z)}await b.close()})()
