"""Rendert die fertigen Figuren-Bilder (Katalog Resources/Assets.xcassets/Figuren), hell und dunkel, mit Transparenz.
Haltungen und Rahmen stehen genauso in Sources/Views/BodyFigure.swift; wer dort etwas ändert, ändert es auch hier.
  gcc -O3 -march=native -ffast-math -fopenmp tools/figuren/figur.c -o /tmp/figur -lm
  python3 tools/figuren/figuren.py /tmp/figur [Name ...]
  python3 tools/figuren/figuren.py gelenke Name      wo die vorderen Gelenke im Bild liegen (Körpermaße, wie `BodyFigure.seen`)
"""
import json,math,os,subprocess,sys,tempfile
from PIL import Image
SH,TH,TR,UA,FA=.246,.245,.288,.172,.150
def al(p,d,l): a=math.radians(d); return (p[0]+l*math.cos(a),p[1]+l*math.sin(a))
def mv(p,x,y): return (p[0]+x,p[1]+y)
def chain(a,s,t,c):
    k=al(a,s,SH);h=al(k,t,TH);return k,h,al(h,c,TR)
def bend(s,w,side,u=UA,f=FA):
    wh=max(math.dist(s,w),1e-4);r=min(wh,u+f-1e-4);a=(u*u-f*f+r*r)/(2*r);o=math.sqrt(max(u*u-a*a,0))*side
    dx,dy=(w[0]-s[0])/wh,(w[1]-s[1])/wh;return mv(s,dx*a-dy*o,dy*a+dx*o)
G=(0,.04)
def squat(ka,sh=65,tr=50,m=1):
    k,h,s=chain(G,sh,sh+180-ka,tr);b=mv(s,-.056,.026);w=mv(b,-.022,-.038);q=min(max((84-tr)/34,0),1)
    return dict(ankle=G,knee=k,hip=h,shoulder=s,elbow=bend(s,w,1,.140,.120),wrist=w,hand=b,head=mv(s,.030+.058*q,.134-.026*q),tilt=-8*q,load=1,muscle=m,z=(.100,.150,.165),palm=1)
def deadlift(up,m=3):
    k,h,s=chain(G,*((89,92,88) if up else (73,137,24)));b=mv(s,.052,-.362) if up else (.062,.122);w=mv(b,-.004 if up else -.006,.046)
    return dict(ankle=G,knee=k,hip=h,shoulder=s,elbow=bend(s,w,-1),wrist=w,hand=b,head=mv(s,.026,.134) if up else mv(s,.112,.082),tilt=0 if up else -34,load=1,muscle=m,z=(.098,.112,.118),palm=-1)
def row(up,m=3):
    k,h,s=chain(G,76,131,28);b=mv(s,-.150,-.150) if up else mv(s,.010,-.362);w=mv(b,-.020,.044) if up else mv(b,-.002,.046)
    return dict(ankle=G,knee=k,hip=h,shoulder=s,elbow=bend(s,w,-1),wrist=w,hand=b,head=mv(s,.114,.080),tilt=-34,load=1,muscle=m,z=(.098,.135 if up else .118,.125),palm=-1,yaw=15,pitch=13)
def press(up,m=4):
    k,h,s=chain(G,90,91 if up else 92,88 if up else 86);b=mv(s,.004,.366) if up else mv(s,.068,.052);w=mv(b,-.002,-.046)
    return dict(ankle=G,knee=k,hip=h,shoulder=s,elbow=bend(s,w,-1) if up else bend(s,w,-1,.150,.130),wrist=w,hand=b,head=mv(s,.036 if up else .020,.134),tilt=0 if up else 6,load=1,muscle=m,z=(.100,.125,.130),palm=1)
def lunge(d,m=1):
    k,h,s=chain(G,*((89,176,86) if d else (89,91,88)));w=mv(s,.014,-.312);kb=mv(h,-.05,-.238);ab=mv(kb,-.236,.068);g=mv(w,.004,-.038);tb=(ab[0]+.045,.012);D=math.dist(ab,tb);ab=(tb[0]+(ab[0]-tb[0])*.081/D,tb[1]+(ab[1]-tb[1])*.081/D)
    return dict(ankle=G,knee=k,hip=h,shoulder=s,elbow=bend(s,w,-1),wrist=w,hand=g,head=mv(s,.032,.134),tilt=0,load=2,muscle=m,back=(kb,ab,tb) if d else None,z=(.100,.122,.135),palm=1)
