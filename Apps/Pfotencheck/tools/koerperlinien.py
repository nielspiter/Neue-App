"""Körperlinien der Tierarten: Punkte in einem Feld 320 x 230 (Boden y=220), Blick nach links.
Punkt mit drittem Wert 1 = Ecke. Aufruf: python3 tools/koerperlinien.py Sources/BodyLine.swift"""
T={}
T['dog']=dict(outline=[(17,82),(24,71),(42,65),(55,58),(63,44),(80,33),(100,34),(115,48),(132,64),(156,72),(192,75),(226,75),(248,82),(264,82),(282,66),(296,42),(306,34),(309,46),(300,74),(286,96),(277,112),(277,134),(272,154),(280,172),(277,194),(273,212),(268,220),(247,220),(243,213),(253,205),(257,190),(253,174),(240,162),(227,148),(206,143),(180,151),(153,158),(146,174),(142,196),(140,213),(135,220),(114,220),(110,213),(121,205),(122,186),(117,162),(105,138),(93,116),(81,101),(65,96),(44,98),(27,96),(19,90)],
 lines=[[(84,42),(98,41),(109,54),(111,76),(103,89),(93,83),(87,66),(83,52),(84,42)],
        [(157,158),(162,176),(161,198),(150,214),(153,220),(170,220),(174,213),(175,194),(180,172),(183,152)],
        [(236,160),(234,176),(228,192),(228,206),(217,214),(220,220),(238,220),(242,214)],
        [(28,88),(38,90),(48,87)]],
 eye=(61,64), nose=(20,81))
T['cat']=dict(outline=[(28,84),(33,71),(39,61),(39,37,1),(55,50),(71,49),(86,36,1),(89,58),(98,76),(116,88),(144,93),(178,92),(212,92),(240,99),(258,106),(276,100),(289,80),(291,54),(286,32),(294,22),(304,32),(308,58),(303,90),(288,118),(271,134),(267,154),(272,172),(268,194),(265,212),(260,220),(239,220),(236,213),(246,206),(248,190),(243,176),(230,166),(214,156),(188,157),(160,161),(140,164),(134,180),(131,198),(130,213),(125,220),(106,220),(103,213),(113,206),(114,188),(109,166),(97,146),(84,126),(74,112),(56,109),(39,103),(29,95)],
 lines=[[(146,163),(150,180),(149,200),(139,214),(142,220),(158,220),(162,213),(163,194),(166,176),(170,160)],
        [(226,164),(223,180),(219,194),(219,206),(209,214),(212,220),(230,220),(234,214)],
        [(29,94),(37,97),(45,93)],[(50,89),(70,84)],[(50,94),(71,96)]],
 eye=(48,75), nose=(29,85))
T['rabbit']=dict(outline=[(40,130),(46,113),(60,98),(76,90),(82,70),(87,42),(97,21),(108,16),(115,28),(113,54),(106,78),(103,92),(116,104),(138,102),(170,90),(204,88),(236,100),(258,124),(268,152),(280,158),(286,170),(278,182),(264,186),(254,202),(240,214),(222,220),(176,220),(164,215),(168,207),(180,203),(158,205),(134,207),(124,215),(116,220),(96,220),(91,213),(102,206),(107,192),(98,176),(86,163),(68,157),(52,152),(42,142)],
 lines=[[(106,86),(115,66),(126,42),(137,26),(145,24),(146,38),(139,62),(127,86),(118,102)],
        [(182,203),(170,186),(172,164),(190,148),(214,146)],
        [(44,139),(53,142),(61,137)]],
 eye=(69,118), nose=(42,131))
T['small_pet']=dict(outline=[(30,160),(36,142),(50,126),(70,115),(92,108),(120,95),(158,87),(200,89),(238,102),(266,128),(276,160),(268,188),(252,205),(236,215),(222,220),(202,220),(196,214),(204,207),(180,209),(150,209),(126,209),(120,216),(112,220),(94,220),(90,214),(98,206),(88,196),(66,189),(46,183),(33,173)],
 lines=[[(90,120),(103,109),(117,117),(116,134),(103,142),(92,134),(90,120)],[(34,170),(44,173),(53,168)],[(214,206),(204,190),(208,170),(226,160)]],
 eye=(63,142), nose=(32,161))
T['bird']=dict(outline=[(32,84,1),(48,72),(56,54),(74,39),(97,38),(114,51),(124,72),(146,91),(184,112),(218,138),(254,166),(290,194),(298,204),(286,207),(254,196),(222,187),(196,184),(172,190),(146,188),(120,178),(97,160),(80,136),(71,112),(62,99),(49,94)],
 lines=[[(110,102),(114,130),(134,154),(166,168),(204,172),(238,173)],[(49,72),(54,83),(60,97)],[(140,187),(136,204),(130,218)],[(114,219),(130,218),(146,220)],[(164,190),(162,206),(157,218)],[(142,220),(157,218),(174,220)]],
 eye=(76,61), nose=None)
import math as _m
def _oval(cx,cy,rx,ry,rot):
    r=[]
    for i in range(9):
        a=2*_m.pi*i/8; x,y=rx*_m.cos(a),ry*_m.sin(a); c,d=_m.cos(rot),_m.sin(rot)
        r.append((round(cx+x*c-y*d,1),round(cy+x*d+y*c,1)))
    return r
