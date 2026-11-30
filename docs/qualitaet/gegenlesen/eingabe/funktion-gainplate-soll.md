# GainPlate: unser Soll (Merkmale, was wir wollen, Stand)

Stand-Zeichen: u = umgesetzt, g = gebaut, Prüfung offen, y = teilweise, r = neu aufgenommen und noch nicht gebaut, andere Zeichen = geplant oder bewusst nicht. Die Bewertungen der Konkurrenz sind absichtlich weggelassen.

nische Essen fotografieren, Kalorien und Eiweiß zählen, um zuzunehmen (ab 18)
unserpreis Monat 5,99 €, Jahr 30,99 €, 7 Tage kostenlos (laut docs/PREISE.md)

# Design und Optik

## Erscheinungsbild
- Ruhiger, aufgeräumter Tagesbildschirm | Soll: Ein Ring, oben eine Zeile „so viel fehlt noch“, sonst Ruhe | Stand: u | Mit Bild belegt
- Hochwertig, ohne Werbung | Soll: Nie Werbung | Stand: u
- Eigenes Gesicht (Farbe, Aufbau) | Soll: Eigene Akzentfarbe, eigener Aufbau, Apple-Niveau | Stand: g | Urteil des Inhabers am iPhone steht aus

## Tonfall
- Sprache des Zunehmens, keine roten Zahlen | Soll: „Noch offen“ statt „übrig“, nie Warnfarben | Stand: u
- Ehrliche Zahlen (Spanne statt Scheingenauigkeit) | Soll: „650 bis 800 kcal“, dazu „gezählt werden …“ | Stand: u | Bei keinem belegt
- Herkunft jeder Zahl sichtbar | Soll: An jedem Eintrag steht, woher die Zahl kommt: Packung, feste Liste, eigener Wert oder Foto-Schätzung | Stand: u | G-A7. Herkunft je Eintrag mit Tests belegt; Etikett läuft als „Packungswert“

# Usability

## Einstieg
- Erstes Ergebnis ohne Bezahlen | Soll: Gratis-Auswertungen, Bezahlseite erst nach dem ersten Ergebnis | Stand: u
- Ohne Konto nutzbar | Soll: Kein Konto, sofort los | Stand: u
- Persönlicher Plan nach kurzem Fragebogen | Soll: Wenige Fragen, dann Plan mit „Das ist eine Rechnung, keine Zusage“ | Stand: u
- Zwei Wege: Muskeln aufbauen oder wenig Appetit | Soll: Gleich am Anfang wählen: „Muskeln aufbauen“ oder „wenig Appetit, Gewicht zurückgewinnen“; beim zweiten Weg und bei Warnzeichen steigt das Ziel nie von selbst | Stand: y | G-A5. Fragen nach Ziel und Appetit gebaut; eigener Weg „Gewicht zurückgewinnen“ fehlt

## Alltag
- Wenige Tipper je Mahlzeit | Soll: Foto, Ergebnis, ein Knopf | Stand: u | Im Simulator gemessen
- Gleiche Mahlzeit mit einem Tipp noch einmal | Soll: „Oft gegessen“ auf dem Start, „Noch einmal eintragen“ | Stand: u
- Tage vor und zurück, Mahlzeiten getrennt | Soll: Tagebuch je Tag, Frühstück bis Abend getrennt | Stand: u
- Eintrag auf anderen Tag legen, mehrere verschieben | Soll: Datum und Uhrzeit am Eintrag ändern; nach Mitternacht fragt die App „zu gestern?“; mehrere Einträge kopieren oder verschieben, mit Rückgängig | Stand: y | G-A10. Datum und Uhrzeit je Eintrag änderbar; „zu gestern?“, mehrere auf einmal und Rückgängig fehlen
- Deutsch, Gramm, deutsche Lebensmittel | Soll: Deutsch, Gramm, Packungswerte aus offener Lebensmittel-Liste | Stand: u
- Vorlese-Hilfe und große Schrift | Soll: Foto, Ergebnis und Eintragen mit Vorlese-Hilfe (VoiceOver) und größter Schrift geprüft, nichts abgeschnitten | Stand: y | G-A16. Große Schrift mit Bildern belegt; Vorlese-Hilfe nur beschriftet, nie am iPhone durchgespielt

