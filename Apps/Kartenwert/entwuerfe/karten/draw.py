import math,random,subprocess,sys
W,H=945,1320
rnd=random.Random(7)
def wob(pts,a=5,step=60,close=True):
    """Handgezeichnete Kante: Strecke unterteilen und leicht verschieben, weich verbinden."""
    out=[];n=len(pts)
    for i in range(n if close else n-1):
        (x0,y0),(x1,y1)=pts[i],pts[(i+1)%n];L=math.hypot(x1-x0,y1-y0);k=max(1,int(L/step))
        for j in range(k):
            t=j/k;d=0 if j==0 else a
            out.append((x0+(x1-x0)*t+rnd.uniform(-d,d),y0+(y1-y0)*t+rnd.uniform(-d,d)))
    if not close: out.append(pts[-1])
    return out
def path(pts,close=True): return 'M'+' L'.join(f'{x:.1f} {y:.1f}' for x,y in pts)+('Z' if close else '')
def poly(pts,fill,a=5,step=60,extra=''): return f'<path d="{path(wob(pts,a,step))}" fill="{fill}" {extra}/>'
def line(pts,c,w=6,a=3,step=50): return f'<path d="{path(wob(pts,a,step,False),False)}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def ring(x,y,r,a=.012,n=40):
    p=rnd.uniform(0,6);return [(x+math.cos(t*2*math.pi/n)*r*(1+a*math.sin(3*t*2*math.pi/n+p)),y+math.sin(t*2*math.pi/n)*r*(1+a*math.cos(2*t*2*math.pi/n+p))) for t in range(n)]
def disc(x,y,r,f,a=.012): return f'<path d="{path(ring(x,y,r,a))}" fill="{f}"/>'
def circ(x,y,r,c,w=6): return f'<path d="{path(ring(x,y,r))}" fill="none" stroke="{c}" stroke-width="{w}"/>'
def curve(d,c,w=6,f='none'): return f'<path d="{d}" fill="{f}" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def hatch(x0,y0,x1,y1,n,c,w=5,slant=30):
    s='';
    for i in range(n):
        t=(i+.5)/n;x=x0+(x1-x0)*t;y=y0+(y1-y0)*t;l=rnd.uniform(.6,1)
        s+=line([(x,y),(x+slant*l,y+70*l)],c,w,1)
    return s
def star(x,y,r,f,n=4,q=.28):
    return poly([(x+math.sin(i*math.pi/n)*(r if i%2==0 else r*q),y-math.cos(i*math.pi/n)*(r if i%2==0 else r*q)) for i in range(2*n)],f,1,99)
B=1062   # Oberkante des Namensfelds
def pharos():
    ink='#1B1238';s='<rect width="945" height="1320" fill="#5B2A86"/>'
    for i,c in enumerate(['#6D3391','#87409A','#A9519B']): s+=disc(476,470,430-i*92,c)
    s+=poly([(476,372),(-40,140),(-40,330)],'#F6C76B',4)+poly([(476,372),(990,150),(990,340)],'#F6C76B',4)
    s+=disc(476,560,178,'#F9DFA0')
    s+=poly([(-20,820),(180,742),(330,800),(620,770),(760,716),(970,800),(970,1100),(-20,1100)],'#3E2A6E')
    for y,x0,x1 in [(850,40,300),(890,620,900),(930,80,250),(958,650,860),(1000,60,330),(1022,600,880)]: s+=line([(x0,y),(x1,y)],'#8A6BB8',6)
    s+=poly([(250,1080),(300,930),(372,862),(430,806),(530,806),(604,880),(660,960),(720,1080)],ink,7,40)
    s+=hatch(330,930,430,830,6,'#6A55A8')+hatch(560,850,650,980,5,'#6A55A8')
    T=lambda y:(476-(46+(y-420)*.075),476+(46+(y-420)*.075))
    ys=[420,500,580,660,740,822];cs=['#E9503F','#FBEBD2']*3
    for i in range(5):
        a,b=T(ys[i]);c,d=T(ys[i+1]);s+=poly([(a,ys[i]),(b,ys[i]),(d,ys[i+1]),(c,ys[i+1])],cs[i],1.5,80)
        s+=poly([(b-24,ys[i]),(b,ys[i]),(d,ys[i+1]),(d-27,ys[i+1])],'#B83248' if i%2==0 else '#E3BFA0',1.5,80)
    s+=poly([(410,396),(542,396),(534,424),(418,424)],ink,2)+poly([(438,330),(514,330),(514,396),(438,396)],'#FFF6D6',1)
    s+=line([(438,330),(438,396)],ink,7,0)+line([(476,330),(476,396)],ink,5,0)+line([(514,330),(514,396)],ink,7,0)
    s+=poly([(424,332),(476,268),(528,332)],'#E9503F',2)+line([(476,268),(476,226)],ink,7,0)
    for x,y,r in [(150,430,20),(806,470,24),(250,250,14),(700,120,18),(130,640,13),(840,640,15),(330,110,13)]: s+=star(x,y,r,'#FBEBD2')
    return s