T['other']=dict(outline=[(160,112),(186,120),(204,144),(224,166),(228,190),(212,206),(190,204),(160,198),(130,204),(108,206),(92,190),(96,166),(116,144),(134,120)],
 lines=[_oval(84,122,17,24,-0.45),_oval(130,76,18,27,-0.12),_oval(190,76,18,27,0.12),_oval(236,122,17,24,0.45)],eye=None,nose=None)
def bez(pts,closed):
    P=[(p[0],p[1]) for p in pts]; C=[len(p)>2 for p in pts]; n=len(P)
    segs=[]
    rng=range(n if closed else n-1)
    def g(i): return P[i%n] if closed else P[max(0,min(n-1,i))]
    def tan(i):
        if C[i%n]: return (0,0)
        a,b=g(i-1),g(i+1); return ((b[0]-a[0]),(b[1]-a[1]))
    import math
    for i in rng:
        p0,p1=g(i),g(i+1); d=math.dist(p0,p1)
        def ctl(i,p,s):
            t=tan(i); l=math.hypot(*t) or 1
            return (p[0]+s*t[0]/l*d*0.36,p[1]+s*t[1]/l*d*0.36)
        segs.append((ctl(i,p0,1),ctl(i+1,p1,-1),p1))
    return P[0],segs
def svgd(pts,closed):
    s,segs=bez(pts,closed); r=f"M{s[0]:.1f} {s[1]:.1f}"
    for a,b,c in segs: r+=f"C{a[0]:.1f} {a[1]:.1f} {b[0]:.1f} {b[1]:.1f} {c[0]:.1f} {c[1]:.1f}"
    return r+("Z" if closed else "")
def svg(k,stroke='#10233A',fill='none',w=2.6,extra=''):
    t=T[k]; o=f'<path d="{svgd(t["outline"],True)}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"/>'
    for l in t['lines']: o+=f'<path d="{svgd(l,False)}" fill="none" stroke="{stroke}" stroke-width="{w*0.75}" stroke-linecap="round" stroke-linejoin="round" opacity=".55"/>'
    e=t['eye']
    if e: o+=f'<circle cx="{e[0]}" cy="{e[1]}" r="3.4" fill="{stroke}"/>'
    if t['nose']: o+=f'<circle cx="{t["nose"][0]+2}" cy="{t["nose"][1]}" r="4" fill="{stroke}"/>'
    return o+extra


# behind: Teile hinter dem Körper (geschlossen), rest = Innenlinien
B={'dog':[1,2],'cat':[0,1],'rabbit':[0],'small_pet':[],'bird':[],'other':[0,1,2,3]}
LEG={'bird':[2,3,4,5]}
def f(v): return ('%g'%v)
def pts(l): return '['+', '.join(f'.init({f(p[0])}, {f(p[1])}{", corner: true" if len(p)>2 else ""})' for p in l)+']'
o='''import CoreGraphics

/// Körperlinien der Tierarten in einem Feld von 320 x 230 Punkten (Boden bei y = 220, Blick nach links).
/// Erzeugt mit `tools/koerperlinien.py`; dort zeichnen, nicht hier.
struct BodyLine {
    struct Knot {
        let x: CGFloat
        let y: CGFloat
        let corner: Bool
        init(_ x: CGFloat, _ y: CGFloat, corner: Bool = false) {
            self.x = x
            self.y = y
            self.corner = corner
        }
        var point: CGPoint { CGPoint(x: x, y: y) }
    }

    static let size = CGSize(width: 320, height: 230)

    let outline: [Knot]
    /// Teile hinter dem Körper: die Beine der anderen Seite, das zweite Ohr.
    let behind: [[Knot]]
    /// Striche außerhalb des Körpers (Vogelbeine).
    let strokes: [[Knot]]
    /// Striche auf dem Körper.
    let inner: [[Knot]]
    let eye: CGPoint?
    let nose: CGPoint?

    static func of(_ species: Species) -> BodyLine {
        switch species {
        case .dog: return dog
        case .cat: return cat
        case .rabbit: return rabbit
        case .small_pet: return smallPet
        case .bird: return bird
        case .other: return other
        }
    }
'''
N=dict(small_pet='smallPet')
for k,t in T.items():
    L=t['lines']; b=B[k]; g=LEG.get(k,[]); inn=[i for i in range(len(L)) if i not in b and i not in g]
    def arr(ix):
        if not ix: return '[]'
        return '[\n            '+',\n            '.join(pts(L[i][:-1] if i in b and tuple(L[i][0][:2])==tuple(L[i][-1][:2]) else L[i]) for i in ix)+'\n        ]'
    p=lambda q:f'CGPoint(x: {f(q[0])}, y: {f(q[1])})' if q else 'nil'
    o+=f'''
    private static let {N.get(k,k)} = BodyLine(
        outline: {pts(t['outline'])},
        behind: {arr(b)},
        strokes: {arr(g)},
        inner: {arr(inn)},
        eye: {p(t['eye'])},
        nose: {p(t['nose'])}
    )
'''
o+='}\n'
import sys
open(sys.argv[1],'w').write(o)
