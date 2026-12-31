# Setfolio (Name entschieden 15.12.2026; Ordner, Bundle und interne Schlüssel `satzbuch.*` bleiben)

Stand: 25.12.2026. Früher „Haltungscheck“ (Technik-App bis 30.11.), dann Arbeitsname „Satzbuch“ (14.12.).

**Zweck (ab 14.12.2026, Soll `SOLL.md`):** Trainings-Tagebuch ohne Trainer und ohne Konto: Sätze, kg, Wiederholungen schnell eintragen,
Vorwert vom letzten Mal, Pausen-Uhr, Routinen in Ordnern, 6 Einsteiger-Pläne, 120 Übungen + eigene, Statistik (Volumen, Dauer, Wiederholungen, Trainings je Woche), Kalender, Körpermaße (Gewicht, Körperfett, Umfänge),
Rekorde, Hinweis „Jetzt steigern?“, CSV-Export; Tagebuch liegt nur auf dem iPhone (SwiftData) und wird nie übertragen. 8 Sprachen mit
Sprachauswahl (Ich → Einstellungen → Sprache). Gratis-Grenzen: 3 Routinen, 7 eigene Übungen; Verlauf und Diagramme immer gratis. KI-Foto-Checks gibt es in Version 1.0 nicht
(`Sources/Features.swift`, Schalter aus); ab 1.1 wieder 3 KI-Foto-Checks gratis.
Bezahlseite einmal nach dem ersten gespeicherten Training.

**Baustein Technik (bisheriger Haltungscheck, Reiter „Technik“ der Übungs-Seite):** Zwei Wege: Foto der Übungsposition von der Seite (Gelenkwinkel vom iPhone plus KI-Fehlerliste) oder
„Aus Video“ (alles auf dem iPhone geschätzt). Höchstens drei benannte Fehlerbilder mit Merksatz und Korrektur-Übung,
Fortschritt je Übung. Keine Note für die Person.

