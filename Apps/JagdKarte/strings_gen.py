#!/usr/bin/env python3
"""Erzeugt Resources/<sprache>.lproj/Localizable.strings und InfoPlist.strings der VentoMap in 8 Sprachen.
Quelle: DE/EN hier in S, die übrigen Sprachen in i18n/<sprache>.json (gleiche Schlüssel, übersetzt aus i18n/quelle.json,
von einem zweiten Modell gegengelesen). Nach jeder Änderung an S: i18n/quelle.json neu schreiben (python3 strings_gen.py --quelle),
die neuen Schlüssel in allen i18n/<sprache>.json ergänzen, dann python3 strings_gen.py. Aufruf aus dem App-Ordner."""
import json
import pathlib
import re
import sys

S = {
 # Menü und Allgemeines
 "tab.map": ("Karte", "Map"), "tab.log": ("Strecke", "Harvest"), "tab.sit": ("Ansitz", "Hunt"), "tab.me": ("Ich", "Me"),
 "common.cancel": ("Abbrechen", "Cancel"), "common.close": ("Schließen", "Close"), "common.delete": ("Löschen", "Delete"),
 "common.done": ("Fertig", "Done"), "common.save": ("Sichern", "Save"),
 # Plus-Menü
 "entry.title": ("Eintragen", "Add"),
 "entry.harvest": ("Abschuss", "Harvest"), "entry.harvest.d": ("Ort, Zeit und Sitz werden übernommen", "Place, time and stand are filled in"),
 "entry.sighting": ("Sichtung", "Sighting"), "entry.sighting.d": ("Wild gesehen: Art, Anzahl, Uhrzeit", "Game seen: species, number, time"),
 "entry.facility": ("Einrichtung", "Facility"), "entry.facility.d": ("Hochsitz, Kanzel, Kirrung, Wildkamera …", "High seat, blind, bait site, trail camera …"),
 "entry.revier": ("Revier zeichnen", "Draw hunting ground"), "entry.revier.d": ("Grenze Punkt für Punkt auf der Karte", "Boundary point by point on the map"),
 # Wildarten
 "species.reh": ("Rehwild", "Roe deer"), "species.schwarzwild": ("Schwarzwild", "Wild boar"), "species.rotwild": ("Rotwild", "Red deer"),
 "species.damwild": ("Damwild", "Fallow deer"), "species.sikawild": ("Sikawild", "Sika deer"), "species.muffelwild": ("Muffelwild", "Mouflon"),
 "species.gamswild": ("Gamswild", "Chamois"), "species.fuchs": ("Fuchs", "Fox"), "species.dachs": ("Dachs", "Badger"),
 "species.waschbaer": ("Waschbär", "Raccoon"), "species.marderhund": ("Marderhund", "Raccoon dog"), "species.steinmarder": ("Steinmarder", "Stone marten"),
 "species.iltis": ("Iltis", "Polecat"), "species.nutria": ("Nutria", "Coypu"), "species.feldhase": ("Feldhase", "Brown hare"),
 "species.kaninchen": ("Wildkaninchen", "Rabbit"), "species.fasan": ("Fasan", "Pheasant"), "species.rebhuhn": ("Rebhuhn", "Grey partridge"),
 "species.stockente": ("Stockente", "Mallard"), "species.wildgans": ("Wildgans", "Wild goose"), "species.ringeltaube": ("Ringeltaube", "Wood pigeon"),
 "species.waldschnepfe": ("Waldschnepfe", "Woodcock"), "species.sonstige": ("Sonstige", "Other"),
 "sex.male": ("männlich", "male"), "sex.female": ("weiblich", "female"), "sex.unknown": ("offen", "n/a"),
 "age.young": ("Jungtier", "Young"), "age.yearling": ("Jährling", "Yearling"), "age.adult": ("mehrjährig", "Adult"), "age.unknown": ("offen", "n/a"),
 "age.kid": ("Kitz/Kalb", "Fawn/calf"), "age.piglet": ("Frischling", "Piglet"), "age.yearlingBoar": ("Überläufer", "Yearling"), "age.lamb": ("Lamm/Kitz", "Lamb/kid"),
 "name.rehbock": ("Rehbock", "Roebuck"), "name.ricke": ("Ricke", "Roe doe"), "name.schmalreh": ("Schmalreh", "Yearling doe"), "name.rehkitz": ("Rehkitz", "Roe fawn"),
 "name.frischling": ("Frischling", "Piglet"), "name.ueberlaeufer": ("Überläufer", "Yearling boar"), "name.keiler": ("Keiler", "Boar"), "name.bache": ("Bache", "Sow"),
 "name.kalb": ("%@, Kalb", "%@, calf"), "name.hirsch": ("%@, Hirsch", "%@, stag"), "name.tier": ("%@, Tier", "%@, hind"),
 "hunt.stand": ("Ansitz", "Stand"), "hunt.stalk": ("Pirsch", "Stalk"), "hunt.drive": ("Drückjagd", "Driven hunt"), "hunt.other": ("Sonstige", "Other"),
 # Einrichtungen
 "facility.highSeat": ("Hochsitz", "High seat"), "facility.pulpit": ("Kanzel", "Enclosed stand"), "facility.driveStand": ("Drückjagdbock", "Drive stand"),
 "facility.groundBlind": ("Erdsitz/Schirm", "Ground blind"), "facility.bait": ("Kirrung", "Bait site"), "facility.feeder": ("Fütterung", "Feeder"),
 "facility.saltLick": ("Salzlecke", "Salt lick"), "facility.camera": ("Wildkamera", "Trail camera"), "facility.trap": ("Falle", "Trap"),
 "facility.foodPlot": ("Wildacker", "Food plot"), "facility.water": ("Suhle/Wasser", "Wallow/water"), "facility.parking": ("Parkplatz", "Parking"),
 "facility.rescue": ("Rettungspunkt", "Rescue point"),
 "facility.name": ("Name, z. B. Eichenkanzel", "Name, e.g. Oak stand"), "facility.kind": ("Art", "Type"),
 "facility.winds": ("Gute Windrichtungen", "Good wind directions"),
 "facility.checked": ("Zuletzt kontrolliert", "Last checked"), "facility.lastCheck": ("Datum", "Date"),
 "facility.edit": ("Einrichtung bearbeiten", "Edit facility"),
 # Wind
 "wind.n": ("N", "N"), "wind.ne": ("NO", "NE"), "wind.e": ("O", "E"), "wind.se": ("SO", "SE"), "wind.s": ("S", "S"), "wind.sw": ("SW", "SW"), "wind.w": ("W", "W"), "wind.nw": ("NW", "NW"),
 "wind.choose": ("Wind wählen", "Set wind"), "wind.title": ("Wind heute", "Wind today"), "wind.from": ("Wind kommt aus", "Wind from"),
 "wind.footer": ("Von Hand gesetzt gilt bis Mitternacht und hat Vorrang vor Apple Wetter.", "Set by hand it is valid until midnight and takes priority over Apple Weather."),
 "wind.strength": ("Stärke: %d Bft", "Strength: %d Bft"),
 "fit.good": ("passt", "good"), "fit.borderline": ("knapp", "borderline"), "fit.unknown": ("offen", "open"),
 # Karte
 "map.kind": ("Kartenart", "Map type"), "map.kind.standard": ("Standard", "Standard"), "map.kind.hybrid": ("Hybrid", "Hybrid"), "map.kind.imagery": ("Satellit", "Satellite"),
 "map.layers": ("Ebenen", "Layers"), "map.layer.facilities": ("Einrichtungen", "Facilities"), "map.layer.harvests": ("Abschüsse", "Harvests"),
 "map.layer.sightings": ("Sichtungen", "Sightings"), "map.noRevier": ("Kein Revier", "No hunting ground"),
 "map.empty": ("Erstes Revier zeichnen", "Draw your first hunting ground"),
 "map.press.title": ("Hier eintragen", "Add here"),
 "seat.checked": ("kontrolliert %@", "checked %@"), "seat.rings": ("Ringe 100–300 m", "Rings 100–300 m"), "seat.harvest": ("Abschuss hier", "Harvest here"),
 "seat.noWinds": ("Noch keine guten Windrichtungen eingetragen.", "No good wind directions yet."),
 "seat.goodWinds": ("Gute Windrichtungen: %@", "Good wind directions: %@"),
 "seat.scentOnly": ("Wind %1$@ · dein Geruch zieht nach %2$@", "Wind %1$@ · your scent drifts %2$@"),
 "seat.lastHarvest": ("Zuletzt: %1$@ am %2$@", "Last: %1$@ on %2$@"), "seat.lastSighting": ("%1$d × %2$@ gesehen am %3$@", "%1$d × %2$@ seen on %3$@"),
 # Revier zeichnen
 "draw.title": ("Revier zeichnen", "Draw hunting ground"),
 "draw.hint": ("Tippe die Ecken der Grenze nacheinander an. Punkte: %d", "Tap the corners of the boundary in order. Points: %d"),
 "draw.undo": ("Zurück", "Undo"), "draw.done": ("Fertig", "Done"), "draw.name.title": ("Name des Reviers", "Name of the hunting ground"),
 "draw.name.placeholder": ("z. B. Hirschberg", "e.g. Deer Hill"), "draw.name.message": ("Etwa %@ ha", "About %@ ha"), "draw.defaultName": ("Revier %d", "Ground %d"),
 # Formulare
 "form.species": ("Wildart", "Species"), "form.more": ("Mehr …", "More …"), "form.sexAge": ("Geschlecht und Alter", "Sex and age"),
 "form.weight": ("Gewicht (aufgebr.)", "Weight (dressed)"),
 "form.kg": ("%@ kg", "%@ kg"), "form.date": ("Datum, Uhrzeit", "Date, time"), "form.seat": ("Sitz", "Stand"),
 "form.none": ("keiner", "none"), "form.hunt": ("Jagdart", "Hunt type"), "form.place": ("Ort", "Place"),
 "form.photo": ("Foto hinzufügen", "Add photo"), "form.photo.change": ("Foto ändern", "Change photo"),
 "form.photo.footer": ("Fotos werden nur auf diesem iPhone gespeichert.", "Photos are saved on this iPhone only."),
 "form.note": ("Notiz", "Note"), "form.save.harvest": ("Abschuss sichern", "Save harvest"), "form.count": ("Anzahl: %d", "Number: %d"),
 # Strecke
 "log.harvests.count": ("Abschüsse · %d", "Harvests · %d"), "log.sightings.count": ("Sichtungen · %d", "Sightings · %d"),
 "log.year": ("Jagdjahr", "Hunting year"), "log.allSpecies": ("Alle Wildarten", "All species"), "log.pieces": ("Stück", "head"),
 "log.empty.title": ("Noch nichts eingetragen", "Nothing added yet"), "log.empty.message": ("Über das Plus unten trägst du Abschüsse und Sichtungen ein.", "Use the plus below to add harvests and sightings."),
 "log.sighting.title": ("%1$d × %2$@", "%1$d × %2$@"),
 "log.share": ("Streckenliste teilen", "Share harvest list"), "log.csv": ("Tabelle", "Table"),
 "log.share.title": ("Streckenliste Jagdjahr %@", "Harvest list, hunting year %@"), "log.share.total": ("Gesamt: %d Stück", "Total: %d head"),
 "log.share.note": ("Vorlage für die eigene Meldung; die App meldet nichts an Behörden.", "Template for your own report; the app reports nothing to authorities."),
 "csv.species": ("Wildart", "Species"), "csv.sex": ("Geschlecht", "Sex"), "csv.age": ("Altersklasse", "Age class"), "csv.count": ("Stück", "Head"), "csv.total": ("Gesamt", "Total"),
 # Ansitz
 "sit.title": ("Ansitz", "Hunt"),
 "sit.noLight": ("Heute keine Dämmerung berechenbar", "No twilight can be calculated today"),
 "sit.sunrise": ("Aufgang", "Sunrise"), "sit.sunset": ("Untergang", "Sunset"), "sit.night": ("Nachtzeit ab", "Night from"),
 "sit.wind.manual": ("Tippen zum Wählen", "Tap to set"), "sit.moonLit": ("%d %% beleuchtet", "%d %% lit"),
 "map.fitShort": ("%d Sitze passen heute", "%d stands fit today"),
 "sit.best": ("Bester Sitz", "Best stand"),
 "wind.forecast": ("Wind aus Apple Wetter", "Wind from Apple Weather"),
 "wind.forecast.footer": ("Dazu geht nur der auf etwa 1 km gerundete Ort deines Reviers an Apple. Ohne Netz bleibt die Eingabe von Hand.", "Only the location of your hunting ground, rounded to about 1 km, is sent to Apple. Without a connection, the manual setting stays."),
 "wind.legal": ("Datenquellen", "Data sources"),
 "sit.day.today": ("Heute", "Today"), "sit.day.pick": ("Tag wählen", "Choose day"),
 "map.fitOne": ("1 Sitz passt heute", "1 stand fits today"), "map.fitNone": ("Heute passt kein Sitz", "No stand fits today"),
 "sit.lightUntil": ("Büchsenlicht bis", "Shooting light until"), "sit.remaining": ("noch %@", "%@ left"),
 "sit.which": ("Weitere Sitze", "Other stands"),
 "sit.noSeats.title": ("Noch keine Sitze", "No stands yet"), "sit.noSeats.message": ("Setze Hochsitze über das Plus oder mit langem Druck auf die Karte.", "Add high seats with the plus or by long-pressing the map."),
 "sit.reason.noWinds": ("Gute Windrichtungen fehlen noch", "Good wind directions missing"),
 "sit.reason.good": ("Wind %1$@ passt (gut bei %2$@)", "Wind %1$@ fits (good with %2$@)"),
 "sit.reason.borderline": ("Knapp daneben, gut bei %@", "Just off, good with %@"),
 "sit.reason.bad": ("Geruch zieht nach %1$@ (gut bei %2$@)", "Scent drifts %1$@ (good with %2$@)"),
 "sit.perSeat": ("Strecke je Sitz", "Harvest per stand"), "sit.perSeat.empty": ("Noch keine Abschüsse an Sitzen.", "No harvests at stands yet."),
 "sit.perSeat.locked": ("Mit Premium: Strecke je Sitz", "With Premium: harvest per stand"),
 "moon.new": ("Neumond", "New moon"), "moon.waxingCrescent": ("zunehmende Sichel", "Waxing crescent"), "moon.firstQuarter": ("erstes Viertel", "First quarter"),
 "moon.waxingGibbous": ("zunehmend", "Waxing gibbous"), "moon.full": ("Vollmond", "Full moon"), "moon.waningGibbous": ("abnehmend", "Waning gibbous"),
 "moon.lastQuarter": ("letztes Viertel", "Last quarter"), "moon.waningCrescent": ("abnehmende Sichel", "Waning crescent"),
 # Ich
 "me.reviere": ("Reviere", "Grounds"),
 "me.facilityCount": ("%d Sitze und Einrichtungen", "%d stands and facilities"), "me.hectares": ("%@ ha", "%@ ha"),
 "me.noReviere": ("Noch kein Revier. Zeichne es auf der Karte.", "No hunting ground yet. Draw it on the map."),
 "me.rename": ("Revier umbenennen", "Rename hunting ground"),
 "me.backup": ("Sichern", "Back up"), "me.backup.name": ("VentoMap Sicherung", "VentoMap backup"),
 "me.premium.show": ("Premium ansehen", "See Premium"),
 "me.manage": ("Abo verwalten oder kündigen", "Manage or cancel subscription"), "me.restore": ("Käufe wiederherstellen", "Restore purchases"),
 "me.restore.ok": ("Käufe wiederhergestellt.", "Purchases restored."), "me.restore.none": ("Kein Kauf gefunden.", "No purchase found."),
 "me.privacy": ("Datenschutzerklärung", "Privacy policy"), "me.support": ("Hilfe und Kontakt", "Help and contact"),
 "me.deleteAll": ("Alle Daten löschen", "Delete all data"), "me.deleteAll.q": ("Alle Reviere, Einrichtungen und Einträge löschen?", "Delete all grounds, facilities and entries?"),
 # Bezahlseite
 "paywall.headline": ("Mehr als ein Revier", "More than one ground"),
 "paywall.sub": ("Alle Reviere und Sitze auf einer Karte, jeden Tag der passende Sitz zum Wind.", "All grounds and stands on one map, the right stand for the wind every day."),

 "paywall.b.wind": ("Strecke je Sitz", "Harvest per stand"), "paywall.b.export": ("Streckenliste als Tabelle", "Harvest list as table"),

 "paywall.free": ("Gratis bleiben ein Revier, acht Einrichtungen, Strecke, Sichtungen und „Welcher Sitz passt heute?“. Das Kartenbild kommt von Apple-Karten und braucht Netz; deine Einträge gehen immer auch ohne Netz.", "Free forever: one ground, eight facilities, harvests, sightings and “Which stand fits today?”. Map imagery comes from Apple Maps and needs a connection; your entries always work offline."),
 # Fragebogen
 "q.welcome.title": ("Welcher Sitz passt heute zum Wind?", "Which stand suits today’s wind?"),
 "q.welcome.sub": ("Auf der Karte deines Reviers siehst du, wohin dein Geruch zieht.", "The map of your ground shows where your scent drifts."),



 "q.finish": ("Weiter", "Continue"),
 "plan.title": ("So startest du", "How to start"),
 "plan.s1": ("Revier zeichnen", "Draw your ground"), "plan.s1.d": ("Ecken der Grenze auf der Karte antippen.", "Tap the boundary corners on the map."),
 "plan.s2": ("Sitze setzen", "Place stands"), "plan.s2.d": ("Für jeden Sitz die guten Windrichtungen wählen.", "Choose the good wind directions for each stand."),
 "plan.s3": ("Wind wählen", "Set the wind"), "plan.s3.d": ("Die Karte färbt jeden Sitz grün, gelb oder rot.", "The map colours every stand green, yellow or red."),
 "plan.s4": ("Strecke eintragen", "Log your harvest"), "plan.s4.d": ("Abschüsse und Sichtungen mit wenigen Tipps.", "Harvests and sightings in a few taps."),
 "plan.privacy": ("Alle Einträge werden nur auf diesem iPhone gespeichert. Keine Flurstücke, kein Konto.", "All entries are saved on this iPhone only. No parcels, no account."),
 "plan.go": ("Zur Karte", "Go to map"),
 # Sprache (Inhaber 14.12.2026)
 "me.language": ("Sprache", "Language"), "me.language.system": ("Wie das iPhone", "Same as iPhone"),
 # Bearbeiten und Einlesen (14.12.2026)
 "form.edit.harvest": ("Abschuss bearbeiten", "Edit harvest"), "form.update": ("Änderungen sichern", "Save changes"),
 "me.import": ("Einlesen", "Restore"),
 "me.import.ok": ("%d Einträge eingelesen, schon vorhandene übersprungen.", "%d entries restored, existing ones skipped."),
 "me.import.fail": ("Diese Datei ist keine Sicherung der VentoMap.", "This file is not a VentoMap backup."),
 "move.button": ("Verschieben", "Move"), "move.title": ("Einrichtung verschieben", "Move facility"),
 "move.hint": ("Tippe auf die neue Stelle von „%@“.", "Tap the new spot for “%@”."),
 "move.here": ("Hierher (Fadenkreuz)", "Move here (crosshair)"),
 "draw.setHere": ("Punkt am Fadenkreuz setzen", "Add point at crosshair"),
 # Prüfung 22.12. (P1–P7, D1–D6)
 "wind.asOf": ("Stand %@", "as of %@"),
 "wind.asOf.apple": ("Apple Wetter · Stand %@", "Apple Weather · as of %@"),
 "wind.unavailable.short": ("Wind unbekannt – wählen", "Wind unknown – set it"),
 "wind.unavailable": ("Apple Wetter ist gerade nicht erreichbar. Wähle den Wind bitte von Hand.", "Apple Weather can’t be reached right now. Please set the wind by hand."),
 "wind.noPlace": ("Für Apple Wetter zuerst ein Revier zeichnen – gesendet wird nur dessen Mitte.", "For Apple Weather, first draw a hunting ground – only its centre is sent."),
 "wind.forecastHour": ("Apple Wetter · Vorhersage für %@", "Apple Weather · forecast for %@"),
 "sit.windAtDusk": ("Wind zum Lichtende", "Wind at last light"),
 "sit.wind.unknownDay": ("Wind für diesen Tag unbekannt", "Wind for this day unknown"),
 "sit.wind.unknownDay.note": ("Vorhersage nur mit Apple Wetter, bis 9 Tage", "Forecast only with Apple Weather, up to 9 days"),
 "sit.reason.noWind": ("Erst Wind wählen", "Set the wind first"),
 "sit.noPlace.title": ("Kein Ort für Licht und Mond", "No place for light and moon"),
 "sit.noPlace.message": ("Zeichne ein Revier oder gib den Standort frei, dann rechnet die App Büchsenlicht und Nachtzeit.", "Draw a hunting ground or allow location, then the app calculates shooting light and night time."),
 "place.pick": ("Ort auf der Karte wählen", "Choose place on map"),
 "place.missing": ("Ort fehlt", "No place"),
 "place.title": ("Ort wählen", "Choose place"),
 "place.hint": ("Karte verschieben, bis das Fadenkreuz auf der Stelle liegt.", "Move the map until the crosshair is on the spot."),
 "place.take": ("Ort übernehmen", "Use this place"),
 "seat.sighting": ("Sichtung hier", "Sighting here"),
 "seat.better": ("Besser bei %@", "Better with %@"),
 "seat.more": ("Weitere Aktionen", "More actions"),
 "map.locate": ("Mein Standort", "My location"),
 "list.or": ("oder", "or"),
 "form.whichGame": ("Welches Wild?", "Which game?"),
 "form.todayAt": ("heute %@", "today %@"),
 "me.backup.short": ("Sicherung als Textdatei, ohne Fotos.", "Backup as a text file, without photos."),
 "place.zoom": ("Näher heranzoomen, um einen Ort zu wählen.", "Zoom in closer to choose a place."),
 # Runde 24.12. (Nachprüfungen Runde 3: Wind lang, Lichtstatus, Mond, Rechenseite, Löschen, Filter, Standort)
 "windlong.n": ("Norden", "north"),
 "windlong.ne": ("Nordosten", "northeast"),
 "windlong.e": ("Osten", "east"),
 "windlong.se": ("Südosten", "southeast"),
 "windlong.s": ("Süden", "south"),
 "windlong.sw": ("Südwesten", "southwest"),
 "windlong.w": ("Westen", "west"),
 "windlong.nw": ("Nordwesten", "northwest"),
 "wind.scentTo": ("Dein Geruch zieht nach %@", "Your scent drifts %@"),
 "wind.strength.none": ("Stärke wählen (0–8 Bft)", "Set strength (0–8 Bft)"),
 "wind.asOf.hand": ("von Hand · Stand %@", "set by hand · as of %@"),
 "light.from": ("Büchsenlicht ab %@", "Shooting light from %@"),
 "light.until": ("Büchsenlicht bis %@", "Shooting light until %@"),
 "light.again": ("Büchsenlicht wieder ab %@", "Shooting light again from %@"),
 "light.over": ("Büchsenlicht vorbei", "No shooting light left"),
 "sit.lightFrom": ("Büchsenlicht ab", "Shooting light from"),
 "sit.lightAgain": ("Büchsenlicht wieder ab", "Shooting light again from"),
 "sit.guide": ("Richtwert", "Guide value"),

 "sit.fitNone.day": ("An diesem Tag passt kein Sitz", "No stand fits on this day"),
 "sit.seats": ("Alle Sitze", "All stands"),
 "sit.windLater": ("Zum Lichtende %@", "At last light: %@"),
 "sit.moonrise": ("Mondaufgang", "Moonrise"),
 "sit.moonset": ("Monduntergang", "Moonset"),
 "sit.footer.short": ("Alle Zeiten sind Richtwerte. Es zählen die Sicht vor Ort und das Recht deines Landes.", "All times are guide values. What counts is visibility on site and your local law."),
 "about.title": ("So rechnet die App", "How the app calculates"),
 "about.light.t": ("Büchsenlicht", "Shooting light"),
 "about.light": ("Die App nimmt die bürgerliche Dämmerung: von dem Moment, in dem die Sonne morgens 6 Grad unter dem Horizont steht, bis zum selben Stand am Abend. Wald, Nebel und Wolken kosten Licht. Dann ist früher Schluss.", "The app uses civil twilight: from the moment the sun is 6 degrees below the horizon in the morning until the same point in the evening. Woods, fog and clouds take light away. Then you have to stop earlier."),
 "about.night.t": ("Nachtzeit", "Night time"),
 "about.night": ("Gezeigt wird der Beginn nach deutschem Bundesjagdgesetz, § 19: eineinhalb Stunden nach Sonnenuntergang. Dein Bundesland kann davon abweichen. In Österreich, der Schweiz und anderen Ländern gelten eigene Regeln.", "The app shows the start under section 19 of the German Federal Hunting Act: one and a half hours after sunset. German states can differ. Austria, Switzerland and other countries have their own rules."),
 "about.seasons.t": ("Jagdzeiten", "Hunting seasons"),
 "about.seasons": ("Jagd- und Schonzeiten zeigt die App nicht. Bitte prüfe sie vor jedem Ansitz im Jagdrecht deines Bundeslandes oder Landes.", "The app does not show open or closed seasons. Please check them in your local hunting law before every hunt."),
 "about.year.t": ("Jagdjahr", "Hunting year"),
 "about.year": ("Die Strecke zählt vom 1. April bis zum 31. März, wie in § 11 des Bundesjagdgesetzes.", "Harvests are counted from 1 April to 31 March, as in section 11 of the German Federal Hunting Act."),
 "about.map.t": ("Reviergröße", "Size of the ground"),
 "about.map": ("Die Hektar kommen aus der Grenze, die du gezeichnet hast. Für Pachtvertrag und Behörde zählt die amtliche Fläche.", "The hectares come from the boundary you drew. For leases and authorities, the official area counts."),
 "about.law": ("Bundesjagdgesetz lesen", "Read the Federal Hunting Act (German)"),
 "core.price": ("Karte und Einträge sind gratis. Premium für mehr Reviere und Sitze: %1$@ pro %2$@, jederzeit kündbar.", "The map and your entries are free. Premium for more grounds and stands: %1$@ per %2$@, cancel any time."),
 "core.price.trial": ("Karte und Einträge sind gratis. Premium für mehr Reviere und Sitze: %3$d Tage kostenlos testen, danach %1$@ pro %2$@, jederzeit kündbar.", "The map and your entries are free. Premium for more grounds and stands: %3$d days free, then %1$@ per %2$@, cancel any time."),
 "core.price.unknown": ("Karte und Einträge sind gratis. Premium für mehr Reviere und Sitze; den Preis siehst du vor dem Kauf.", "The map and your entries are free. Premium for more grounds and stands; you see the price before you buy."),
 "q.hero": ("Beispiel: Wind aus Südwest", "Example: wind from the southwest"),
 "form.missing.species": ("Bitte die Wildart wählen", "Please choose the species"),
 "form.missing.name": ("Bitte einen Namen eingeben", "Please enter a name"),
 "form.weight.invalid": ("Bitte eine Zahl bis 400 eingeben", "Please enter a number up to 400"),
 "form.photo.label": ("Foto zum Abschuss", "Photo of the harvest"),
 "form.photo.remove": ("Foto entfernen", "Remove photo"),
 "form.photo.failed": ("Dieses Foto lässt sich nicht öffnen. Bitte ein anderes wählen.", "This photo can’t be opened. Please choose another one."),
 "form.delete.harvest": ("Abschuss löschen", "Delete harvest"),

 "form.delete.sighting": ("Sichtung löschen", "Delete sighting"),

 "form.edit.sighting": ("Sichtung bearbeiten", "Edit sighting"),
 "form.save.sighting": ("Sichtung sichern", "Save sighting"),
 "form.save.facility": ("Einrichtung sichern", "Save facility"),
 "facility.delete": ("Einrichtung löschen", "Delete facility"),
 "facility.delete.note": ("Abschüsse und Sichtungen von hier bleiben erhalten.", "Harvests and sightings from here are kept."),
 "log.allReviere": ("Alle Reviere", "All grounds"),
 "log.filter": ("Filter", "Filter"),
 "log.filter.reset": ("Alles zeigen", "Show all"),
 "log.none.title": ("Nichts zu dieser Auswahl", "Nothing for this selection"),
 "log.csv.locked": ("Tabelle (Premium)", "Table (Premium)"),
 "log.period": ("Jagdjahr %@, 1. April bis 31. März", "Hunting year %@, 1 April to 31 March"),
 "location.off.title": ("Standort ist ausgeschaltet", "Location is turned off"),
 "location.off.message": ("Erlaube VentoMap den Standort in den Einstellungen, dann springt die Karte zu dir.", "Allow location for VentoMap in Settings, then the map jumps to you."),
 "location.off.settings": ("Einstellungen", "Settings"),
 "draw.redo": ("Grenze neu zeichnen", "Redraw boundary"),
 "draw.redo.title": ("Neue Grenze für %@", "New boundary for %@"),

 "me.deleteAll.failed": ("Das Löschen hat nicht geklappt. Bitte versuche es noch einmal.", "Deleting didn’t work. Please try again."),
 "me.deleteAll.note": ("Das lässt sich nicht rückgängig machen. Sichere vorher, was du behalten willst. Ein Abo läuft weiter, bis du es kündigst.", "This can’t be undone. Back up first what you want to keep. A subscription continues until you cancel it."),
 "me.facilityCount.one": ("1 Sitz oder Einrichtung", "1 stand or facility"),
 "me.import.nothing": ("Alles aus dieser Sicherung ist schon da.", "Everything in this backup is already here."),
 "me.import.one": ("1 Eintrag eingelesen, schon vorhandene übersprungen.", "1 entry restored, existing ones skipped."),
 "me.restore.offline": ("Der App Store ist gerade nicht erreichbar. Bitte später noch einmal versuchen.", "The App Store can’t be reached right now. Please try again later."),
 "me.revier.delete": ("Revier löschen", "Delete hunting ground"),

 "me.revier.delete.note": ("Name und Grenze werden gelöscht. Sitze, Abschüsse und Sichtungen bleiben.", "The name and boundary are deleted. Stands, harvests and sightings are kept."),
 "fit.bad": ("passt nicht", "no fit"),
 "facility.winds.footer": ("Woher der Wind kommen soll, damit dein Geruch nicht zum Wild zieht. Daraus wird jeden Tag „passt“, „knapp“ oder „passt nicht“.", "Where the wind should come from so your scent doesn’t drift to the game. Each day this becomes “good”, “borderline” or “no fit”."),
 # Leitbild Dezember 2026: Karte, Aussehen, eigene Bezahlseite
 "map.empty.title": ("Wo jagst du?", "Where do you hunt?"),
 "map.empty.message": ("Zeichne die Grenze deines Reviers. Danach setzt du deine Sitze.", "Draw the boundary of your ground. Then you place your stands."),
 "map.wind": ("Wind %@", "Wind %@"),
 "wind.weaker": ("Schwächer", "Weaker"),
 "wind.stronger": ("Stärker", "Stronger"),
 "form.delete.named": ("„%@“ löschen?", "Delete “%@”?"),
 "log.seen": ("gesehen", "seen"),
 "look.title": ("Aussehen", "Appearance"),
 "look.auto": ("Nachts dunkel", "Dark at night"),
 "look.system": ("Wie das iPhone", "Same as iPhone"),
 "look.dark": ("Immer dunkel", "Always dark"),
 "look.footer": ("Nachts dunkel: Ab der Dämmerung wird die App dunkel, damit das Display dich nicht blendet.", "Dark at night: from dusk the app turns dark so the screen doesn’t dazzle you."),
 "me.data": ("Daten sichern und löschen", "Back up and delete data"),
 "me.premium.name": ("Premium", "Premium"),
 "me.premium.on": ("aktiv", "active"),
 "me.premium.off": ("nicht aktiv", "not active"),
 "about.offline": ("Das Kartenbild kommt von Apple-Karten und braucht Netz. Deine Einträge gehen auch ohne.", "The map image comes from Apple Maps and needs a connection. Your entries work without one."),
 "paywall.b.unlimited": ("Beliebig viele Reviere und Einrichtungen", "As many grounds and facilities as you like"),
 "pay.yearly": ("Jährlich", "Yearly"),
 "pay.monthly": ("Monatlich", "Monthly"),
 "pay.perMonth": ("%@ im Monat", "%@ a month"),
 "pay.fine.trial": ("Erste Abbuchung am %1$@: %2$@ pro %3$@. Verlängert sich automatisch, kündbar bis 24 Stunden vor Ablauf.", "First charge on %1$@: %2$@ per %3$@. Renews automatically, cancel up to 24 hours before it ends."),
 "pay.free": ("Gratis bleiben ein Revier, acht Einrichtungen und alle Einträge.", "One ground, eight facilities and all your entries stay free."),
 "pay.example": ("Beispielrevier", "Example ground"),
 "pay.remind": ("An Tag %d erinnern wir dich, dass der Test bald endet.", "On day %d we remind you that the trial ends soon."),
 "pay.remind.ask": ("Wenn du Mitteilungen erlaubst, erinnern wir dich an Tag %d, dass der Test bald endet.", "If you allow notifications, we remind you on day %d that the trial ends soon."),
 # Beispiel-Revier (Begrüßung, Bildschirmfotos): Eigennamen in jeder Sprache
 "demo.revier": ("Hirschberg", "Deer Hill"),
 "demo.oak": ("Eichenkanzel", "Oak Stand"),
 "demo.meadow": ("Wiesenleiter", "Meadow Ladder"),
 "demo.stream": ("Bachsitz", "Brook Stand"),
 "demo.thicket": ("Dickungsrand", "Thicket Edge"),
 "demo.bait": ("Kirrung Buche", "Beech Bait"),
 "demo.camera": ("Wildkamera Suhle", "Wallow Camera"),
}

