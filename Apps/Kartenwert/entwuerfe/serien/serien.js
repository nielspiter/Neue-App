// Beispielkarten, alle im Code gezeichnet: Serie „Solara“ (Figuren) und Serie „Liga“ (Sport, randlos, Name hochkant). Erfunden, keine Marken.
const {chromium}=require('/opt/node22/lib/node_modules/playwright');
const K=+process.argv[2]||1; // 3: groß, für fotos.py (hi-1.png …)
const W=945,H=1320,F=`font-family="Inter Display"`;
// Glied: zwei Kreise mit ihren Tangenten verbunden
const limb=(x1,y1,r1,x2,y2,r2,f)=>{const d=Math.hypot(x2-x1,y2-y1),a=Math.atan2(y2-y1,x2-x1),b=Math.acos((r1-r2)/d),p=(x,y,r,t)=>`${(x+r*Math.cos(t)).toFixed(1)} ${(y+r*Math.sin(t)).toFixed(1)}`;
 return `<path fill="${f}" d="M${p(x1,y1,r1,a+b)}L${p(x2,y2,r2,a+b)}A${r2} ${r2} 0 0 0 ${p(x2,y2,r2,a-b)}L${p(x1,y1,r1,a-b)}A${r1} ${r1} 0 ${r1>r2?1:0} 0 ${p(x1,y1,r1,a+b)}Z"/>`};
const star=(x,y,r,f,q=.42,n=5)=>`<path fill="${f}" d="M${Array.from({length:2*n},(_,i)=>{const s=i%2?r*q:r,t=i*Math.PI/n;return `${(x+s*Math.sin(t)).toFixed(1)} ${(y-s*Math.cos(t)).toFixed(1)}`}).join('L')}Z"/>`;
const ball=(x,y,r)=>{let s=`<circle cx="${x}" cy="${y}" r="${r}" fill="#fff"/><clipPath id="b"><circle cx="${x}" cy="${y}" r="${r}"/></clipPath><g clip-path="url(#b)" fill="#14161B">`;
 const pent=(cx,cy,q,o)=>`<path d="M${[0,1,2,3,4].map(i=>`${cx+q*Math.sin(o+i*1.2566)} ${cy-q*Math.cos(o+i*1.2566)}`).join('L')}Z"/>`;
 s+=pent(x,y,r*.36,.2);for(let i=0;i<5;i++){const t=.2+i*1.2566,c=x+r*.98*Math.sin(t),d=y-r*.98*Math.cos(t);s+=pent(c,d,r*.36,t+Math.PI)+`<path d="M${x+r*.34*Math.sin(t)} ${y-r*.34*Math.cos(t)}L${c} ${d}" stroke="#14161B" stroke-width="${r*.06}"/>`}
 return s+'</g>'};
// Serie Solara: farbiger Rahmen, Name oben, helle Leiste mit Set und Nummer. Alle Figuren haben dieselben Augen.
const solara=({rahmen,name,farbe,nr,ink,m=[48,48,48,48],bild})=>{const [l,r,t,b]=m;return `<rect width="${W}" height="${H}" fill="${rahmen}"/>
 <clipPath id="p"><rect x="${l}" y="${t}" width="${W-l-r}" height="${H-t-b}" rx="22"/></clipPath><g clip-path="url(#p)">${bild}
 <rect x="0" y="1160" width="${W}" height="160" fill="#F1F1F6"/></g>
 <text x="86" y="166" ${F} font-weight="800" font-size="104" letter-spacing="-4" fill="${farbe}">${name}</text>
 <circle cx="104" cy="1215" r="15" fill="${ink}"/><text x="134" y="1233" ${F} font-weight="700" font-size="50" letter-spacing="-1" fill="${ink}">Solara</text>
 <text x="${W-l-38}" y="1232" ${F} font-weight="600" font-size="46" text-anchor="end" fill="${ink}">${nr}/180</text>`};
