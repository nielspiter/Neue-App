import json,re
s=open('/mnt/project-files/branchenreport/branchenreport.html').read()
SP={k:float(v) for k,v in re.findall(r"(\w\w):([\d.]+)",re.search(r"const SP=\{([^}]*)\}",s).group(1))}
C=['de','at','ch','gb','ie','fr','it','es','pt','nl','be','lu','pl','cz','sk','hu','ro','bg','hr','si','gr','se','dk','no','fi','ee','lv','lt']
M={}
for l in re.search(r"const M=\[(.*?)\n\];",s,re.S).group(1).strip().split('\n'):
  a=json.loads(l.rstrip(',').replace("'",'"'));M[a[0]]=a
EX={'x_angeln':(25.9,69),'x_zutat':(9.9,70),'x_antik':(4.7,44),'x_schw':(15.4,86)}
G={'DACH':['de','at','ch'],'Englisch (GB, IE)':['gb','ie'],'Süden (FR, IT, ES, PT)':['fr','it','es','pt'],'Rest Europa (NL, BE, PL, Nordländer u. a.)':[c for c in C if c not in ('de','at','ch','gb','ie','fr','it','es','pt')]}
GK=list(G)
def market(k):
  """per country (real, ist) in Mio $"""
  if k in M:
    a=M[k];us=a[2];return {c:(us*SP[c]/60,a[3][C.index(c)]/1000) for c in C},a[8],a[6]
  us,fill=EX[k];return {c:(us*SP[c]/60,us*SP[c]/60*fill/100) for c in C},None,None
