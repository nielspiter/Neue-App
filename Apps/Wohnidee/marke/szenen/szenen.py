import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from raum import *
GREY=lambda: weave('grau','#96979A','#7F8084')
BEIN=lambda: mat('bein','#3A3B3E',.4)
RUG=lambda: weave('tp','#BDB8AF','#A7A299',300,.9,.1)
BILD=lambda: frame(1.95,1.62,.42,.32,mat('rah','#33363A',.4),1,('#DCE3E6','#8FA0A8','#5B6D77'))
def zuhause():
    """Was in jedem Stand gleich bleibt: Sofa, Kissen, Teppich, Bild, Decke auf der Lehne, Korb am Fenster, Dinge auf dem Tisch."""
    sofa(GREY(),leg=BEIN()); rug(RUG()); BILD()
    pillow(weave('k','#5E6C7A','#4F5C69'),1.83,3.62,.665,.12,64,.44,2); pillow(weave('k2','#C98F4A','#B47C3A'),3.25,3.6,.655,-.2,60,.42,9)
    decke(); korb()
def decke():
    """Wolldecke ueber der linken Armlehne, leicht schief."""
    m=weave('wolle','#CFC7B8','#B9AF9D',200,.8); x0=2.55-1.06; bm=bmesh.new(); nx,ny=60,24; g=[]
    P=[(.235,.30),(.215,.60),(.17,.648),(.02,.65),(-.022,.60),(-.034,.24)]   # Querschnitt: innen, ueber die Lehne, aussen
    for i in range(nx+1):
        t=i/nx*(len(P)-1); k=min(int(t),len(P)-2); f=t-k; px=P[k][0]*(1-f)+P[k+1][0]*f; pz=P[k][1]*(1-f)+P[k+1][1]*f; row=[]
        for j in range(ny+1):
            u=j/ny; w=.008*math.sin(u*19+t*1.3)+.006*noise.noise(Vector((u*7,t*2,3))); aus=1 if t>3.5 else 0
            row.append(bm.verts.new((x0+px-w*aus-.004,3.42+(u-.5)*.40+.03*t*.25,pz+(w*.6 if 1.5<t<3.8 else 0)-(.03*u if t>4.5 else 0))))
        g.append(row)
    for i in range(nx):
        for j in range(ny): bm.faces.new((g[i][j],g[i][j+1],g[i+1][j+1],g[i+1][j]))
    o=obj('decke',bm,m); s=o.modifiers.new('s','SOLIDIFY'); s.thickness=.014
def korb():
    """Flechtkorb mit Zeitschriften links neben dem Sofa."""
    lathe('korb',[(0,0),(.13,0),(.155,.05),(.165,.24),(.158,.25),(.148,.24),(.14,.05),(0,.03)],weave('kb2','#C2A077','#9E7C52',150,1,.1),(1.02,3.88,0),72)
    random.seed(6)
    for i,c in enumerate(('#E8E4DC','#5B7A8C','#D9B64E','#F1EFEA')): box('heft',(.20,.008+.004*i,.29),(1.0+.012*i,3.82+.035*i,.185),mat('h'+c,c,.45),.001,(-.16+.03*i,.05*(i-1.5),.1*(i-2)))
def tischdinge(z): tablestuff(2.5,2.5,z,'#C9463A','#E9C65B')
def before(wall='#D9C27F'):
    """Vor dem Start."""
    shell(dict(wall=wall)); zuhause(); glasstable(); tischdinge(.44); pendant_small(); dresser(x=4.3,w=.66)
    curve('kabel',[(3.86,T-.02,.3),(3.86,4.22,.1),(3.84,4.2,.006),(3.95,4.12,.006),(4.05,4.0,.006)],.0035,mat('kb','#F1F1EF',.4))
VORHANG=lambda: curtains(weave('leinen','#EDE8DE','#E0DACE',260,.6))
def zwischen():
    """Nach Schritt 1 und 2: Wand gestrichen, Vorhaenge haengen, sonst alles wie vorher."""
    before('#A3AE94'); VORHANG()
def after():
    """Nach allen fuenf Schritten. Nur was in den Schritten steht, ist neu; Kissen, Buecher, Decke und Korb sind dieselben."""
    shell(dict(wall='#A3AE94')); zuhause(); oaktable(); tischdinge(.362); paperlamp(); plant(); VORHANG()
