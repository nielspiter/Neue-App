# Soll-Tabelle: Fangbuch

Stand 2026-11-30 · erzeugt aus `daten/Fangbuch.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Fang fotografieren: Fischart, Länge, Schonmaß und Schonzeit des Bundeslands, dazu ein privates Fangbuch

Private Fangbücher gibt es in Deutschland schon, und sie sind gut (LogIT, AngelStratege). Der deutsche Platzhirsch ALLE ANGELN setzt dagegen auf Gemeinschaft und Gewässerkarte. Foto-Erkenner haben einen schlechten Ruf. Niemand verbindet in Deutschland Foto, Schonmaß je Bundesland und Fangbuch; das macht nur FishVerify in den USA. Verglichen wird deshalb mit dem besten privaten Fangbuch (LogIT), dem deutschen Marktführer (ALLE ANGELN), dem Vorbild für den eigenen Beißindex (AngelStratege), dem Vorbild für „Foto plus Regel“ (FishVerify) und der weltweit größten Angel-App (Fishbrain).

**Unser Preis:** Vorschlag: Monat 3,49 €, Jahr 24,99 €, 7 Tage kostenlos (etwa 10 % unter ALLE ANGELN; fehlt in PREISE.md, im Datenblatt der App stehen 4,99 € und 24,99 €) · **Geprüfte Punktzahl:** 85,7 von 100 (unabhängiger Prüfer, 30.11.), Produkt 34 von 34, Genauigkeit 3 von 8; nicht einreichbar

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| LogIT | Deutschland / international | 4,8 Sterne (102 DE), geschrieben 4,9 | Monat 1,99 €, Jahr 9,99 €, einmalig 29,99 € | Bestes privates Fangbuch, Hauptvorlage |
| ALLE ANGELN | Deutschland | 4,8 Sterne (8.688 DE), geschrieben 4,5 | Monat 3,99–4,99 €, Jahr 27,99–34,99 € | Marktführer in Deutschland, Gemeinschaft und Karte |
| AngelStratege | Deutschland | 4,7 Sterne (30 DE), geschrieben 5,0 | Monat 1,99 €, Jahr 17,99 € | Eigener Beißindex, Angelwetter |
| FishVerify | USA | 4,6 Sterne (2.261 USA), geschrieben 3,7 | Monat 6,99 €, Jahr 30,99–34,99 €, Scan-Pakete | Foto plus Regel nach Standort |
| Fishbrain | international | 4,7 Sterne (77.807 USA), DE 4,2 | Monat 14,99–17,99 €, Jahr 89,99 € | Größte Angel-App weltweit |

## Design und Optik

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhig, aufgeräumt, gut lesbar am Wasser | ●● | ● voll, Gemeinschaft | ● viel Zahlen-Sprache | k. A. | k. A. | Oliv-Akzent, Karten, Urteil groß ganz oben, hell und dunkel lesbar | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Eigenes Gesicht | k. A. | k. A. | k. A. | k. A. | k. A. | Messbrett mit Schonmaß als rote Linie, echtes Fischfoto auf der Fangkarte | **Umgesetzt** |  |
| Tonfall | Angler-Sprache, sachlich, ohne Druck | ●●● „von Anglern gebaut“ | k. A. | ● viel Zahlen-Sprache | k. A. | k. A. | Kurze Hinweise, „ohne Gewähr, Gewässerregeln gehen vor“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erster Fang ohne Bezahlen | ●● unbegrenzt loggen | k. A. | k. A. | ● Scan-Pakete | k. A. | 3 Fänge gratis bestimmen, Fangbuch unbegrenzt frei | **Umgesetzt** |  |
| Einstieg | Ohne Konto nutzbar | ●●● privat | ● Anmeldung scheitert | ●● | k. A. | ● Anmeldung scheitert | Kein Konto, sofort los | **Umgesetzt** |  |
| Einstieg | Deutsch, deutsche Fischnamen | ●● | ●● | ●● | – nur Englisch | – nur Englisch | Deutsch und Englisch, Namen wie „Döbel (Aitel)“ | **Umgesetzt** |  |
| Alltag am Wasser | Wenige Tipper bis zum gespeicherten Fang | ● etwa 6–8 | k. A. | k. A. | k. A. | k. A. | Beim zweiten Mal 3 Tipper: Kamera, Auslöser, Speichern | **Teilweise** | Tipper nicht am Gerät gemessen |
| Alltag am Wasser | Gewässer und Köder für den Tag einmal einstellen | k. A. | k. A. | k. A. | k. A. | k. A. | „Heute am Wasser“: jeder Fang übernimmt Gewässer und Köder | **Umgesetzt** |  |
| Alltag am Wasser | Eintragen ohne Netz | ●●● | k. A. | ●●● | k. A. | k. A. | Eintrag ohne Foto, Regel-Tabelle liegt auf dem iPhone | **Umgesetzt** |  |
| Alltag am Wasser | Keine Bitte um Bewertung mitten im Eintragen | ● „bettelt um Bewertung“ | k. A. | k. A. | k. A. | k. A. | Nie während eines Eintrags | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | – kein Foto-Erkennen | – | – | ●● | k. A. | Fangkarte in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone noch nicht gemessen |
| Auswertung | Foto-Erkennung trifft | – | – | – | ●● | k. A. | Art so gut wie ChatGPT, Verwechslungen ehrlich angezeigt | **Teilweise** | Kein Freigabe-Lauf mit echten Fotos; Modellwahl vor dem Einreichen |
| Auswertung | Unsichere Art oder geschätzte Länge nie „grün“ | – | – | – | k. A. | k. A. | Grün nur mit bestätigter Art und selbst gemessener Länge | **Umgesetzt** | Eigenes, mit Tests belegt |
| Daten | Daten nur auf dem iPhone, Stellen bleiben geheim | ●●● privat | ● Gemeinschaft | ●● | k. A. | ● Gemeinschaft | Alles lokal; ein Test prüft jede Übertragung gegen das Datenblatt | **Umgesetzt** |  |
| Daten | Sicherung bei neuem iPhone | ●● iCloud | k. A. | k. A. | k. A. | k. A. | Fangbuch in Apples eigener Sicherung, ohne eigenes Konto | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |

## Funktionsumfang

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erkennen und Messen | Art per Foto erkennen | – | – | – | ●● | k. A. | Art mit Merkmalen „woran erkannt“ | **Umgesetzt** |  |
| Erkennen und Messen | Verwechslungsarten mit Unterscheidungsmerkmal | – | – | – | k. A. | k. A. | „Doch eher …“ als Knöpfe, Ampel rechnet sofort neu | **Umgesetzt** | Eigenes |
| Erkennen und Messen | Länge aus dem Foto | – | – | – | k. A. | k. A. | Nur mit Maßband im Bild, sonst ehrlich „bitte nachmessen“; Zusatzfoto mit Maßband oder Detail möglich | **Umgesetzt** |  |
| Erkennen und Messen | Gewicht | ●● in kg | k. A. | k. A. | k. A. | k. A. | Nur grob als „ca.“, nie als genaue Zahl | **Umgesetzt** |  |
| Regeln | Schonmaß und Schonzeit am Fang | – | ●● Verbote je Gewässer | – | ●●● nach Standort, USA | k. A. | Schonmaß und Schonzeit des Bundeslands direkt auf der Fangkarte | **Umgesetzt** |  |
| Regeln | Sofort-Urteil: mitnehmen oder zurücksetzen | – | – | – | ●● | k. A. | Ampel „Darf mit“, „Zurücksetzen“, „Noch offen“ | **Umgesetzt** |  |
| Regeln | Alle 16 Bundesländer geprüft | – | k. A. | – | – | k. A. | Alle Länder mit Quelle und Prüfdatum | **Teilweise** | Geprüft sind 5 von 16; die anderen zeigen ehrlich „nicht geprüft“ |
| Regeln | Eigene Vereins- oder Gewässerregel | k. A. | k. A. | k. A. | k. A. | k. A. | Eigene Regel je Art, die strengere zählt | **Umgesetzt** |  |
| Regeln | Schonzeiten aller Arten im Überblick | k. A. | k. A. | k. A. | k. A. | k. A. | Schonzeiten-Kalender mit Quelle, „je nach Gewässer“ wo nötig | **Umgesetzt** |  |
| Regeln | Erinnerung an Beginn und Ende der Schonzeit | k. A. | k. A. | k. A. | k. A. | k. A. | Mitteilung für die Zielfische | **Gebaut, Test offen** | Gebaut; Mitteilung am iPhone ungeprüft |
| Regeln | Gewässer-Seite mit Pegel und Wasserstand | – | ●●● Pegel, Beißzeiten, Verbote | – | k. A. | k. A. | Pegel des eingetragenen Gewässers anzeigen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; braucht fremde Daten, niedrige Priorität |
| Eintragen | Fang mit Art, Länge, Datum ins Fangbuch | ●●● | ●● | ●●● | k. A. | ●● | Fangkarte, ein Knopf „Ins Fangbuch eintragen“ | **Umgesetzt** |  |
| Eintragen | Köder und Montage | ●●● | k. A. | k. A. | k. A. | k. A. | Köder-Auswahl mit Lieblingsködern vorne, freies Feld „Montage“ | **Umgesetzt** |  |
| Eintragen | Zurückgesetzt oder entnommen | k. A. | k. A. | k. A. | k. A. | k. A. | Auswahl am Fang, Warnung wenn Entnahme laut Ampel falsch | **Umgesetzt** |  |
| Eintragen | Gewässer frei anlegen | ●● | k. A. | ●● von Hand | k. A. | k. A. | Gewässer als Name, kein Standort nötig | **Umgesetzt** |  |
| Eintragen | Wetter und Luftdruck von selbst | ●●● lädt automatisch | k. A. | ●●● Angelwetter | k. A. | k. A. | Einmal beim Speichern über Apples Wetterdienst, sonst von Hand | **Gebaut, Test offen** | Gebaut, am iPhone ungeprüft |
| Eintragen | Mondphase zum Fang | ●●● | k. A. | ●● | k. A. | k. A. | Aus dem Datum gerechnet | **Umgesetzt** |  |
| Eintragen | Wassertemperatur zum Fang | ●● Block „Wasser“ | k. A. | k. A. | k. A. | k. A. | Feld Wassertemperatur am Fang, von Hand | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Eintragen | Mehrere Fotos je Fang | ●●● bis 8 Fotos | k. A. | k. A. | k. A. | k. A. | Bis vier Fotos je Fang speichern | **Neu aufgenommen** | Bisher nicht geplant; heute wird ein Foto je Fang gespeichert |
| Eintragen | Tage ohne Fang mitzählen | ●● Schneidertage | k. A. | ●● | k. A. | k. A. | Angeltag ohne Fang mit einem Tipp, zählt in Erfolgsquote und Beißindex | **Geplant** | In funktionen/Fangbuch.md zur Übernahme vorgesehen, nicht gebaut |
| Auswerten | Rekorde und Statistik je Art | ●●● Bestwerte je Art | ● erst nach 3 geteilten Fängen | ●●● | k. A. | k. A. | Rekorde nur aus gemessenen Längen, Schnitt, Abzeichen | **Umgesetzt** |  |
| Auswerten | Bester Köder | ●●● | k. A. | k. A. | k. A. | k. A. | „Was wirklich fängt“: Köder je Art | **Umgesetzt** |  |
| Auswerten | Highlights: bester Platz, Erfolgsquote, Fänge je Stunde | ●●● | k. A. | ●● | k. A. | k. A. | Bestes Gewässer, Fänge je Angeltag, beste Stunde | **Teilweise** | Bester Köder und Tageszeit gebaut; bester Platz und Erfolgsquote fehlen |
| Auswerten | Eigener Beißindex aus den eigenen Fängen | ●● eigene Prognose | ●● Beißzeiten | ●●● | k. A. | k. A. | „Wann es bei dir beißt“: Tageszeit, Monat, Mond, Luftdruck; ausdrücklich keine Vorhersage | **Umgesetzt** |  |
| Auswerten | Private Karte der eigenen Plätze | ●● | ●●● öffentlich | k. A. | k. A. | ●●● | Eigene Plätze als Punkte, nie geteilt | **Geplant** | In funktionen/Fangbuch.md zur Übernahme vorgesehen; braucht Standort, heute bewusst ohne |
| Auswerten | Gewässerkarte fremder Stellen | – | ●●● | – | k. A. | ●●● gelobt | Bewusst nicht: braucht Gemeinschaft und legt Plätze offen | **Bewusst nicht** |  |
| Dranbleiben | Saisonziele und Abzeichen | k. A. | k. A. | k. A. | k. A. | k. A. | Ziele als Zeitleiste, Abzeichen ohne Druck | **Umgesetzt** |  |
| Dranbleiben | Kleines Fenster auf dem Startbildschirm | k. A. | k. A. | k. A. | k. A. | k. A. | Fenster „nächste Schonzeit“ und „Fänge dieses Jahr“ | **Geplant** | In funktionen/Fangbuch.md als „später (Kern)“ vermerkt |
| Dranbleiben | Gemeinschaft, Rangliste, Forum | – | ●●● | – | k. A. | ●● | Bewusst nicht: privat ist unser Versprechen | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Fangbuch nach Angeltagen, Filter nach Art | ●●● Suche nach Art | ●● | ●● | k. A. | ●● | Fangbuch nach Tagen, Filter nach Art, Jahreszahlen oben | **Umgesetzt** |  |
| Verlauf und Weitergeben | Fang teilen | k. A. | ●●● | k. A. | k. A. | ●● | Fangkarte als Bild, nie mit Ort | **Umgesetzt** |  |
| Verlauf und Weitergeben | Jahresliste für Verein oder Fangkarte | – | – | – | k. A. | k. A. | Jahr je Gewässer und Art zusammengefasst, frei | **Teilweise** | Als Text gebaut; PDF oder Tabelle fehlt (Soll V4) |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 1,99 € | 3,99–4,99 € | 1,99 € | 6,99 € | 14,99–17,99 € | Vorschlag 3,49 € | **Gebaut, Test offen** | Nicht in PREISE.md; bei Apple noch anlegen und prüfen |
| Preis | Preis im Jahr | 9,99 € oder einmalig 29,99 € | 27,99–34,99 € | 17,99 € | 30,99–34,99 € | 89,99 € | Vorschlag 24,99 € | **Gebaut, Test offen** | Soll nennt höchstens rund 20 € im Jahr; Niels entscheidet |
| Fairness | Kostenlos testen | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Abbuchungstag sichtbar | **Gebaut, Test offen** | Abbuchungstag im Code; die Testzeit muss bei Apple eingetragen sein, am iPhone ungeprüft |
| Fairness | Fangbuch ohne Abo führbar | ●● | k. A. | k. A. | k. A. | k. A. | Fangbuch, Rekorde, Jahresliste ohne Abo; bezahlt wird nur das Foto-Erkennen | **Umgesetzt** |  |
| Fairness | Einmalkauf statt Abo | ●●● einmalig 29,99 € | – | – | ● Scan-Pakete | – | Einmal kaufen, für immer | **Geplant** | Im Soll als Entscheidung von Niels; PREISE.md sieht nur Abos vor, Widerspruch klären |
| Fairness | Wenige, klare Stufen, keine Zusatzkäufe | ●● | ●● | ●●● | ● Pakete dazu | ●● | Zwei Stufen, kein Wochenabo, keine Einzelteile | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Hinweis „ohne Gewähr“, Quelle und Ablaufdatum der Tabelle | – | k. A. | – | k. A. | – | Quelle, Prüfdatum, Ablauf; danach „nicht geprüft“ statt alter Regel | **Umgesetzt** | Eigenes; Haftung rechtlich noch offen |
| Verantwortung | Schonender Umgang mit dem Fisch | k. A. | k. A. | k. A. | k. A. | k. A. | Kurze Hinweise: schnell sein, feuchte Hände, schonend zurücksetzen | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | LogIT | ALLE ANGELN | AngelStratege | FishVerify | Fishbrain | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Was keine Angel-App in Deutschland bietet | Ampel am Wasser für Deutschland: Art, Länge, Regel in einem Blick | – | – | – | ●● nur USA | – | Urteil oben, darunter Länge und Regel mit Quelle | **Umgesetzt** |  |
| Was keine Angel-App in Deutschland bietet | Entnahmefenster (Hessen) | – | k. A. | – | k. A. | – | „Über dem Entnahmefenster: zurücksetzen“ | **Umgesetzt** |  |
| Was keine Angel-App in Deutschland bietet | Strengere Regel der Verwechslungsart bis zur Bestätigung | – | – | – | k. A. | – | Bei Hecht oder Zander unsicher: es zählt die strengere Regel | **Umgesetzt** |  |
| Was keine Angel-App in Deutschland bietet | Alles in einer App: Fangbuch, Schonzeiten, Foto | ● drei getrennte Apps | ● | ● | ● kein Fangbuch-Schwerpunkt | ● | Eine App, eine Bezahlung | **Umgesetzt** |  |
| Was keine Angel-App in Deutschland bietet | Privat ohne Konto und trotzdem mit Foto-Erkennung | – kein Foto | – | – | k. A. | – | Kein Konto, nichts auf Servern | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Gemeinschaft und Gewässerkarte (ALLE ANGELN, Fishbrain) gegen privates Fangbuch (LogIT): Wir bleiben privat. Gemeinschaft legt Plätze offen und braucht ein Konto; genau das schätzen die Nutzer von LogIT.
- Volles Eintragen mit vielen Feldern (LogIT) gegen schnelles Eintragen am Wasser: Das Foto füllt Art und Länge vor, Gewässer und Köder kommen aus „Heute am Wasser“. Weitere Felder nur freiwillig.
- Gewicht als Zahl (LogIT) gegen Ehrlichkeit: Aus einem Foto lässt sich das Gewicht nicht sicher schätzen. Es steht nur als „ca.“ da und zählt für keinen Rekord.
- Abo (ALLE ANGELN, Fishbrain) gegen Einmalkauf (LogIT): Fangbuch ohne Abo frei, nur das Foto-Erkennen kostet. Ob es zusätzlich einen Einmalkauf gibt, entscheidet Niels.
