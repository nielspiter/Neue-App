const V=new URLSearchParams(location.search).get('v')||'air';
const C={air:{W:420,H:912,top:56,sw:100,map:[0,0,.166,420,540,330],sheet:508,row:66},
 se:{W:375,H:667,top:24,sw:64,map:[0,0,.116,375,410,235],sheet:380,row:65},
 wenig:{W:420,H:912,top:56,sw:100,map:[0,0,.183,420,690,390],sheet:648,row:72,n:1}}[V];
const se=V=='se',Q=D.strecke.slice(0,C.n||99);D.strecke[0][1]=19;N[V]=[V,...C.map];
const stat=se?`<div class="st se"><span>Carrier <svg width="15" height="11" viewBox="0 0 17 12" fill="none" stroke="currentColor" stroke-width="2.200"><path d="M1 4.200a11 11 0 0 1 15 0M3.700 7a7 7 0 0 1 9.600 0"/><circle cx="8.500" cy="10" r="1" fill="currentColor"/></svg></span><b>9:41 AM</b><svg width="25" height="12" viewBox="0 0 27 13"><rect x=".5" y=".5" width="23" height="12" rx="3.800" fill="none" stroke="currentColor" opacity=".4"/><rect x="2" y="2" width="20" height="9" rx="2.500" fill="currentColor"/><path d="M25 4.500v4a2.200 2.200 0 0 0 0-4z" fill="currentColor" opacity=".5"/></svg></div>`:status('9:41');
const over=(X,s)=>{const G=WELT.hirsch.map(X),l=drin(Q.map(q=>X(q[8])),G),z=D.sitze.oak,q=X(z.p),r=se?8.5:12;
 return plume(q[0],q[1],450*s*1.12,GR[Q[0][7]]-180,F.good,1,1.8)
 +Q.slice(1).map((e,i)=>punkt(...l[i+1],e[3],0,se?12:15)).join('')
 +`<circle cx="${q[0]}" cy="${q[1]}" r="${r+2}" fill="#fff"/><circle cx="${q[0]}" cy="${q[1]}" r="${r}" fill="${F.good}"/>${seatG(q[0],q[1],r*1.36,'#fff',2.1)}`
 +punkt(...l[0],Q[0][3],1,se?13.5:18)
 +lab(q[0]+(se?2:4),q[1]+r+20,z.n,se?14:15,600,'start')
 +(se?'':lab(q[0]+450*s*1.12+6,q[1]+5,'Dein Geruch',14,600,'start',T.good))};
const arten=Object.keys(ART).map(t=>[t,Q.filter(q=>q[3]==t).length]).filter(a=>a[1]);
const zeilen=Q.map((s,i)=>`<div class="row" style="height:${C.row}px;gap:14px;${i?'border-top:1px solid var(--line)':''}"><span class="mk ${i?'':'on'}">${spur(s[3],i?25:27,i?'#111214':'#fff')}</span><div style="flex:1;min-width:0"><div class="sem nw">${s[2]}${s[9]?', '+s[9]:''}</div><div class="t15 mut nw">${s[1]}.${nb}${MK[s[0]-1]}., ${s[5]}, ${D.sitze[s[4]].n}</div></div><span class="nw">${s[6]?s[6]+nb+'kg':''}</span></div>`).join('');
const el=document.getElementById('all');el.innerHTML=`<div class="s ${se?'k':''}" style="width:${C.W}px;height:${C.H}px">${stat}
<div class="a" style="left:0;top:${se?8:0}px">${karte(V,{over,bw:2.6})}</div>${weich(C.sw+72,68)}
${kopf('Strecke',`<div class="row" style="gap:10px"><div class="rb">${I('share',22)}</div><div class="rb">${I('filter',22)}</div></div>`,C.top)}
<div class="a row" style="left:20px;top:${C.sw}px;gap:22px;height:44px"><span class="sem">Abschüsse</span><span class="mut">Sichtungen</span><span class="mut">Ansitze</span></div>
<div class="a t13 nw" style="right:20px;top:${C.sheet-26}px;color:#3F4650;text-shadow:0 0 3px #fff,0 0 3px #fff">Apple Karten&ensp;<u>Rechtliches</u></div>
<div class="pan" style="top:${C.sheet}px;padding:${se?14:20}px 20px 0;overflow:hidden">
<div class="row" style="align-items:baseline;gap:10px"><h1 style="font-size:${se?28:32}px;line-height:${se?32:38}px">${Q.length} Stück</h1><span class="mut">Jagdjahr 2026/27</span></div>
${arten.length>1?`<div class="row arten" style="height:44px;margin:${se?2:6}px 0 ${se?2:6}px;gap:${se?16:20}px">${arten.map(([t,n])=>`<span class="row nw"><b class="sem">${n}</b>&nbsp;${ART[t]}</span>`).join('')}</div>`:'<div style="height:8px"></div>'}
${zeilen}</div>${bar('Strecke')}${se?'':'<div class="hi"></div>'}</div>`;
