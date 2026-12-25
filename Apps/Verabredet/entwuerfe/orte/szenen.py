import random, math, os
W,H=1200,660
P={
'day':dict(sky='#BFDDDA',sky2='#F6F1E1',far='#C6D9D1',mid='#93B7AB',near='#5B8C7C',ground='#E9DFC9',ground2='#DBCDB0',wall='#F5EBDA',wall2='#E7D6BA',dark='#2C4841',light='#FFF7E2',warm='#D67A55',warm2='#E8B565',lit='#CFE3DE',glow=0.0,line='#C9B892',wood='#B98457',sun='#FFF9E6'),
'dusk':dict(sky='#E9A07F',sky2='#FBE2BF',far='#DDAA8E',mid='#AE7A72',near='#6B5665',ground='#CC987F',ground2='#B98069',wall='#F0C9A6',wall2='#DDAA86',dark='#43314A',light='#FFE9B8',warm='#BF5440',warm2='#EDB25C',lit='#FFDF9C',glow=.35,line='#C28C70',wood='#8E5746',sun='#FFF0CF'),
'night':dict(sky='#142338',sky2='#40546F',far='#304360',mid='#263750',near='#1B2A40',ground='#33425A',ground2='#29374D',wall='#40506B',wall2='#34435C',dark='#0F1A2A',light='#FFE3A6',warm='#B96C4F',warm2='#E2A851',lit='#FFD98E',glow=.75,line='#4C5E7B',wood='#7A5344',sun='#F4EBD0'),
}
R=lambda x,y,w,h,f,r=0,o=1:f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" fill="{f}" opacity="{o}"/>'
C=lambda x,y,r,f,o=1:f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{f}" opacity="{o}"/>'
E=lambda x,y,a,b,f,o=1:f'<ellipse cx="{x}" cy="{y}" rx="{a}" ry="{b}" fill="{f}" opacity="{o}"/>'
D=lambda d,f,o=1:f'<path d="{d}" fill="{f}" opacity="{o}"/>'
S=lambda d,c,w=3,o=1:f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" opacity="{o}"/>'
def glow(x,y,r,p,k=1): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#gl)" opacity="{p["glow"]*k:.2f}"/>' if p['glow'] else ''
def sky(p,t,disc=True):
    s=R(0,0,W,H,'url(#sky)')
    if disc and t=='day': s+=C(985,150,46,p['sun'],.9)
    if disc and t=='dusk': s+=C(930,330,62,p['sun'],.85)
    if t=='night':
        s+=C(1010,120,34,p['sun'],.95) if disc else ''
        rnd=random.Random(4)
        for _ in range(34): s+=C(rnd.randint(20,1180),rnd.randint(16,300),rnd.choice([1.4,2,2.4]),'#FFFFFF',rnd.choice([.35,.5,.7]))
    return s