**Zielgruppe:** Menschen ab 16, die zu Hause oder im Studio trainieren und wissen wollen, ob ihre Technik sauber ist
(Kniebeuge, Kreuzheben, Liegestütz, Unterarmstütz, Ausfallschritt, Schulterdrücken).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.haltungscheck` |
| Proxy-ID | `exercise` (`proxy/src/recipes/exercise.ts`) |
| Abos | `haltungscheck.premium.yearly` (21,99 €, 7 Tage gratis), `haltungscheck.premium.monthly` (2,99 €) – Annahme 14.12.2026, siehe unten; kein Wochen-Abo, kein Einmalkauf (Entscheidung Niels 28.11.: 7 Tage gratis, dann Abo, etwa 10 % unter der Konkurrenz) |
| Gratis | Version 1.0: keine KI-Checks (Foto-Prüfung aus), Video-Auswertung auf dem iPhone immer gratis. Ab 1.1: 3 Technik-Checks mit KI-Fehlerliste |
| Aufbau | Zeile „Haltungscheck“ aus `docs/VARIANTEN.md`: klassische Menüleiste mit Wörtern unter allen Zeichen, ohne schwebenden Knopf (Aufnahme über einen großen Knopf auf „Training“), Fortschritt in Abschnitten, Kacheln, linksbündig, Plan dann Hauptbereich (keine Bezahlseite vor dem ersten Ergebnis, Messlatte A1), Bezahlseite „ruhig“, Analyse mit Ringen, Ecken-Rahmen, Fahrplan als Zeitleiste, Haarlinien ohne Schatten, Knöpfe einfarbig, schlichter Hintergrund, Schrift normal/fett |
| Aussehen | Motiv „Die Stange“ (Meisterfassung 25.12.2026): plastisches Hantelende, schräg gesehen wie beim Aufstecken, so beladen wie in echt (größte Scheibe zuerst, 25 kg bzw. 45 lb); die Scheiben vom letzten Mal bleiben dunkel liegen, orange kommt genau der Zuwachs dazu (von 65 auf 70 kg eine 2,5er je Seite, nie eine getauschte Scheibe); mehr Gewicht liegt nie ungefragt auf der Stange: Startseite (groß das Gewicht, mit dem es losgeht, darunter ein Satz: „Heute 70 kg probieren“) und Training schlagen es nur vor, orange wird es erst nach dem Annehmen; nach über drei Wochen Pause, sehr schweren Sätzen (RPE ab 9) oder angegebenen Schmerzen gibt es keinen Vorschlag. Die Pause ist dieselbe Scheibe von vorn, ihr Rand läuft ab, die Zeit steht groß darin; gehoben und gebogen nur im Erfolg, dort als Nahaufnahme des Hantelendes mit der orangen Scheibe vorn, darunter die Stufen bis heute als beladene Hanteln. Kurzhantel, Kettlebell, Gewichtsblock, Zusatzgewicht, Matte und Uhr haben eigene Bilder; eine Scheibe steht nie für Anstrengung oder Antwort; ausdrücklich benannt zählt sie auf der Bezahlseite Routinen (hell = gratis, kräftig = mit Abo; in der neuen Gestaltung läuft der Stapel rechts aus dem Bild weiter) und in der Statistik eine feste Menge („Eine Scheibe sind 1.000 kg“). Orange heißt überall nur „mehr als letztes Mal“; Technik-Check und Sperrbildschirm kommen ohne aus. Rot `#D92D20` (dunkel `#FF6B5E`) heißt nur im Technik-Check „daneben“, das Ziel ist dort gestrichelt in Tinte. Nebenhandlungen sind helle Kapseln. Im Verlauf stehen je Training zwei Übungen mit Gewicht; die führende groß mit Zuwachs, die Beladung direkt daneben; in der neuen Gestaltung führt nur das neueste Training groß und als einziges mit Scheiben, ältere stehen flach darunter; Gewichte und Zuwächse stehen überall rechts in denselben Spalten. Neun Hauptübungen haben ein Bewegungsbild (`BodyFigure.motion`): ein Mensch in Hemd, Hose und Schuhen, der die Stange mit geschlossenen Händen hält, Start und Ende; auf allen Bildern derselbe Mann. Feste Haltungen, Beispiel und Technik-Check sind fertige Bilder (hell und dunkel, Katalog `Figuren`, mit KI erzeugt, siehe `BILDNACHWEISE.md`, zugeschnitten mit `tools/figuren`); ihre Gelenke sind am Bild ausgemessen (`BodyFigure.joints`), nur Zwischenstände mit freien Winkeln werden gezeichnet; die gestrichelte Ziellinie beginnt frei von der roten und endet auf dem Körper, frei daneben steht „Ziel“. Bei Kniebeuge, Kreuzheben und Rudern liegen vorn dieselben drei Scheiben wie bei der Beispiel-Hantel mit 70 kg (20, 2,5 und orange 2,5); beim Drücken bleibt das vordere Ende frei, weil die Scheibe Gesicht oder Muskel verdeckte. Die Übungs-Liste zeigt je Muskelgruppe einen Ausschnitt desselben Körpers mit dem Muskel weich in Blau, an Arm und Schulter nah an einer Seite; Blau `#3E6FD8` (dunkel `#8DB2FF`) heißt nur „dieser Muskel arbeitet“ und kommt sonst nirgends vor. Übungen ohne Bewegungsbild zeigen ihr Gerät. Hauptknopf 52 hoch. Auf der Übungs-Seite steht „So geht’s“ unter der Kurve, die Technik-Prüfung im Reiter Technik, dazu ein leiser Knopf in der Übersicht. „Ich“: oben drei Bestwerte und die Woche, darunter die Statistik und drei Bilder nebeneinander (Kalender mit den Trainingstagen des Monats, Körpermaße, Technik). Preise sind umrandete Karten, nur bei größter Schrift offene Zeilen. Im Technik-Ergebnis steht nur der abweichende Winkel offen. Im Fragebogen zeigen Bilder nur Geräte (Kurzhantel, Matte). Weißer Grund ohne Karten, Tinte `#19212D`, Orange `#BE450F` (dunkel `#FF9562`), Felder 24 pt, Knöpfe als Kapsel; einzige Schrift Outfit. Zeichnungen `Sources/Log/LoadDrawing.swift` (Geräte), Beladung `Sources/Log/LoadMath.swift` und `Sources/Views/BodyFigure.swift` (Figur für den Technik-Check und die Bewegungsbilder), Farben und Schriften `Sources/Log/Brand.swift`, Bausteine `Sources/Log/Views/Blocks.swift` Übungsseite in der neuen Gestaltung (`BoldLiftPage.swift`, nur Testversionen): „Die Treppe“, die letzten höchstens vier Trainings als Stufen, orange nur bei mehr als beim Training davor, leichter geht es ohne Tadel abwärts; Sätze, Rekorde und Anleitung sind eigene Zeilen darunter |
| Verlauf (neue Gestaltung) | Das neueste Training führt mit sehr großer Zahl, Zuwachs in Orange und seiner Beladung am rechten Rand; Stange und Scheiben ergeben genau das Gewicht, sonst steht kein Bild da. Ältere stehen kompakt und ohne Bild darunter: Name und Tag, die Übung mit dem größten Zuwachs (sonst die erste), „und 2 weitere“, Gewicht und Zuwachs in festen Spalten. „Bisher“ ist unverändert |
| Symbol | Die geladene, gebogene Stange, äußere Scheibe orange, auf Weiß (`icon_motif.py`) |

