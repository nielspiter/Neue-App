# Leichtraum

**Zweck:** Zimmer, Schrank oder Ecke fotografieren und einen ruhigen Ausmist-Plan bekommen: Zonen, für jedes Ding
eine Hilfsfrage und vier Stapel (behalten, verkaufen, spenden, weg), entscheiden tut der Mensch, und kleine
Aufgaben mit Uhr, Zone für Zone. Am Ende zeigt ein Nachher-Foto, was sich verändert hat.

**Zielgruppe:** Menschen, die sich zu Hause zu voll fühlen, vor einem Umzug stehen oder einfach mehr Ruhe wollen,
aber keine Zeit für ein ganzes Ausmist-Wochenende haben.

| Was | Wert |
|---|---|
| Anzeigename | Leichtraum |
| Bundle-ID | `com.nielspiter.leichtraum` |
| Proxy-ID | `declutter` (`proxy/src/recipes/declutter.ts`) |
| Abos | `leichtraum.premium.yearly` (26,99 €, 10 % unter Clean AI mit 29,99 € im Jahr, der stärksten Foto-Ausmist-App; 7 Tage gratis), `leichtraum.premium.monthly` (5,99 €, unter „Zimmer aufräumen“ mit 6,99 €). Kein Wochenabo, kein Einmalkauf (Entscheidung Niels, 2026-11-28). Quelle: `docs/branche/funktionen/Leichtraum.md`, Stand 2026-11-28, prüfen bis 2027-05-28. |
| Gratis | 3 Raum-Analysen; Nachher-Fotos zählen nicht mit |
| Aufbau | Menü als schwebende Pille, Fragebogen mit Abschnitten, Zeilen, mittig; Fragen → Plan → App; Bezahlseite „Spotlight“; Analyse als Liste zum Abhaken; kein Kamerarahmen; Fahrplan als Stufen; gefüllte Karten, eckige einfarbige Knöpfe, schlichter Hintergrund, runde fette Schrift |
| Farben | Malve `#9A4F7A`, Pfirsich `#E9A178` |

## Eigener Nutzen
- Raum in 2 bis 5 Zonen mit Namen aus dem Foto; immer ist genau eine Zone „Jetzt dran“.
- Kleine Aufgaben mit Zeitspanne und Grund („weil diese Fläche am schnellsten frei wird“), die erste ist die leichteste.
  Aufgaben lassen sich streichen und selbst hinzufügen, Zonen umbenennen.
- Je sichtbarem Ding eine Hilfsfrage und ein Vorschlag; der Mensch entscheidet über vier Stapel mit Zähler.
  „Das bleibt“ merkt sich die App für die nächsten Fotos. Kein Geldbetrag, höchstens „könnte sich lohnen, genauer ansehen“.
- Ehrlich: „nicht sicher erkannt“ je Ding, Hinweis, wenn geschlossene Schränke nicht zu sehen sind; schlechte Fotos werden mit Tipp abgelehnt und zählen nicht.
- Blöcke mit Uhr, Schritten zum Abhaken und Erinnerung; Serie mit erlaubtem Pausentag, nie beschämend.
- Vorher/Nachher mit Schieberegler und den Veränderungen in Worten; Abschluss-Bildschirm je fertigem Raum.
- Liste der Stapel zum Teilen (z. B. für die Spenden-Abgabe), immer frei.

## Abgrenzung
- Zu Wiederwert und Verkaufsklar: dort steht der Verkauf im Mittelpunkt (Preis, Marktplätze, Inserat). Hier geht es
  um Ordnung und Gewohnheit; Verkaufen ist nur einer von vier Stapeln, ohne Preis und ohne Marktplatz.

## Besonderheiten
- Kein Mindestalter. Die KI beschreibt und bewertet keine Personen und gibt dem Raum keine Note.
- Fragebogen: Begrüßung, Warum, Zeit am Tag (5, 15 oder 30 Minuten). Mehr nicht.
- Vor dem ersten Foto die Zustimmungs-Seite des Kerns, mit eigenem Satz „bitte keine Personen oder Unterlagen“.
- Ansichten: Heute (nächster Block, Wochen-Leiste), Räume (Blöcke und Kisten je Raum), Erfolge (Losgelassen,
  Ausmist-Reise, Vorher/Nachher-Galerie, Abzeichen), Profil.

## Offene Punkte
- Name, Anschrift und Support-E-Mail in `docs/leichtraum/privacy.html` und `support.html` (Niels).
- Markenprüfung des Namens (Niels).

## Wünsche an den Kern
- Analyse, die keine Gratis-Analyse verbraucht, auch wenn alle aufgebraucht sind (für Nachher-Fotos). Heute zählt
  das Nachher-Foto zwar nicht, wird aber ohne Abo gesperrt, sobald die Gratis-Analysen aufgebraucht sind.
- Kamerarahmen „wie beim letzten Foto“ (halbdurchsichtiges Vorher-Foto als Hilfe für dieselbe Perspektive).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden, erst nach der Zustimmung und nur beim Tippen auf
„Auswerten“, über den Vermittler (Cloudflare Worker, speichert nichts) an den KI-Dienst (OpenAI) geschickt:

| Feld | Wann | Inhalt |
| --- | --- | --- |
| Foto | jede Auswertung | verkleinertes JPEG, ohne Ortsangaben |
| Beschreibung | nur wenn eingetippt | freier Text zum Raum |
| `session_minutes` | jede Auswertung | gewählte Blocklänge (5, 15 oder 30) |
| `goal` | wenn im Fragebogen gewählt | Ziel (space, calm, moving, time, guests) |
| `always_keep` | wenn vorhanden | Namen von Dingen, die der Mensch gegen den Vorschlag behalten hat (höchstens 30) |
| `phase`, `space_name`, `before_summary` | nur beim Nachher-Foto | „after“, Raumname, kurze Beschreibung vom Vorher-Foto |

Nicht gesendet: Stapel-Entscheidungen, Serie, Zeiten, Erinnerungen, Fotos anderer Räume. Urteilsfärbende Angaben gibt
es nicht; `always_keep` lenkt nur die Vorschläge Richtung „behalten“. Noch am gebauten Stand zu prüfen (A17 bis dahin
„teilweise“): kein Aufruf vor der Zustimmung, keiner nach Ablehnung, keine Fotos in Fehlerprotokollen des Vermittlers.
