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
| Gratis | 3 Raum-Analysen; Nachher-Fotos zählen nicht mit und gehen auch, wenn die drei verbraucht sind |
| Aufbau | Feste Leiste mit eigenen Zeichen; eigene erste Seite, zwei Fragen, Ablauf, App; eigene Bezahlseite (`LeichtPaywall`); Analyse und Zustimmung ruhig mit Haarlinien; kein Kamerarahmen. Gestaltung: `LEITBILD.md` |
| Farben | Weiß und Tinte `#14151A`, Zitronengelb `#F6EE2B` nur für den Hauptknopf |

## Eigener Nutzen
- Raum in 2 bis 5 Zonen mit Namen aus dem Foto; geschaffte Zonen verschwinden aus dem Foto, bis nichts mehr übrig ist.
  Die Lage der Zonen (`left`, `top`, `width`, `height` in Prozent) liefert der Vermittler ab Fassung 2; ohne sie bleibt das ganze Foto stehen.
- Kleine Aufgaben mit Zeitspanne und Grund („weil diese Fläche am schnellsten frei wird“), die erste ist die leichteste.
  Aufgaben lassen sich streichen und selbst hinzufügen, Zonen umbenennen.
- Je sichtbarem Ding eine Hilfsfrage und ein Vorschlag; der Mensch entscheidet, ein Ding je Seite, vier Stapel, zurücknehmbar.
  „Das bleibt“ merkt sich die App für die nächsten Fotos. Kein Geldbetrag, höchstens „könnte etwas wert sein“.
- Ehrlich: „nicht sicher erkannt“ je Ding, Hinweis, wenn geschlossene Schränke nicht zu sehen sind; schlechte Fotos werden mit Tipp abgelehnt und zählen nicht.
- Blöcke mit Uhr, Schritten zum Abhaken und Erinnerung; ist die Zeit um, fragt die App, ob die Aufgabe geschafft ist; Serie mit erlaubtem Pausentag, nie beschämend.
- Vorher/Nachher mit Schieberegler und den Veränderungen in Worten; Abschluss-Bildschirm je fertigem Raum.
- Liste der Stapel je Raum und Liste aller losgelassenen Dinge zum Teilen, immer frei.

## Abgrenzung
- Zu Wiederwert und Verkaufsklar: dort steht der Verkauf im Mittelpunkt (Preis, Marktplätze, Inserat). Hier geht es
  um Ordnung und Gewohnheit; Verkaufen ist nur einer von vier Stapeln, ohne Preis und ohne Marktplatz.

## Besonderheiten
- Kein Mindestalter. Die KI beschreibt und bewertet keine Personen und gibt dem Raum keine Note.
- Fragebogen: Begrüßung, Warum, Zeit pro Block (5, 15 oder 60 Minuten). Mehr nicht.
- Vor dem ersten Foto die Zustimmungs-Seite des Kerns, mit eigenem Satz „bitte keine Personen oder Unterlagen“.
- Ansichten: Heute (Foto mit leeren Fächern, nächste Aufgabe, eine Zeit auf dem Knopf), Räume (Fotos, „Noch offen“), Losgelassen (Dinge mit
  Bild je Ziel, Verlauf, Schritte und Abzeichen), Ich (Warum, Zeit pro Block, Erinnerung, Premium; Zustimmung und Löschen unter
  „Datenschutz und Hilfe“).

## Fotos vor dem Store
Alle Beispielbilder sind gerechnet und als „Beispiel“ beschriftet (`BILDNACHWEISE.md`). Für die Store-Seite werden echte Aufnahmen gebraucht:
- ein voller Kleiderschrank, gerade von vorn, Türen offen, und derselbe Schrank danach von derselben Stelle,
- ein voller Schreibtisch und derselbe danach.

Im ganzen Projekt gibt es kein lizenziertes echtes Schrankfoto (geprüft 2026-12-25). Es fehlen also vier Aufnahmen, je Hochformat etwa 4:5,
Tageslicht, gleicher Standpunkt, ohne Personen, Marken und Unterlagen; der Schrank wirklich unordentlich (schiefe Bügel, kippende Stapel,
Sachen am Boden), die Tür höchstens ein Zehntel der Breite. Danach die Lagen in `DemoPlan` und `DemoDesk` (je DE und EN) neu messen.

## Offene Punkte
- Vermittler `declutter` Fassung 2 veröffentlichen und die Lage der Zonen an 20 echten Fotos prüfen.
- Name, Anschrift und Support-E-Mail in `docs/leichtraum/privacy.html` und `support.html` (Niels).
- Markenprüfung des Namens (Niels).

## Wünsche an den Kern
- Kamerarahmen „wie beim letzten Foto“ (halbdurchsichtiges Vorher-Foto als Hilfe für dieselbe Perspektive).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden, erst nach der Zustimmung und nur beim Tippen auf
„Auswerten“, über den Vermittler (Cloudflare Worker, speichert nichts) an den KI-Dienst (OpenAI) geschickt:

| Feld | Wann | Inhalt |
| --- | --- | --- |
| Foto | jede Auswertung | verkleinertes JPEG, ohne Ortsangaben |
| Beschreibung | nur wenn eingetippt | freier Text zum Raum |
| `session_minutes` | jede Auswertung | gewählte Blocklänge (5, 15 oder 60) |
| `goal` | wenn im Fragebogen gewählt | Ziel (space, calm, moving, time, guests) |
| `always_keep` | wenn vorhanden | Namen von Dingen, die der Mensch gegen den Vorschlag behalten hat (höchstens 30) |
| `phase`, `space_name`, `before_summary` | nur beim Nachher-Foto | „after“, Raumname, kurze Beschreibung vom Vorher-Foto |

Nicht gesendet: Stapel-Entscheidungen, Serie, Zeiten, Erinnerungen, Fotos anderer Räume. Urteilsfärbende Angaben gibt
es nicht; `always_keep` lenkt nur die Vorschläge Richtung „behalten“. Noch am gebauten Stand zu prüfen (A17 bis dahin
„teilweise“): kein Aufruf vor der Zustimmung, keiner nach Ablehnung, keine Fotos in Fehlerprotokollen des Vermittlers.
