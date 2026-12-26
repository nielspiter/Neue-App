"""Moebel fuer das Modell der Wohnung: schraeg von oben, ein Blau in vier Toenen, durchsichtiger Grund mit Bodenschatten.
python moebel.py <stueck|alle> <ordner> [px je Meter] [dunkel]"""
import sys,random,json,os
import raum as R; from raum import *
A=sys.argv; WAHL,O=A[1],A[2]; PPM=int(A[3]) if len(A)>3 else 200; DK=len(A)>4
E=math.radians(48)               # Blick 48 Grad ueber dem Boden: Tiefe x sin, Hoehe x cos
P=dict(tief='#1F4E8C',mittel='#4B7DBD',hell='#9DBDE2',blass='#DCE8F6') if not DK else dict(tief='#3E6FAE',mittel='#6B9AD6',hell='#A9C8EE',blass='#DDE9F8')
def M(k,r=.75): return mat(k,P[k],r)
def sofa_():
    m=M('mittel',.9); sofa(m,0,0,2.1,M('tief')); pillow(M('blass',.9),-.6,-.12,.66,.12,64,.46,2); pillow(M('tief',.9),.62,-.12,.66,-.14,64,.44,7)
def tisch(): recttable(M('mittel'),0,0,1.15,.62,.42)
def esstisch():
    box('p',(1.6,.85,.05),(0,0,.74),M('mittel'),.012)
    for s in(-1,1):
        for q in(-1,1): box('b',(.06,.06,.72),(s*.7,q*.33,.36),M('mittel'),.004)
    for x in(-.42,.42):
        for q in(-1,1):
            box('s',(.42,.42,.05),(x,q*.62,.45),M('hell'),.015); box('l',(.42,.04,.42),(x,q*.83,.7),M('hell'),.015)
            for a in(-1,1):
                for b in(-1,1): box('b',(.03,.03,.44),(x+a*.18,q*.62+b*.18,.22),M('hell'),.003)
def regal(seed=1):
    w,h,d=.8,1.75,.32; m=M('blass'); t=.03; random.seed(seed)
    for s in(-1,1): box('s',(t,d,h),(s*(w/2-t/2),0,h/2),m,.003)
    # Fuenf Faecher wie auf dem Beispielfoto.
    for i in range(6): box('b',(w-2*t,d,t),(0,0,.06+i*(h-.075)/5),m,.002)
    box('r',(w,.01,h),(0,d/2,h/2),m,0)
    for i in range(5):
        z=.075+i*(h-.075)/5; x=-w/2+t+.01
        for j in range(8 if i%2 else 7):
            a=random.uniform(.045,.08); b=random.uniform(.19,.27); box('bu',(a,.22,b),(x+a/2,-.02,z+b/2),M(random.choice(('tief','mittel','hell','tief'))),.004); x+=a+.004
            if x>w/2-.12: break
def tv():
    """Haengt an der Wand; der Ursprung liegt auf dem Boden an der Wand."""
    w=1.3; h=.74; box('g',(w,.05,h),(0,-.03,.95+h/2),mat('ra',P['tief' if not DK else 'hell'],.4),.012); o=box('sc',(w-.05,.004,h-.05),(0,-.057,.95+h/2),mat('sch','#12294A' if not DK else '#25508C',.25),.002)
    for o in D.objects:
        if o.type=='MESH': o.visible_shadow=False
def lampe():
    """Dreibein wie auf dem Beispielfoto."""
    t=M('tief')
    for i in range(3): a=i*2*math.pi/3+.4; tube('b',(0,0,1.32),(.27*math.cos(a),.27*math.sin(a),0),.017,t)
    lathe('sch',[(.19,0),(.15,.3),(0,.3),(0,.28),(.14,.28),(.18,0)],M('hell',.9),(0,0,1.28)).visible_shadow=False
def teppich():
    """Eine Flaeche mit hellen Fransen an den kurzen Seiten."""
    box('t',(2.4,1.65,.02),(0,0,.01),M('hell',.95),.008); f=M('blass',.95)
    for s in(-1,1):
        for i in range(42): box('f',(.055,.018,.006),(s*1.225,-.805+i*1.61/41,.006),f,0)
def bett():
    m=M('mittel'); w,l=1.8,2.05; box('k',(w+.1,.08,1.0),(0,l/2+.04,.5),m,.02); box('r',(w+.06,l,.22),(0,0,.24),m,.02); cushion('ma',(w,l-.02,.24),M('blass',.9),(0,0,.42),(0,0,0),2,.05,0,.003,50,9)
    cushion('de',(w+.08,1.38,.16),M('mittel',.95),(0,-.31,.52),(0,0,0),6,.2,0,.012,80,8)
    for s in(-1,1): cushion('ki',(.76,.46,.2),M('blass',.9),(s*.43,.72,.6),(math.radians(24),0,0),20+s,.5,.08,.01,60,5)
