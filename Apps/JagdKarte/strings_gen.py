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
 "facility.winds.footer": ("Woher der Wind kommen soll, damit dein Geruch nicht zum Wild zieht. Daraus wird jeden Tag „passt / knapp / heute nicht“.", "Where the wind should come from so your scent doesn't drift to the game. Each day this becomes “good / borderline / not today”."),
 "facility.checked": ("Zuletzt kontrolliert", "Last checked"), "facility.lastCheck": ("Datum", "Date"),
 "facility.edit": ("Einrichtung bearbeiten", "Edit facility"), "facility.delete.q": ("Einrichtung löschen?", "Delete facility?"),
 # Wind
 "wind.n": ("N", "N"), "wind.ne": ("NO", "NE"), "wind.e": ("O", "E"), "wind.se": ("SO", "SE"), "wind.s": ("S", "S"), "wind.sw": ("SW", "SW"), "wind.w": ("W", "W"), "wind.nw": ("NW", "NW"),
 "wind.choose": ("Wind wählen", "Set wind"), "wind.title": ("Wind heute", "Wind today"), "wind.from": ("Wind kommt aus", "Wind from"),
 "wind.footer": ("Von Hand gesetzt gilt bis Mitternacht und hat Vorrang vor Apple Wetter.", "Set by hand it is valid until midnight and takes priority over Apple Weather."),
 "wind.strength": ("Stärke: %d Bft", "Strength: %d Bft"), "wind.bft": ("%d Bft · von Hand", "%d Bft · set by hand"),
 "fit.good": ("passt", "good"), "fit.borderline": ("knapp", "borderline"), "fit.bad": ("heute nicht", "not today"), "fit.unknown": ("offen", "open"),
 # Regionen
 "region.bw": ("Baden-Württemberg", "Baden-Württemberg"), "region.by": ("Bayern", "Bavaria"), "region.be": ("Berlin", "Berlin"),
 "region.bb": ("Brandenburg", "Brandenburg"), "region.hb": ("Bremen", "Bremen"), "region.hh": ("Hamburg", "Hamburg"), "region.he": ("Hessen", "Hesse"),
 "region.mv": ("Mecklenburg-Vorpommern", "Mecklenburg-Vorpommern"), "region.ni": ("Niedersachsen", "Lower Saxony"),
 "region.nw": ("Nordrhein-Westfalen", "North Rhine-Westphalia"), "region.rp": ("Rheinland-Pfalz", "Rhineland-Palatinate"), "region.sl": ("Saarland", "Saarland"),
 "region.sn": ("Sachsen", "Saxony"), "region.st": ("Sachsen-Anhalt", "Saxony-Anhalt"), "region.sh": ("Schleswig-Holstein", "Schleswig-Holstein"),
 "region.th": ("Thüringen", "Thuringia"), "region.at": ("Österreich", "Austria"), "region.ch": ("Schweiz", "Switzerland"),
 # Karte
 "map.kind": ("Kartenart", "Map type"), "map.kind.standard": ("Standard", "Standard"), "map.kind.hybrid": ("Hybrid", "Hybrid"), "map.kind.imagery": ("Satellit", "Satellite"),
 "map.layers": ("Ebenen", "Layers"), "map.layer.facilities": ("Einrichtungen", "Facilities"), "map.layer.harvests": ("Abschüsse", "Harvests"),
 "map.layer.sightings": ("Sichtungen", "Sightings"), "map.noRevier": ("Kein Revier", "No hunting ground"),
 "map.empty": ("Erstes Revier zeichnen", "Draw your first hunting ground"), "map.seatsGood": ("Heute passen %d Sitze zum Wind", "%d stands fit today's wind"),
 "map.press.title": ("Hier eintragen", "Add here"),
 "seat.checked": ("kontrolliert %@", "checked %@"), "seat.rings": ("Ringe 100–300 m", "Rings 100–300 m"), "seat.harvest": ("Abschuss hier", "Harvest here"),
 "seat.noWinds": ("Noch keine guten Windrichtungen eingetragen.", "No good wind directions yet."),
 "seat.goodWinds": ("Gute Windrichtungen: %@", "Good wind directions: %@"),
 "seat.scentOnly": ("Wind %1$@ · dein Geruch zieht nach %2$@", "Wind %1$@ · your scent drifts %2$@"),
 "seat.windText": ("Wind %1$@ · dein Geruch zieht nach %2$@ · gut bei %3$@", "Wind %1$@ · your scent drifts %2$@ · good with %3$@"),
 "seat.lastHarvest": ("Zuletzt: %1$@ am %2$@", "Last: %1$@ on %2$@"), "seat.lastSighting": ("%1$d × %2$@ gesehen am %3$@", "%1$d × %2$@ seen on %3$@"),
 # Revier zeichnen
 "draw.title": ("Revier zeichnen", "Draw hunting ground"),
 "draw.hint": ("Tippe die Ecken der Grenze nacheinander an. Punkte: %d", "Tap the corners of the boundary in order. Points: %d"),
 "draw.undo": ("Zurück", "Undo"), "draw.done": ("Fertig", "Done"), "draw.name.title": ("Name des Reviers", "Name of the hunting ground"),
 "draw.name.placeholder": ("z. B. Hirschberg", "e.g. Deer Hill"), "draw.name.message": ("Etwa %@ ha", "About %@ ha"), "draw.defaultName": ("Revier %d", "Ground %d"),
 # Formulare
 "form.species": ("Wildart", "Species"), "form.more": ("Mehr …", "More …"), "form.sexAge": ("Geschlecht und Alter", "Sex and age"),
 "form.sex": ("Geschlecht", "Sex"), "form.age": ("Altersklasse", "Age class"), "form.weight": ("Gewicht (aufgebr.)", "Weight (dressed)"),
 "form.kg": ("%@ kg", "%@ kg"), "form.optional": ("optional", "optional"), "form.date": ("Datum, Uhrzeit", "Date, time"), "form.seat": ("Sitz", "Stand"),
 "form.none": ("keiner", "none"), "form.hunt": ("Jagdart", "Hunt type"), "form.place": ("Ort", "Place"),
 "form.place.footer": ("Vom Sitz oder vom eigenen Standort übernommen. Lange auf die Karte drücken, um genau dort einzutragen.", "Taken from the stand or your location. Long-press the map to add exactly there."),
 "form.photo": ("Foto hinzufügen", "Add photo"), "form.photo.change": ("Foto ändern", "Change photo"),
 "form.photo.footer": ("Fotos werden nur auf diesem iPhone gespeichert.", "Photos are saved on this iPhone only."),
 "form.note": ("Notiz", "Note"), "form.save.harvest": ("Abschuss sichern", "Save harvest"), "form.count": ("Anzahl: %d", "Number: %d"),
 # Strecke
 "log.harvests.count": ("Abschüsse · %d", "Harvests · %d"), "log.sightings.count": ("Sichtungen · %d", "Sightings · %d"),
 "log.year": ("Jagdjahr", "Hunting year"), "log.allSpecies": ("Alle Wildarten", "All species"), "log.pieces": ("Stück", "head"),
 "log.year.footer": ("Jagdjahr %@ (1. April bis 31. März)", "Hunting year %@ (1 April to 31 March)"),
 "log.empty.title": ("Noch nichts eingetragen", "Nothing added yet"), "log.empty.message": ("Über das Plus unten trägst du Abschüsse und Sichtungen ein.", "Use the plus below to add harvests and sightings."),
 "log.sighting.title": ("%1$d × %2$@", "%1$d × %2$@"),
 "log.share": ("Streckenliste teilen", "Share harvest list"), "log.csv": ("Tabelle", "Table"),
 "log.share.title": ("Streckenliste Jagdjahr %@", "Harvest list, hunting year %@"), "log.share.total": ("Gesamt: %d Stück", "Total: %d head"),
 "log.share.note": ("Vorlage für die eigene Meldung; die App meldet nichts an Behörden.", "Template for your own report; the app reports nothing to authorities."),
 "csv.species": ("Wildart", "Species"), "csv.sex": ("Geschlecht", "Sex"), "csv.age": ("Altersklasse", "Age class"), "csv.count": ("Stück", "Head"), "csv.total": ("Gesamt", "Total"),
 # Ansitz
 "sit.title": ("Ansitz", "Hunt"), "sit.light": ("Büchsenlicht (Richtwert)", "Shooting light (guide)"),
 "sit.noLight": ("Heute keine Dämmerung berechenbar", "No twilight can be calculated today"),
 "sit.sunrise": ("Aufgang", "Sunrise"), "sit.sunset": ("Untergang", "Sunset"), "sit.night": ("Nachtzeit ab", "Night from"),
 "sit.wind": ("Wind %@", "Wind %@"), "sit.wind.manual": ("Tippen zum Wählen", "Tap to set"), "sit.moonLit": ("%d %% beleuchtet", "%d %% lit"),
 "map.fitShort": ("%d Sitze passen heute", "%d stands fit today"),
 "sit.best": ("Bester Sitz", "Best stand"),
 "wind.forecast": ("Wind aus Apple Wetter", "Wind from Apple Weather"), "wind.bft.apple": ("%d Bft · Apple Wetter", "%d Bft · Apple Weather"),
 "wind.forecast.footer": ("Dazu geht nur der auf etwa 1 km gerundete Ort deines Reviers an Apple. Ohne Netz bleibt die Eingabe von Hand.", "Only the location of your hunting ground, rounded to about 1 km, is sent to Apple. Without a connection, the manual setting stays."),
 "wind.legal": ("Datenquellen", "Data sources"),
 "sit.day.today": ("Heute", "Today"), "sit.day.pick": ("Tag wählen", "Choose day"),
 "map.fitOne": ("1 Sitz passt heute", "1 stand fits today"), "map.fitNone": ("Heute passt kein Sitz", "No stand fits today"),
 "sit.windNow": ("Wind jetzt", "Wind now"), "sit.lightUntil": ("Büchsenlicht bis", "Shooting light until"), "sit.remaining": ("noch %@", "%@ left"),
 "sit.which": ("Weitere Sitze", "Other stands"),
 "sit.noSeats.title": ("Noch keine Sitze", "No stands yet"), "sit.noSeats.message": ("Setze Hochsitze über das Plus oder mit langem Druck auf die Karte.", "Add high seats with the plus or by long-pressing the map."),
 "sit.reason.noWinds": ("Gute Windrichtungen fehlen noch", "Good wind directions missing"),
 "sit.reason.good": ("Wind %1$@ passt (gut bei %2$@)", "Wind %1$@ fits (good with %2$@)"),
 "sit.reason.borderline": ("Knapp daneben, gut bei %@", "Just off, good with %@"),
 "sit.reason.bad": ("Geruch zieht nach %1$@ (gut bei %2$@)", "Scent drifts %1$@ (good with %2$@)"),
 "sit.perSeat": ("Strecke je Sitz", "Harvest per stand"), "sit.perSeat.empty": ("Noch keine Abschüsse an Sitzen.", "No harvests at stands yet."),
 "sit.perSeat.locked": ("Mit Premium: Strecke je Sitz", "With Premium: harvest per stand"),
 "sit.footer": ("Büchsenlicht als Richtwert aus der bürgerlichen Dämmerung, auf dem iPhone gerechnet. Nachtzeit nach § 19 BJagdG: 1,5 Stunden nach Sonnenuntergang. Maßgeblich sind Sicht und Landesrecht.", "Shooting light is a guide based on civil twilight, calculated on this iPhone. Night time per German hunting law: 1.5 hours after sunset. Visibility and local law decide."),
 "moon.new": ("Neumond", "New moon"), "moon.waxingCrescent": ("zunehmende Sichel", "Waxing crescent"), "moon.firstQuarter": ("erstes Viertel", "First quarter"),
 "moon.waxingGibbous": ("zunehmend", "Waxing gibbous"), "moon.full": ("Vollmond", "Full moon"), "moon.waningGibbous": ("abnehmend", "Waning gibbous"),
 "moon.lastQuarter": ("letztes Viertel", "Last quarter"), "moon.waningCrescent": ("abnehmende Sichel", "Waning crescent"),
 # Ich
 "me.reviere": ("Reviere", "Grounds"), "me.facilities": ("Einrichtungen", "Facilities"), "me.entries": ("Einträge", "Entries"),
 "me.section.reviere": ("Meine Reviere", "My hunting grounds"), "me.facilityCount": ("%d Sitze und Einrichtungen", "%d stands and facilities"), "me.hectares": ("%@ ha", "%@ ha"),
 "me.noReviere": ("Noch kein Revier. Zeichne es auf der Karte.", "No hunting ground yet. Draw it on the map."),
 "me.rename": ("Revier umbenennen", "Rename hunting ground"),
 "me.section.hunt": ("Jagd", "Hunting"), "me.region": ("Bundesland/Land", "State/country"),
 "me.backup": ("Sichern", "Back up"), "me.backup.name": ("VentoMap Sicherung", "VentoMap backup"),
 "me.backup.footer": ("Die Sicherung ist eine Textdatei mit allen Revieren, Einrichtungen und Einträgen (ohne Fotos). Lege sie in „Dateien“ ab.", "The backup is a text file with all grounds, facilities and entries (without photos). Save it in Files."),
 "me.section.abo": ("Abo", "Subscription"), "me.premium.active": ("Premium ist aktiv", "Premium is active"), "me.premium.show": ("Premium ansehen", "See Premium"),
 "me.manage": ("Abo verwalten oder kündigen", "Manage or cancel subscription"), "me.restore": ("Käufe wiederherstellen", "Restore purchases"),
 "me.restore.ok": ("Käufe wiederhergestellt.", "Purchases restored."), "me.restore.none": ("Kein Kauf gefunden.", "No purchase found."),
 "me.abo.footer": ("Kündigen jederzeit in den Einstellungen deines iPhones unter Apple-ID, Abonnements.", "Cancel any time in your iPhone settings under Apple ID, Subscriptions."),
 "me.section.privacy": ("Datenschutz", "Privacy"), "me.privacy": ("Datenschutzerklärung", "Privacy policy"), "me.support": ("Hilfe und Kontakt", "Help and contact"),
 "me.privacy.footer": ("Kein Konto, keine Analyse-Dienste. Reviere, Einrichtungen, Strecke und Sichtungen werden nur auf diesem iPhone gespeichert.", "No account, no analytics. Grounds, facilities, harvests and sightings are saved on this iPhone only."),
 "me.deleteAll": ("Alle Daten löschen", "Delete all data"), "me.deleteAll.q": ("Alle Reviere, Einrichtungen und Einträge löschen?", "Delete all grounds, facilities and entries?"),
 # Bezahlseite
 "paywall.headline": ("VentoMap Premium", "VentoMap Premium"),
 "paywall.sub": ("Alle Reviere und Sitze auf einer Karte, jeden Tag der passende Sitz zum Wind.", "All grounds and stands on one map, the right stand for the wind every day."),
 "paywall.b.reviere": ("Reviere", "Hunting grounds"), "paywall.b.facilities": ("Einrichtungen", "Facilities"),
 "paywall.b.wind": ("Strecke je Sitz", "Harvest per stand"), "paywall.b.export": ("Streckenliste als Tabelle", "Harvest list as table"),
 "paywall.b.log": ("Strecke und Sichtungen unbegrenzt", "Unlimited harvests and sightings"),
 "paywall.free": ("Gratis bleiben ein Revier, acht Einrichtungen, Strecke, Sichtungen und „Welcher Sitz passt heute?“. Das Kartenbild kommt von Apple-Karten und braucht Netz; deine Einträge gehen immer auch ohne Netz.", "Free forever: one ground, eight facilities, harvests, sightings and “Which stand fits today?”. Map imagery comes from Apple Maps and needs a connection; your entries always work offline."),
 # Fragebogen
 "q.welcome.title": ("Dein Revier auf einer Karte", "Your hunting ground on one map"),
 "q.welcome.sub": ("Grenze, Hochsitze, Strecke und Sichtungen – ohne Konto.", "Boundary, stands, harvests and sightings – no account."),
 "q.welcome.b1": ("Revier zeichnen und Sitze setzen", "Draw your ground and place stands"),
 "q.welcome.b2": ("Vor dem Ansitz sehen, welcher Sitz zum Wind passt", "See which stand fits the wind before you go"),
 "q.welcome.b3": ("Streckenliste zum Jagdjahresende teilen", "Share the harvest list at the end of the season"),
 "q.region.title": ("Wo jagst du?", "Where do you hunt?"), "q.region.sub": ("Für die Jagdzeiten, sobald sie geprüft in der App sind.", "For hunting seasons, once they are verified in the app."),
 "q.role.title": ("Wie jagst du?", "How do you hunt?"), "q.role.sub": ("Damit die App passend startet.", "So the app starts the right way."),
 "q.role.tenant": ("Eigenes Revier (Pacht)", "Own ground (lease)"), "q.role.guest": ("Begehungsschein", "Guest permit"), "q.role.new": ("Jungjäger", "New hunter"),
 "q.finish": ("Weiter", "Continue"),
 "plan.title": ("So startest du", "How to start"),
 "plan.sub": ("Vier Schritte, dann weißt du vor jedem Ansitz, welcher Sitz zum Wind passt.", "Four steps and you know before every hunt which stand fits the wind."),
 "plan.s1": ("Revier zeichnen", "Draw your ground"), "plan.s1.d": ("Ecken der Grenze auf der Karte antippen.", "Tap the boundary corners on the map."),
 "plan.s2": ("Sitze setzen", "Place stands"), "plan.s2.d": ("Für jeden Sitz die guten Windrichtungen wählen.", "Choose the good wind directions for each stand."),
 "plan.s3": ("Wind wählen", "Set the wind"), "plan.s3.d": ("Die Karte färbt jeden Sitz grün, gelb oder rot.", "The map colours every stand green, yellow or red."),
 "plan.s4": ("Strecke eintragen", "Log your harvest"), "plan.s4.d": ("Abschüsse und Sichtungen mit wenigen Tipps.", "Harvests and sightings in a few taps."),
 "plan.privacy": ("Alle Einträge werden nur auf diesem iPhone gespeichert. Keine Flurstücke, kein Konto.", "All entries are saved on this iPhone only. No parcels, no account."),
 "plan.go": ("Zur Karte", "Go to map"),
 # Sprache (Inhaber 14.12.2026)
 "me.language": ("Sprache", "Language"), "me.language.system": ("Wie das iPhone", "Same as iPhone"),
 "me.language.footer": ("Gilt sofort für alle Texte dieser App.", "Applies at once to all texts in this app."),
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
 "law.deOnly": ("Nachtzeit und Jagdjahr folgen hier dem deutschen Bundesjagdgesetz; in Österreich und der Schweiz gelten eigene Regeln.", "Night time and hunting year follow German federal hunting law here; Austria and Switzerland have their own rules."),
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
 "form.place.short": ("Ort und Zeit vom Sitz übernommen – tippen zum Ändern.", "Place and time taken from the stand – tap to change."),
 "law.short": ("Nach deutschem Recht; AT/CH eigene Regeln.", "Per German law; AT/CH have their own rules."),
 "sit.lightRing": ("Gelber Bogen: Büchsenlicht, das heute noch bleibt", "Yellow arc: shooting light left today"),
 "place.zoom": ("Näher heranzoomen, um einen Ort zu wählen.", "Zoom in closer to choose a place."),
}

PLIST = {
 "NSLocationWhenInUseUsageDescription": ("VentoMap zeigt deinen Standort auf der Karte und übernimmt ihn für neue Einträge. Er wird nur auf deinem iPhone gespeichert.",
                                         "VentoMap shows your location on the map and uses it for new entries. It is saved on your iPhone only."),
 "NSPhotoLibraryUsageDescription": ("Für Fotos zu einem Abschuss (nur auf deinem iPhone).", "For photos of a harvest (on your iPhone only)."),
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
