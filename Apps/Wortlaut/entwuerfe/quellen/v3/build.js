const fs = require("fs");
const path = require("path");
const OUT = "/home/user/Neue-App/Apps/Wortlaut/entwuerfe";
const T = require("./themes.js");
const S = require("./screens.js");
const B = require("./bewertung.js");
const esc = s => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

const fontHref = "https://fonts.googleapis.com/css2?" + T.map(t => t.fonts.split("|").map(f => "family=" + f).join("&")).join("&") + "&display=swap";
const fontsLink = t => `<link rel="stylesheet" href="https://fonts.googleapis.com/css2?${t.fonts.split("|").map(f => "family=" + f).join("&")}&display=swap">`;
const themeCSS = T.map(t => `.s-${t.id}{${Object.entries(t.vars).map(([k, v]) => `${k}:${v}`).join(";")}}`).join("\n");

const SPRITE = `<svg width="0" height="0" style="position:absolute" aria-hidden="true">
<symbol id="i-pad" viewBox="0 0 24 24"><path d="M5 5h14v16H5z"/><path d="M8 3v4M12 3v4M16 3v4M8 11h8M8 14.5h8M8 18h5"/></symbol>
<symbol id="i-kartei" viewBox="0 0 24 24"><path d="M3 9h18v11H3z"/><path d="M5 9V6h6l1.5 3"/><path d="M7 14h6"/></symbol>
<symbol id="i-lupe" viewBox="0 0 24 24"><path d="M10.5 4a6.5 6.5 0 1 0 0 13a6.5 6.5 0 1 0 0-13z"/><path d="M15.5 15.5 21 21"/></symbol>
<symbol id="i-ich" viewBox="0 0 24 24"><path d="M12 4a4 4 0 1 0 0 8a4 4 0 1 0 0-8z"/><path d="M4 21c.8-4 4-6 8-6s7.2 2 8 6"/></symbol>
<symbol id="i-mic" viewBox="0 0 24 24"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21" style="fill:none;stroke:currentColor;stroke-width:2"/></symbol>
<symbol id="i-heart" viewBox="0 0 24 24"><path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/></symbol>
<symbol id="i-cap" viewBox="0 0 24 24"><path d="M2.5 9.5 12 5l9.5 4.5L12 14z"/><path d="M6.5 11.5V16c3 2.2 8 2.2 11 0v-4.5"/></symbol>
<symbol id="i-pencil" viewBox="0 0 24 24"><path d="M4 20l1-4L16 5l3 3L8 19z"/><path d="M14 7l3 3"/></symbol>
<symbol id="i-case" viewBox="0 0 24 24"><path d="M3.5 8h17v11h-17z"/><path d="M9 8V5.5h6V8"/><path d="M3.5 13h17"/></symbol>
<symbol id="i-home" viewBox="0 0 24 24"><path d="M4 11 12 4l8 7v9h-5v-6H9v6H4z"/></symbol>
<symbol id="i-menu" viewBox="0 0 24 24"><path d="M4 7h16M4 12h16M4 17h16"/></symbol>
<symbol id="i-gift" viewBox="0 0 24 24"><path d="M4 10h16v10H4zM3 7h18v3H3zM12 7v13"/></symbol>
<symbol id="i-play" viewBox="0 0 24 24"><path d="M7 4.5v15l12.5-7.5z"/></symbol>
<symbol id="i-pause" viewBox="0 0 24 24"><path d="M8 5v14M16 5v14"/></symbol>
<symbol id="i-stop" viewBox="0 0 24 24"><path d="M6 6h12v12H6z"/></symbol>
<symbol id="i-flag" viewBox="0 0 24 24"><path d="M6 21V4M6 4h11l-2.5 4L17 12H6"/></symbol>
<symbol id="i-share" viewBox="0 0 24 24"><path d="M12 3v12M7.5 7.5 12 3l4.5 4.5M5 11v10h14V11"/></symbol>
<symbol id="i-back" viewBox="0 0 24 24"><path d="M15 4l-8 8 8 8"/></symbol>
<symbol id="i-down" viewBox="0 0 24 24"><path d="m5 9 7 7 7-7"/></symbol>
<symbol id="i-chev" viewBox="0 0 24 24"><path d="m9 5 7 7-7 7"/></symbol>
<symbol id="i-more" viewBox="0 0 24 24"><path d="M5 11h2v2H5zM11 11h2v2h-2zM17 11h2v2h-2z"/></symbol>
<symbol id="i-plus" viewBox="0 0 24 24"><path d="M12 4v16M4 12h16"/></symbol>
<symbol id="i-x" viewBox="0 0 24 24"><path d="M6 6l12 12M18 6 6 18"/></symbol>
<symbol id="i-check" viewBox="0 0 24 24"><path d="m5 12.5 4.5 4.5L19 7.5"/></symbol>
<symbol id="i-lock" viewBox="0 0 24 24"><path d="M5 11h14v10H5zM8 11V7.5a4 4 0 0 1 8 0V11"/></symbol>
<symbol id="i-cam" viewBox="0 0 24 24"><path d="M3 7h13v10H3zM16 10.5l5-3v9l-5-3"/></symbol>
<symbol id="i-b15" viewBox="0 0 24 24"><path d="M5 12a7 7 0 1 0 2.1-5"/><path d="M5 3.5V8h4.5"/></symbol>
<symbol id="i-f15" viewBox="0 0 24 24"><path d="M19 12a7 7 0 1 1-2.1-5"/><path d="M19 3.5V8h-4.5"/></symbol>
<symbol id="i-cal" viewBox="0 0 24 24"><path d="M4 6h16v14H4zM4 10h16M9 3v5M15 3v5"/></symbol>
<symbol id="i-help" viewBox="0 0 24 24"><path d="M12 3.5a8.5 8.5 0 1 0 0 17a8.5 8.5 0 1 0 0-17z"/><path d="M9.6 9.5a2.5 2.5 0 1 1 3.4 2.3c-.7.3-1 .9-1 1.7M12 16.5v.5"/></symbol>
</svg>`;