def house(x,w,h,base,f,p,t,roof='flat',rnd=None,win=True):
    y=base-h; s=''
    if roof=='gable': s+=D(f'M{x-6},{y} L{x+w/2},{y-w*.42} L{x+w+6},{y} Z',p['near'] if t!='night' else p['dark'])
    if roof=='mans': s+=D(f'M{x},{y} L{x+12},{y-34} L{x+w-12},{y-34} L{x+w},{y} Z',p['near'] if t!='night' else p['dark'])
    s+=R(x,y,w,h,f)
    if win:
        n=max(2,int(w//44)); gw=w/n
        for r in range(int((h-30)//56)):
            for c in range(n):
                on=rnd.random()<(.0 if t=='day' else .5)
                s+=R(x+gw*c+gw/2-9,y+22+r*56,18,30,p['lit'] if on else (p['mid'] if t!='day' else p['far']),2,1 if on else .75)
    return s
def row(p,t,base,seed=1,hmin=150,hmax=250,x0=-20,x1=1230):
    rnd=random.Random(seed); s='';x=x0
    while x<x1:
        w=rnd.choice([110,130,150,170]); h=rnd.randint(hmin,hmax)
        s+=house(x,w,h,base,rnd.choice([p['far'],p['wall2'],p['wall']]) if t!='night' else rnd.choice([p['far'],p['mid']]),p,t,rnd.choice(['flat','gable','mans']),rnd); x+=w+4
    return s
def tree(x,b,r,p,f=None,trunk=None,h=None):
    h=h or r*2.1; f=f or p['near']; tr=trunk or p['dark']
    return S(f'M{x},{b} L{x},{b-h} M{x},{b-h*.62} L{x+r*.4},{b-h*.92} M{x},{b-h*.5} L{x-r*.38},{b-h*.8}',tr,max(4,r*.09))+C(x,b-h-r*.25,r,f)+C(x-r*.62,b-h+r*.12,r*.66,f)+C(x+r*.62,b-h+r*.1,r*.7,f)+C(x-r*.25,b-h-r*.55,r*.52,'#FFFFFF',.07)
def lamp(x,b,p,h=230):
    return S(f'M{x},{b} L{x},{b-h}',p['dark'],7)+R(x-14,b-10,28,10,p['dark'],3)+glow(x,b-h-18,150,p)+D(f'M{x-20},{b-h-36} L{x+20},{b-h-36} L{x+13},{b-h} L{x-13},{b-h} Z',p['lit'] if p['glow'] else p['light'])+D(f'M{x-24},{b-h-36} L{x},{b-h-56} L{x+24},{b-h-36} Z',p['dark'])
def lights(pts,p):
    s='';
    for (x0,y0,x1,y1,sag) in pts:
        s+=S(f'M{x0},{y0} Q{(x0+x1)/2},{(y0+y1)/2+sag*2} {x1},{y1}',p['dark'],2.5,.7)
        for i in range(1,8):
            t=i/8; x=(1-t)**2*x0+2*t*(1-t)*(x0+x1)/2+t*t*x1; y=(1-t)**2*y0+2*t*(1-t)*((y0+y1)/2+sag*2)+t*t*y1
            s+=glow(x,y+9,34,p,.9)+C(x,y+9,6.5,p['lit'] if p['glow'] else p['warm2'])
    return s
def awning(x,y,w,h,c1,c2,n):
    s='';g=w/n
    for i in range(n):
        f=c1 if i%2==0 else c2
        s+=D(f'M{x+14+(w-28)/n*i:.1f},{y} L{x+14+(w-28)/n*(i+1):.1f},{y} L{x+g*(i+1):.1f},{y+h} a{g/2:.1f},{g/2*.7:.1f} 0 0 1 {-g:.1f},0 Z',f)
    return s
def ground(p,y=540): return R(0,y,W,H-y,p['ground'])+R(0,y,W,5,p['ground2'])
def table(x,b,p,cup=True):
    s=E(x,b+4,56,8,p['dark'],.18)+S(f'M{x},{b} L{x},{b-92}',p['dark'],7)+S(f'M{x-28},{b+2} L{x},{b-14} L{x+28},{b+2}',p['dark'],6)+R(x-60,b-100,120,10,p['dark'],5)
    if cup:
        for cx in (x-28,x+26): s+=D(f'M{cx-13},{b-122} h26 q0,22 -13,22 q-13,0 -13,-22 Z',p['light'])+S(f'M{cx+12},{b-118} q12,1 5,12',p['light'],4)+S(f'M{cx-3},{b-130} q-6,-9 0,-16 q5,-8 0,-15',p['light'],3,.6)
    return s
def chair(x,b,p,m=1): return S(f'M{x},{b} L{x+4*m},{b-54} L{x+46*m},{b-54} L{x+50*m},{b} M{x+4*m},{b-54} L{x-8*m},{b-118}',p['dark'],6)+D(f'M{x-14*m},{b-122} q{8*m},-8 {14*m},0 l{4*m},36 h{-10*m} Z',p['warm'])
def cafe(p,t):
    s=sky(p,t,False)+row(p,t,540,7,170,300,-30,470)+'<g transform="translate(150 0)">'
    s+=R(290,90,930,450,p['wall'])+R(290,90,930,12,p['wall2'])
    for i,x in enumerate((350,560,770,980)): s+=R(x,125,86,92,p['lit'] if t=='night' and i in(1,2) else p['mid'],4,.9)+R(x+40,125,6,92,p['wall'])+R(x-8,217,102,8,p['wall2'],2)
    s+=R(330,300,560,240,p['dark'],6)
    s+=R(346,316,176,196,p['lit'],3)+R(534,316,170,224,p['lit'],3,.92)+R(716,316,158,196,p['lit'],3)
    # innen: Pendelleuchten, Regal
    for x in (400,466,790): s+=S(f'M{x},316 L{x},352',p['dark'],3)+D(f'M{x-18},370 q18,-34 36,0 Z',p['warm'])+C(x,372,5,p['light'])
    s+=R(728,420,134,5,p['wood'])+R(728,462,134,5,p['wood'])
    for i,x in enumerate(range(738,850,17)): s+=R(x,401,10,19,[p['warm'],p['near'],p['warm2']][i%3],2)+R(x+2,444,10,18,[p['near'],p['warm2'],p['warm']][i%3],2)
    s+=S('M619,320 L619,540',p['dark'],6)+C(604,436,5,p['dark'])+C(634,436,5,p['dark'])
    s+=awning(312,262,596,62,p['warm'],p['light'],14)
    s+=R(930,300,230,240,p['wall2'],4)+R(946,316,198,160,p['mid'],3,.9)+R(1040,316,8,160,p['wall2'])
    s+=S('M930,236 L930,262',p['dark'],4)+C(930,246,30,p['dark'])+D('M915,238 h26 q0,22 -13,22 q-13,0 -13,-22 Z',p['light'])
    s+=glow(620,420,330,p,.7)+'</g>'+ground(p)
    s+=table(890,606,p)+chair(806,606,p)+chair(980,606,p,-1)
    for x in (1120,): s+=R(x-34,488,68,60,p['wood'],6)+C(x,452,46,p['near'])+C(x-30,470,30,p['near'])+C(x+32,468,32,p['near'])
    return s
def market(p,t):
    s=sky(p,t)+row(p,t,540,3,200,320)
    s+=lights([(-20,236,470,196,14),(470,196,860,120,30),(860,120,1230,150,30)],p)+ground(p,530)
    for x,w,c in ((60,300,p['near']),(760,330,p['warm'])):
        s+=S(f'M{x+12},290 L{x+12},550 M{x+w-12},290 L{x+w-12},550',p['dark'],7)
        s+=R(x+14,310,w-28,140,p['dark'],0,.28)+awning(x-14,234,w+28,72,c,p['light'],9)
        s+=glow(x+w/2,350,170,p,.8)+R(x,446,w,116,p['wood'],4)+R(x,446,w,12,p['light'],3)
        for i in range(1,4): s+=R(x+w/4*i-1.5,460,3,100,p['dark'],0,.2)
    # links: Bilderrahmen, Lampe, Vase
    s+=R(92,372,66,74,p['warm2'],2)+R(102,382,46,54,p['light'])+C(125,404,12,p['warm'])
    s+=S('M206,446 L206,404',p['dark'],5)+D('M180,406 L192,366 L220,366 L232,406 Z',p['light'])
    s+=D('M268,446 q-22,-28 0,-50 q-4,-12 -2,-18 h22 q2,6 -2,18 q22,22 0,50 Z',p['warm'])
    # rechts: Kamera, Bücher, Teekanne
    s+=R(796,404,66,42,p['dark'],6)+R(812,394,26,12,p['dark'],3)+C(829,425,15,p['light'])+C(829,425,8,p['near'])
    for i,(h,c) in enumerate(((58,'near'),(48,'warm2'),(64,'light'),(52,'mid'),(60,'warm2'))): s+=R(896+i*17,446-h,14,h,p[c],2)
    s+=D('M1000,446 q-22,-44 24,-46 q46,2 24,46 Z',p['light'])+S('M1046,422 q22,-2 18,-20 M1002,424 q-20,-2 -14,16',p['light'],6)+C(1024,396,6,p['light'])
    s+=R(1112,500,64,60,p['wood'],4)+C(1130,498,15,p['warm'])+C(1156,496,16,p['warm2'])+C(1143,482,14,p['warm'])
    return s
def museum(p,t):
    s=R(0,0,W,H,p['wall'])+R(0,0,W,H,'url(#room)')
    # Fenster links zeigt den Himmel
    s+=R(0,528,W,10,p['wall2'])
    def frame(x,y,w,h,inner,b=14): return R(x+8,y+12,w,h,p['dark'],3,.16)+R(x,y,w,h,p['warm2'],3)+R(x+b*.45,y+b*.45,w-b*.9,h-b*.9,p['wood'],2)+f'<svg x="{x+b}" y="{y+b}" width="{w-2*b}" height="{h-2*b}" viewBox="0 0 {w-2*b} {h-2*b}">{inner}</svg>'
    # Winterlandschaft (eigene, nur Anklang an alte Meister)
    w,h=392,212
    land=R(0,0,w,h,'#BFD0C6')+D(f'M0,80 L70,40 L120,74 L190,30 L260,84 L330,52 L{w},86 V{h} H0 Z','#8FA79C')+D(f'M0,120 Q120,84 230,126 T{w},118 V{h} H0 Z','#EDEBDD')+E(268,166,96,24,'#A9C3BE')
    for x,yy in((40,150),(74,130),(120,158),(170,118)): land+=S(f'M{x},{yy} V{yy-54} M{x},{yy-30} l12,-18 M{x},{yy-24} l-11,-16','#4A4038',4)
    for x,yy in((238,168),(262,162),(290,172),(310,160)): land+=C(x,yy-14,4,'#7A3B2A')+R(x-3,yy-11,6,12,'#3A3330',2)
    land+=D('M318,118 v-28 l20,-16 l20,16 v28 Z','#A65A3C')+D('M312,92 l26,-22 l26,22 Z','#F4F1E6')
    s+=frame(450,104,420,240,land)
    por=R(0,0,150,190,'#5B4A3A')+C(75,74,30,'#E2B892')+D('M20,190 q0,-80 55,-80 q55,0 55,80 Z','#8A3B2C')+D('M42,70 q4,-46 34,-44 q32,0 32,44 q-14,-22 -34,-22 q-20,0 -32,22 Z','#33261E')
    s+=frame(940,124,176,214,por,13)
    ab=R(0,0,170,130,'#E8D9B8')+C(56,60,30,'#C4553B')+C(108,72,34,'#2F6F73',.9)+R(0,104,170,26,'#3B3A48')
    s+=frame(150,238,198,158,ab,14)
    for x in(660,1028): s+=f'<path d="M{x-10},40 L{x+10},40 L{x+170},420 L{x-170},420 Z" fill="{p["light"]}" opacity="{.10+p["glow"]*.12:.2f}"/>'+R(x-14,30,28,12,p['dark'],4)
    s+=R(0,538,W,122,p['wood'])
    for i in range(-3,16): s+=S(f'M{600+(i-6)*70},538 L{600+(i-6)*150},660',p['dark'],2,.18)
    s+=R(0,538,W,122,'url(#floor)')
    s+=R(880,556,240,18,p['dark'],6)+R(900,574,12,40,p['dark'],3)+R(1088,574,12,40,p['dark'],3)
    s+=S('M170,612 V520 M330,612 V520',p['warm2'],7)+S('M170,526 Q250,566 330,526',p['warm'],7)+C(170,516,8,p['warm2'])+C(330,516,8,p['warm2'])
    return s
def park(p,t):
    s=sky(p,t)+D('M0,430 Q200,370 420,410 T820,392 T1200,420 V560 H0 Z',p['far'])
    if t!='day': s+=''
    s+=D('M0,470 Q300,420 600,450 T1200,452 V600 H0 Z',p['mid'])
    for x,r in((90,46),(210,38),(1010,40),(1120,48)): s+=tree(x,492,r,p,p['mid'] if t=='night' else p['far'],p['near'])
    s+=R(0,490,W,170,p['near'])+D('M560,470 L640,470 Q760,560 1010,660 H190 Q440,560 560,470 Z',p['ground'])
    for x,b,r in((465,512,50),(735,512,50),(355,546,74),(845,546,74),(170,610,116),(1050,610,116)):
        s+=E(x,b+4,r*.7,8,p['dark'],.2)+tree(x,b,r,p,{'day':['#6E9E77','#86AD6C','#D9A24C'],'dusk':['#C9743F','#B4573A','#D99A45'],'night':['#24405A','#2B4A60','#23384F']}[t][(x//7)%3])
    s+=lamp(930,560,p,190) if t!='day' else ''
    rnd=random.Random(5)
    for _ in range(24): s+=E(rnd.randint(240,960),rnd.randint(560,645),7,3,p['warm2'] if t!='night' else p['near'],.8)
    # Bank
    s+=S('M300,612 V570 M400,612 V570',p['dark'],6)+R(286,562,128,9,p['wood'],3)+R(286,530,128,9,p['wood'],3)+R(286,545,128,9,p['wood'],3)
    return s
def reading(p,t):
    s=R(0,0,W,H,p['wall'])+R(0,0,W,H,'url(#room)')
    rnd=random.Random(11); cols=[p['warm'],p['warm2'],p['near'],p['mid'],p['light'],p['dark'],'#8A4A5E','#3E6E8A']
    x0=486
    s+=R(x0-16,40,W-x0+40,510,p['wood'])+R(x0-16,40,W,510,p['dark'],0,.25)
    for c in range(4):
        cx=x0+c*198
        for r in range(5):
            y=54+r*98; s+=R(cx,y,184,86,p['dark'],2,.55); x=cx+4
            while x<cx+172:
                w=rnd.choice([10,12,14,17,20]); h=rnd.randint(48,76)
                if rnd.random()<.07: x+=22; continue
                if x+w>cx+182: break
                s+=R(x,y+86-h,w,h,rnd.choice(cols),1.5)+(R(x+2,y+86-h+10,w-4,3,p['light'],0,.55) if rnd.random()<.5 else ''); x+=w+1.5
    s+=glow(620,300,360,p,.55)
    # Fenster links
    s+=R(70,250,190,240,p['wall2'],95)+R(84,264,162,226,'url(#sky)',81)+S('M165,268 V490 M84,390 H246',p['wall2'],7)+R(56,488,218,14,p['wall2'],3)
    s+=R(0,546,W,114,p['ground2'])+E(560,612,360,34,p['warm'],.55)+E(560,612,320,27,p['ground'],.45)
    # Stehlampe
    s+=S('M352,604 V330',p['dark'],6)+E(352,606,34,7,p['dark'])+glow(352,330,230,p,1.2)+D('M306,338 L326,270 H378 L398,338 Z',p['lit'] if p['glow'] else p['warm2'])
    # Lesepult mit Buch und Glas
    s+=R(842,470,14,134,p['dark'],3)+R(810,600,78,10,p['dark'],4)+D('M786,452 L912,452 L900,476 L798,476 Z',p['wood'])+D('M800,450 q26,-20 49,-4 q24,-16 50,4 l-4,-22 q-22,-16 -46,0 q-24,-16 -45,0 Z',p['light'])
    # Sessel
    s+=D('M990,600 V498 q0,-52 58,-52 q60,0 60,52 V600 Z',p['near'])+D('M966,602 V530 q0,-22 22,-22 q22,0 22,22 v24 h78 v-24 q0,-22 22,-22 q22,0 22,22 V602 Z',p['mid'])+R(980,600,12,16,p['dark'])+R(1106,600,12,16,p['dark'])
    return s
def ice(p,t):
    s=sky(p,t)
    f=p['mid'] if t!='night' else '#3A4F6E';b=470
    # Rathaus-Anmutung: Mittelturm, zwei Seitentürme, Spitzbögen
    s+=row(p,t,b,9,110,170)
    s+='<g transform="translate(150 0)">'+R(320,270,560,200,f)
    def tower(x,w,h,sp): return R(x,b-h,w,h,f)+D(f'M{x-6},{b-h} L{x+w/2},{b-h-sp} L{x+w+6},{b-h} Z',p['near'])+S(f'M{x+w/2},{b-h-sp} v-22',p['near'],4)
    s+=tower(372,58,250,80)+tower(770,58,250,80)+tower(556,88,300,120)
    s+=C(600,220,24,p['light'])+S('M600,220 V204 M600,220 L611,226',p['dark'],4)
    for x in range(396,820,45):
        if 540<x<660: continue
        s+=D(f'M{x-11},{400} v-46 q0,-22 11,-30 q11,8 11,30 v46 Z',p['lit'] if t!='day' else p['far'])
    s+=D('M572,470 v-96 q0,-34 28,-46 q28,12 28,46 v96 Z',p['lit'] if t!='day' else p['far'])
    s+='</g>'+lights([(-20,250,330,300,30),(1030,300,1230,240,20)],p)
    s+=R(0,b,W,190,{'day':'#F3F6F1','dusk':'#F3CDB4','night':'#4A5E7B'}[t])
    ic={'day':'#CFE4E4','dusk':'#E9B7A4','night':'#6E86A6'}[t]
    s+=E(600,585,640,92,{'day':'#DCE6DF','dusk':'#D99F8C','night':'#3C4E69'}[t])+E(600,582,618,82,ic)
    for d in('M130,590 Q360,540 520,604 T900,560','M260,628 Q520,560 760,630 T1080,580','M420,540 q90,46 210,10'): s+=S(d,'#FFFFFF',3.5,.6)
    for x in list(range(20,1200,76)): s+=S(f'M{x},500 V470',p['dark'],5)
    s+=S('M-10,474 H1210',p['dark'],6)
    rnd=random.Random(8)
    for _ in range(46): s+=C(rnd.randint(10,1190),rnd.randint(150,560),rnd.choice([2.5,3.5,4.5]),'#FFFFFF',.8)
    for x,b2,r in((90,560,60),(1110,560,64)):
        g={'day':'#4E7F70','dusk':'#5E5063','night':'#1D3346'}[t]
        for i in range(3): s+=D(f'M{x-r*(.55+.22*i)},{b2-r*(2-.72*i)+ r*.55:.0f} L{x},{b2-r*(3.1-.72*i):.0f} L{x+r*(.55+.22*i)},{b2-r*(2-.72*i)+r*.55:.0f} Z',g)
        s+=D(f'M{x-20},{b2-r*2.55:.0f} L{x},{b2-r*3.1:.0f} L{x+20},{b2-r*2.55:.0f} Z','#FFFFFF',.8)+R(x-7,b2-10,14,18,p['dark'])
    return s
def water(p,t):
    s=sky(p,t)+row(p,t,430,21,130,240)
    s+=R(0,430,W,14,p['wall2'])+R(0,444,W,130,p['mid'])
    wa={'day':'#9CC4C2','dusk':'#D79A84','night':'#243A56'}[t]
    s+=R(0,448,W,126,wa)
    rnd=random.Random(3)
    for _ in range(26):
        x=rnd.randint(0,1150);w=rnd.randint(30,120); s+=R(x,rnd.randint(458,560),w,4,p['lit'] if t!='day' else '#FFFFFF',2,.5)
    # Bogenbrücke
    s+=D('M-20,470 V392 Q260,300 560,392 L560,410 Q520,470 520,520 H440 Q420,410 270,404 Q120,410 100,520 H-20 Z',p['wall'] if t!='night' else p['far'])
    s+=S('M-20,372 Q260,280 560,372',p['dark'],5)
    for i in range(0,14):
        x=-10+i*43; y=392-92*(1-((x-270)/290)**2)*.5 if x<560 else 392
        s+=S(f'M{x},{y+2:.0f} v-22',p['dark'],3.5)
    # Boot
    s+=D('M800,486 H1010 L980,522 H830 Z',p['warm'])+R(860,456,84,30,p['light'],4)+R(872,464,18,14,p['near'],2)+R(902,464,18,14,p['near'],2)+R(800,484,210,6,p['light'])
    s+=R(0,560,W,100,p['ground'])+R(0,560,W,9,p['ground2'])
    for x in range(30,1200,120): s+=S(f'M{x},600 h70',p['ground2'],4,.7)
    s+=lamp(1080,600,p,250)+S('M190,604 V548 M190,560 q70,28 140,0 M330,604 V548',p['dark'],6)+C(190,544,9,p['dark'])+C(330,544,9,p['dark'])
    return s
def dinner(p,t):
    s=R(0,0,W,H,p['wall'])+R(0,0,W,H,'url(#room)')
    s+=R(0,430,W,130,p['warm'],0,.30)+R(0,424,W,8,p['wood'])
    # großes Fenster rechts mit Stadt
    s+=R(440,90,690,290,p['dark'],8)+f'<svg x="454" y="104" width="662" height="262" viewBox="250 180 662 262">{sky(p,t)}{row(p,t,470,31,90,190)}</svg>'
    s+=R(668,90,10,290,p['dark'])+R(892,90,10,290,p['dark'])
    for x in(560,785,1010):
        s+=S(f'M{x},0 V{150}',p['dark'],4)+glow(x,196,200,p,.9)+D(f'M{x-52},196 q6,-52 52,-52 q46,0 52,52 Z',p['near'])+E(x,196,52,7,p['light'])
    s+=R(0,560,W,100,p['wood'])+R(0,560,W,100,'url(#floor)')
    # gedeckter Tisch
    x,b=860,612
    s+=E(x,b+4,110,10,p['dark'],.25)+R(x-8,b-90,16,92,p['dark'])+D(f'M{x-120},{b-112} H{x+120} L{x+104},{b-44} Q{x+52},{b-62} {x},{b-44} Q{x-52},{b-62} {x-104},{b-44} Z',p['light'])
    for gx in(x-62,x+62): s+=S(f'M{gx},{b-114} v-26',p['mid'],4)+D(f'M{gx-15},{b-176} h30 q2,38 -15,38 q-17,0 -15,-38 Z',p['mid'],.55)+D(f'M{gx-15},{b-162} h30 q-2,24 -15,24 q-13,0 -15,-24 Z','#8E2F3C')
    s+=R(x-7,b-152,14,40,p['warm2'],2)+glow(x,b-166,110,p,1)+D(f'M{x},{b-180} q11,16 0,24 q-11,-8 0,-24 Z','#FFB347')
    s+=chair(x-180,b,p)+chair(x+180,b,p,-1)
    s+=R(120,498,80,66,p['dark'],6)+D('M160,500 q-70,-60 -50,-130 q44,40 50,130 q6,-100 56,-140 q14,80 -56,140 q-10,-90 -4,-170 q34,70 4,170 Z',p['near'])
    return s
def stage(p,t):
    s=sky(p,t,False)+row(p,t,540,13,190,300)
    s+='<g transform="translate(130 0)">'+R(300,130,640,410,p['wall'])+R(280,112,680,24,p['wall2'])+D('M300,112 L620,30 L940,112 Z',p['wall'])+D('M372,102 L620,44 L868,102 Z',p['wall2'])+C(620,82,16,p['warm2'])
    for x in(340,440,768,868): s+=R(x-4,150,44,14,p['wall2'],3)+R(x,164,36,356,p['light'],2)+R(x+24,164,12,356,p['wall2'],0,.8)+R(x-6,520,48,20,p['wall2'],3)
    s+=R(496,250,250,290,p['dark'],4)
    s+=D('M506,540 V262 H736 V540 Z',p['lit'])+D('M506,262 h70 q-6,150 -58,278 h-12 Z',p['warm'])+D('M736,262 h-70 q6,150 58,278 h12 Z',p['warm'])+R(506,262,230,22,p['warm'])
    s+=S('M530,284 q-2,120 -14,250 M552,284 q-4,130 -26,240 M712,284 q2,120 14,250 M690,284 q4,130 26,240',p['dark'],3,.25)
    s+=glow(620,420,320,p,1)
    s+=R(470,176,300,54,p['dark'],8)
    for i in range(12): s+=C(488+i*24,184,4.5,p['lit'])+C(488+i*24,222,4.5,p['lit'])
    s+=R(492,196,256,14,p['warm2'],4)
    s+='</g>'+ground(p,540)+D('M650,540 H850 L890,660 H530 Z',p['warm'],.85)
    s+=lamp(1120,590,p,230)
    for x,c in((150,p['warm']),(222,p['near'])): s+=R(x,400,58,150,p['dark'],4)+R(x+6,406,46,112,p['light'],2)+C(x+29,446,15,c)+R(x+13,478,32,5,c)+R(x+13,490,24,5,p['mid'])
    return s
def street(p,t):
    s=sky(p,t)+row(p,t,530,41,190,330)+ground(p,530)
    s+=R(0,612,W,48,p['ground2'])
    s+=tree(210,580,84,p,{'day':'#6E9E77','dusk':'#C9743F','night':'#24405A'}[t])+lamp(910,590,p,270)
    s+=S('M980,604 V560 M1110,604 V560',p['dark'],6)+R(962,552,166,9,p['wood'],3)+R(962,518,166,9,p['wood'],3)+R(962,534,166,9,p['wood'],3)
    # Fahrrad
    s+=S('M330,556 m-34,0 a34,34 0 1 0 68,0 a34,34 0 1 0 -68,0 M450,556 m-34,0 a34,34 0 1 0 68,0 a34,34 0 1 0 -68,0',p['dark'],5)+S('M330,556 L362,500 L430,500 L388,556 Z M362,500 L388,556 M352,492 h22 M430,500 L450,556 M430,500 l-4,-20 h18',p['warm'],6)
    return s
SC=dict(cafe=cafe,market=market,museum=museum,park=park,reading=reading,ice=ice,water=water,dinner=dinner,stage=stage,street=street)
def svg(name,t):
    p=P[t]
    defs=f'''<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{p['sky']}"/><stop offset=".8" stop-color="{p['sky2']}"/></linearGradient>
<radialGradient id="gl"><stop offset="0" stop-color="#FFD27A" stop-opacity=".95"/><stop offset=".35" stop-color="#FFC765" stop-opacity=".4"/><stop offset="1" stop-color="#FFC765" stop-opacity="0"/></radialGradient>
<linearGradient id="room" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{p['dark']}" stop-opacity=".12"/><stop offset=".6" stop-color="{p['light']}" stop-opacity=".12"/></linearGradient>
<linearGradient id="floor" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{p['light']}" stop-opacity=".22"/><stop offset="1" stop-color="{p['dark']}" stop-opacity=".22"/></linearGradient>
<filter id="gr"><feTurbulence type="fractalNoise" baseFrequency=".85" numOctaves="2" seed="3"/><feColorMatrix values="0 0 0 0 .5  0 0 0 0 .5  0 0 0 0 .5  0 0 0 .55 0"/></filter></defs>'''
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{defs}{SC[name](p,t)}<rect width="{W}" height="{H}" filter="url(#gr)" opacity=".16" style="mix-blend-mode:soft-light"/></svg>'
if __name__=='__main__':
    for n in SC:
        for t in P: open(f'szenen/{n}-{t}.svg','w').write(svg(n,t))
