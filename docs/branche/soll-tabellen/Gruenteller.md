# Soll-Tabelle: Grünteller

Stand 2026-11-30 · erzeugt aus `daten/Gruenteller.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Veganes oder vegetarisches Essen fotografieren: Was fehlt mir diese Woche an B12, Eisen, Eiweiß, Omega-3, Jod und Calcium, und womit fülle ich die Lücke?

Eine eingeführte App nur für pflanzliche Ernährung gibt es nicht. Zwei ganz neue Gratis-Apps treffen unsere Idee fast wörtlich (GapPlate, dazu die deutsche MyNutriTracker), beide ohne Bewertungen und soweit belegt ohne Foto. Die Großen sind allgemeine Kalorienzähler (Yazio), die genauen Nährstoff-Zähler (Foodnoms, Microgram) gelten als schwer zu bedienen. Verglichen wird mit dem direkten Gegner (GapPlate), der besten Eintrage-App mit Nährstoffen (Foodnoms), dem genauesten Nährstoff-Zähler (Microgram), dem Vorbild für Pflanzen-Vielfalt (Plant Power) und dem deutschen Marktführer (Yazio). Die Lücken-Anzeige allein lässt sich nicht verkaufen; unser Wert sind Foto, Wochen-Sicht, Tabletten zählen mit, Tausch und Einkaufsliste.

**Unser Preis:** Vorschlag Monat 4,49 €, Jahr 29,99 €, 7 Tage kostenlos (etwa 10 % unter Foodnoms; fehlt in der Preisliste, der Steckbrief nennt 5,99 € und 29,99 €) · **Geprüfte Punktzahl:** 81,2 von 100 (unabhängiger Prüfer, Fassung 3.2, 29.11.), Genauigkeit 4 von 8, nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| GapPlate | international, Store-Text deutsch | neu (11/2026), noch keine Bewertungen | gratis, ohne Abo | Direkter Gegner: Lücken zeigen und füllen |
| Foodnoms | international | 4,7 Sterne (8.027 USA), geschrieben 4,6 | Monat 5,09 €, Jahr 34 €; Familie 8,49 / 59,90 € | Bester Eintrag: Foto, Worte, Etikett |
| Microgram | international | 4,7 Sterne (1.148 USA), geschrieben 4,1 | Monat 9,99–22,99 €, Jahr 24,90–69,99 € | Genauester Nährstoff-Zähler |
| Plant Power | international | 4,6 Sterne (64 USA), geschrieben 4,7 | Monat 1,99–3,99 €, einmalig 5,99–29,99 € | Pflanzen-Vielfalt, unkompliziert |
| Yazio | Deutschland / Europa | 4,6 Sterne (451.465 DE), geschrieben 4,5 | 14,99–83,90 € in acht Stufen | Marktführer in Deutschland |

## Design und Optik

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhig statt Zahlenwand | ● sehr viele Zahlen | ●● | ● „schwer zu bedienen“ | ●●● „unkompliziert“ | ●● | Start zeigt nur sechs Lichter und einen Schritt | **Umgesetzt** |  |
| Erscheinungsbild | Nährstoffe als Stufe statt Milligramm | ● Prozent-Balken | ● Zahlen | – Milligramm | k. A. | k. A. | „viel, etwas, kaum“; Zahlen erst auf Wunsch, dann als Spanne | **Umgesetzt** |  |
| Erscheinungsbild | Ohne Werbung | ●●● | ●●● | k. A. | k. A. | k. A. | Nie Werbung | **Umgesetzt** |  |
| Tonfall | Keine Diagnose-Wörter, kein Rot für eine Mahlzeit | ● „Mangel“ als Gruppe | k. A. | k. A. | k. A. | k. A. | „wenig erfasst“ statt „Mangel“; Rot nur in der Wochen-Sicht | **Umgesetzt** |  |
| Tonfall | Ehrliche Schätzung, Unsicheres bleibt unsicher | – | – | – | – | – | Jod und B12 immer „unsicher“; Spanne mit „etwa“ bis in Verlauf und Export | **Umgesetzt** | Test vorhanden |

## Usability

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erstes Ergebnis ohne Bezahlen | ●●● gratis | ●● | k. A. | k. A. | ●● | Drei Gratis-Fotos, Plan nennt sie vor der Bezahlseite | **Umgesetzt** |  |
| Einstieg | Ohne Konto | ●●● | ●●● | k. A. | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch, deutsche Richtwerte | – nur Englisch | – | – | – | ●●● | Deutsch, Richtwerte nach DGE mit Quelle | **Umgesetzt** |  |
| Alltag | Wenige Tipper bis zum Ergebnis | ●● etwa 3–4 | ●●● in Sekunden | ● | k. A. | k. A. | Kamera-Knopf, Foto, Ergebnis | **Teilweise** | Tipper und Zeit am iPhone nicht gemessen |
| Alltag | Gleiche Mahlzeit mit einem Tipp noch einmal | k. A. | ●●● | k. A. | k. A. | k. A. | „Schon mal gegessen“, auch nachträglich mit Uhrzeit | **Umgesetzt** |  |
| Alltag | Erinnerung nennt die fehlende Mahlzeit | k. A. | k. A. | k. A. | k. A. | k. A. | „Heute fehlt noch dein Mittagessen“ | **Gebaut, Test offen** | Gebaut und getestet, Mitteilung am iPhone ungeprüft |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Zutaten auf dem Foto richtig erkannt | k. A. kein Foto belegt | ●● | ●● | k. A. | ●● | So verlässlich wie ChatGPT; „Sieht vegan aus“ nur wenn sicher | **Teilweise** | Genauigkeit 4 von 8; Freigabe-Lauf für das heutige Rezept fehlt, Modellwahl vor dem Einreichen |
| Auswertung | Etikett und angereicherte Produkte lesen | k. A. | ●●● liest Nährwert-Etikett | k. A. | k. A. | k. A. | Gedruckte Werte vom Etikett zählen (Calcium, B12, Jod) | **Teilweise** | In der KI-Anweisung; nicht eigens gekennzeichnet, ohne Testfoto |
| Auswertung | Ohne Netz suchen | ●●● 4.000 Lebensmittel eingebaut | k. A. | k. A. | k. A. | k. A. | Tabelle auf dem iPhone, Eintragen ohne Foto ohne Netz | **Umgesetzt** |  |
| Daten | Daten nur auf dem iPhone | ●●● | ●●● „respektiert Privatsphäre“ | k. A. | k. A. | k. A. | Alles lokal; Test prüft jede Übertragung gegen das Datenblatt | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Eintragen | Mahlzeit per Foto | k. A. | ●●● | ●● | k. A. | ●● | Bis vier Fotos je Teller | **Umgesetzt** |  |
| Eintragen | Mahlzeit in einem Satz beschreiben | k. A. | ●●● | k. A. | k. A. | k. A. | Satz wird auf dem iPhone mit der Tabelle abgeglichen, kostet keine Auswertung | **Umgesetzt** |  |
| Eintragen | Lebensmittel suchen | ●● | ●●● | ●● | ●● | ●●● riesig | Suche über 38 Lücken-Schließer mit Portion | **Umgesetzt** | Bewusst klein |
| Eintragen | Erkanntes berichtigen | k. A. | ●● | k. A. | k. A. | k. A. | Zutat streichen, Portion ändern, Zutat ergänzen mit neuer Auswertung | **Teilweise** | Ergänzen mit neuer Auswertung fehlt (Kern-Wunsch) |
| Eintragen | „Was das Foto nicht sieht“ (Jodsalz, Drink mit Calcium, Leinöl) | – | – | – | – | – | Ein Tipp nach dem Foto, ändert das Ergebnis sichtbar | **Umgesetzt** | Eigenes |
| Eintragen | Strichcode scannen | ●● | ●●● | k. A. | k. A. | ●●● | Bewusst nicht: Datenbank nicht einholbar, Foto und Etikett reichen | **Bewusst nicht** |  |
| Eintragen | Sprechen statt Tippen | ●● | k. A. | k. A. | k. A. | k. A. | Satz diktieren | **Teilweise** | Diktieren nur über die iPhone-Tastatur |
| Lücken | Kritische Nährstoffe bei pflanzlicher Kost zuerst | ●●● B12, Eisen, Calcium, D, Jod | ● | ●● | – | – | Sechs: B12, Eisen, Eiweiß, Omega-3, Jod, Calcium | **Umgesetzt** |  |
| Lücken | Vitamin D | ●●● | ●● | ●● | k. A. | k. A. | Bewusst nicht als Licht: kommt aus Sonne, kein Foto sagt etwas; Satz mit Winter-Rat im Profil | **Bewusst nicht** |  |
| Lücken | Lücke zeigen und sagen, was sie füllt | ●●● aus eigenen Lebensmitteln | – | ● | – | – | Je Lücke Vorschläge mit Menge („2 EL Leinsamen“), Quelle und Stand | **Umgesetzt** |  |
| Lücken | Woche statt Tag | ● Tag zuerst | ● | ● | ●● Vielfalt je Woche | ● je Tag | Wochen-Ampel, „im Schnitt fehlt ca. … pro Tag“ | **Umgesetzt** |  |
| Lücken | Tabletten und angereicherte Produkte zählen mit | – | ●● eigene Lebensmittel | k. A. | k. A. | k. A. | B12 täglich oder wöchentlich, Jod, Algenöl abhaken | **Umgesetzt** |  |
| Lücken | Tausch an genau dieser Mahlzeit | – | – | – | – | – | „Statt X nimm Y, + x mg Calcium“ | **Umgesetzt** |  |
| Lücken | Pflanzen-Vielfalt je Woche | – | – | – | ●●● „30 Pflanzen“ | – | „14 von 30 Pflanzen“, zählt nur hoch | **Umgesetzt** |  |
| Lücken | Eisen besser aufnehmen (Vitamin C, Abstand zum Kaffee) | k. A. | k. A. | k. A. | k. A. | k. A. | Kurze Karte „Besser aufnehmen“ | **Umgesetzt** |  |
| Lücken | Sieben-Tage-Muster (häufigste Lücken) | ●●● | k. A. | k. A. | k. A. | k. A. | Karte „Am häufigsten wenig erfasst“ | **Teilweise** | Wochen-Lichter zeigen das; eigene Muster-Karte fehlt |
| Lücken | Eigene Ziele je Nährstoff einstellen | ●●● | ●●● | ●●● | k. A. | k. A. | Richtwert je Nährstoff im Profil änderbar | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; heute Richtwerte je Person fest |
| Lücken | Nachfragen zum Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | „Warum ist Jod unsicher?“ als antippbare Frage | **Geplant** | Im Vorlagen-Blatt übernommen; braucht Kern-Baustein |
| Lücken | Rezepte je Lücke | k. A. | k. A. | k. A. | k. A. | ●● | Drei Rezept-Ideen je Lücke aus fester Liste | **Geplant** | Im Vergleich als „später“ |
| Lücken | 40 bis 80 Nährstoffe | ●● | ●● | ●●● | – | ● | Bewusst nicht: Zahlenwand | **Bewusst nicht** |  |
| Lücken | Kalorien, Abnehmen, Fasten | ●● Kalorien-Ring | ●● | ●● | k. A. | ●●● | Bewusst nicht: Kalorien nur hinter „Zahlen zeigen“ | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Verlauf nach Tagen, Wochen-Balken | ●●● Tag bis Jahr | ●●● Kacheln | ●● | ●● | ●●● | Teller nach Tagen, 4-Wochen-Balken, Fahrplan | **Umgesetzt** |  |
| Verlauf und Weitergeben | Einkaufsliste der Lücken | – | – | – | – | – | Aus der Wochen-Sicht, abhakbar, teilbar, ohne Abo | **Umgesetzt** | Eigenes |
| Verlauf und Weitergeben | Serie und Abzeichen | k. A. | ●● Serie | k. A. | k. A. | k. A. | Serie ohne Strafe, Abzeichen | **Umgesetzt** |  |
| Verlauf und Weitergeben | Export | k. A. | k. A. | k. A. | k. A. | k. A. | Verlauf als Text oder Tabelle für Excel oder Numbers, frei | **Umgesetzt** |  |
| Verlauf und Weitergeben | Kleines Fenster auf dem Startbildschirm | k. A. | ●● | k. A. | k. A. | k. A. | Fenster mit den sechs Lichtern der Woche | **Geplant** | Im Vorlagen-Blatt übernommen, nicht gebaut |
| Verlauf und Weitergeben | Apple Health | k. A. | k. A. | k. A. | k. A. | k. A. | Bewusst nicht versprochen, solange nicht gebaut und getestet | **Bewusst nicht** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | gratis | 5,09 € | 9,99–22,99 € | 1,99–3,99 € | ab 14,99 € | 4,49 € (Vorschlag) | **Geplant** | Fehlt in der Preisliste; Niels legt ihn fest |
| Preis | Preis im Jahr | gratis | 34 € | 24,90–69,99 € | einmalig 5,99–29,99 € | bis 83,90 € | 29,99 € (Vorschlag) | **Geplant** |  |
| Fairness | Was gratis ist, bleibt gratis | ●●● ganz gratis | ● nachträglich kostenpflichtig | ● | k. A. | ●● | Ampel, Einkaufsliste, Ergänzungen, Eintragen ohne Foto bleiben frei; bezahlt wird nur die Foto-Auswertung | **Umgesetzt** |  |
| Fairness | Wenige, klare Stufen, kein Wochenabo | ●●● | ●● | ● | ●● | ● acht Stufen | Monat und Jahr, 7 Tage kostenlos | **Umgesetzt** |  |
| Fairness | Abo nach Handy-Wechsel wiederherstellen | k. A. | k. A. | k. A. | k. A. | ● Abo nach Wechsel weg | Knopf „Käufe wiederherstellen“ auf der Bezahlseite | **Gebaut, Test offen** | Knopf auf der Bezahlseite gebaut; Wiederherstellen bei Apple am iPhone ungeprüft |
| Fairness | Familien-Abo | – | ●● | k. A. | k. A. | k. A. | Abo für die Familie teilen (Familienfreigabe bei Apple) | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |

## Schutz

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Keine Diagnose, Blutwerte klärt die Arztpraxis | – | k. A. | k. A. | k. A. | k. A. | Satz im Ergebnis und in der Wochen-Sicht | **Umgesetzt** |  |
| Verantwortung | Kein Abnehm-Versprechen | ● Kalorien im Mittelpunkt | ● | k. A. | k. A. | ● | Kein Gewichtsziel | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | GapPlate | Foodnoms | Microgram | Plant Power | Yazio | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Pflanzlich essen ohne Zahlenwüste | Foto und Wochen-Sicht in einer ruhigen App | ● | ● | – | ● | ● | Ein Foto, die Woche zeigt, was fehlt | **Umgesetzt** |  |
| Pflanzlich essen ohne Zahlenwüste | Tabletten, Pflanzendrink, Jodsalz zählen mit | – | ● | – | – | – | B12-Tablette färbt B12 nie rot | **Umgesetzt** | Test vorhanden |
| Pflanzlich essen ohne Zahlenwüste | Lücken-Schließer mit Menge und Quelle | ●● | – | – | – | – | Tabelle auf dem iPhone mit Quelle und Stand | **Umgesetzt** |  |
| Pflanzlich essen ohne Zahlenwüste | Sieht es vegan aus? | – | – | – | – | – | Neutraler Vegan-Check am Teller, „unklar“ wenn unsicher | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Viele Nährstoffe (Microgram, Foodnoms) gegen einfache Bedienung (Plant Power): Wir zeigen nur die sechs heiklen Nährstoffe als Stufen. Mehr wäre Scheingenauigkeit aus einem Foto.
- Gratis-Lückenanzeige (GapPlate, MyNutriTracker) gegen Abo: Wir lassen Ampel, Liste und Eintragen ohne Foto frei und verlangen Geld nur für die Foto-Auswertung, die uns Geld kostet.
- Tageszahlen (Yazio, GapPlate) gegen Wochen-Sicht: Für B12, Jod und Omega-3 zählt die Woche. Tagesdruck lassen wir weg.
- Vitamin D als Wert (GapPlate) gegen Ehrlichkeit: Kein Foto sagt etwas über Sonnenlicht. Wir geben einen Satz statt eines Lichts.
