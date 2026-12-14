CAPF = {'tusche': F_SOFIA, 'echolot': "'Oxanium',sans-serif", 'schein': "'Public Sans',sans-serif", 'pose': "'Inter Tight',sans-serif", 'nebel': "'Figtree',sans-serif"}
for k in GD:
    for m in ('light', 'dark'):
        GD[k][m] += ';--capf:' + CAPF[k]

FONTS = ('https://fonts.googleapis.com/css2?family=Sofia+Sans+Condensed:wght@500;700;800;900&family=Atkinson+Hyperlegible:wght@400;700'
         '&family=Oxanium:wght@500;700&family=IBM+Plex+Sans:wght@400;600;700&family=Martian+Mono:wght@400;600;800'
         '&family=Zilla+Slab:wght@500;700&family=Public+Sans:wght@400;600;700;800&family=Anybody:wdth,wght@50..150,400..900'
         '&family=Inter+Tight:wght@400;600;700;800&family=Young+Serif&family=Figtree:wght@400;600;700;800&display=swap')

CSS = r'''
:root{--pacc:#121416;--pmark:#8A5A00}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--pacc:#ECEDE8;--pmark:#F0B43C}}
:root[data-theme="dark"]{--pacc:#ECEDE8;--pmark:#F0B43C}
.v p.chk{font-size:12.5px;color:var(--pink);font-weight:700;border-top:1px dashed var(--pline);padding-top:5px}
.ph.fb{''' + SIG_LIGHT + r'''}
.ph.k p{color:var(--ink)}.ph.k p.src,.ph.k p.fnote2,.ph.k p.fnote3{color:var(--sub)}
.k .cp+.H{margin-top:4px}
.ph.k{background-color:var(--bg);background-image:var(--bgimg);background-size:var(--bgsize);font-size:15px;line-height:1.35}
.k{color:var(--ink);font-family:var(--font)}
.k .ki{fill:none;stroke:currentColor;stroke-width:var(--sw);stroke-linecap:square;stroke-linejoin:miter;flex:none;vertical-align:middle}
.k .H{font-family:var(--fh);font-weight:var(--hw);letter-spacing:var(--hls);text-transform:var(--htt);font-stretch:var(--hst);line-height:.92;margin:0}
.k .N{font-family:var(--num);font-variant-numeric:tabular-nums}
.k .cp{font-family:var(--capf);font-weight:800;font-size:12px;letter-spacing:.13em;text-transform:uppercase;line-height:1.3}
.k .mx{padding:0 16px}
.k .rt{margin:8px 16px 12px;height:10px;border-top:var(--lw) solid var(--rule);background:repeating-linear-gradient(90deg,var(--rule) 0 1px,transparent 1px 7px) 0 0/100% 4px no-repeat,repeating-linear-gradient(90deg,var(--rule) 0 2px,transparent 2px 35px) 0 0/100% 9px no-repeat}
.k .hl2{font-size:15px;margin-top:6px}
.k .lk{text-decoration:underline;text-underline-offset:3px;font-weight:700;font-size:14px}
.k .row-sb{display:flex;justify-content:space-between;align-items:baseline}
.k .row-b{display:flex;align-items:baseline;gap:10px}
.k .grow{flex:1;min-width:0}
.k .et{display:inline-block;border:1.5px solid var(--rule);padding:2px 6px 1px;font-family:var(--capf);font-weight:800;font-size:11px;letter-spacing:.1em;text-transform:uppercase;border-radius:var(--radius);vertical-align:middle;line-height:1.3}
.k .hsw{display:inline-block;width:22px;height:14px;border:1.5px solid var(--bad);background:repeating-linear-gradient(135deg,var(--bad) 0 1.5px,transparent 1.5px 5px);flex:none}
.k .nt{font-size:11.5px;color:var(--bad);font-weight:800;font-family:var(--capf);letter-spacing:.04em}
.k .src{font-size:12.5px;color:var(--sub);margin:8px 0 0}
.k .fnote2{font-size:13px;color:var(--sub);margin:12px 0 0}
/* Messbrett */
.k .rl{display:block;overflow:visible}
.k .rl-b{fill:none;stroke:var(--rule);stroke-width:var(--lw)}
.k .rl-s{fill:var(--span);stroke:var(--rule);stroke-width:1.5}
.k .rl-t{stroke:var(--rule);stroke-width:1}.k .rl-t.l{stroke-width:2}
.k .rl-n{fill:var(--ink);font-family:var(--num);font-weight:700;text-anchor:middle}
.k .rl-min{stroke:var(--bad);stroke-width:3}
.k .rl-mt{fill:var(--bad);font-family:var(--capf);font-weight:800;font-size:11px;letter-spacing:.08em;text-transform:uppercase}
.k .rl-m{stroke:var(--ink);stroke-width:3}
.k .rl-ml{fill:var(--ink);font-size:11px;font-weight:800;font-family:var(--num)}
.k .rl-me{stroke:var(--ink);stroke-width:4}
/* Schonzeit-Band */
.k .yb{display:flex;flex-direction:column;gap:4px}
.k .ybr{display:grid;grid-template-columns:var(--cols);align-items:center;gap:6px;min-height:var(--rh)}
.k .ybh,.k .ybf{min-height:0}
.k .ybt{position:relative;height:var(--rh);border:1.5px solid var(--rule);background:repeating-linear-gradient(90deg,transparent 0 calc(100%/12 - 1px),var(--line) calc(100%/12 - 1px) calc(100%/12))}
.k .ybt b{position:absolute;top:0;bottom:0;background:repeating-linear-gradient(135deg,var(--bad) 0 1.5px,transparent 1.5px 5px);border-left:1.5px solid var(--bad);border-right:1.5px solid var(--bad)}
.k .ybt u{position:absolute;top:-5px;bottom:-5px;width:2px;margin-left:-1px;background:var(--ink)}
.k .ybt em{position:absolute;left:8px;top:50%;transform:translateY(-50%);font-size:11.5px;font-style:normal;color:var(--sub)}
.k .ybm{display:grid;grid-template-columns:repeat(12,1fr);font-size:10.5px;text-align:center;font-family:var(--num);font-weight:700}
.k .ybm i{font-style:normal}
.k .ybn{font-size:14px;font-weight:700;white-space:nowrap}
.k .ybv{font-size:13px;text-align:right;font-weight:700}
.k .ybm2{position:relative;height:15px}
.k .ybm2 span{position:absolute;transform:translateX(-50%);font-size:11px;font-weight:800;white-space:nowrap}
/* Fangliste */
.k .fk{width:100%;border-collapse:collapse;table-layout:fixed;font-size:15px}
.k .fk th{font-family:var(--capf);font-weight:800;font-size:11px;letter-spacing:.1em;text-transform:uppercase;text-align:left;padding:4px 5px 5px;border-bottom:var(--lw) solid var(--rule)}
.k .fk .c1{width:50px}.k .fk .c3{width:52px;text-align:right}.k .fk .c4{width:84px}.k .fk .c5{width:40px;text-align:center}
.k .fk td{height:44px;padding:0 5px;border-bottom:1px solid var(--line);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;line-height:1.1}
.k .fk td+td{border-left:1px solid var(--line)}
.k .fk td.c1{font-size:calc(var(--nfs)*14px)}
.k .fk td.c3{font-weight:800;font-size:calc(var(--nfs)*22px)}.k .fk td.c3.est{font-weight:500}.k .fk td.c3 small{font-size:11px;font-weight:500}
.k .fk .nt{display:block}
.k .fk tr.mon td{height:auto;padding:16px 0 3px;border-left:0;border-bottom:var(--lw) solid var(--rule)}
.k .fk tr.mon span{font-family:var(--fh);font-weight:var(--hw);text-transform:var(--htt);font-stretch:var(--hst);font-size:calc(var(--hs)*24px)}
.k .fk tr.day td,.k .fk tr.sch td{height:34px;padding-top:6px;border-left:0;font-size:14px;border-bottom:1.5px solid var(--rule)}
.k .fk tr.sch td{color:var(--sub)}
.k .fk .dn{float:right;font-size:12px;font-weight:700}
.k .fk .vh{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0)}
/* Menüleisten */
.k .tb{position:absolute;left:0;right:0;bottom:0;height:86px;display:flex;align-items:flex-start;padding:7px 4px 0;background-color:var(--bg);border-top:var(--lw) solid var(--rule);z-index:5}
.k .tb .ti{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;font-size:11.5px;font-weight:600;color:var(--sub);min-height:48px;padding-top:2px}
.k .tb .ti.on{color:var(--ink);font-weight:800}
.k .tb-a .ti.on span{box-shadow:inset 0 -3px var(--ink);padding-bottom:3px}
.k .tf{flex:1.15;display:flex;justify-content:center}
.k .fk-a{width:72px;height:62px;margin-top:-27px;background:var(--acc);color:var(--onacc);border:var(--lw) solid var(--rule);border-radius:var(--radius);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:1px;font-family:var(--capf);font-weight:800;font-size:12px;letter-spacing:.12em;text-transform:uppercase;position:relative;padding-top:7px}
.k .fk-a::before{content:"";position:absolute;left:5px;right:5px;top:0;height:8px;background:repeating-linear-gradient(90deg,var(--onacc) 0 1.5px,transparent 1.5px 6px)}
.k .tb-b{background-image:repeating-linear-gradient(90deg,var(--rule) 0 1px,transparent 1px 8px),repeating-linear-gradient(90deg,var(--rule) 0 2px,transparent 2px 40px);background-size:100% 6px,100% 11px;background-repeat:no-repeat}
.k .tb-b .ti{justify-content:flex-start;font-family:var(--capf);font-size:12.5px;letter-spacing:.06em;text-transform:uppercase;min-height:56px;padding-top:22px;position:relative}
.k .tb-b .ti.on::before{content:"";position:absolute;top:2px;left:50%;margin-left:-7px;border-left:7px solid transparent;border-right:7px solid transparent;border-top:11px solid var(--ink)}
.k .tf-b{flex:1.7}
.k .fk-b{width:100%;height:46px;margin:6px 4px 0;background:var(--acc);color:var(--onacc);border:var(--lw) solid var(--rule);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;gap:6px;font-family:var(--fh);font-weight:var(--hw);text-transform:uppercase;font-stretch:var(--hst);font-size:calc(var(--hs)*22px)}
.k .fk-c{width:64px;height:88px;margin-top:-42px;background:var(--rule);clip-path:polygon(50% 0,100% 24%,100% 100%,0 100%,0 24%);position:relative}
.k .fk-ci{position:absolute;inset:2px;clip-path:polygon(50% 0,100% 24%,100% 100%,0 100%,0 24%);background:var(--acc);color:var(--onacc);display:flex;flex-direction:column;align-items:center;justify-content:flex-end;padding-bottom:9px;gap:2px;font-family:var(--capf);font-weight:800;font-size:12px;letter-spacing:.1em;text-transform:uppercase}
.k .tb-c .ti{padding:5px 0 4px;margin:0 2px}
.k .tb-c .ti.on{background:var(--ink);color:var(--bg);border-radius:var(--radius)}
.k .tb-d{background-color:var(--ink);border-top:0}
.k .tb-d .ti{color:color-mix(in srgb,var(--bg) 72%,var(--ink))}
.k .tb-d .ti.on{color:var(--bg)}
.k .tb-d .ti.on span{box-shadow:inset 0 -3px var(--bg);padding-bottom:3px}
.k .fk-d{width:66px;height:58px;margin-top:-2px;background:var(--acc);color:var(--onacc);border:2px solid var(--bg);border-radius:var(--radius);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:1px;font-family:var(--capf);font-weight:800;font-size:12px;letter-spacing:.12em;text-transform:uppercase}
.ph.k:has(.tb-d) .hi{background:var(--bg)}
/* großer Fang-Knopf */
.k .bigf{position:absolute;left:16px;right:16px;bottom:108px;z-index:4}
.k .bigf.low{bottom:122px}
.k .bf-b{height:62px;background:var(--acc);color:var(--onacc);border:var(--lw) solid var(--rule);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;gap:12px;font-family:var(--fh);font-weight:var(--hw);text-transform:var(--htt);font-stretch:var(--hst);font-size:calc(var(--hs)*30px);position:relative;line-height:1}
.k .bf-b::before{content:"";position:absolute;left:8px;right:8px;top:0;height:7px;background:repeating-linear-gradient(90deg,var(--onacc) 0 1.5px,transparent 1.5px 8px);opacity:.8}
.k .bf-b.sm{height:54px;margin-top:10px;font-size:calc(var(--hs)*26px)}
.k .bf-s{display:flex;justify-content:center;align-items:center;gap:6px;text-align:center;font-size:14px;font-weight:700;margin-top:7px;text-decoration:underline;text-underline-offset:3px}
.k .bil{font-size:14px;margin-top:10px}
.k .bil2{font-size:13.5px;margin-bottom:10px}
/* Heute 2 */
.k .hx{position:relative;padding:4px 16px 0;overflow:hidden}
.k .iso{position:absolute;right:-34px;top:-12px;opacity:.55;pointer-events:none}
.k .iso path{fill:none;stroke:var(--sub);stroke-width:1}
.k .hdate{position:relative}
.k .szl{display:flex;align-items:center;gap:8px;font-size:15px;margin-bottom:6px}
/* Heute 3 / Beiß 3: senkrechte Leiste */
.k .hd3{display:flex;justify-content:space-between;align-items:flex-end;gap:10px}
.k .szm{font-size:13px;font-weight:700;text-align:left;display:flex;gap:6px;align-items:flex-start}
.k .vday{position:absolute;inset:0;pointer-events:none}
.k .vday::before{content:"";position:absolute;left:42px;top:var(--t0);height:var(--th);border-left:var(--lw) solid var(--rule)}
.k .vtk{position:absolute;left:42px;width:8px;border-top:1.5px solid var(--rule)}
.k .vtk.l{width:14px;border-top-width:2px}
.k .vtk span{position:absolute;left:-36px;top:-9px;width:28px;text-align:right;font-size:13px;font-weight:800}
.k .vev{position:absolute;left:62px;right:16px;height:28px;display:flex;align-items:center;gap:8px;font-size:16px;border-bottom:1px solid var(--line)}
.k .vev b{font-weight:800}
.k .vni{position:absolute;left:44px;width:10px;background:repeating-linear-gradient(135deg,var(--sub) 0 1px,transparent 1px 4px)}
.k .vsun{position:absolute;right:16px;font-size:11.5px;font-weight:700;color:var(--sub)}
.k .vnow{position:absolute;left:30px;right:16px;border-top:2.5px solid var(--ink)}
.k .vnow>span{position:absolute;left:32px;top:-22px;font-size:13px;font-weight:800}
.k .vnb{position:absolute;right:0;top:12px;height:56px;padding:0 18px;background:var(--acc);color:var(--onacc);border:var(--lw) solid var(--rule);border-radius:var(--radius);display:flex;align-items:center;gap:10px;font-family:var(--fh);font-weight:var(--hw);text-transform:var(--htt);font-stretch:var(--hst);font-size:calc(var(--hs)*24px);white-space:nowrap}
.k .vlate{position:absolute;left:62px;right:16px;font-size:13.5px;color:var(--sub);font-weight:700}
.k .vst{position:absolute;left:58px;height:9px;background:repeating-linear-gradient(90deg,var(--e3) 0 16px,transparent 16px 20px)}
.k .vbr{position:absolute;left:200px;right:16px;border-left:var(--lw) solid var(--rule);padding-left:10px;display:flex;flex-direction:column;justify-content:center}
.k .vbr b{font-size:calc(var(--nfs)*30px);font-weight:900;line-height:1}
.k .vbr.b2 b{font-size:calc(var(--nfs)*22px)}
.k .vbr span{font-size:12.5px}
.k .vnow2{position:absolute;left:30px;right:16px;border-top:2px dashed var(--ink)}
.k .vnow2 span{position:absolute;right:0;top:-18px;font-size:12px;font-weight:800}
.k .b3s{position:absolute;bottom:100px;left:0;right:0}
/* Heute 4 */
.k .h4t{padding-top:4px}
.k .gfang{margin:8px 16px 0;height:330px;background:var(--acc);color:var(--onacc);border:var(--lw) solid var(--rule);border-radius:var(--radius);position:relative;display:flex;align-items:flex-end;padding:20px}
.k .gf-in{display:flex;flex-direction:column;gap:10px}
.k .gf-s{font-size:15px;font-weight:700;max-width:250px}
.k .gf-edge{position:absolute;left:0;right:0;top:0;height:18px;background:repeating-linear-gradient(90deg,var(--onacc) 0 1.5px,transparent 1.5px 9px) 0 0/100% 9px no-repeat,repeating-linear-gradient(90deg,var(--onacc) 0 2.5px,transparent 2.5px 45px) 0 0/100% 18px no-repeat}
.k .lk2{margin:12px 0 16px;font-weight:700;text-decoration:underline;text-underline-offset:3px;display:flex;gap:6px;align-items:center}
/* Heute 5 */
.k .grp{margin-top:12px}
.k .grh{font-family:var(--capf);font-weight:800;font-size:12px;letter-spacing:.12em;text-transform:uppercase;display:flex;gap:8px;align-items:center;padding-bottom:5px;border-bottom:var(--lw) solid var(--rule);margin-bottom:6px}
.k .kv{display:flex;align-items:baseline;gap:10px;padding:8px 0;border-bottom:1px solid var(--line);font-size:16px}
.k .kv b{margin-left:auto;font-size:calc(var(--nfs)*20px);font-weight:800}
.k .kv em{font-size:12px;color:var(--bad);font-style:normal;font-weight:700;order:-0}
.k .fr{margin:4px 0;font-size:16px}
/* Fang */
.k .fbar{display:flex;justify-content:space-between;align-items:center;height:42px;font-size:15px;font-weight:700}
.k .fbar span{display:flex;align-items:center;gap:4px}
.k .ft{background:var(--photo);position:relative;display:flex;align-items:center;justify-content:center}
.k .ft .pf path{fill:none;stroke:#C9D3D7;stroke-width:1.6}
.k .stp{position:relative;display:inline-block;font-family:var(--fh);font-weight:var(--hw);text-transform:uppercase;letter-spacing:.05em;font-stretch:var(--hst);padding:7px 12px 6px;border:3px solid currentColor;outline:1.5px solid currentColor;outline-offset:3px;transform:rotate(-5deg);background:var(--bg);line-height:1;white-space:nowrap;z-index:2}
.k .s-warn{color:var(--warn)}.k .s-ok{color:var(--ok)}.k .s-bad{color:var(--bad)}.k .s-ink{color:var(--ink)}
.k .f2a{margin-top:24px}
.k .f2a .et{transform:translateY(-8px)}
.k .mk{margin:6px 0 4px;font-size:15px}
.k .bigcm{font-weight:800;font-size:calc(var(--nfs)*48px);line-height:1}
.k .bigcm.sm{font-size:calc(var(--nfs)*26px)}
.k .u{font-size:14px;font-weight:700}
.k .ex{margin:4px 0 0;font-size:14.5px}
.k .two{display:flex;gap:10px;margin-top:12px}
.k .ob{flex:1;height:50px;border:var(--lw) solid var(--rule);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;gap:8px;font-weight:700;font-size:16px}
.k .ob.prim{background:var(--acc);color:var(--onacc);font-weight:800}
.k .fbot{position:absolute;left:16px;right:16px;bottom:30px}
.k .f3x{position:absolute;left:14px;top:12px;width:44px;height:44px;background:var(--bg);border:var(--lw) solid var(--rule);display:flex;align-items:center;justify-content:center;border-radius:var(--radius)}
.k .f3ph{position:relative}
.k .ovr{position:absolute;left:24px;top:356px;background:var(--bg);border:var(--lw) solid var(--rule);padding:2px 0 0}
.k .f3p{position:absolute;left:0;right:0;bottom:0;padding:14px 16px 32px;background-color:var(--bg);border-top:var(--lw) solid var(--rule)}
.k .bn4{display:flex;align-items:baseline;justify-content:center;gap:6px;margin-top:4px}
.k .bn4 span{font-weight:900;font-size:calc(var(--nfs)*120px);line-height:.9}
.k .bn4 em{font-style:normal;font-size:24px;font-weight:700}
.k .tp4{position:relative;overflow:hidden;height:106px;margin-top:8px;border-top:var(--lw) solid var(--rule);border-bottom:var(--lw) solid var(--rule)}
.k .tp4 .rl{position:absolute;left:-15px;top:4px}
.k .ndl{position:absolute;left:193px;top:0;bottom:22px;width:4px;background:var(--ink)}
.k .ndl::before{content:"";position:absolute;top:0;left:-7px;border-left:9px solid transparent;border-right:9px solid transparent;border-top:12px solid var(--ink)}
.k .pm4{display:flex;align-items:center;gap:12px;margin-top:10px}
.k .pmb{width:66px;height:56px;border:var(--lw) solid var(--rule);border-radius:var(--radius);display:flex;align-items:center;justify-content:center}
.k .pmt{flex:1;text-align:center;font-size:14px}
.k .st4{display:flex;align-items:center;gap:18px;margin-top:22px}
.k .st4 p{margin:0;font-size:15px}
.k .zet{position:relative;margin:4px 16px 0;border:var(--lw) solid var(--rule);background-color:var(--bg);padding:20px 16px 12px}
.k .zh{position:absolute;left:50%;top:7px;width:14px;height:14px;border:1.5px solid var(--rule);border-radius:50%;margin-left:-7px}
.k .zph{width:128px;transform:rotate(-2deg);margin:4px 0 8px;border:4px solid var(--bg);outline:1px solid var(--line)}
.k .zf{display:flex;align-items:baseline;gap:12px;border-bottom:1px solid var(--rule);padding:10px 0 4px;min-height:42px}
.k .zf span{width:80px;flex:none;font-family:var(--capf);font-size:11px;letter-spacing:.1em;text-transform:uppercase;font-weight:800;color:var(--sub)}
.k .zf b{font-size:18px;font-weight:700}
.k .zf small{font-size:12px;font-weight:400;color:var(--sub)}
.k .zrl{padding:2px 0 0 84px}
.k .cb{display:inline-block;width:18px;height:18px;border:2px solid var(--rule);vertical-align:-3px;margin:0 4px 0 8px}
.k .zck b{font-size:15px}
/* Gewässer */
.k .gw{display:flex;align-items:center;gap:12px;padding:12px 0;border-bottom:1px solid var(--line);min-height:76px}
.k .gw:first-child{border-bottom:var(--lw) solid var(--rule)}
.k .gwn{font-family:var(--fh);font-weight:var(--hw);text-transform:var(--htt);font-stretch:var(--hst);font-size:calc(var(--hs)*28px);line-height:1;margin-bottom:5px}
.k .gwn .et{font-family:var(--capf);transform:translateY(-3px)}
.k .gws{font-size:14px;color:var(--sub)}
.k .gwc{display:flex;flex-direction:column;align-items:flex-end}
.k .gwc b,.k b.gwc{font-size:calc(var(--nfs)*36px);font-weight:900;line-height:1}
.k .gwc span{font-size:12px}
.k .ty line{stroke:var(--ink);stroke-width:1.7}
.k .l3h{display:flex;flex-direction:column;gap:2px;padding-top:6px}
.k .l4h{position:relative;overflow:hidden;padding-top:6px}
.k .l4h .iso{right:-50px;top:-40px}
/* Liste */
.k .l2h{height:26px;display:flex;align-items:center}
.k .l2h .lk{display:flex;align-items:center;gap:2px}
.k .srch{display:flex;gap:10px;align-items:center;height:46px;border-bottom:var(--lw) solid var(--rule);margin:0 16px;font-size:15px;color:var(--sub)}
.k .utabs{display:flex;gap:18px;overflow:hidden;white-space:nowrap;font-size:15px;font-weight:600;height:46px;align-items:center}
.k .utabs span{padding:10px 0}
.k .utabs span.on{font-weight:800;box-shadow:inset 0 -3px var(--ink)}
.k .smk{display:flex;gap:12px;font-size:12px;margin:0 0 8px}
.k .smk i,.k .smc i{display:inline-block;border:1px solid var(--line)}
.k .smk i{width:11px;height:11px;vertical-align:-1px;margin-right:3px}
.k .smk i.f,.k .smc i.f{background:var(--ink);border-color:var(--ink)}
.k .smk i.s,.k .smc i.s{border:1.5px solid var(--ink)}
.k .smk i.h,.k .smc i.h{background-image:repeating-linear-gradient(135deg,var(--bad) 0 1px,transparent 1px 3px)}
.k .smc i.f.h{background-image:none}
.k .smc i.x{border:0}
.k .smc i.td{outline:2px solid var(--ink);outline-offset:1px}
.k .smr{display:grid;grid-template-columns:52px 1fr 22px;align-items:center;gap:6px;height:30px;border-bottom:1px solid var(--line)}
.k .smr.sel{background:var(--acc);color:var(--onacc);margin:0 -6px;padding:0 6px;border-bottom:var(--lw) solid var(--rule)}
.k .smr b{text-align:right;font-size:15px}
.k .smn{font-weight:800;font-size:14px}.k .smn small{font-weight:400;font-size:11px}
.k .smc{display:grid;grid-template-columns:repeat(31,1fr);gap:1.5px;height:16px}
.k .smd{margin-top:10px}
.k .mrow{display:flex;justify-content:space-between;align-items:baseline;font-family:var(--fh);font-weight:var(--hw);text-transform:var(--htt);font-stretch:var(--hst);font-size:calc(var(--hs)*22px);border-bottom:var(--lw) solid var(--rule);padding:8px 0 3px;margin:0 16px 6px}
.k .pg{display:grid;grid-template-columns:repeat(3,1fr);gap:4px;padding:0 16px}
.k .pl4{position:absolute;left:0;bottom:0;background:var(--bg);color:var(--ink);font-weight:800;font-size:calc(var(--nfs)*19px);padding:3px 7px 1px;border-top:var(--lw) solid var(--rule);border-right:var(--lw) solid var(--rule)}
.k .pk4{position:absolute;right:4px;top:4px;background:var(--bg);color:var(--ink);width:26px;height:26px;display:flex;align-items:center;justify-content:center}
.k .ptl{font-size:12.5px;padding:3px 0 6px}
.k .thumb{position:absolute;right:0;top:118px;display:flex;flex-direction:column;width:36px;border-left:var(--lw) solid var(--rule);z-index:2}
.k .thumb span{height:46px;display:flex;align-items:center;justify-content:center;font-family:var(--fh);font-weight:var(--hw);font-size:18px;border-bottom:1px solid var(--line)}
.k .thumb span.on{background:var(--acc);color:var(--onacc);border:var(--lw) solid var(--rule);margin-left:-10px}
.k .l5{padding:0 52px 0 16px}
.k .l5 .rt{margin-left:0;margin-right:0}
.k .ax5{position:relative;height:15px;font-size:11px;font-family:var(--num);font-weight:700;margin:0 58px 2px 60px}.k .ax5 span{position:absolute;top:0}
.k .r5{position:relative}
.k .hr5{display:grid;grid-template-columns:56px 1fr 34px 16px;gap:4px;align-items:center;height:40px;border-bottom:1px solid var(--line)}
.k .d5{font-size:12px}
.k .hr5 b{text-align:right;font-size:17px;font-weight:800}
.k .b5{height:14px;position:relative;background:repeating-linear-gradient(90deg,var(--line) 0 1px,transparent 1px 10%)}
.k .b5 i{display:block;height:100%;background:var(--ink)}
.k .b5 i.est{background:repeating-linear-gradient(135deg,var(--ink) 0 1.5px,transparent 1.5px 5px);border:1.5px solid var(--ink)}
.k .m5{position:absolute;top:-6px;bottom:0;width:3px;margin-left:-1.5px;background:var(--bad);left:calc(60px + (100% - 118px) * .5)}
.k .fnote3{font-size:12.5px;color:var(--sub);margin:8px 0 0}
/* Statistik */
.k .typo{font-size:19px;line-height:1.3;margin:0 0 8px}
.k .typo b{font-size:calc(var(--nfs)*48px);font-weight:900;line-height:.9}
.k .typo.sm b{font-size:inherit;font-family:inherit}
.k .rb{margin:2px 0 10px}
.k .rbax{margin-left:66px}
.k .rbr2{display:grid;grid-template-columns:70px 1fr 66px;gap:6px;align-items:center;height:26px}
.k .rbn{font-weight:700;font-size:14px}
.k .rbt{position:relative;height:13px;background:repeating-linear-gradient(90deg,var(--line) 0 1px,transparent 1px 10%)}
.k .rbt .g{position:absolute;left:0;top:0;bottom:0;background:var(--ink)}
.k .rbt .est{position:absolute;top:0;bottom:0;background:repeating-linear-gradient(135deg,var(--ink) 0 1.5px,transparent 1.5px 5px);border:1.5px solid var(--ink);border-left:0}
.k .rbr2 b{font-size:calc(var(--nfs)*19px);font-weight:800;white-space:nowrap}
.k .rbr2 small{font-size:11px;font-weight:600;font-family:var(--font)}
.k .kt{display:grid;grid-template-columns:96px 1fr 28px;align-items:center;height:24px;font-size:14px}
.k .kt b{text-align:right;font-size:calc(var(--nfs)*17px)}
.k .bt{display:flex;align-items:flex-end;gap:10px;padding:10px 0;border-bottom:1px solid var(--line)}
.k .bt.top{border-bottom:0;padding-bottom:0}
.k .btn3{font-family:var(--fh);font-weight:var(--hw);text-transform:var(--htt);font-stretch:var(--hst);font-size:calc(var(--hs)*28px);line-height:1}
.k .bts{font-size:13px;color:var(--sub);margin-top:4px}
.k .btc{font-weight:900;font-size:calc(var(--nfs)*54px);line-height:.85;white-space:nowrap}
.k .btc small{font-size:15px;margin-left:3px;font-weight:700}
.k .bt.top .btc{font-size:calc(var(--nfs)*116px)}
.k .bt.top .btn3{font-size:calc(var(--hs)*44px)}
.k .mt{display:grid;grid-template-columns:44px 1fr 28px;align-items:center;gap:8px;height:42px;border-bottom:1px solid var(--line)}
.k .mtn{font-weight:800}
.k .mt .sch{font-size:13px;color:var(--sub)}
.k .mt b{font-size:calc(var(--nfs)*22px);text-align:right}
.k .mxt{width:100%;border-collapse:collapse;margin-top:4px}
.k .mxt th{font-size:10.5px;font-family:var(--capf);text-transform:uppercase;letter-spacing:.05em;text-align:center;padding:6px 1px;border-bottom:var(--lw) solid var(--rule);font-weight:800}
.k .mxt tr th:first-child{text-align:left;font-family:var(--font);text-transform:none;font-size:14px;letter-spacing:0;font-weight:700;border-bottom:1px solid var(--line);padding-left:0}
.k .mxt tr:first-child th:first-child{border-bottom:var(--lw) solid var(--rule)}
.k .mxt td{text-align:center;height:46px;border-bottom:1px solid var(--line);border-left:1px solid var(--line);font-size:calc(var(--nfs)*21px);font-weight:700}
.k .mxt td.hv{background:var(--acc);color:var(--onacc);font-weight:900}
.k .mxt td.z{color:var(--sub);font-weight:400}
.k .mxt td.sum{border-left:var(--lw) solid var(--rule)}
.k .mxt tr.tot td,.k .mxt tr.tot th{border-top:var(--lw) solid var(--rule);border-bottom:0}
/* Beißzeit */
.k .db{display:block;overflow:visible}
.k .db-n{fill:var(--line);opacity:.5}
.k .db-base{stroke:var(--rule);stroke-width:var(--lw)}
.k .db-t{stroke:var(--rule);stroke-width:1.3}
.k .db-l{fill:var(--ink);font-family:var(--num);font-size:11px;font-weight:700}
.k .db-s.e1{fill:var(--e1)}.k .db-s.e2{fill:var(--e2)}.k .db-s.e3{fill:var(--e3)}
.k .db-now{stroke:var(--ink);stroke-width:2;stroke-dasharray:4 3}
.k .dbk{display:flex;gap:14px;font-size:12px;margin-top:2px}
.k .dbk i{display:inline-block;width:12px;height:10px;vertical-align:-1px;margin-right:4px}
.k .dbk .ns{background:var(--line)}.k .dbk .nw{border-left:2px dashed var(--ink);width:4px}
.k .bz{display:flex;gap:22px;align-items:flex-end;margin:10px 0 6px}
.k .bz div{display:flex;flex-direction:column}
.k .bz b{font-size:calc(var(--nfs)*50px);font-weight:900;line-height:.9}
.k .bz .b2 b{font-size:calc(var(--nfs)*30px)}
.k .bz span{font-size:13px;margin-top:3px}
.k .b4{padding:10px 0 12px;border-bottom:var(--lw) solid var(--rule)}
.k .b4 .row-b{margin-bottom:6px}
.k .b4c,.k .b4b{font-size:14px;font-weight:700}
.k .b4 .yb{margin-top:4px}
.k .b4k{font-size:12.5px;display:flex;flex-direction:column;gap:4px;margin-top:10px}
.k .b4k span{display:flex;gap:6px;align-items:center}
.k .b4k .hsw{width:16px;height:10px}
.k .cal{display:grid;grid-template-columns:repeat(7,1fr);border-top:var(--lw) solid var(--rule);border-left:1px solid var(--line)}
.k .cal i{font-style:normal}
.k .cd{font-size:11px;font-weight:800;text-align:center;padding:5px 0;border-right:1px solid var(--line);border-bottom:var(--lw) solid var(--rule);font-family:var(--capf);text-transform:uppercase}
.k .cx{border-right:1px solid var(--line);border-bottom:1px solid var(--line)}
.k .cdy{height:62px;border-right:1px solid var(--line);border-bottom:1px solid var(--line);padding:3px 4px;display:flex;flex-direction:column;justify-content:space-between}
.k .cdy b{font-size:calc(var(--nfs)*17px);font-weight:800;background:var(--bg);align-self:flex-start;padding:0 2px}
.k .cdy.h{background-image:repeating-linear-gradient(135deg,color-mix(in srgb,var(--bad) 40%,transparent) 0 1px,transparent 1px 6px)}
.k .cdy em{font-size:10.5px;font-style:normal;font-weight:800;background:var(--bg);align-self:flex-start;padding:0 2px}
.k .cdy.td{background-color:var(--acc);color:var(--onacc);outline:var(--lw) solid var(--rule);outline-offset:-1px}
.k .cdy.td b,.k .cdy.td em{background:var(--acc)}
.k .nx5{font-size:15px;margin:12px 0 10px}
/* Ich */
.k .ih2{font-size:20px;font-weight:700;margin-top:6px}
.k .ir{display:flex;align-items:center;gap:8px;min-height:44px;border-bottom:1px solid var(--line);font-size:16px}
.k .ir span{flex:1}
.k .ir b{font-weight:400;font-size:14px;text-align:right}
.k .ir .ki{color:var(--sub)}
.k .cp.gh2{border-bottom:var(--lw) solid var(--rule);padding-bottom:4px}
.k .lic{margin:10px 16px 42px;border:var(--lw) solid var(--rule);padding:12px 14px 14px;position:relative}
.k .lic-h{display:flex;justify-content:space-between;font-family:var(--capf);font-size:11.5px;letter-spacing:.12em;text-transform:uppercase;font-weight:800;border-bottom:1px solid var(--rule);padding-bottom:6px;margin-bottom:8px}
.k .lic-g{display:grid;grid-template-columns:92px 1fr;row-gap:7px;font-size:15px;align-items:baseline}
.k .lic-g span{color:var(--sub);font-size:13px}
.k .toc{display:flex;align-items:baseline;gap:8px;height:44px;padding-top:14px;font-size:17px}
.k .toc .tn{width:22px;font-weight:800;font-size:14px}
.k .toc i{flex:1;border-bottom:2px dotted var(--sub);transform:translateY(-4px)}
.k .toc b{font-size:15px;font-weight:700}
.k .tsp{height:8px;border-bottom:var(--lw) solid var(--rule);margin-bottom:2px}
.k .lnk2{margin-top:14px}
/* Grunddesign-Vorschau */
.gq{border:1px solid var(--line);padding:12px;background-color:var(--bg);background-image:var(--bgimg);background-size:var(--bgsize);display:flex;flex-direction:column;gap:8px;border-radius:4px}
.gq .sw{display:flex;gap:0;border:1px solid var(--rule)}
.gq .sw i{flex:1;height:22px}
.gq .gq-t{font-size:14px;line-height:1.3}
.gq .gq-r{display:flex;align-items:baseline;gap:10px}
.gq .gq-n{font-size:calc(var(--nfs)*30px);font-weight:800;line-height:1}
.gq .bf-b{height:48px;font-size:calc(var(--hs)*24px)}
.gq .stp{align-self:flex-start;margin:6px 0 4px 6px}
'''