const PHONE_CSS = `
.ph{width:360px;height:760px;padding:7px;border-radius:46px;background:#0c0c0c;flex:none;box-shadow:0 0 0 1px #333}
.scr{position:relative;height:100%;border-radius:39px;overflow:hidden;background:var(--bg);color:var(--fg);font:400 14.5px/1.42 var(--font);display:flex;flex-direction:column;text-align:left}
.scr *{box-sizing:border-box}
.scr p{margin:0}
.sb{height:46px;flex:none;display:flex;align-items:center;justify-content:space-between;padding:0 28px 0 34px;font:600 14.5px/1 system-ui,-apple-system,sans-serif;color:var(--sb)}
.sb .isl{width:96px;height:28px;border-radius:20px;background:#000}
.sbr{display:flex;gap:5px;align-items:center}.sbr i{width:17px;height:10px;background:linear-gradient(90deg,currentColor 0 3px,transparent 3px 4.5px,currentColor 4.5px 7.5px,transparent 7.5px 9px,currentColor 9px 12px,transparent 12px 13.5px,currentColor 13.5px)}.sbr b{width:24px;height:11px;border:1.5px solid currentColor;border-radius:3px;box-shadow:inset 0 0 0 1.5px var(--bg);background:currentColor}
.bd{flex:1;min-height:0;overflow:hidden;padding:4px 18px 0;display:flex;flex-direction:column;gap:12px;position:relative}
.ic{width:20px;height:20px;fill:none;stroke:currentColor;stroke-width:var(--sw);stroke-linecap:var(--cap);stroke-linejoin:var(--join);flex:none;vertical-align:-4px}
.ic.f{fill:currentColor;stroke:none}
.h1{font-family:var(--font-head);font-weight:var(--hw);font-stretch:var(--hs);font-size:31px;line-height:1.05;letter-spacing:var(--hls);margin:0}
.h2{font-family:var(--font-head);font-weight:var(--hw);font-stretch:var(--hs);font-size:18px;line-height:1.15;letter-spacing:var(--hls);margin:0}
.h3{font-weight:650;font-size:15.5px;line-height:1.25}
.s-plenar .h3,.s-plenar .h3 b{font-weight:700}
.lab{font-family:var(--font-lab);font-weight:var(--lw);font-size:10.5px;line-height:1.25;letter-spacing:var(--lls);text-transform:uppercase;color:var(--mute)}
.s-band .lab{font-size:9px}
.mu{color:var(--mute)}.sm{font-size:13px;line-height:1.4}.xs{font-size:11.5px;line-height:1.35}
.num{font-family:var(--font-mono);font-variant-numeric:tabular-nums}
.row{display:flex;align-items:center;gap:10px}
.sp{flex:1;min-width:0}
.btn.sp{flex:1}
.num{white-space:nowrap}
.bd>.consent:last-child{margin-bottom:26px}
.s-band .h1{font-size:22px;line-height:1.25}.s-band .h2{font-size:15px;line-height:1.3}.s-band .bigtime{font-size:50px}
.set .mg{grid-template-columns:78px 1fr}
.q{font-style:var(--q)}
.clip1{display:-webkit-box;-webkit-line-clamp:1;-webkit-box-orient:vertical;overflow:hidden}
.clip2{display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.ib{display:inline-grid;place-items:center;width:30px;height:30px}
.stamp{display:inline-block;border:var(--bw) solid var(--ac);color:var(--ac);padding:4px 7px 3px;border-radius:var(--radius-s);transform:rotate(var(--rot));font-family:var(--font-lab);font-weight:var(--lw);font-size:9.5px;line-height:1.2;letter-spacing:var(--lls);text-transform:uppercase;text-align:center;flex:none}
.s-band .stamp{background:var(--ac);color:var(--ac-ink);font-size:8px}
.btn{display:flex;align-items:center;justify-content:center;gap:8px;height:50px;border-radius:var(--btn-r);background:var(--ac);color:var(--ac-ink);font-weight:700;font-size:16px;border:var(--bw) solid var(--ac);box-shadow:var(--shadow);flex:none;text-align:center;line-height:1.2;padding:0 10px}
.btn.o{background:transparent;color:var(--fg);border-color:var(--fg);box-shadow:none}
.s-band .btn:not(.o){background:var(--fg);border-color:var(--fg)}
.tbtn{display:inline-flex;align-items:center;gap:5px;font-size:13px;font-weight:600;border:var(--bw) solid var(--fg);padding:5px 9px;border-radius:var(--btn-r)}
.tbtn .ic{width:16px;height:16px}
/* Randspalte (Markenzeichen 1) */
.mgl{display:flex;flex-direction:column}
.mg{display:grid;grid-template-columns:56px 1fr}
.mg>.l{padding:10px 9px 0 0;text-align:right;display:flex;flex-direction:column;align-items:flex-end;gap:2px;font-size:11.5px;color:var(--mute)}
.mg>.l b{font-size:12.5px;color:var(--fg);font-weight:700}
.mg>.c{border-left:var(--rw) solid var(--rule);padding:9px 0 11px 12px;min-width:0}
.mg.day>.c{display:flex;justify-content:space-between;align-items:baseline;padding-top:12px;padding-bottom:2px;gap:8px}
.mg .meta{margin-top:6px;gap:8px;flex-wrap:wrap}
.mg .q{font-size:13px;line-height:1.38;color:var(--mute);margin-top:2px}
.ruled .mg>.c{background:var(--ruled);line-height:26px;padding-top:3px;padding-bottom:3px;font-size:14px}
.ruled .mg>.l{padding-top:6px}
.set .mg>.l{padding-top:13px;font-size:9.5px}
.set .mg>.c{padding:10px 0 10px 12px;border-bottom:var(--bw) solid var(--line);font-size:14px}
/* Sprecher-Streifen (Markenzeichen 2) */
.spk{display:inline-flex;gap:2px;height:6px;flex:none}
.spk i{display:block;height:100%}
.who{display:inline-block;font-size:10.5px;font-weight:700;line-height:1.2;padding:1px 5px 1px 4px;border-left:3px solid var(--c);color:var(--fg);background:var(--card2);border-radius:0 var(--radius-s) var(--radius-s) 0;white-space:nowrap}
.fl{display:inline-flex;align-items:center;gap:5px;font-size:11px;font-weight:600;color:var(--fg)}
.fl::before{content:"";width:8px;height:8px;background:var(--c);border-radius:var(--dot-r)}
.hl{background:var(--hl);color:var(--fg);padding:0 2px;box-shadow:inset 0 -2px 0 var(--ac)}
.cont{border:var(--bw) solid var(--fg);border-radius:var(--radius);padding:9px 10px 9px 12px;background:var(--card);box-shadow:var(--shadow)}
.mini{display:inline-flex;align-items:center;gap:5px;font-size:13px;font-weight:700;padding:8px 10px;border-radius:var(--btn-r);background:var(--fg);color:var(--bg)}
.mini .ic{width:14px;height:14px}
/* Leiste */
.tb{flex:none;height:88px;padding:9px 4px 26px;display:grid;grid-template-columns:repeat(5,1fr);background:var(--tab-bg);border-top:var(--bw) solid var(--line);position:relative}
.tb a{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10.5px;font-weight:600;color:var(--tab-fg)}
.tb a.on{color:var(--tab-on)}
.tb a.mid{color:var(--tab-on)}
.tb .key{width:56px;height:34px;border-radius:var(--rec-r);background:var(--rec);display:grid;place-items:center;margin-bottom:2px;box-shadow:var(--shadow)}
.tb .key i{width:13px;height:13px;border-radius:50%;background:var(--rec-ink)}
.s-kass .tb .key{border:2px solid var(--fg)}
.home{position:absolute;bottom:8px;left:50%;width:124px;height:5px;margin-left:-62px;border-radius:3px;background:var(--fg);opacity:.8;z-index:9}
.s-band .tb~.home{background:#F2F2EC}
.s-band .tb{border-top:0}
/* Aufnahme */
.recl{display:inline-flex;align-items:center;gap:7px;font-family:var(--font-lab);font-weight:var(--lw);font-size:11px;letter-spacing:var(--lls);text-transform:uppercase;color:var(--rec)}
.recl i{width:10px;height:10px;background:var(--rec);border-radius:var(--dot-r)}
.bigtime{font-size:58px;line-height:1;font-weight:600;letter-spacing:-.03em}
.s-steno .bigtime{font-family:"Commissioner",sans-serif;font-weight:800}
.vu{flex:none;display:block}
.caret{display:inline-block;width:2px;height:1.05em;background:var(--rec);vertical-align:-2px;margin-left:2px}
.consent{display:flex;align-items:center;gap:7px;font-size:12px;line-height:1.3;color:var(--mute);border-top:var(--bw) solid var(--line);padding-top:8px}
.consent .ic{width:15px;height:15px}
.ctl{gap:8px;margin-bottom:22px;align-items:stretch}
.sq{display:inline-flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;width:68px;height:60px;border:var(--bw) solid var(--fg);border-radius:var(--btn-r);background:var(--card);flex:none}
.sq small{font-size:10.5px;font-weight:600}
.sq.s{width:38px;height:38px}
.sq.s .ic{width:16px;height:16px}
.stopbar{flex:1;display:flex;align-items:center;justify-content:center;gap:8px;border-radius:var(--btn-r);background:var(--rec);color:var(--rec-ink);font-weight:700;font-size:16px;box-shadow:var(--shadow)}
.s-kass .stopbar,.s-kass .sq{border:2px solid var(--fg)}
.lvl{display:flex;gap:2px;align-items:center;height:40px;flex:none}
.lvl i{flex:1;background:var(--fg);min-height:3px}
.lvl.ac i{background:var(--ac);border-radius:2px}
.subs{display:flex;flex-direction:column;gap:12px;margin-top:10px}
.subs .cur{font-family:var(--font-head);font-stretch:var(--hs);font-weight:var(--hw);font-size:27px;line-height:1.18;letter-spacing:var(--hls)}
.subs .cur .who{font-family:var(--font);font-size:11px;font-stretch:100%;letter-spacing:0}
.keys3{display:grid;grid-template-columns:1fr 1fr 1.3fr;gap:6px;margin-bottom:22px}
.keys3 span{height:56px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;font-size:11.5px;font-weight:700;border:var(--bw) solid var(--fg);border-radius:var(--btn-r)}
.keys3 .stop{background:var(--rec);color:var(--rec-ink);border-color:var(--rec)}
.stopfield{height:110px;display:flex;align-items:center;justify-content:center;gap:10px;border-radius:var(--btn-r);background:var(--rec);color:var(--rec-ink);font-size:24px;font-weight:800;box-shadow:var(--shadow)}
.stopfield .ic{width:30px;height:30px}
.cols{display:flex;flex-direction:column;gap:10px}
.cols p{max-width:78%;font-size:15px;padding:6px 0;border-top:var(--bw) solid var(--line)}
.cols p.r{align-self:flex-end;text-align:right;border-top-color:var(--sp1)}
.cols p.l{border-top-color:var(--sp2)}
.vkeys{position:absolute;right:10px;bottom:120px;display:flex;flex-direction:column;gap:8px}
.vkeys span{width:52px;height:52px;display:grid;place-items:center;background:var(--card);border:var(--bw) solid var(--fg);border-radius:var(--btn-r)}
.vkeys .stop{height:80px;background:var(--rec);color:var(--rec-ink);border-color:var(--rec)}
/* Start-Varianten */
.bigrec{background:var(--fg);color:var(--bg);border-radius:var(--radius);padding:18px 16px;display:flex;flex-direction:column;gap:12px;position:relative;box-shadow:var(--shadow)}
.bigkey{position:absolute;right:16px;top:44px;width:76px;height:76px;border-radius:var(--rec-r);background:var(--rec);display:grid;place-items:center}
.bigkey i{width:24px;height:24px;border-radius:50%;background:var(--rec-ink)}
.lines{display:flex;flex-direction:column}
.lines>*{padding:9px 0;border-bottom:var(--bw) solid var(--line)}
.lines.tall>*{padding:11px 0}
.week{display:grid;grid-template-columns:repeat(7,1fr);gap:4px;border-bottom:var(--bw) solid var(--fg);padding-bottom:6px}
.week>div{display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:4px}
.week .stk{height:104px;display:flex;flex-direction:column-reverse;gap:2px;width:22px}
.week .stk i{display:block;background:var(--fg);border-radius:var(--radius-s)}
.week .on .stk i{background:var(--ac)}
.week .on .xs{font-weight:800;color:var(--ac)}
.reiter{display:flex;gap:4px;border-bottom:var(--bw) solid var(--fg);margin:0 -18px;padding:0 18px;overflow:hidden}
.reiter span{flex:none;font-size:12.5px;font-weight:600;padding:7px 10px 6px;border:var(--bw) solid var(--line);border-bottom:0;border-radius:var(--radius-s) var(--radius-s) 0 0;color:var(--mute);white-space:nowrap}
.reiter .on{background:var(--fg);color:var(--bg);border-color:var(--fg)}
.sline{display:flex;gap:8px;align-items:center;padding:4px 0}
.sline .ic{width:17px;height:17px;color:var(--mute)}
/* Abschrift */
.wtabs{display:flex;gap:18px;border-bottom:var(--bw) solid var(--line);font-size:13.5px;font-weight:600;color:var(--mute)}
.wtabs span{padding:5px 0;white-space:nowrap}
.wtabs .on{color:var(--fg);box-shadow:inset 0 -3px 0 var(--ac)}
.tape{position:relative;height:14px;background:var(--card2);border:var(--bw) solid var(--fg);border-radius:var(--radius-s)}
.tape b{position:absolute;left:0;top:0;bottom:0;background:var(--fg);opacity:.75}
.tape i{position:absolute;top:-6px;bottom:-6px;width:3px;margin-left:-1px;background:var(--ac)}
.tape u{position:absolute;top:-7px;bottom:-7px;width:3px;margin-left:-1px;background:var(--rec)}
.tape.inv{border-color:currentColor;background:transparent}.tape.inv b{background:currentColor}
.tagb{border:var(--bw) solid var(--fg);padding:1px 5px;border-radius:var(--radius-s);font-weight:700}
.flagm{color:var(--ac)}.flagm .ic{width:15px;height:15px}
.box{border:var(--bw) solid var(--fg);padding:10px 12px;border-radius:var(--radius);background:var(--card);box-shadow:var(--shadow)}
.pts{margin:6px 0 0;padding-left:18px;font-size:13.5px;line-height:1.4}
.chk{display:flex;gap:8px;align-items:center;font-size:13.5px;margin-top:5px}
.chk i{width:15px;height:15px;border:var(--bw) solid var(--fg);border-radius:var(--radius-s)}
.proto p{font-size:14px;line-height:1.45;margin:0 0 8px;position:relative;padding-right:40px}
.proto .tm{position:absolute;right:0;top:1px;font-size:11px;color:var(--mute)}
.proto b{font-variant:small-caps;letter-spacing:.02em}
.proto .pz{font-style:italic;color:var(--mute);font-size:13px}
.bar{border-left:4px solid var(--c);padding:2px 0 2px 10px;font-size:14px}
.deck{background:var(--ac);color:var(--ac-ink);border-radius:var(--radius);padding:12px;margin:0 -8px 12px;display:flex;flex-direction:column;gap:10px}
.s-steno .deck,.s-plenar .deck,.s-kass .deck,.s-film .deck{background:var(--fg);color:var(--bg)}
.deck .counter{font-size:28px;letter-spacing:.12em;padding:2px 8px;background:var(--bg);color:var(--fg);border-radius:var(--radius-s)}
.deck .keys>span{display:grid;place-items:center;height:40px;flex:1;border:1px solid currentColor;border-radius:var(--btn-r)}
.deck .keys>span.on{background:var(--rec);color:var(--rec-ink);border-color:var(--rec)}
/* Ordner */
.newf{display:flex;align-items:center;justify-content:center;gap:8px;height:46px;border:var(--bw) dashed var(--fg);border-radius:var(--btn-r);font-weight:700;font-size:15px}
.kartei{display:flex;flex-direction:column}
.kc{margin-top:-4px}
.kc .kt{display:inline-block;font-family:var(--font-lab);font-weight:var(--lw);font-size:9.5px;letter-spacing:var(--lls);text-transform:uppercase;padding:3px 9px 2px;background:var(--c);color:var(--bg);border-radius:var(--radius-s) var(--radius-s) 0 0;position:relative;top:1px}
.s-film .kc .kt,.s-kass .kc .kt{color:var(--ac-ink)}
.kc .kb{background:var(--card);border:var(--bw) solid var(--line);border-top:3px solid var(--c);padding:8px 12px 9px;border-radius:0 var(--radius) var(--radius) var(--radius);box-shadow:var(--shadow)}
.kc .kb .h2{font-size:19px}
.kc .q{color:var(--mute);margin-top:1px}
.blen{display:flex;flex-direction:column;gap:5px;padding:4px 0 8px;border-bottom:var(--bw) solid var(--line)}
.bl{display:block;height:14px;border-radius:var(--radius-s)}
.etk{width:36px;height:36px;display:grid;place-items:center;font-size:12px;font-weight:800;border:var(--bw) solid var(--fg);border-left:6px solid var(--c);border-radius:var(--radius-s);flex:none}
.pv{border-top:var(--bw) solid var(--fg);padding-top:8px;display:flex;flex-direction:column;gap:5px}
.dot{width:10px;height:10px;border-radius:var(--dot-r);display:inline-block}
/* Suche */
.sfield{display:flex;align-items:center;gap:8px;height:46px;padding:0 12px;border:var(--bw) solid var(--fg);border-radius:var(--btn-r);background:var(--card);font-size:16px;flex:none}
.go{font-weight:700;font-size:12px;white-space:nowrap;color:var(--fg);text-decoration:underline;text-underline-offset:2px}
.hitb{display:flex;flex-direction:column;gap:8px;padding-bottom:12px;border-bottom:var(--bw) solid var(--line)}
/* Bezahlseite */
.cmp{width:100%;border-collapse:collapse;font-size:12.5px;line-height:1.25}
.cmp th{font-family:var(--font-lab);font-weight:var(--lw);text-transform:uppercase;letter-spacing:var(--lls);font-size:9.5px;text-align:left;padding:0 4px 4px;color:var(--mute);border-bottom:var(--bw) solid var(--fg)}
.cmp td{padding:4.5px 4px;border-bottom:1px solid var(--line);vertical-align:top}
.cmp td:nth-child(2){color:var(--mute);width:62px}.cmp td:nth-child(3){width:84px}
.cmp th:nth-child(3),.cmp td:nth-child(3){background:var(--card2)}
.tl{padding-top:6px}
.tln{position:relative;height:2px;background:var(--fg);margin:0 5px 8px}
.tln i{position:absolute;top:-5px;width:12px;height:12px;margin-left:-6px;background:var(--bg);border:2px solid var(--fg);border-radius:var(--dot-r)}
.tln i:nth-child(2){border-color:var(--ac);background:var(--ac)}
.plan{display:flex;align-items:center;gap:10px;padding:9px 12px;border:var(--bw) solid var(--line);border-radius:var(--btn-r);font-size:14px;line-height:1.3}
.plan.on{border-color:var(--fg);border-width:2px;background:var(--card)}
.plan .rd{width:16px;height:16px;border:2px solid var(--fg);border-radius:var(--dot-r);flex:none}
.plan.on .rd{background:var(--fg);box-shadow:inset 0 0 0 3px var(--card)}
.ptag{flex:1;display:flex;flex-direction:column;gap:2px;padding:12px;border:var(--bw) solid var(--line);border-radius:var(--radius)}
.ptag.on{border:2px solid var(--fg);background:var(--card);box-shadow:var(--shadow)}
.ptag .big{font-size:34px;font-weight:700;line-height:1}
/* Ich */
.sheet{position:relative;border:var(--bw) solid var(--fg);border-radius:var(--radius);padding:12px 14px;background:var(--card);display:flex;flex-direction:column;gap:5px;box-shadow:var(--shadow)}
.sr{display:flex;justify-content:space-between;font-size:13.5px;border-top:1px solid var(--line);padding-top:5px}
.sr span{color:var(--mute)}
.stamp.corner{position:absolute;right:12px;top:12px}
.stor{display:flex;height:16px;gap:2px;margin-top:5px;border:var(--bw) solid var(--fg);padding:2px;border-radius:var(--radius-s)}
.stor i{display:block}
.tg{width:40px;height:22px;border:var(--bw) solid var(--fg);border-radius:var(--btn-r);position:relative;flex:none;background:var(--card2)}
.tg::after{content:"";position:absolute;top:2px;left:2px;width:16px;height:16px;background:var(--fg);border-radius:var(--radius-s)}
.tg.on{background:var(--ac)}.tg.on::after{left:19px;background:var(--ac-ink)}
.grp{border:var(--bw) solid var(--line);border-radius:var(--radius);background:var(--card);padding:0 12px}
.grp>.row{padding:10px 0;border-bottom:1px solid var(--line);font-size:14.5px}
.grp>.row:last-child{border-bottom:0}
.qbtn{display:flex;align-items:center;padding:14px 14px;border:var(--bw) solid var(--fg);border-radius:var(--btn-r);font-size:16px;font-weight:600;background:var(--card);box-shadow:var(--shadow)}
.qbtn.warn{color:var(--rec);border-color:var(--rec)}
/* ======== Nachzeichnung Otter: runde Karten, weiche Schatten, runder Knopf (Formen bewusst fest) ======== */
.ot .card{background:var(--card);border-radius:16px;border:0;box-shadow:0 1px 4px rgba(0,0,0,.10)}
.opad{padding:12px 14px}
.ofield{display:flex;gap:8px;align-items:center;height:40px;padding:0 14px;border-radius:20px;background:var(--card2);color:var(--mute);font-size:14px;flex:none}
.ofield .ic{width:17px;height:17px}
.av{width:34px;height:34px;border-radius:50%;display:inline-grid;place-items:center;font-size:12px;font-weight:700;background:var(--c);color:var(--bg);flex:none;font-family:var(--font)}
.av.s{width:28px;height:28px;font-size:10.5px;box-shadow:0 0 0 2px var(--card)}
.av.xl{width:76px;height:76px;font-size:26px}
.ocirc{width:38px;height:38px;border-radius:50%;background:var(--bg);display:grid;place-items:center;color:var(--ac);flex:none}
.ochip{display:inline-block;padding:5px 12px;border-radius:999px;background:var(--card2);font-size:12.5px;font-weight:600}
.ochip.on,.card .ochip{background:var(--ac);color:var(--ac-ink)}
.oround{width:48px;height:48px;border-radius:50%;display:grid;place-items:center;background:var(--card2)}
.oround.big{width:64px;height:64px;background:var(--ac);color:var(--ac-ink)}
.oseg{display:flex;background:var(--card2);border-radius:999px;padding:3px;font-size:13px;font-weight:600}
.oseg span{flex:1;text-align:center;padding:6px;border-radius:999px;color:var(--mute)}
.oseg .on{background:var(--card);color:var(--fg);box-shadow:0 1px 3px rgba(0,0,0,.12)}
.otrk{height:5px;border-radius:3px;background:var(--card2);position:relative}.otrk b{position:absolute;left:0;top:0;bottom:0;border-radius:3px;background:var(--ac)}
.omark{background:var(--ac);color:var(--ac-ink);border-radius:4px;padding:0 3px}
.ochk{width:24px;height:24px;border-radius:50%;background:var(--ac);color:var(--ac-ink);display:grid;place-items:center;flex:none}.ochk .ic{width:14px;height:14px}
.olist{display:flex;flex-direction:column;gap:12px;font-size:15px;padding:6px 8px}
.obtn{height:54px;border-radius:27px;background:var(--ac);color:var(--ac-ink);display:grid;place-items:center;font-weight:700;font-size:17px}
.orow{display:flex;gap:12px;align-items:center;padding:13px 0;border-bottom:1px solid var(--card2);font-size:15px}.orow:last-child{border-bottom:0}
.ldot{display:inline-block;width:8px;height:8px;border-radius:50%;background:var(--rec)}
.otb{flex:none;height:88px;display:grid;grid-template-columns:repeat(5,1fr);padding:10px 4px 26px;background:var(--card);border-top:1px solid var(--card2);position:relative;font-family:var(--font)}
.otb a{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10.5px;font-weight:600;color:var(--mute)}.otb a.on{color:var(--ac)}
.otb .fab{position:absolute;left:50%;top:-30px;margin-left:-33px;width:66px;height:66px;border-radius:50%;background:var(--ac);color:var(--ac-ink);display:grid;place-items:center;box-shadow:0 6px 16px rgba(0,0,0,.25)}
.otb .fab .ic{width:28px;height:28px}
.drawer{position:absolute;left:0;top:0;bottom:0;width:276px;background:var(--card);padding:56px 16px 30px;display:flex;flex-direction:column;gap:6px;box-shadow:4px 0 20px rgba(0,0,0,.25);z-index:3}
.dl{display:flex;gap:12px;align-items:center;padding:9px 10px;border-radius:12px;font-size:14.5px}
.dl.on{background:var(--card2);font-weight:700}
.dl .ic{width:19px;height:19px;color:var(--mute)}
/* ======== Hellzeile (v7): Projektstandard Design 14.12. 23:25 ======== */
.s-hell .scr{font-size:16.5px;line-height:1.45}
.s-hell .bd:not(.ot) .sm{font-size:14.5px}.s-hell .bd:not(.ot) .xs{font-size:13px}
.s-hell .bd:not(.ot) .q,.s-hell .bd:not(.ot) .mg .q{font-size:15.5px;line-height:1.4;color:var(--mute)}
.s-hell .bd:not(.ot) .mg>.l{font-size:13px}.s-hell .bd:not(.ot) .mg>.l b{font-size:14.5px;font-weight:600}
.s-hell .bd:not(.ot) .proto p{font-size:16.5px}
.s-hell .bd:not(.ot) .lab,.s-hell .bd:not(.ot) .recl,.s-hell .bd:not(.ot) .cmp th,.s-hell .bd:not(.ot) .kc .kt{text-transform:none;letter-spacing:0;font-size:13.5px;font-weight:500}
.s-hell .bd:not(.ot) .stamp{border:0;transform:none;text-transform:none;letter-spacing:0;font-family:var(--font);font-weight:500;font-size:12.5px!important;color:var(--mute);background:var(--card2);border-radius:999px;padding:5px 10px}
.s-hell .bd:not(.ot) .stamp br{display:none}.s-hell .bd:not(.ot) .stamp.corner{display:none}
.s-hell .bd:not(.ot) :is(.cont,.box,.sheet,.grp,.plan,.ptag,.qbtn,.sfield,.sq,.vkeys span,.keys3 span){border:0!important;background:var(--card);box-shadow:var(--shadow)}
.s-hell .bd:not(.ot) .bigrec{background:var(--card);color:var(--fg);box-shadow:var(--shadow)}
.s-hell .bd:not(.ot) .bigrec .lab{color:var(--mute)!important;opacity:1!important}
.s-hell .bd:not(.ot) .plan.on,.s-hell .bd:not(.ot) .ptag.on{box-shadow:0 0 0 2px var(--fg),var(--shadow)}
.s-hell .bd:not(.ot) .btn.o{border:1px solid var(--line);background:var(--card)}
.s-hell .bd:not(.ot) .tbtn{border:1px solid var(--line);border-radius:999px}
.s-hell .bd:not(.ot) .tape{border:0;background:var(--card2);border-radius:999px;height:8px}.s-hell .bd:not(.ot) .tape b{border-radius:999px;background:var(--fg);opacity:.85}
.s-hell .bd:not(.ot) .bigtime,.s-hell .bd:not(.ot) .num[style*="88px"]{font-weight:300!important;letter-spacing:-.03em}
.s-hell .bd:not(.ot) .ptag .big{font-weight:300}
.s-hell .bd:not(.ot) .deck{background:var(--card);color:var(--fg);box-shadow:var(--shadow)}
.s-hell .bd:not(.ot) .who{font-size:12.5px;background:transparent;border-left-width:2px}
.s-hell .bd:not(.ot) .hl{box-shadow:none;border-radius:4px}
.s-hell .bd:not(.ot) .wtabs .on{box-shadow:inset 0 -2px 0 var(--fg)}
.s-hell .bd:not(.ot) .reiter .on{border-radius:999px}
.s-hell .bd:not(.ot) .h1,.s-hell .bd:not(.ot) .h2{text-wrap:balance}
.s-hell .bd:not(.ot) .mg .q{display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.s-hell .tb{border-top:1px solid var(--line)}.s-hell .tb a{font-size:11.5px}
/* ======== Hellzeile v8: Blindtest 15.12. – Zeitspalte überall, Mindestschrift 15, Symbole statt Kürzel ======== */
.s-hell{--tab-fg:#6B7280}
.s-hell .tb a{font-size:12px}
.s-hell .bd:not(.ot) .mg>.l{font-size:15px}.s-hell .bd:not(.ot) .mg>.l b{font-size:15px;font-weight:600;font-variant-numeric:tabular-nums}
.s-hell .bd:not(.ot) .mg{grid-template-columns:62px 1fr}
.s-hell .bd:not(.ot) .who{font-size:15px;font-weight:500;color:var(--mute);border-left:0;padding:0;background:none}
.s-hell .bd:not(.ot) .who.me{color:var(--fg)}
.s-hell .bd:not(.ot) .xs{font-size:14px}
.s-hell .bd:not(.ot) .ficon{width:40px;height:40px;border-radius:12px;background:var(--card2);display:grid;place-items:center;flex:none;color:var(--fg)}
.s-hell .bd:not(.ot) .ficon .ic{width:21px;height:21px}
.s-hell .bd:not(.ot) .live .mg>.c{font-size:21px;line-height:1.35;font-weight:400;letter-spacing:-.01em;padding-top:6px;padding-bottom:14px}
.s-hell .bd:not(.ot) .live .mg.prev>.c{color:var(--mute);font-size:19px}
.s-hell .bd:not(.ot) .live .mg>.l{padding-top:9px}
.s-hell .bd:not(.ot) .rmg .mg>.c{padding-top:10px;padding-bottom:10px}
.s-hell .bd:not(.ot) .rmg .mg>.l{padding-top:12px}
.s-hell .bd:not(.ot) .danger{color:#D92D20}
.s-hell .bd:not(.ot) .ptag .big small{font-size:20px;font-weight:400;margin-left:3px}
.s-hell .bd:not(.ot) .set .mg{grid-template-columns:84px 1fr}.s-hell .bd:not(.ot) .set .mg>.l{font-size:14px;padding-top:12px}
.s-hell .bd:not(.ot) .trust{display:flex;gap:8px;align-items:center;font-size:14px;color:var(--mute)}
.s-hell .bd:not(.ot) .trust .ic{width:16px;height:16px;color:var(--ac2)}
/* ======== Hellzeile v9: Tintenlila, Gantari, Haarlinien, Zeilen-Zeichen (Blindtest v8) ======== */
.s-hell .bd:not(.ot) :is(.cont,.box,.sheet,.grp,.plan,.ptag,.qbtn,.sfield,.sq,.bigrec,.deck){box-shadow:none!important;border:1px solid var(--line)!important}
.s-hell .bd:not(.ot) .ptag.on,.s-hell .bd:not(.ot) .plan.on{border:2px solid var(--fg)!important}
.s-hell .bd:not(.ot) .lab{font-size:15px;font-weight:600;color:var(--fg)}
.s-hell .bd:not(.ot) .bigrec .lab{font-size:14px;font-weight:500;color:var(--mute)!important}
.s-hell .bd:not(.ot) [style*="underline"]{text-decoration:none!important;color:var(--ac2);font-weight:600}
.s-hell .bd:not(.ot) .bigkey,.s-hell .tb .key{border-radius:var(--rec-r)}
.s-hell .bd:not(.ot) .bigkey i,.s-hell .tb .key i,.s-hell .bd:not(.ot) .recl i{border-radius:2px;width:4px;height:22px;background:var(--rec-ink);position:relative;margin-right:10px}
.s-hell .bd:not(.ot) .bigkey i::after,.s-hell .tb .key i::after{content:"";position:absolute;left:9px;bottom:0;width:7px;height:7px;border-radius:50%;background:var(--rec-ink)}
.s-hell .tb .key i{height:16px;width:3px;margin-right:7px}.s-hell .tb .key i::after{width:5px;height:5px;left:6px}
.s-hell .bd:not(.ot) .recl{font-size:15px;text-transform:none;letter-spacing:0;font-weight:600}
.s-hell .bd:not(.ot) .recl i{background:var(--rec);height:14px;width:3px;margin-right:2px}
.s-hell .bd:not(.ot) .consent{font-size:14px;color:var(--mute);border-top:0}
.s-hell .bd:not(.ot) .stopfield{height:76px;font-size:21px;font-weight:600;background:var(--fg)}
.s-hell .bd:not(.ot) .lvl.ac i{background:var(--ac2);opacity:.85}
.s-hell .bd:not(.ot) .h1,.s-hell .bd:not(.ot) .h2,.s-hell .bd:not(.ot) .h3{font-family:var(--font-head)}
.s-hell .bd:not(.ot) .num,.s-hell .bd:not(.ot) .mg>.l b{font-variant-numeric:tabular-nums}
.s-hell .bd:not(.ot) .ben{display:flex;gap:12px;align-items:flex-start;padding:10px 0;border-bottom:1px solid var(--line)}
.s-hell .bd:not(.ot) .ben .ic{width:22px;height:22px;color:var(--ac2);flex:none;margin-top:1px}
.s-hell .bd:not(.ot) .ben small{display:block;font-size:14px;color:var(--mute)}
.s-hell .bd:not(.ot) .ficon{background:var(--card);border:1px solid var(--line)}
.s-hell .bd:not(.ot) .hl{background:var(--hl);color:var(--fg)}
/* ======== Hellzeile v10: Sprecherspur als Bildsprache, Akzent-Knöpfe ======== */
.s-hell .bd:not(.ot) .spk{height:6px;gap:3px;margin-top:7px;display:flex}.s-hell .bd:not(.ot) .spk i{border-radius:3px}
.s-hell .bd:not(.ot) .spkl .spk{height:14px;margin:0}
.s-hell .bd:not(.ot) .stopfield,.s-hell .bd:not(.ot) .btn:not(.o){background:var(--ac2)!important;color:#fff}
.s-hell .bd:not(.ot) .noline .mg>.c{border-left:0;padding-left:0}
.s-hell .bd:not(.ot) .ptag:not(.on){border-color:#D5D7DC!important}
.s-hell .bd:not(.ot) .mg>.l{color:var(--mute)}
.s-hell .bd:not(.ot) .c.mu,.s-hell .bd:not(.ot) .ben small{color:var(--mute)}

.s-hell{--sp3:#C3C7CF}
/* ======== Stenoblock beruhigt (v6): Astra Runde 1 + Claude-Blindprüfungen ======== */
.s-steno{--ruled:none;--line:#D3DDD8;--rule:#2D4E86;--rw:2px}
.s-steno .scr{font-size:16.5px;line-height:1.45}
.s-steno .bd:not(.ot) .sm{font-size:14.5px}.s-steno .bd:not(.ot) .xs{font-size:13px}
.s-steno .bd:not(.ot) .q,.s-steno .bd:not(.ot) .mg .q{font-size:15.5px;line-height:1.4}
.s-steno .bd:not(.ot) .mg>.l{font-size:13px}.s-steno .bd:not(.ot) .mg>.l b{font-size:14.5px}
.s-steno .bd:not(.ot) .proto p{font-size:16.5px}
.s-steno .bd:not(.ot) .lab,.s-steno .bd:not(.ot) .recl,.s-steno .bd:not(.ot) .cmp th,.s-steno .bd:not(.ot) .kc .kt{text-transform:none;letter-spacing:0;font-size:13.5px;font-weight:600}
.s-steno .bd:not(.ot) .recl{color:var(--rec)}
.s-steno .bd:not(.ot) .stamp{border:0;padding:0;transform:none;text-transform:none;letter-spacing:0;font-family:var(--font);font-weight:500;font-size:13px!important;color:var(--mute)}
.s-steno .bd:not(.ot) .stamp br{display:none}.s-steno .bd:not(.ot) .stamp.corner{display:none}
.s-steno .bd:not(.ot) .hl{box-shadow:none}
.s-steno .bd:not(.ot) .flagm{color:var(--ac2)}
.s-steno .bd:not(.ot) .wtabs .on{box-shadow:inset 0 -3px 0 var(--fg)}
.s-steno .bd:not(.ot) .h1,.s-steno .bd:not(.ot) .h2{text-wrap:balance}
.s-steno .bd:not(.ot) .mg .q{display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.s-steno .tb a{font-size:11.5px}
/* ======== Sprecherspur (v5): Hinweise der Blindprüfung vom 14.12. ======== */
.s-spur .scr{font-size:17px;line-height:1.42}
.s-spur .bd:not(.ot) .sm{font-size:15px}.s-spur .bd:not(.ot) .xs{font-size:13.5px}
.s-spur .bd:not(.ot) .q,.s-spur .bd:not(.ot) .mg .q{font-size:16px;line-height:1.38;color:var(--mute)}
.s-spur .bd:not(.ot) .proto p{font-size:17px}
.s-spur .bd:not(.ot) .lab,.s-spur .bd:not(.ot) .recl,.s-spur .bd:not(.ot) .cmp th,.s-spur .bd:not(.ot) .kc .kt{text-transform:none;letter-spacing:0;font-size:14px;font-weight:600}
.s-spur .bd:not(.ot) .stamp{border:0;transform:none;text-transform:none;letter-spacing:0;font-family:var(--font);font-size:13px!important;font-weight:600;background:var(--card2);color:var(--fg);border-radius:var(--radius-s);padding:5px 8px}
.s-spur .bd:not(.ot) .stamp br{display:none}.s-spur .bd:not(.ot) .stamp.corner{display:none}
.s-spur .bd:not(.ot) :is(.cont,.box,.sheet,.grp,.sfield,.sq,.plan,.ptag,.qbtn,.tape,.tbtn,.keys3 span,.vkeys span,.etk,.chk i){border:0!important;background:var(--card)}
.s-spur .bd:not(.ot) .plan.on,.s-spur .bd:not(.ot) .ptag.on{background:var(--fg);color:var(--bg)}
.s-spur .bd:not(.ot) .plan.on .rd{border-color:var(--bg);background:var(--rec);box-shadow:none}
.s-spur .bd:not(.ot) .btn.o{background:var(--card2);border:0}
.s-spur .bd:not(.ot) .mg>.c{border-left-color:var(--c,var(--sp1));padding-left:14px}
.s-spur .bd:not(.ot) .mg>.l{font-size:13px}.s-spur .bd:not(.ot) .mg>.l b{font-size:15px}
.s-spur .bd:not(.ot) .spk{height:10px;gap:3px}.s-spur .bd:not(.ot) .spk i{border-radius:3px}
.s-spur .bd:not(.ot) .who{font-size:12.5px;border-left-width:4px}
.s-spur .tb a{font-size:11.5px}
.s-spur .bd:not(.ot) .proto{border-left:4px solid var(--sp1);padding-left:12px}
.s-spur .bd:not(.ot) .h1,.s-spur .bd:not(.ot) .h2{text-wrap:balance}
.s-spur .bd:not(.ot) .mg .q{display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
/* ======== Plenarprotokoll v4: die 5 Verbesserungen aus bewertung-zweit.md (nur Eigenentwürfe, nicht die Otter-Nachzeichnung) ======== */
/* (1) Schrift: Fließtext 16 px, kursive Zitate 15.5 px, kleinste Schrift 12.5 px */
.s-plenar .scr{font-size:16px;line-height:1.45}
.s-plenar .bd:not(.ot) .sm{font-size:14.5px}.s-plenar .bd:not(.ot) .xs{font-size:13px}
.s-plenar .bd:not(.ot) .q,.s-plenar .bd:not(.ot) .mg .q{font-size:15.5px;line-height:1.4}
.s-plenar .bd:not(.ot) .proto p{font-size:16px;line-height:1.5}.s-plenar .bd:not(.ot) .proto .pz{font-size:15px}
.s-plenar .bd:not(.ot) .mg>.l{font-size:13px}.s-plenar .bd:not(.ot) .mg>.l b{font-size:14px}
/* (3) weniger Großbuchstaben-Überzeilen: Etiketten als Kapitälchen in normaler Schreibung */
.s-plenar .bd:not(.ot) .lab,.s-plenar .bd:not(.ot) .recl,.s-plenar .bd:not(.ot) .cmp th,.s-plenar .bd:not(.ot) .kc .kt{text-transform:none;font-variant:small-caps;letter-spacing:.03em;font-size:13.5px;font-weight:700}
/* (2) Vertrauen belegen statt stempeln: kein Rahmen, keine Drehung – eine Belegzeile mit Häkchen */
.s-plenar .bd:not(.ot) .stamp{border:0;padding:0;transform:none;text-transform:none;letter-spacing:0;font-family:var(--font);font-style:italic;font-weight:400;font-size:13px!important;color:var(--fg)}
.s-plenar .bd:not(.ot) .stamp::before{content:"✓ ";font-style:normal;color:var(--ac)}
.s-plenar .bd:not(.ot) .stamp br{display:none}
.s-plenar .bd:not(.ot) .stamp.corner{display:none}
/* (3) weniger Haarlinien: Trennlinien hellgrau, nur Kopf- und Fußlinie schwarz */
.s-plenar{--line:#E2E1DC}
.s-plenar .bd:not(.ot) .cmp td{border-bottom-color:#EDECE8}
/* (4) EIN Markenzeichen: die Zeitspalte mit durchgezogener Korrektur-Orange-Linie, überall gleich (Liste, Abschrift, Suche, Ich) */
.s-plenar{--rule:#D2481A;--rw:2px}
.s-plenar .bd:not(.ot) .mg{grid-template-columns:60px 1fr}
.s-plenar .bd:not(.ot) .mg>.c{padding-left:14px}
.s-plenar .bd:not(.ot) .proto{border-left:2px solid var(--rule);padding-left:12px}
/* (5) feste Regeln für Umbruch und Kürzung: Titel ausgeglichen umbrechen, Silbentrennung im Fließtext, Zitate höchstens 2 Zeilen */
.s-plenar .bd:not(.ot) .h1,.s-plenar .bd:not(.ot) .h2{text-wrap:balance}
.s-plenar .bd:not(.ot) p,.s-plenar .bd:not(.ot) .q{hyphens:auto;-webkit-hyphens:auto}
.s-plenar .bd:not(.ot) .mg .q{display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
`;

