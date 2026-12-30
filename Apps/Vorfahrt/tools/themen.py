#!/usr/bin/env python3
"""Erzeugt Resources/Fragen/themen-de.json und themen-en.json: je Thema eine kurze Seite zum Nachlesen.
Eigene Texte. Jeder Punkt nennt seine Fundstelle; ohne Fundstelle kommt nichts hinein.
Jede Zeile: Thema, dann Punkte (Überschrift DE, Text DE, Überschrift EN, Text EN, Fundstelle).
Die Fundstelle steht deutsch, in der englischen Fassung werden nur Abs./Satz/Nr./Anlage/Zeichen übersetzt."""
import json, os
P = [
("danger",[
 ("Kinder und ältere Menschen","Langsamer fahren und bremsbereit sein, sobald Kinder, Hilfsbedürftige oder ältere Menschen in der Nähe sind. Eine Gefährdung muss ausgeschlossen sein.",
  "Children and older people","Slow down and be ready to brake as soon as children, older people or people who need help are nearby. You must rule out any danger to them.","StVO § 3 Abs. 2a"),
 ("Fahren auf Sicht","Nur so schnell, dass Sie innerhalb der Strecke halten können, die Sie überblicken. Auf schmalen Straßen, auf denen der Gegenverkehr gefährdet werden könnte, innerhalb der halben Strecke.",
  "Drive within your sight distance","Only so fast that you can stop within the distance you can see. On narrow roads where oncoming traffic could be put at risk, within half that distance.","StVO § 3 Abs. 1"),
 ("Nebel, Regen, Schnee","Unter 50 m Sicht durch Nebel, Schneefall oder Regen: höchstens 50 km/h, auch auf der Autobahn.",
  "Fog, rain, snow","Visibility below 50 m because of fog, snowfall or rain: no more than 50 km/h, even on the motorway.","StVO § 3 Abs. 1"),
 ("Schulbus und Linienbus","Nähert sich ein Bus der Haltestelle mit Warnblinklicht, nicht überholen. Hält er mit Warnblinklicht, nur mit Schrittgeschwindigkeit vorbei, auf derselben Fahrbahn auch aus der Gegenrichtung.",
  "School buses and public buses","If a bus approaches its stop with hazard lights on, do not overtake. Once it has stopped with hazard lights on, pass only at walking pace, on the same carriageway also when coming the other way.","StVO § 20 Abs. 3, 4"),
 ("Radfahrer beim Abbiegen","Vor dem Abbiegen auf Fahrräder achten, die neben Ihnen in gleicher Richtung geradeaus fahren. Sie haben Vorrang.",
  "Cyclists when turning","Before turning, look out for cyclists going straight on beside you in the same direction. They go first.","StVO § 9 Abs. 3"),
 ("Aussteigen","Wer ein- oder aussteigt, darf niemanden gefährden. Vor dem Öffnen der Tür nach hinten schauen.",
  "Getting out","Getting in or out must not endanger anyone. Look behind you before opening the door.","StVO § 14 Abs. 1"),
]),
("behaviour",[
 ("Tempo ohne Schild","Innerorts höchstens 50 km/h, außerorts mit dem Pkw höchstens 100 km/h. Auf der Autobahn gilt die 100 nicht.",
  "Speed without a sign","At most 50 km/h in built-up areas, at most 100 km/h by car outside them. The 100 does not apply on motorways.","StVO § 3 Abs. 3"),
 ("Abstand","So viel Abstand, dass Sie auch dann halten können, wenn das Auto vor Ihnen plötzlich bremst. Ohne zwingenden Grund dürfen Sie selbst nicht stark bremsen.",
  "Distance","Keep enough distance to stop even if the car ahead brakes suddenly. You must not brake hard yourself without a compelling reason.","StVO § 4 Abs. 1"),
 ("Überholen","Nur, wenn Sie den ganzen Überholweg übersehen und die Verkehrslage klar ist. Zu Fahrrädern innerorts mindestens 1,5 m Seitenabstand, außerorts mindestens 2 m.",
  "Overtaking","Only if you can see the whole overtaking distance and the situation is clear. Leave cyclists at least 1.5 m to the side in built-up areas and at least 2 m outside them.","StVO § 5 Abs. 2, 3, 4"),
 ("Rettungsgasse","Sobald der Verkehr auf Autobahnen und Außerortsstraßen mit mindestens zwei Fahrstreifen je Richtung Schritt fährt oder steht: Gasse zwischen dem linken und dem Fahrstreifen rechts daneben.",
  "Emergency corridor","As soon as traffic on motorways and on roads outside towns with at least two lanes per direction crawls or stops: leave a corridor between the left lane and the lane to its right.","StVO § 11 Abs. 2"),
 ("Zebrastreifen","Wer erkennbar hinüber will, hat Vorrang. Mit mäßigem Tempo heranfahren, wenn nötig warten, dort nicht überholen.",
  "Zebra crossings","Anyone clearly wanting to cross goes first. Approach at moderate speed, wait if necessary, never overtake there.","StVO § 26 Abs. 1, 3"),
 ("Handy","Beim Fahren nicht in die Hand nehmen. In die Hand nehmen dürfen Sie es nur, wenn das Auto steht und der Motor ganz ausgeschaltet ist.",
  "Phone","Do not pick it up while driving. You may only hold it when the car is standing and the engine is fully switched off.","StVO § 23 Abs. 1a, 1b"),
]),
("priority",[
 ("Rechts vor links","Ohne Schilder und ohne Ampel hat Vorfahrt, wer von rechts kommt. Ausnahme: aus einem Feld- oder Waldweg.",
  "Priority to the right","Without signs or lights, traffic from the right goes first. Exception: vehicles coming from a farm or forest track.","StVO § 8 Abs. 1"),
 ("Was zählt mehr?","Zeichen der Polizei gehen vor Ampeln und Schildern. Ampeln gehen vor Vorfahrtschildern.",
  "What counts more?","Police signals come before lights and signs. Traffic lights come before priority signs.","StVO § 36 Abs. 1, § 37 Abs. 1"),
 ("Links abbiegen","Gegenverkehr zuerst fahren lassen, auch wenn er rechts abbiegt. Zu Fuß Gehende, die die Straße überqueren, in die Sie einbiegen, haben ebenfalls Vorrang.",
  "Turning left","Let oncoming traffic go first, even if it turns right. Pedestrians crossing the road you turn into also go first.","StVO § 9 Abs. 3, 4"),
 ("Einfahrt und Bordstein","Aus einem Grundstück, einer Fußgängerzone, einem verkehrsberuhigten Bereich oder über einen abgesenkten Bordstein: Alle anderen haben Vorrang.",
  "Driveways and lowered kerbs","Coming from private property, a pedestrian zone, a traffic-calmed area or over a lowered kerb: everyone else goes first.","StVO § 10"),
 ("Blaulicht und Martinshorn","Beides zusammen heißt: sofort freie Bahn schaffen, auch bei eigener Vorfahrt oder Grün.",
  "Blue light and siren","Both together mean: make way at once, even if you have priority or a green light.","StVO § 38 Abs. 1"),
 ("Stau hinter der Kreuzung","Nicht einfahren, wenn Sie auf der Kreuzung warten müssten, auch nicht bei Grün.",
  "Queue beyond the junction","Do not enter if you would have to wait on the junction, not even on green.","StVO § 11 Abs. 1"),
]),
("signs",[
 ("Drei Gruppen","Gefahrzeichen mahnen zu erhöhter Aufmerksamkeit. Vorschriftzeichen gebieten oder verbieten. Richtzeichen geben Hinweise und können ebenfalls Regeln enthalten.",
  "Three groups","Danger signs call for extra attention. Regulatory signs order or prohibit. Guide signs give information and may also contain rules.","StVO § 40 Abs. 1, § 41 Abs. 1, § 42"),
 ("Schild vor Grundregel","Was ein Verkehrszeichen regelt, geht den allgemeinen Verkehrsregeln vor.",
  "Sign before general rule","What a traffic sign lays down comes before the general traffic rules.","StVO § 39 Abs. 2"),
 ("Zusatzzeichen","Die weiße Tafel mit schwarzem Rand gilt in der Regel nur für das Schild direkt darüber.",
  "Additional panels","The white panel with a black border usually applies only to the sign directly above it.","StVO § 39 Abs. 3"),
 ("Gelbe Markierungen","Gelbe Linien gelten vorübergehend und heben die weißen auf, zum Beispiel an Baustellen.",
  "Yellow markings","Yellow lines apply temporarily and cancel the white ones, for example at roadworks.","StVO § 39 Abs. 5"),
 ("Wo Gefahrzeichen stehen","Außerorts meist 150 bis 250 m vor der Gefahr, innerorts kurz davor. Eine andere Entfernung kann ein Zusatzzeichen nennen.",
  "Where danger signs stand","Outside towns usually 150 to 250 m before the hazard, in towns shortly before it. An additional panel can give a different distance.","StVO § 40 Abs. 2, 3"),
 ("Andreaskreuz","Der Schienenverkehr hat Vorrang. Vor dem Bahnübergang mit mäßigem Tempo heranfahren.",
  "St Andrew’s cross","Rail traffic goes first. Approach the level crossing at moderate speed.","StVO § 19 Abs. 1"),
]),
("environment",[
 ("Motor im Stand","Den Motor nicht unnötig laufen lassen, auch nicht zum Warmlaufen.",
  "Idling","Do not let the engine run unnecessarily, not even to warm it up.","StVO § 30 Abs. 1"),
 ("Lärm","Türen nicht übermäßig laut schließen. Innerorts nicht unnütz hin- und herfahren, wenn das andere belästigt.",
  "Noise","Do not slam doors. In built-up areas, do not drive back and forth pointlessly if this disturbs others.","StVO § 30 Abs. 1"),
 ("Umweltzone","Nach Zeichen 270.1 dürfen Sie nur mit einer Plakette fahren, die auf dem Zusatzzeichen abgebildet ist.",
  "Low-emission zone","Beyond sign 270.1 you may only drive with a sticker shown on the additional panel.","StVO § 41 Abs. 1, Anlage 2"),
 ("Schmutz auf der Straße","Wer die Straße so beschmutzt, dass es gefährlich werden kann, muss das unverzüglich beseitigen und bis dahin kenntlich machen.",
  "Dirt on the road","If you soil the road in a way that can become dangerous, you must remove it without delay and mark it until then.","StVO § 32 Abs. 1"),
 ("Ladung","Ladung so sichern, dass sie nicht verrutscht, herabfällt oder vermeidbaren Lärm macht.",
  "Loads","Secure loads so that they cannot shift, fall off or make avoidable noise.","StVO § 22 Abs. 1"),
]),
("operation",[
 ("Papiere","Führerschein und Zulassungsbescheinigung Teil I mitführen und auf Verlangen zeigen. Im Inland genügt statt der Karte auch der digitale Führerschein in der amtlichen App i-Kfz, derzeit zusammen mit dem Ausweis; ins Ausland die Karte mitnehmen.",
  "Documents","Carry your driving licence and part I of the registration certificate and show them on request. In Germany the digital licence in the official i-Kfz app also counts instead of the card, for now together with your ID; take the card with you abroad.","FeV § 4 Abs. 2, 2a, FZV § 13 Abs. 6"),
 ("Hauptuntersuchung","Ein neuer Pkw muss nach 3 Jahren zum ersten Mal hin, danach alle 2 Jahre.",
  "Main inspection","A new car is due for the first time after 3 years, then every 2 years.","StVZO § 29, Anlage VIII"),
 ("Anhänger mit Klasse B","Bis 750 kg zulässige Gesamtmasse immer. Schwerer nur, wenn Auto und Anhänger zusammen höchstens 3.500 kg haben dürfen.",
  "Trailers with class B","Up to 750 kg maximum permitted mass always. Heavier only if the car and trailer together do not exceed a permitted 3,500 kg.","FeV § 6 Abs. 1"),
 ("Gurt und Kindersitz","Alle müssen angeschnallt sein. Kinder unter 12 Jahren, die kleiner als 150 cm sind, brauchen einen passenden Kindersitz.",
  "Seat belts and child seats","Everyone must wear a seat belt. Children under 12 who are shorter than 150 cm need a suitable child seat.","StVO § 21 Abs. 1a, § 21a Abs. 1"),
 ("Panne","Sofort das Warnblinklicht einschalten, dann das Warndreieck gut sichtbar aufstellen. Bei schnellem Verkehr etwa 100 m entfernt.",
  "Breakdown","Switch on the hazard lights at once, then set up the warning triangle where it is easily seen. In fast traffic about 100 m away.","StVO § 15"),
 ("Unfall","Halten, sichern, Verletzten helfen und die eigenen Angaben ermöglichen. Erst dann weiterfahren.",
  "Accident","Stop, secure the scene, help the injured and allow your details to be taken. Only then drive on.","StVO § 34 Abs. 1"),
]),
("technique",[
 ("Vor der Fahrt","Sie sind dafür verantwortlich, dass Fahrzeug und Ladung vorschriftsmäßig sind und die Verkehrssicherheit nicht leidet.",
  "Before you drive","You are responsible for the vehicle and load meeting the rules and for road safety not suffering.","StVO § 23 Abs. 1"),
 ("Reifen","Das Hauptprofil muss mindestens 1,6 mm tief sein.",
  "Tyres","The main tread must be at least 1.6 mm deep.","StVZO § 36"),
 ("Winter","Bei Glatteis, Schneeglätte, Schneematsch, Eis- oder Reifglätte nur mit Winterreifen. Mit Schneeketten höchstens 50 km/h.",
  "Winter","On black ice, packed snow, slush, ice or frost only with winter tyres. With snow chains no more than 50 km/h.","StVO § 2 Abs. 3a, § 3 Abs. 4"),
 ("Licht","In der Dämmerung, bei Dunkelheit oder wenn die Sicht es verlangt: Abblendlicht. Standlicht allein genügt beim Fahren nicht.",
  "Lights","At dusk, in the dark or whenever visibility requires it: dipped headlights. Sidelights alone are not enough while driving.","StVO § 17 Abs. 1, 2"),
 ("Nebelschlussleuchte","Nur, wenn die Sicht durch Nebel unter 50 m liegt.",
  "Rear fog light","Only when fog reduces visibility to less than 50 m.","StVO § 17 Abs. 3"),
 ("Abschleppen","Beide Fahrzeuge schalten das Warnblinklicht ein. Mit einem auf der Autobahn liegen gebliebenen Auto verlassen Sie die Autobahn an der nächsten Ausfahrt.",
  "Towing","Both vehicles switch on their hazard lights. When towing a car that broke down on the motorway, leave the motorway at the next exit.","StVO § 15a"),
]),
("fitness",[
 ("Alkohol in der Probezeit","In der Probezeit und vor dem 21. Geburtstag gilt am Steuer: gar kein Alkohol und kein Cannabis.",
  "Alcohol in the probation period","During the probation period and before your 21st birthday, the rule at the wheel is: no alcohol and no cannabis at all.","StVG § 24c"),
 ("Grenzwerte danach","Ab 0,5 Promille Alkohol oder 3,5 ng/ml THC im Blutserum ist Fahren eine Ordnungswidrigkeit.",
  "Limits after that","From 0.5 per mille of alcohol or 3.5 ng/ml THC in blood serum, driving is a regulatory offence.","StVG § 24a Abs. 1, 1a"),
 ("Nicht fit","Wer sich körperlich oder geistig beeinträchtigt nicht sicher im Verkehr bewegen kann, darf nur teilnehmen, wenn niemand gefährdet wird.",
  "Not fit","If a physical or mental impairment stops you from moving safely in traffic, you may only take part if nobody is put at risk.","FeV § 2 Abs. 1"),
 ("Gutes Sehen","Der Sehtest für Klasse B verlangt auf jedem Auge mindestens 0,7. Steht die Schlüsselzahl 01 im Führerschein, müssen Sie mit Sehhilfe fahren.",
  "Good eyesight","The eye test for class B requires at least 0.7 in each eye. If code 01 is in your licence, you must drive with a vision aid.","FeV § 12, Anlage 6, Anlage 9"),
 ("Mit 1,6 Promille","Wer mit 1,6 Promille oder mehr ein Fahrzeug fährt, auch ein Fahrrad, muss der Behörde ein medizinisch-psychologisches Gutachten vorlegen.",
  "At 1.6 per mille","Anyone who rides or drives a vehicle at 1.6 per mille or more, including a bicycle, must provide the authority with a medical-psychological assessment.","FeV § 13"),
 ("Punkte","Bei 8 Punkten wird die Fahrerlaubnis entzogen.",
  "Points","At 8 points the driving licence is withdrawn.","StVG § 4 Abs. 5"),
]),
]
TOPICS=["danger","behaviour","priority","signs","environment","operation","technique","fitness"]
assert [t for t,_ in P]==TOPICS
def en(src):
    for a,b in (("Abs.","para."),("Anlage","Annex")): src=src.replace(a,b)
    return src
here=os.path.dirname(os.path.abspath(__file__))
out=os.path.join(here,"..","Resources","Fragen")
for lang,n in (("de",0),("en",2)):
    L=[]
    for topic,points in P:
        assert 4<=len(points)<=6,topic
        for p in points:
            assert len(p)==5 and all(x.strip() for x in p),(topic,p[0])
            assert "§" in p[4],(topic,p[0])
        assert len({p[0] for p in points})==len(points),topic
        L.append({"topic":topic,"points":[{"title":p[n],"text":p[n+1],"source":p[4] if lang=="de" else en(p[4])} for p in points]})
    json.dump(L,open(os.path.join(out,f"themen-{lang}.json"),"w",encoding="utf-8"),ensure_ascii=False,indent=1)
print(sum(len(p) for _,p in P),"Punkte auf",len(P),"Seiten")