def lacus():
    s='<rect width="945" height="1320" fill="#123A9C"/>';s+=poly([(-20,-20),(970,-20),(970,560),(-20,520)],'#0B1F63')
    s+=star(476,250,150,'#FFE9A8',4,.2)+star(476,250,84,'#FFF9E3',4,.3)
    for x,y,r in [(150,150,18),(240,380,13),(770,130,20),(840,330,15),(690,420,11),(110,330,11)]: s+=star(x,y,r,'#C9DBFF')
    s+=poly([(-20,520),(150,430),(260,486),(380,450),(500,520)],'#1B2F85')+poly([(520,530),(660,452),(780,500),(890,440),(970,470),(970,560)],'#1B2F85')
    # Spiegelung des Sterns
    for i,y in enumerate(range(872,1056,30)):
        w=[36,62,92,70,112,60,96,130,74,110,64,90,52,70,40][i];x=476+rnd.uniform(-22,22)
        s+=line([(x-w,y),(x+w,y)],'#FFE9A8' if i%3 else '#FFF9E3',10,2)
    for y,x0,x1 in [(610,60,250),(660,690,880),(730,90,180),(790,730,900),(880,60,220),(930,760,890),(1000,110,300),(1020,640,840)]: s+=line([(x0,y),(x1,y)],'#4E7BE8',8)
    # Papierboot
    s+=poly([(250,720),(700,720),(604,838),(350,838)],'#F4F1E6',2)+poly([(250,720),(400,770),(476,720)],'#C9D4EE',1)+poly([(700,720),(552,770),(476,720)],'#DDE4F4',1)
    s+=poly([(476,520),(476,722),(340,722)],'#F4F1E6',2)+poly([(476,520),(476,722),(612,722)],'#C9D4EE',2)
    s+=line([(476,520),(476,722)],'#0B1F63',5,1)+line([(250,720),(700,720),(604,838),(350,838),(250,720)],'#0B1F63',6,1)
    s+=poly([(476,470),(476,526),(546,498)],'#F0563F',1)+line([(476,466),(476,560)],'#0B1F63',6,0)
    return s
