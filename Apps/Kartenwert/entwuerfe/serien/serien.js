// Zwei weitere erfundene Serien, reine Flaechen: „Silva“ (Figur, weisser Rahmen, Name oben) und „Liga“ (Sport, randlos, Name hochkant).
const {chromium}=require('/opt/node22/lib/node_modules/playwright');
const W=945,H=1320,F=`font-family="Inter Display"`;
// Glied: zwei Kreise mit ihren Tangenten verbunden
const limb=(x1,y1,r1,x2,y2,r2,f)=>{const d=Math.hypot(x2-x1,y2-y1),a=Math.atan2(y2-y1,x2-x1),b=Math.acos((r1-r2)/d),p=(x,y,r,t)=>`${(x+r*Math.cos(t)).toFixed(1)} ${(y+r*Math.sin(t)).toFixed(1)}`;
 return `<path fill="${f}" d="M${p(x1,y1,r1,a+b)}L${p(x2,y2,r2,a+b)}A${r2} ${r2} 0 0 0 ${p(x2,y2,r2,a-b)}L${p(x1,y1,r1,a-b)}A${r1} ${r1} 0 ${r1>r2?1:0} 0 ${p(x1,y1,r1,a+b)}Z"/>`};
const star=(x,y,r,f,q=.42,n=5)=>`<path fill="${f}" d="M${Array.from({length:2*n},(_,i)=>{const s=i%2?r*q:r,t=i*Math.PI/n;return `${(x+s*Math.sin(t)).toFixed(1)} ${(y-s*Math.cos(t)).toFixed(1)}`}).join('L')}Z"/>`;
const ball=(x,y,r)=>{let s=`<circle cx="${x}" cy="${y}" r="${r}" fill="#fff"/><clipPath id="b"><circle cx="${x}" cy="${y}" r="${r}"/></clipPath><g clip-path="url(#b)" fill="#14161B">`;
 const pent=(cx,cy,q,o)=>`<path d="M${[0,1,2,3,4].map(i=>`${cx+q*Math.sin(o+i*1.2566)} ${cy-q*Math.cos(o+i*1.2566)}`).join('L')}Z"/>`;
 s+=pent(x,y,r*.36,.2);for(let i=0;i<5;i++){const t=.2+i*1.2566,c=x+r*.98*Math.sin(t),d=y-r*.98*Math.cos(t);s+=pent(c,d,r*.36,t+Math.PI)+`<path d="M${x+r*.34*Math.sin(t)} ${y-r*.34*Math.cos(t)}L${c} ${d}" stroke="#14161B" stroke-width="${r*.06}"/>`}
 return s+'</g>'};