def gd_card(gid, name, art_, p, vals, why=None, note=None):
    sw = ''.join('<i style="background:var(--%s)" title="%s"></i>' % (v, t) for v, t in [('bg', 'Grund'), ('ink', 'Tusche'), ('acc', 'Akzent'), ('ok', 'maßig'), ('warn', 'knapp'), ('bad', 'zurücksetzen')])
    prev = ('<div class="gq k" data-gq="%s"><div class="sw">%s</div>' % (gid, sw) + H(name, 34) +
            '<div class="gq-t">Hecht · sicher: Maul wie ein Entenschnabel, Rückenflosse weit hinten.</div>' +
            '<div class="gq-r"><span class="cp">Spanne</span><span class="N gq-n">47–53 cm</span></div>' +
            ruler(40, 60, 200, 26, span=(47, 53), minl=50, step=5, numsize=10) +
            stamp('Knapp · Nachmessen', 'warn', '', 18) +
            '<div class="bf-b">%s<span>Fang</span></div></div>' % ic('cam', 22))
    s = '<button class="gd" type="button" data-gd="%s" aria-pressed="false">%s<div class="t"><b>%s</b>%s</div><div class="art">%s</div><p>%s</p>' % (
        gid, prev, name, '<span class="bx e">Empfehlung</span>' if why else '', art_, p)
    if why:
        s += '<p class="ew"><b>Warum Empfehlung:</b> %s</p>' % why
    if note:
        s += '<p class="ew"><b>Achtung:</b> %s</p>' % note
    s += '<dl class="vals">' + ''.join('<dt>%s</dt><dd>%s</dd>' % (a, b) for a, b in vals) + '</dl><span class="sel">Ausgewählt</span></button>'
    return s

