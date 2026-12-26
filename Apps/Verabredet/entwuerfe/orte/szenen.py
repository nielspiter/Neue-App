"""Zehn Orte, drei Lichter, zwei Fassungen: „frei“ (das zweite Ding ist nur Linie) und „voll“ (zugesagt: auch das zweite hat Farbe).
Zeichenfläche 1200 x 1020, oben 220 mehr als der Kern, damit hohe Ausschnitte nie leer sind. Aufruf: python3 szenen.py <Ordner>, dann node render.js <Ordner>,
dann python3 ablegen.py <Ordner>."""
import math, random
def cr(p,closed=False,step=5):
    """Catmull-Rom durch die Punkte; doppelter Punkt = Ecke."""
    out=[];n=len(p);seg=n if closed else n-1
    g=lambda i:p[i%n] if closed else p[max(0,min(n-1,i))]
    for i in range(seg):
        a,b,c,d=g(i-1),g(i),g(i+1),g(i+2)
        L=math.dist(b,c)
        if L<.01: continue
        if a==b: a=(2*b[0]-c[0],2*b[1]-c[1]) if False else b
        k=max(2,int(L/step))
        for j in range(k):
            t=j/k;t2=t*t;t3=t2*t
            out.append(tuple(.5*(2*b[m]+(c[m]-a[m])*t+(2*a[m]-5*b[m]+4*c[m]-d[m])*t2+(3*b[m]-a[m]-3*c[m]+d[m])*t3) for m in(0,1)))
    if not closed: out.append(p[-1])
    return out