const PAGE_CSS = `
:root{--pg-bg:#F3F3F1;--pg-card:#FFFFFF;--pg-ink:#1B1C1F;--pg-mu:#5A5D63;--pg-line:#DCDCD7;--pg-soft:#EAEAE6;--pg-star:#1B1C1F;--pg-star-ink:#FFFFFF}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--pg-bg:#141517;--pg-card:#1D1E21;--pg-ink:#ECECE9;--pg-mu:#A4A7AD;--pg-line:#313338;--pg-soft:#26282C;--pg-star:#ECECE9;--pg-star-ink:#141517}}
:root[data-theme="dark"]{--pg-bg:#141517;--pg-card:#1D1E21;--pg-ink:#ECECE9;--pg-mu:#A4A7AD;--pg-line:#313338;--pg-soft:#26282C;--pg-star:#ECECE9;--pg-star-ink:#141517}
*{box-sizing:border-box}
html,body{overflow-x:hidden}
body{margin:0;background:var(--pg-bg);color:var(--pg-ink);font:16px/1.55 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
.wrap{max-width:1900px;margin:0 auto;padding:24px 16px 80px}
@media (min-width:760px){.wrap{padding:36px 32px 96px}}
h1.pt{font-size:clamp(28px,4vw,40px);line-height:1.1;margin:0 0 10px}
h2.st{font-size:clamp(21px,2.5vw,27px);line-height:1.2;margin:0 0 6px}
.sec{margin-top:54px}
.intro{color:var(--pg-mu);margin:0 0 16px;max-width:82ch}
.lead{font-size:17px;max-width:82ch;margin:0 0 14px}
.legend{display:flex;flex-wrap:wrap;gap:10px 16px;align-items:center;background:var(--pg-card);border:1px solid var(--pg-line);border-radius:12px;padding:12px 14px;max-width:1000px}
.legend p{margin:0;flex:1 1 300px;font-size:14.5px}
.badge{display:inline-flex;align-items:center;gap:6px;font-size:12.5px;font-weight:650;padding:4px 10px;border-radius:999px;white-space:nowrap}
.b-otter{border:1.5px dashed var(--pg-mu);color:var(--pg-mu)}
.b-rec{background:var(--pg-star);color:var(--pg-star-ink)}
.b-rec::before{content:"★"}
.switch{position:sticky;top:0;z-index:20;background:var(--pg-bg);border-bottom:1px solid var(--pg-line)}
.switch .in{max-width:1900px;margin:0 auto;padding:10px 16px;display:flex;gap:8px;align-items:center;overflow-x:auto;scrollbar-width:none}
@media (min-width:760px){.switch .in{padding:10px 32px}}
.switch .lbl{flex:none;font-size:13px;color:var(--pg-mu)}
.sw{flex:none;display:inline-flex;align-items:center;gap:8px;border:1px solid var(--pg-line);background:var(--pg-card);color:var(--pg-ink);font:600 13px/1 system-ui,sans-serif;padding:7px 12px 7px 7px;border-radius:999px;cursor:pointer}
.sw[aria-pressed="true"]{border-color:var(--pg-ink);box-shadow:0 0 0 1.5px var(--pg-ink)}
.sw .sq2{width:22px;height:22px;border-radius:50%;background:linear-gradient(135deg,var(--bg) 0 50%,var(--ac) 50%);box-shadow:inset 0 0 0 1px rgba(127,127,127,.4)}
.sgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:16px}
.scard{background:var(--pg-card);border:1px solid var(--pg-line);border-radius:14px;overflow:hidden;display:flex;flex-direction:column}
.scard.on{border-color:var(--pg-ink);box-shadow:0 0 0 2px var(--pg-ink)}
.sprev{background:var(--bg);color:var(--fg);padding:16px;display:grid;gap:10px;font-family:var(--font);min-height:178px}
.sprev .aa{font-family:var(--font-head);font-weight:var(--hw);font-stretch:var(--hs);font-size:30px;line-height:1.05;letter-spacing:var(--hls)}
.sprev .sws{display:flex;gap:6px}.sprev .sws i{width:26px;height:26px;border-radius:var(--radius-s);box-shadow:inset 0 0 0 1px rgba(127,127,127,.4)}
.sprev .demo{display:grid;grid-template-columns:50px 1fr;font-size:13px}
.sprev .demo .l{text-align:right;padding-right:8px;font-variant-numeric:tabular-nums;color:var(--mute)}
.sprev .demo .c{border-left:var(--rw) solid var(--rule);padding-left:10px}
.sprev .row2{display:flex;gap:10px;align-items:center}
.sprev .k{width:52px;height:32px;border-radius:var(--rec-r);background:var(--rec);display:grid;place-items:center}.sprev .k i{width:12px;height:12px;border-radius:50%;background:var(--rec-ink)}
.stxt{padding:14px 16px 16px;display:flex;flex-direction:column;gap:8px;flex:1}
.stxt h3{margin:0;font-size:18px;display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.stxt p{margin:0;font-size:14.5px}
.stxt .meta{font-size:12.5px;color:var(--pg-mu);line-height:1.5}
.stxt .insp{font-size:13.5px;color:var(--pg-mu)}
.stxt button{margin-top:auto;align-self:flex-start;border:1px solid var(--pg-ink);background:transparent;color:var(--pg-ink);font:600 14px/1 system-ui,sans-serif;padding:10px 14px;border-radius:8px;cursor:pointer}
.scard.on .stxt button{background:var(--pg-ink);color:var(--pg-bg)}
.vrow{display:flex;gap:20px;overflow-x:auto;padding:6px 4px 16px;scroll-snap-type:x proximity}
.v{flex:0 0 360px;width:360px;scroll-snap-align:start;display:flex;flex-direction:column;gap:10px}
.vh{display:flex;flex-direction:column;gap:6px;align-items:flex-start;min-height:132px}
.vn{font-weight:700;font-size:15px}
.vc{font-size:14px;margin:0;color:var(--pg-mu)}
.v.is-rec .ph{box-shadow:0 0 0 3px var(--pg-bg),0 0 0 6px var(--pg-ink)}
.abst{font-size:13.5px;color:var(--pg-mu);max-width:110ch;margin:6px 0 0}
table.t{border-collapse:collapse;background:var(--pg-card);border:1px solid var(--pg-line);font-size:14px;min-width:640px}
.t th,.t td{text-align:left;padding:8px 12px;border-bottom:1px solid var(--pg-line);vertical-align:top}
.t th{background:var(--pg-soft);font-size:13px}
.tw{overflow-x:auto;max-width:100%}
.box2{background:var(--pg-card);border:1px solid var(--pg-line);border-radius:12px;padding:14px 16px;max-width:1000px;margin-top:12px}
.box2 h3{margin:0 0 6px;font-size:16px}
.box2 ul{margin:0;padding-left:20px}
@media (max-width:420px){.v{flex-basis:300px;width:300px}.v .ph{zoom:.83}}
html.render body{background:#fff}
html.render .v.is-rec .ph{box-shadow:0 0 0 1px #333}
`;