function lepus(){
 const ink='#17142B',gelb='#FFC72C',rot='#F4513B',hell='#FFFFFF',tuerkis='#0FA39A',grau='#E4E2EC';
 return `<rect width="${W}" height="${H}" fill="#E6E7ED"/><clipPath id="p"><rect x="48" y="48" width="849" height="1224" rx="14"/></clipPath><g clip-path="url(#p)">
 <rect width="${W}" height="${H}" fill="${gelb}"/>
 <path d="M48 900L300 560 520 900Z" fill="#F5A81C"/><path d="M430 900L700 500 960 900Z" fill="#F5A81C"/>
 <rect x="0" y="880" width="${W}" height="300" fill="${tuerkis}"/>
 <!-- Stab -->
 <rect x="742" y="470" width="22" height="720" fill="${ink}"/>${star(753,430,92,rot)}
 <!-- Umhang -->
 <path d="M472 640C300 640 214 900 176 1190H768C730 900 644 640 472 640Z" fill="${ink}"/>
 <path d="M472 760L392 1190H552Z" fill="${rot}"/>
 ${star(300,1020,30,gelb)}${star(258,1130,22,gelb)}${star(352,900,18,gelb)}${star(640,1080,30,gelb)}${star(600,940,18,gelb)}
 <!-- Arm am Stab -->
 ${limb(620,800,56,744,832,44,ink)}<circle cx="752" cy="838" r="40" fill="${hell}"/>
 <!-- Kragen -->
 <path d="M300 742L472 690 644 742 560 830 472 770 384 830Z" fill="${hell}"/>
 <!-- Ohren -->
 <g transform="rotate(-9 400 470)"><path d="M400 520C330 420 330 280 400 214 470 280 470 420 400 520Z" fill="${hell}"/><path d="M400 500C366 420 366 320 400 270 434 320 434 420 400 500Z" fill="${rot}"/></g>
 <g transform="rotate(13 544 470)"><path d="M544 520C474 420 474 280 544 214 614 280 614 420 544 520Z" fill="${hell}"/><path d="M544 500C510 420 510 320 544 270 578 320 578 420 544 500Z" fill="${rot}"/></g>
 <!-- Kopf: zwei Haelften, eine im Schatten -->
 <path d="M472 440C350 440 300 540 318 630 334 706 410 752 472 752Z" fill="${hell}"/><path d="M472 440C594 440 644 540 626 630 610 706 534 752 472 752Z" fill="${grau}"/>
 <path d="M362 592a44 40 0 0 1 84 6c-26 18-62 16-84-6Z" fill="${ink}"/><path d="M582 592a44 40 0 0 0-84 6c26 18 62 16 84-6Z" fill="${ink}"/><circle cx="410" cy="586" r="9" fill="#fff"/><circle cx="546" cy="586" r="9" fill="#fff"/>
 <path d="M444 654h56l-28 30Z" fill="${rot}"/><path d="M472 684v22" stroke="${ink}" stroke-width="8"/><path d="M434 706c10 16 28 16 38 0 10 16 28 16 38 0" fill="none" stroke="${ink}" stroke-width="8" stroke-linecap="round"/>
 <rect x="0" y="1172" width="${W}" height="110" fill="#E6E7ED"/></g>
 <text x="84" y="164" ${F} font-weight="800" font-size="104" letter-spacing="-4" fill="${ink}">Lepus Magus</text>
 <text x="66" y="1247" ${F} font-weight="700" font-size="50" letter-spacing="-1" fill="${ink}">Silva</text><text x="879" y="1247" ${F} font-weight="600" font-size="46" text-anchor="end" fill="${ink}">14/60</text>`}
function liga({grund,streif,ziffer,nr,name,jahr,karte,bild}){
 const L=170;return `<rect width="${W}" height="${H}" fill="${grund}"/>
 ${[0,1,2].map(i=>`<path d="M${L+i*330} ${H}L${L+430+i*330} 0H${L+595+i*330}L${L+165+i*330} ${H}Z" fill="${streif}"/>`).join('')}
 <text x="${ziffer.x}" y="${ziffer.y}" ${F} font-weight="900" font-size="${ziffer.s}" text-anchor="middle" fill="#fff" fill-opacity=".96" letter-spacing="-30">${nr}</text>
 ${bild}
 <rect width="${L}" height="${H}" fill="#14161B"/>
 <text transform="translate(${L-46} ${H-190}) rotate(-90)" ${F} font-weight="800" font-size="112" letter-spacing="-3" fill="#fff">${name}</text>
 <text transform="translate(${L-60} 48) rotate(-90)" text-anchor="end" ${F} font-weight="500" font-size="46" fill="#fff">${jahr}</text>
 <text x="${L/2}" y="${H-60}" ${F} font-weight="800" font-size="76" text-anchor="middle" fill="${grund}">${karte}</text>`}