# Technik, Tempo, Verlässlichkeit

## Auswertung
- Foto-Ergebnis in Sekunden | Soll: Ergebnis in wenigen Sekunden, gemessen am ältesten unterstützten iPhone | Stand: g | G-A15. Im Simulator 20 bis 29 Sekunden bis ins Tagebuch; Messung am ältesten iPhone fehlt
- Foto-Erkennung trifft | Soll: An gewogenen Mahlzeiten gemessen, Fehler für Kalorien und Eiweiß getrennt; die Spanne ist daran geeicht | Stand: y | G-A14. Vorbild Foodvisor. Gemessen: 20 fremde gewogene Teller, nur Kalorien, Testmodell; eigener Prüfsatz, Eiweiß und endgültiges Modell fehlen
- Gleiche Mahlzeit, gleiches Ergebnis | Soll: Feste Rechenregel, Wiederholung gemessen | Stand: y | Mit dem Testmodell gemessen (575 bis 580 kcal); mit dem endgültigen Modell offen
- Foto-Auswertung ganz auf dem iPhone, ohne Netz | Soll: Bewusst nicht zum Start: Eine Erkennung auf dem iPhone ist heute deutlich ungenauer, braucht neueste iPhones und einen großen Download | Stand: x | Vorbild ProTrack AI. Später erneut prüfen

## Daten
- Gespeichert wird nur auf dem iPhone | Soll: Gespeichert wird nur auf dem iPhone. Das Foto geht zur Auswertung an die KI und wird dort nicht gespeichert; das steht vor dem ersten Foto. Ein Test prüft jede Übertragung gegen das Datenblatt | Stand: u
- Alle Daten löschen mit einem Knopf | Soll: Löscht auch Maße, Fotos, eigene Gerichte und Widget | Stand: u
- Sicherung für ein neues iPhone, ohne Konto | Soll: Verschlüsselte Sicherungsdatei; Einträge, Gerichte, Gewichte und Einstellungen kommen auf dem neuen iPhone wieder an | Stand: r | G-A12. Bisher nur Tabelle (CSV), kein Wiedereinlesen

# Funktionsumfang

## Eintragen
- Mahlzeit per Foto: Kalorien und Eiweiß | Soll: Foto ergibt Kalorien, Eiweiß, Kohlenhydrate, Fett | Stand: u
- Gegessen statt serviert | Soll: Nach dem Foto: „alles“, „etwa die Hälfte“ oder „Rest fotografieren“; nur das Gegessene zählt | Stand: y | G-A1. Portions-Regler („mehr oder weniger gegessen?“) deckt einen Teil; Frage und Rest-Foto fehlen
- Ergebnis berichtigen (Posten, Menge) | Soll: Posten abwählen, Portions-Regler, „Was fehlt?“ in einem Satz | Stand: u
- Frage nach verstecktem Fett (Öl, Butter) | Soll: Ein Tipp: „War Öl oder Butter dabei?“ | Stand: u | Bei keinem belegt
- In Worten oder gesprochen eintragen | Soll: Satz tippen oder diktieren | Stand: u
- Nur eine Zahl eintragen (Schnell-Eintrag) | Soll: Kalorien und Eiweiß von Hand eintippen, ohne Suche | Stand: u | Blatt „Ohne Foto eintragen“
- Strichcode scannen | Soll: Strichcode mit Packungswerten | Stand: g | Kamera-Scanner nur am iPhone prüfbar
- Lebensmittel suchen | Soll: Suche in offener Lebensmittel-Liste, kostet keine Auswertung | Stand: u | Vorbild Fddb. Keine eigene Riesen-Datenbank, siehe Widersprüche
- Amtliche deutsche Nährwert-Liste in der App | Soll: Deutsche Grundwerte mit Herkunft auf dem iPhone, damit Suche und Werte auch ohne Netz gehen | Stand: r | Vorbild Fddb. Braucht Prüfung von Nutzungsrecht und Größe; bis dahin offene Liste übers Netz
- Nährwert-Etikett fotografieren | Soll: Etikett fotografieren, Werte je 100 g übernehmen, Menge wählen | Stand: g | Gebaut, Texterkennung ohne KI, mit Tests; Kamera nur am iPhone prüfbar
- Eigenes Produkt bei unbekanntem Strichcode | Soll: Etikett fotografieren oder Werte tippen, privat speichern; beim nächsten Scan kommt genau dieses Produkt | Stand: y | G-A8. Etikett lesen gebaut, gilt aber nur für den einen Eintrag; Speichern zum Strichcode fehlt
- Eigene Rezepte aus Zutaten anlegen | Soll: Eigenes Gericht aus Zutaten speichern und als Portion eintragen | Stand: u | Mit Test, Bau-Lauf grün (30.11.)
- Gekochtes Gericht nach Gewicht aufteilen | Soll: Topf wiegen, Portion wiegen: „280 g gegessen“ statt „0,37 Portionen“ | Stand: r | G-A9. Eigene Gerichte teilen heute nur nach Portionen
- Portion mit dem Tiefensensor messen | Soll: Später prüfen. Enger wird die Spanne zuerst über Rückfragen („Milch oder Wasser?“) und „gegessen statt serviert“ | Stand: o | Vorbild SnapCalorie. Keine Pflicht, ganz hinten in der Reihenfolge

