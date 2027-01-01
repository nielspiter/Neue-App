const ANSICHTEN=[["aL",5,20,0.178,420,620,350],["aS",5,20,0.132,375,420,220],["bL",5,35,0.122,420,560,280],["bS",5,35,0.098,375,420,190]];
const cr=(p,closed,k=.5)=>{const n=p.length,g=i=>closed?p[(i+n)%n]:p[Math.max(0,Math.min(n-1,i))];let d=`M${p[0][0].toFixed(1)} ${p[0][1].toFixed(1)}`;for(let i=0;i<(closed?n:n-1);i++){const a=g(i-1),b=g(i),c=g(i+1),e=g(i+2);d+=`C${(b[0]+(c[0]-a[0])*k/3).toFixed(1)} ${(b[1]+(c[1]-a[1])*k/3).toFixed(1)} ${(c[0]-(e[0]-b[0])*k/3).toFixed(1)} ${(c[1]-(e[1]-b[1])*k/3).toFixed(1)} ${c[0].toFixed(1)} ${c[1].toFixed(1)}`}return d+(closed?'Z':'')};
const P=s=>s.trim().split(/\s+/).map(a=>a.split(',').map(Number));
const SEAT='<path d="M4.600 5.400 19.400 3.400"/><path d="M7 5.300v6h10V3.900"/><path d="M8.200 11.300 5 21M15.800 11.300 19 21M7 15h10M5.900 18.400h12.200"/>';
const seatG=(x,y,s,c,w=1.9)=>`<g transform="translate(${x-s/2} ${y-s/2}) scale(${s/24})" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round">${SEAT}</g>`;
const stG=(k,x,y,r,c,bg)=>k=='good'?`<circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/><path d="M${x-r*.42} ${y+r*.04}l${r*.3} ${r*.32}l${r*.56}-${r*.66}" fill="none" stroke="${bg}" stroke-width="${r*.24}" stroke-linecap="round" stroke-linejoin="round"/>`:k=='knapp'?`<circle cx="${x}" cy="${y}" r="${r*.88}" fill="${bg}" stroke="${c}" stroke-width="${r*.24}"/><path d="M${x} ${y-r*.88}a${r*.88} ${r*.88} 0 0 1 0 ${r*1.76}z" fill="${c}"/>`:`<circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/><path d="M${x-r*.34} ${y-r*.34}l${r*.68} ${r*.68}M${x+r*.34} ${y-r*.34}l-${r*.68} ${r*.68}" fill="none" stroke="${bg}" stroke-width="${r*.24}" stroke-linecap="round"/>`;
const pol=(x,y,r,deg)=>[x+r*Math.sin(deg*Math.PI/180),y-r*Math.cos(deg*Math.PI/180)];

