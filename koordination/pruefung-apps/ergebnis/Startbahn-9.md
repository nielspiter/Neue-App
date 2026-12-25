# Startbahn (Avinota): Ergebnis Runde 9

- Zweig `claude/flugtracker-leitbild` · Code-Stand `aa8acdbb0ee08a1eebf96e7f53897370967517ef`, danach nur Fotos: `0e2054d6bdbd049e7db484c72c208699409f3e0a`
- Bau und Tests: Lauf 51727792788, grün, 101 Tests, 0 Fehler, Prüfstand `8846a896e0e3410e812b536a5c3685a3c9134e00` (App-Ordner und `Packages` gleich dem Code-Stand; anders nur Prüf-Einstellungen für den Mac-Lauf).
- Fotos: Lauf 51727913883, derselbe Prüfstand, 131 Bilder, alle angesehen. **Eins ist daneben gegangen:** Bild 05 zeigte noch den Startbildschirm des iPhones, weil die App auf dem langsamen Mac gerade erst aufging. Dort liegt das Bild 05 aus Lauf 51685033337 (Stand `01d2381fa`). Die Seite hat sich seither nicht geändert: Sieben verglichene Startseiten aus beiden Läufen zeigen keinen sichtbaren Unterschied, und Bild 20 (dieselbe Seite) weicht von 05 nur in der Schlusszeile ab. Der Satz stammt also streng genommen aus zwei Ständen; ein neuer Lauf nur für Bild 05 würde das beheben, die vier Läufe waren aber verbraucht. Liegt unter `docs/screenshots/Startbahn-*.jpg`, die 53 alten Bilder sind entfernt.
- Davor: Lauf 1, CI 51662171971 (Prüfstand `745377d56`): App gebaut, Tests rot, weil eine Testzeile einen alten Namen nutzte; Fotos 51662309555 (derselbe Stand) grün, 131 Bilder, alle neben den Entwurf gelegt. Lauf 2, CI 51668877951 (Prüfstand `ccac1b54f`): 99 von 100 Tests grün, rot nur `testHeadLineSaysOneThing` (der Test suchte „Wien“, die App lief englisch mit „Vienna“). Lauf 3, CI 51684903967 und Fotos 51685033337 (Prüfstand `7defee28b`): beide grün, 101 Tests; am Fotosatz weitere Abweichungen gefunden (Bild 25 leer, 37 zu früh).
- Kern (`Packages/PhotoCore`) unverändert. Übersetzungen: `scripts/check_strings.py` OK.