def rookie():
    s='<rect width="945" height="1320" fill="#0F7A56"/>'
    for i in range(-2,9,2): s+=poly([(i*140-60,-20),(i*140+80,-20),(i*140-220,1100),(i*140-360,1100)],'#14946A',3,90)
    s+=circ(476,880,330,'#E9F7E6',9)+line([(-10,880),(960,880)],'#E9F7E6',9)
    # Ziffer 9, der Ball sitzt im Auge der Neun
    s+=f'<g transform="translate(16 18)"><text x="476" y="850" text-anchor="middle" font-family="Inter Display" font-weight="900" font-size="1010" fill="#063B2B">9</text></g>'
    s+='<text x="476" y="850" text-anchor="middle" font-family="Inter Display" font-weight="900" font-size="1010" fill="#FFE04A">9</text>'
    bx,by,R=478,366,150;s+=disc(bx,by,R+12,'#063B2B')+disc(bx,by,R,'#FDFBF2')
    pent=lambda x,y,r,a:[(x+math.sin(a+i*2*math.pi/5)*r,y-math.cos(a+i*2*math.pi/5)*r) for i in range(5)]
    s+=f'<clipPath id="ball"><circle cx="{bx}" cy="{by}" r="{R}"/></clipPath><g clip-path="url(#ball)">'
    c=pent(bx,by,54,0);s+=poly(c,'#063B2B',1)
    for i,(x,y) in enumerate(c):
        a=i*2*math.pi/5;ox,oy=bx+math.sin(a)*108,by-math.cos(a)*108
        s+=line([(x,y),(ox,oy)],'#063B2B',7,1)+poly(pent(bx+math.sin(a)*152,by-math.cos(a)*152,56,a+math.pi),'#063B2B',1)
    s+='</g>'
    for x,y in [(110,150),(150,190),(810,980),(850,940),(120,1000),(830,140)]: s+=star(x,y,22,'#FFE04A',4,.35)
    return s
def ventus():
    ink='#0D4A3C';s='<rect width="945" height="1320" fill="#BFE8B2"/>';s+=disc(330,430,360,'#D8F2C4')
    for y in (170,640,760): s+=curve(f'M-20 {y} C 200 {y-60} 380 {y+70} 560 {y} S 860 {y-70} 970 {y+10}','#8CCF9C',9)
    s+=curve('M600 250 C 760 180 860 260 810 330 C 770 380 700 340 730 300','#8CCF9C',9)
    s+=poly([(-20,960),(240,900),(500,950),(760,890),(970,940),(970,1100),(-20,1100)],'#2E9A6B')
    for i in range(34):
        x=20+i*28+rnd.uniform(-8,8);h=rnd.uniform(60,150);s+=curve(f'M{x:.0f} 1080 Q{x+6:.0f} {1010:.0f} {x+rnd.uniform(-10,46):.0f} {1060-h:.0f}',ink if i%3 else '#1C7A56',7)
    s+=curve('M330 440 C 350 640 300 860 380 1080',ink,16)
    for i in range(38):
        a=i*2*math.pi/38;r=rnd.uniform(222,262);x,y=330+math.cos(a)*r,430+math.sin(a)*r
        s+=line([(330+math.cos(a)*40,430+math.sin(a)*40),(x,y)],'#FFFFFF',5,1)
        for d in (-.55,-.2,.2,.55): s+=line([(x,y),(x+math.cos(a+d)*36,y+math.sin(a+d)*36)],'#FFFFFF',5,0)
        r*=.6;x,y=330+math.cos(a+.08)*r,430+math.sin(a+.08)*r;s+=disc(x,y,7,'#FFFFFF')
    s+=disc(330,430,44,ink)
    for i in range(12): a=i*2*math.pi/12;s+=disc(330+math.cos(a)*28,430+math.sin(a)*28,6,'#D8F2C4')
    for x,y,a,k in [(690,470,.5,1.2),(800,600,.8,1),(620,190,.3,1),(850,170,.7,1.3),(760,770,.4,.9)]:
        dx,dy=math.sin(a),-math.cos(a)
        s+=line([(x,y),(x-dx*86*k,y-dy*86*k)],ink,6,1)+disc(x-dx*92*k,y-dy*92*k,9*k,ink)
        for d in (-1,-.6,-.2,.2,.6,1): s+=line([(x,y),(x+math.sin(a+d)*66*k,y-math.cos(a+d)*66*k)],'#FFFFFF',6,0)
    return s
def crystal(cx,base,w,h,tip,c,lean=0):
    top=base-h;x=lambda f,y:cx+f*w+lean*(base-y)/h
    a,b,m=(x(-.5,top+tip),top+tip),(x(.5,top+tip*1.25),top+tip*1.25),(x(.08,top+tip*1.6),top+tip*1.6);t=(x(.02,top),top)
    L,M,R=(x(-.42,base),base),(x(.1,base),base),(x(.42,base),base)
    return poly([a,m,M,L],c[1],2,80)+poly([m,b,R,M],c[2],2,80)+poly([t,a,m],c[0],2,80)+poly([t,m,b],c[1],2,80)+line([t,m,M],'#FFFFFF',5,1,80)+line([t,a,L],'#0B3F54',6,1,80)+line([t,b,R],'#0B3F54',6,1,80)+line([a,m,b],'#FFFFFF',5,1,80)