const PP=s=>s.trim().split(/\s+/).map(a=>a.split(',').map(Number)),off=(l,x,y)=>l.map(p=>[p[0]+x,p[1]+y]);const EX=2130,EY=60;
const WELT={
 wald:[PP('-1700,1200 -1250,1350 -820,1190 -560,1010 -330,850 -300,640 -420,560 -500,430 -640,350 -700,160 -900,80 -1080,120 -1250,-60 -1500,-20 -1900,300'),
  PP('-1500,-420 -1150,-330 -900,-420 -760,-330 -640,-470 -470,-520 -340,-640 -200,-700 -170,-880 -330,-1040 -260,-1250 -600,-1500 -1200,-1450 -1700,-1100'),
  PP('560,430 700,330 900,300 1010,180 1200,220 1420,120 1500,-200 1420,-640 1250,-640 1080,-560 960,-330 800,-240 700,-60 740,110 600,240'),
  PP('-60,1190 160,1140 300,1230 560,1240 700,1420 500,1650 100,1700 -150,1450'),PP('-60,330 60,390 170,340 190,210 90,130 -50,170'),
  off(PP('-700,900 -300,1000 -120,720 -340,480 -600,420 -760,560'),EX,EY),off(PP('300,-60 520,60 760,-20 1000,100 1000,-900 700,-1000 420,-700 260,-420'),EX,EY),off(PP('-300,-300 -80,-260 0,-480 -200,-700 -420,-560'),EX,EY)],
 lichtung:[PP('-60,1010 210,1060 330,930 280,800 60,820'),PP('930,-60 1080,-40 1090,-190 960,-230')],
 bach:[PP('-120,1750 -20,1420 120,1080 210,820 330,560 300,330 410,140 385,-80 440,-260 560,-400 640,-560 720,-820 690,-1100 820,-1500'),off(PP('-1470,-540 -1300,-330 -1050,-150 -760,-60 -420,40 -160,20 80,120 330,80 520,240 760,340 1200,600'),EX,EY)],
 teich:[PP('585,-455 640,-430 690,-470 680,-540 620,-560 580,-510'),off(PP('40,60 130,120 230,90 220,10 110,-20'),EX,EY)],
 strasse:[PP('-2300,-160 -1450,-190 -1120,-20 -1090,340 -960,860 -620,1090 -100,1140 380,1210 900,1010 1210,780 1250,300 1190,-300 1330,-840'),PP('-2300,-1700 -1000,-1620 -100,-1180 420,-1010 1000,-900 1330,-840 1900,-880 2500,-900 3500,-760')],
 weg:[PP('-1100,-60 -760,-60 -480,-130 -212,-90 20,-60 283,-130 520,-150 760,40 1040,180 1230,240'),PP('-480,-130 -540,180 -400,420 -200,480 60,470 300,700 495,740 780,900'),PP('-212,-90 -190,-360 -330,-560 -420,-800 -300,-1080'),off(PP('-900,300 -500,220 -100,200 200,-140 280,-600'),EX,EY)],
 hirsch:PP('-820,760 -430,930 60,985 420,1060 860,830 790,470 1010,60 1010,-460 640,-850 200,-740 -60,-1000 -640,-1010 -1000,-680 -760,-120 -980,260'),
 erlen:off(PP('-700,520 -360,820 90,700 380,860 760,560 640,180 820,-200 520,-640 60,-520 -240,-760 -620,-560 -560,-120 -860,140'),EX,EY)};

// EINE Quelle für alle Seiten. Alles Sichtbare wird hieraus gerechnet.
const D={
 heute:new Date(2026,11,20), licht:'16:59', probeTage:7, erinnerTag:5,
 revier:'Hirschberg',
 wind:[['jetzt','SW',3],['12:00','SW',3],['14:00','SW',3],['16:00','W',4]],          // SeatOutlook.picks um 14:05
 sitze:{oak:{n:'Eichenkanzel',p:[-425,501],gut:['S','SW','W']},meadow:{n:'Wiesenleiter',p:[495,668],gut:['N','NO']},stream:{n:'Bachsitz',dx:-9,p:[283,-223],gut:['W','NW']},thicket:{n:'Dickungsrand',dx:12,p:[-495,-612],gut:['S','SW']}},
 erlen:[{p:[-330,560],gut:['N']},{p:[420,430],gut:['SW']},{p:[120,-260],gut:['SW']}], // SampleGround.neighbourSeats
 strecke:[ // [Monat,Tag,Name,Art,Sitz,Uhr,kg,Wind,Ort]
  [12,20,'Überläufer','s','oak','16:34',42,'W',[-605,560],'weiblich'],[12,2,'Schmalreh','r','oak','16:31',14,'W',[-170,720]],[11,28,'Überläufer','s','stream','16:48',38,'NW',[400,-20]],[11,21,'Fuchs','f','thicket','7:40',null,'SW',[-396,-434]],
  [11,9,'Ricke','r','meadow','16:58',16,'N',[640,790]],[11,9,'Rehkitz','r','meadow','16:50',9,'N',[411,868]],[10,17,'Frischling','s','stream','18:20',21,'W',[110,-60]],[5,12,'Rehbock','r','oak','5:50',17,'S',[-800,300]]],
 preis:{jahr:22.99,monat:2.99}
};
const GR={N:0,NO:45,O:90,SO:135,S:180,SW:225,W:270,NW:315},LANG={N:'Nord',NO:'Nordost',O:'Ost',SO:'Südost',S:'Süd',SW:'Südwest',W:'West',NW:'Nordwest'};
const fit=(gut,w)=>{const d=Math.min(...gut.map(g=>Math.abs((GR[g]-GR[w]+540)%360-180)));return d<1?'good':d<46?'knapp':'bad'}; // wie WindFit.rate
const min=t=>{const[h,m]=t.split(':').map(Number);return h*60+m};
const laenge=b=>b<=2?330:b==3?450:570; // ScentFlag.length
const MON=['Januar','Februar','März','April','Mai','Juni','Juli','August','September','Oktober','November','Dezember'],MK=['Jan','Feb','März','Apr','Mai','Juni','Juli','Aug','Sep','Okt','Nov','Dez'];
const plusTage=n=>{const d=new Date(D.heute);d.setDate(d.getDate()+n);return d.getDate()+'. '+MON[d.getMonth()]};
const eur=x=>x.toFixed(2).replace('.',',')+'\u00a0€';