def schrank():
    m=M('mittel'); box('k',(1.7,.6,1.85),(0,0,.95),m,.008)
    for i in(-1,0,1): box('t',(.55,.02,1.72),(i*.56,-.305,.97),M('hell'),.008); box('g',(.02,.03,.3),(i*.56+(.2 if i<1 else -.2),-.33,1.0),M('tief'),.004)
def schreibtisch(leer=False):
    m=M('hell'); box('p',(1.5,.75,.045),(0,0,.74),m,.012)
    for s in(-1,1): box('b',(.07,.07,.72),(s*.62,.1,.36),M('tief'),.005); box('f',(.07,.66,.04),(s*.62,0,.02),M('tief'),.005)
def laptop():
    t=mat('sch','#12294A' if not DK else '#1B355C',.3); box('u',(.46,.32,.02),(0,-.05,.01),M('blass',.4),.006); box('d',(.46,.02,.31),(0,.14,.165),M('blass',.4),.006,(math.radians(-14),0,0)); box('d2',(.42,.004,.27),(0,.126,.166),t,.002,(math.radians(-14),0,0)); box('ta',(.4,.14,.004),(0,-.0,.021),t,.001)
def ring():
    """Schmuck: eine offene Schatulle."""
    box('u',(.42,.32,.16),(0,0,.08),M('tief'),.02); box('i',(.36,.26,.02),(0,0,.165),M('blass',.9),.006); box('d',(.42,.03,.3),(0,.16,.3),M('tief'),.02,(math.radians(-12),0,0)); lathe('r',[(.07,-.014),(.09,0),(.07,.014),(.056,0),(.07,-.014)],mat('go','#FFFFFF',.2),(0,-.01,.24),48,(math.radians(80),0,0))
def kommode():
    m=M('hell'); box('k',(1.1,.46,.8),(0,0,.46),m,.01)
    for i in range(3):
        box('l',(1.04,.02,.23),(0,-.235,.2+i*.255),M('blass'),.006)
        for s in(-1,1): box('g',(.14,.02,.02),(s*.26,-.255,.2+i*.255),M('tief'),.004)
def herd():
    box('k',(1.8,.6,.86),(0,0,.45),M('blass'),.006); box('p',(1.84,.64,.04),(0,0,.9),M('mittel'),.006)
    for i in(-1,0,1): box('t',(.57,.015,.76),(i*.6,-.305,.46),M('hell') if i else mat('of','#12294A',.3),.006)
    for x in(-.14,.14):
        for y in(-.12,.12): lathe('pl',[(0,0),(.1,0),(.1,.01),(0,.012)],mat('hp','#12294A',.4),(x,y,.92))
    lathe('topf',[(0,0),(.12,0),(.13,.16),(.0,.17)],M('tief',.4),(.62,.02,.92)); box('griff',(.34,.03,.02),(.62,.02,1.06),M('tief'),.005)
def buecher():
    random.seed(3); x=-.42
    for i in range(9):
        a=random.uniform(.07,.11); b=random.uniform(.34,.48); box('bu',(a,.3,b),(x+a/2,0,b/2),M(('tief','hell','mittel','tief','blass','mittel','tief','hell','mittel')[i]),.006); x+=a+.004
    box('li',(.44,.3,.08),(.72,-.02,.04),M('mittel'),.006); box('li2',(.4,.28,.07),(.71,-.03,.115),M('blass'),.006); box('li3',(.36,.26,.08),(.73,-.02,.19),M('tief'),.006)
def tuer():
    m=M('mittel',.6); w=.98; h=2.02
    for s in(-1,1): box('z',(.1,.12,h+.1),(s*(w/2+.05),-.04,(h+.1)/2),M('hell'),.01)
    box('z',(w-.002,.115,.1),(0,-.04,h+.049),M('hell'),.004); box('bl',(w,.06,h),(0,-.03,h/2),m,.004)
    for z,k in((1.48,.78),(.52,.72)): box('f',(w-.3,.02,k),(0,-.062,z),M('tief',.7),.012); box('f2',(w-.36,.02,k-.06),(0,-.066,z),m,.012)
    g=M('blass',.3); box('sc',(.05,.012,.22),(.38,-.066,1.0),g,.004); tube('kl',(.38,-.07,1.05),(.38,-.12,1.05),.013,g); tube('kl',(.39,-.12,1.05),(.25,-.12,1.05),.013,g); lathe('zy',[(0,0),(.018,0),(.018,.02),(0,.022)],M('tief',.4),(.38,-.072,.94),24,(math.pi/2,0,0))
    box('ma',(1.0,.55,.02),(0,-.5,.012),M('tief',.95),.006); box('ma2',(.9,.45,.004),(0,-.5,.024),M('mittel',.95),.002)
    for o in D.objects:
        if o.type=='MESH' and not o.name.startswith('ma'): o.visible_shadow=False
