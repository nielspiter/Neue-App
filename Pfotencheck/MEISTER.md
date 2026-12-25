# Pfotencheck: Meisterentwurf „Zeig es an deinem Tier“
Bilder `bilder/01…11`, `tafel.png`. Neu rechnen: `cd quelle && node seiten.js && cd .. && node quelle/shot.js entwurf.html bilder`, messen `node quelle/messen.js`. Daten: `daten.md`. Inter steht für SF Pro. Bauanleitung: `BAUPLAN.md`.

## Leitidee
Nur diese App beantwortet: **Welche Stelle an meinem Tier, und wie schnell zum Tierarzt?** Deshalb steht das eigene, echte Tier freigestellt auf jeder Seite, und ein **Ring** liegt auf der Stelle. Die Bewegung ist immer dieselbe: ganzes Tier, Gesicht, Stelle ganz groß. Der gezeichnete Hund (Hauptfehler der Blindnote) entfällt überall.

## Satz und große Stelle
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 Einstieg | Ist das schlimm? Zeig die Stelle, du erfährst wie schnell. | Hund mit aufgezogener Stelle |
| 02 Start | Heute das Kontrollfoto, die Lefze muss bald zum Tierarzt. | Bellos Kopf |
| 03 Wo ist es? | Wort oder Stelle am Tier antippen. | Hund mit Wörtern an Linien |
| 04 Ergebnis | In den nächsten Tagen zum Tierarzt. | die Stelle als 324er Kreis |
| 05 Akte | Was war wo, was ist offen. | Hund mit den Fotos seiner Stellen |
| 06 Bezahlseite | Zu jedem Foto: wie schnell zum Tierarzt. | zwei echte Beispiele |
| 07, 07b größte Schrift | wie 02, rollbar | Satz |
| 08 | 02 dunkel | wie 02 |
| 09 Profil | Deine Tiere, deine Praxis, Erinnerungen. | zwei Tiergesichter |
| 10 Notfall | Jetzt anrufen. | roter Knopf |
| 11 ohne Foto | Einmal Bello fotografieren. | leerer Kreis |

## Zeichen (überall gleich)
- **Ring = Stelle.** Ringfarbe = Dringlichkeit, das Wort steht immer dabei. Grau = erledigt. Blau = gerade gewählt. Runder Fotoausschnitt mit Ring = Foto dieser Stelle.
- **Linie = gehört zusammen** (Wort, Foto und Stelle).
- Blau = handeln, Rot = nur Notfall. Der Kreis ohne Ring ist ein Tiergesicht.

## Farben hell / dunkel
Seite FFFFFF / 0B1016 · Fläche F1F5F9 / 18212C · Schrift 10233A / EEF3F9 · Nebentext 56677C / A3B1C1 · Linie E1E8F0 / 24303D · Aktion 1467C8 / 7DB8FF · Notfall CC2B2B / FF8A83 · Ringe: sofort CC2B2B, heute E0620D, nächste Tage E39A00, beobachten 1E9E57, erledigt 8796A8. Feld hinter dem Tier im Dunkeln: Lichtkreis 5B6E84 → 2A3746 → 1B2530, sonst verschwindet dunkles Fell.
Kein Eintrag für Pfotencheck in STILREGISTER.md gefunden; Blau aus APP.md behalten.

## Verworfen
Fassung B (Foto randlos oben, weißes Blatt darunter, `varianten/`): freundlich, aber wie jede Foto-App; Statusleiste schlecht lesbar, Stelle winzig. Leine als Zeitmaß: müsste man lernen und passt nicht zu Katze oder Vogel.

## Fehler aus note.md
- Hund plump: ersetzt durch das eigene Foto.
- „4 Stellen“, zu sehen 3: Figur ist keine Stelle mehr, eigene Zeile. `HistoryView.summary` zählt nur Gruppen mit Punkt.
- „Ohr rechts“ zeigt links: Seite kommt aus der Erkennung am Foto (aus Sicht des Tiers) und bestimmt den Punkt. Bello schaut uns an, sein rechtes Ohr ist im Bild links.
- Keine Entwarnung: „Schmerz zeigt ein Foto nicht“ und „Sofort zum Tierarzt, wenn“ stehen ohne Rollen auf 04; der offene Tierarzt-Rat steht auch beim Kontrollfoto auf 02.

## Bewegung
02 nach 03: Tier schrumpft vom Kopf auf ganz. 03: Ring springt zur Stelle, Linie wächst 0,25 s. 04: der kleine Ring wächst in 0,45 s zum großen Kreis. 05: Linien wachsen von den Fotos zum Tier, je 0,08 s versetzt. „Bewegung reduzieren“: nur einblenden.

## Gebrauchte Fotos
1. **Gut belichtete Nahaufnahme einer geröteten Hautstelle** (Hund, kurzes Fell, mindestens 1600 px, frei nutzbar). Heute dient ein 205-px-Ausschnitt der Lefze aus `demo-hund.jpg`, für das Bild aufgehellt; auf 04 sichtbar weich. Ob die Lefze wirklich krank ist, weiß niemand: nur als Beispiel verwenden.
2. Ein Hund ohne lesbare Marke, ganzer Körper, größer als 731 × 960 px (die Marke zeigt „DC Dog Tag“).
3. Katze im Ganzen; das vorhandene Foto zeigt nur den Kopf und lässt sich nicht sauber freistellen.

## Noch schwach
Nahaufnahme weich; Eignung mit fremden Tierfotos ungeprüft (schwarzes Fell, Käfig, zwei Tiere); 01, 03, 05 und 10 zeigen dieselbe Haltung.