const nb='\u00a0',W0=D.wind[0][1],B0=D.wind[0][2];
const F={good:'#0F8655',knapp:'#BE5800',bad:'#CF2440'},T={good:'#086A44',knapp:'#8F3A00',bad:'#A81330'},WORT={good:'passt',knapp:'knapp',bad:'passt nicht'};
const abst=(g,w)=>Math.abs((GR[g]-GR[w]+540)%360-180);
const grund=(gut,w)=>{const f=fit(gut,w);return f=='good'?'':'braucht '+[...gut].sort((a,b)=>abst(a,w)-abst(b,w)).slice(0,2).join('/')};
const wind=(w,b)=>'Wind '+w+(b?nb+b+nb+'Bft':'');
const ico={move:'<path d="M12 3v18M3 12h18M9.500 5.500 12 3l2.500 2.500M9.500 18.500 12 21l2.500-2.500M5.500 9.500 3 12l2.500 2.500M18.500 9.500 21 12l-2.500 2.500"/>',map:'<path d="M9 4 3.500 6.200v13.600L9 17.600l6 2.400 5.500-2.200V4.200L15 6.400z"/><path d="M9 4v13.600M15 6.400V20"/>',log:'<path d="M9 6.500h11M9 12h11M9 17.500h11"/><path d="M4.500 6.500h.01M4.500 12h.01M4.500 17.500h.01" stroke-width="2.600"/>',me:'<circle cx="12" cy="8" r="3.800"/><path d="M4.500 20.200c.7-4.200 3.600-6 7.500-6s6.800 1.800 7.500 6"/>',plus:'<path d="M12 5v14M5 12h14"/>',minus:'<path d="M5 12h14"/>',down:'<path d="m6 9.500 6 6 6-6"/>',chev:'<path d="m9 5.500 6.500 6.500L9 18.500"/>',back:'<path d="M15 5.500 8.500 12l6.500 6.500"/>',x:'<path d="m6.500 6.500 11 11M17.500 6.500l-11 11"/>',layers:'<path d="m12 4 8.500 4.500L12 13 3.500 8.500z"/><path d="m4 12.500 8 4.300 8-4.300M4 16.300l8 4.200 8-4.200"/>',loc:'<path d="M20 4 4 11.200l7.200 1.600L12.800 20z"/>',share:'<path d="M12 15V4M8 7.500 12 3.700l4 3.800"/><path d="M7.500 11H5.500v9.300h13V11h-2"/>',filter:'<path d="M4 7h16M7 12h10M10 17h4"/>',cam:'<path d="M3.500 7.500h4L9 5h6l1.500 2.500h4V19h-17z"/><circle cx="12" cy="13" r="3.500"/>',pen:'<path d="M4 20l1-4.500L16.500 4 20 7.500 8.500 19z"/>',target:'<circle cx="12" cy="12" r="7"/><path d="M12 2.500v5M12 16.500v5M2.500 12h5M16.500 12h5"/>',eye:'<path d="M2.800 12C5 7.800 8.200 5.800 12 5.800S19 7.800 21.200 12C19 16.200 15.800 18.200 12 18.200S5 16.200 2.800 12z"/><circle cx="12" cy="12" r="2.800"/>',dots:'<path d="M5.500 12h.01M12 12h.01M18.500 12h.01" stroke-width="3"/>',seat:SEAT};
const I=(n,s=24,w=1.800)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round">${ico[n]}</svg>`;
const S=(k,s=18)=>`<svg width="${s}" height="${s}" viewBox="0 0 16 16" style="flex:none">${stG(k,8,8,7.500,T[k],'#fff')}</svg>`;
// Trittsiegel, Raster 48, Laufrichtung oben. Reh: zwei schmale spitze Schalen. Schwarzwild: breiter, stumpfer, dahinter seitlich das Geäfter. Fuchs: schmales Oval, vordere Zehen weit vor den äußeren, Krallen.
// Rotwild: Geweih von vorn, kein Trittsiegel (dessen Form hat noch niemand vom Fach bestätigt). Eine Stange mit Aug-, Mittelspross und Krone.
const GEWEIH='M25.400 44C25.400 39.500 26.600 36.400 29.600 33.600C26.900 32.200 25.800 29.600 25.600 25.800C27.200 28.600 29.200 30 32.200 30.600C34.700 27.600 36.300 24.600 36.900 21.200C34 20.600 31.600 18.600 30.400 15.200C32.600 17 34.800 17.600 37.300 17.300C37.300 12.800 36 8.600 32.800 4.200C36.600 6.600 38.800 9.200 40 12.200C40.800 9.400 40.900 6.600 40.200 3.200C43 7.600 43.500 12 42.400 16.200C44.200 15 45.300 13.400 46 11C46.300 15.600 44.800 19 41.500 21.600C40.600 27.400 38 32 33.700 36C31.300 38.200 30.400 40.400 30.400 44C28.800 45.200 27 45.200 25.400 44Z';
const HALB=(d,c)=>`<g fill="${c}"><path d="${d}"/><path d="${d}" transform="translate(48 0) scale(-1 1)"/></g>`;
const SPUR={r:c=>HALB('M26.300 4.500C31.200 9 36 19 36 29.500C36 38 34.200 43 30.800 43C27.400 43 25.500 39 25.300 33.500C25 25 25.200 14 26.300 4.500Z',c),
 s:c=>HALB('M26 4C31.500 5 38 12.500 38.600 21.500C39 28 36.200 32 32 32C27.800 32 25.400 28.800 25.200 24C24.900 17 25.100 10 26 4Z',c)+HALB('M34.600 35.600C37.600 34.400 41.800 36.200 43.200 39.800C44.200 42.600 42.600 44.600 40 43.600C36.800 42.300 34.300 39.400 34.600 35.600Z',c),
 f:c=>HALB('M28.700 8.600C31.600 8.600 33 12 32.600 15.600C32.200 19 30.600 21.200 28.500 21.200C26.300 21.200 25.200 18.600 25.500 15.200C25.800 11.600 26.800 8.600 28.700 8.600Z',c)+HALB('M37.300 18.600C39.700 19.400 40.200 22.600 39.200 26C38.200 29.200 36 31.200 34 30.500C32 29.800 31.900 27 32.900 24C33.900 20.900 35.400 18 37.300 18.600Z',c)+HALB('M29.300 2.600L30.500 7H28.300Z',c)+HALB('M39.600 12.800L39.300 17.300L37.300 16.500Z',c)+`<path fill="${c}" d="M24 28.500C27.200 28.500 29.200 31 31 34C33 37.300 32.800 41.800 29.400 42.300C27.200 42.600 26 41 24 41C22 41 20.800 42.600 18.600 42.300C15.200 41.800 15 37.300 17 34C18.800 31 20.800 28.500 24 28.500Z"/>`};