CARDS = [
 gd_card('tusche', 'Chartreuse und Tusche', 'hell · Tusche-Linien statt Karten · kein Schatten · Ecken 3 px',
         'Kühles Steingrau-Weiß, schwarze Linien wie auf einem Messbrett und Wobbler-Chartreuse nur als Fläche des Fang-Knopfs, immer mit schwarzer Schrift. Schmale, kräftige Titel und eine Textschrift, die für schlechte Sicht gebaut wurde.',
         [('Grund', '#F1F2EF · dunkel #0E0F10'), ('Tusche', '#121416 · dunkel #ECEDE8'), ('Akzent', '#C9E22C, nur Fläche, Schrift schwarz'), ('Ampel', '#2E7D32 · #8A5A00 · #C62828'), ('Titel, Zahlen', 'Sofia Sans Condensed 800–900'), ('Text', 'Atkinson Hyperlegible 400/700'), ('Ecken', '2–4 pt'), ('Linien', '2 pt Tusche, Haarlinie 1 pt, keine Schatten')],
         why='Höchster Kontrast in der Sonne, weit weg vom Fishbrain-Blau, und Chartreuse ist eine echte Köderfarbe: man erkennt sofort, dass es um Angeln geht und dass es Fangbuch ist.'),
 gd_card('echolot', 'Echolot', 'immer dunkel · Haarlinien · Display-Raster · Ecken 2 px',
         'Wie der Bildschirm eines Echolots: fast schwarzer Grund mit feinem Raster, helle Schrift, Farbe nur in den Diagrammen als Echo-Stufen Gelb, Orange, Rot (je dichter, desto röter).',
         [('Grund', '#070B10 (keine helle Fassung)'), ('Schrift', '#E6EDF2'), ('Echo-Stufen', '#FFE14A · #FF9A2E · #FF4A3D'), ('Titel', 'Oxanium 700'), ('Text', 'IBM Plex Sans'), ('Zahlen', 'Martian Mono'), ('Ecken', '2 pt'), ('Linien', '1 pt Haarlinien')],
         note='Echo-Rot und Ampel-Rot liegen nah beieinander, und in der Mittagssonne ist ein dunkler Bildschirm schwerer zu lesen.'),
 gd_card('schein', 'Erlaubnisschein', 'hell · Guilloché-Wellen · Formularlinien · Ecken 2 px',
         'Wie ein amtlicher Fischereischein: blassgraues Papier mit feinem Wellenmuster, Formularlinien und Stempelviolett für alles Bedienbare. Wirkt verlässlich, aber etwas förmlich.',
         [('Grund', '#EDEDF0 + Wellenmuster'), ('Tusche', '#111111'), ('Akzent', '#6A2C91 Stempelviolett'), ('Titel, Zahlen', 'Zilla Slab 700'), ('Text', 'Public Sans'), ('Ecken', '2 pt'), ('Linien', '1,5 pt')]),
 gd_card('pose', 'Posenrot', 'reines Weiß · 0-px-Ecken · breite Titel',
         'Weiß und Schwarz wie ein Schaltplan, Posen-Signalorange nur auf dem Fang-Knopf (mit schwarzer Schrift), sehr breite Titel. Laut und klar.',
         [('Grund', '#FFFFFF · dunkel #000000'), ('Tusche', '#000000'), ('Akzent', '#FF5A1F, Schrift schwarz'), ('Titel, Zahlen', 'Anybody, breit, 800'), ('Text', 'Inter Tight'), ('Ecken', '0 pt'), ('Linien', '2 pt')],
         note='Das Orange liegt nah an Ampel-Gelb und -Rot; breite Titel brauchen viel Platz.'),
 gd_card('nebel', 'Morgennebel', 'sehr hell · feine Linien · viel Weißraum · Ecken 6 px',
         'Nebelgrau und Graphit mit viel Luft, feinen Linien und einer weichen Serifenschrift; Rotfeder-Karmin nur sparsam für den Fang-Knopf. Ruhig und edel.',
         [('Grund', '#E9ECEE · dunkel #15181A'), ('Graphit', '#23282C'), ('Akzent', '#B3263E Rotfeder-Karmin'), ('Titel', 'Young Serif'), ('Text, Zahlen', 'Figtree'), ('Ecken', '6 pt'), ('Linien', '1 pt')],
         note='Karmin liegt nah am Ampel-Rot, feine Linien sind in praller Sonne schwächer.'),
]