def kiste():
    """Fuer alles ohne eigene Form: ein Umzugskarton mit offenen Klappen."""
    m=M('hell',.85); i=M('mittel',.9); box('b',(.7,.5,.02),(0,0,.02),i,0)
    for s in(-1,1):
        box('w',(.02,.5,.45),(s*.35,0,.235),m,.002); box('l',(.72,.02,.45),(0,s*.25,.235),m,.002)
        box('k',(.24,.5,.012),(s*.455,0,.415),M('blass',.85),.002,(0,s*math.radians(24),0))
    box('k',(.7,.2,.012),(0,-.335,.41),M('blass',.85),.002,(math.radians(28),0,0)); box('st',(.12,.004,.45),(0,-.262,.235),M('blass',.6),0)
def sessel():
    m=M('mittel',.9); d=M('tief'); box('u',(.84,.76,.16),(0,0,.24),m,.05); cushion('s',(.6,.62,.2),m,(0,-.05,.4),(0,0,0),4,.1,0,.004,40,6)
    box('r',(.8,.16,.6),(0,.33,.56),m,.06,(math.radians(-8),0,0)); [box('a',(.14,.74,.36),(s*.38,0,.42),m,.05) for s in(-1,1)]; pillow(M('blass',.9),0,.16,.62,0,58,.42,5)
    for s in(-1,1):
        for q in(-1,1): tube('f',(s*.33,q*.3,.18),(s*.36,q*.33,0),.018,d,.012)
def waschmaschine():
    box('k',(.62,.6,.86),(0,0,.44),M('blass'),.02); box('bl',(.58,.012,.12),(0,-.303,.79),M('hell'),.004); t=mat('gl','#12294A',.2)
    lathe('ri',[(.23,-.012),(.25,0),(.23,.02),(.17,.02),(.17,-.012),(.23,-.012)],M('mittel',.4),(0,-.312,.44),64,(math.pi/2,0,0)); lathe('gl',[(0,.012),(.17,.012),(.17,0),(0,0)],t,(0,-.304,.44),64,(math.pi/2,0,0))
    lathe('kn',[(0,0),(.035,0),(.035,.03),(0,.03)],M('tief'),(.2,-.306,.79),32,(math.pi/2,0,0))
S=dict(kiste=kiste,sessel=sessel,waschmaschine=waschmaschine,tuer=tuer,buecher=buecher,sofa=sofa_,tisch=tisch,esstisch=esstisch,regal=regal,regal2=lambda:regal(6),tv=tv,lampe=lampe,teppich=teppich,bett=bett,schrank=schrank,schreibtisch=schreibtisch,laptop=laptop,ring=ring,kommode=kommode,herd=herd)
RAHMEN=(3.1,3.4)                 # Meter im Bild, danach auf den Inhalt beschnitten; Ursprung bleibt vermerkt
def aufnahme(n,pfad):
    for o in list(D.objects): D.objects.remove(o)
    for m in list(D.materials): D.materials.remove(m)
    S[n]()
    b=box('grund',(12,12,.02),(0,0,-.011),mat('gr','#FFFFFF',1),0); b.is_shadow_catcher=True
    w=D.worlds.get('w') or D.worlds.new('w'); C.scene.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=.7
    light('SUN',(0,0,5),2.5,'#FFFFFF',.35,(math.radians(-9),math.radians(-11),0))
    c=D.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=max(RAHMEN); o=D.objects.new('c',c); C.collection.objects.link(o); C.scene.camera=o
    v=Vector((0,-math.cos(E),math.sin(E))); o.location=v*20+Vector((0,0,0)); o.rotation_euler=(math.pi/2-E,0,0); c.shift_y=.16
    r=C.scene.render; r.film_transparent=True; r.resolution_x=int(RAHMEN[0]*PPM); r.resolution_y=int(RAHMEN[1]*PPM); r.resolution_percentage=100
    s=C.scene; s.render.engine='CYCLES'; s.cycles.samples=28; s.cycles.use_denoising=True; s.cycles.max_bounces=4; s.view_settings.view_transform='Standard'; r.image_settings.file_format='PNG'; r.image_settings.color_mode='RGBA'; r.filepath=pfad.replace('.png','_schatten.png')
    teile=[o for o in D.objects if o.type=='MESH' and o!=b]
    for o in teile: o.visible_camera=False
    bpy.ops.render.render(write_still=True)
    for o in teile: o.visible_camera=True
    D.objects.remove(b); s.cycles.samples=64; r.filepath=pfad; bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    for n in (S if WAHL=='alle' else WAHL.split(',')): aufnahme(n,f'{O}/{n}.png')