def maske(): before(); masks()
def bed(wall='#EDEDEA'):
    shell(dict(wall=wall,floor=('#A98A6B','#7E6248'))); x,y,w,l=2.45,3.2,1.66,2.1; hb=wood('hb','#C7A277','#A27C52',.45,'X')
    box('kopf',(w+.1,.06,1.02),(x,T-.05,.51),hb,.012); box('rahmen',(w+.06,l,.18),(x,y,.27),hb,.012)
    for s in(-1,1): box('f',(.07,.07,.2),(x+s*.72,y-l/2+.1,.1),hb,.005)
    ma=weave('matr','#F2F1EE','#E9E8E4',300,.3); cushion('matratze',(w,l,.24),ma,(x,y,.46),(0,0,0),2,.05,0,.003,60,9)
    de=weave('decke','#A9B6C4','#97A6B5',220,.5); cushion('decke',(w+.06,1.5,.17),de,(x+.01,y-.28,.555),(0,0,.012),6,.2,0,.013,110,8)
    kw=weave('kw','#F4F3F0','#E9E8E4',260,.4)
    for s in(-1,1): cushion('kk',(.76,.5,.22),kw,(x+s*.41,y+.76,.72),(math.radians(38),0,s*.04),20+s,.5,.08,.013,90,5)
    # Hocker als Nachttisch, nackte Lampe, zu kurze Vorhaenge fehlen noch
    h=wood('ho','#D8C3A2','#BFA57F',.5,'X'); lathe('hs',[(0,0),(.17,0),(.18,.012),(.17,.03),(0,.03)],h,(3.72,3.86,.42),64)
    for i in range(3): a=i*2.094+.4; tube('hb',(3.72+.1*math.cos(a),3.86+.1*math.sin(a),.42),(3.72+.17*math.cos(a),3.86+.17*math.sin(a),0),.013,h)
    box('bu',(.2,.14,.03),(3.7,3.86,.466),mat('bz','#6B4B57',.6),.003,(0,0,.3)); lathe('gl',[(0,0),(.03,0),(.034,.1),(.032,.1),(.028,.008),(0,.008)],mat('gl','#EAF2F2',.02,trans=1),(3.8,3.93,.45),40)
    pendant_small(2.5,2.7); rug(weave('tp','#CFCBC4','#B9B5AD',300,.9,.1),1.0,2.7,.9,1.7)
def bedmaske(): bed(); masks()
# ---- 16 Stile: dieselbe Wohnung, anderer Stil ----
W_=lambda a,b,ax='X': wood('h'+a,a,b,.42,ax)
def st(wall,sofa_,table,lamp,extra=None,rugc=('#E5E1D9','#D3CEC4'),cur=None,pil=(),art=(3,('#EFEBE3','#39505E','#C9825F')),shellk={},sofak={},rugk={},side='#F1F0ED',fr='#C39C6D'):
    shell(dict(wall=wall,side=side,**shellk)); sofa(weave('so',*sofa_),**sofak); rug(weave('tp',*rugc,300,.9,.1),**rugk); table(); lamp()
    if cur: curtains(weave('vo',*cur,260,.6))
    pos=[(1.83,3.62,.665,.12,64,.48,2),(3.24,3.6,.66,-.14,64,.46,7),(2.2,3.55,.64,-.1,58,.4,5)]
    for p,c in zip(pos,pil): pillow(weave('k'+c,c,c,240,.8),*p)
    if art:
        fm=W_(fr,fr) if fr!='#222427' else mat('fr',fr,.4); frame(2.08,1.62,.5,.68,fm,art[0],art[1]); frame(2.72,1.62,.5,.68,fm,2,('#F1EDE5',art[1][1]))
    if extra: extra()
def T_(m=None,**k):
    def f(): oaktable(m=m() if m else None,**k); tablestuff(2.5,2.5,k.get('h',.36)+.002,'#E9E4DA','#3E5563')
    return f
def R_(c1,c2,**k):
    def f(): recttable(W_(c1,c2),**k); tablestuff(2.5,2.5,k.get('h',.4)+.002,'#E9E4DA','#3E5563')
    return f