SPUR.h=c=>HALB(GEWEIH,c);
const tritt=(x,y,h,k,c,dreh=0)=>`<g transform="translate(${x} ${y}) rotate(${dreh}) scale(${h/48}) translate(-24 -24)">${SPUR[k](c)}</g>`;
const spur=(k,h,c='#111214')=>`<svg width="${h}" height="${h}" viewBox="0 0 48 48" style="flex:none">${SPUR[k](c)}</svg>`;
let uid=0;
// Geruchsfahne wie ScentPlume: 40 Grad, runde Spitze, drei weiche Windfäden. deg = Zugrichtung.
function plume(x,y,L,deg,c,o=1,lw=1.500){const id='pl'+(++uid),h=20*Math.PI/180,cc=1/(1+Math.sin(h)),r=cc*Math.sin(h),p=[[0,0]];for(let i=0;i<=24;i++){const a=-(Math.PI/2+h)+2*(Math.PI/2+h)*i/24;p.push([cc+r*Math.cos(a),r*Math.sin(a)])}
 const a=(deg-90)*Math.PI/180,m=([u,v])=>[x+L*(u*Math.cos(a)-v*Math.sin(a)),y+L*(u*Math.sin(a)+v*Math.cos(a))],t=m([1,0]);
 let s=`<linearGradient id="${id}" gradientUnits="userSpaceOnUse" x1="${x}" y1="${y}" x2="${t[0]}" y2="${t[1]}"><stop stop-color="${c}" stop-opacity="${.8*o}"/><stop offset=".5" stop-color="${c}" stop-opacity="${.42*o}"/><stop offset="1" stop-color="${c}" stop-opacity="${.05*o}"/></linearGradient><path d="M${p.map(q=>m(q).map(v=>v.toFixed(1)).join(' ')).join('L')}Z" fill="url(#${id})"/>`;
 if(L>44)for(const [l,f,e] of [[-.55,.42,.84],[0,.34,.92],[.55,.42,.84]]){const q=[];for(let i=0;i<=20;i++){const u=f+(e-f)*i/20;q.push(m([u,Math.tan(h)*l*u+Math.sin((u-f)*13)*.02]))}s+=`<path d="M${q.map(v=>v.map(w=>w.toFixed(1)).join(' ')).join('L')}" fill="none" stroke="${c}" stroke-opacity="${.7*o}" stroke-width="${lw}" stroke-linecap="round"/>`}
 return s}
