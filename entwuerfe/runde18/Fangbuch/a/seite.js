{const V=new URLSearchParams(location.search).get('v')||'air',se=V=='se',wenig=V=='wenig',W=se?375:420,H=se?667:912,B=W-40,g=16,P=(B-g)/2;
const F=[['barsch','Flussbarsch',34,'Heute, 09:12','Bergfluss',52],['forelle','Bachforelle',52,'Heute, 05:48','Bergfluss',56],['zander','Zander',58,'7. Juni, 20:34','Schilfsee',50],['hecht','Hecht',74,'5. Juni, 05:21','Schilfsee',57]];
const cap=(f,w,breit)=>`<div class="cap"><b>${f[1]}</b><span class="z">${f[2]}<i>cm</i></span></div><div class="sub nw">${f[3]}${breit?', '+f[4]:''}</div>`;
const kachel=(f,x,y,w,h,breit)=>`<div style="left:${x}px;top:${y}px;width:${w}px"><img src="a/demo-${f[0]}.jpg" style="width:${w}px;height:${h}px;object-position:50% ${f[5]}%">${cap(f,w,breit)}</div>`;
const suche='<circle cx="10.800" cy="10.800" r="6.300"/><path d="M15.500 15.500 20.500 20.500"/>',ab='<path d="m6 9.500 6 6 6-6"/>';
const top=se?26:56,bar=se?55:83;
const tabs=`<div class="tab" style="height:${bar}px">${[['heute','Heute'],['wasser','Gewässer'],['zeit','Beißzeit'],['ich','Ich']].map(([i,t])=>`<div class="${t=='Ich'?'on':''}">${icon(I[i],24,t=='Ich'?2.1:1.7)}${t}</div>`).join('')}</div>`;
const stat=se?`<div class="stse"><span>Carrier <svg width="15" height="11" viewBox="0 0 17 12" fill="none" stroke="currentColor" stroke-width="2.200"><path d="M1 4.200a11 11 0 0 1 15 0M3.700 7a7 7 0 0 1 9.600 0"/><circle cx="8.500" cy="10" r="1" fill="currentColor"/></svg></span><b>9:41 AM</b><svg width="25" height="12" viewBox="0 0 27 13"><rect x=".5" y=".5" width="23" height="12" rx="3.800" fill="none" stroke="currentColor" opacity=".4"/><rect x="2" y="2" width="20" height="9" rx="2.500" fill="currentColor"/></svg></div>`:status('9:41');
let k=at(20,top,icon(I.back,24,2),'rd')+at(76,top+4,'Fangbuch','h1');
let y=top+(se?52:60),h=k;
if(wenig){const f=F[0],ph=Math.round(W*2/3);h+=at(20,y,'1 Fang','sub','line-height:24px;font-size:17px');y+=38;
 h+=`<img class="voll" src="a/demo-barsch.jpg" style="left:0;top:${y}px;width:${W}px;height:${ph}px">`+at(20,y+ph+6,cap(f,B,1),'',`width:${B}px`);
 h+=`<div class="btn" style="bottom:${bar+64}px">${icon(I.cam,24,1.8)}Fang fotografieren</div>`+at(0,H-bar-56,'<span class="lk">Ohne Foto eintragen</span>','',`width:${W}px;text-align:center`)}
else{h+=at(W-64,top,icon(suche,23,1.9),'rd');
 h+=`<div class="row" style="top:${y-6}px;height:40px"><span><b class="b">Juni</b><span class="mut2">4 von 12 Fängen</span></span><span class="lk" style="gap:5px;min-height:40px;font-size:16px">Alle Arten ${icon(ab,17,2.2)}</span></div>`;y+=40;
 const b1=se?158:170,b2=Math.round(P*2/3);
 h+=kachel(F[0],20,y,B,b1,1);y+=b1+72;h+=kachel(F[1],20,y,P,b2)+kachel(F[2],20+P+g,y,P,b2);y+=b2+72;h+=kachel(F[3],20,y,B,b1,1)}
document.getElementById('all').innerHTML=`<div class="s" style="width:${W}px;height:${H}px">${stat}${h}${tabs}${se?'':'<div class="hm"></div>'}</div>`;
}
