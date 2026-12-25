// Zeichnet die erfundenen Beispielkarten und die Beispielmünze (nur eigene Formen, keine Marken).
// Aufruf: node demo_cards.mjs <Zielordner>  (braucht Playwright und die Schrift Inter)
import {createRequire} from 'module'; const require=createRequire('/opt/node22/lib/node_modules/');
const {chromium}=require('playwright'); import fs from 'fs';
const OUT=process.argv[2]||'art'; const W=945,H=1320;
let seed=1; const R=()=>{seed=(seed*16807)%2147483647; return seed/2147483647};
const stars=(n,h,c='#fff')=>Array.from({length:n},()=>`<circle cx="${R()*860}" cy="${R()*h}" r="${(0.8+R()*2.6).toFixed(1)}" fill="${c}" opacity="${(0.35+R()*0.65).toFixed(2)}"/>`).join('');
const ridge=(y,amp,step,c)=>{let p=`M0 ${y}`;for(let x=0;x<=880;x+=step)p+=` L${x} ${(y-R()*amp).toFixed(0)}`;return `<path d="${p} L880 1100 L0 1100Z" fill="${c}"/>`};
const hill=(y,a,ph,c,wl=520)=>{let p=`M0 1100`;for(let x=0;x<=880;x+=20)p+=` L${x} ${(y+Math.sin((x+ph)/wl*6.283)*a).toFixed(1)}`;return `<path d="${p} L880 1100Z" fill="${c}"/>`};
const g=(id,a,b,c)=>`<linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${a}"/>${c?`<stop offset=".55" stop-color="${b}"/><stop offset="1" stop-color="${c}"/>`:`<stop offset="1" stop-color="${b}"/>`}</linearGradient>`;
const art={
 pharos(){return `<defs>${g('s','#142052','#5B3A7E','#F08A5D')}<linearGradient id="b" x1="0" x2="1"><stop offset="0" stop-color="#FFE9A8" stop-opacity=".95"/><stop offset="1" stop-color="#FFE9A8" stop-opacity="0"/></linearGradient><linearGradient id="b2" x1="1" x2="0"><stop offset="0" stop-color="#FFE9A8" stop-opacity=".8"/><stop offset="1" stop-color="#FFE9A8" stop-opacity="0"/></linearGradient></defs>
 <rect width="860" height="1100" fill="url(#s)"/>${stars(70,480)}
 <path d="M470 312 L900 150 L900 420Z" fill="url(#b)"/><path d="M430 312 L-40 200 L-40 360Z" fill="url(#b2)"/>
 ${hill(800,10,0,'#2B2350',300)}
 <path d="M250 900 Q330 720 450 700 Q590 720 690 900Z" fill="#17142F"/>
 <path d="M398 720 L420 360 H480 L502 720Z" fill="#F6E7D2"/><path d="M450 360 H480 L502 720 H450Z" fill="#D9BFA6"/>
 <path d="M411 500 L489 500 L494 580 L406 580Z" fill="#D2483F"/><path d="M450 500 L489 500 L494 580 L450 580Z" fill="#A9332F"/>
 <rect x="404" y="346" width="92" height="16" rx="4" fill="#17142F"/><rect x="424" y="286" width="52" height="60" fill="#FFF4CF"/><path d="M416 288 Q450 236 484 288Z" fill="#D2483F"/><rect x="447" y="236" width="6" height="26" fill="#17142F"/>
 ${hill(880,14,120,'#3B2A5C',260)}${hill(930,12,30,'#241B45',220)}${hill(985,12,180,'#151230',240)}
 ${Array.from({length:26},(_,i)=>`<circle cx="${450+(R()-.3)*380}" cy="${300-R()*230}" r="${1.5+R()*4}" fill="#FFD27A" opacity="${.4+R()*.6}"/>`).join('')}
 ${Array.from({length:9},(_,i)=>`<rect x="${380+R()*140-20}" y="${850+i*20}" width="${30+R()*90}" height="4" rx="2" fill="#FFD9A0" opacity=".55"/>`).join('')}`},
 lacus(){return `<defs>${g('s','#0B1437','#223A7A','#6F8FD6')}</defs><rect width="860" height="1100" fill="url(#s)"/>${stars(150,560)}
 <path d="M640 90 L380 330" stroke="#fff" stroke-width="4" stroke-linecap="round" opacity=".85"/><circle cx="380" cy="330" r="9" fill="#fff"/>
 ${ridge(640,190,70,'#18285C')}${ridge(660,90,50,'#0F1B45')}
 <rect y="650" width="860" height="460" fill="#152457"/>${Array.from({length:60},()=>`<rect x="${R()*840}" y="${670+R()*400}" width="${10+R()*70}" height="3" rx="1.5" fill="#9FB7F2" opacity="${.15+R()*.45}"/>`).join('')}
 <path d="M350 790 Q430 830 520 790 L500 822 Q430 846 370 822Z" fill="#070D26"/><path d="M430 792 V690 L490 780Z" fill="#F4EEDC"/>`},
 shirt(n,a,b,c,num){return `<rect width="860" height="1100" fill="${a}"/>${Array.from({length:9},(_,i)=>`<rect x="${i*110-40}" y="-50" width="52" height="1250" transform="rotate(14 430 550)" fill="${b}" opacity=".5"/>`).join('')}
 <circle cx="430" cy="470" r="330" fill="${b}" opacity=".75"/>
 <path d="M300 210 Q430 290 560 210 L700 270 L790 480 L660 530 L640 470 L640 860 Q430 900 220 860 L220 470 L200 530 L70 480 L160 270Z" fill="${c}"/>
 <path d="M300 210 Q430 290 560 210 L540 200 Q430 262 320 200Z" fill="${num}"/><path d="M640 470 L640 860 Q590 872 540 877 Q600 640 560 300 Z" fill="#000" opacity=".07"/>
 <path d="M700 270 L790 480 L770 488 L684 262Z" fill="${num}"/><path d="M160 270 L70 480 L90 488 L176 262Z" fill="${num}"/>
 <text x="430" y="690" font-family="Inter Display" font-weight="800" font-size="360" text-anchor="middle" fill="${num}">${n}</text>`},
 ventus(){return `<defs>${g('s','#BFE7E4','#EAF6DC')}</defs><rect width="860" height="1100" fill="url(#s)"/><circle cx="640" cy="230" r="86" fill="#FFF6D0"/>
 ${hill(560,60,0,'#9CCFA0',900)}${hill(660,50,320,'#6DB07D',760)}
 <g stroke="#fff" stroke-width="7" fill="none" stroke-linecap="round" opacity=".9"><path d="M60 330 H420 Q500 330 500 276 Q500 236 460 236 Q428 236 428 264"/><path d="M150 392 H600 Q664 392 664 440 Q664 476 630 476"/><path d="M30 454 H330"/></g>
 <path d="M592 720 V470" stroke="#5B4636" stroke-width="16"/><path d="M592 480 Q470 470 480 380 Q500 300 600 320 Q700 300 716 390 Q716 480 592 480Z" fill="#2F7A5B"/>
 ${hill(780,40,100,'#3F8C63',620)}${Array.from({length:130},()=>{const x=R()*860,y=840+R()*240,h=40+R()*80;return `<path d="M${x} ${y} q8 -${h*.6} 34 -${h}" stroke="${R()>.5?'#245F47':'#2F7A5B'}" stroke-width="6" fill="none" stroke-linecap="round"/>`}).join('')}
 ${Array.from({length:22},()=>`<circle cx="${R()*860}" cy="${820+R()*240}" r="7" fill="#FFF1B8"/>`).join('')}`},
 crystal(){const c=(x,y,w,h,a,r=0)=>`<g transform="translate(${x} ${y}) rotate(${r})"><path d="M0 ${-h} L${w} ${-h*.72} L${w} 0 H${-w} L${-w} ${-h*.72}Z" fill="${a[0]}"/><path d="M0 ${-h} L${w} ${-h*.72} L${w} 0 H${w*.25} L${w*.25} ${-h*.66}Z" fill="${a[1]}"/><path d="M0 ${-h} L${w*.25} ${-h*.66} L${-w} ${-h*.72}Z" fill="${a[2]}"/></g>`;
 return `<defs><radialGradient id="s" cx=".5" cy=".55" r=".75"><stop offset="0" stop-color="#9BE3EA"/><stop offset=".5" stop-color="#2C7DA0"/><stop offset="1" stop-color="#0D2D4A"/></radialGradient></defs><rect width="860" height="1100" fill="url(#s)"/>
 <path d="M0 0 H860 V260 L760 130 L690 330 L600 110 L500 250 L420 90 L300 300 L210 120 L110 280 L0 170Z" fill="#0A2238"/>
 ${c(210,860,58,330,['#5BC0D6','#3A94B4','#C9F3F5'],-16)}${c(660,860,64,380,['#5BC0D6','#3A94B4','#C9F3F5'],15)}${c(330,880,70,480,['#7FD6E3','#4DA9C6','#E4FBFA'],-6)}${c(540,880,60,410,['#7FD6E3','#4DA9C6','#E4FBFA'],7)}${c(435,900,84,640,['#A8ECEF','#63C1D6','#FFFFFF'],0)}
 ${ridge(900,70,60,'#0A2238')}`},
 mons(){return `<defs>${g('s','#2D5DA8','#A9CBEE','#F3E6E0')}</defs><rect width="860" height="1100" fill="url(#s)"/><circle cx="210" cy="230" r="74" fill="#fff" opacity=".95"/>${stars(30,300)}
 <path d="M-40 900 L250 470 L330 560 L520 250 L660 470 L720 410 L940 800 V1100 H-40Z" fill="#5E86BC"/>
 <path d="M520 250 L660 470 L610 520 L560 450 L530 560 L480 470 L430 540 L400 446Z" fill="#fff"/><path d="M250 470 L330 560 L290 600 L250 550 L200 620 L180 574Z" fill="#fff"/><path d="M720 410 L812 575 L760 560 L720 610 L690 440Z" fill="#fff"/>
 <path d="M520 250 L660 470 L720 410 L940 800 V1100 H600 Q500 700 520 250Z" fill="#27497C" opacity=".32"/>
 ${hill(860,34,60,'#DCE8F5',700)}${hill(940,30,300,'#fff',640)}
 ${[90,150,214,640,700,780].map((x,i)=>`<g transform="translate(${x} ${905+(i%3)*24})"><path d="M0 -120 L34 -40 H18 L44 10 H-44 L-18 -40 H-34Z" fill="#1F3F68"/></g>`).join('')}`},
 vulcan(){return `<defs>${g('s','#1B0F22','#5E1B2E','#E4572E')}</defs><rect width="860" height="1100" fill="url(#s)"/>${stars(40,360,'#FFD9B0')}
 <path d="M360 430 Q300 300 380 210 Q340 120 450 90 Q560 70 560 180 Q650 230 560 330 Q570 400 500 430Z" fill="#3A1A2A"/><path d="M400 420 Q360 320 430 250 Q410 170 480 160 Q540 170 530 240 Q580 290 520 350 L490 425Z" fill="#6E2A35"/>
 <path d="M-20 1000 L330 450 Q430 420 530 450 L880 1000 V1100 H-20Z" fill="#22101C"/><path d="M530 450 L880 1000 V1100 H470 Q560 760 470 440Z" fill="#160A13"/>
 <path d="M352 440 Q430 470 508 440 L486 520 Q520 600 470 680 Q500 780 440 900 Q400 780 420 690 Q360 600 392 520Z" fill="#FF7A2F"/><path d="M400 452 Q430 462 462 452 L450 540 Q474 610 444 690 Q452 760 436 820 Q424 740 434 680 Q400 600 416 530Z" fill="#FFD26A"/>
 ${Array.from({length:40},()=>`<circle cx="${430+(R()-.5)*480}" cy="${430-R()*330}" r="${2+R()*6}" fill="#FFB347" opacity="${.4+R()*.6}"/>`).join('')}${ridge(1010,60,70,'#0E060C')}`},
 flame(){return `<defs><radialGradient id="s" cx=".5" cy=".6" r=".7"><stop offset="0" stop-color="#FFC27A"/><stop offset=".45" stop-color="#C4622D"/><stop offset="1" stop-color="#4A1E1C"/></radialGradient></defs><rect width="860" height="1100" fill="url(#s)"/>
 <path d="M430 270 Q590 450 580 610 Q570 770 430 780 Q290 770 280 620 Q290 520 350 460 Q360 520 400 540 Q380 400 430 270Z" fill="#FF7A2F"/><path d="M440 420 Q530 540 520 640 Q510 750 430 756 Q344 750 342 650 Q350 590 384 560 Q396 600 424 606 Q410 510 440 420Z" fill="#FFC145"/><path d="M432 570 Q486 640 474 694 Q462 742 430 744 Q388 740 388 690 Q396 650 432 570Z" fill="#FFF3C4"/>
 <g transform="translate(430 800)"><rect x="-190" y="-20" width="380" height="52" rx="26" fill="#3A1A16" transform="rotate(10)"/><rect x="-190" y="-20" width="380" height="52" rx="26" fill="#57291F" transform="rotate(-10)"/><circle cx="-187" cy="37" r="17" fill="#C98B5E"/></g>
 <ellipse cx="430" cy="880" rx="330" ry="34" fill="#2A100F" opacity=".7"/>${Array.from({length:18},()=>`<circle cx="${300+R()*260}" cy="${140+R()*260}" r="${2+R()*5}" fill="#FFE1A0"/>`).join('')}`}
};
const C=[
 [1,'Pharos Ignis','Solara','112/180','#1C2550','#F0A36B',()=>art.pharos(),54,42,46,50,true],
 [2,'Lacus Stella','Solara','114/180','#101B45','#B9C9F7',()=>art.lacus(),48,48,48,48],
 [3,'N° 9 Rookie','Liga 96/97','45','#F4F1E8','#12613F',()=>art.shirt('9','#1C7A4F','#156040','#FBF8EF','#12613F'),46,50,48,48],
 [4,'Ventus Viridis','Solara','117/180','#2C6B50','#E8F6D8',()=>art.ventus(),48,46,48,48],
 [5,'Crystallum','Solara','113/180','#0E3552','#A8ECEF',()=>art.crystal(),50,44,46,50],
 [6,'Mons Albus','Solara','116/180','#E9F0F8','#27497C',()=>art.mons(),48,48,46,48],
 [7,'Vulcanus','Solara','110/180','#2A0F1A','#FF9A52',()=>art.vulcan(),48,48,48,48],
 [8,'Flammula','Solara','109/180','#6B2A1E','#FFD9A0',()=>art.flame(),44,50,48,46],
 [9,'N° 1','Liga 98/99','12','#F4F1E8','#8A2D2D',()=>art.shirt('1','#D9A441','#C88F2E','#23262E','#F6D48A'),44,52,46,48]];