def noise(rnd,n,every=9):
    k=[rnd.uniform(-1,1) for _ in range(n//every+3)];o=[]
    for i in range(n):
        q=i/every;j=int(q);t=q-j;t=t*t*(3-2*t);o.append(k[j]*(1-t)+k[j+1]*t)
    return o
def d(pts,z=True): return 'M'+'L'.join(f'{x:.1f},{y:.1f}' for x,y in pts)+('Z' if z else '')
def seed(p): return random.Random(int(sum(x*7+y*13 for x,y in p)*10))
def B(p,c,w=8,a=.35,e=.25,o=1,wob=.8,closed=False,step=5):
    """Strich: w größte Breite, a/e Breite am Anfang/Ende (Anteil)."""
    q=cr(p,closed,step);n=len(q);r=seed(p);nw=noise(r,n);nx=noise(r,n,14)
    l=[];ri=[]
    for i,(x,y) in enumerate(q):
        x0,y0=q[max(0,i-1)];x1,y1=q[min(n-1,i+1)];dx,dy=x1-x0,y1-y0;L=math.hypot(dx,dy) or 1
        t=i/max(1,n-1);k=1 if closed else min(1,a+(1-a)*min(1,t/.3),e+(1-e)*min(1,(1-t)/.35))
        h=w/2*k*(1+.16*nw[i]);x+=nx[i]*wob*.6;y+=nx[i]*wob*.6
        l.append((x-dy/L*h,y+dx/L*h));ri.append((x+dy/L*h,y-dx/L*h))
    cap=lambda P,hh:f'<circle cx="{P[0]:.1f}" cy="{P[1]:.1f}" r="{hh:.1f}" fill="{c}"/>'
    if closed: l.append(l[0]);ri.append(ri[0])
    s=f'<path d="{d(l+ri[::-1])}" fill="{c}"/>'
    if not closed: s+=cap(q[0],w/2*a)+cap(q[-1],w/2*e)
    return s if o==1 else f'<g opacity="{o}">{s}</g>'
def F(p,c,o=1,wob=1.2,x='',step=6):
    q=cr(p,True,step);r=seed(p);n1=noise(r,len(q),12);n2=noise(r,len(q),12)
    return f'<path d="{d([(a+wob*u,b+wob*v) for (a,b),u,v in zip(q,n1,n2)])}" fill="{c}"'+(f' opacity="{o}"' if o!=1 else '')+f' {x}/>'
def blob(x,y,r,ry=None,n=9,k=.07,s=1):
    R=random.Random(s*31+int(x*3+y));ry=ry or r
    return [(x+r*(1+R.uniform(-k,k))*math.cos(i*2*math.pi/n),y+ry*(1+R.uniform(-k,k))*math.sin(i*2*math.pi/n)) for i in range(n)]
def dot(x,y,r,c,s=1): return F(blob(x,y,r,s=s),c,wob=.4,step=3)

PAL=dict(
 day=dict(bg='#DCE8F6',b2='#C9EDE1',b3='#EEF4FA',ln='#13201D',ac='#007565',hot='#FF7D66',wh='#FFFFFF',lit='#FFFFFF',dk='#13201D',ye='#F7D479'),
 dusk=dict(bg='#D3CDF4',b2='#B9B2EA',b3='#E6E2FA',ln='#13201D',ac='#007565',hot='#FF7D66',wh='#FFFFFF',lit='#FFE08A',dk='#13201D',ye='#F7D479'),
 night=dict(bg='#12353A',b2='#1D4B50',b3='#0D272C',ln='#DDEFEA',ac='#2FA68C',hot='#FF7D66',wh='#EAF5F2',lit='#FFDC7D',dk='#081B1F',ye='#FFDC7D'))
VOLL=False
def V(p,c): return p[c] if VOLL else None
O=lambda p,c,w=9:B(p,c,w,closed=True)
def rc(x,y,w,h,k=0): return [(x,y),(x,y),(x+w,y+k),(x+w,y+k),(x+w-k,y+h),(x+w-k,y+h),(x+k,y+h),(x+k,y+h)]
def pair(f,p,c,xs,w=9):
    """f(farbe|None, x) zweimal: gefüllt und als Linie"""
    return f(c,xs[0])+f(None,xs[1])
def cone(p,q): return F(q,'#3E8C82' if p['bg']=='#12353A' else '#FFFFFF',o=.5)
def armchair(p,c,x,y,m=1):
    X=lambda a:x+a*m
    body=[(X(-86),y+150),(X(-104),y+40),(X(-78),y+16),(X(-60),y+20),(X(-70),y-90),(X(-30),y-128),(X(50),y-122),(X(78),y-80),(X(66),y+20),(X(92),y+18),(X(108),y+46),(X(88),y+150)]
    s=F(body,c) if c else F(body,p['bg'])+O(body,p['ln'],9)
    k=p['ln'] if not c else p['dk']
    return s+B([(X(-60),y+22),(X(-50),y+76),(X(52),y+76),(X(66),y+20)],k,7)+B([(X(-66),y+150),(X(-72),y+190)],p['ln'],10,.8,.7)+B([(X(66),y+150),(X(74),y+190)],p['ln'],10,.8,.7)
def reading(p):
    s=F([(-20,560),(300,540),(800,552),(1230,536),(1230,1100),(-20,1100)],p['b2'])
    R=random.Random(7)
    for j,y in enumerate((270,412)):  # tief genug, dass der Zurück-Knopf der Plan-Seite darüber frei steht
        x=40
        while x<430:
            w=R.randint(20,40);h=R.randint(70,112);c=R.choice([p['ac'],p['hot'],p['wh'],p['dk'],p['ln'],None,p['ye']]);t=R.choice([0,0,0,5])
            q=[(x+t,y-h),(x+t,y-h),(x+w+t,y-h+3),(x+w+t,y-h+3),(x+w,y),(x+w,y),(x,y),(x,y)]
            s+=F(q,c) if c else O(q,p['ln'],5); x+=w+R.choice([5,7,8,24])
        s+=B([(16,y+8),(220,y+5),(458,y+9)],p['ln'],10,.8,.8)
    s+=cone(p,[(836,180),(836,180),(936,180),(936,180),(1100,560),(680,560)])
    s+=B([(886,180),(888,360),(884,560)],p['ln'],9,.9,.9)+B([(840,566),(886,556),(936,566)],p['ln'],11)+F([(842,96),(842,96),(930,96),(930,96),(958,188),(958,188),(814,188),(814,188)],p['hot'])
    s+=armchair(p,p['ac'],740,370)+armchair(p,V(p,'hot'),1040,370,-1)
    s+=F([(696,412),(696,412),(740,400),(740,400),(786,416),(786,416),(780,444),(740,430),(700,440)],p['wh'])+B([(740,402),(740,430)],p['dk'],5)
    return s
def glass(p,x,y,c,k=1):
    bowl=[(x-44*k,y-190*k),(x-44*k,y-190*k),(x+44*k,y-190*k),(x+44*k,y-190*k),(x+38*k,y-120*k),(x,y-86*k),(x-38*k,y-120*k)]
    s=''
    if c: s+=F([(x-43*k,y-158*k),(x,y-152*k),(x+43*k,y-160*k),(x+37*k,y-118*k),(x,y-88*k),(x-37*k,y-118*k)],c)
    return s+O(bowl,p['ln'],8*max(k,.75))+B([(x,y-86*k),(x+1,y-6)],p['ln'],8*max(k,.75),.9,.9)+B([(x-34*k,y),(x,y-7*k),(x+34*k,y)],p['ln'],9*max(k,.75))
def skate(p,c,x,y,m=1):
    X=lambda a:x+a*m
    b=[(X(-74),y-196),(X(-74),y-196),(X(10),y-200),(X(10),y-200),(X(16),y-110),(X(50),y-76),(X(106),y-56),(X(122),y-20),(X(116),y),(X(116),y),(X(-74),y),(X(-74),y),(X(-84),y-90)]
    s=F(b,c) if c else F(b,p['bg'])+O(b,p['ln'],9)
    k=p['ln'] if not c else p['wh']
    for i,(a,bb) in enumerate(((-6,-170),(0,-136),(12,-104),(38,-80))): s+=B([(X(a-26),y+bb+6),(X(a+12),y+bb-4)],k,7,.7,.6)
    s+=B([(X(-52),y+4),(X(-52),y+34)],p['ln'],10,.9,.9)+B([(X(76),y+4),(X(76),y+34)],p['ln'],10,.9,.9)
    return s+B([(X(-104),y+34),(X(0),y+38),(X(120),y+36),(X(148),y+14)],p['ln'],11,.6,.5)
def ice(p):
    s=''
    # Rathaus in einem Zug
    t=[(6,460),(6,460),(6,300),(6,300),(60,298),(60,298),(60,260),(60,260),(150,258),(150,258),(152,190),(152,190),(176,120),(200,188),(200,188),(202,256),(202,256),(262,256),(262,256),(264,130),(264,130),(300,20),(336,128),(336,128),(338,254),(338,254),(398,256),(398,256),(400,186),(400,186),(424,118),(448,188),(448,188),(450,256),(450,256),(540,258),(540,258),(540,298),(540,298),(640,302),(640,302),(640,460),(640,460)]
    s+=F(t,p['b2'])
    for x in(32,92,126,222,372,480,512,568): s+=F([(x-9,370),(x-9,370),(x-9,308),(x,296),(x+9,308),(x+9,370),(x+9,370)],p['lit'])
    s+=F([(-20,414),(300,404),(760,416),(1230,400),(1230,1100),(-20,1100)],p['b3'])
    s+=dot(300,170,17,p['lit'])+B([(300,170),(300,160)],p['dk'],4)+B([(300,170),(307,173)],p['dk'],4)
    s+=B([(520,120),(700,176),(900,150),(1210,70)],p['ln'],5)
    for x,y in((590,146),(680,176),(780,176),(890,154),(1000,132),(1110,106)): s+=dot(x,y+12,11,p['ye'])
    s+=B([(480,600),(700,520),(960,612),(1180,520)],p['ln'],5,o=.5)+B([(560,632),(760,560),(900,560),(1160,630)],p['ln'],5,o=.5)
    return s+skate(p,p['hot'],700,470)+skate(p,V(p,'ac'),960,470)
def camera(p,c,x,y,k=1):
    q=[(x-90*k,y-100*k),(x-90*k,y-100*k),(x-40*k,y-102*k),(x-28*k,y-128*k),(x+28*k,y-128*k),(x+40*k,y-102*k),(x+90*k,y-100*k),(x+90*k,y-100*k),(x+90*k,y),(x+90*k,y),(x-90*k,y),(x-90*k,y)]
    s=F(q,c) if c else F(q,p['bg'])+O(q,p['ln'],8)
    l=blob(x,y-54*k,38*k,k=.02)
    s+=F(l,p['wh'] if c else p['bg'])+(F(blob(x,y-54*k,29*k,k=.02),p['ac'])+dot(x-9*k,y-64*k,6*k,p['wh']) if c else O(l,p['ln'],7)+O(blob(x,y-54*k,18*k,k=.02),p['ln'],6))
    return s
def house(p,x,y,w,h):
    s=F([(x,y),(x,y),(x,y-h),(x,y-h),(x+w/2,y-h-52),(x+w,y-h),(x+w,y-h),(x+w,y),(x+w,y)],p['b3'])
    for i in range(2):
        for j in range(2): s+=F(rc(x+w*(.2+.38*i),y-h+34+j*70,w*.2,40),p['lit'] if (i+j)%2==0 and p['lit']!='#FFFFFF' else p['b2'],wob=.6)
    return s
def market(p):
    s=F([(-20,520),(400,508),(1230,520),(1230,1100),(-20,1100)],p['b2'])
    # Schirmdach, Streifen von Hand
    for i in range(8):
        x=430+i*91;a=x+20-i*5;q=[(a,40),(a,40),(a+86,40),(a+86,40),(x+91,150),(x+47,186),(x,152)]
        s+=F(q,p['hot'] if i%2 else p['wh'])
    s+=B([(436,40),(790,37),(1164,40)],p['ln'],10,.9,.9)+B([(470,160),(466,560)],p['ln'],9,.9,.9)+B([(1130,160),(1134,560)],p['ln'],9,.9,.9)
    # Tisch
    s+=F([(512,420),(512,420),(1100,414),(1100,414),(1112,456),(1112,456),(500,460),(500,460)],p['ac'])+F([(516,460),(516,460),(1098,456),(1098,456),(1080,570),(1080,570),(538,572),(538,572)],p['ac'],o=.55)
    s+=camera(p,p['dk'] if p['ln']!=p['wh'] and p['bg']!='#12353A' else p['hot'],720,418)+camera(p,V(p,'ac'),950,416)
    # Kanne und Buchstapel
    s+=F([(566,418),(556,370),(576,340),(576,316),(604,316),(604,340),(624,372),(612,418)],p['ye'])+B([(1050,414),(1050,300),(1090,276)],p['ln'],8,.9,.8)+F([(1066,250),(1120,262),(1124,306),(1078,292)],p['ye'])
    # links: Hängelampen über dem nächsten Stand
    s+=B([(0,110),(180,150),(372,108)],p['ln'],5)
    for x,y in((70,130),(180,150),(300,132)): s+=dot(x,y+16,13,p['ye'])
    s+=house(p,30,508,130,250)+house(p,176,506,150,205)
    return s
def museum(p):
    s=F([(-20,560),(500,548),(1230,560),(1230,1100),(-20,1100)],p['b2'])
    # Winterbild: Hügel, Bäume, Vögel, zwei Jäger
    s+=F(rc(500,64,430,300,3),p['dk'])+F(rc(520,84,390,260,2),'#BFD8E6')
    s+='<clipPath id="bild"><path d="M521,85H909V343H521Z"/></clipPath><g clip-path="url(#bild)">'+F([(520,230),(620,196),(760,212),(909,160),(909,342),(909,342),(521,342),(521,342)],p['wh'] if p['wh']=='#FFFFFF' else '#EAF5F2')
    s+=F([(700,296),(770,276),(850,280),(906,270),(906,316),(800,326),(716,318)],'#8FDCC2')+'</g>'
    for x,h in((560,150),(612,132),(668,112)):
        y=286-(x-560)*.1;s+=B([(x,y),(x+3,y-h*.5),(x+1,y-h)],'#13201D',9,.9,.3)
        for a in(-1,1): s+=B([(x+2,y-h*.45),(x+a*20,y-h*.8)],'#13201D',5,.8,.3)+B([(x+2,y-h*.65),(x+a*13,y-h*.98)],'#13201D',4,.8,.3)
    s+=B([(780,130),(794,122),(804,130),(816,120),(828,128)],'#13201D',5)+B([(850,170),(860,164),(868,170),(878,164)],'#13201D',4)
    for x,c in((590,'#FF7D66'),(640,'#007565')): s+=F([(x-9,322),(x-7,290),(x,280),(x+8,290),(x+10,322)],c)+dot(x,274,7,'#13201D')
    s+=B([(560,336),(560,326),(576,326),(580,316)],'#13201D',5)
    # der zweite Rahmen ist noch leer
    q=rc(980,120,170,210,2)
    if VOLL: s+=F(q,p['hot'])+F(rc(1000,140,130,170,2),p['b3'])+F([(1000,250),(1040,214),(1082,240),(1130,200),(1130,310),(1130,310),(1000,310),(1000,310)],p['ac'])+dot(1040,184,17,p['ye'])
    else: s+=O(q,p['ln'],9)+O(rc(1000,140,130,170,2),p['ln'],5)
    s+=F(rc(120,100,250,190,2),p['ac'])+F(rc(138,118,214,154,2),p['b3'])+dot(245,190,44,p['hot'])+B([(140,240),(245,226),(350,244)],p['ln'],8,.8,.8)
    s+=F([(740,470),(740,470),(1130,466),(1130,466),(1134,496),(1134,496),(736,500),(736,500)],p['ac'])+B([(790,500),(784,592)],p['ln'],11,.9,.9)+B([(1080,498),(1086,590)],p['ln'],11,.9,.9)
    return s
def boat(p,c,x,y):
    h=[(x-110,y-34),(x-110,y-34),(x+120,y-40),(x+120,y-40),(x+84,y+10),(x-78,y+12)]
    s=B([(x,y-36),(x+2,y-190)],p['ln'],8,.9,.7)
    q=[(x+12,y-184),(x+12,y-184),(x+96,y-62),(x+96,y-62),(x+12,y-54),(x+12,y-54)]
    return s+(F(h,c)+F(q,p['wh']) if c else F(h,p['bg'])+O(h,p['ln'],9)+O(q,p['ln'],8))
def water(p):
    s=''
    R=random.Random(11);x=-10
    for w,h,k in((120,150,1),(96,200,0),(140,170,2),(110,220,1),(150,160,0),(120,210,2),(160,180,1),(110,230,0),(150,160,2),(120,200,1)):
        y=350;q=[(x,y),(x,y),(x,y-h),(x,y-h)]+([(x+w/2,y-h-46)] if k==1 else [(x+16,y-h-26),(x+w-16,y-h-26)] if k==2 else [])+[(x+w,y-h),(x+w,y-h),(x+w,y),(x+w,y)]
        s+=F(q,p['b2'] if k!=0 else p['b3'])
        for i in range(2):
            for j in range(2+(h>190)):
                if R.random()<.72: s+=F(rc(x+w*(.24+.36*i),y-h+26+j*52,17,26),p['lit'] if R.random()<.7 else p['ln'],wob=.6)
        x+=w-4
    s+=F([(-20,346),(600,352),(1230,344),(1230,1100),(-20,1100)],p['b3'] if p['bg']=='#12353A' else '#A9D9E8' if p['bg']=='#DCE8F6' else '#A7B4EE')
    # Brücke, ein Schwung
    s+=F([(-20,300),(150,250),(330,300),(470,372),(470,400),(430,400),(320,346),(150,306),(-20,356)],p['ac'])+B([(-10,262),(150,210),(330,262),(470,340)],p['ln'],7,.8,.6)
    for X,y in((40,244),(150,212),(260,236),(370,284)): s+=B([(X,y),(X,y+50)],p['ln'],6,.9,.9)
    s+=boat(p,p['hot'],680,440)+boat(p,V(p,'ac'),940,470)
    for X,y,w in((560,480,150),(860,514,190),(620,560,120),(1060,420,130),(380,470,110),(200,540,160),(980,590,150)): s+=B([(X,y),(X+w*.3,y-9),(X+w*.6,y+3),(X+w,y-5)],p['wh'],7,o=.85)
    return s
def park(p):
    s=F([(-20,470),(300,440),(800,452),(1230,430),(1230,1100),(-20,1100)],p['b2'])
    s+=F([(330,1100),(330,1100),(520,700),(640,560),(700,470),(716,446),(740,446),(790,500),(960,600),(1060,700),(1210,1100),(1210,1100)],p['b3'])
    def tree(x,y,r,c,sd):
        q=blob(x,y-190,r,r*1.12,n=10,k=.08,s=sd)
        t=B([(x,y),(x+3,y-90),(x-2,y-210)],p['ln'],13,.9,.4)+B([(x+1,y-130),(x+36,y-190)],p['ln'],8,.8,.3)+B([(x,y-110),(x-34,y-176)],p['ln'],8,.8,.3)
        return (F(q,c) if c else F(q,p['bg'])+O(q,p['ln'],9))+t
    s+=tree(150,470,118,p['b3'],2)+tree(390,456,86,p['b3'],5)+tree(640,470,122,p['ac'],3)+tree(930,476,122,V(p,'ye'),4)+tree(1140,452,84,p['b3'],7)
    # Bank mit zwei Plätzen
    for y in(446,476): s+=B([(690,y),(790,y-3),(890,y)],p['hot'],15,.9,.9)
    s+=B([(682,506),(790,502),(900,506)],p['hot'],18,.9,.9)+B([(706,440),(704,560)],p['ln'],9,.9,.9)+B([(874,440),(878,560)],p['ln'],9,.9,.9)
    for x,y in((500,110),(545,90),(800,96)): s+=B([(x-18,y-6),(x-6,y-12),(x,y),(x+8,y-12),(x+20,y-7)],p['ln'],6)
    return s
def bent(p,c,x,y,m=1):
    X=lambda a:x+a*m
    s=B([(X(-50),y),(X(-58),y-120),(X(-72),y-250),(X(-40),y-292),(X(-4),y-250),(X(20),y-130),(X(44),y)],p['ln'],11,.9,.9)
    s+=B([(X(-48),y-130),(X(-50),y-210),(X(-36),y-244),(X(-20),y-206),(X(-6),y-130)],p['ln'],8,.9,.9)
    q=[(X(-66),y-126),(X(-10),y-138),(X(56),y-130),(X(72),y-118),(X(40),y-104),(X(-50),y-104)]
    return s+(F(q,c) if c else F(q,p['bg'])+O(q,p['ln'],8))+B([(X(62),y-112),(X(74),y)],p['ln'],10,.9,.8)
def cup(p,c,x,y,m=1):
    q=[(x-40,y-50),(x-40,y-50),(x+40,y-52),(x+40,y-52),(x+32,y-14),(x+12,y-2),(x-14,y-2),(x-32,y-16)]
    s=B([(x+38*m,y-44),(x+62*m,y-40),(x+56*m,y-18),(x+34*m,y-16)],p['ln'],7,.8,.8)+(F(q,c) if c else F(q,p['bg'])+O(q,p['ln'],8))+B([(x-56,y+3),(x,y+7),(x+56,y+2)],p['ln'],8)
    return s+(B([(x-6,y-68),(x-14,y-88),(x-2,y-104),(x-8,y-124)],p['ln'],5,o=.7) if c else '')
def cafe(p):
    s=F([(-20,570),(500,558),(1230,570),(1230,1100),(-20,1100)],p['b2'])
    s+=F([(60,420),(60,420),(60,130),(110,70),(240,54),(370,70),(420,130),(420,420),(420,420)],p['lit'] if p['lit']!='#FFFFFF' else p['b3'])
    s+=B([(240,60),(240,420)],p['ln'],8,.9,.9)+B([(62,220),(240,216),(420,221)],p['ln'],8,.9,.9)+O([(60,420),(60,420),(60,130),(110,70),(240,54),(370,70),(420,130),(420,420),(420,420)],p['ln'],10)
    s+='<g transform="translate(30 0)">'
    s+=cone(p,[(720,150),(720,150),(880,150),(880,150),(1010,560),(590,560)])
    s+=B([(800,-400),(800,80)],p['ln'],6,.9,.9)+F([(724,156),(740,96),(800,74),(860,96),(876,156),(876,156),(724,156)],p['hot'])
    s+=bent(p,p['ac'],590,590)+bent(p,V(p,'hot'),1020,590,-1)
    s+=B([(802,390),(800,580)],p['ln'],13,.9,.9)+B([(740,592),(800,574),(862,592)],p['ln'],12)
    s+=F([(670,376),(800,364),(932,376),(930,396),(800,404),(672,396)],p['wh'])+B([(672,398),(800,408),(932,398)],p['ln'],7)
    return s+cup(p,p['hot'],746,372,-1)+cup(p,V(p,'ac'),862,372)+'</g>'
def dinner(p):
    s=F([(-20,440),(500,428),(1230,440),(1230,1100),(-20,1100)],p['wh'],o=.95 if p['bg']!='#12353A' else 1)
    if p['bg']=='#12353A': s=F([(-20,440),(500,428),(1230,440),(1230,1100),(-20,1100)],p['b2'])
    s+=cone(p,blob(800,250,190,180,s=4))
    s+=F([(786,440),(786,440),(786,300),(786,300),(816,298),(816,298),(816,440),(816,440)],p['ye'] if p['ye']!=p['lit'] else p['wh'])+F([(800,292),(784,262),(802,222),(818,262),(804,292)],p['hot'])+B([(760,444),(800,452),(844,444)],p['ln'],11)
    s+=glass(p,660,470,p['hot'],1.25)+glass(p,930,470,V(p,'hot'),1.25)
    for x,c in((520,'ac'),(1040,V(p,'ac') and 'ac')):
        q=[(x-120,520),(x,500),(x+120,520),(x+60,548),(x-60,548)]
        s+=(F(q,p[c]) if c else F(q,p['bg'] if p['bg']!='#12353A' else p['b2'])+O(q,p['ln'],8))
    # Fenster mit Mond
    q=rc(110,120,260,230,2);s+=F(q,p['b2'] if p['bg']!='#12353A' else p['b3'])+O(q,p['ln'],9)+B([(240,122),(240,348)],p['ln'],7,.9,.9)+dot(306,186,27,p['lit'] if p['lit']!='#FFFFFF' else p['ye'])
    return s
def seat(p,c,x,y):
    q=[(x-84,y+420),(x-82,y+30),(x-58,y-24),(x,y-38),(x+58,y-24),(x+82,y+30),(x+84,y+420)]
    s=F(q,c) if c else F(q,p['bg'])+O(q,p['ln'],9)
    return s+B([(x-46,y+8),(x,y-6),(x+46,y+8)],p['ln'] if not c else p['wh'],7)
def stage(p):
    s=cone(p,[(560,-20),(560,-20),(620,-20),(620,-20),(960,420),(620,430)])+cone(p,[(1060,-20),(1060,-20),(1120,-20),(1120,-20),(900,430),(600,420)])
    s+=F([(-20,410),(600,398),(1230,410),(1230,470),(-20,474)],p['b2'])
    for i in range(6):
        x=-10+i*62;s+=F([(x,-300),(x,-300),(x+64,-300),(x+64,-300),(x+58-i*3,200),(x+66-i*10,404),(x+6-i*10,410),(x+4-i*2,200)],p['hot'] if i%2==0 else '#E8614B')
    s+=B([(500,-62),(1230,-60)],p['ln'],9,.9,.9)
    for x in(590,1090): s+=B([(x,-60),(x,-34)],p['ln'],7,.9,.9)+F(rc(x-34,-36,68,34,6),p['dk'] if p['bg']!='#12353A' else p['wh'])
    s+=B([(780,410),(782,250),(784,196)],p['ln'],9,.9,.9)+B([(728,414),(780,402),(836,414)],p['ln'],11)+F([(762,196),(758,150),(784,130),(810,150),(806,196)],p['dk'] if p['bg']!='#12353A' else p['wh'])+B([(762,176),(784,182),(808,175)],p['ye'],6)
    for x in(470,1140): s+=seat(p,p['b2'],x,500)
    return s+seat(p,p['ac'],690,490)+seat(p,V(p,'hot'),890,490)
def bike(p,c,x,y,k=1):
    col=c or p['ln'];w=13 if c else 6;s=''
    for a in(-96,96):
        s+=O(blob(x+a*k,y-62*k,62*k,n=12,k=.012),p['ln'],8)
        for i in range(6):
            t=i*math.pi/3+.3;s+=B([(x+a*k,y-62*k),(x+a*k+56*k*math.cos(t),y-62*k+56*k*math.sin(t))],p['ln'],3,.8,.8,o=.6)
    P=lambda a,b:(x+a*k,y+b*k)
    for q in([P(-96,-62),P(-40,-148),P(70,-150),P(6,-62),P(-96,-62)],[P(-46,-168),P(6,-62)],[P(96,-62),P(66,-176)]): s+=B([v for v in q for _ in(0,1)],col,w,.95,.95,wob=.4)
    return s+B([P(-74,-172),P(-44,-178),P(-18,-170)],p['ln'],14,.9,.7)+B([P(96,-196),P(66,-180),P(40,-192)],p['ln'],9,.8,.8)
def street(p):
    s=F([(-20,500),(500,490),(1230,500),(1230,1100),(-20,1100)],p['b2'])
    R=random.Random(3);x=-10
    for w,h,k in((180,300,0),(150,360,1),(190,320,0),(170,390,1),(210,330,0),(170,380,1),(200,300,0)):
        y=500;s+=F([(x,y),(x,y),(x,y-h),(x,y-h),(x+w,y-h+R.randint(-6,6)),(x+w,y-h),(x+w,y),(x+w,y)],p['b3'] if k else p['b2'])
        for i in range(2):
            for j in range(3): s+=F(rc(x+w*(.22+.36*i),y-h+34+j*84,26,44),p['lit'] if R.random()<.55 else p['bg'],wob=.8)
        x+=w-3
    s+=cone(p,[(1080,170),(1080,170),(1130,170),(1220,520),(980,520)])+B([(1104,580),(1100,300),(1104,170)],p['ln'],12,.9,.7)+F([(1078,170),(1086,120),(1104,106),(1124,120),(1132,170),(1132,170)],p['hot'])
    return s+bike(p,p['hot'],590,560,.95)+bike(p,V(p,'ac'),900,580,.95)
SC=dict(reading=reading,ice=ice,market=market,museum=museum,water=water,park=park,cafe=cafe,dinner=dinner,stage=stage,street=street)
def svg(n,l,voll=False):
    global VOLL
    VOLL=voll;p=PAL[l]
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 -220 1200 1020" width="1200" height="1020"><rect y="-220" width="1200" height="1020" fill="{p["bg"]}"/>{SC[n](p)}</svg>'
if __name__=='__main__':
    import sys
    for n in SC:
        for l in PAL:
            for v in(False,True): open(f'{sys.argv[1]}/ort-{n}-{l}{"-voll" if v else ""}.svg','w').write(svg(n,l,v))
