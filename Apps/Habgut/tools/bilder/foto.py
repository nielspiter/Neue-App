"""Beispiel-Raumfoto fuer Habgut: genau die sieben Sachen aus daten.md. Eigene Modelle, keine fremden Vorlagen."""
import sys,random
import raum as R; from raum import *
R.W=5.7
def lowboard(x,y,w=1.75):
    m=mat('lb','#EDECE8',.4); box('k',(w,.42,.36),(x,y,.36),m,.006)
    for i in (-1,0,1): box('t',(w/3-.012,.015,.335),(x+i*w/3,y-.214,.36),m,.004)
    e=wood('eb','#C79F70','#9C7447',.4,'Z')
    for s in(-1,1):
        for q in(-1,1): tube('b',(x+s*(w/2-.12),y+q*.14,.19),(x+s*(w/2-.08),y+q*.16,0),.018,e,.012)
def tv(x,y,z,w=1.24):
    b=mat('tv','#101114',.35); h=w*.565; box('g',(w,.045,h),(x,y,z+.06+h/2),b,.008); box('s',(w-.02,.004,h-.02),(x,y-.0235,z+.062+h/2),mat('sc','#0B0D11',.08,ior=1.5),.002)
COL=('#8B3A33','#D8CBB2','#2F4C66','#C2A24B','#5D6B56','#E6E0D4','#1F3A4D','#B5603E','#7E93A3','#F0ECE2','#49505A','#9A7B9A')
def regal(x,y,w=.78,h=1.92,d=.3,seed=1,boden=5,buecher=30):
    m=mat('rg','#F3F2EF',.45); t=.024; random.seed(seed)
    for s in(-1,1): box('s',(t,d,h),(x+s*(w/2-t/2),y,h/2),m,.003)
    for i in range(boden+1): box('b',(w-2*t,d,t),(x,y,.06+i*(h-.06-t/2)/boden),m,.002)
    box('r',(w,.008,h),(x,y+d/2-.004,h/2),m,0); f=(h-.06)/boden; ms=[mat('bu%d'%i,c,.6) for i,c in enumerate(COL)]
    n=[8,7,9,8,8]; n=n[seed%5:]+n[:seed%5]
    for i in range(boden):
        z=.075+i*(h-.06-t/2)/boden; xx=x-w/2+t+.02+0; k=n[i]
        for j in range(k):
            tt=random.uniform(.024,.05); hh=random.uniform(.2,f-.075); lean=.0
            box('bu',(tt,random.uniform(.17,.22),hh),(xx+tt/2,y-.02,z+hh/2),random.choice(ms),.003,(0,lean,0)); xx+=tt+.0025
        if i==9: lathe('vase',[(0,0),(.045,0),(.065,.06),(.05,.13),(.025,.16),(.03,.18),(.024,.18),(.02,.15),(0,.02)],mat('va','#5E86A8',.3),(x+w/2-.14,y-.02,z),48)
        if i==9: lathe('sch',[(0,0),(.05,0),(.1,.06),(.095,.06),(.045,.01),(0,.01)],mat('sa','#D9B98A',.5),(x+w/2-.16,y-.02,z),48)
def szene():
    shell(dict(wall='#CFD8D6',floor=('#C59C6E','#9A7148'),win=(1.4,3.2,.86,2.3),dose=3.6,fill=26))
    regal(.62,R.T-.17,seed=1); regal(1.42,R.T-.17,seed=4)
    sofa(weave('so','#9A9893','#86847F'),x=2.92,w=2.0); pillow(weave('k1','#D98E3F','#D98E3F',240,.8),2.27,3.62,.665,.12,64,.46,2); pillow(weave('k2','#3E617F','#3E617F',240,.8),3.6,3.6,.66,-.14,64,.44,7)
    floorlamp(4.18,3.86,'#F3EAD9',mat('lst','#25272B',.4,.6)); tv(4.93,R.T-.045,.92,1.3)
    rug(weave('tp','#8FA3B8','#7B90A6',300,.9,.1),2.95,2.35,2.45,1.6); recttable(wood('ti','#B07C4C','#84552F',.42,'X'),2.95,2.4,1.1,.58,.4)
    tablestuff(2.95,2.4,.402,'#E9E4DA','#3E5563')
if __name__=='__main__':
    szene(); camera(loc=(2.86,-.72,1.42),look=(2.84,4.2,.62),lens=25.2,ratio=.8,width=int(sys.argv[2])); render(sys.argv[1],int(sys.argv[3]),.3)