## Aufgaben

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Oberfläche nach H2 | umgesetzt | Jedes der 131 Fotos trägt die Nummer seines Entwurfsbilds; Abweichungen unten | siehe „Abweichungen“ |
| Kleinigkeit Bild 44 | umgesetzt | Bei offenen Lücken bleibt „Text kopieren“ der volle Knopf, „Als gefordert markieren“ steht als Textknopf darunter | – |
| Kleinigkeit Bild 42 | umgesetzt | Direkt unter dem Betrag „pro Person, wenn der Grund bei der Airline liegt“, darunter „Antwort erbeten bis …“; `testAmountAlwaysCarriesItsCondition` | – |
| P1 Britische Regelung | umgesetzt | „Hier kann die britische Regelung gelten, wenn eine britische oder EU-Airline flog. Avinota rechnet sie nicht aus.“ Nie eine Zusage; `testBritishArrivalNamesItsCondition`; Foto 58 | Britische Regelung wird weiter nicht berechnet |
| P2 Richtwert | umgesetzt | „Richtwert 65 min“ statt „Mindestumstieg“; Rot nur bei Verspätung, verlorenem oder gefährdetem Anschluss, auf dem Bildschirm und in VoiceOver; `testPlannedShortConnectionIsNoAlarm` (45 min laut Plan, acht Sprachen); Foto 15 | – |
| P3 Geschätzte Ankunft | umgesetzt | Auch wenn offen ist, wer flog, und bei Flügen nach oder ab London steht „Ankunft eintragen“ statt „kein Anspruch“; `testEstimateIsAskedForEverywhereItMatters`; Foto 49 | – |
| P4 Schalter „Angekommen“ | umgesetzt | Der Vorschlag gilt erst nach einer Änderung oder mit „Fertig“; `testArrivalFromTheSheet` | Wischen nicht von Hand geprüft |
| P5 Tag berichtigt | umgesetzt, enger als vorgeschlagen | Die eingetragene Ankunft zieht mit, wenn sich der **Tag** ändert, nicht bei einer berichtigten Uhrzeit (sonst entstünde eine falsche Verspätung); `testArrivalMovesWithTheTravelDay` | – |
| P6 Vorverlegt | umgesetzt | Der Knopf steht nur da, solange nichts gewählt ist; `testMovedForwardAsksOnlyOnce` | – |
| P7 Anschluss verpasst | umgesetzt | Der erste Flug weist auf den letzten hin („Bei einer Buchung zählt die Ankunft am letzten Ziel“); `testMissedConnectionPointsToTheLastFlight`; Foto 59 | – |
| P8 Tippflächen | umgesetzt | Sprache und Aussehen 44 pt | – |
| Antwortdatum | umgesetzt | Neues freiwilliges Feld, nur nach kopiertem Schreiben; alte Daten bleiben lesbar; `testReplyDateOnlyWithTheCopiedLetter`, `testClaimsFromOlderVersionsHaveNoReplyDate` | – |
| Name und IBAN | umgesetzt | Nur im offenen Blatt, beim Schließen weg, nicht gespeichert, nicht protokolliert; `testNameAndAccountAreNeverStored`; Sätze in App, `STORE.md` und `docs/avinota/privacy.html` | Kopierter Text liegt 10 Minuten in der Zwischenablage dieses iPhones |
| Keine Zusagen | umgesetzt | Umbuchungstext und „Nächste Schritte“ sagen, was die App nicht weiß (eine Buchung oder zwei, ob der Anschluss wartet) | – |

**Angepasste alte Tests.** `testBritishFlightsPointToUKRules` hielt JFK–LHR mit UA, AA und DL als „kein Anspruch“ fest. Das war falsch: Die App kennt nur die Flugnummer, nicht wer flog (United verkauft Flüge, die Lufthansa oder Austrian fliegt). Jetzt steht dort der bedingte Hinweis, unter 3 h weiter „kein Anspruch“. Ersetzt wurden die Tests zur alten, nicht maßstäblichen Bahn, weil es sie nicht mehr gibt; Schreibweisen (Dauer, geschützte Leerzeichen) sind nachgezogen. Kein Test für richtiges Verhalten ist gelöscht. 83 → 101 Tests.

## Beim Fotovergleich gefunden und behoben

- Anschluss weg: Ging der Anschluss vor dem verspäteten ersten Flug, sprang der Start auf den Anschluss („Abflug jetzt“). Jetzt bleibt der verspätete Flug das Thema (Fotos 12, 13, p03, p04, p17, p36, p41, p47; Test in `testStartHasOneSubject`).
- Gerollte Seiten: Inhalt stand hinter der Uhr. Die Statusleiste ist jetzt gedeckt. Köpfe der Blätter bleiben beim Rollen stehen (27, 66, 69, p48, p58, p59).
- Begrüßung: Beispielbahn stand zu hoch (01, p34, p39).
- Großer Betrag und Kilometerzahl waren zu klein (rund 60 statt 72 pt), weil sie sich in ihre Zeilenhöhe zwängten. Jetzt voll groß (38, 40, 61, p09, p22, p52).
- Größte Schrift: Maße genau wie im Entwurf (33/30/27 pt), „Heute ab Wien“ als eigene Zeile, Flugangaben untereinander (p43–p56).
- Fall: nur der Stadtname, Zusatzhinweise hinter „Mehr“; leeres Logbuch ohne Jahreswahl; „Embarquement“ ausgeschrieben; im Flug keine doppelte Ankunft.

## Abweichungen vom Entwurf