const auge=(x,y,k,f,d=1)=>`<g transform="translate(${x} ${y}) scale(${k*d} ${k})"><path d="M-44 10a44 40 0 0 1 84 6c-26 18-62 16-84-6Z" fill="${f}"/><circle cx="4" cy="4" r="9" fill="#fff"/></g>`;
function lepus(){const ink='#17142B',gelb='#FFC72C',rot='#F4513B',hell='#FFFFFF',tuerkis='#0FA39A',grau='#E4E2EC';
 return solara({rahmen:'#0B6660',name:'Lepus Magus',farbe:ink,nr:114,ink,bild:`<rect width="${W}" height="${H}" fill="${gelb}"/>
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
`})}
function vulcanus(){const ink='#3A0A22',berg='#4A0F2C',tief='#330820',lava='#FF6A2B',hell='#FFC24A',rot='#D81E45',sonne='#FFB9A0',rauch='#F6DDE2',rauch2='#E6B7C3';
 return solara({rahmen:'#7C0F33',name:'Vulcanus',farbe:'#FFFFFF',nr:110,ink,bild:`<rect width="${W}" height="${H}" fill="${rot}"/>
 <circle cx="472" cy="610" r="330" fill="${sonne}"/>
 <path d="M-20 1000L190 700 400 1000Z" fill="#B01238"/><path d="M560 1000L800 640 1010 1000Z" fill="#B01238"/>
 <!-- Rauch -->
 <g fill="${rauch2}"><circle cx="560" cy="430" r="92"/><circle cx="650" cy="330" r="112"/><circle cx="770" cy="262" r="84"/><rect x="452" y="420" width="96" height="150" rx="48"/></g>
 <g fill="${rauch}"><circle cx="520" cy="452" r="78"/><circle cx="590" cy="352" r="96"/><circle cx="716" cy="272" r="88"/><circle cx="806" cy="316" r="50"/><rect x="430" y="430" width="84" height="150" rx="42"/></g>
 <!-- Berg, zwei Haelften -->
 <path d="M356 560L472 600 472 1200H-60C150 1080 280 800 356 560Z" fill="${berg}"/><path d="M588 560L472 600V1200H1005C795 1080 664 800 588 560Z" fill="${tief}"/>
 <ellipse cx="472" cy="566" rx="117" ry="34" fill="${lava}"/><ellipse cx="472" cy="560" rx="78" ry="17" fill="${hell}"/>
 <!-- Lava -->
 <path d="M372 580C376 660 340 700 352 776 358 812 398 812 402 776 408 716 420 690 424 640 430 700 424 720 440 736 456 746 470 730 470 706L474 598Z" fill="${lava}"/>
 <path d="M572 580C566 670 604 720 588 806 580 846 534 842 530 804 528 756 540 716 520 668 512 640 500 630 494 598Z" fill="${lava}"/>
 <path d="M548 610C552 680 574 730 564 794 560 812 548 812 546 794 546 744 556 712 540 660Z" fill="${hell}"/>
 <!-- Gesicht -->
 ${auge(392,900,1.25,'#fff')}${auge(552,900,1.25,'#fff',-1)}<circle cx="402" cy="908" r="17" fill="${ink}"/><circle cx="542" cy="908" r="17" fill="${ink}"/>
 <path d="M428 1006c16 18 72 18 88 0" fill="none" stroke="${hell}" stroke-width="14" stroke-linecap="round"/>
 <!-- Funken -->
 ${star(250,420,30,hell)}${star(176,560,18,hell)}${star(330,330,18,'#fff')}${star(300,520,14,'#fff')}
 <path d="M0 1130C160 1090 300 1150 472 1118 650 1086 800 1150 945 1110V1200H0Z" fill="${lava}"/>`})}