def push(d,m=2):
    a=(0,.085);k,h,s=chain(a,*((4,6,3.5) if d else (20,21,21)));w=(s[0]-(.155 if d else .012),.038)
    return dict(ankle=a,knee=k,hip=h,shoulder=s,elbow=mv(s,-.166,.034) if d else bend(s,w,-1),wrist=w,hand=(w[0]+.064,.012),head=mv(s,.132,.024 if d else .052),tilt=-62 if d else -50,toe=(.035,.012),load=0,yaw=26,muscle=m,z=(.100,.140 if d else .118,.125),palm=1)
def plank(m=5):
    a=(0,.085);k,h,s=chain(a,9,10,7);e=(s[0]-.005,.03)
    return dict(ankle=a,knee=k,hip=h,shoulder=s,elbow=e,wrist=mv(e,.145,-.004),hand=mv(e,.215,-.016),head=mv(s,.132,.026),tilt=-62,toe=(.035,.012),load=0,muscle=m,z=(.100,.105,.090),palm=1)
def bench(d,m=2):
    s=(0,.306);h=mv(s,.286,-.012);k=al(h,-3,TH);b=mv(s,.082,.086) if d else mv(s,.018,.372);w=mv(b,-.002,-.046)
    return dict(ankle=al(k,-97,.243),knee=k,hip=h,shoulder=s,elbow=mv(s,.070,-.104) if d else bend(s,w,-1),wrist=w,hand=b,head=mv(s,-.142,.014),tilt=90,load=1,support=1,muscle=m,z=(.100,.165 if d else .140,.150),palm=1,legz=(.055,.095,.110),yaw=24)
def pull(d,m=3):
    h=(0,.278);k=al(h,2,TH);s=al(h,98 if d else 93,TR);b=mv(s,.080,.030) if d else mv(s,.052,.372);w=mv(b,-.002,-.040 if d else -.046)
    return dict(ankle=al(k,-92,SH),knee=k,hip=h,shoulder=s,elbow=bend(s,w,-1,.160,.142) if d else bend(s,w,-1),wrist=w,hand=b,head=mv(s,.030,.134),tilt=12,load=3,support=2,muscle=m,z=(.100,.160,.170),palm=1,legz=(.055,.080,.080),yaw=-30)
FIG={'squat-0':squat(172,86,84),'squat-1':squat(81,62,52),'deadlift-0':deadlift(0),'deadlift-1':deadlift(1),'bench_press-0':bench(0),'bench_press-1':bench(1),
'barbell_row-0':row(0),'barbell_row-1':row(1),'overhead_press-0':press(0),'overhead_press-1':press(1),'lunge-0':lunge(0),'lunge-1':lunge(1),'push_up-0':push(0),'push_up-1':push(1),'plank-0':plank(),'lat_pulldown-0':pull(0),'lat_pulldown-1':pull(1),
'check-squat':squat(95,m=0),'check-deadlift':deadlift(0,0),'check-lunge':lunge(1,0),'check-overhead_press':press(1,0),'check-pushup':push(1,0),'check-plank':plank(0),
# Beispiel im Technik-Check: fast von der Seite gesehen; das Knie ist so gebeugt, dass im Bild genau 110 Grad zu messen sind.
'example-squat':squat(108.6,m=0)|dict(yaw=12,pitch=3),'example-squat-start':squat(174,86,84,m=0)|dict(yaw=12,pitch=3)}
# Muskeltafel in der Übungs-Liste: derselbe Mensch im Stand, von vorn oder hinten, nur der Ausschnitt mit dem blauen Muskel (Mitte, halbe Breite).
def stand(m,yaw,cx,cy,r):
    k,h,s=chain(G,90,91,89);e=mv(s,-.022,-.170);w=mv(e,.034,-.146)
    return dict(ankle=G,knee=k,hip=h,shoulder=s,elbow=e,wrist=w,hand=mv(w,.006,-.038),head=mv(s,.022,.134),tilt=0,load=5,muscle=m,z=(.100,.138,.142),palm=1,yaw=yaw,pitch=4,crop=(cx,cy,r))
