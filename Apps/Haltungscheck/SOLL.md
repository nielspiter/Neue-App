# Soll-Konzept: Haltungscheck

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: **82 von 100** (vorläufig, am Code bewertet; Bildschirmfotos und
Rundgang-Roboter stehen aus; 3 Sperrpunkte nicht voll erfüllt: A3, A19, A21)

Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Haltungscheck“ (US- und CA-Store, sehr wenige
Nutzerstimmen). Konzeptfrage B3.5 (Foto gegen Video) mit dem Strang „Apps zum Branchenführer optimieren“ abgestimmt:
Foto bleibt der schnelle Weg, dazu „Aus Video“ mit Auswertung nur auf dem iPhone.

## 1. Für wen und wofür (ein Satz)

Für Menschen ab 16, die zu Hause oder im Studio trainieren und mit einem Foto oder kurzen Video sehen wollen, ob ihre
Technik bei Kniebeuge, Kreuzheben, Liegestütz, Unterarmstütz, Ausfallschritt und Schulterdrücken sauber ist, mit
gemessenen Gelenkwinkeln, benannten Fehlern und einer Übung zum Korrigieren.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| FormCheck AI (4,8 Sterne, 114 Bewertungen) | Video hochladen, Note, Sicherheitswarnungen; klares Angebot | Harte Bezahlschranke, nur vier Langhantel-Übungen, Videos gehen hoch |
| FormLab (sehr neu) | Live-Kamera, benannte Fehlerbilder, nichts wird hochgeladen, Einmalkauf | Fast nur Kniebeuge, Werbung in der Gratis-Version |
| FormCheck Bar Path Tracker (4,2 Sterne, 5 Bewertungen) | Winkel, Hantelweg, eigene Übungen | „Hakelig“, erkennt die Person oft nicht, kaum lesbare Winkel |

Größte Lücke: Niemand bietet Liegestütz und Unterarmstütz sauber an, und keiner verbindet Messung auf dem Gerät
(Video bleibt privat) mit einer verständlichen Fehlerliste samt Merksatz und Korrektur-Übung.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Genaue Aufnahme-Anleitung je Übung: Moment, Seite, Abstand, ganze Person | Übungswahl vor der Kamera zeigt Aufbau-Hilfe und die genaue Position | **erfüllt.** `Views/RootView.swift` (`ExercisePickerSheet`, `SetupGuide`), Tipps je Übung in `Recipe.swift`, Frage „So gelingt das Foto“ |
| P2 | Benannte Fehlerbilder statt nur Note | Ergebnis zeigt Fehler mit Titel, Grund, Merksatz, Übung | **erfüllt.** `FaultCard`, Fehler-Kennungen im Rezept `proxy/src/recipes/exercise.ts` |
| P3 | Ehrliche Ablehnung, wenn nicht auswertbar | Testfoto mit abgeschnittenem Körper wird abgelehnt und zählt nicht | **erfüllt am Code.** Acht Ablehnungsgründe im Rezept; Video mit zu wenig erkannten Bildern wird mit Tipp abgelehnt (`VideoReportView`) |
| P4 | Verlauf je Übung | Verlauf zeigt Kurve, Bestwert, Vorher/Nachher | **erfüllt.** `ProgressScreen.swift` (`ExerciseDetailView` mit Vergleich nebeneinander) |
| P5 | Sicherheitshinweis: ersetzt keinen Trainer, bei Schmerzen aufhören | Ergebnis, Plan, Profil | **erfüllt.** Schmerz-Frage im Fragebogen, `PainCard`, KI setzt `pain_flag` und gibt dann keine Übungen |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Gelenkwinkel auf dem iPhone gemessen, Skelett und Winkel direkt auf dem Foto, „gemessen“ und „geschätzt“ getrennt | Ergebnis-Foto zeigt Skelett, Winkel mit Zielbereich und Herkunft | **erfüllt am Code.** `Pose.swift` (Apple-Bilderkennung), `PoseOverlayImage`, `AngleRow` |
| V2 | „Aus Video“: tiefster Punkt automatisch gefunden, Winkel über die ganze Bewegung, Wiederholungen gezählt; Video bleibt auf dem iPhone, gratis | Video aus der Mediathek wählen, Bericht erscheint ohne Netz | **gebaut, ungetestet.** `Video.swift`, `Views/VideoReportView.swift` |
| V3 | Liegestütz und Unterarmstütz mit Zielwinkeln (Konkurrenz hat sie kaum); Körperlinie im Video über die ganze Haltezeit geprüft | Übungswahl, Video-Bericht Unterarmstütz | **erfüllt am Code.** `Exercises.swift`, `MotionRules.findings` |
| V4 | Zwei Positionen als ehrlicher Video-Ersatz beim Foto (entscheidende Position plus Startposition, optional von vorn) | Kamera bietet Zusatzfotos an | **erfüllt am Code.** `Recipe.swift` (`extraShots`) |
| V5 | Kein Wochen-Abo, fairer Jahrespreis | Bezahlseite | **erfüllt.** Nur Jahr und Monat (`Recipe.swift`) |

## 5. Vermeiden

„Erfüllt“ heißt: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | So tun, als würde ein Foto die ganze Bewegung beurteilen | Hinweistext im Ergebnis, Rezept | **erfüllt.** „Eine Position zeigt nicht die ganze Bewegung“; Rezept verbietet Aussagen zu nicht gezeigten Teilen |
| F2 | Scheingenaue Winkel („87,3 Grad“) | Winkel nur ganze Grad, Zielbereich „etwa“ | **erfüllt.** Gerundet, „Zielbereich etwa …“ |
| F3 | Bewertung trotz schlechter Erkennung | Fällt die Erkennung auf dem iPhone aus, steht es dabei | **teilweise.** Hinweis „nicht sicher erkannt, Winkel geschätzt“; die KI-Fehlerliste kommt dann trotzdem (KI lehnt nur ab, wenn sie selbst nichts erkennt) |
| F4 | Heilversprechen, Aussagen zu Verletzungen | Texte, Rezept | **erfüllt.** Kein Schmerz-Rat, Hinweis auf Arzt oder Physiotherapie |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **27,6** (29 von 42). Erfüllt: A1 (3 Gratis-Checks, Plan ohne Bezahlseite, Video
  immer gratis), A4, A5, A8, A10, A12, A13, A14, A15, A16, A20. Teilweise: A3, A6, A7, A9, A11, A17, A18. Offen: A2 (Preis
  vor der Bezahlseite), A19 (CI und Rundgang stehen aus), A21 (Zustimmung vor der ersten Auswertung kommt aus dem Kern).
- Nische B3 (20 Punkte): **18** (9 von 10). Schablone nur als Aufbau-Hilfe und Ecken-Rahmen, kein Umriss im Kamerabild (teilweise).
- Eigenes Soll (40 Punkte): **37,1** (26 von 28).
- Offene Sperrpunkte: A3 (Foto der Bezahlseite fehlt), A19, A21.

## 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 1 | 2026-11-28 | 82 (vorläufig) | Erste Fassung mit Messung auf dem Gerät, Video-Auswertung, Vorher/Nachher, ohne Bezahlseite vor dem ersten Ergebnis, ohne Wochen-Abo |