def crystallum():
    s='<rect width="945" height="1320" fill="#F7C6C4"/>'
    for i in range(18):
        a=i*math.pi/9;s+=poly([(476,640),(476+math.cos(a)*1100,640+math.sin(a)*1100),(476+math.cos(a+.17)*1100,640+math.sin(a+.17)*1100)],'#FAD9D3',2,200)
    A=['#D6FBF6','#5FD6D6','#1E9DB4'];Bc=['#C9E6FF','#5AA8F0','#2C62C9'];C=['#EBDCFF','#A78BEA','#6A4FC4']
    s+=crystal(180,1090,150,520,96,Bc,-70)+crystal(770,1090,160,600,110,C,90)+crystal(300,1090,170,700,120,C,-40)+crystal(640,1090,170,760,120,Bc,50)+crystal(470,1100,230,940,170,A,0)
    s+=crystal(110,1100,100,260,70,A,-40)+crystal(860,1100,110,300,70,A,40)+crystal(380,1100,110,330,80,Bc,-20)+crystal(580,1100,120,300,80,A,20)
    for x,y,r in [(150,300,34),(800,240,40),(720,140,18),(240,170,20)]: s+=star(x,y,r,'#FFFFFF',4,.22)
    return s
def mons():
    ink='#23346F';s='<rect width="945" height="1320" fill="#F6B7A0"/>'
    for i,c in enumerate(['#F8C9AE','#FBDDBE']): s+=disc(690,300,330-i*110,c)
    s+=disc(690,300,120,'#F1553F')
    s+=poly([(-20,760),(180,560),(300,650),(520,470),(700,640),(850,540),(970,640),(970,1100),(-20,1100)],'#9DB1EA')
    p=[(-20,1010),(130,800),(230,700),(420,300),(520,440),(600,520),(760,780),(970,960),(970,1100),(-20,1100)]
    s+=poly(p,'#FFFFFF',5,60)
    s+=poly([(420,300),(520,440),(600,520),(760,780),(970,960),(970,1100),(560,1100),(500,900),(560,760),(460,640),(490,500)],'#6E88DB',5,60)
    s+=line([(-20,1010),(130,800),(230,700),(420,300),(520,440),(600,520),(760,780),(970,960)],ink,8,4)
    for q in [[(420,300),(404,420),(430,470),(380,600)],[(230,700),(260,790),(240,860),(300,960)],[(380,600),(400,700),(350,800)],[(600,520),(610,640),(680,740),(670,860)],[(520,440),(530,560)]]: s+=line(q,ink,7,4)
    s+=hatch(600,600,860,960,9,ink,6,34)+hatch(560,820,660,1020,5,ink,6,34)+hatch(150,850,60,980,4,'#9DB1EA',7,-20)
    s+=poly([(-20,1000),(120,960),(300,1010),(520,980),(720,1030),(970,990),(970,1100),(-20,1100)],'#C9D5F7')
    for x in (70,120,165,770,820,880,925,250,690):
        h=rnd.uniform(90,140);s+=poly([(x,1070-h),(x+30,1070),(x-30,1070)],ink,2)
    s+=curve('M110 330 q24 -26 48 0 q24 -26 48 0',ink,7)+curve('M230 250 q18 -20 36 0 q18 -20 36 0',ink,6)
    return s
