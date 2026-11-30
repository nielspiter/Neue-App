# Soll-Tabelle: Zutatenklar

Stand 2026-11-30 · erzeugt aus `daten/Zutatenklar.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Zutatenliste fotografieren: Was steht wirklich drin, und passt das zu halal, koscher, vegetarisch oder vegan? Mit Grund je Zutat und fertiger Frage an den Hersteller

Halal ist in Deutschland ein großer, besetzter Markt: Der Halal Scanner (TagHalal) hat 4.182 Bewertungen, die geschriebenen liegen aber nur bei 2,9, wegen falscher Auskunft, Werbung nach jedem Scan und Geld für eine Glaubensfrage. Für koscher ist KosherScan der Maßstab (Frage an einen Rabbiner). Vier Profile in einer App hat niemand; Nosher (Allergie und vegan) kommt am nächsten. Verglichen wird mit dem Marktführer (TagHalal), dem Koscher-Maßstab (KosherScan), der besten Gratis-App mit Grund je Zutat (Halal Check, nur USA), der besten Begründung (Halal AI) und der einzigen App mit mehreren Profilen (Nosher). Die Vegan-Scanner sind zu klein für eine eigene Spalte.

**Unser Preis:** Vorschlag Monat 2,99 €, Jahr 19,99 €, 7 Tage kostenlos, 10 Gratis-Prüfungen (aus Steckbrief und Code; fehlt in der Preisliste; etwa 13 % unter HalalChecker AI) · **Geprüfte Punktzahl:** 85,6 von 100 (unabhängiger Prüfer, Fassung 3.2, 30.11.), Genauigkeit 6 von 8, nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Halal Scanner (TagHalal) | Deutschland / international | 4,6 Sterne (4.182 DE), geschrieben 2,9 | Monat 4,99 €, Jahr 49,99 €; Werbung | Marktführer, ganzer Kreis |
| KosherScan | international, Store-Text deutsch | 4,8 Sterne (345 DE), geschrieben 4,6 | 4,99 / 9,99 / 29,99 €, Frage an den Rabbiner 0,99 € | Maßstab für koscher, Frage an eine Stelle |
| Halal Check | international (nur USA) | 4,5 Sterne (1.706 USA), geschrieben 3,0 | gratis, Zusatz 2,99 und 14,99 $ | Grund je Zutat, fünf Richtungen, gratis |
| Halal AI | international, Store-Text deutsch | 4,3 Sterne (51 DE) | 9,99 / 22,99 / 99,99 € | Was belegt ist, was offen bleibt |
| Nosher | international, deutsch | 4,2 Sterne (27 DE), geschrieben 2,9 (USA) | Woche 3,99–6,99 €, Jahr 24,99 €, einmalig 14,99–44,99 € | Mehrere Profile (Allergie, vegan) |

## Design und Optik

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhig, sachlich, für alle Profile gleich | ● grelles „Warning! HARAM“ | ●● | k. A. | k. A. | k. A. | Buchstaben-Zeichen, Tintenblau und Bernstein, keine religiösen Symbole | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Funde in der Zutatenliste markiert | ●●● im Kamerabild eingekreist | k. A. | k. A. | k. A. | k. A. | Farbige Kapseln je Zutat und ganzer gelesener Text | **Umgesetzt** |  |
| Erscheinungsbild | Funde direkt im Foto eingekreist | ●●● | k. A. | k. A. | k. A. | k. A. | Auffällige Wörter im Foto selbst markieren | **Geplant** | Im Vorlagen-Blatt übernommen („im Bild oder im Text“); nur im Text gebaut |
| Erscheinungsbild | Ohne Werbung | ● Werbung nach jedem Scan | k. A. | ●●● | k. A. | k. A. | Nie Werbung | **Umgesetzt** |  |
| Tonfall | Kein religiöses Urteil | ● „HARAM“ als Urteil der App | ●● Rabbiner urteilt | ●● | ●● | k. A. | „Nichts Fragliches gefunden“, „fraglich“, „passt nicht zu deinem Profil“ | **Umgesetzt** | Test sucht in allen Texten |
| Tonfall | Demut: „wird unterschiedlich gesehen“ | – | k. A. | ●●● je Richtung | ●●● | k. A. | Bei strittigen Zutaten „üblich: … · streng: …“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Großzügig gratis | ● | ●● | ●●● „no paywall“ | ● „Money money money“ | ● bezahlt und gesperrt | Lexikon, Herstellerfrage und Regal frei, 10 Gratis-Prüfungen | **Umgesetzt** |  |
| Einstieg | Tägliche Gratis-Prüfung | k. A. | k. A. | ●●● | k. A. | k. A. | Mindestens eine Foto-Prüfung am Tag gratis | **Teilweise** | Heute 10 insgesamt; tägliche braucht den Kern |
| Einstieg | Ohne Konto, Profil bleibt auf dem iPhone | k. A. | k. A. | k. A. | k. A. | k. A. | Profil verlässt nie das Gerät | **Umgesetzt** | Test prüft jede Übertragung |
| Einstieg | Deutsch | ●●● 15 Sprachen | ●● | – | ●● | ●●● | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Weitere App-Sprachen (Türkisch, Arabisch) | ●●● 15 Sprachen | k. A. | – | k. A. | k. A. | App auch auf Türkisch und Arabisch | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; Texte bräuchten Gegenlesen |
| Alltag | Wenige Tipper bis zum Ergebnis | ●●● 1–2 mit Strichcode | k. A. | k. A. | k. A. | k. A. | App öffnen, „Zutaten prüfen“, Foto = 3 Tipper; Profil nie erneut gefragt | **Teilweise** | Zeit am iPhone nicht gemessen |
| Alltag | Profil ändern ohne neues Foto | k. A. | k. A. | k. A. | k. A. | k. A. | Alle Prüfungen werden sofort neu abgeglichen | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Zutatenliste richtig gelesen | ●● | k. A. | ●● über 30 Sprachen | ●● | ● nur Produktname | Jede Sprache, Namen in App-Sprache; gelesenen Text berichtigen | **Teilweise** | Entwicklungs-Satz 10 von 11; verdeckter Freigabe-Satz mit Veröffentlichungs-Modell fehlt |
| Auswertung | Einstufung aus geprüfter Tabelle, nicht aus der KI | ●● eigene Regeln | ●●● Rabbiner | ●● | k. A. | k. A. | Tabelle auf dem iPhone; die KI liest nur | **Umgesetzt** | Tabelle von Claude zusammengestellt, nicht fachlich gegengelesen |
| Auswertung | Unlesbar oder unvollständig heißt nie „passt“ | ● falsche Auskunft beklagt | k. A. | k. A. | k. A. | k. A. | Höchstens „fraglich“ und „neu fotografieren“; unlesbar zählt nicht | **Umgesetzt** | Test vorhanden |
| Auswertung | Unsicheres bleibt überall unsicher | – | – | – | ●● | – | Gleiche Stufe in Start, Regal, Export und Teilen | **Umgesetzt** | Test vorhanden |
| Daten | Lexikon ohne Netz | ●● | k. A. | k. A. | ●●● ohne Netz | k. A. | E-Nummern und Zutaten auf dem iPhone, mit Stand und Quelle | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Prüfen | Drei Stufen mit Liste der Funde | ●●● | k. A. | k. A. | k. A. | k. A. | „Nichts Fragliches“, „fraglich“, „passt nicht“, je Zutat | **Umgesetzt** |  |
| Prüfen | Grund je Zutat, was offen ist, nächster Schritt | ●● | k. A. | ●●● erklärt das Warum | ●●● | k. A. | Grund, Quelle der Einstufung, „Dein nächster Schritt“ | **Umgesetzt** |  |
| Prüfen | Strenge und eigene Richtung einstellbar | ●●● Regel je Zusatzstoff | ●●● eigener Rabbiner | ●●● fünf Richtungen | k. A. | k. A. | Übliche oder strenge Auslegung, eigene Wahl bei strittigen Punkten | **Umgesetzt** | Keine Namen von Rechtsschulen |
| Prüfen | Vier Profile, auch kombiniert | – nur halal | – nur koscher | – | – | ● Allergie und vegan | Halal, koscher, vegetarisch, vegan, auch zusammen | **Umgesetzt** | Eigenes |
| Prüfen | Koscher: Herstellung und Aufsicht zählen | – | ●●● Siegel und Rabbiner | – | – | – | Satz auf jeder Koscher-Karte, Fleisch mit Milch „passt nicht“ | **Umgesetzt** |  |
| Prüfen | Siegel auf der Packung erkennen | ●●● Name und Logo der Stelle | ●●● | k. A. | k. A. | k. A. | „Siegel gesehen, nicht von uns geprüft“; ändert keine Stufe | **Umgesetzt** | Ohne Testfoto |
| Prüfen | Zertifizierte Produkte als Datenbank | ●●● | ●● | k. A. | k. A. | k. A. | Bewusst nicht: bräuchte eine geprüfte Datenbank | **Bewusst nicht** |  |
| Prüfen | Strichcode scannen | ●●● | k. A. | ● fehlt, Nutzer vermissen ihn | k. A. | k. A. | Bewusst nicht: die echte Liste auf der Packung zählt, Rezepturen ändern sich | **Bewusst nicht** |  |
| Prüfen | Allergene prüfen | k. A. | k. A. | k. A. | k. A. | ●● | Allergene der EU-Liste als weiteres Profil | **Neu aufgenommen** | Bisher nicht geplant; prüfen, ob es zur App passt |
| Nachfragen und Melden | Fertige Frage an den Hersteller | – | ●● Frage an den Rabbiner, 0,99 € | – | ● | – | Text mit Produkt und Zutat, kopieren oder teilen, Erinnerung nach 7 Tagen | **Umgesetzt** | Eigenes |
| Nachfragen und Melden | Nachfragen zum Ergebnis | k. A. | ●● Frage an den Rabbiner | k. A. | k. A. | k. A. | „Nachfragen“ an jeder fraglichen Zutat, drei Vorschläge und eigene Frage | **Teilweise** | Gebaut; echte Antworten noch nicht geprüft |
| Nachfragen und Melden | Fehler melden | ●● Formular, Prüfung in 48 Stunden | ●● | k. A. | k. A. | k. A. | Selbst berichtigen oder Hinweis teilen, ohne Foto und Profil | **Umgesetzt** |  |
| Lexikon | E-Nummern nachschlagen, frei | ●●● über 500 Stoffe | k. A. | k. A. | ●● | k. A. | 96 Einträge, ganz frei, Schnellsuche auf dem Start | **Umgesetzt** |  |
| Lexikon | Lexikon so groß wie beim Marktführer | ●●● über 500 | k. A. | k. A. | k. A. | k. A. | Häufige KI-Funde ergänzen, fachkundig gegenlesen | **Geplant** | Im Soll als nächste Runde; nur mit Niels' Ja |
| Weggelassen | Restaurants, Gebetszeiten, Kosmetik | k. A. | k. A. | ● Gebetszeit falsch | k. A. | k. A. | Bewusst nicht: anderes Produkt | **Bewusst nicht** |  |
| Weggelassen | Nährwert-Noten | ●● | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: Beiwerk, lenkt ab | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Verlauf aller Prüfungen | ●●● mit Marken | k. A. | k. A. | k. A. | k. A. | Regal nach Stufe sortiert, mit Kennzahlen | **Umgesetzt** |  |
| Verlauf und Weitergeben | Merkliste und Suche im Verlauf | k. A. | k. A. | k. A. | k. A. | k. A. | „Ins Regal“, Filter „nur gemerkte“, Suche nach Produkt oder Marke | **Umgesetzt** |  |
| Verlauf und Weitergeben | Ergebnis teilen | k. A. | k. A. | k. A. | k. A. | k. A. | Ein Produkt als Bild oder Text, Regal als Liste | **Umgesetzt** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 4,99 € | 4,99 / 9,99 / 29,99 €, Laufzeit unklar | gratis, Zusatz 2,99 und 14,99 $ | 9,99 / 22,99 / 99,99 €, Laufzeit unklar | Woche 3,99–6,99 € | 2,99 € (Vorschlag) | **Gebaut, Test offen** | Als Beispielpreis im Code; fehlt in der Preisliste, Niels legt ihn fest |
| Preis | Preis im Jahr | 49,99 € | Laufzeit unklar | gratis | Laufzeit unklar | 24,99 € | 19,99 € (Vorschlag) | **Gebaut, Test offen** |  |
| Fairness | Kein Wochenabo, keine Gebühr je Frage | ●● | ● Gebühr je Frage | ●●● | ● | ● Wochenabo | Monat und Jahr, Herstellerfrage gratis | **Umgesetzt** |  |
| Fairness | Einmal kaufen statt Abo | – | k. A. | k. A. | k. A. | ●● einmalig ab 14,99 € | Einmal-Kauf neben dem Abo | **Geplant** | Preisentscheidung von Niels offen |
| Fairness | Familienfreigabe | k. A. | k. A. | k. A. | k. A. | k. A. | Abo in der Familie teilen | **Geplant** | Beim Anlegen des Abos bei Apple einschalten; vorgemerkt |

## Schutz

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Verweis auf Zertifikat, Hersteller oder eigene religiöse Stelle | ●● | ●●● Rabbiner | ●● | ●● | k. A. | Auf jedem Ergebnis | **Umgesetzt** |  |
| Verantwortung | Feste Texte von der Gemeinschaft gegengelesen | k. A. | ●●● Rabbiner | k. A. | k. A. | k. A. | Je eine Person für halal und koscher liest gegen | **Geplant** | Für Niels vorgemerkt |
| Verantwortung | Kurze Rechtsprüfung der Aussagen | k. A. | k. A. | k. A. | k. A. | k. A. | Aussagen zu halal und koscher rechtlich geprüft | **Geplant** | Vor dem Einreichen; offen |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Halal Scanner (TagHalal) | KosherScan | Halal Check | Halal AI | Nosher | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Ehrliche Auskunft statt Urteil | Fertige Herstellerfrage mit Erinnerung und Antwort eintragen | – | ● | – | – | – | Antwort eintragen gleicht neu ab | **Umgesetzt** |  |
| Ehrliche Auskunft statt Urteil | Vier Profile in eigener, respektvoller Sprache | – | – | – | – | ● | Profile verwässern sich nicht gegenseitig | **Umgesetzt** |  |
| Ehrliche Auskunft statt Urteil | Tabelle mit Ablaufdatum | – | – | – | – | – | Stand und Ablauf sichtbar; abgelaufen macht „fraglich“ | **Umgesetzt** |  |
| Ehrliche Auskunft statt Urteil | Gelesenen Text berichtigen, sofort neu abgleichen | – | – | – | – | – | Text ändern, Ergebnis rechnet ohne neue Auswertung | **Umgesetzt** | Test vorhanden |

## Widersprüche und Auswahl

- Strichcode-Datenbank (TagHalal, Scan Halal) gegen echte Zutatenliste: Rezepturen ändern sich, die Datenbank irrt. Wir lesen immer die Liste auf der Packung und lassen den Strichcode weg.
- Urteil „halal / haram“ (TagHalal) gegen Demut (Halal Check, Halal AI): Wir urteilen nie religiös, sondern sagen, was fraglich ist und warum.
- Fünf Rechtsschulen zur Auswahl (Halal Check) gegen einfache Bedienung: Wir fragen je strittigem Punkt nach der eigenen Wahl statt nach dem Namen einer Schule.
- Frage an einen Rabbiner gegen Geld (KosherScan, 0,99 € je Frage) gegen App ohne fremde Fachleute: Wir bauen die Frage an den Hersteller fertig und verweisen auf die eigene Stelle, kostenlos.