## Eigener Nutzen
- **Gelenkwinkel auf dem iPhone geschätzt:** Das iPhone erkennt Schulter, Ellbogen, Handgelenk, Hüfte, Knie und Knöchel selbst
  (Apple-Bilderkennung, bleibt auf dem Gerät) und rechnet die Winkel aus. Das Ergebnis zeigt das Foto mit Skelett und
  Winkeln, je Winkel einen Zielbereich (im Ziel ein voller Punkt, daneben ein offener Punkt und der Wert kräftiger; kein grünes Entwarnungs-Zeichen). Winkel stehen gerundet als Bereich da („etwa 85–95°“).
  Bei Fotos von vorn oder wenn nichts sicher erkannt wird, gibt es keine Gradzahl, nur die Einschätzung in Worten.
- **Zielbereiche je Übung** für die fotografierte Position (z. B. tiefster Punkt der Kniebeuge), in der App hinterlegt.
- **Fehlerliste mit Korrektur:** höchstens drei Fehlerbilder, nach Wichtigkeit, je mit Grund, Merksatz, Übung zum
  Korrigieren und Sicherheitsstufe der KI. Das erste ist als „Das zuerst ändern“ markiert. Das Ergebnis nennt den
  beurteilten Moment (z. B. „tiefster Punkt“) und bietet „In einer Woche wieder prüfen“ als Erinnerung an.
- **Korrekturen-Bereich:** offene Fehler aller Übungen, „Heute geübt“ abhaken, Wochenziel, behobene Fehler
  (verschwinden in der neuen Aufnahme).
- **Fortschritt je Übung:** Zahl der Fehlerbilder als Kurve, wenigste, weniger seit Start, häufigste Fehler, alle Aufnahmen.
- **Aus Video prüfen:** kurzes Video aus der Mediathek; das iPhone wertet bis zu 80 Standbilder aus, findet die
  entscheidende Position (z. B. tiefster Punkt) und die Startposition davor, misst die Winkel über die ganze Bewegung
  und zählt Wiederholungen.
  Das Video verlässt das iPhone nie. Immer gratis. Die KI-Fehlerliste braucht weiterhin ein Foto.
- **Zwei Positionen beim Foto:** entscheidende Position, optional Startposition und Blick von vorn.
- **Vorher/Nachher** je Übung nebeneinander mit gespeichertem Skelett.
- **Startseite zeigt beide Wege** (Foto und Aus Video) gleich groß.
- **Übung wählen vor der Kamera** mit Aufbau-Hilfe und Linien-Skizze je Übung (seitlich, Hüfthöhe, 2–3 m) und der genauen Position.
- **Fragebogen kurz** (`QuestionsView`, eigene Seiten statt des Kern-Fragebogens): Alter, Ort, Trainings je Woche, Erfahrung, Schmerzen. Die Erfahrung steuert die Erklärung der KI und steht im Ergebnis.
- 4-Wochen-Technikplan als Zeitleiste: Ausgangs-Aufnahme → Korrekturen üben → Nach-Aufnahme → Fehler behoben → Block geschafft.
- Erinnerungen: täglich Korrektur üben, samstags neu prüfen.

