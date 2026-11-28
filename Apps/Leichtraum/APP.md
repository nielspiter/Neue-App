# Leichtraum

**Zweck:** Zimmer, Schrank oder Ecke fotografieren und einen ruhigen Ausmist-Plan bekommen: Zonen, für jedes Ding
eine von vier Kisten (behalten, verkaufen, spenden, weg) und kurze Blöcke mit Uhr. Am Ende zeigt ein Nachher-Foto,
wie viel leichter der Raum geworden ist.

**Zielgruppe:** Menschen, die sich zu Hause zu voll fühlen, vor einem Umzug stehen oder einfach mehr Ruhe wollen,
aber keine Zeit für ein ganzes Ausmist-Wochenende haben.

| Was | Wert |
|---|---|
| Anzeigename | Leichtraum |
| Bundle-ID | `com.nielspiter.leichtraum` |
| Proxy-ID | `declutter` (`proxy/src/recipes/declutter.ts`) |
| Abos | `leichtraum.premium.yearly` (Vorschlag 24,99 €, 3 Tage gratis), `leichtraum.premium.monthly` (5,99 €), `leichtraum.premium.weekly` (2,49 €) |
| Gratis | 3 Raum-Analysen; Nachher-Fotos zählen nicht mit |
| Aufbau | Menü als schwebende Pille, Fragebogen mit Abschnitten, Zeilen, mittig; Fragen → Plan → App; Bezahlseite „Spotlight“; Analyse als Liste zum Abhaken; kein Kamerarahmen; Fahrplan als Stufen; gefüllte Karten, eckige einfarbige Knöpfe, schlichter Hintergrund, runde fette Schrift |
| Farben | Malve `#9A4F7A`, Pfirsich `#E9A178` |

## Eigener Nutzen
- Raum in 2 bis 5 Zonen, jede mit eigener „Leichtigkeit“ (0 bis 100).
- Für jedes Ding eine Kiste mit Begründung (wo es hingehört, warum es gehen darf). Jede Kiste lässt sich ändern.
- Erinnerungsstücke entscheidet nie die KI: sie bleiben, mit Vorschlag Erinnerungskiste.
- Plan in kurzen Blöcken (5, 15 oder 30 Minuten) mit Uhr, Schritten zum Abhaken und Erinnerung, wenn die Zeit um ist.
- Serie über die Tage, Wochen-Leiste auf der Startseite, tägliche Erinnerung.
- Vorher/Nachher mit Schieberegler und Punkten (z. B. „von 38 auf 81“).
- Verkaufen nur als Nebenweg: grobe Wertspanne für gut erhaltene Dinge, als Schätzung gekennzeichnet.

## Abgrenzung
- Zu Wiederwert und Verkaufsklar: dort steht der Verkauf im Mittelpunkt (Preis, Marktplätze, Inserat). Hier geht es
  um Ordnung und Gewohnheit; Verkaufen ist nur eine von vier Kisten ohne Marktplatz-Vergleich.

## Besonderheiten
- Kein Mindestalter. Die KI beschreibt und bewertet keine Personen.
- Ansichten: Heute (nächster Block, Wochen-Leiste), Räume (Blöcke und Kisten je Raum), Erfolge (Losgelassen,
  Ausmist-Reise, Vorher/Nachher-Galerie, Abzeichen), Profil.

## Offene Punkte
- Name, Anschrift und Support-E-Mail in `docs/leichtraum/privacy.html` und `support.html` (Niels).
- Markenprüfung des Namens (Niels).

## Wünsche an den Kern
- Analyse, die keine Gratis-Analyse verbraucht, auch wenn alle aufgebraucht sind (für Nachher-Fotos). Heute zählt
  das Nachher-Foto zwar nicht, wird aber ohne Abo gesperrt, sobald die Gratis-Analysen aufgebraucht sind.
- Kamerarahmen „wie beim letzten Foto“ (halbdurchsichtiges Vorher-Foto als Hilfe für dieselbe Perspektive).