## Ziel und Plan
- Tagesziel als Überschuss | Soll: Ziel mit Überschuss, nach Appetit und Tempo | Stand: u
- Ziel passt sich jede Woche ans echte Gewicht an | Soll: Wochen-Abgleich: ein Satz, zwei Gewichte, „übernehmen“ oder „beibehalten“ | Stand: u | Nie „weniger essen“ bei Essstörungs-Hinweis
- Echten Tagesbedarf aus Essen und Gewicht errechnen | Soll: Aus Eingetragenem und Gewichtsverlauf den Bedarf schätzen, als ruhige Kurve zeigen und im Abgleich nutzen; bei dünner Datenlage: geschätzter Bedarf und keine Änderung | Stand: g | Vorbild MacroFactor. „Dein Bedarf“ als Spanne, erst ab genug Tagen. Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Fehlender Tag ist nie null | Soll: Vor dem Abgleich: „War der Tag vollständig eingetragen?“; nicht Eingetragenes zählt nie als „nichts gegessen“; zu wenige brauchbare Tage: Ziel bleibt | Stand: u | G-A3. Frage „War gestern vollständig?“, unvollständige Tage zählen nicht, Ziel bleibt; mit Tests, Bau-Lauf grün (30.11.)
- Ziel sperren (mit Arzt oder Beratung vereinbart) | Soll: Ein vereinbartes Ziel lässt sich sperren; der Abgleich überschreibt es nie | Stand: g | G-A4. Gelöst über Programm „Von Hand“: die App schlägt dann nie etwas vor, einzelne Tage sperrbar. Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Ziel jederzeit selbst ändern | Soll: Kalorien und Eiweiß im Profil verstellen, Fragebogen neu starten | Stand: u | Zielgewicht und Tempo nur über neuen Fragebogen
- Nach dem Zunehmen: Halten oder Pause | Soll: „Gewicht halten“ oder „Ziel pausieren“ ohne neuen Fragebogen; die App drängt dann nicht weiter zum Auffüllen | Stand: r | G-A6. Bisher nicht gebaut
- Gewichtskurve mit Trend | Soll: Trendlinie, Tageswerte als Punkte, Ziel-Linie | Stand: u
- Kalorien und Eiweiß zuerst, Fett und Kohlenhydrate dahinter | Soll: Ring mit Kalorien und Eiweiß vorn, Fett und Kohlenhydrate in den Details | Stand: y | Kalorien und Eiweiß stehen zuerst; Fett und Kohlenhydrate noch auf derselben Karte statt in den Details
- Wochenplan mit Einkaufsliste | Soll: 7 Tage, Gericht tauschen, Einkaufsliste zum Abhaken und Teilen | Stand: u
- Ausschlüsse gelten überall (ohne Fleisch, Milch, Nüsse) | Soll: Einmal wählen, gilt im Wochenplan, bei Auffüll-Ideen und Teller-Zugaben; Abneigungen werden nie vorgeschlagen | Stand: u | G-A19. Auswahl im Profil, gilt für Wochenplan, Auffüll-Ideen und Zugaben; mit Test, Bau-Lauf grün (30.11.). War bis heute nicht geplant
- Rezepte „viel Energie, kleine Portion“ | Soll: Gerichte und Auffüll-Ideen mit vielen Kalorien | Stand: y | Bisher 12 feste Gerichte und 10 Auffüll-Ideen
- Wochentage mit eigenen Zielwerten | Soll: Trainingstage antippen, dort Zuschlag in kcal; Ruhetage nie unter dem Grundziel | Stand: u | Mit Tests, Bau-Lauf grün (30.11.)
- Auswertung über Woche und Monat (Durchschnitt, erreichte Tage) | Soll: Wochen- und Monatsblick: Durchschnitt, Tage im Ziel | Stand: u | Mit Test, Bau-Lauf grün (30.11.)
- Vitamine und 100 Nährstoffe | Soll: Weitere Nährwerte nur aus Packung und Liste, nie aus dem Foto geschätzt; eine Ebene tiefer, nicht auf dem Start | Stand: g | Vorbild MacroFactor. Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Wasser, Nahrungsergänzung abhaken | Soll: Bewusst nicht: lenkt vom Ziel ab | Stand: x
- Fasten, Abnehm-Programme, Lektionen, Trainingsplan | Soll: Bewusst nicht: falsche Richtung, lenkt ab | Stand: x
- Sport und Schritte eintragen, verbrannte Kalorien gutschreiben | Soll: Bewusst nicht: keine Sportkalorien automatisch gutschreiben; Trainingstage bekommen einen selbst gewählten Zuschlag, den Rest korrigiert der Wochen-Abgleich am Gewicht | Stand: x