const lab=(x,y,t,sz=14,w=600,an='middle',c='#111214')=>`<text x="${x}" y="${y}" font-size="${sz}" font-weight="${w}" text-anchor="${an}" class="halo" fill="${c}" letter-spacing="-.012em">${t}</text>`;
const pinG=(x,y,k,r=17,mark=1)=>`<circle cx="${x}" cy="${y+1.500}" r="${r+1.500}" fill="#111214" opacity=".13"/><circle cx="${x}" cy="${y}" r="${r}" fill="${F[k]}" stroke="#fff" stroke-width="${r>10?2.500:1.800}"/>${seatG(x,y,r*1.360,'#fff',r>10?2.100:2.700)}`+(mark?`<circle cx="${x-r*.98}" cy="${y-r*.92}" r="${r*.48}" fill="#fff"/>${stG(k,x-r*.98,y-r*.92,r*.4,T[k],'#fff')}`:'');
const kleinG=(x,y,k,r=10)=>`<circle cx="${x}" cy="${y+1}" r="${r+2.5}" fill="#111214" opacity=".14"/><circle cx="${x}" cy="${y}" r="${r+2}" fill="#fff"/>${stG(k,x,y,r,F[k],'#fff')}`;
const N=ANSICHTEN.reduce((o,v)=>(o[v[0]]=v,o),{});
/* Karte: Bild (gelaende.py) plus Bach, Wege, Grenze als Linien; Ansicht n aus ansichten.json */
function karte(n,o={}){const [,cx,cy,s,w,h,oy=h/2]=N[n],X=p=>[w/2+(p[0]-cx)*s,oy-(p[1]-cy)*s],A=l=>l.map(X),k=Math.max(.6,Math.min(1.700,s/.18)),id='k'+n;
 const L=(l,c,b,x='')=>`<path d="${cr(A(l),false,1)}" fill="none" stroke="${c}" stroke-width="${b}" stroke-linecap="round" ${x}/>`;
 let g=`<image href="a/bild-${n}.png" width="${w}" height="${h}"/>`+WELT.bach.map(l=>L(l,'#9CD2F0',2.800*k)).join('')+WELT.teich.map(l=>`<path d="${cr(A(l),true,.9)}" fill="#9CD2F0"/>`).join('')+WELT.weg.map(l=>L(l,'#BFC8C4',1.300*k,`stroke-dasharray="${4.500*k} ${3.600*k}"`)).join('')+WELT.strasse.map(l=>L(l,'#D5DADD',5.600*k)).join('')+WELT.strasse.map(l=>L(l,'#FEFEFE',4.200*k)).join('');
 const G=(o.grenzen||['hirsch']).map(q=>cr(A(WELT[q]),true,.18));
 g=`<g class="kt">${g}</g>`;
 return `<svg class="${o.cls||''}" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" style="overflow:${o.cut?'visible':'hidden'}">${o.cut?`<clipPath id="${id}"><path d="${G[0]}"/></clipPath><g clip-path="url(#${id})">${g}</g>`:g}${o.cut||!G.length?'':`<path fill-rule="evenodd" d="M0 0H${w}V${h}H0Z${G.join('')}" fill="#fff" opacity="var(--veil)"/>`}${G.map((d,i)=>`<path d="${d}" fill="none" stroke="#111214" stroke-width="${o.bw||2.400}" stroke-linejoin="round" ${i&&o.punkt?'stroke-dasharray=".1 5.500" stroke-linecap="round"':''}/>`).join('')}${o.over?o.over(X,s):''}</svg>`}
