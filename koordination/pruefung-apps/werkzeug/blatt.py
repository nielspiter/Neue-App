import json,os,re,random
from PIL import Image,ImageDraw,ImageFont
from concurrent.futures import ProcessPoolExecutor
L=json.load(open('liste.json')); F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',s)
bad=re.compile(r'dunkel|gro(e|ss)|alt-|-alt|^a\d?-|^[a-z]{2}-|^s?[a-z]{2}-\d|^L-|-(en|fr|es|it|pt|nl|pl)(-|$)|zustimmung|fragebogen|begruess|franzoes|polnisch|oesterreich|haarlinie|kuehlbogen|store-(?!de)|willkommen')
start=re.compile(r'heute|start|uebersicht|fluege|depot|karte|woche|pult|monat|eingang|akte|stapel|ordner|garage|nacht|entdecken|training|schrank|pruefen|tisch|zuhause|wache|fristen|zettel|befund|rechnungen|wasser|liste')
def pick(a,fs):
    n=[(f,f[len(a)+1:-4]) for f in fs]; g=[x for x in n if not bad.search(x[1])] or n
    g.sort(key=lambda x:(int(re.match(r'(\d+)',x[1])[1]) if re.match(r'\d+',x[1]) else 50,x[1]))
    pay=[x for x in g if 'bezahl' in x[1]][:1]; g=[x for x in g if 'bezahl' not in x[1]]
    st=next((x for x in g if start.search(x[1])),g[0] if g else n[0]); 
    rest=[x for x in g if x!=st][:7]
    return st,[st]+rest[:7-len(pay)+0]+pay
def sheet(it):
    a,r,t,fs=it
    if not fs: return None
    st,p=pick(a,fs); W=330; im=[]
    for f,n in p:
        i=Image.open(f'{a}/{f}').convert('RGB'); i=i.resize((W,int(i.height*W/i.width))); im.append((i,n))
    H=max(i.height for i,_ in im); o=Image.new('RGB',(len(im)*(W+14),H+30),'#777'); d=ImageDraw.Draw(o)
    for k,(i,n) in enumerate(im): o.paste(i,(k*(W+14)+7,26)); d.text((k*(W+14)+10,4),n,font=F(15),fill='white')
    o.save(f'blatt-{a}.jpg',quality=82); return a,st[0]
with ProcessPoolExecutor(8) as p: S=[x for x in p.map(sheet,L) if x]
for q in range(0,len(S),14):
    W=250; ims=[(a,Image.open(f'{a}/{f}').convert('RGB')) for a,f in S[q:q+14]]; h=545
    o=Image.new('RGB',(7*(W+10),2*(h+24)),'#777'); d=ImageDraw.Draw(o)
    for k,(a,i) in enumerate(ims):
        i=i.resize((W,int(i.height*W/i.width))).crop((0,0,W,h)); x,y=(k%7)*(W+10)+5,(k//7)*(h+24); o.paste(i,(x,y+20)); d.text((x+3,y+2),a,font=F(14),fill='white')
    o.save(f'start-{q//14}.jpg',quality=84)
print(len(S))
