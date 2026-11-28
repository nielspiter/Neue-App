# Haltungscheck (Arbeitsname)

**Zweck:** Foto der Übungsposition von der Seite → Technik-Check: Gelenkwinkel mit Zielbereich, Fehlerliste mit
Merksatz und Korrektur-Übung, Fortschritt je Übung.

**Zielgruppe:** Menschen ab 16, die zu Hause oder im Studio trainieren und wissen wollen, ob ihre Technik sauber ist
(Kniebeuge, Kreuzheben, Liegestütz, Unterarmstütz, Ausfallschritt, Schulterdrücken).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.haltungscheck` |
| Proxy-ID | `exercise` (`proxy/src/recipes/exercise.ts`) |
| Abos | `haltungscheck.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `haltungscheck.premium.monthly` (7,99 €) (kein Wochen-Abo, Messlatte A4) |
| Gratis | 3 Technik-Checks mit KI-Fehlerliste; Video-Auswertung auf dem iPhone immer gratis |
| Aufbau | Zeile „Haltungscheck“ aus `docs/VARIANTEN.md`: schwebende Menüleiste, Fortschritt in Abschnitten, Kacheln, linksbündig, Plan dann Hauptbereich (keine Bezahlseite vor dem ersten Ergebnis, Messlatte A1), Bezahlseite „Spotlight“, Analyse mit Ringen, Ecken-Rahmen, Fahrplan als Zeitleiste, Karten mit Schatten, Kapsel-Knöpfe einfarbig, gruppierter Hintergrund, Schrift normal/fett |
| Farben | Fuchsia `#C026D3`, Violett `#6D28D9` |
| Symbol | Linien-Figur in der Kniebeuge mit Winkel-Bogen am Knie |

## Eigener Nutzen
- **Gelenkwinkel echt gemessen:** Das iPhone erkennt Schulter, Ellbogen, Handgelenk, Hüfte, Knie und Knöchel selbst
  (Apple-Bilderkennung, bleibt auf dem Gerät) und rechnet die Winkel aus. Das Ergebnis zeigt das Foto mit Skelett und
  Winkeln, je Winkel einen Zielbereich (grün/orange/rot). Bei Fotos von vorn oder wenn nichts erkannt wird, schätzt die KI,
  und die App schreibt dazu „geschätzt“.
- **Zielbereiche je Übung** für die fotografierte Position (z. B. tiefster Punkt der Kniebeuge), in der App hinterlegt.
- **Fehlerliste mit Korrektur:** bis zu vier Fehler, nach Wichtigkeit, je mit Grund, Merksatz und einer Übung zum Korrigieren.
  Ein großer Merksatz „Für deinen nächsten Satz“.
- **Korrekturen-Bereich:** offene Fehler aller Übungen, „Heute geübt“ abhaken, Wochenziel, behobene Fehler
  (verschwinden in der neuen Aufnahme).
- **Fortschritt je Übung:** Punkte-Verlauf als Kurve, Bestwert, Veränderung seit Start, häufigste Fehler, alle Aufnahmen.
- **Aus Video prüfen:** kurzes Video aus der Mediathek; das iPhone wertet bis zu 80 Standbilder aus, findet die
  entscheidende Position (z. B. tiefster Punkt), misst die Winkel über die ganze Bewegung und zählt Wiederholungen.
  Das Video verlässt das iPhone nie. Immer gratis. Die KI-Fehlerliste braucht weiterhin ein Foto.
- **Zwei Positionen beim Foto:** entscheidende Position, optional Startposition und Blick von vorn.
- **Vorher/Nachher** je Übung nebeneinander mit gespeichertem Skelett.
- **Übung wählen vor der Kamera** mit Aufbau-Hilfe (seitlich, Hüfthöhe, 2–3 m) und der genauen Position, die fotografiert wird.
- 4-Wochen-Technikplan als Zeitleiste: Ausgangs-Aufnahme → Korrekturen üben → Nach-Aufnahme → Fehler behoben → Block geschafft.
- Erinnerungen: täglich Korrektur üben, samstags neu prüfen.

## Abgrenzung zu Formwerk
Formwerk bewertet den Körperbau (Muskelgruppen, Körperfett-Spanne). Haltungscheck bewertet nur die Bewegung
(Winkel, Ausführung) und sagt nichts über den Körper.

## Schutz
- Ab 16 über das Geburtsjahr; die KI wertet keine Fotos aus, auf denen jemand jünger wirken könnte.
- Kein Schmerz-Rat: Frage im Fragebogen, bei „Ja“/„manchmal“ deutlicher Hinweis, erst ärztlich abklären. Erwähnt der Nutzer
  Schmerzen, setzt die KI ein Warnzeichen, die App zeigt „Bei Schmerzen: abbrechen“ und keine Übungen für die Stelle.
- Hinweis „keine medizinische Beratung“ in Ergebnis, Plan und Profil. Keine Bewertung von Körper oder Aussehen.
- Fotos nur auf dem iPhone; zur Auswertung gehen sie über den Vermittler an die KI und werden dort nicht gespeichert.

## Offene Punkte
- Name „Haltungscheck“ ist ein Arbeitsname (Markenrecherche vor dem Start).
- Altersfreigabe in App Store Connect: 12+ oder höher (Fitness-Inhalte), Mindestalter in der App 16.
- Datenschutzseite: Name und Anschrift eintragen (`docs/haltungscheck/privacy.html`), Support-Adresse in `support.html`.
- Die Zielbereiche sind allgemeine Richtwerte; vor dem Start einmal von einer Trainerin oder einem Trainer gegenlesen lassen.

Soll-Konzept und Punktzahl: `SOLL.md`.

## Wünsche an den Kern
- `ScanFlowView` mit vorgegebenen Bildern starten (ohne Kamera, aber mit Zustimmung, Gratis-Zähler und Bezahlseite):
  dann kann das Standbild aus der Video-Auswertung direkt die KI-Fehlerliste bekommen.
- Zustimmung vor der ersten KI-Auswertung (Messlatte A21) kommt aus dem Kern; Haltungscheck baut sie nicht selbst.
- Schritt vor der Kamera (`ScanFlowConfig` mit eigener Vorab-Ansicht): Haltungscheck löst die Übungswahl mit einem eigenen Blatt.
- `context`-Funktion mit Zugriff auf die Fotos: dann könnten die auf dem iPhone gemessenen Winkel schon an die KI gehen.