const gross=t=>t[0].toUpperCase()+t.slice(1);
// Eine Aussage je Sitz, immer zu jetzt: dieselbe wie das Zeichen. Wann es sich ändert, zeigt der Plan (Reiter Ansitz) und das Lichtband.
const satz=(gut,w,W=D.wind)=>{const f=fit(gut,w),n=W.find(h=>fit(gut,h[1])!=f);return f=='good'?'Passt bis '+(n?parseInt(n[0])+nb+'Uhr':D.licht):f=='knapp'?'Knapp':'Passt nicht'};
const kartensatz=(gut,w)=>{const f=fit(gut,w),g=D.wind.find(h=>fit(gut,h[1])=='good');return f=='good'?satz(gut,w):g?'Passt ab '+parseInt(g[0])+nb+'Uhr':gross(grund(gut,w))};
const sitze=(o={})=>(X,s)=>{const E=Object.entries(D.sitze).sort((a,b)=>(a[0]===o.best)-(b[0]===o.best)),q=k=>X(D.sitze[k].p);
 let r=E.map(([k,z])=>{if(0){const a=(GR[W0]-90-90)*Math.PI/180,[x,y]=q(k),b=t=>[x+t*Math.sin((GR[W0]-180)*Math.PI/180),y-t*Math.cos((GR[W0]-180)*Math.PI/180)],R=o.r||10;return ['#fff:6.5',F[fit(z.gut,W0)]+':2.8'].map(v=>{const [c,w]=v.split(':'),t=b(R+21),e=(d)=>[t[0]-7*Math.sin((GR[W0]-180+d)*Math.PI/180),t[1]+7*Math.cos((GR[W0]-180+d)*Math.PI/180)];return `<path d="M${b(R+7)}L${t}M${e(42)}L${t}L${e(-42)}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`}).join('')}return plume(...q(k),laenge(B0)*s,GR[W0]-180,F[fit(z.gut,W0)],o.best&&o.best!==k?.8:1)}).join('');
 return r+E.map(([k,z])=>{const [x,y]=q(k),b=o.best===k,f=fit(z.gut,W0),t=kartensatz(z.gut,W0);
  if(b)return `<circle cx="${x}" cy="${y}" r="${o.R+6}" fill="#fff" stroke="#111214" stroke-width="3.5"/>`+pinG(x,y,f,o.R)+(o.namen===0?'':lab(x,y+o.R+27,z.n,17));
  return kleinG(x,y,f,o.r||10)+(o.namen===0?'':lab(x+(z.dx||0),y+(o.r||10)+20,z.n,14))}).join('')};