/* ---------- Seite ---------- */
const rec = T.find(t => t.marke === "empfehlung");
let h = `<!doctype html>
<html lang="de" class="s-${rec.id}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Wortlaut Entwürfe</title>
<meta name="description" content="Wortlaut: fünf eigene Grundstile zum Umschalten und je Bildschirm fünf Varianten; Variante 1 zeigt jeweils, wie es der Marktführer Otter macht.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="${fontHref}">
<style>${PAGE_CSS}
${themeCSS}
${PHONE_CSS}</style>
</head>
<body>
${SPRITE}
<div class="switch" role="toolbar" aria-label="Grundstil umschalten"><div class="in"><span class="lbl">Grundstil:</span>${T.map(t => `<button type="button" class="sw s-${t.id}" data-stil="${t.id}"><span class="sq2"></span>${esc(t.name)}${t.marke ? " ★" : ""}</button>`).join("")}</div></div>
<div class="wrap">
<h1 class="pt">Wortlaut: Entwürfe zur Auswahl (Fassung 3)</h1>
<p class="lead">Gespräche aufnehmen und abschreiben, nur auf dem iPhone. Oben einen Grundstil wählen – alle Handy-Bilder färben sich sofort um. Darunter je Bildschirm fünf Varianten.</p>
<div class="legend"><span class="badge b-otter">So macht es der Marktführer (Otter)</span><span class="badge b-rec">Empfehlung</span><p>Variante 1 ist eine Nachzeichnung des Marktführers Otter, nur zum Vergleich; sie wird nie gebaut. Ihre Formen (runde Karten, runder Knopf) sind wie bei Otter fest, die Farben folgen dem gewählten Stil, damit man nur den Aufbau vergleicht. „Empfehlung“ ist unsere Platz-1-Variante.</p></div>

<section class="sec" id="stile"><h2 class="st">Grundstil wählen</h2>
<p class="intro">Fünf eigene Welten, jede aus einem Gegenstand rund ums Mitschreiben abgeleitet, mit eigenem Schriftpaar, eigenen Ecken und Linien. Keine davon nutzt eine Schrift oder Farb-Schrift-Kombination einer anderen App aus dem Stilregister.</p>
<div class="sgrid">${T.map(t => `<article class="scard" data-card="${t.id}"><div class="sprev s-${t.id}">
<div class="aa">Mitschriften</div>
<div class="sws">${["--bg", "--card", "--fg", "--ac", "--rec", "--hl"].map(v => `<i style="background:var(${v})"></i>`).join("")}</div>
<div class="demo"><span class="l">09:10</span><span class="c"><b>Arzttermin Dr. Yilmaz</b><br><span style="color:var(--mute)">„… eine <span class="hl">Überweisung</span> zum Orthopäden …“</span></span></div>
<div class="row2"><span class="k"><i></i></span><span class="stamp">Nur auf diesem iPhone</span></div>
</div><div class="stxt"><h3>${esc(t.name)}${t.marke ? ' <span class="badge b-rec">Empfehlung</span>' : ""}</h3>
<p class="insp"><b>Inspiration:</b> ${esc(t.inspiration)}</p>
<p>${esc(t.text)}</p>
<div class="meta">Schrift: ${esc(t.schriften)}<br>Farben: Hintergrund ${t.hintergrund_hex} · Hauptfarbe ${t.hauptfarbe_hex}<br>Formen: ${esc(t.formensprache)}</div>
<button type="button" data-stil="${t.id}">Diesen Stil zeigen</button></div></article>`).join("\n")}</div>
</section>
`;
for (const s of S) {
  h += `<section class="sec" id="${s.key}"><h2 class="st">${s.nr} · ${esc(s.name)}</h2><p class="intro">${esc(s.intro)} Zum Vergleichen seitlich wischen.</p><div class="vrow">`;
  s.varianten.forEach((v, i) => {
    const m = v.marke;
    h += `<article class="v ${m === "marktfuehrer" ? "is-otter" : m === "empfehlung" ? "is-rec" : ""}"><div class="vh"><span class="vn">Variante ${i + 1}: ${esc(v.name)}</span>${m === "marktfuehrer" ? '<span class="badge b-otter">So macht es der Marktführer (Otter)</span>' : m === "empfehlung" ? '<span class="badge b-rec">Empfehlung</span>' : ""}<p class="vc">${esc(v.text)}</p></div><div class="ph" data-shot="${s.nr}-${s.kurz}-v${i + 1}">${v.html}</div></article>`;
  });
  const a = s.abstand;
  const nS = Object.values(a.sichtbar).filter(x => x === "anders").length, nA = Object.values(a.aufbau).filter(x => x === "anders").length;
  h += `</div><p class="abst"><b>Abstand der Empfehlung zu Otter:</b> sichtbar ${nS} von 6 anders, Aufbau ${nA} von 6 anders. ${esc(a.notiz)}</p></section>\n`;
}
// Zusammenfassung
h += `<section class="sec" id="summe"><h2 class="st">Empfehlung je Bildschirm</h2><div class="tw"><table class="t"><tr><th>Bildschirm</th><th>Empfehlung</th><th>Punkte (von 5)</th><th>Sichtbar anders</th><th>Aufbau anders</th></tr>
${S.map(s => { const v = s.varianten[s.empf - 1]; const a = s.abstand; const sc = B.screens[s.key][s.empf]; return `<tr><td>${s.nr} · ${esc(s.name)}</td><td>Variante ${s.empf}: ${esc(v.name)}</td><td>${sc.summe.toFixed(2).replace(".", ",")}</td><td>${Object.values(a.sichtbar).filter(x => x === "anders").length}/6</td><td>${Object.values(a.aufbau).filter(x => x === "anders").length}/6</td></tr>`; }).join("")}
</table></div>
<div class="box2"><h3>Zwei Markenzeichen auf dem Startbildschirm (hat Otter nicht)</h3><ul>${B.markenzeichen.map(m => `<li>${esc(m)}</li>`).join("")}</ul></div>
<div class="box2"><h3>Verbotene KI-Muster</h3><ul>${B.ki_muster_genutzt.map(m => `<li>${esc(m)}</li>`).join("")}</ul></div>
<p class="intro" style="margin-top:14px">Alle Namen, Zeiten und Preise sind Beispiele. Ausführliche Punkte: bewertung-claude.md.</p>
</section>
</div>
<script>
(function(){
  var IDS=${JSON.stringify(T.map(t => t.id))},KEY="wortlaut-stil-v3",root=document.documentElement;
  function apply(id){
    if(IDS.indexOf(id)<0)id="${rec.id}";
    IDS.forEach(function(x){root.classList.remove("s-"+x)});root.classList.add("s-"+id);
    document.querySelectorAll(".sw").forEach(function(b){b.setAttribute("aria-pressed",b.dataset.stil===id?"true":"false")});
    document.querySelectorAll(".scard").forEach(function(c){var on=c.dataset.card===id;c.classList.toggle("on",on);c.querySelector("button").textContent=on?"Gerade gezeigt":"Diesen Stil zeigen"});
    try{localStorage.setItem(KEY,id)}catch(e){}
  }
  document.addEventListener("click",function(e){var t=e.target.closest("[data-stil]");if(t)apply(t.dataset.stil)});
  var saved=null;try{saved=localStorage.getItem(KEY)}catch(e){}
  var q=(location.hash.match(/stil=(\\w+)/)||[])[1];
  apply(q||saved||"${rec.id}");
})();
</script>
</body>
</html>`;
fs.writeFileSync(path.join(OUT, "auswahl.html"), h);