## Datenblatt (Messlatte 3.2, Stand 16.12.2026)

> **1.0: keine Daten erfasst; ab 1.1 mit Foto-Prüfung wieder: Fotos, sonstige Nutzerinhalte (`description`,
> `user_question`) und die Felder der Tabelle unten.**
> Version 1.0 erscheint ohne KI-Foto-Prüfung (`Sources/Features.swift`, `aiPhotoCheckRelease = false`). Dann überträgt die
> App nichts: Der einzige Netzaufruf (`AnalysisClient` im Kern) hängt am Foto-Ablauf, der mit ausgeschaltetem Schalter nicht
> erreichbar ist; die Video-Prüfung läuft ganz auf dem iPhone. `Resources/PrivacyInfo.xcprivacy` meldet für 1.0 deshalb
> **keine erfassten Datenarten** (Etikett in App Store Connect: „Keine Daten erfasst“); der Eintrag zum Grund für
> `UserDefaults` (CA92.1) bleibt. **Rückdreh-Punkt für 1.1:** Schalter einschalten, in `PrivacyInfo.xcprivacy` wieder
> „Fotos oder Videos“ (`NSPrivacyCollectedDataTypePhotosorVideos`) und „Sonstige Nutzerinhalte“
> (`NSPrivacyCollectedDataTypeOtherUserContent`) eintragen, beide nicht verknüpft, kein Tracking, Zweck App-Funktion, und das
> Etikett in App Store Connect anpassen.

Die Tabelle beschreibt den Foto-Weg, gilt also **erst ab 1.1**. Gespeichert wird nur auf dem iPhone. Zur Auswertung wird nur
übertragen, was hier steht, und erst nach der Zustimmung aus dem Kern.

| Feld | Wann | An wen | Warum |
| --- | --- | --- | --- |
| 1 bis 3 Fotos (verkleinert, ohne Standort- und Kameradaten), auch das Foto vom Selbstauslöser | Foto-Weg, nach „Auswerten“ | Vermittler (Cloudflare), dann KI-Dienst (OpenAI) | Fehlerbilder erkennen |
| `exercise`, `checkpoint`, `photos` (Übung, verlangter Moment, Reihenfolge der Fotos, englische Festtexte) | dito | dito | Moment richtig einordnen |
| `experience` (Einsteiger / Fortgeschritten / Erfahren) | dito, wenn ein Plan besteht | dito | Wortwahl der Erklärung |
| `description` (freiwilliger eigener Satz) | dito, nur wenn eingegeben | dito | z. B. Gewicht, Wiederholung |
| Ein Standbild aus dem Video (entscheidender Moment) | nur nach Tippen auf „KI-Fehlerliste für dieses Standbild“ | dito | Fehlerbilder zum Video |
| `user_question` (eigene Rückfrage) mit denselben Fotos | nur wenn eine Frage gestellt wird | dito | Antwort im Feld `answer` |
| Sprache, zufällige Geräte-Kennung für die Anfragen-Grenze | dito | Vermittler | Sprache der Antwort, Missbrauchsschutz |

Datenschutz-Etikett ab 1.1 (`Resources/PrivacyInfo.xcprivacy`; für 1.0 leer, siehe oben): „Fotos oder Videos“ und „Sonstige Nutzerinhalte“
(`description`, `user_question`), beide nicht mit der Person verknüpft, kein Tracking, Zweck App-Funktion. Die zufällige
Geräte-Kennung ist nicht angegeben: Der Vermittler zählt mit ihr nur kurz für die Anfragen-Grenze und speichert sie nicht
dauerhaft (`proxy/src/index.ts`, `PER_DEVICE`); die Angabe in App Store Connect bestätigt der Inhaber.