## Auswertung und Programm (Vorbild MacroFactor, aus der Bildschirmaufnahme des Inhabers)
- Kopfkarte zum Wischen: Woche, Bilanz, Tag | Soll: Drei Ansichten oben auf „Heute“; Woche als sieben Balken | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Umschalten „gegessen“ oder „noch offen“ | Soll: Ein Tipp wechselt die Sicht; im Schutzfall keine Restzahl | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Übersicht selbst zusammenstellen | Soll: Kacheln an, aus und umsortieren; liegt eine Ebene tiefer, vorne bleibt es einfach | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Einblicke mit Zeitraum (Woche bis alles), Ziellinie und Erklärung | Soll: Kacheln Bedarf, Gewichtstrend, Bilanz, Zielfortschritt; jede öffnet eine Seite mit Zeitraum und Erklärung | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Gewohnheiten als Monatsraster (Wiegen, Eintragen) | Soll: Raster ohne Druck, abschaltbar; im Schutzfall ohne Wiegen | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Programm: geführt, gemeinsam oder von Hand | Soll: Geführt (App schlägt vor), gemeinsam (eigene Makros, App passt Kalorien an), von Hand; Eiweiß in Gramm je Kilo | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Tagebuch als Zeitleiste nach Stunden | Soll: Als Einstellung; die einfache Liste bleibt Standard | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Ein Eintragen-Blatt mit Reitern (Scannen, Suchen, KI, Schnell, Eigenes) | Soll: Alle Wege auf einem Blatt, Suchverlauf zuerst | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Export mit Zeitraum, kurz oder ausführlich | Soll: Zeitraum wählen; kurz (ein Tag je Zeile) oder ausführlich (jede Mahlzeit), auch ohne Abo | Stand: g | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft
- Einheiten umstellen (Pfund, Kilojoule) | Soll: Für andere Länder wählbar | Stand: o | Vorbild MacroFactor. Für den Start in Deutschland nicht nötig
- Neues, ruhigeres Aussehen (Etappe 2) | Soll: Orange nur für die Hauptaktion, vier Schriftgrößen, Mahlzeiten als Liste, Foto ist die erste Aktion auf „Heute“ | Stand: o | Zehn Änderungen von OpenAI im Wortlaut liegen vor; noch nicht gebaut
- App-Symbol wählen, Einführung neu starten | Soll: Kleine Extras im Profil | Stand: o | Vorbild MacroFactor, niedrige Priorität
- Schritte zählen | Soll: Bewusst nicht zum Start: fürs Zunehmen kaum Nutzen, mehr Gesundheitsdaten | Stand: x
- Hilfe-Bot, Wunschliste mit Abstimmung, öffentliche Lebensmittel-Liste füllen | Soll: Bewusst nicht: braucht Konto und Server. Stattdessen Hilfe-Seiten in der App und ein Mail-Knopf | Stand: x