def vulcanus():
    s='<rect width="945" height="1320" fill="#F08A2C"/>';s+=disc(476,520,420,'#F5A83F')+disc(476,520,300,'#F9C865')
    sm='#3A1226'
    for x,y,r in [(476,400,96),(400,300,112),(556,270,120),(440,170,120),(620,130,130),(330,90,110),(500,40,140),(740,40,110)]: s+=disc(x,y,r,sm,.03)
    for x,y,r in [(400,300,62),(560,270,70),(440,170,60),(620,130,76),(330,90,52)]: s+=curve(f'M{x-r} {y} a{r} {r} 0 1 1 {r} {r} a{r*.55:.0f} {r*.55:.0f} 0 1 1 {-r*.5:.0f} {-r*.6:.0f}','#8E3044',8)
    s+=poly([(-20,1080),(170,860),(330,640),(392,520),(560,520),(630,650),(790,880),(970,1080)],'#5A1A30',6,50)
    s+=poly([(560,520),(630,650),(790,880),(970,1080),(620,1080),(560,820),(590,660),(500,540)],sm,6,50)
    s+=poly([(392,520),(560,520),(530,556),(476,546),(430,560)],'#FFE27A',3)
    for q,w in [([(440,540),(420,640),(470,720),(400,830),(430,930),(350,1090)],30),([(520,540),(550,640),(520,740),(600,850),(580,960),(660,1090)],26),([(470,720),(540,800),(500,900),(520,1090)],18),([(400,830),(300,920),(220,1090)],18),([(600,850),(720,960),(800,1090)],16)]:
        s+=line(q,'#E8402C',w,4)+line(q,'#FFC94A',w*.36,3)
    for i in range(26):
        a=rnd.uniform(-1.3,1.3);r=rnd.uniform(120,420);s+=disc(476+math.sin(a)*r,520-math.cos(a)*r*.7,rnd.uniform(5,12),'#FFE27A',.05)
    return s
def flammula():
    ink='#5A0F33';s='<rect width="945" height="1320" fill="#F6A6B8"/>'
    for i in range(5): s+=circ(476,560,440-i*4+i*70-140,'#F9C3CC',10)
    pet=lambda a,l,w,f:f'<g transform="rotate({a} 476 820)"><path d="M476 820 C {476-w} {820-l*.35:.0f} {476-w*.8:.0f} {820-l*.75:.0f} 476 {820-l} C {476+w*.5:.0f} {820-l*.72:.0f} {476+w} {820-l*.35:.0f} 476 820Z" fill="{f}" stroke="{ink}" stroke-width="7" stroke-linejoin="round"/><path d="M476 {820-l*.2:.0f} Q {476+w*.12:.0f} {820-l*.5:.0f} 476 {820-l*.78:.0f}" fill="none" stroke="{ink}" stroke-width="5" stroke-linecap="round"/></g>'
    for a in (-78,78): s+=pet(a,400,110,'#C2214F')
    for a in (-56,56): s+=pet(a,500,130,'#D9303F')
    for a in (-34,34): s+=pet(a,580,140,'#EC5530')
    for a in (-15,15): s+=pet(a,640,140,'#F58A2B')
    s+=pet(0,560,130,'#FBC244')+pet(-8,400,96,'#FDE08A')+pet(8,300,70,'#FFF3C4')
    s+=curve('M476 820 C 470 900 490 990 476 1090',ink,18)+curve('M476 960 C 400 900 300 920 250 980 C 340 1020 430 1010 476 960Z',ink,7,'#2F8F6B')+curve('M480 1010 C 560 940 650 960 700 1020 C 620 1060 530 1060 480 1010Z',ink,7,'#2F8F6B')
    for x,y,r in [(150,240,12),(800,300,14),(230,130,9),(700,150,10),(120,480,9),(830,520,10)]: s+=curve(f'M{x} {y+2*r} q{-r*1.6} {-r*1.6} 0 {-r*4} q{r*1.6} {r*2.4} 0 {r*4}Z',ink,4,'#F58A2B')
    return s