- Gerät: Die Fotos sind 402 × 874 pt groß, der Entwurf 393 × 852. Darum brechen einige Titel erst später um („Voraussichtlich kein Anspruch“ in einer Zeile).
- Halbhohe Blätter (11, 13, 68) zeichnet iOS 26 mit schmalem Rand rundum. Das gibt das System vor.
- Bild 42: Datum nach der Uhr des Mac-Laufs (gefordert am 22. statt 14. Dezember).
- Bild 53 nutzt „Q9“ statt „XQ“, weil die App XQ als SunExpress kennt.
- Bild 37: Die Suche „Frank“ zeigt alle echten Treffer der Tabelle.
- p26–p28: Die Tabelle führt „Palma“ und „Frankfurt“ kurz, der Entwurf zeigt ausgedachte längere Namen.
- p29, p33: „Heute“ statt „Morgen“, weil 20 Stunden vor dem Abflug derselbe Kalendertag ist.
- Bezahlseite: der lange Abosatz bleibt unter dem kurzen (Textvorgabe, im Bild nicht zu sehen).
- Nach einer gescannten Bordkarte folgt unter „Sitz“ weiter der Abschnitt „Reisetag“, damit nichts verloren geht (35, 36).
- Ist für den annullierten Flug schon ein Ersatzflug auf derselben Strecke eingetragen, zeigt der Start diesen statt der Seite „annulliert“.
- Bei „Anschluss weg“ öffnet der Text weiter den Anschlussflug.
- Bild 27: Der Kopf steht fest, darunter ist die Seite ans Ende gerollt. Es sind drei Zeilen mehr zu sehen als im Entwurf, weil die Liste nicht weiter rollt.
- Bild 66: wie 27, dazu steht „Version 1.0.0“.
- Bild 69: Der ganze Brief bleibt da und rollt; der Entwurf zeigt nur sein Ende.
- p44: Der Satz unter „Kein Flug geplant“ ist grau wie im Bild 02, im Entwurf bei größter Schrift dunkel.
- p43: „Beispiel“ steht auch bei größter Schrift da (der Entwurf lässt es weg), damit niemand die Zeit für echt hält.
- p47: zusätzlich „4 h verspätet“ und p54 „3 h 41 min später“ (Textvorgabe Abschnitt 13 beziehungsweise Ersatz für die weggelassene Bahn).
- p55: Der Kaufknopf ist 84 statt rund 63 pt hoch (Vorgabe „mindestens 84“), dadurch ist eine Tabellenzeile angeschnitten.
- p30, p33: Die Uhr oben zeigt 9:41 statt 0:10, weil der Simulator diese Zeit nicht annahm. Der Inhalt stimmt.
- Alle Daten sind einen Tag später als im Entwurf (Lauf am 25. Dezember).

## Funktionen vorher und nachher

Verglichen im Code, Punkt für Punkt gegen den alten Stand; mit „da“ ist gemeint: im neuen Code vorhanden und erreichbar.

