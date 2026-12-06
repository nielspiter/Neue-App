import json,re,math
s=open('/mnt/project-files/branchenreport/branchenreport.html').read()
SP={k:float(v) for k,v in re.findall(r"(\w\w):([\d.]+)",re.search(r"const SP=\{([^}]*)\}",s).group(1))}
C=['de','at','ch','gb','ie','fr','it','es','pt','nl','be','lu','pl','cz','sk','hu','ro','bg','hr','si','gr','se','dk','no','fi','ee','lv','lt']
M={}
for l in re.search(r"const M=\[(.*?)\n\];",s,re.S).group(1).strip().split('\n'):
  a=json.loads(l.rstrip(',').replace("'",'"'));M[a[0]]=a
EX={'x_angeln':('Angeln: Fänge, Regeln, Spots',25.9,69),'x_zutat':('Zutaten-Scanner',9.9,70),'x_antik':('Antiquitäten bestimmen',4.7,44),'x_schw':('Schwangerschaft',15.4,86)}
LK=json.load(open('lk.json'));PER=json.load(open('per.json'))
G={'DACH':['de','at','ch'],'Englisch (GB, IE)':['gb','ie'],'Süden (FR, IT, ES, PT)':['fr','it','es','pt'],'Rest Europa':[c for c in C if c not in ('de','at','ch','gb','ie','fr','it','es','pt')]}
GK=list(G);DELAY=[0,2,4,6];LANG_AT=[0,1,2,4];AT_EUR=15
# Markt-Steckbrief: key -> (App-Idee, Kapital-Klasse, Bau-Tage neu, Foto-KI, Ausroll-Faktoren, Unsere App, Bau-Tage unsere, Grund)
# Kapital: 0 = ohne Geld machbar, B = Backup (braucht Geld/Menschen), X = nicht für uns
S={
'ki':('KI-Chat','X',0,0,None,None,0,'Konzern-Markt'),
'edit':('Foto-/Video-Bearbeitung','X',0,0,None,None,0,'voll, Konzerne'),
'dating':('Partnersuche','B',40,0,None,None,0,'braucht viele Nutzer = Werbegeld'),
'scan':('Scanner & PDF','X',25,0,None,None,0,'voll, Kategorie gesättigt'),
'vpn':('VPN','B',30,0,None,None,0,'Server kosten Geld'),
'notiz':('Gesprächs-Mitschrift auf dem Gerät','0',30,0,[1,1,1,1],None,0,'Sprache-zu-Text läuft auf dem iPhone, keine KI-Kosten'),
'sprach':('Sprachen lernen','B',60,0,None,None,0,'braucht viele Inhalte'),
'jagd':('Jagd-Karte (Apple-Karten, ohne Flurstücke)','0',40,0,[1,.3,.5,.6],None,0,'Apple MapKit kostenlos; Jagdzeiten sammeln wir'),
'kraft':('Trainings-Tagebuch ohne Trainer','0',30,0,[1,1,1,1],'Haltungscheck',30,'ohne Videos/Trainer'),
'clean':('Handy-Speicher aufräumen','X',20,0,None,None,0,'Kategorie voll (Regel 4.3)'),
'kal':('Kalorienzähler','0',0,1,[1,1,1.2,1],'GainPlate',10,'ohne Abnehmen-Funktion bis Rechtsprüfung'),
'schlaf':('Schlaf-Tagebuch und Wecker (ohne Meditations-Inhalte)','0',30,0,[1,1,1,1],None,0,'Inhalte wären Kapital'),
'tv':('TV-Fernbedienung','X',25,0,None,None,0,'Kategorie voll (Regel 4.3)'),
'ortung':('Familie orten, datensparsam','0',35,0,[1,1,1,1],None,0,'Austausch über iCloud, kein Server'),
'zyklus':('Zyklus & Baby','0',35,0,[1,1,1,1],None,0,'voll versorgt'),
'glaube':('Bibel & Glaube','0',20,0,[1,1,.5,1],None,0,'in DE wenig Nachfrage'),
'rechn':('Angebote & E-Rechnung','0',0,0,[1,.3,.3,.3],'Handfest',30,'jedes Land eigenes Format'),
'rezept':('Rezepte & Wochenplan','0',25,0,[1,1,1,1],None,0,'gut versorgt'),
'boerse':('Börse','B',30,0,None,None,0,'Kursdaten kosten Lizenz'),
'uebers':('Übersetzer','X',20,0,None,None,0,'Apple Übersetzen gratis, voll'),
'musik':('Instrument lernen','B',60,0,None,None,0,'Inhalte'),
'gesundheit':('Blutdruck- und Werte-Tagebuch','0',20,0,[1,1,1,1],None,0,'nur Tagebuch, keine Diagnose'),
'schule':('Hausaufgaben-Hilfe','0',0,1,[1,1,.5,.5],'Rotstift',15,'Lehrpläne je Land'),
'sammel':('Sammelkarten & Münzen bewerten','0',0,1,[1,1,1,1],'Kartenwert',15,'Link zu echten Verkäufen statt Preisquelle'),
'budget':('Haushaltsbuch','B',30,0,None,None,0,'Bankanbindung kostet Lizenz'),
'lauf':('Laufen & Rad','X',40,0,None,None,0,'Europa überversorgt'),
'natur':('Pflanzen bestimmen','X',15,1,None,None,0,'voll, Foto-KI'),
'coparent':('Getrennte Eltern','0',30,0,[1,1,.8,.8],None,0,'Teilen über iCloud; keine Aussage „gerichtsfest“'),
'flug':('Flug-Tracker','B',30,0,None,None,0,'Flugdaten kosten Lizenz'),
'astro':('Astrologie','X',20,1,None,None,0,'Apple nennt Wahrsagen als voll (4.3)'),
'medfach':('Medizin-Wissen','B',60,0,None,None,0,'Fachinhalte, Haftung'),
'paket':('Paket-Verfolgung','0',20,0,[1,1,1,1],None,0,'überversorgt'),
'wohn':('Einrichten mit KI','0',20,1,[1,1,1,1],None,0,'klein, viele Anbieter'),
'erstatt':('Sammelklagen','X',0,0,None,None,0,'US-Recht'),
'km':('Fahrtenbuch','0',25,0,[1,.5,.3,.3],None,0,'Finanzamt-Regeln je Land'),
'schnaeppchen':('Preisalarme','B',30,0,None,None,0,'Händlerdaten'),
'fuehr':('Führerschein-Theorie','B',30,0,None,None,0,'amtliche Fragen lizenzpflichtig'),
'kfz':('Fahrzeug-Check','B',30,0,None,None,0,'Fahrzeugdaten kosten'),
'resale':('Wiederverkauf','0',0,1,[1,1,1,1],'Wiederwert',8,'klein'),
'x_angeln':('Angeln: Fänge, Regeln, Spots','0',0,1,[1,1,1,1],'Fangbuch',12,'Regeln je Land'),
'x_zutat':('Zutaten-Scanner','0',0,1,[1,1,1,1],'Zutatenklar',10,'Yuka stark'),
'x_antik':('Antiquitäten bestimmen','0',0,1,[1,1,1,1],'Fundwert',8,'klein'),
'x_schw':('Schwangerschaft','0',0,1,[1,1,1,1],'Bauchgefühl',15,'voll'),
}
def market(k):
  if k in M:
    a=M[k];return {c:(a[2]*SP[c]/60,a[3][C.index(c)]/1000) for c in C},a[2],min(1,a[6]/8),a[1]
  nm,us,fill=EX[k];return {c:(us*SP[c]/60,us*SP[c]/60*fill/100) for c in C},us,1.0,nm