def tor():
    ink='#241447';s='<rect width="945" height="1320" fill="#7B5BD6"/>';s+=disc(690,300,150,'#FFD9A0')
    s+=poly([(-20,470),(120,430),(300,466),(470,420),(690,470),(970,430),(970,830),(-20,830)],'#5B3FB4')
    s+=poly([(-20,800),(970,800),(970,1330),(-20,1330)],'#2FA36B',3)+poly([(-20,930),(970,905),(970,1010),(-20,1040)],'#278C5B',3)
    x0,x1,y0,y1=130,815,380,850
    s+=f'<path d="M{x0} {y0}H{x1}V{y1}H{x0}Z" fill="{ink}" fill-opacity=".34"/>'
    for i in range(1,15):
        x=x0+(x1-x0)*i/15;s+=curve(f'M{x:.0f} {y0} Q{x+(472-x)*.1:.0f} {(y0+y1)/2} {x:.0f} {y1}','#E9E2FF',4)
    for i in range(1,10):
        y=y0+(y1-y0)*i/10;s+=curve(f'M{x0} {y:.0f} Q472 {y+26:.0f} {x1} {y:.0f}','#E9E2FF',4)
    s+=line([(x0,y1+14),(x0,y0),(x1,y0),(x1,y1+14)],ink,34,0)+line([(x0,y1+10),(x0,y0),(x1,y0),(x1,y1+10)],'#FFFFFF',22,0)
    # Ball im Winkel, das Netz beult aus
    s+=disc(300,520,88,ink)+disc(300,520,78,'#FFFFFF');P=lambda x,y,r,a:[(x+math.sin(a+i*2*math.pi/5)*r,y-math.cos(a+i*2*math.pi/5)*r) for i in range(5)]
    s+='<clipPath id="b2"><circle cx="300" cy="520" r="78"/></clipPath><g clip-path="url(#b2)">';c=P(300,520,29,.3);s+=poly(c,ink,1)
    for i,(x,y) in enumerate(c):
        a=.3+i*2*math.pi/5;s+=line([(x,y),(300+math.sin(a)*58,520-math.cos(a)*58)],ink,5,0)+poly(P(300+math.sin(a)*80,520-math.cos(a)*80,31,a+math.pi),ink,1)
    s+='</g>'
    for a in (2.2,2.5,2.8): s+=line([(300+math.sin(a)*120,520-math.cos(a)*120),(300+math.sin(a)*(230 if a!=2.5 else 290),520-math.cos(a)*(230 if a!=2.5 else 290))],'#FFD9A0',10,2)
    for i in range(30):
        x=10+i*32;s+=curve(f'M{x} 1060 l{rnd.uniform(-6,16):.0f} {-rnd.uniform(24,60):.0f}','#1C6B45',7)
    return s