# Kandidaten: key,name,markt,unsere,W(Wettbewerb schwach 0-10),Nachfrage-Korrektur,Bau-Agententage,einmalig €,laufend €/Mo,KI,EU-Faktor je Gruppe [DACH,EN,SÜD,REST],Übersetzung-Zusatz AT je Gruppe,Ähnlichkeit (hoch/mittel/niedrig),Hinweis
K=[
['gainplate','GainPlate (Kalorien)','kal',1,None,1.0,15,3000,55,1,[1,1,1.2,1],0,'hoch','Kalorien: DACH voll, Lücke in ES/IT'],
['fahrtenbuch','Fahrtenbuch','km',0,None,1.0,25,1750,15,0,[1,.5,.3,.3],3,'niedrig','Finanzamt-Regeln je Land, im Ausland schwächer'],
['coparent','Getrennte Eltern','coparent',0,None,0.8,30,3000,25,0,[1,1,.8,.8],1,'niedrig','DE-Konkurrenz schwach bewertet; Teilen über iCloud'],
['jagd','Jagd-Karte','jagd',0,None,0.25,45,4000,200,0,[1,.3,.5,.6],8,'niedrig','Waidly gratis, Revierwelt stark; Markt enthält auch Angeln/Gelände'],
['fang','Fangbuch (Angeln)','x_angeln',1,5,1.0,12,2000,100,1,[1,1,1,1],4,'mittel','fast fertig, Regeln je Land'],
['ortung','Familie orten (datensparsam)','ortung',0,None,0.5,35,3000,250,0,[1,1,1,1],1,'niedrig','Life360 da, Apple „Wo ist?“ gratis, Datenschutz-Kultur; Standort-Austausch über iCloud'],
['notiz','Gesprächs-Mitschrift auf dem Gerät','notiz',0,None,0.8,30,2000,20,0,[1,1,1,1],1,'niedrig','Plaud, Otter; Vorteil: alles lokal, keine KI-Kosten'],
['gesundheit','Blutdruck- und Werte-Tagebuch','gesundheit',0,None,0.8,20,3000,0,0,[1,1,1,1],1,'niedrig','nur Tagebuch, keine Diagnose (sonst Medizinprodukt)'],
['tv','TV-Fernbedienung','tv',0,None,0.6,25,500,0,0,[1,1,1,1],1,'mittel','Massenware, Apple-Kategorie gilt als voll (Regel 4.3)'],
['schlaf','Schlaf (ohne Meditations-Inhalte)','schlaf',0,None,0.4,30,2000,0,0,[1,1,1,1],1,'niedrig','Calm/Headspace leben von Inhalten; ohne Inhalte nur Teilmarkt'],
['clean','Handy-Speicher aufräumen','clean',0,None,0.6,20,500,0,0,[1,1,1,1],1,'mittel','gleiche US-Apps überall, Kategorie voll'],
['kraftlog','Trainings-Tagebuch (ohne Trainer)','kraft',0,None,0.5,30,5000,75,0,[1,1,1,1],1,'niedrig','gegen Hevy (26 €/Jahr), Alpha Progression'],
['kartenwert','Kartenwert (Sammelkarten)','sammel',1,None,1.0,15,1000,25,1,[1,1,1,1],1,'hoch','Link zu echten Verkäufen statt Preisquelle'],
['erech','E-Rechnung (aus Handfest)','rechn',1,None,0.7,30,3500,55,0,[1,.3,.3,.3],6,'niedrig','jedes Land eigenes Format (IT, PL, FR)'],
['rotstift','Rotstift (Hausaufgaben)','schule',1,None,0.8,15,2250,15,1,[1,1,1,1],2,'hoch','Schulstoff je Land anders'],
['wiederwert','Wiederwert','resale',1,None,1.0,8,750,10,1,[1,1,1,1],1,'hoch','kleiner Markt'],
['fundwert','Fundwert (Antiquitäten)','x_antik',1,5,1.0,8,750,10,1,[1,1,1,1],1,'hoch','klein'],
['zutat','Zutatenklar','x_zutat',1,3,0.6,10,1500,10,1,[1,1,1,1],1,'hoch','Yuka gratis-lastig'],
['bauch','Bauchgefühl (Schwangerschaft)','x_schw',1,2,0.8,15,2250,10,1,[1,1,1,1],2,'hoch','Markt zu 86 % gefüllt'],
['astro','Astrologie','astro',0,None,0.5,20,500,30,1,[1,1,1,1],1,'niedrig','Apple nennt Wahrsagen ausdrücklich als volle Kategorie (4.3)'],
['natur','Pflanzen bestimmen','natur',0,None,0.6,15,500,30,1,[1,1,1,1],1,'hoch','PictureThis überall'],
['party','Partyspiel (wie Splash)',None,0,None,1.0,15,500,0,0,[1,1,1,1],1,'niedrig','Erfolg hängt an Social-Media-Reichweite'],
]
LANG_AT={GK[1]:2,GK[2]:4,GK[3]:6}; LANG_EUR={GK[1]:150,GK[2]:450,GK[3]:900}
DELAY={GK[0]:0,GK[1]:3,GK[2]:6,GK[3]:9}
AT_EUR=15  # Abo-Kosten je Agententag (200 €/Monat bei ~13 Agententagen)
def y3(c,real,ist,W):
  rest=max(0,real-ist);share=0.04+0.012*W;entry=0.005+0.002*W
  return 0.6*(share*rest+entry*min(ist,real))
out=[]
for k,nm,mk,ours,Wo,adj,bau,one,run,ki,fe,xat,sim,note in K:
  if mk: mk_,W,N=market(mk);W=Wo if Wo is not None else W
  groups={}
  for gi,g in enumerate(GK):
    if mk: v=sum(y3(c,*mk_[c],W) for c in G[g])*0.92*adj*fe[gi]*1e6  # € pro Jahr reif (mittel)
    else: v={0:150000,1:60000,2:120000,3:80000}[gi]*adj  # Party: Splash-Annahme
    groups[g]=v
  # Monatsreihe ab Start (Monat 0 = Start in DACH, Feb 27), bis Dez 29 = 35 Monate
  H=35;res={}
  for g in GK:
    d=DELAY[g];Y=groups[g];ser=[]
    for m in range(H):
      t=m-d
      if t<0: ser.append(0);continue
      f=0.15 if t<12 else (0.5 if t<24 else 1.0)
      ser.append(Y*f/12)
    gross=sum(ser)*0.4  # Erwartung
    net=gross*0.714-(gross*0.06 if ki else 0)
    lang_cost=0 if g==GK[0] else LANG_AT[g]*AT_EUR+LANG_EUR[g]+(xat*AT_EUR if g!=GK[0] else 0)
    run_cost=run*(H-d)*(0.3 if g!=GK[0] else 0.7)
    res[g]=dict(umsatz_reif_mittel=round(Y),gewinn_bis_2029=round(net-lang_cost-run_cost),uebersetzung_at=(LANG_AT.get(g,0)+ (xat if g!=GK[0] else 0)))
  # Ausrollen nur, wenn Gruppe Gewinn bringt
  roll=[g for g in GK if g==GK[0] or res[g]['gewinn_bis_2029']>0]
  prof=sum(res[g]['gewinn_bis_2029'] for g in roll)-one
  days=bau+sum(res[g]['uebersetzung_at'] for g in roll if g!=GK[0])
  build_eur=days*AT_EUR
  prof-=build_eur
  out.append(dict(key=k,name=nm,unsere=bool(ours),markt=mk,aehnlichkeit=sim,hinweis=note,bau_agententage=bau,agententage_gesamt=days,einmalig=one,laufend=run,ki=bool(ki),laender=res,ausrollen=roll,gewinn_bis_2029=round(prof),gewinn_je_agententag=round(prof/days),roi=round(prof/(one+build_eur),1)))