out = []
out.append('<!doctype html>\n<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">\n<title>Fangbuch Entwürfe v3</title>\n')
out.append('<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n<link rel="stylesheet" href="%s">\n' % FONTS.replace('&', '&amp;'))
out.append('<style>' + v2css + CSS + '</style>\n<style id="phvars"></style>\n</head><body>' + v2defs + DEFS + '\n<div class="wrap">\n')
out.append('<h1>Fangbuch Entwürfe · v3 „Kein KI-Look“</h1>\n')
out.append('<p class="lead">Erst ein Grunddesign wählen, dann je Bildschirm eine Variante. Ein Klick auf ein Grunddesign färbt alle eigenen Handy-Ansichten um; die Nachzeichnung des Marktführers bleibt immer in seinem Aussehen. Alle Namen, Fänge und Zahlen sind Beispiele aus Bayern (Regeln laut AVBayFiG, Stand 28.11.2026).</p>\n')
out.append('<p class="marks"><span class="bx e">Empfehlung</span> ist unser Vorschlag (je Bildschirm genau einer), <span class="bx m">Marktführer · Nachzeichnung</span> zeigt nur zum Vergleich, wie Fishbrain es aufbaut (wird nie gebaut), <span class="bx n">Variante</span> sind weitere eigene Aufbauten. Markenzeichen in allen eigenen Entwürfen: Messbrett-Leiste, Fangliste als Tabelle, Stempel-Urteil, Schonzeit-Band.</p>\n')
out.append('<section id="grunddesign"><h2>Grunddesign wählen</h2>\n<p class="lead">Fünf Welten ohne Blau-Akzent, ohne Glas und ohne Verläufe. Grün, Gelb und Rot sind überall für die Ampel reserviert (maßig, knapp, zurücksetzen), und das Urteil steht immer auch als Wort da.</p>\n')
out.append('<div class="toolbar"><span>Handys zeigen:</span><button type="button" data-mode="system" aria-pressed="true">wie mein Gerät</button><button type="button" data-mode="light" aria-pressed="false">hell</button><button type="button" data-mode="dark" aria-pressed="false">dunkel</button></div>\n')
out.append('<div class="gds">' + ''.join(CARDS) + '</div></section>\n')