def scandinavian(): st('#F0EFEC',('#C9CCCC','#B4B8B9'),T_(),lambda:dome(mat('we','#F3F2EF',.5)),lambda:plant(pot='#F0EFEB'),cur=('#F3F1EC','#E6E3DC'),pil=('#7E93A3','#F2EFE8','#D8C7AE'),art=(3,('#EFEDE8','#7E93A3','#DDB8A0')))
def japandi(): st('#DAD5CA',('#E6E1D6','#D6D0C3'),R_('#8A6646','#694A31',w=1.1,h=.33,shelf=False),paperlamp,lambda:(slats(),plant(pot='#3B3A37',n=26)),pil=('#A7AD98','#4A4B47'),art=None,sofak=dict(kind='frame',leg=W_('#A47B52','#835D3A','Z')))
def industrial(): st('#EEEEEE',('#6E4730','#5C3A26'),R_('#8E6848','#5C412C',legm=mat('st','#1D1F22',.45,.8)),lambda:dome(mat('sw','#222427',.5,.2),r=.26),bookcase,rugc=('#6F7276','#5D6064'),pil=('#B9BCBE','#3D434A'),art=None,shellk=dict(brick=('#9C5A45','#A9654E','#8C4E3C','#B2745C'),frame='#26282B',grid=True,radiator=True,floor=('#9C8265','#6F573F')))
def country(): st('#DCE3DE',('#ECE8DF','#DDD8CC'),R_('#BE9566','#93693F',h=.42),lambda:dome(weave('korb','#CDA873','#AE8650',160,1,.1),r=.27),lambda:(dresser(m=mat('ko','#9DB3AC',.5)),paneel('#DCE3DE')),cur=('#C9D3D6','#B6C3C8'),pil=('#7C93A0','#C98D7C','#EFEAE0'),rugc=('#D9D3C4','#C6BFAE'),rugk=dict(stripes=weave('sf','#9DB0B6','#8CA0A7',300,.9,.1)),art=(1,('#E9ECE8','#A9B9A6','#7C93A0')))
def modern(): st('#E9EAEB',('#5E6469','#4F5559'),lambda:(lathe('t',[(0,0),(.42,0),(.43,.012),(.42,.024),(0,.024)],mat('mar','#F1F0EE',.12,mix=('#B9BBBD',2.5,.6)),(2.5,2.5,.34),96),[tube('b',(2.5+.1*math.cos(a),2.5+.1*math.sin(a),.34),(2.5+.34*math.cos(a),2.5+.34*math.sin(a),0),.012,mat('sw','#1F2124',.4,.6)) for a in (.4,2.5,4.6)],tablestuff(2.5,2.5,.366,'#E8502E','#F2F2F0')),lambda:dome(mat('sw2','#1F2124',.35),z=1.95,r=.2),lambda:plant(pot='#26282B'),rugc=('#EDEDEB','#DEDEDB'),pil=('#E8502E','#C9CCCE'),art=(3,('#F4F4F2','#1F2124','#E8502E')),fr='#222427',shellk=dict(floorkind='stone',floor=('#C9CCCE','#B7BBBE'),frame='#26282B'))
def boho(): st('#F0E6DC',('#EFE6D8','#E2D7C5'),T_(lambda:W_('#A9764A','#7D5333'),drum=True,r=.36,h=.34),lambda:dome(weave('korb','#CDA06A','#A97C45',150,1,.1),r=.31),lambda:(plant(basket=True,h=1.75,n=40),pouf()),rugc=('#EFE6D6','#E0D5C1'),pil=('#C4653F','#8A9068','#DDA94B'),art=(1,('#F1E6D8','#D79A78','#B5603E')),sofak=dict(kind='frame'))
def midcentury(): st('#D3DEDA',('#2F7A75','#276864'),T_(lambda:W_('#8D5A35','#66391D')),lambda:sputnik(),lambda:(dresser(m=W_('#9C6539','#74441F')),armchair(weave('se','#D9A032','#C68E25'))),rugc=('#E3D3B4','#D3C19E'),pil=('#E0A234','#D66F3C'),art=None and 0,sofak=dict(kind='frame',leg=W_('#8D5A35','#66391D','Z'))); mirror()
def minimal(): st('#F2F1EF',('#E4E3E0','#D8D7D3'),T_(None,drum=True,r=.4,h=.32),lambda:dome(mat('we','#F3F2EF',.5),r=.17,z=1.95),lambda:tree_round(pot='#E4E2DD'),rugc=('#EEECE8','#E4E2DD'),pil=('#CFCDC8',),art=None)
def classic(): st('#5D7186',('#E9E5DC','#DAD5CA'),R_('#7B4C2E','#55301A',h=.43),lambda:sputnik('#B8914E'),lambda:(armchair(weave('se','#9A3B40','#873236'),x=.98,y=3.4),mirror(2.4,1.6,.38),paneel2('#5D7186')),cur=('#EFEBE2','#E1DCD1'),rugc=('#8C3E42','#77343A'),pil=('#C39A4C','#5D7186'),art=None,shellk=dict(floor=('#A5744A','#7A5030')))
def mediterranean(): st('#F6F2EA',('#F4F1EA','#E8E3D8'),T_(lambda:mat('stein','#E9E3D6',.7,mix=('#D9CFBC',8,.7)),drum=True,r=.38,h=.33),lambda:dome(weave('korb','#CDA06A','#A97C45',150,1,.1),r=.29),lambda:(tree_round(),shelf(W_('#B98B5C','#8A6440'))),rugc=('#EFE9DC','#DFD7C6'),rugk=dict(stripes=weave('sb','#5E8FB3','#4F7FA2',300,.9,.1)),pil=('#2F6C9C','#E2B04A','#2F6C9C'),art=None,shellk=dict(floorkind='stone',floor=('#C77E58','#B26B47')))
def artdeco(): st('#1F4C4A',('#C98791','#B8747F'),lambda:(lathe('t',[(0,0),(.42,0),(.42,.02),(0,.02)],mat('mar','#F1F0EE',.1,mix=('#A9ABAD',2.5,.7)),(2.5,2.5,.38),96),lathe('fu',[(0,0),(.2,0),(.2,.015),(.05,.05),(.05,.36),(.2,.38)],mat('gold','#C6A15A',.28,1),(2.5,2.5,0),64),tablestuff(2.5,2.5,.402,'#1F4C4A','#C6A15A')),lambda:kugeln(),lambda:mirror(2.4,1.62,.4),cur=('#1B3F3E','#163433'),rugc=('#E9E2D4','#D9D0BE'),pil=('#C6A15A','#1F4C4A'),art=None,shellk=dict(floor=('#6E4A33','#4A2E1D')),side='#E9E4DA')
def natural(): st('#DDE1D3',('#EFECE3','#E1DDD1'),T_(),lambda:dome(weave('korb','#CDA873','#AE8650',160,1,.1),r=.26),lambda:(plant(h=1.8,n=46),shelf(W_('#C39C6D','#9C7447')),lathe('kl',[(0,0),(.1,0),(.12,.2),(0,.18)],mat('tt','#D8CFBE',.7),(.7,3.7,0))),cur=('#F1EEE6','#E3DFD4'),pil=('#7F9470','#C7AE86'),art=None)
def coastal(): st('#EFF3F4',('#5F87A5','#4F7693'),R_('#D5C3A4','#B8A27E',h=.4),paperlamp,lambda:(tree_round(pot='#DCE6EA'),paneel('#F1F4F5')),cur=('#F6F6F3','#EAEAE6'),rugc=('#F0EEE8','#E3E0D8'),rugk=dict(stripes=weave('sb','#8FB2C6','#7EA3B9',300,.9,.1)),pil=('#F2F0EA','#BCD0DB','#F2F0EA'),art=(1,('#EEF2F2','#A9C5D3','#3F6F90')))
def cozy(): st('#DDB9A8',('#C98F78','#B87D67'),T_(lambda:W_('#8D5A35','#66391D')),lambda:floorlamp(4.1,3.7),lambda:shelf(W_('#8D5A35','#66391D')),cur=('#B8604A','#A5523E'),rugc=('#EDE0D2','#DFD0BF'),pil=('#F0E4D6','#9A3F2E','#E3B48C'),art=None,shellk=dict(floor=('#A5744A','#7A5030')))
def colorful(): st('#F2C14B',('#6B55B8','#5B46A6'),T_(lambda:mat('gr','#2FA08A',.35),drum=True,r=.36,h=.33),lambda:dome(mat('or','#F0684A',.35),r=.25),lambda:plant(pot='#E25C8A'),rugc=('#CFE3EE','#BED6E4'),pil=('#F2C14B','#E25C8A','#2FA08A'),art=(3,('#FFFFFF','#2D5BD0','#F0684A')))
def loft(): st('#A9ACAE',('#8C5A3A','#774A2E'),R_('#8E6848','#5C412C',legm=mat('st','#1D1F22',.45,.8)),lambda:floorlamp(4.1,3.7,m=mat('st3','#1D1F22',.45,.8)),None,rugc=('#48525C','#3B444D'),pil=('#C9CCCE','#33424F'),art=(1,('#E9E6DF','#8A8F93','#2A3036')),fr='#222427',shellk=dict(frame='#26282B',grid=True,floor=('#8E6C4C','#644830')))
def slats():
    m=W_('#B08558','#8A6239','Z')
    for i in range(24): box('l',(.034,.03,H),(3.35+i*.057,T-.016,H/2),m,.003)