Nie übertragen: Videos (außer dem einen Standbild oben, auch nicht vom Selbstauslöser), das durchscheinende Vergleichsfoto oder der Umriss in der Kamera, Gelenkpunkte und Winkel vom iPhone, Geburtsjahr, Schmerz-Antwort, Verlauf, frühere Fehler
(sie würden das neue Urteil färben; der Vergleich mit früher passiert auf dem iPhone). Abfang-Test am gebauten Stand:
`Tests/DataSheetTests.swift` fängt jede Anfrage ab und vergleicht Kopfzeilen und Felder mit dieser Liste (prüft den
Foto-Weg direkt am `AnalysisClient`, unabhängig vom Schalter und von `PrivacyInfo.xcprivacy`).

### Umbau 22.12.2026: was dazukam (alles nur auf dem iPhone)
- **Sperrbildschirm-Anzeige** (Live-Aktivität, `Shared/`, `Widget/SetfolioWidget.swift`, neues Ziel `SetfolioWidget`, Kennung
  `com.nielspiter.haltungscheck.widget`): Name des Trainings, Trainingszeit, Pause, nächster Satz. Kein Netz, kein Push.
- **Mitteilung zum Pausen-Ende** (`Sources/Log/RestAlert.swift`): genau eine, nur für die laufende Pause; ohne Erlaubnis sagt die App das.
- **Sicherung** (`Sources/Log/LogBackup.swift`): Trainings, Routinen, eigene Übungen, Körpermaße als JSON-Datei. Nicht enthalten:
  Technik-Aufnahmen, Einstellungen, Fragebogen. Einlesen ergänzt nur Fehlendes. Zwischenkopien liegen in `tmp/teilen` und werden beim Start gelöscht.
- **Bewegungsbogen** (`Sources/Log/MotionArc.swift`): Höhe = Wiederholungen im Verhältnis zum Ziel, Dicke = Gewicht. Er zeigt **keine** gemessene
  Bewegungstiefe. Nur die Linien im Video-Bericht ist aus der Erkennung (Hüftpunkte je Standbild).
- **Apple Health** ist nicht eingebaut und nirgends versprochen.

## Bedarfsblatt (Messlatte 3.0)

- **Wer zahlt wofür:** Menschen, die ohne Trainer üben und die KI-Fehlerliste regelmäßig (etwa wöchentlich je Übung)
  wollen. Gratis bleiben drei Foto-Auswertungen und die Video-Auswertung auf dem iPhone ohne Grenze.
- **Wie oft:** wiederkehrend, 1 bis 3 Mal pro Woche während eines 4-Wochen-Blocks (Annahme, nicht belegt).
- **Heutige Alternative und Kosten:** Handyvideo plus Spiegel (gratis), Video an ChatGPT (gratis bis 20 € im Monat),
  Trainerstunde (etwa 40 bis 80 €), FormLab (Einmalkauf etwa 3,99 $), FormCheck AI (Abo).
- **Preisform (entschieden, Niels 28.11.2026):** 7 Tage gratis, danach Abo; kein Wochenabo, kein Einmalkauf. Preis etwa
  10 % unter der Konkurrenz: FormCheck AI Monat 9,99 $, Jahr bis 39,99 $; FormCheck Bar Path Tracker Jahr 35,99 $
  (`docs/branche/03-koerper-aussehen.md`) → damals **Monat 8,99 €, Jahr 32,99 €**. **Annahme 14.12.2026 (Grundregel „Alles auf Auto“):** Die App ist jetzt ein Trainings-Tagebuch mit Leitbild Hevy (Pro 2,99–3,99 $/Monat, 23,99 $/Jahr); dieselbe Regel des Inhabers (etwa 10 % unter der Konkurrenz) ergibt **Monat 2,99 €, Jahr 21,99 €**, 7 Tage gratis bleiben. Änderbar, Frage auf der Projektseite. Preis und Datum der ersten Abbuchung zeigt die
  Bezahlseite aus dem Kern.
- **Zurückstellen, wenn:** der Freigabetest (SOLL.md) die Sperrfehler nicht vermeidet oder echte Nutzer den Foto-Weg
  gegenüber „Video an ChatGPT“ nicht als hilfreicher einstufen.

## Tabelle Zielwinkel