function neun(){ // Stuermer beim Schuss
 const haut='#8C4A2F',haar='#1B1210',tri='#F0402F',tri2='#C92B22',hose='#FFFFFF',schuh='#14161B',b=[];
 b.push(limb(560,470,40,690,560,30,tri2),limb(690,560,29,800,500,22,haut),`<circle cx="812" cy="492" r="28" fill="${haut}"/>`); // hinterer Arm
 b.push(limb(520,800,72,470,985,50,'#DADDE6'),limb(470,985,46,392,1130,34,haut),limb(452,1022,46,392,1130,38,tri2),limb(392,1150,34,470,1180,24,schuh)); // Standbein
 b.push(`<path d="M424 452C470 420 560 424 604 462L618 640 604 806 452 812 440 640Z" fill="${tri}"/>`,`<path d="M500 432h52l18 376h-56Z" fill="#fff"/>`);
 b.push(limb(546,806,78,690,900,52,hose),`<path d="M446 790L606 784 640 872 456 876Z" fill="${hose}"/>`,limb(690,900,46,800,1010,34,haut),limb(720,930,46,806,1018,37,tri),limb(812,1034,32,884,1002,24,schuh)); // Schussbein
 b.push(limb(456,480,42,352,590,31,tri),limb(352,590,30,268,520,23,haut),`<circle cx="258" cy="512" r="29" fill="${haut}"/>`);
 b.push(limb(520,400,40,520,450,42,haut),`<circle cx="534" cy="322" r="82" fill="${haut}"/>`,`<path d="M452 330C440 236 520 212 566 228 610 238 628 280 616 306 570 300 540 290 520 282 512 312 500 332 486 352Z" fill="${haar}"/>`,`<circle cx="470" cy="262" r="40" fill="${haar}"/>`);
 return `<ellipse cx="560" cy="1206" rx="300" ry="20" fill="#0B0D12" fill-opacity=".22"/>`+b.join('')+ball(832,1120,66)}
function eins(){ // Torwart im Sprung
 const haut='#F0B48C',tri='#2C2A6B',tri2='#1F1D52',hose='#14161B',b=[];
 b.push(limb(470,800,62,400,980,46,hose),limb(400,980,42,300,1080,30,haut),limb(376,1006,44,300,1080,36,tri),limb(296,1090,30,250,1150,22,'#fff'));
 b.push(limb(520,810,62,590,980,44,hose),limb(590,980,40,520,1120,30,haut),limb(576,1010,43,520,1120,35,tri),limb(516,1132,30,560,1186,22,'#fff'));
 b.push(limb(620,560,46,740,430,34,tri2),limb(740,430,34,800,300,28,tri2),limb(520,560,46,600,400,34,tri),limb(600,400,34,700,290,28,tri));
 b.push(`<path d="M452 540C520 490 620 510 668 566L590 800 436 840Z" fill="${tri}"/><path d="M448 660L640 640 626 690 444 712Z" fill="#fff"/>`);
 b.push(limb(604,486,34,592,540,36,haut),`<circle cx="626" cy="438" r="0"/>`,`<circle cx="560" cy="428" r="0"/>`,`<circle cx="650" cy="462" r="70" fill="${haut}"/>`,`<path d="M584 470C570 390 640 366 690 392 716 408 722 440 716 452 680 440 650 442 628 440 622 470 606 488 596 500Z" fill="#5A2E1A"/>`);
 return b.join('')+ball(796,212,70)+`<g fill="#fff">${[[704,262],[822,290]].map(([x,y],i)=>`<rect x="${x-38}" y="${y-34}" width="76" height="84" rx="30" transform="rotate(${i?-8:38} ${x} ${y})"/>`).join('')}</g>`}
const alle={'sample-2':lepus(),'sample-3':liga({grund:'#12B886',streif:'#0FA678',ziffer:{x:570,y:1010,s:1150},nr:9,name:'N° 9 Rookie',jahr:'Liga 96/97',karte:45,bild:neun()}),
 'sample-9':liga({grund:'#FF9F1C',streif:'#F58F0A',ziffer:{x:560,y:1010,s:1150},nr:1,name:'N° 1',jahr:'Liga 98/99',karte:12,bild:eins()})};
(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:W,height:H}});
for(const [n,s] of Object.entries(alle)){await p.setContent(`<body style="margin:0"><svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" style="display:block">${s}</svg></body>`);await p.waitForTimeout(200);await p.screenshot({path:n+'.jpg',type:'jpeg',quality:92})}await b.close()})();