PLIST = {
 "NSLocationWhenInUseUsageDescription": ("VentoMap zeigt deinen Standort auf der Karte und übernimmt ihn für neue Einträge. Er wird nur auf deinem iPhone gespeichert.",
                                         "VentoMap shows your location on the map and uses it for new entries. It is saved on your iPhone only."),
 "NSPhotoLibraryUsageDescription": ("Für Fotos zu einem Abschuss (nur auf deinem iPhone).", "For photos of a harvest (on your iPhone only)."),
 "NSCameraUsageDescription": ("Die Kamera wird nur für Fotos verwendet, die in der App aufgenommen werden.", "The camera is used only for photos taken in the app."),
}
LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
here = pathlib.Path(__file__).resolve().parent
PH = re.compile(r"%(?:\d\$)?[@dfs%]")


def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def table(lang):
    if lang in ("de", "en"):
        i = 0 if lang == "de" else 1
        t = {k: v[i] for k, v in S.items()}
        t.update({f"plist.{k}": v[i] for k, v in PLIST.items()})
        return t
    return json.loads((here / "i18n" / f"{lang}.json").read_text(encoding="utf-8"))


if "--quelle" in sys.argv:
    q = {k: {"de": v[0], "en": v[1]} for k, v in S.items()}
    q.update({f"plist.{k}": {"de": v[0], "en": v[1]} for k, v in PLIST.items()})
    (here / "i18n" / "quelle.json").write_text(json.dumps(q, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    sys.exit(0)

de = table("de")
for lang in LANGS:
    t = table(lang)
    missing = set(de) - set(t)
    extra = set(t) - set(de)
    bad = [k for k in de if k in t and sorted(PH.findall(de[k])) != sorted(PH.findall(t[k]))]
    if missing or extra or bad:
        sys.exit(f"{lang}: fehlend {sorted(missing)[:5]}, zu viel {sorted(extra)[:5]}, Platzhalter falsch {bad[:5]}")
    d = here / "Resources" / f"{lang}.lproj"
    d.mkdir(parents=True, exist_ok=True)
    lines = [f'"{k}" = "{esc(t[k])}";' for k in de if not k.startswith("plist.")]
    (d / "Localizable.strings").write_text("/* Erzeugt von strings_gen.py */\n" + "\n".join(lines) + "\n", encoding="utf-8")
    plist = [f'"{k}" = "{esc(t["plist." + k])}";' for k in PLIST]
    (d / "InfoPlist.strings").write_text("\n".join(plist) + "\n", encoding="utf-8")
print(len(S), "Schlüssel,", len(LANGS), "Sprachen")
