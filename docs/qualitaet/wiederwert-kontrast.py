# Kontrastrechnung für Wiederwert (Leitfaden Frage 27). Aufruf: python3 docs/qualitaet/wiederwert-kontrast.py
# Kontrastrechnung (WCAG 2.x) für die in Wiederwert selbst gesetzten Farben.
def lin(v): return v/12.92 if v<=0.03928 else ((v+0.055)/1.055)**2.4
def L(c):
    r,g,b=[x/255 for x in c]; return 0.2126*lin(r)+0.7152*lin(g)+0.0722*lin(b)
def cr(a,b):
    la,lb=L(a),L(b); hi,lo=max(la,lb),min(la,lb); return (hi+0.05)/(lo+0.05)
def hexc(h): return ((h>>16)&255,(h>>8)&255,h&255)
def mix(c,bg,a): return tuple(round(c[i]*a+bg[i]*(1-a)) for i in range(3))
def lifted(c,target=0.26):
    r,g,b=[x/255 for x in c]
    def lum(r,g,b): return 0.2126*lin(r)+0.7152*lin(g)+0.0722*lin(b)
    if lum(r,g,b)>=target: return c
    s=0;res=(r,g,b)
    while lum(*res)<target and s<1:
        s+=0.05; res=(r+(1-r)*s,g+(1-g)*s,b+(1-b)*s)
    return tuple(round(x*255) for x in res)

WHITE=(255,255,255); BLACK=(0,0,0)
LBG=(242,242,247)       # systemGroupedBackground hell
DBG=(0,0,0)             # systemGroupedBackground dunkel
LCARD=WHITE             # secondarySystemGroupedBackground hell
DCARD=(28,28,30)        # secondarySystemGroupedBackground dunkel
LSEC=(60,60,67,0.60)    # secondaryLabel hell (60 % von 3C3C43)
DSEC=(235,235,245,0.60) # secondaryLabel dunkel
def sec(bg,dark):
    c,a=((235,235,245),0.60) if dark else ((60,60,67),0.60)
    return mix(c,bg,a)

acc=hexc(0x5B3DF5); acc_d=lifted(acc)
rows=[]
def add(name,fg,bg,mode,need=4.5,note=""):
    rows.append((name,mode,fg,bg,cr(fg,bg),need,note))

# Akzent als Text/Symbol
add("Akzent (Text, Textknöpfe) auf Karte",acc,LCARD,"hell")
add("Akzent auf Seitengrund",acc,LBG,"hell")
add("Akzent (vom Kern aufgehellt) auf Karte",acc_d,DCARD,"dunkel")
add("Akzent (aufgehellt) auf Seitengrund",acc_d,DBG,"dunkel")
# Haupttaste: onAccent auf Akzent
add("Haupttaste: Weiß auf Akzent",WHITE,acc,"hell")
add("Haupttaste: Weiß auf aufgehelltem Akzent (Ist)",WHITE,acc_d,"dunkel")
add("Haupttaste: Schwarz auf aufgehelltem Akzent (Soll)",BLACK,acc_d,"dunkel")
# openText
ot_l=(round(.66*255),round(.29*255),0); ot_d=(255,round(.70*255),round(.25*255))
add("openText (Orange „offen“) auf Karte",ot_l,LCARD,"hell")
add("openText auf Seitengrund",ot_l,LBG,"hell")
add("openText auf Karte",ot_d,DCARD,"dunkel")
add("openText auf Seitengrund",ot_d,DBG,"dunkel")
# Zweittext
add("Zweittext (secondary) auf Karte",sec(LCARD,False),LCARD,"hell")
add("Zweittext auf Seitengrund",sec(LBG,False),LBG,"hell")
add("Zweittext auf Karte",sec(DCARD,True),DCARD,"dunkel")
add("Zweittext auf Seitengrund",sec(DBG,True),DBG,"dunkel")
# System-Grün/Rot/Orange als Text (iOS 17: hell / dunkel)
sg_l,sg_d=(52,199,89),(48,209,88)     # systemGreen
sr_l,sr_d=(255,59,48),(255,69,58)     # systemRed
so_l,so_d=(255,149,0),(255,159,10)    # systemOrange
for nm,l,d in (("systemGreen (Haken, Urteil „günstig“)",sg_l,sg_d),("systemRed (Urteil „zu teuer“)",sr_l,sr_d),("systemOrange (Symbole)",so_l,so_d)):
    add(nm+" auf Karte",l,LCARD,"hell",3.0,"Symbol: 3:1")
    add(nm+" auf Karte",d,DCARD,"dunkel",3.0,"Symbol: 3:1")