/* ---------- JSON ---------- */
const stile = T.map(t => ({ name: t.name, inspiration: t.inspiration, text: t.text, vars: t.vars, fonts: fontsLink(t), marke: t.marke, hauptfarbe_hex: t.hauptfarbe_hex, hintergrund_hex: t.hintergrund_hex, schriften: t.schriften, formensprache: t.formensprache, hauptelement_start: t.hauptelement_start, diagrammart: t.diagrammart, bewertung: B.themes[t.id] }));
fs.writeFileSync(path.join(OUT, "stile.json"), JSON.stringify(stile, null, 1));
const varianten = {
  app: "Wortlaut", marktfuehrer: "Otter (Otter.ai)", empfohlener_stil: rec.name,
  markenzeichen: B.markenzeichen, ki_muster_genutzt: B.ki_muster_genutzt,
  bildschirme: S.map(s => ({ nr: s.nr, name: s.name, varianten: s.varianten.map((v, i) => ({ nr: i + 1, name: v.name, text: v.text, marke: v.marke, bild: `bilder-v8/${s.nr}-${s.kurz}-v${i + 1}.jpg`, html: v.html, bewertung: B.screens[s.key][i + 1] || null })), abstand_platz1: { variante: s.empf, sichtbar: s.abstand.sichtbar, aufbau: s.abstand.aufbau, notiz: s.abstand.notiz } }))
};
fs.writeFileSync(path.join(OUT, "varianten.json"), JSON.stringify(varianten, null, 1));
// Größen je Bildschirm-HTML
for (const s of S) console.log(s.key, s.varianten.map(v => (v.html.length / 1024).toFixed(1)).join(" "));
console.log("page KB", (h.length / 1024).toFixed(0));