`Sources/Exercises.swift` (`checks`): allgemeine Richtwerte für die fotografierte Position, von uns zusammengestellt
aus gängigen Trainer-Anleitungen, **ohne geprüfte Quelle**. Stand 2026-11-28, Ablaufdatum 2027-05-31 (vorher von einer
Trainerin oder einem Trainer gegenlesen lassen). Bis dahin heißen die Bereiche in der App „etwa“ und sind nur Hinweise.

## Abgrenzung zu den Nachbar-Apps (Apple-Regel 4.3)
- **Formwerk:** wertet Körperfotos mit KI aus (Muskelgruppen, Körperfett-Spanne). Setfolio ist ein Tagebuch für Sätze, Gewicht
  und Wiederholungen, nutzt in 1.0 keine KI, macht keine Körperfotos und sagt nichts über das Aussehen.
- **Hausrunde (Laufen):** zeichnet Strecke und Zeit unterwegs auf. Setfolio nutzt keinen Standort; Laufen oder Radfahren lässt
  sich nur als Dauer in Minuten neben dem Krafttraining notieren.
- Eigen sind: Vorwert vom letzten Mal je Satz, Pausen-Uhr als Scheibe, deren Rand abläuft, Supersätze, Scheibenrechner, Steigern-Hinweis mit Grund.

## Schutz
- Ab 16 über das Geburtsjahr; die KI wertet keine Fotos aus, auf denen jemand jünger wirken könnte.
- Kein Schmerz-Rat: Frage im Fragebogen, bei „Ja“/„manchmal“ deutlicher Hinweis, erst ärztlich abklären. Erwähnt der Nutzer
  Schmerzen, setzt die KI ein Warnzeichen, die App zeigt „Bei Schmerzen: abbrechen“ und keine Übungen für die Stelle.
- Hinweis „keine medizinische Beratung“ in Ergebnis, Plan und Profil. Keine Bewertung von Körper oder Aussehen.
- Fotos nur auf dem iPhone; zur Auswertung gehen sie über den Vermittler an die KI und werden dort nicht gespeichert.

## Offene Punkte
- Name „Setfolio“: Markenprüfung (DPMA, EUIPO, USPTO), App-Store-Name und Domain vor dem Start (Inhaber; bisher nur Websuche ohne Treffer).
- Altersfreigabe in App Store Connect: 12+ oder höher (Fitness-Inhalte), Mindestalter in der App 16.
- Datenschutzseite: Name und Anschrift eintragen (`docs/haltungscheck/privacy.html`), Support-Adresse in `support.html`.
- Die Zielbereiche sind allgemeine Richtwerte; vor dem Start einmal von einer Trainerin oder einem Trainer gegenlesen lassen.

Soll-Konzept und Punktzahl: `SOLL.md`.

## Wünsche an den Kern
- Erledigt 24.12.2026: Kern-Texte folgen der Sprachwahl sofort (`CoreText.apply`, `AppLanguage.applyToCore`).
- `settings.privacy.*`, `settings.delete.message` und die Zustimmungs-Zeilen für Apps ohne KI-Dienst: eigene Fassung im Kern
  statt Überschreiben je App (`AppRecipe.kernTexts`).
- Gratis-Zähler je Übung (`AccessGate` mit Schlüssel), damit die erste Auswertung jeder Übung gratis ist.
- Haken im Foto-Ablauf vor dem Senden (`ScanFlowConfig.precheck`), damit das iPhone die Person erst selbst erkennt und
  bei fehlender Erkennung ohne Übertragung absagt.
- `ScanFlowView` mit vorgegebenen Bildern starten (ohne Kamera, aber mit Zustimmung, Gratis-Zähler und Bezahlseite):
  dann kann das Standbild aus der Video-Auswertung direkt die KI-Fehlerliste bekommen.
- Zustimmung vor der ersten KI-Auswertung (Messlatte A21) kommt aus dem Kern (seit Kern-Runde 1, 5af485a); Haltungscheck baut sie nicht selbst.
- Schritt vor der Kamera (`ScanFlowConfig` mit eigener Vorab-Ansicht): Haltungscheck löst die Übungswahl mit einem eigenen Blatt.
- `context`-Funktion mit Zugriff auf die Fotos: dann könnten die auf dem iPhone gemessenen Winkel schon an die KI gehen.