# Teilen-Karte (immer Weiß, Hell/Dunkel gleich)
add("Teilen-Karte: Schwarz 60 % (Marke)",mix(BLACK,WHITE,.6),WHITE,"beide")
add("Teilen-Karte: Schwarz 75 % (Mängel, Spanne)",mix(BLACK,WHITE,.75),WHITE,"beide")
add("Teilen-Karte: „Wiederwert“ in Akzent",acc,WHITE,"beide")
# Akzent-Flächen mit Text darauf
add("Text auf Akzent 10 % (Fotoplatzhalter-Symbol)",acc,mix(acc,LCARD,.1),"hell",3.0,"Symbol: 3:1")
add("Text auf Orange 8 % (Hinweiskarte): openText",ot_l,mix((255,149,0),LCARD,.08),"hell")
add("Text auf Orange 8 % (Hinweiskarte): openText",ot_d,mix((255,159,10),DCARD,.08),"dunkel")

def h(c): return "#%02X%02X%02X"%c
quiet_l=(round(.40*255),round(.40*255),round(.42*255)); quiet_d_card=sec(DCARD,True); quiet_d_bg=sec(DBG,True)
good_l=(round(.10*255),round(.41*255),round(.18*255)); good_d=(round(.19*255),round(.82*255),round(.35*255))
bad_l=(round(.70*255),round(.15*255),round(.12*255)); bad_d=(255,round(.42*255),round(.38*255))
sg_l,sg_d=(52,199,89),(48,209,88); sr_l,sr_d=(255,59,48),(255,69,58); so_l,so_d=(255,149,0),(255,159,10)
ot_l=(round(.66*255),round(.29*255),0); ot_d=(255,round(.70*255),round(.25*255))
# (Name, Ansicht, alt, neu, Grund, Soll)
R=[
("Akzent #5B3DF5 als Text/Textknopf (Karte)","hell",acc,acc,LCARD,4.5),
("Akzent als Text (Seitengrund)","hell",acc,acc,LBG,4.5),
("Akzent, vom Kern aufgehellt (Karte)","dunkel",acc_d,acc_d,DCARD,4.5),
("Akzent, aufgehellt (Seitengrund)","dunkel",acc_d,acc_d,DBG,4.5),
("Haupttaste: Schrift auf Akzent","hell",WHITE,WHITE,acc,4.5),
("Haupttaste: Schrift auf aufgehelltem Akzent","dunkel",WHITE,BLACK,acc_d,4.5),
("„Offen“-Orange `openText` (Karte)","hell",ot_l,ot_l,LCARD,4.5),
("„Offen“-Orange (Seitengrund)","hell",ot_l,ot_l,LBG,4.5),
("„Offen“-Orange (Karte)","dunkel",ot_d,ot_d,DCARD,4.5),
("„Offen“-Orange (Seitengrund)","dunkel",ot_d,ot_d,DBG,4.5),
("Zweittext (Karte)","hell",sec(LCARD,False),quiet_l,LCARD,4.5),
("Zweittext (Seitengrund)","hell",sec(LBG,False),quiet_l,LBG,4.5),
("Zweittext (Karte)","dunkel",quiet_d_card,quiet_d_card,DCARD,4.5),
("Zweittext (Seitengrund)","dunkel",quiet_d_bg,quiet_d_bg,DBG,4.5),
("Grün als Text/Zeichen („geschafft“, „günstig“, Haken)","hell",sg_l,good_l,LCARD,4.5),
("Grün als Text/Zeichen","dunkel",sg_d,good_d,DCARD,4.5),
("Rot als Text („zu teuer“)","hell",sr_l,bad_l,LCARD,4.5),
("Rot als Text","dunkel",sr_d,bad_d,DCARD,4.5),
("Orange-Zeichen im Urteilskasten `VerdictCard`","hell",so_l,ot_l,mix(so_l,LCARD,.1),3.0),
("Teilen-Karte: Marke, Schwarz 60 %","beide",mix(BLACK,WHITE,.6),mix(BLACK,WHITE,.6),WHITE,4.5),
("Teilen-Karte: Mängel und Spanne, Schwarz 75 %","beide",mix(BLACK,WHITE,.75),mix(BLACK,WHITE,.75),WHITE,4.5),
("Teilen-Karte: „Wiederwert“ in Akzent","beide",acc,acc,WHITE,4.5),
]
print("| Farbe | Ansicht | Vorher | Nachher | Grund | Soll |")
print("| --- | --- | --- | --- | --- | --- |")
bad=0
for n,m,o,nw,b,need in R:
    co,cn=cr(o,b),cr(nw,b)
    if cn<need: bad+=1
    ch = "" if o==nw else f"{h(o)}: {co:.2f}:1 "+("(zu schwach)" if co<need else "")
    print(f"| {n} | {m} | {ch if ch else 'unverändert'} | {h(nw)}: {cn:.2f}:1 {'ok' if cn>=need else 'NICHT ok'} | {h(b)} | {need:g}:1 |")
print("ZU SCHWACH NACHHER:",bad)