## Plan und Dranbleiben (Vorbild BULKR, aus der Bildschirmaufnahme des Inhabers)
- Plan-Fragen: Kochzeit, Geldbeutel, Abwechslung | Soll: Drei Fragen steuern den Wochenplan | Stand: u | Im grünen Bau-Lauf vom 30.11.
- Anderen Plan würfeln | Soll: Ein Knopf erstellt einen neuen Wochenplan | Stand: g | Im Code vorhanden, eigener Test nicht gefunden
- Zähler bis zum nächsten Wochen-Abgleich („Tag 5 von 14, Wiegungen 1 von 3“) | Soll: Karte zeigt, was bis zum Abgleich noch fehlt | Stand: u | Im grünen Bau-Lauf vom 30.11.
- Sprachbefehle (Siri): „Mahlzeit fotografieren“, „Heute ansehen“ | Soll: Zwei Kurzbefehle | Stand: g | Im grünen Bau-Lauf; nur am iPhone prüfbar
- Seite „Quellen und Methoden“ | Soll: Eine Seite im Profil: woher Formeln und Werte kommen | Stand: u | Im grünen Bau-Lauf vom 30.11.
- Vergangenes Gewicht nachtragen | Soll: Gewicht für einen früheren Tag eintragen | Stand: o | Im Code nicht gefunden
- Restaurant-Ketten und Speisekarte fotografieren | Soll: Bewusst nicht zum Start: braucht Daten der Ketten | Stand: x
- Schummel-Mahlzeiten, Diät-Modus | Soll: Bewusst nicht: Diät-Sprache passt nicht zum Zunehmen mit Schutz | Stand: x

## Dranbleiben
- Serie und Abzeichen | Soll: Serie abschaltbar, zeigt nie einen Verlust, wird nie verkauft | Stand: y | Serie ohne Strafe gebaut; Ausschalten fehlt
- Erinnerung zur Essenszeit und zum Wiegen | Soll: Uhrzeit frei wählbar, leise, pausierbar, nie mehrere Mahnungen; der Text nennt die fehlende Menge („15 Uhr: 400 kcal fehlen noch“); Wiegen wöchentlich | Stand: y | G-A20. Gebaut: aus, bis man sie einschaltet; dann feste Zeiten 13 und 19:30 Uhr mit festem Text, Wiegen montags. Fehlt: eigene Uhrzeit, Pause, fehlende Menge
- Persönliche Appetit-Zeiten | Soll: Nach einer Mahlzeit freiwillig „ging leicht“ oder „ging schwer“; nach einigen Tagen schlägt die App eine eigene Erinnerungszeit vor | Stand: r | G-A21. Später, nach G-A20
- Kleines Fenster auf dem Startbildschirm (Widget) | Soll: Widget „Noch x kcal“ | Stand: g | Gebaut, am iPhone ungeprüft
- Apple Health | Soll: Gewicht aus Health lesen | Stand: g | Gebaut, am iPhone ungeprüft
- Apple Watch | Soll: Bewusst nicht zum Start: das iPhone allein genügt; später prüfen | Stand: x
- Körpermaße und Fortschrittsfotos | Soll: Freiwillig und nicht im Einstieg: Maße und Foto-Vergleich, Fotos verlassen das iPhone nie | Stand: u
- Geschätzter Körperfettanteil | Soll: Bewusst nicht: aus Gewicht allein nicht ehrlich zu schätzen, und für Menschen mit Essstörung riskant | Stand: x
- Freunde und Gemeinschaft | Soll: Bewusst nicht: Vergleich mit anderen setzt unter Druck und braucht ein Konto | Stand: x