def de_comp(k):
  ids=PER.get(k,{}).get('de',[]);usids=PER.get(k,{}).get('us',[])
  S=sum(LK[i][2] for i in ids if i in LK and LK[i][4]);avg=[LK[i][1] for i in ids if i in LK and LK[i][2]>50]
  lead=usids[0] if usids else None;lead_de=LK.get(lead,[None,0,0,None,None]) if lead else None
  return S,(sum(avg)/len(avg) if avg else None),lead_de,[LK[i][0] for i in ids if i in LK][:3]
AB={'kraft':(0.3,'Tagebuch deckt nur einen Teil ab; der Restmarkt kommt von Trainer-Apps wie LADDER'),'schlaf':(0.4,'ohne Meditations-Inhalte nur Teilmarkt'),'jagd':(0.5,'Markt enthält Angeln/Gelände; ohne Flurstücke'),'notiz':(0.6,'Mitschrift ist Teil des Notiz-Markts'),'ortung':(0.6,'Apple „Wo ist?“ gratis'),'gesundheit':(0.8,'nur Tagebuch'),'coparent':(0.8,'Bedarf kleiner als in den USA')}
WO={'resale':(4,'Kleinanzeigen und Vinted haben KI-Inserat und Preisvorschlag gratis eingebaut'),'notiz':(5.5,'Goodnotes zählt nicht als Konkurrenz; Mitschrift-Apps in DE: Plaud, Summary')}
out=[]
for k,(idee,kap,bau,ki,fe,ours,bau_o,grund) in S.items():
  mk,us,nf,mname=market(k)
  Sde,avg,lead,de_apps=de_comp(k)
  W=max(0,min(10,3*(6-math.log10(Sde+1)))) if k in PER else 5
  if lead and lead[0] and not lead[4]: W=min(10,W+1.5)  # US-Marktführer ohne Deutsch
  if avg and avg<4.3: W=min(10,W+1)
  if k in WO: W=WO[k][0]
  ab,abg=AB.get(k,(1.0,''))
  rec=dict(abdeckung=ab,abdeckung_grund=abg,w_grund=WO.get(k,(0,''))[1],key=k,markt=mname,idee=idee,kapital=kap,grund=grund,us_mio=us,unsere=ours,W=round(W,1),de_bewertungen=Sde,de_schnitt=round(avg,2) if avg else None,de_apps=de_apps,us_fuehrer=(lead[0] if lead else None),us_fuehrer_deutsch=(lead[4] if lead else None))
  if kap!='0': out.append(rec);continue
  days=bau_o if ours else bau
  grp={};tot24=0;tot29=0;daysT=days
  for gi,g in enumerate(GK):
    rest=sum(max(0,mk[c][0]-mk[c][1]) for c in G[g]);fill=sum(min(mk[c][0],mk[c][1]) for c in G[g])
    reif=0.6*((0.04+0.012*W)*rest+(0.005+0.002*W)*fill)*0.92*nf*ab*fe[gi]*1e6
    p24=0;p29=0
    for m in range(35):
      t=m-DELAY[gi]
      if t<0: continue
      f=0.15 if t<12 else (0.5 if t<24 else 1.0)
      v=reif*f/12*0.4;net=v*0.714-(v*0.06 if ki else 0)
      p29+=net
      if m<24: p24+=net
    lc=LANG_AT[gi]*AT_EUR
    keep=gi==0 or p29>lc*3
    grp[g]=dict(reif_mittel=round(reif),gewinn_24=round(p24-lc),gewinn_2029=round(p29-lc),eingeplant=keep)
    if keep: tot24+=p24-lc;tot29+=p29-lc;daysT+=LANG_AT[gi]
  tot24-=days*AT_EUR;tot29-=days*AT_EUR
  rec.update(bau_tage=days,bau_tage_mit_sprachen=daysT,foto_ki=bool(ki),laender=grp,gewinn_24_monate=round(tot24),gewinn_bis_2029=round(tot29),je_bautag_24=round(tot24/daysT),je_bautag_2029=round(tot29/daysT))
  out.append(rec)
ok=[r for r in out if r['kapital']=='0'];ok.sort(key=lambda r:-r['je_bautag_24'])
for i,r in enumerate(ok): r['rang']=i+1
for r in ok: print(f"{r['rang']:2} {r['idee'][:38]:38} {str(r['unsere'] or ''):11} W{r['W']:4} DEbew{r['de_bewertungen']:>8} 24M {r['gewinn_24_monate']:>8} 2029 {r['gewinn_bis_2029']:>8} /Tag24 {r['je_bautag_24']:>6} Tage {r['bau_tage_mit_sprachen']}")
json.dump(dict(stand='2026-12-04',kennzahl='Gewinn in den ersten 24 Monaten je Bau-Tag (Erwartung), nur Apps ohne Kapital',gruppen=GK,apps=ok,backup=[r for r in out if r['kapital']=='B'],nicht=[r for r in out if r['kapital']=='X']),open('/mnt/project-files/branchenreport/rangliste-ohne-kapital.json','w'),ensure_ascii=False,indent=0)
