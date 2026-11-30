# Soll-Tabelle: Briefklar

Stand 2026-11-30 · erzeugt aus `daten/Briefklar.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Brief vom Amt, von Kasse oder Vermieter fotografieren: verstehen, Frist sicher sehen, fertige Antwort bekommen

Seit Frühjahr 2026 sind im deutschen Store mindestens fünfzehn Apps mit genau dieser Idee erschienen, aber keine hat Fuß gefasst (höchstens 11 Bewertungen). Es gibt keinen Marktführer und keine internationale App mit Bewertungen; verglichen wird deshalb mit den fünf deutschen Apps, die laut Store-Text und Store-Fotos am weitesten gedacht sind: Brief verstanden (ein Satz oben, Betrugs-Check), Postklar (Hauptvorlage: Angaben zum Kopieren, Rückfragen, Beispielbrief), Amtwise (Schwärzen, Frist mit Rechenweg), Levamio (Frist mit Stelle im Brief) und DocuWhale (Aufgaben und Ablage). Der eigentliche Gegner im Alltag ist ChatGPT mit Foto. Noten beruhen fast nur auf Store-Texten und Store-Fotos.

**Unser Preis:** Monat 3,49 €, Jahr 21,99 €, 7 Tage kostenlos, dazu 3 Gratis-Briefe · **Geprüfte Punktzahl:** 50,7 von 100 (unabhängiger Prüfer, 28.11.), seither nicht neu geprüft; nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Brief verstanden | Deutschland | 5,0 Sterne (5) | eine Erklärung 0,99 €, zehn 3,99 €; Monat 3,99 €, Jahr 19,99 €; Familie 4,99 / 39,99 € | Ruhigstes Design, Betrugs-Check, tiefster Umfang |
| Postklar | Deutschland | 5,0 Sterne (5) | 5 Scans 2,99 €; Monat 3,99 €, Jahr 24,99 € | Hauptvorlage: am saubersten gebaut |
| Amtwise | Deutschland | 5,0 Sterne (1) | keine Käufe gemeldet | Angaben vor dem Senden ersetzen, Frist-Rechenweg |
| Levamio | Deutschland | noch keine Bewertungen | keine Käufe gemeldet | Frist mit genauer Stelle im Brief |
| DocuWhale | Deutschland | 5,0 Sterne (6) | 5,99 und 9,99 €; 100 Guthaben 4,99 € | Aufgaben und Ablage, „Heute durchgehen“ |

## Design und Optik

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Das Wichtigste in einem Satz ganz oben | ●●● „Du musst bis Mittwoch …“ | ●●● farbige Marke mit Betrag, Datum | k. A. | k. A. | k. A. | Ein Satz mit Datum ganz oben, darunter „Wenn du nichts tust“ | **Umgesetzt** | Im Code gesehen: Satz oben und „Wenn du nichts tust“ in Ergebnis und abgelegtem Brief |
| Erscheinungsbild | Ruhig und klar, Signalfarbe nur bei Gefahr | ●●● sehr ruhig, Design-Note 5 | ●● dunkelblau, Design-Note 4 | k. A. | k. A. | k. A. | Ruhig, Farbe nur für Dringlichkeit und Warnung | **Teilweise** | Prüfer: Titel abgeschnitten, Text läuft unter den Knopf |
| Erscheinungsbild | Start zeigt, was zu erledigen ist | k. A. | ●●● „Zu erledigen: 3 Briefe“ | k. A. | k. A. | ●● „Heute durchgehen“ | Dringendster Brief oben, darunter offene Briefe nach Frist | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erster Brief gratis, ohne Konto | k. A. | ●● | k. A. | k. A. | k. A. | 3 Gratis-Briefe, kein Konto, „kein Brief erkannt“ zählt nicht | **Umgesetzt** |  |
| Einstieg | Kurzer Einstieg | k. A. | k. A. | k. A. | k. A. | k. A. | Drei Seiten (Sprache, Land), dann Kamera | **Umgesetzt** |  |
| Einstieg | Beispielbrief zum Ausprobieren | k. A. | ●● | k. A. | k. A. | k. A. | Knopf „Beispiel ansehen“ ohne eigenen Brief | **Geplant** | Beispiel gibt es nur für Bildschirmfotos und ohne eingerichtete Auswertung; für Nutzer nicht erreichbar |
| Einstieg | Erlaubnis vor dem ersten Senden | k. A. | ●●● mit „Nur auf dem Gerät“ | k. A. | k. A. | k. A. | Zustimmung vor der ersten Auswertung, sagt klar, wohin das Foto geht | **Umgesetzt** |  |
| Ablauf | Wenige Tipper bis zur Erklärung | k. A. | ●●● etwa 2–3 | k. A. | k. A. | k. A. | Kamera-Knopf, Foto, Erklärung | **Teilweise** | Tipper und Zeit noch nicht gemessen |
| Ablauf | Kurz oder genau lesen | ●●● Schalter „Kurz / Genau“ | k. A. | k. A. | k. A. | k. A. | Schalter „Kurz / Genau“ | **Umgesetzt** | Im Code gesehen: „Kurz“ blendet die Einzelpunkte aus, Wahl bleibt gespeichert |
| Ablauf | Vorlesen | k. A. | k. A. | k. A. | k. A. | k. A. | Knopf „Vorlesen“ in der Sprache der Erklärung | **Gebaut, Test offen** | Gebaut; am iPhone nicht angehört; Vorbild Letterbe |
| Ablauf | Erklärung in der eigenen Sprache | k. A. | ●● acht Sprachen | k. A. | k. A. | k. A. | 10 Sprachen und einfaches Deutsch, Antwort an den Absender bleibt deutsch | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Erkennt Art des Briefs, Absender, Beträge | k. A. | ●● Zahlen mit Brief abgeglichen | k. A. | k. A. | k. A. | Richtige Art, Beträge und Zeichen; Unsicheres markiert | **Teilweise** | Testbriefe gegen die KI stehen aus; Modellwahl vor dem Einreichen |
| Auswertung | Frist nie zu spät | k. A. | ●● auch aus Rechtsbehelfsbelehrung | ●●● erklärt die Berechnung | ●●● Stelle im Brief | k. A. | Frist auf dem iPhone gerechnet aus Ankunftstag, Zeitraum, Wochenende, Feiertagen | **Teilweise** | Rechnung durch Tests belegt; ob die KI den Zeitraum richtig liest, ist ungeprüft |
| Auswertung | Mehrseitige Briefe | k. A. | ●● | k. A. | k. A. | k. A. | Bis vier Seiten | **Umgesetzt** |  |
| Auswertung | Kein Brief erkannt kostet nichts | k. A. | k. A. | k. A. | k. A. | k. A. | „Das sieht nicht nach einem Brief aus“ mit Tipp, zählt nicht | **Umgesetzt** |  |
| Daten | Persönliche Angaben vor dem Senden abdecken | ●● freiwillig | k. A. | ●●● ersetzt, zeigt was gesendet wird | k. A. | k. A. | Geburtsdatum und Versicherungsnummer automatisch abgedeckt, weitere Balken selbst ziehen | **Gebaut, Test offen** | Gebaut; am echten iPhone nicht geprüft |
| Daten | Nichts auf fremden Rechnern | k. A. | ● Text geht an US-Dienst | k. A. | k. A. | ● Ablage auf eigenem Server | Ablage nur auf dem iPhone; Dienst speichert nichts | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Aufnahme | Foto genügt | ●● | ●● | ●● | ●● | ●● | Ein Foto genügt | **Umgesetzt** |  |
| Aufnahme | Bildschirmfoto statt Kamera | ●● | ●● | k. A. | k. A. | k. A. | Bild aus den Fotos wählen | **Umgesetzt** | Knopf „Foto aus Mediathek wählen“ in der gemeinsamen Kamera |
| Aufnahme | PDF statt Foto | ●● Foto, PDF, Text | ●● | k. A. | k. A. | ●● per E-Mail | PDF aus Dateien öffnen | **Geplant** | Wartet auf den gemeinsamen Kern |
| Aufnahme | Brieftext einfügen statt Foto | ●● | k. A. | k. A. | k. A. | k. A. | Text aus einer E-Mail einfügen und erklären lassen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Aufnahme | Post per E-Mail weiterleiten | k. A. | k. A. | k. A. | k. A. | ●● eigene Adresse | Bewusst nicht: Post läge auf fremden Rechnern | **Bewusst nicht** |  |
| Verstehen | Feste Erklärung: wer, was, was tun, bis wann, was sonst | ●●● | ●● | k. A. | k. A. | k. A. | Fünf Punkte immer in gleicher Reihenfolge | **Umgesetzt** |  |
| Verstehen | Fachwörter erklärt | k. A. | k. A. | k. A. | k. A. | k. A. | Schwierige Wörter aus dem Brief einfach erklärt | **Umgesetzt** |  |
| Verstehen | Rückfragen zum Brief | k. A. | ●● „Frag einfach nach“ | k. A. | k. A. | ●● | „Frag nach“ mit drei Vorschlägen und freiem Feld | **Teilweise** | Im Code gesehen, aber nur direkt nach der Auswertung; im abgelegten Brief fehlt „Frag nach“ |
| Verstehen | Fragen über alle Briefe | k. A. | k. A. | k. A. | k. A. | ●● „Frag deine Dokumente“ | Frage über die ganze Ablage | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Verstehen | Stelle im Brief zu jeder Aussage | ●● „Wo steht das?“ | k. A. | k. A. | ●●● bei Fristen | k. A. | Zu Frist, Betrag und Forderung die wörtliche Stelle zeigen | **Neu aufgenommen** | Bisher nur für die Frist gebaut; für andere Aussagen nicht geplant |
| Frist | Frist mit Stelle und Rechenweg | k. A. | k. A. | ●●● | ●●● | k. A. | Wörtliche Stelle, Rechnung sichtbar, Frage „Wann kam der Brief an?“ | **Umgesetzt** |  |
| Frist | Feiertage und Wochenende | k. A. | k. A. | k. A. | k. A. | k. A. | Landesweite Feiertage DE, AT, CH; Ende nie zu spät | **Umgesetzt** |  |
| Frist | Frist in den Kalender | k. A. | ●● ein Tipper | k. A. | k. A. | ●● Termine | Knopf „In den Kalender“ ohne Kalender-Zugriff | **Umgesetzt** |  |
| Frist | Erinnerung vor der Frist | k. A. | ●● | k. A. | k. A. | ●● | Erinnerungen vor dem Fristende, abschaltbar | **Umgesetzt** |  |
| Erledigen | Was zu tun ist, Schritt für Schritt | k. A. | ●●● nummerierte Schritte | k. A. | k. A. | ●● Aufgaben | Schritte zum Abhaken mit Fortschritt | **Umgesetzt** |  |
| Erledigen | Betrag, IBAN, Aktenzeichen zum Kopieren | k. A. | ●●● Block „Angaben“ | k. A. | k. A. | k. A. | Antippen kopiert | **Teilweise** | Nummern wie IBAN und Zeichen kopierbar; Beträge lassen sich nicht antippen und kopieren |
| Erledigen | Angaben von Hand ändern | k. A. | ●● „Bearbeiten“ | k. A. | k. A. | k. A. | Falsch gelesene Angaben korrigieren | **Neu aufgenommen** | Bisher nur Frist und Ankunftstag änderbar; Betrag und Zeichen nicht geplant |
| Erledigen | Betrugs-Hinweis | ●●● Ampel, gratis | k. A. | k. A. | ●● Warnzeichen | k. A. | Warnzeichen-Liste mit IBAN-Prüfung, nie als Urteil | **Umgesetzt** |  |
| Erledigen | Betrugs-Check für SMS, Links, QR-Codes | ●●● | k. A. | k. A. | k. A. | k. A. | Auch verdächtige SMS und Links prüfen | **Neu aufgenommen** | Bisher nicht geplant; erst entscheiden, ob es zur App passt |
| Erledigen | Antwort als druckbarer Brief (PDF) | ●● | ●● | k. A. | ●● bearbeiten, PDF | ●● | Absender, Empfänger, Betreff mit Zeichen, Text änderbar, PDF teilen oder drucken | **Umgesetzt** |  |
| Erledigen | Geprüfte Textbausteine | k. A. | – | k. A. | k. A. | k. A. | Widerspruch, Fristverlängerung, Ratenzahlung, Unterlagen nachreichen; KI füllt nur Lücken | **Umgesetzt** |  |
| Erledigen | Antwort im gewünschten Ton, Entwürfe aufheben | ●● vier Briefstile, Entwürfe, Vorher-Check | k. A. | k. A. | k. A. | k. A. | Ton wählen (sachlich, freundlich, bestimmt) und angefangene Antwort am Brief aufheben | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; heute ein Entwurf ohne Wahl des Tons |
| Erledigen | Unterschrift im Antwortbrief | ●● | k. A. | k. A. | k. A. | k. A. | Mit dem Finger unterschreiben | **Neu aufgenommen** | Bisher nicht geplant; heute steht „Unterschreiben nicht vergessen“ |
| Erledigen | Brief per Post verschicken | ●● | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: Kosten und Verträge | **Bewusst nicht** |  |
| Erledigen | Anträge und Formulare ausfüllen | ●● mit Unterlagen-Liste | k. A. | k. A. | ●● | k. A. | Bewusst nicht: eigenes Thema, App bleibt schmal | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verwalten | Ablage mit Fristenliste | ●● | ●● | k. A. | k. A. | ●●● | Briefe offen und erledigt, nach Frist sortiert | **Umgesetzt** |  |
| Verwalten | Suche | k. A. | ●● | k. A. | k. A. | ●● | Suche nach Absender, Betreff, Notiz | **Umgesetzt** |  |
| Verwalten | Ordner von selbst nach Thema und Absender | k. A. | ●●● Regal mit Ordner-Rücken | k. A. | k. A. | ●● | Briefe ordnen sich nach Thema und Absender | **Geplant** | In der Übernahme-Liste, noch nicht gebaut |
| Verwalten | Zusammengehörige Briefe als eine Akte | k. A. | k. A. | k. A. | k. A. | ●● Vertrag mit Nachträgen | Folgebriefe zum selben Zeichen zusammenlegen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Verwalten | Aufgaben „Heute durchgehen“ | k. A. | k. A. | k. A. | k. A. | ●●● Karte für Karte | Offene Schritte aller Briefe als eine Liste | **Geplant** | In der Übernahme-Liste, noch nicht gebaut |
| Verwalten | Notizen am Brief | k. A. | k. A. | k. A. | k. A. | k. A. | Eigene Notiz je Brief | **Umgesetzt** |  |
| Weitergeben | Ablage als PDF exportieren | k. A. | ●● | k. A. | k. A. | k. A. | Alle Briefe mit Erklärung als PDF | **Geplant** | Geplant (A17), noch nicht gebaut |
| Weitergeben | Abgleich über eigene iCloud | k. A. | ●● | k. A. | k. A. | k. A. | Ablage auf eigenem iPad und neuem iPhone | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Weitergeben | Familien-Zugang | ●● eigene Preisstufe | ●● bis sechs Personen | k. A. | k. A. | k. A. | Familienfreigabe für das Abo | **Geplant** | Nur als „später“ notiert |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 3,99 € | 3,99 € | – | – | – | 3,49 € | **Gebaut, Test offen** | Im Code hinterlegt; Preise bei Apple noch nachsehen |
| Preis | Preis im Jahr | 19,99 € | 24,99 € | – | – | – | 21,99 € | **Gebaut, Test offen** | Im Code hinterlegt; Preise bei Apple noch nachsehen |
| Fairness | Kostenlos testen | k. A. | ●● | k. A. | k. A. | k. A. | 3 Gratis-Briefe, dann 7 Tage kostenlos, Abbuchungstag sichtbar | **Umgesetzt** |  |
| Fairness | Einzelkauf neben dem Abo | ●●● 0,99 € je Erklärung | ●● 5 Scans 2,99 € | k. A. | k. A. | ●● Guthaben | Kleines Paket für wenige Briefe im Jahr | **Geplant** | Im Vergleich zum Prüfen notiert, nicht gebaut |
| Fairness | Wenige klare Stufen, kein Wochenabo | ● fünf Angebote | ●● | k. A. | k. A. | ● Guthaben | Monat und Jahr, kein Wochenabo | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Recht | Keine Rechtsberatung, keine Erfolgsaussichten | k. A. | k. A. | k. A. | k. A. | k. A. | Hinweis unter jeder Erklärung; KI-Anweisung verbietet Erfolgsaussagen | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Brief verstanden | Postklar | Amtwise | Levamio | DocuWhale | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Was ChatGPT mit Foto nicht bietet | Frist, der man trauen kann | k. A. | k. A. | ●● | ●● | k. A. | Nie eine geratene Frist als sicher; Ankunftstag wird erfragt | **Umgesetzt** |  |
| Was ChatGPT mit Foto nicht bietet | Beratungsstellen, wenn es ernst wird | k. A. | k. A. | k. A. | k. A. | k. A. | Passende Stellen bei Gericht, Kündigung, hohen Beträgen, mit Stand | **Umgesetzt** |  |
| Was ChatGPT mit Foto nicht bietet | Feste Antwort-Vorlagen statt erfundener Briefe | k. A. | – | k. A. | k. A. | k. A. | Wortlaut steht fest, KI füllt nur Datum, Zeichen, Betrag | **Umgesetzt** |  |
| Was ChatGPT mit Foto nicht bietet | Pünktlich-Abzeichen und erledigte Briefe | k. A. | k. A. | k. A. | k. A. | k. A. | Abzeichen für pünktlich Erledigtes, „Alles erledigt“ | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Alles in einer App (Brief verstanden: Anträge, Postversand, SMS-Prüfung) gegen eine App, die in einem Punkt unangreifbar ist: Wir machen Frist und Antwort verlässlich und lassen Postversand und Formulare weg.
- Ablage auf dem eigenen Server mit E-Mail-Weiterleitung (DocuWhale) gegen „Ablage nur auf dem iPhone“: Wir nehmen PDF und Bildschirmfoto auf, aber keine eigene E-Mail-Adresse.
- Einzelkauf (Brief verstanden, Postklar) gegen wenige klare Stufen: Viele haben nur drei Briefe im Jahr. Ein kleines Paket neben Monat und Jahr wird geprüft; Wochenabo und drei Preisstufen bleiben weg.