# Drumherum

## Verlauf und Weitergeben
- Tagebuch und Verlauf | Soll: Alle Tage, alle Mahlzeiten, Summe gegen Ziel | Stand: u
- Export | Soll: Tagebuch und Gewicht als Tabelle (CSV), auch ohne Abo | Stand: u
- Bericht fürs Arztgespräch | Soll: Eine Seite für den gewählten Zeitraum: Gewichtstrend, „wenig gegessen“ getrennt von „nicht notiert“; Fotos nur nach Auswahl | Stand: r | G-A11. Bisher nur Tabelle (CSV)
- Ergebnis teilen | Soll: Kleiner Teilen-Knopf am Ergebnis, nur nach bewusster Auswahl | Stand: u

# Preis und Bezahlmodell

## Preis
- Preis im Monat | Soll: 5,99 € | Stand: g | Preis laut docs/PREISE.md; wird bei Apple eingestellt, dort noch nachsehen
- Preis im Jahr | Soll: 30,99 € | Stand: g | Wie im Monat

## Fairness
- Kostenlos testen | Soll: 7 Tage kostenlos, Datum der ersten Abbuchung sichtbar | Stand: u
- Wenige, klare Stufen, keine Zusatzkäufe | Soll: Genau zwei: Monat und Jahr. Kein Wochenabo, kein Rabatt-Trick | Stand: u
- Abo auf neuem iPhone wiederherstellen, ohne Konto | Soll: Knopf „Wiederherstellen“ auf der Bezahlseite und im Profil | Stand: u
- Nach Testende ohne Abo bleibt alles lesbar | Soll: Ohne Abo bleiben Tagebuch, Export und Löschen offen; das Abo schaltet nur neue Auswertungen frei | Stand: g | G-A17. Im Code sperrt nur die Auswertung; Test für die Zeit nach dem Testende fehlt, Kauf nur am iPhone prüfbar

# Schutz

## Verantwortung
- Ab 18, Hinweis bei niedrigem Gewicht oder Essstörung | Soll: Altersgrenze, Hilfe-Hinweis, nie „weniger essen“ | Stand: u | Bei keinem belegt
- Schutz greift überall | Soll: Bei Hinweis auf Essstörung pausieren Erinnerungen, Auffüll-Vorschläge und jede Zielsteigerung | Stand: u | G-A18. Im Schutzfall keine Erinnerungen, kein Zielvorschlag, neutrale Anzeige; mit Tests, Bau-Lauf grün (30.11.)
- Zahlenarme Ansicht | Soll: Wahlweise „Mahlzeit notiert“ statt Zahlen, für alle, die das Zählen belastet | Stand: r | G-A13. Bisher nicht gebaut

# Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

## Hilfe für Wenig-Esser
- „So füllst du heute die Lücke“ mit drei Vorschlägen | Soll: Drei Ideen passend zur Lücke, bei kleinem Appetit zuerst Trinkbares | Stand: u | Auch BulkMate und Klyo haben Vorschläge; mit Spanne und Schutz bei keinem belegt
- „Heute geht nur wenig“ | Soll: Höchstens zwei kleine Vorschläge nach klein, kalt, weich, trinkbar oder ohne Kochen, aus eigenen gut vertragenen Speisen; „heute nichts vorschlagen“ gleichwertig | Stand: y | G-A2. Vorbild BulkMate, Klyo. Bei kleinem Appetit kommt Trinkbares zuerst (feste Liste); eigene Speisen und „heute nichts vorschlagen“ fehlen
- „Mach aus diesem Teller 200 kcal mehr“ | Soll: Unter jedem Ergebnis Zugaben mit Zahl (Öl, Käse, Nüsse), passend zum Gericht, mit einem Tipp dazu eingetragen | Stand: u | Mit Test, Bau-Lauf grün (30.11.). In dieser Verbindung bei keinem belegt
- Wochen-Abgleich in einem Satz, ohne Fachwörter | Soll: „Diese Woche +0,1 kg, Ziel war +0,3: ab morgen 150 kcal mehr“ | Stand: u