out.sort(key=lambda x:-x['gewinn_je_agententag'])
for i,x in enumerate(out):
  print(f"{i+1:2} {x['name'][:32]:32} {x['gewinn_bis_2029']:>9} €  /AT {x['gewinn_je_agententag']:>6}  ROI {x['roi']:>5}  AT {x['agententage_gesamt']:3}  roll {len(x['ausrollen'])}  "+' '.join(f"{x['laender'][g]['gewinn_bis_2029']:>8}" for g in GK))
json.dump(dict(kennzahl='Gewinn bis Ende 2029 je Agententag (Erwartung)',gruppen=GK,apps=out),open('/mnt/project-files/branchenreport/rangliste-gewinn.json','w'),ensure_ascii=False,indent=0)
E={'gainplate':(1,'läuft','startet Januar'),'kartenwert':(2,'bauen','unsere, fast fertig'),'gesundheit':(3,'bauen','neu; nur Tagebuch, keine Diagnose'),'coparent':(4,'bauen','neu'),'notiz':(5,'bauen','neu; Aufnahme bleibt auf dem Gerät'),'party':(6,'Versuch','neu; billig, Erfolg hängt an Social Media'),'kraftlog':(7,'bauen','neu; Tagebuch ohne Trainer und Videos'),'ortung':(8,'bauen','neu; Datenschutz als Vorteil'),'jagd':(9,'bauen','neu; Konkurrenz Waidly/Revierwelt'),'schlaf':(10,'bauen','neu; ohne gekaufte Inhalte'),'rotstift':(11,'bauen','unsere'),'fang':(12,'bauen','unsere'),'wiederwert':(13,'läuft','unsere'),'erech':(14,'bauen','unsere, umbauen'),'fahrtenbuch':(15,'bauen','neu; kleiner Markt'),'zutat':(16,'läuft','unsere, nach deiner Wahl'),'fundwert':(17,'bauen','unsere, klein'),'tv':(18,'später','Apple sieht die Kategorie als voll (Regel 4.3)'),
 'clean':(None,'nicht','Kategorie voll, Regel 4.3'),'astro':(None,'nicht','Apple nennt Wahrsagen ausdrücklich (Regel 4.3)'),'natur':(None,'nicht','voll, Foto-KI wie unsere anderen'),'bauch':(None,'nicht','zu klein')}
d=json.load(open('/mnt/project-files/branchenreport/rangliste-gewinn.json'))
for a in d['apps']:
  p,e,w=E[a['key']];a['plan_platz']=p;a['empfehlung']=e;a['warum']=w
d['apps'].sort(key=lambda a:(a['plan_platz'] is None,a['plan_platz'] or 99))
d['hinweise']='Erwartung = 40 % der Modellwerte; Modell: erreichbarer Anteil am Restmarkt je Land (2,4–7,2 % je nach Wettbewerb) plus kleiner Anteil am gefüllten Markt, kalibriert auf frühere Schätzungen (Faktor 0,6). Start DACH Feb 27, Englisch +3 Monate, Süden +6, Rest +9. Abo-Kosten 15 € je Agententag. Gemeinsame Kosten (Mac mini, Steuerberatung, Grundabo) nicht enthalten.'
json.dump(d,open('/mnt/project-files/branchenreport/rangliste-gewinn.json','w'),ensure_ascii=False,indent=0)
print([ (a['plan_platz'],a['name']) for a in d['apps']])
