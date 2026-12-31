import pathlib
A=pathlib.Path('/tmp/ez/entwuerfe19/Formwerk/bau.py').read_text().split('def a(se):')[0].replace('pathlib.Path(__file__).parent','pathlib.Path("/tmp/ez/entwuerfe21/Formwerk")')
exec(A)
def page(n,se,top,bot,fade0,wide):
  P=curve(sh=.0078) if wide else NOW
  w,h=(375,667) if se else (420,912)
  hs=28 if se else 34; ht=24 if se else 66
  T=ht+(hs+6)*2+(30 if se else 34)
  tabh=50 if se else 84; bar=70 if se else 72
  low=h-tabh-bar; disc=34; tr=52; note=40 if not wide or se else 20; row=46 if wide else 0
  B=low-disc-8-tr-8-note-row-(8 if se else 16)
  H=B-T; S=H/(bot-top); ax=w/2; cy=T-top*S
  M=lambda p:(ax+p[0]*S,cy+p[1]*S)
  new=[M(p) for p in P]; f=[M(p) for p in FIRST]
  gap=''
  if wide:
    rr=rows(.16,.34)
    for r in(0,1):
      o=[M((edge(FIRST,y,r,1),y)) for y in rr];q=[M((edge(P,y,r,1),y)) for y in rr]
      gap+=f'<path d="{pth(o+q[::-1],1)}" fill="#3D3DF5"/>'
    gap+=f'<path d="{pth(f,1)}" stroke="#A4ACBB" stroke-width=1.4 />'
  y=.182;x0,y0=M((edge(P,y,1,1),y))
  neck=ax+max(abs(a-ax) for a,b in new if b<cy+.13*S and b>T)+14
  t1=['<text x={x} y={y} font-size=15 fill="#0E1116">Schultern</text>','<text x={x} y={y} font-size=17 font-weight=600 fill="#0E1116">noch unsicher</text>'] if not wide else ['<text x={x} y={y} font-size=17 font-weight=600 fill="#3D3DF5">Blau: breiter</text>']
  ly=y0-max(14,min(34,S*.05)); lab=''
  for i,t in enumerate(reversed(t1)): lab+=t.format(x=round(neck,1),y=round(ly-6-i*21,1))
  lab+=f'<path d="M{x0:.1f} {ly:.1f}V{y0:.1f}" stroke="#0E1116" stroke-width=1.5 /><circle cx={x0:.1f} cy={y0:.1f} r=4 fill="#0E1116"/>'
  svg=f'''<svg class=fig style="top:0" width={w} height={B:.0f} fill=none><defs><linearGradient id=k x1=0 y1={T} x2=0 y2={B} gradientUnits=userSpaceOnUse><stop offset=0 stop-color="{'#000' if fade0 else '#fff'}"/><stop offset=.09 stop-color="#fff"/><stop offset=.955 stop-color="#fff"/><stop offset=1 stop-color="#000"/></linearGradient><mask id=m maskUnits=userSpaceOnUse x=0 y=0 width={w} height={B}><rect y={T-3} width={w} height={H+3} fill="url(#k)"/></mask></defs><g mask="url(#m)"><path d="{pth(new,1)}" fill="#F3F5F9"/>{gap}<path d="{pth(new,1)}" stroke="#0E1116" stroke-width={max(2.2,min(3,S*.0042)):.2f} stroke-linejoin=round /></g>{lab}</svg>'''
  tit='Deine Schultern<br>sind 4&nbsp;% breiter.' if wide else ('Nächstes Foto<br>in 12&nbsp;Tagen.' if se else 'Nächstes Foto<br>in 12&nbsp;Tagen.')
  dat='Nächstes Foto: Dienstag, 12. Januar' if wide else 'Dienstag, 12. Januar'
  h1=f'<div style="position:absolute;left:24px;right:0;top:{ht}px"><h1 style="position:static;font-size:{hs}px;line-height:{hs+6}px">{tit}</h1><div class=m style="margin-top:4px">{dat}</div></div>'
  nt='Verglichen mit deinem Foto vom 18.&nbsp;November.' if wide else 'Erst das nächste passende Foto zeigt, ob sich etwas verändert hat.'
  g=4 if se else 8
  wr=f'<div class=row style="height:46px;border-bottom:1px solid #E6E9EF"><span>Taille</span><span class=row><b class=b>5 % schmaler</b>{CH}</span></div>' if wide else ''
  rest=f'''<div class=low style="top:{B+g:.0f}px"><div class=s>{nt}</div>{wr}<div class=row style="height:{tr}px;margin-top:{g}px"><div><div class=b>Training diese Woche</div><div class="m s">Schultern, Rumpf</div></div>{rings(28)}</div><div class="m f" style="margin-top:{g}px;text-wrap:wrap">Formwerk schätzt aus Fotos und ersetzt keine ärztliche Beratung.</div></div>
<div class=low style="top:{low+4}px;display:flex;gap:10px"><div class=btn style="flex:1">Einheit erledigt</div><div class=btn style="background:#F1F3F7;color:#0E1116;display:flex;align-items:center;gap:9px;padding:0 20px">{CAM}Foto</div></div>'''
  out(n,se,h1,0,svg,rest)
N=[]
for se in(0,1):
  for wide in(0,1):
    for n,t,b,fd in(('a',-.012,.549,0),('b',.083,.565,1)):
      page(n+('w' if wide else ''),se,t,b,fd,wide)