# nr: motiv, name, set, nummer, rand, feld, schrift, l,r,t,b, holo
C={1:(pharos,'Pharos Ignis','Solara','112/180','#241A55','#241A55','#FBEBD2',54,42,46,50,1),
2:(lacus,'Lacus Stella','Solara','114/180','#F2C94C','#0B1F63','#FFF9E3',48,48,48,48,0),
3:(rookie,'N° 9 Rookie','Liga 96/97','45','#FDFBF2','#063B2B','#FFE04A',46,50,48,48,0),
4:(ventus,'Ventus Viridis','Solara','117/180','#0D4A3C','#0D4A3C','#D8F2C4',48,46,48,48,0),
5:(crystallum,'Crystallum','Solara','113/180','#0B3F54','#0B3F54','#D6FBF6',50,44,46,50,0),
6:(mons,'Mons Albus','Solara','116/180','#23346F','#23346F','#FFFFFF',48,48,46,48,1),
7:(vulcanus,'Vulcanus','Solara','110/180','#3A1226','#3A1226','#FFE27A',48,48,48,48,0),
8:(flammula,'Flammula','Solara','109/180','#C2214F','#5A0F33','#FFF3C4',44,50,48,46,0),
9:(tor,'N° 1','Liga 98/99','12','#241447','#241447','#FFD9A0',44,52,46,48,0)}
GR='''<filter id="grain" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".8" numOctaves="2" seed="4"/><feColorMatrix values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  .9 0 0 0 -.38"/></filter>
<filter id="blot" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".03" numOctaves="3" seed="9"/><feColorMatrix values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  1.2 0 0 0 -.62"/></filter>'''
def card(n):
    f,name,st,nr,rand,feld,tx,l,r,t,b,holo=C[n];rnd.seed(n);iw,ih=W-l-r,H-t-b
    s=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs>{GR}<clipPath id="in"><rect x="{l}" y="{t}" width="{iw}" height="{ih}" rx="20"/></clipPath><pattern id="holo" width="22" height="22" patternUnits="userSpaceOnUse" patternTransform="rotate(38)"><rect width="22" height="7" fill="#fff"/></pattern><linearGradient id="hm" x1="0" y1="0" x2="1" y2=".9"><stop offset=".18" stop-color="#fff" stop-opacity="0"/><stop offset=".42" stop-color="#fff"/><stop offset=".6" stop-color="#fff" stop-opacity="0"/></linearGradient><mask id="m"><rect width="{W}" height="{H}" fill="url(#hm)"/></mask></defs>'
    s+=f'<rect width="{W}" height="{H}" fill="{rand}"/><g clip-path="url(#in)">{f()}'
    if holo: s+=f'<g mask="url(#m)"><rect width="{W}" height="{B}" fill="url(#holo)" opacity=".17"/></g>'
    s+=poly([(-9,B),(W+9,B),(W+9,H+9),(-9,H+9)],feld,1.5,90)+'</g>'
    s+=f'<rect x="{l+1.5}" y="{t+1.5}" width="{iw-3}" height="{ih-3}" rx="19" fill="none" stroke="{tx}" stroke-width="4" {"" if rand==feld else "opacity=\'0\'"}/>'
    sx=l+44
    s+=f'<text x="{sx-4}" y="1163" font-family="Inter Display" font-weight="800" font-size="88" letter-spacing="-2" fill="{tx}">{name}</text>'
    if st=='Solara': s+=f'<g transform="translate({sx+15} 1217)" fill="{tx}">'+''.join(f'<rect x="-2.5" y="-17" width="5" height="{9}" rx="2" transform="rotate({k*45})"/>' for k in range(8))+'<circle r="6.5"/></g>'
    s+=f'<text x="{sx+(46 if st=="Solara" else 0)}" y="1230" font-family="Inter Display" font-weight="500" font-size="37" fill="{tx}">{st}</text><text x="{W-r-44}" y="1230" text-anchor="end" font-family="Inter Display" font-weight="600" font-size="37" fill="{tx}">{nr}</text>'
    s+=f'<rect width="{W}" height="{H}" filter="url(#blot)" opacity=".05"/><rect width="{W}" height="{H}" filter="url(#grain)" opacity=".20"/></svg>'
    return s
def back():
    rnd.seed(3);b,l='#3F4BE8','#C9CEFF';s=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}"><defs>{GR}</defs><rect width="{W}" height="{H}" fill="{b}"/><rect x="48" y="48" width="849" height="1224" rx="20" fill="none" stroke="{l}" stroke-width="6"/>'
    for r in range(8):
        for c in range(6):
            x,y=472+(c-2.5)*132,660+(r-3.5)*142
            if abs(c-2.5)<1 and abs(r-3.5)<1.6: continue
            s+=''.join(f'<rect x="-3" y="-34" width="6" height="18" rx="3" fill="{l}" opacity=".7" transform="translate({x} {y}) rotate({k*90})"/>' for k in range(4))
    s+=poly([(352,492),(592,492),(592,828),(352,828)],b,1)+f'<rect x="382" y="534" width="180" height="252" rx="14" fill="#FFFFFF"/>'
    for dx,dy,w,h in [(-122,-5,24,10),(98,-5,24,10),(-5,-158,10,24),(-5,134,10,24)]: s+=f'<rect x="{472+dx}" y="{660+dy}" width="{w}" height="{h}" rx="5" fill="#FFFFFF"/>'
    return s+f'<rect width="{W}" height="{H}" filter="url(#grain)" opacity=".18"/></svg>'
if __name__=='__main__':
    for n in C: open(f'sample-{n}.svg','w').write(card(n))
    open('sample-back.svg','w').write(back())