| Funktion im Stand `32f3eb2b2` | Jetzt |
|---|---|
| **Einstieg**: Satz, Beispielbahn, Preis, „Los geht’s“ | da (`Einstieg.swift`) |
| Fragebogen-Seiten im Einstieg (leere Liste, nie zu sehen) | entfernt (toter Code) |
| **Start**: nächstes Ereignis als Titel und große Zahl, Tag, Ort | da, Zeile jetzt unter dem Titel |
| Terminal und Gate rechts, bei größter Schrift als Zeilen | da |
| Bahn fein / groß ab 3 h vor dem ersten Halt, Halte, Beschriftung | da, jetzt maßstäblich |
| In der Luft Strecke mit beiden Zeiten, Abheben | da |
| Flugzeile öffnet den Flug (Sitz, Nummer, Dauer, Ankunft, „geplant“) | da |
| „Sitz, Boarding und Losfahren ergänzen“ | da |
| Umstieg mit Reserve, fehlender Zeit, „nicht mehr zu schaffen“ | da, dazu „knapp“, „knapp geplant“, Richtwert |
| Anschlussflug aus dem Umstieg öffnen | da, auch bei „Anschluss weg“ (Text antippen) |
| Weitere Flüge antippen | da |
| Annullierter Flug: Hinweis und Weg zu den Rechten | da, eigene Seite oder Zeile |
| Beispiele kennzeichnen und entfernen | da, Zeile unten |
| Hinweis „Mitteilungen sind aus“ mit Weg in die Einstellungen | da, Zeile unten, dazu unter „Ich“ |
| Kein Flug: scannen oder von Hand | da |
| **Flug**: Bordkarte, Verspätung, Bahn, Halte bei größter Schrift | da |
| Gepäckband, Terminal bei Ankunft, Buchungscode (nur wenn eingetragen) | da, als Zeilen über „Ihre Rechte“ |
| Zeile „Ihre Rechte“ mit Blatt „Wer fliegt?“ vor dem Flug | da, jetzt auch auf dem Start |
| Teilen (größte Schrift: am Ende), Herkunft der Zeiten | da |
| **Ändern**: neuer Abflug, neue Zeit, alles rückt mit | da, sagt jetzt, was rückt |
| Strecke und Zeiten, Sitz, Gate, Terminal, Buchungscode, Notiz | da |
| Losfahren, Boarding mit Uhrzeit, Hinweis „passt nicht zu diesem Abflug“ | da, Uhrzeit vor dem Schalter |
| Was ist passiert, Ankunft (Tag, Uhrzeit, Warnung „vor dem Abflug“), Ersatzflug, Vorlauf 0–60, Grund | da |
| Wegwischen sichert, Löschen mit Rückfrage | da |
| **Neu**: Scannen, Nummer, 4 Tage und Kalender, „Weiter“ | da |
| Bis zu 4 Strecken nacheinander, Abbrechen beendet die Reihe | da |
| Strecke und Zeiten: Nummer, Tag, Flughäfen, Zeiten, Flugzeit, Sitz, Reisetag | da |
| Unbekanntes Kürzel, Hinweis „Neuer Abflug nutzen“, Wischschutz | da |
| Flughafensuche (Stadt, Name, Kürzel, alle Sprachen) | da, eigenes Blatt |
| Gratisgrenze 3, Eingabe wartet auf Kauf | da, dazu: ohne Kauf öffnet sich die Eingabe wieder |
| **Scanner**: Kamera, Foto, falscher Code, kein Code, Kamera aus | da |
| **Rechte**: Summe, jüngster Fall, weitere, „Mehr“ | da |
| Alle Ergebnisse, Fragen (Airline, Sitz, Ersatzflug, dessen Abflug, Ankunft) | da, Fragen als Titel, Antworten danach als Menü |
| Bahn mit 3-h-Schwelle, Gründe, Frist, Rechtshinweis | da |
| Hinweise, was Frist und offener Grund bedeuten | da, jetzt hinter „Mehr“ in der Liste „Rechte“ statt unter jedem Fall |
| Schreiben kopieren, als gefordert markieren und zurück | da, Schreiben jetzt sichtbar |
| „Angaben korrigieren“ | heißt „Ändern“, oben rechts |
| **Logbuch**: Jahr, km, Erde, Flughäfen/Länder/Airlines, 30 Flüge, fordern, Tabelle | da |
| **Ich**: Plus, Abo, Wiederherstellen, Erinnerungen, Sprache, Aussehen, Datenblatt, Beispiel, Recht, Hilfe, alles löschen, Version, Testzugang | da |
| **Bezahlseite**: Jahr/Monat, Test, Erinnerung, Tabelle, Kauf, Wiederherstellen, Verweise, Ladefehler | da |
| Erinnerungen 24 h und 3 h, Uhr stellt sich, 8 Sprachen, alte Daten | unverändert |
| Marke „von Hand“ an Flügen (nicht mehr eingebaut), alte Bausteine, `strings_gen.py` (veraltet) | entfernt |

## Nicht geprüft

- Auf keinem echten iPhone gelaufen: Kamera, Kauf, Mitteilungen, Wischgesten, VoiceOver mit Ton und „Bewegung reduzieren“ sind nur im Code und über Tests geprüft.
- Schreiben, „Nächste Schritte“ und Bezahlseite bei größter Schrift nur teils fotografiert; Spanisch, Italienisch, Portugiesisch und Niederländisch ohne Fotos (Texte und Längen über Tests).
- Rechtsfragen (EU 261, UK 261, Vorverlegung) hat kein Jurist gelesen.