V,B=52,-52
FIG|={'muscle-'+n:stand(*a) for n,a in dict(chest=(2,V,0,.76,.20),back=(3,B,0,.72,.20),shoulders=(4,V,0,.80,.20),biceps=(9,V,-.02,.70,.20),triceps=(10,B,0,.70,.20),forearms=(11,V,-.02,.56,.20),traps=(12,B,0,.85,.20),lowerBack=(13,B,0,.62,.20),quadriceps=(1,V,0,.40,.20),hamstrings=(6,B,0,.38,.20),glutes=(7,B,0,.50,.20),calves=(8,B,0,.19,.20),abs=(5,V,0,.64,.20),fullBody=(14,V,0,.50,.53)).items()}
FIG['stand']=stand(0,V,0,.50,.53)
def bounds(f):
    pts=[f[n] for n in('ankle','knee','hip','shoulder','elbow','wrist','head','hand')]
    if f.get('toe'):pts.append(f['toe'])
    if f.get('back'):pts+=f['back']
    a=f['ankle'];x0,y0,x1,y1=a[0]-.06,0,a[0]+.11,.06
    def u(p,r):
        nonlocal x0,x1,y1;x0=min(x0,p[0]-r);x1=max(x1,p[0]+r);y1=max(y1,max(p[1]-r,0)+2*r)
    for p in pts:u(p,.068)
    u(f['head'],.08)
    if f['load']==1:u(f['hand'],.135)
    if f['load']==3:y1=max(y1,1.06);x0=min(x0,f['hand'][0]);x1=max(x1,f['hand'][0]+.001)
    return x0,x1,y1
def seen(f):
    y,t=math.radians(f.get('yaw',18)),math.radians(f.get('pitch',5));l=f.get('legz',(.052,.060,.066));z=dict(ankle=l[2],knee=l[1],hip=l[0],shoulder=f['z'][0],elbow=f['z'][1],wrist=f['z'][2])
    return {n:(f[n][0]*math.cos(y)-q*math.sin(y),f[n][1]*math.cos(t)-(f[n][0]*math.sin(y)+q*math.cos(y))*math.sin(t)) for n,q in z.items()}
PAD=.10;FOOT=.03
def render(name,dark,sc,aa=3,yaw=18,pitch=5):
    f=FIG[name];yaw=f.get('yaw',yaw);pitch=f.get('pitch',pitch);x0,x1,y1=bounds(f)
    x0-=PAD;x1+=PAD;y1+=PAD*.5
    if f.get('crop'):cx,cy,r=f['crop'];x0,x1,y1=cx-r,cx+r,cy+r;sc=330/(2*r)
    W=round((x1-x0)*sc);H=W if f.get('crop') else round((y1+FOOT)*sc)
    l=f.get('legz',(.052,.060,.066));
    flat=lambda p:[p[0],p[1]]
    q=[W,H,x0,y1,sc,yaw,pitch,dark,f['load'],f.get('support',0),f['muscle'],f['tilt'],aa]
    for n in('ankle','knee','hip','shoulder','elbow','wrist','hand','head'):q+=flat(f[n])
    q+=[1 if f.get('toe') else 0]+flat(f.get('toe') or(0,0));b=f.get('back');q+=[1 if b else 0]+sum((flat(p) for p in(b or((0,0),)*3)),[])
    q+=list(f['z'])+list(l)+[f['palm']]
    t=os.path.join(tempfile.gettempdir(),f'figur-{name}-{dark}');open(t+'.txt','w').write(' '.join(map(str,q)))
    subprocess.run([sys.argv[1],t+'.txt',t+'.raw'],check=True)
    im=Image.frombytes('RGBA',(W,H),open(t+'.raw','rb').read());os.remove(t+'.raw');os.remove(t+'.txt')
    return im
if __name__=='__main__' and sys.argv[1]=='gelenke':
    for n,p in seen(FIG[sys.argv[2]]).items():print(f'{n:9}{p[0]:.4f} {p[1]:.4f}')
elif __name__=='__main__':
    A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../Resources/Assets.xcassets/Figuren')
    for n in sys.argv[2:] or FIG:
        D=f'{A}/figur-{n}.imageset';os.makedirs(D,exist_ok=True)
        for d in(0,1):render(n,d,{'c':520,'e':900}.get(n[0],700)).save(f'{D}/{n}{"-dunkel" if d else ""}.png',optimize=True)
        json.dump({"images":[{"idiom":"universal","filename":f"{n}.png","scale":"3x"},{"idiom":"universal","filename":f"{n}-dunkel.png","scale":"3x","appearances":[{"appearance":"luminosity","value":"dark"}]}],"info":{"author":"xcode","version":1}},open(D+'/Contents.json','w'),indent=1)
        print(n)
