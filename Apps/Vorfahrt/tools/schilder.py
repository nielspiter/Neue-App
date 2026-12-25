#!/usr/bin/env python3
"""Erzeugt Resources/Fragen/schilder-de.json und schilder-en.json: die wichtigsten Verkehrszeichen mit Name und Bedeutung.
Eigene Texte nach StVO Anlage 1 bis 3. Gezeichnet werden die Zeichen in Views/SignView.swift (gleiche Nummern, Test prüft das).
Jede Zeile: Nummer, Gruppe, Name DE, Bedeutung DE, Name EN, Bedeutung EN."""
import json, os
Z = [
# Gefahrzeichen (Anlage 1)
("101","danger","Gefahrstelle","Warnt vor einer Gefahr, oft mit einem Zusatzzeichen genauer erklärt. Langsamer fahren und bremsbereit sein.","Danger point","Warns of a hazard, often explained by an additional panel. Slow down and be ready to brake."),
("102","danger","Kreuzung mit Vorfahrt von rechts","An der nächsten Kreuzung oder Einmündung gilt rechts vor links.","Junction with priority from the right","At the next junction, traffic from the right has priority."),
("103","danger","Kurve","Eine gefährliche Kurve kommt. Vor der Kurve abbremsen, nicht erst darin.","Bend","A dangerous bend is ahead. Brake before the bend, not in it."),
("114","danger","Schleuder- oder Rutschgefahr","Die Fahrbahn kann bei Nässe oder Schmutz rutschig sein. Tempo senken, nicht ruckartig lenken oder bremsen.","Risk of skidding","The road can be slippery when wet or dirty. Slow down, no sudden steering or braking."),
("124","danger","Stau","Hier ist mit stehendem Verkehr zu rechnen. Abstand vergrößern und bremsbereit sein.","Traffic queues","Expect stationary traffic. Increase your distance and be ready to brake."),
("125","danger","Gegenverkehr","Ab hier kommt Ihnen Verkehr auf derselben Fahrbahn entgegen. Rechts bleiben.","Two-way traffic","From here traffic comes towards you on the same carriageway. Keep right."),
("131","danger","Ampel","Eine Lichtzeichenanlage kommt, oft hinter einer Kurve oder außerorts. Mit Rot rechnen.","Traffic lights","Traffic lights are ahead, often after a bend or outside towns. Expect a red light."),
("133","danger","Fußgänger","Hier sind Menschen zu Fuß auf oder an der Fahrbahn. Langsamer fahren.","Pedestrians","People on foot are on or near the road. Slow down."),
("136","danger","Kinder","Kinder können plötzlich auf die Fahrbahn laufen. Langsam und bremsbereit fahren.","Children","Children may run into the road suddenly. Drive slowly and be ready to brake."),
("138","danger","Radverkehr","Hier kreuzen oder fahren viele Radfahrer. Auf den toten Winkel und Abstand achten.","Cyclists","Many cyclists cross or ride here. Watch your blind spot and keep your distance."),
("151","danger","Bahnübergang","Ein Bahnübergang kommt. Schienenfahrzeuge haben Vorrang. Ab hier bis über den Bahnübergang keine Kraftfahrzeuge überholen.","Level crossing","A level crossing is ahead. Rail vehicles have priority. Do not overtake motor vehicles from here until you are across the crossing."),
# Vorfahrt und Vorrang
("201","priority","Andreaskreuz","Schienenfahrzeuge haben Vorrang. Warten, wenn sich ein Zug nähert, Schranken sich senken oder rotes Licht blinkt.","St Andrew's cross","Rail vehicles have priority. Wait if a train approaches, barriers close or a red light flashes."),
("205","priority","Vorfahrt gewähren","Der Verkehr auf der anderen Straße fährt zuerst. Anhalten nur, wenn nötig.","Give way","Traffic on the other road goes first. Stop only if necessary."),
("206","priority","Halt. Vorfahrt gewähren.","Immer anhalten, auch wenn frei ist. Danach Vorfahrt gewähren.","Stop and give way","Always stop, even when the road is clear. Then give way."),
("208","priority","Vorrang des Gegenverkehrs","An der Engstelle fährt der Gegenverkehr zuerst. Sie warten.","Priority for oncoming traffic","At the narrow point, oncoming traffic goes first. You wait."),
("301","priority","Vorfahrt","Sie haben Vorfahrt, aber nur an der nächsten Kreuzung oder Einmündung.","Priority","You have priority, but only at the next junction."),
("306","priority","Vorfahrtstraße","Sie haben Vorfahrt, bis die Vorfahrtstraße aufgehoben wird. Außerorts ist Parken auf der Fahrbahn verboten.","Priority road","You have priority until the priority road ends. Outside towns, parking on the carriageway is forbidden."),
("307","priority","Ende der Vorfahrtstraße","Die Vorfahrtstraße endet. Ohne andere Zeichen gilt dann rechts vor links.","End of priority road","The priority road ends. Without other signs, traffic from the right then has priority."),
("308","priority","Vorrang vor dem Gegenverkehr","An der Engstelle dürfen Sie zuerst fahren. Der Gegenverkehr wartet.","Priority over oncoming traffic","At the narrow point you may go first. Oncoming traffic waits."),
("720","priority","Grünpfeil","Bei Rot dürfen Sie nach dem Anhalten rechts abbiegen, wenn niemand behindert oder gefährdet wird.","Green arrow","At a red light you may turn right after stopping, if nobody is hindered or endangered."),
# Vorschriftzeichen (Anlage 2)
("209","regulatory","Vorgeschriebene Fahrtrichtung rechts","Sie müssen hier rechts abbiegen.","Turn right only","You must turn right here."),
("215","regulatory","Kreisverkehr","Rechts herum fahren. Steht darüber „Vorfahrt gewähren“, hat der Verkehr im Kreis Vorfahrt.","Roundabout","Drive around to the right. With “Give way” above it, traffic in the roundabout has priority."),
("220","regulatory","Einbahnstraße","Fahren nur in Pfeilrichtung.","One-way street","Drive only in the direction of the arrow."),
("222","regulatory","Rechts vorbei","Am Hindernis oder an der Insel rechts vorbeifahren.","Pass on the right","Pass the obstacle or island on the right."),
("224","regulatory","Haltestelle","Haltestelle für Bus oder Straßenbahn. Bis zu 15 m davor und dahinter nicht parken, auf Fahrgäste achten.","Bus or tram stop","Bus or tram stop. No parking up to 15 m before and after it, watch for passengers."),
("237","regulatory","Radweg","Weg nur für den Radverkehr. Autos dürfen ihn nicht benutzen.","Cycle path","For cyclists only. Cars must not use it."),
("239","regulatory","Gehweg","Weg nur für Fußgänger. Andere dürfen ihn nur mit Zusatzzeichen benutzen.","Footpath","For pedestrians only. Others may use it only if an additional panel allows it."),
("240","regulatory","Gemeinsamer Geh- und Radweg","Fußgänger und Radfahrer teilen sich diesen Weg. Autos dürfen ihn nicht benutzen.","Shared path","Pedestrians and cyclists share this path. Cars must not use it."),
("242.1","regulatory","Beginn einer Fußgängerzone","Nur für Fußgänger. Fahrzeuge nur mit Zusatzzeichen, dann mit Schrittgeschwindigkeit.","Pedestrian zone begins","For pedestrians only. Vehicles only if a panel allows it, then at walking pace."),
("244.1","regulatory","Beginn einer Fahrradstraße","Autos nur mit Zusatzzeichen. Höchstens 30 km/h, Radfahrer dürfen nebeneinander fahren.","Cycle street begins","Cars only if a panel allows it. No more than 30 km/h, cyclists may ride side by side."),
("245","regulatory","Bussonderfahrstreifen","Dieser Fahrstreifen ist für Linienbusse. Andere nur, wenn ein Zusatzzeichen es erlaubt.","Bus lane","This lane is for buses. Others only if an additional panel allows it."),
("250","regulatory","Verbot für Fahrzeuge aller Art","Kein Fahrzeug darf hier fahren. Schieben ist erlaubt.","No vehicles","No vehicle may drive here. Pushing a bicycle is allowed."),
("251","regulatory","Verbot für Kraftwagen","Autos und andere mehrspurige Kraftfahrzeuge dürfen hier nicht fahren.","No motor cars","Cars and other multi-track motor vehicles must not drive here."),
("253","regulatory","Verbot für Kraftfahrzeuge über 3,5 t","Gilt für Lkw über 3,5 t, auch mit Anhänger. Pkw und Busse sind nicht gemeint.","No goods vehicles over 3.5 t","Applies to lorries over 3.5 t, also with trailers. Cars and buses are not meant."),
("254","regulatory","Verbot für Radverkehr","Radfahrer dürfen hier nicht fahren.","No cycling","Cyclists must not ride here."),
("259","regulatory","Verbot für Fußgänger","Fußgänger dürfen hier nicht gehen.","No pedestrians","Pedestrians must not walk here."),
("262","regulatory","Tatsächliche Masse","Verboten für Fahrzeuge, die gerade mehr wiegen als angegeben (Fahrzeug mit Ladung und Insassen).","Actual weight limit","Forbidden for vehicles that currently weigh more than shown (vehicle with load and occupants)."),
("264","regulatory","Tatsächliche Breite","Verboten für Fahrzeuge, die breiter sind als angegeben, Ladung und Spiegel zählen mit.","Actual width limit","Forbidden for vehicles wider than shown, including load and mirrors."),
("265","regulatory","Tatsächliche Höhe","Verboten für Fahrzeuge, die höher sind als angegeben, Ladung und Dachbox zählen mit.","Actual height limit","Forbidden for vehicles higher than shown, including load and roof box."),
("267","regulatory","Verbot der Einfahrt","Hier dürfen Sie nicht hineinfahren, meist das Ende einer Einbahnstraße.","No entry","You must not enter here, usually the end of a one-way street."),
("270.1","regulatory","Beginn einer Umweltzone","Einfahrt nur mit der Umweltplakette, die das Zusatzzeichen zeigt.","Low-emission zone begins","Entry only with the emission sticker shown on the additional panel."),
("272","regulatory","Verbot des Wendens","Hier dürfen Sie nicht wenden. Abbiegen bleibt erlaubt.","No U-turns","You must not make a U-turn here. Turning off is still allowed."),
("274","regulatory","Zulässige Höchstgeschwindigkeit","Sie dürfen höchstens so schnell fahren wie angegeben, hier 30 km/h.","Speed limit","You may drive no faster than shown, here 30 km/h."),
("274.1","regulatory","Beginn einer Tempo-30-Zone","In der ganzen Zone höchstens 30 km/h. An Kreuzungen gilt meist rechts vor links.","30 km/h zone begins","No more than 30 km/h in the whole zone. At junctions, traffic from the right usually has priority."),
("274.2","regulatory","Ende einer Tempo-30-Zone","Die Zone endet. Innerorts gelten wieder 50 km/h, wenn nichts anderes steht.","30 km/h zone ends","The zone ends. In towns, 50 km/h applies again unless signed otherwise."),
("276","regulatory","Überholverbot für Kraftfahrzeuge aller Art","Sie dürfen hier keine mehrspurigen Kraftfahrzeuge und keine Krafträder mit Beiwagen überholen.","No overtaking","You must not overtake multi-track motor vehicles or motorcycles with sidecars here."),
("277","regulatory","Überholverbot für Kraftfahrzeuge über 3,5 t","Lkw über 3,5 t dürfen hier nicht überholen. Pkw dürfen es weiter.","No overtaking for goods vehicles over 3.5 t","Lorries over 3.5 t must not overtake here. Cars still may."),
("278","regulatory","Ende der Höchstgeschwindigkeit","Die angezeigte Höchstgeschwindigkeit ist aufgehoben. Es gilt wieder das übliche Tempo.","End of speed limit","The speed limit shown ends. The usual limit applies again."),
("282","regulatory","Ende sämtlicher Streckenverbote","Alle bisherigen Tempolimits und Überholverbote dieser Strecke enden.","End of all restrictions","All speed limits and overtaking bans on this stretch end."),
("283","regulatory","Absolutes Haltverbot","Hier ist jedes Halten auf der Fahrbahn verboten.","No stopping","Any stopping on the carriageway is forbidden here."),
("286","regulatory","Eingeschränktes Haltverbot","Halten bis 3 Minuten ist erlaubt, länger nur zum Ein- und Aussteigen oder Be- und Entladen.","No parking","Stopping up to 3 minutes is allowed, longer only for getting in or out or loading."),
# Richtzeichen (Anlage 3)
("310","guide","Ortstafel","Ab hier gelten die Regeln für innerorts, zum Beispiel höchstens 50 km/h.","Town sign","From here the rules for built-up areas apply, for example no more than 50 km/h."),
("314","guide","Parken","Hier dürfen Sie parken. Zusatzzeichen können Zeit oder Fahrzeuge einschränken.","Parking","You may park here. Additional panels can limit time or vehicles."),
("325.1","guide","Beginn eines verkehrsberuhigten Bereichs","Schrittgeschwindigkeit fahren, Kinder dürfen auf der Straße spielen. Parken nur auf markierten Flächen. Beim Verlassen Vorfahrt gewähren.","Traffic-calmed area begins","Drive at walking pace, children may play in the street. Park only in marked spaces. Give way when leaving."),
("330.1","guide","Autobahn","Hier beginnt die Autobahn. Nur Kraftfahrzeuge über 60 km/h, kein Wenden, kein Halten.","Motorway","The motorway begins here. Only motor vehicles faster than 60 km/h, no U-turns, no stopping."),
("331.1","guide","Kraftfahrstraße","Hier beginnt eine Kraftfahrstraße. Nur Kraftfahrzeuge über 60 km/h, kein Wenden, kein Halten auf der Fahrbahn.","Expressway","An expressway begins here. Only motor vehicles faster than 60 km/h, no U-turns, no stopping on the carriageway."),
("350","guide","Fußgängerüberweg","Zebrastreifen: Wer hinüber will, hat Vorrang. Langsam heranfahren, dort nicht überholen.","Zebra crossing","Pedestrians who want to cross go first. Approach slowly, no overtaking there."),
("357","guide","Sackgasse","Die Straße endet, mit dem Auto geht es dort nicht weiter.","Dead end","The road ends, you cannot drive any further."),
]
here=os.path.dirname(os.path.abspath(__file__))
out=os.path.join(here,"..","Resources","Fragen")
assert len({z[0] for z in Z})==len(Z)
for lang,n in (("de",2),("en",4)):
    json.dump([{"number":z[0],"group":z[1],"name":z[n],"meaning":z[n+1]} for z in Z],
              open(os.path.join(out,f"schilder-{lang}.json"),"w"),ensure_ascii=False,indent=1)
print(len(Z),"Schilder")