for sid, title, vs in SECTIONS:
    out.append('<section id="s-%s"><div class="scr-h"><h2>%s</h2><span class="hint">5 Varianten, waagerecht wischen</span></div><div class="vrow">' % (sid, title))
    out.append(fishbrain_article('s-' + sid))
    for i, (fn, t, diff, emp, chk) in enumerate(vs, 2):
        out.append(art(i, t, diff, fn(), emp, chk))
    out.append('</div></section>\n')

out.append('<footer>Grundsätze in allen eigenen Varianten: kein Konto, keine Gemeinschaft, keine Spot-Karte, kein Standort; das Urteil rechnet das iPhone aus der geprüften Tabelle, immer „ohne Gewähr“. Fishbrain-Nachzeichnungen unverändert aus v2 (nach LEITBILD.md, teils vermutet). Schriften: Google Fonts (frei, werden in die App eingebunden). Stand 14.12.2026.</footer>\n</div>\n')
js = '''<script>
(function(){
var GD=%s, cur='tusche', mode='system', mq=window.matchMedia('(prefers-color-scheme: dark)');
try{var s=localStorage.getItem('fb3-gd'); if(s&&GD[s])cur=s; var m=localStorage.getItem('fb3-mode'); if(m)mode=m;}catch(e){}
function dark(){return mode==='dark'||(mode==='system'&&mq.matches);}
function apply(){
  var k=dark()?'dark':'light', css='.ph.k{'+GD[cur][k]+'}';
  Object.keys(GD).forEach(function(id){css+='.gq[data-gq="'+id+'"]{'+GD[id][k]+'}';});
  document.getElementById('phvars').textContent=css;
  document.querySelectorAll('.gd').forEach(function(b){b.setAttribute('aria-pressed',b.dataset.gd===cur?'true':'false');});
  document.querySelectorAll('[data-mode]').forEach(function(b){b.setAttribute('aria-pressed',b.dataset.mode===mode?'true':'false');});
  document.documentElement.setAttribute('data-gd',cur);
  if(mode!=='system')document.documentElement.setAttribute('data-theme',mode);else document.documentElement.removeAttribute('data-theme');
}
document.querySelectorAll('.gd').forEach(function(b){b.addEventListener('click',function(){cur=b.dataset.gd;try{localStorage.setItem('fb3-gd',cur);}catch(e){}apply();});});
document.querySelectorAll('[data-mode]').forEach(function(b){b.addEventListener('click',function(){mode=b.dataset.mode;try{localStorage.setItem('fb3-mode',mode);}catch(e){}apply();});});
if(mq.addEventListener)mq.addEventListener('change',apply);
apply();
})();
</script>
</body></html>
''' % json.dumps(GD, ensure_ascii=False)
out.append(js)
open(BASE + 'auswahl-v3.html', 'w', encoding='utf-8').write(''.join(out))
print('ok', len(''.join(out)))