function rose(x,y,r,gut,o={}){const w=o.w||9;let s=`<circle cx="${x}" cy="${y}" r="${r}" fill="none" stroke="#fff" stroke-width="${w+7}" opacity=".9"/><circle cx="${x}" cy="${y}" r="${r}" fill="none" stroke="#D8DDE2" stroke-width="${w}"/>`;
 for(const g of gut){const a=pol(x,y,r,GR[g]-22.600),b=pol(x,y,r,GR[g]+22.600);s+=`<path d="M${a}A${r} ${r} 0 0 1 ${b}" fill="none" stroke="${F.good}" stroke-width="${w}"/>`}
 for(const t of Object.keys(GR).filter(t=>!o.nur||t.length==1||gut.includes(t)||o.nur.includes(t))){const q=pol(x,y,r+(o.off||27),GR[t]),on=gut.includes(t);s+=`<text x="${q[0]}" y="${q[1]+5.500}" text-anchor="middle" font-size="16" font-weight="${on?700:500}" class="halo" fill="${on?'#086A44':'#4A515C'}">${t}</text>`}
 return s}
const zeiger=(x,y,r,wd,leer)=>{const g=GR[wd],a=pol(x,y,r+9,g),b=pol(x,y,r-23,g),d=g*Math.PI/180,n=9.5,p1=[a[0]+n*Math.cos(d),a[1]+n*Math.sin(d)],p2=[a[0]-n*Math.cos(d),a[1]-n*Math.sin(d)];return `<path d="M${p1}L${b}L${p2}Z" fill="${leer?'#fff':'#111214'}" stroke="${leer?'#111214':'#fff'}" stroke-width="2.200" stroke-linejoin="round"/>`};
const windpfeil=(x,y,r)=>{const e=.7071,a=[x-(r+40)*e,y+(r+40)*e],b=[x-(r-4)*e,y+(r-4)*e];return ['#fff:7','#111214:3'].map(v=>{const [c,w]=v.split(':');return `<path d="M${a}L${b}M${b[0]-12} ${b[1]}H${b[0]}V${b[1]+12}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`}).join('')};
const status=t=>`<div class="st"><b>${t}</b><span class="isl"></span><span class="sr"><svg width="18" height="12" viewBox="0 0 18 12" fill="currentColor"><rect y="8" width="3" height="4" rx="1"/><rect x="5" y="5.500" width="3" height="6.500" rx="1"/><rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" width="3" height="12" rx="1"/></svg><svg width="17" height="12" viewBox="0 0 17 12" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 4.200a11 11 0 0 1 15 0M3.700 7a7 7 0 0 1 9.600 0"/><circle cx="8.500" cy="10" r="1" fill="currentColor" stroke-width="1.200"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".5" y=".5" width="23" height="12" rx="3.800" fill="none" stroke="currentColor" opacity=".4"/><rect x="2" y="2" width="20" height="9" rx="2.500" fill="currentColor"/><path d="M25 4.500v4a2.200 2.200 0 0 0 0-4z" fill="currentColor" opacity=".5"/></svg></span></div>`;
const bar=on=>`<div class="bar">${[['map','Karte'],['log','Strecke'],['plus'],['seat','Ansitz'],['me','Ich']].map(([i,t])=>t?`<div class="tab ${t==on?'on':''}">${I(i,25,t==on?2.200:1.700)}<span>${t}</span></div>`:`<div class="plus">${I('plus',24,2.200)}</div>`).join('')}</div>`;
const kopf=(t,r,y=56)=>`<div class="a row sb" style="z-index:5;left:20px;right:20px;top:${y}px;height:44px"><h1 class="nw">${t}</h1>${r}</div>`;
const quelle=(b)=>`<div class="a row sb" style="left:20px;right:20px;bottom:${b}px;font-size:11px;line-height:14px;color:#4A515C;letter-spacing:0;text-shadow:0 0 3px #fff,0 0 3px #fff,0 0 5px #fff"><span><b class="sem">Apple Karten</b>&ensp;<u>Rechtliches</u></span><span><b class="sem">Apple Weather</b>&ensp;<u>Datenquellen</u></span></div>`;
const bild=(x,y)=>`<div class="a nw" style="left:${x}px;top:${y}px;font-size:11px;line-height:14px;color:#4A515C;letter-spacing:0;text-shadow:0 0 3px #fff,0 0 3px #fff">Kartenbild: Apple Karten</div>`;