function pharos(){const nacht='#2A2478',ink='#1B1747',licht='#FFD84D',rot='#F0402F',weiss='#FFFFFF',grau='#DAD8EC',fels='#1B1747',fels2='#120F36',meer='#1597C9',meer2='#3CB6E0';
 return solara({rahmen:'#1B1747',name:'Pharos Ignis',farbe:'#FFFFFF',nr:112,ink,m:[54,42,46,50],bild:`<rect width="${W}" height="${H}" fill="${nacht}"/>
 <!-- Strahl -->
 <path d="M472 420L-40 250V600Z" fill="${licht}"/><path d="M472 420L985 250V600Z" fill="#F7B92B"/>
 <circle cx="472" cy="420" r="150" fill="#FFF1B0"/>
 ${star(150,760,26,weiss)}${star(256,682,14,weiss)}${star(800,720,22,weiss)}${star(700,800,13,weiss)}${star(700,250,16,weiss)}${star(220,240,16,weiss)}
 <rect x="0" y="930" width="${W}" height="260" fill="${meer}"/><path d="M0 1010q59-34 118 0t118 0 118 0 118 0 118 0 118 0 118 0 118 0V1040H0Z" fill="${meer2}"/>
 <!-- Fels -->
 <path d="M130 1200L262 1010 350 1040 472 930V1200Z" fill="${fels}"/><path d="M820 1200L690 1000 600 1036 472 930V1200Z" fill="${fels2}"/>
 <!-- Turm -->
 <clipPath id="t"><path d="M392 520H552L590 1010C550 1036 394 1036 354 1010Z"/></clipPath><g clip-path="url(#t)"><rect x="340" y="500" width="270" height="560" fill="${weiss}"/>
 <path d="M340 610H610V710H340ZM340 820H610V920H340Z" fill="${rot}"/><rect x="472" y="500" width="150" height="560" fill="${ink}" fill-opacity=".16"/></g>
 <path d="M440 1034v-54a32 32 0 0 1 64 0v54Z" fill="${ink}"/><rect x="454" y="742" width="36" height="52" rx="18" fill="${ink}"/>
 <rect x="356" y="500" width="232" height="34" rx="10" fill="${ink}"/>
 <!-- Lampenhaus mit Auge -->
 <rect x="392" y="356" width="160" height="146" fill="${weiss}"/><rect x="472" y="356" width="80" height="146" fill="${grau}"/>
 <path d="M404 432c34-52 102-52 136 0-34 48-102 48-136 0Z" fill="${ink}"/><circle cx="472" cy="430" r="27" fill="${licht}"/><circle cx="481" cy="421" r="8" fill="#fff"/>
 <path d="M366 360C392 286 436 262 472 254 508 262 552 286 578 360Z" fill="${rot}"/><path d="M472 254C508 262 552 286 578 360H472Z" fill="#C92B22"/><circle cx="472" cy="244" r="17" fill="${licht}"/>`})}
function liga({grund,streif,ziffer,nr,name,jahr,karte,bild,luft=190}){ // luft: Abstand des Namens vom unteren Rand
 const L=170;return `<rect width="${W}" height="${H}" fill="${grund}"/>
 ${[0,1,2].map(i=>`<path d="M${L+i*330} ${H}L${L+430+i*330} 0H${L+595+i*330}L${L+165+i*330} ${H}Z" fill="${streif}"/>`).join('')}
 <text x="${ziffer.x}" y="${ziffer.y}" ${F} font-weight="900" font-size="${ziffer.s}" text-anchor="middle" fill="#fff" fill-opacity=".96" letter-spacing="-30">${nr}</text>
 ${bild}
 <rect width="${L}" height="${H}" fill="#14161B"/>
 <text transform="translate(${L-46} ${H-luft}) rotate(-90)" ${F} font-weight="800" font-size="112" letter-spacing="-3" fill="#fff">${name}</text>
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
const alle={'sample-1':pharos(),'sample-2':lepus(),'sample-7':vulcanus(),'sample-3':liga({grund:'#12B886',streif:'#0FA678',ziffer:{x:570,y:1010,s:1150},nr:9,name:'N° 9 Rookie',jahr:'Liga 96/97',karte:45,bild:neun()}),
 'sample-9':liga({grund:'#FF9F1C',streif:'#F58F0A',ziffer:{x:560,y:1010,s:1150},nr:1,name:'N° 1',jahr:'Liga 98/99',karte:12,luft:306,bild:eins()})};
(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:W,height:H},deviceScaleFactor:K});
for(const [n,s] of Object.entries(alle)){await p.setContent(`<body style="margin:0"><svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" style="display:block">${s}</svg></body>`);await p.waitForTimeout(200);await p.screenshot({path:(K>1?n.replace('sample','hi'):n)+'.png'})}await b.close()})();