def paneel(c):
    m=mat('pan',c,.6)
    for i in range(34): box('p',(.134,.014,1.05),(.07+i*.138,T-.007,.6),m,.004)
    box('pl',(W,.035,.035),(W/2,T-.017,1.14),m,.006)
def paneel2(c):
    m=mat('pan',c,.6)
    for x in (.8,2.4,4.0):
        for a,b,s in ((x-.68,1.55,'v'),(x+.68,1.55,'v'),(x,.72,'h'),(x,2.38,'h')): box('p',(.03,.018,1.69) if s=='v' else (1.39,.018,.03),(a,T-.009,b),m,.006)
def pouf(): lathe('pouf',[(0,0),(.2,0),(.27,.1),(.27,.22),(.2,.32),(0,.34)],weave('po','#C98F5A','#B47C48',160,1),(3.75,2.6,0),64)
def sputnik(c='#C6A15A'):
    g=mat('gold',c,.28,1); b=mat('bi','#FFF1D8',.3,emit=('#FFD9A0',5)); q=Vector((3.3,3.0,1.98)); tube('st',(q.x,q.y,H),q,.007,g); lathe('m',[(0,-.045),(.04,-.02),(.04,.02),(0,.045)],g,q,32)
    for i in range(10):
        a=i*2.399; z=1-2*(i+.5)/10; r=(1-z*z)**.5; d=Vector((r*math.cos(a),r*math.sin(a),z)); tube('s',q,q+d*.25,.005,g); lathe('k',[(0,-.028),(.02,-.02),(.028,0),(.02,.02),(0,.028)],b,q+d*.27,24)
    light('POINT',q,8,'#FFD9A6',.15)
def kugeln():
    g=mat('gold','#C6A15A',.28,1); b=mat('bi','#FFF6E6',.25,emit=('#FFE3B8',2.2))
    for x,z in((3.05,2.0),(3.3,1.78),(3.55,1.95)): tube('k',(x,3.1,H),(x,3.1,z+.1),.003,g); lathe('ku',[(0,-.1)]+[(.1*math.sin(a),-.1*math.cos(a)) for a in [i*math.pi/16 for i in range(1,16)]]+[(0,.1)],b,(x,3.1,z),40)
    light('POINT',(3.3,3.1,1.7),9,'#FFD9A6',.2)
S=dict(vorher=before,vorher_weiss=lambda: before('#EDEDEA'),zwischenstand=zwischen,nachher=after,maske=maske,bett=bed,bettmaske=bedmaske); S.update({n:globals()[n] for n in 'scandinavian japandi industrial country modern boho midcentury minimal classic mediterranean artdeco natural coastal cozy colorful loft'.split()})
if __name__=='__main__':
    a=sys.argv; S[a[1]](); camera(width=int(a[3]) if len(a)>3 else 900); render(a[2],int(a[4]) if len(a)>4 else 96,float(a[5]) if len(a)>5 else .28)