const SE=innerWidth<400,BARH=SE?62:84;
const statusB=()=>`<img src="sb-${SE?'se':'air'}.png" style="position:absolute;z-index:40;left:0;top:0;width:100%;mix-blend-mode:multiply">`;
const pillH=(t)=>`<div class="a sh row" style="z-index:6;right:20px;top:${t}px;width:96px;height:44px;border-radius:22px;justify-content:space-around;padding:0 4px">${I('layers',22)}<div style="height:22px;width:1px;background:var(--line)"></div>${I('loc',22)}</div>`;
const apfel='<svg width="12" height="14" viewBox="0 0 12 14" style="display:inline-block;vertical-align:-1.5px" fill="currentColor"><path d="M8.300 0c.1 1.500-1.100 2.800-2.500 2.800C5.700 1.400 6.900.2 8.300 0zM6 3.800c.5 0 1.300-.6 2.400-.6 1 0 2 .5 2.700 1.400-2.300 1.300-1.900 4.600.4 5.500-.5 1.400-1.700 3.400-3 3.400-.9 0-1.300-.6-2.400-.6s-1.500.6-2.400.6C2.100 13.500.3 10.400.3 7.700c0-2.700 1.700-4.300 3.400-4.300 1.100 0 1.800.4 2.300.4z"/></svg>';
const quellen=b=>`<div class="a row sb nw" style="z-index:4;left:20px;right:20px;bottom:${b}px;height:20px;font-size:13px;line-height:20px;color:#4A515C;letter-spacing:-.01em;text-shadow:0 0 3px #fff,0 0 3px #fff,0 0 5px #fff"><span>${apfel}<b class="sem">Karten</b>&ensp;<u>Rechtliches</u></span><span>${apfel}<b class="sem">Weather</b>&ensp;<u>Datenquellen</u></span></div>`;
const zeige=h=>{const e=document.getElementById('s');e.innerHTML=h+statusB()+bar('Karte')+'<div class="hi" style="z-index:30"></div>';if(SE)e.classList.add('se')};
