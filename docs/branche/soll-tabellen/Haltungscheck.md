# Soll-Tabelle: Haltungscheck

Stand 2026-11-30 · erzeugt aus `daten/Haltungscheck.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Foto oder Video einer Kraftübung: Was mache ich falsch, und was ändere ich beim nächsten Satz?

Es gibt viele, sehr junge und sehr kleine Technik-Prüfer; keiner hat mehr als 28 Bewertungen. Die großen Namen (Zing, Motra) sind Trainingsplaner, dort ist Technik Nebensache. Verglichen wird deshalb mit den fünf besten Technik-Prüfern: FormLens (deutsche Store-Seite, ganzer Kreis von Filmen bis Verlauf), VeraLift (deutsch, vorsichtig, erste Prüfung ohne Konto), Sculptor (markiert den Moment, eine Sache für den nächsten Satz), SetBuddy (prüft vorher die Kamera-Aufstellung) und Formlit (meiste Bewertungen, zeigt, was Nutzer ärgert). Die Noten beruhen fast nur auf Store-Texten.

**Unser Preis:** Vorschlag: Monat 7,99 €, Jahr 39,99 €, 7 Tage kostenlos (etwa 10 % unter VeraLift; fehlt in PREISE.md, im Steckbrief bisher 8,99 € / 32,99 €) · **Geprüfte Punktzahl:** 83,2 von 100 (unabhängiger Prüfer, 30.11.), nicht einreichbar: Erkennung nie gemessen

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| FormLens | Deutschland / international | 5,0 Sterne (2 DE) | Woche 2,99 €, Monat 7,99 €, Jahr 49,99 € | Hauptvorlage: filmen, eine Korrektur, Verlauf |
| VeraLift | international, auf Deutsch | 5,0 Sterne (1 USA) | Monat 8,99 €, Jahr 44,99 € | Vorsichtig, erste Prüfung ohne Konto |
| Sculptor AI | international (USA) | 5,0 Sterne (4 USA) | Monat 8,99 €, Jahr 89,99 € | Markiert den Moment, eine Sache für den nächsten Satz |
| SetBuddy | international (USA) | 5,0 Sterne (7 USA) | Monat 6,99 €, Jahr 49,99 €, einmalig 129,99 € | Prüft die Kamera-Aufstellung, live |
| Formlit | international | 4,2 Sterne (28 USA), geschrieben 2,0 | Woche 5,99 €, Monat 14,99 €, Jahr 44,99 € | Meiste Bewertungen der Technik-Prüfer, viele Klagen |

## Design und Optik

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ergebnis ruhig: ein Hauptfehler oben, Rest dahinter | ●●● ein Kasten mit Korrektur | k. A. | ●●● eine Sache | k. A. | ● | Oben genau ein „Das zuerst ändern“ mit Merksatz | **Umgesetzt** | Bild „4-ergebnis“ |
| Erscheinungsbild | Eigenes Foto mit Skelett und Winkeln | ●●● grünes Skelett | k. A. | k. A. | ●●● live | ● erkennt Gelenke nicht | Skelett und Winkel auf dem eigenen Foto, Umschalter „Mit Foto / Nur Figur“ | **Umgesetzt** | Bild „4c-nur-figur“ |
| Erscheinungsbild | Eigenes Gesicht (Farbe, Aufbau) | ● Oberfläche englisch | k. A. | k. A. | k. A. | k. A. | Eigene Farbe, Aufbau, Skizze je Übung | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Tonfall | Einfache Sprache statt Kraftsport-Sprache | k. A. | k. A. | k. A. | k. A. | k. A. | Deutsch, einfach, ohne Fachwörter | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erste Prüfung ohne Bezahlen | k. A. | ●●● | k. A. | k. A. | k. A. | Drei Gratis-Auswertungen, Video-Weg immer gratis | **Umgesetzt** |  |
| Einstieg | Erste Prüfung je Übung gratis | k. A. | ●●● | k. A. | k. A. | k. A. | Jede Übung einmal gratis | **Teilweise** | Heute 3 gesamt; „je Übung“ braucht einen Zähler im Kern |
| Einstieg | Ohne Konto nutzbar | k. A. | ●●● | k. A. | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | ●● Store-Seite, Oberfläche englisch | ●● | – | – | – | Deutsch und Englisch | **Umgesetzt** |  |
| Ablauf | Wenige Tipper bis zur Korrektur | ●● etwa 3–4 | k. A. | k. A. | k. A. | ● Einstieg hängt | Übung, Foto oder Video, Ergebnis | **Teilweise** | Tipper nicht gemessen |
| Ablauf | Aufnahme-Anleitung je Übung | k. A. | k. A. | k. A. | ●● | k. A. | Eigene Skizze je Übung, welcher Moment, welche Seite | **Umgesetzt** |  |
| Ablauf | Aufstellung prüfen vor der Auswertung | k. A. | k. A. | k. A. | ●●● „Setup Checker“ | k. A. | Vor dem Senden prüfen, ob die ganze Person von der Seite zu sehen ist | **Teilweise** | Video-Weg ja; Foto-Weg prüft erst die KI, Haken im Kern fehlt |
| Ablauf | Selbstauslöser mit Umriss und Ton | k. A. | k. A. | k. A. | k. A. | k. A. | Umriss im Bild, Countdown mit Ton | **Umgesetzt** | Bild „4e-selbstausloeser“ |
| Ablauf | Letztes Foto durchscheinend in der Kamera | k. A. | k. A. | k. A. | k. A. | k. A. | Gleiche Position wie beim letzten Mal | **Umgesetzt** | Im Code (Vorlage-Bild im Kern) |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erkennung | Erkennung sitzt oder sagt ehrlich ab | k. A. | ●● „nur was sichtbar ist“ | k. A. | k. A. | ● „funktioniert nicht einmal“ | „Nicht beurteilbar“ als eigenes Ergebnis, zählt nicht | **Teilweise** | Am Code und mit Test; Testreihe mit 20 Fotos je Übung fehlt |
| Erkennung | Fehlerbilder stimmen | k. A. | k. A. | k. A. | k. A. | ● | Gefundene Fehlerbilder stimmen mit einem Trainer überein | **Teilweise** | Nie gemessen; günstiges Testmodell, Modellwahl vor dem Einreichen |
| Erkennung | Winkel ohne Scheingenauigkeit | ● Zahl auf den Punkt | k. A. | k. A. | k. A. | k. A. | Gerundete Spanne „etwa 75–85°“, Herkunft genannt, nur vom iPhone gerechnet | **Umgesetzt** | Tests |
| Erkennung | Sicherheit je Fehlerbild | k. A. | ●● | k. A. | k. A. | k. A. | „Sicher gesehen“ oder „bitte neu prüfen“ | **Umgesetzt** | Test |
| Daten | Video bleibt auf dem iPhone | ●●● | k. A. | k. A. | k. A. | k. A. | Video wird nur auf dem iPhone ausgewertet; nur ein Standbild geht hinaus | **Umgesetzt** | Abfang-Test gegen das Datenblatt |
| Daten | Messung ohne Netz | ●●● | k. A. | k. A. | k. A. | k. A. | Winkel und Wiederholungen im Video ohne Netz | **Umgesetzt** |  |
| Daten | Alle Daten löschen mit einem Knopf | k. A. | k. A. | k. A. | k. A. | k. A. | Löscht Aufnahmen, Tagebuch, Plan | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Aufnehmen | Video auswerten (aus der Mediathek) | ●● | ●● | ●● | ●● | k. A. | iPhone sucht den wichtigen Moment selbst | **Umgesetzt** |  |
| Aufnehmen | Video in der App aufnehmen | k. A. | k. A. | k. A. | ●● | k. A. | Aufnahme bis 20 Sekunden | **Umgesetzt** |  |
| Aufnehmen | Foto reicht (Liegestütz, Plank) | k. A. | k. A. | k. A. | k. A. | k. A. | Halteübungen per Foto, voll ausgebaut | **Umgesetzt** | Eigenes |
| Aufnehmen | Standbild aus dem Video an die KI | k. A. | k. A. | k. A. | k. A. | k. A. | KI-Fehlerliste für genau dieses Standbild | **Teilweise** | Im Code seit Kern-Stand 2954c9a; vom Prüfer nicht eigens belegt |
| Aufnehmen | Start und tiefster Punkt getrennt | k. A. | k. A. | k. A. | k. A. | k. A. | Zwei Momente bei Kniebeuge und Kreuzheben | **Umgesetzt** |  |
| Aufnehmen | Übungen | k. A. | k. A. | k. A. | ●●● 13 Übungen | k. A. | Kniebeuge, Kreuzheben, Liegestütz, Plank, Ausfallschritt, Schulterdrücken | **Umgesetzt** |  |
| Rückmeldung | Fehler benennen und Moment zeigen | ●● | ●● Hinweise mit Zeitmarke | ●●● markiert den Moment | k. A. | ● | Höchstens drei Fehlerbilder, „Beurteilt: tiefster Punkt“, Zeitmarke im Video | **Umgesetzt** |  |
| Rückmeldung | Eine Sache für den nächsten Satz | ●●● | k. A. | ●●● | k. A. | k. A. | Merksatz-Karte, groß | **Umgesetzt** |  |
| Rückmeldung | Merksatz vorlesen | k. A. | k. A. | k. A. | k. A. | k. A. | Vorlesen ohne Netz | **Umgesetzt** | Im Code |
| Rückmeldung | Kniebeuge: „Tiefe erreicht: ja, knapp, nein“ | k. A. | k. A. | k. A. | k. A. | k. A. | Erste Zeile bei der Kniebeuge, neutral in Grau | **Umgesetzt** | Test; Vorbild SquatEye |
| Rückmeldung | Messwerte je Wiederholung | ●●● Balken je Wiederholung | k. A. | k. A. | ●●● | ● zählt fehlerhaft | Wiederholungen zählen, Winkel je Wiederholung als Balken | **Teilweise** | Wiederholungen werden gezählt; Werte je Wiederholung fehlen (Übernahme-Liste Nr. 4) |
| Rückmeldung | Im Video an die beurteilte Stelle springen | k. A. | ●● | ●●● Notiz an der Sekunde | k. A. | k. A. | Antippen der Zeitmarke spielt das Video an dieser Stelle ab | **Geplant** | Übernahme-Liste Nr. 4; heute nur die Zeitmarke als Zahl |
| Rückmeldung | Rückfrage zum Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | „Frag nach“, Antwort oben im Ergebnis | **Umgesetzt** |  |
| Rückmeldung | Übung nachträglich ändern | k. A. | k. A. | k. A. | k. A. | k. A. | „Andere Übung“ im Ergebnis, neue Auswertung | **Umgesetzt** |  |
| Rückmeldung | „Mit dieser Korrektur erneut filmen“ | ●●● | k. A. | ●● | k. A. | k. A. | Knopf im Ergebnis, danach Vergleich vorher und nachher | **Umgesetzt** |  |
| Rückmeldung | Punktzahl oder Rang | ●● 0 bis 100 | ●● Formscore | k. A. | k. A. | ● Rang in Prozent | Bewusst nicht: keine Note für den Menschen | **Bewusst nicht** |  |
| Rückmeldung | Live-Auswertung beim Training | k. A. | k. A. | k. A. | ●● Skelett live | ● | Bewusst nicht: fehleranfällig, anderes Produkt | **Bewusst nicht** |  |
| Rückmeldung | Aussagen zu Verletzungen | k. A. | k. A. | k. A. | ● | k. A. | Bewusst nicht: Apple-Regel 1.4.1; nur „bei Schmerz abbrechen“ | **Bewusst nicht** |  |
| Rückmeldung | Andere Sportarten (Laufen, Golf, Tennis) | ●● Laufen | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: anderes Produkt, wir bleiben bei sechs Kraftübungen | **Bewusst nicht** |  |
| Üben | Korrektur-Plan mit Übungen | ●● Korrektur-Pläne | k. A. | k. A. | k. A. | k. A. | Reiter „Üben“, Wochenziel, Fahrplan 4 Wochen | **Umgesetzt** |  |
| Üben | Trainings-Tagebuch (Gewicht, Wiederholungen, Notiz) | ●●● Trainingsbuch, Bestwerte | k. A. | ●● | k. A. | k. A. | Notiz, Gewicht und Wiederholungen je Aufnahme | **Umgesetzt** |  |
| Üben | Gewichts-Vorschlag, Bestwerte, Muskel-Balance | ●●● | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: Trainingsbuch macht die App breit | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Verlauf je Übung | ●● Kurve | k. A. | ●● Tagebuch | k. A. | ●● | Liste mit Datum, behobene Fehlerbilder, Säulen | **Umgesetzt** | Bild „6-verlauf“ |
| Verlauf und Weitergeben | Zwei Aufnahmen nebeneinander | k. A. | k. A. | k. A. | k. A. | k. A. | Erste und neueste Aufnahme mit Skelett nebeneinander | **Umgesetzt** |  |
| Verlauf und Weitergeben | Erinnerungen | k. A. | k. A. | k. A. | k. A. | k. A. | Täglich üben, samstags neu prüfen, einmalig in 7 Tagen | **Gebaut, Test offen** | Mitteilungen nur am iPhone prüfbar |
| Verlauf und Weitergeben | Export | k. A. | k. A. | k. A. | k. A. | k. A. | Verlauf als Tabelle zum Weitergeben | **Umgesetzt** | Test |
| Verlauf und Weitergeben | Ergebnis teilen | ●● | k. A. | k. A. | k. A. | k. A. | Ergebnis als Text teilen | **Gebaut, Test offen** | Teilen-Knopf gebaut; Übergabe an andere Apps nur am iPhone prüfbar |
| Verlauf und Weitergeben | Ergebnis als Bild-Karte teilen | ●● „Share your score card“ | k. A. | k. A. | k. A. | k. A. | Bild mit Skelett, Hauptfehler und Merksatz, ohne Note | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Verlauf und Weitergeben | Abzeichen | k. A. | k. A. | k. A. | k. A. | k. A. | Abzeichen für behobene Fehlerbilder | **Umgesetzt** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 7,99 € | 8,99 € | 8,99 € | 6,99 € | 14,99 € | 7,99 € (Vorschlag) | **Geplant** | Fehlt in PREISE.md; Code-Steckbrief nennt 8,99 €; bei Apple noch nicht angelegt |
| Preis | Preis im Jahr | 49,99 € | 44,99 € | 89,99 € | 49,99 € | 44,99 € | 39,99 € (Vorschlag) | **Geplant** | Fehlt in PREISE.md; Steckbrief nennt 32,99 € |
| Fairness | Kostenlos testen | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Abbuchungstag sichtbar | **Umgesetzt** |  |
| Fairness | Kein Wochenabo, keine Zusatzkäufe | ● Wochenabo | ●● | ●● | ● Einmalkauf 129,99 € | ● Wochenabo | Nur Monat und Jahr, keine Pakete | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | „Ersetzt keinen Trainer“, bei Schmerz abbrechen | k. A. | k. A. | k. A. | ● | k. A. | Schmerz-Frage, Hinweis statt Tipp, keine medizinische Beratung | **Umgesetzt** | Bild „4d-schmerz-hinweis“ |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | FormLens | VeraLift | Sculptor AI | SetBuddy | Formlit | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Ehrliche Technik-Hilfe | Keine Note, nur benannte Fehlerbilder | – | – | ●● | – | – | Höchstens drei Fehlerbilder mit Merksatz | **Umgesetzt** |  |
| Ehrliche Technik-Hilfe | Ehrliche Absage statt geratener Auswertung | – | ●● | k. A. | k. A. | – | „Nicht beurteilbar“ mit vier Schritten zum neuen Foto | **Umgesetzt** |  |
| Ehrliche Technik-Hilfe | Foto und Video: Gerät misst, KI erklärt | ● | – | – | ● | – | Winkel vom iPhone, Fehlerliste von der KI, beides getrennt gekennzeichnet | **Umgesetzt** |  |
| Ehrliche Technik-Hilfe | Schneller als ein neuer Chat mit ChatGPT | – | – | – | – | – | Übung, Erfahrung, letzte Aufnahme sind gemerkt; Vergleich nebeneinander | **Umgesetzt** | Direktvergleich mit ChatGPT ruht bis vor dem Einreichen |

## Widersprüche und Auswahl

- Zahl von 0 bis 100 (FormLens, VeraLift, Formlit) gegen ehrliche Rückmeldung: Ein Foto oder Clip trägt keine genaue Note. Wir nennen Fehlerbilder mit Sicherheit und Winkel nur als Spanne.
- Volles Trainingsbuch (FormLens) gegen schmale App: Tagebuch je Aufnahme ja, Gewichts-Vorschläge, Schlaf und Puls nein.
- Live-Skelett beim Training (SetBuddy) gegen Verlässlichkeit: Live ist fehleranfällig und laut Bewertungen oft kaputt. Wir werten eine Aufnahme in Ruhe aus.
- Werte je Wiederholung (FormLens, SetBuddy) gegen einfache Sprache: Wir zählen die Wiederholungen und zeigen die Werte als einfache Balken, ohne Fachsprache.