function card(c){const [i,name,set,num,edge,ink,f,l,r,t,b,worn]=c; seed=i*977+5;
 const iw=W-l-r, ih=H-t-b, dark=['#F4F1E8','#E9F0F8'].includes(edge); const plate=dark?'#FFFFFF':edge;
 const scuff=worn?`<filter id="wear" x="-20%" y="-20%" width="140%" height="140%"><feTurbulence type="fractalNoise" baseFrequency=".12" numOctaves="3" seed="4"/><feDisplacementMap in="SourceGraphic" scale="11"/><feGaussianBlur stdDeviation=".7"/></filter><g fill="none" stroke="#F1E9DC" stroke-linecap="round" filter="url(#wear)"><path d="M3 ${H-128} V${H-46} A43 43 0 0 0 46 ${H-3} H138" stroke-width="5" stroke-dasharray="22 7 9 15 30 5 14 9 5 18" opacity=".85"/><path d="M8 ${H-70} V${H-46} A38 38 0 0 0 46 ${H-8} H84" stroke-width="4" stroke-dasharray="7 13 16 9 3 11" opacity=".6"/><path d="M15 ${H-50} A32 32 0 0 0 47 ${H-15}" stroke-width="3" stroke-dasharray="3 9 6 12" opacity=".45"/></g>`:'';
 return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}">${worn?`<rect width="${W}" height="${H}" fill="#2A2D33"/>`:""}<rect width="${W}" height="${H}" rx="${worn?46:0}" fill="${edge}"/>
 <svg x="${l}" y="${t}" width="${iw}" height="${ih}" viewBox="0 0 ${iw} ${ih}"><rect width="${iw}" height="${ih}" fill="${plate}"/>
 <svg width="${iw}" height="1010" viewBox="0 0 860 1020" preserveAspectRatio="xMidYMid slice">${f()}</svg>
 <rect y="1010" width="${iw}" height="6" fill="${ink}"/>
 <text x="36" y="1108" font-family="Inter Display" font-weight="700" font-size="74" letter-spacing="-1.5" fill="${ink}">${name}</text>
 <text x="37" y="1174" font-family="Inter" font-weight="500" font-size="33" fill="${ink}" opacity=".8">${set}</text>
 <text x="${iw-36}" y="1174" text-anchor="end" font-family="Inter" font-weight="600" font-size="33" fill="${ink}">${num}</text></svg>
 <rect x="${l}" y="${t}" width="${iw}" height="${ih}" fill="none" stroke="${ink}" stroke-width="4"/>${scuff}</svg>`}
const br=await chromium.launch(); const p=await br.newPage({viewport:{width:W,height:H}});
for(const c of C){await p.setContent(`<body style="margin:0">${card(c)}</body>`); await p.waitForTimeout(80); await p.screenshot({path:`${OUT}/sample-${c[0]}.jpg`,type:'jpeg',quality:c[0]==1?90:82})}
// Foto auf Tisch
await p.setViewportSize({width:1500,height:2000});
await p.setContent(`<body style="margin:0;background:radial-gradient(circle at 45% 40%,#3C4149,#23262C 75%);width:1500px;height:2000px;overflow:hidden"><svg width="1500" height="2000" style="position:absolute"><filter id="n"><feTurbulence type="fractalNoise" baseFrequency=".8" numOctaves="3"/><feColorMatrix values="0 0 0 0 1 0 0 0 0 1 0 0 0 0 1 0 0 0 .10 0"/></filter><rect width="1500" height="2000" filter="url(#n)"/></svg><div style="position:absolute;left:277px;top:330px;transform:rotate(3deg);border-radius:46px;overflow:hidden;width:945px;height:1320px;box-shadow:0 4px 8px #0008,0 30px 60px #0009">${card(C[0]).replace('<svg ','<svg style="display:block" ')}</div></body>`);
await p.waitForTimeout(100); await p.screenshot({path:`${OUT}/demo-scan.jpg`,type:'jpeg',quality:86});
// Muenze
await p.setViewportSize({width:1200,height:1200}); seed=77;
const beads=Array.from({length:120},(_,i)=>{const a=i*3*Math.PI/180;return `<circle cx="${600+Math.cos(a)*478}" cy="${600+Math.sin(a)*478}" r="8" fill="#F5F5F2"/><circle cx="${602+Math.cos(a)*478}" cy="${603+Math.sin(a)*478}" r="7" fill="#A9AAA8"/>`}).join('');
const emb=(s,x,y,sz,w=700,ls=0)=>`<text x="${x+3}" y="${y+4}" text-anchor="middle" font-family="Inter Display" font-weight="${w}" font-size="${sz}" letter-spacing="${ls}" fill="#6F716F">${s}</text><text x="${x-2}" y="${y-3}" text-anchor="middle" font-family="Inter Display" font-weight="${w}" font-size="${sz}" letter-spacing="${ls}" fill="#fff">${s}</text><text x="${x}" y="${y}" text-anchor="middle" font-family="Inter Display" font-weight="${w}" font-size="${sz}" letter-spacing="${ls}" fill="#C9CAC7">${s}</text>`;
await p.setContent(`<body style="margin:0;background:#2A2D33"><div style="position:absolute;left:80px;top:80px;width:1040px;height:1040px;border-radius:50%;box-shadow:0 30px 60px #000a"></div><div style="position:absolute;left:80px;top:80px;width:1040px;height:1040px;border-radius:50%;background:conic-gradient(from 20deg,#EDEDEA,#B5B6B3,#F4F4F1,#A6A7A5,#E3E3E0,#9C9E9C,#EFEFEC,#B0B1AF,#EDEDEA)"></div><svg style="position:absolute;left:0;top:0" width="1200" height="1200">${beads}<circle cx="600" cy="600" r="452" fill="#C4C5C2"/><circle cx="600" cy="600" r="452" fill="url(#q)"/><defs><radialGradient id="q" cx=".35" cy=".3" r=".9"><stop offset="0" stop-color="#fff" stop-opacity=".7"/><stop offset=".6" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#555" stop-opacity=".35"/></radialGradient></defs>${emb('5',600,690,470,700)}${emb('MARK',606,830,110,700,12)}${emb('1975 D',600,940,72,600,6)}<path d="M600 210 L700 268 L600 326 L500 268Z" fill="none" stroke="#fff" stroke-width="5"/><path d="M603 214 L704 272 L603 330 L503 272Z" fill="none" stroke="#7b7d7b" stroke-width="4"/>${Array.from({length:14},()=>`<path d="M${300+R()*600} ${300+R()*600} l${(R()-.5)*90} ${(R()-.5)*40}" stroke="#8d8f8d" stroke-width="1.5" opacity=".6"/>`).join('')}</svg></body>`);
await p.waitForTimeout(100); await p.screenshot({path:`${OUT}/demo-coin.jpg`,type:'jpeg',quality:84});
await br.close();
