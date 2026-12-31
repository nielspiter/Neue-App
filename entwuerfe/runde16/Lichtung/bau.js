const {chromium}=require('/opt/node22/lib/node_modules/playwright');const fs=require('fs');const D=__dirname;
const css=`@font-face{font-family:L;src:url(a/IBMPlexSans-Light.ttf)}@font-face{font-family:R;src:url(a/IBMPlexSans-Regular.ttf)}@font-face{font-family:S;src:url(a/IBMPlexSans-SemiBold.ttf)}
*{box-sizing:border-box;margin:0}body{background:#fff;color:#12151B;font:17px/23px R;position:relative;overflow:hidden}.st{height:var(--st);display:flex;align-items:center;padding:0 30px;font:15px S}
.p{padding:0 20px}.t{font:30px/37px S;letter-spacing:-.6px}.m{color:#5E6673}.s{font:15px/20px R;color:#5E6673}.sec{font:20px/26px S;letter-spacing:-.2px}
.n{width:28px;height:28px;border-radius:14px;background:#12151B;color:#fff;font:15px/28px S;text-align:center;flex:none}
.stp{display:flex;gap:12px;align-items:flex-start}.set{background:#F4F5F7;border-radius:12px;display:flex;align-items:center;gap:10px;padding:0 14px;height:46px;margin-top:8px;font:15px R}
.b{height:54px;border-radius:27px;background:#1167D6;color:#fff;font:17px/54px S;text-align:center}.b.o{background:#F4F5F7;color:#12151B;margin-top:10px}
.foot{position:absolute;left:0;right:0;bottom:var(--h);padding:12px 20px 8px;background:#fff}
.g{display:grid;grid-template-columns:repeat(4,1fr);gap:4px}.g div{border-radius:9px;background:#F4F5F7;position:relative;display:flex;align-items:center;justify-content:center;overflow:hidden}.g img{width:100%;height:100%;object-fit:cover}
.k{position:absolute;right:4px;top:4px;width:20px;height:20px;border-radius:10px;background:#12151B;border:1.5px solid #fff;display:block}.k svg{display:block}
.menu{position:absolute;left:0;right:0;bottom:var(--h);height:54px;display:flex;border-top:1px solid #E6E8EC;font:15px/53px R;color:#5E6673;text-align:center;background:#fff}.menu div{flex:1}.menu .on{font-family:S;color:#12151B}`;
const ck=(c,w)=>`<svg width="${w}" height="${w}" viewBox="0 0 24 24" fill="none" stroke="${c}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l5 5 9-11"/></svg>`;
const ph=`<svg width="26" height="26" viewBox="0 0 26 26"><rect width="26" height="26" rx="6" fill="#fff" stroke="#E6E8EC"/><g fill="none" stroke="#1167D6" stroke-width="1.6" stroke-linejoin="round"><rect x="6" y="7" width="14" height="12" rx="2"/><path d="M7 17l4-4 3 3 2-2 3 3"/></g></svg>`;
const eye=`<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#8D95A3" stroke-width="1.7" stroke-linecap="round"><path d="M3 12Q12 2 21 12Q12 22 3 12M5 20L19 4"/><circle cx="12" cy="12" r="2.8"/></svg>`;
function z1(w,h,se){return `<div class="st">9:41</div><div class="p" style="padding-top:${se?6:40}px"><div class="t">FotoSaldo kann deine Fotos nicht&nbsp;sehen</div>
<div class="m" style="padding-top:8px">Der Zugriff ist ausgeschaltet. Ohne Fotos kann FotoSaldo nichts vorschlagen.</div>
<div class="stp" style="margin-top:${se?14:28}px"><div class="n">1</div><div style="flex:1;padding-top:2px">In den Einstellungen „Fotos“ antippen${se?"":`<div class="set">${ph}<span style="flex:1">Fotos</span><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#8D95A3" stroke-width="3" stroke-linecap="round"><path d="M9 5l7 7-7 7"/></svg></div>`}</div></div>
<div class="stp" style="margin-top:${se?12:20}px"><div class="n">2</div><div style="flex:1;padding-top:2px">„Voller Zugriff“ wählen${se?"":`<div class="set"><span style="flex:1">Voller Zugriff</span>${ck('#1167D6',20)}</div>`}</div></div>
<div class="stp" style="margin-top:${se?12:20}px"><div class="n">3</div><div style="flex:1;padding-top:2px">Zurück zu FotoSaldo<div class="s" style="padding-top:2px">Dann siehst du, was weg kann und warum.</div></div></div>
<div style="border-top:1px solid #E6E8EC;margin:${se?14:28}px 0 ${se?10:16}px"></div>
<div class="s">„Begrenzter Zugriff“ geht auch: FotoSaldo sieht dann nur die Bilder, die du freigibst.<div style="height:8px"></div>Erkannt wird mit Apples Bilderkennung direkt auf dem iPhone. FotoSaldo lädt deine Fotos nirgendwo hoch und braucht kein Konto. Gelöscht wird erst nach deiner und der iOS-Bestätigung.</div></div>
<div class="foot" ${se?'style="border-top:1px solid #E6E8EC"':''}><div class="b">In den Einstellungen erlauben</div><div class="b o">Weiter</div></div>`}
function z2(w,h,se){const pics=['markt','abendessen','balkon','steg','pusteblume'];const N=se?8:12;let g='';for(let i=0;i<N;i++)g+=i<(se?4:5)?`<div style="height:${se?48:76}px"><img src="a/demo-${pics[i]}.jpg"><span class="k">${ck('#fff',17)}</span></div>`:`<div style="height:${se?48:76}px">${eye}</div>`;
return `<div class="st">9:41</div><div class="p"><div class="t" style="height:52px;line-height:52px">FotoSaldo</div>
<div class="sec" style="font-size:26px;line-height:32px;padding-top:${se?2:14}px">Freigegeben sind nur 14&nbsp;Bilder und Videos</div>
<div class="m" style="padding-top:8px">Darunter ist nichts, das sicher weg kann. Den Rest deiner Mediathek kann FotoSaldo nicht sehen.</div>
<div class="g" style="margin-top:${se?14:24}px">${g}</div>
<div class="s" style="padding-top:8px;display:flex;gap:6px;align-items:center">${eye} Grau: nicht freigegeben</div>
<div style="border-top:1px solid #E6E8EC;margin:${se?12:22}px 0 ${se?10:16}px"></div>
<div>In den Einstellungen „Fotos“ antippen, dann „Voller Zugriff“.</div><div class="s" style="padding-top:4px">Auf dem iPhone, ohne Hochladen.</div></div>
<div class="foot" style="bottom:calc(var(--h) + 54px);${se?'border-top:1px solid #E6E8EC':''}"><div class="b">Mehr Bilder freigeben</div><div class="b o">Durchgang Dezember</div></div>
<div class="menu"><div class="on">FotoSaldo</div><div>Serien</div><div>Durchgang</div><div>Ich</div></div>`}
(async()=>{const b=await chromium.launch();let idx='<meta charset=utf8><body style="background:#ddd">';for(const [n,f] of [['z1',z1],['z2',z2]])for(const [s,w,h] of [['',420,912],['-se',375,667]]){const se=!!s;fs.writeFileSync(`${D}/${n}${s}.html`,`<meta charset=utf8><style>${css}body{width:${w}px;height:${h}px;--st:${se?20:59}px;--h:${se?0:30}px}</style>${f(w,h,se)}`);const p=await b.newPage({viewport:{width:w,height:h},deviceScaleFactor:2});await p.goto(`file://${D}/${n}${s}.html`);await p.evaluate(()=>document.fonts.ready);await p.screenshot({path:`${D}/${n}${s}.png`});idx+=`<iframe src="${n}${s}.html" width="${w}" height="${h}" style="border:0;margin:4px"></iframe>`}
fs.writeFileSync(`${D}/index.html`,idx);const p=await b.newPage({viewport:{width:1720,height:940}});await p.goto(`file://${D}/index.html`);await p.waitForTimeout(500);await p.screenshot({path:`${D}/tafel.png`});await b.close()})()
