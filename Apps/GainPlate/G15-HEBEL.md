# G-15-Hebel: Rückfrage, Größenbezug, kleine Portionen

Für den Test-Faden (Teller-Satz, Freigaberegel G-15). Jeder Hebel ist ein eigener Commit, damit er einzeln gemessen
werden kann. Die Spannen-Faktoren (`MealEstimate.factors` / `proteinFactors`) sind **unverändert**; neu ist nur, welche
Stufe gilt und die Mindestbreite.

| Hebel | Commit | Rezept-Fassung (`meta.recipe`) | Was sich ändert |
|---|---|---|---|
| 1 Portions-Check, eine Frage je Teller | `1107145e` | `gainplate@2` | Felder `household_measure`, `main_uncertainty`; Stufe „mittel“ erst nach Antwort |
| 2 Größenbezug | `ca6531d3` | `gainplate@3` | Feld `size_anchor`; ohne Bezug nie „high“ |
| 3 Kleine Portionen | `cdb9e8f7` | `gainplate@4` | Zählen im Prompt; Mindestbreite ±60 kcal / ±5 g |
| 4 „niedrig“ mit Frage | `64397286` | `gainplate@4` (nur App) | Kleine Teller ohne KI-Frage bekommen die Portionsfrage |

## Neue JSON-Felder (alle Pflicht im strengen Schema, in der App optional gelesen)

- `items[].household_measure` (string): angenommene Menge in Alltagsworten, ohne Gramm/kcal, z. B. „ca. 1 Tasse gekocht“,
  „etwa handtellergroß“, „8 Mandeln“. `finalize` setzt fehlend auf `""`.
- `main_uncertainty` (string): genau `"portion"`, `"fat"` oder `"none"`. `finalize`: kein Essen → `"none"`;
  `confidence == "high"` → `"none"`; anderer Wert → Feld entfernt (App behandelt es dann wie eine ältere Antwort).
- `size_anchor` (string, ab Hebel 2): benutzter Größenbezug („Gabel neben dem Teller“, „Hand“, „Tellerrand“), leer = keiner.
  `finalize`: getrimmt; `confidence == "high"` und `size_anchor == ""` → `confidence = "medium"` (vor der Regel oben).

Prompt-Änderung in Hebel 1, die die Mitte verschieben kann: Bei `main_uncertainty != "fat"` fragt die App nicht nach
Fett; die KI soll dann übliches Bratöl/Butter/Dressing als **eigenen Posten** in `items` aufnehmen. Bei `"fat"` wie
bisher nicht (die App fragt).

## Welche Frage (genau eine oder keine)

`PlateQuestion.pick(for:includingSmallPortions: true)` – so rechnen:

```
c = confidence; if mixed_dish and c == "high": c = "medium"
if not is_food: q = none
elif c == "high": q = none
else:
    q = {"portion": portion, "fat": fat, "none": none}[main_uncertainty]
        # Feld fehlt (alte Antwort): q = none if hidden_fat == "unlikely" else fat
    if q == none and c == "low": q = portion
# Hebel 4 (ab Commit 4): kleine Teller
if q == none and is_food and total.kcal > 0 and plateSpan(total.kcal, total.protein_g, confidence, mixed_dish,
                                                           question=none).shown == "low":
    q = portion
```

## Antwortsätze je Frage (nur Alltagswissen, nie Gramm oder kcal)

**Portion** – „Wie groß war die Portion?“ (darüber „So viel haben wir angenommen:“ mit `name: household_measure (≈ grams g)`)

| Antwort | Regler `portion` |
|---|---|
| Klein („weniger“) | 0,75 |
| Mittel („wie angenommen“) | 1,0 |
| Groß („mehr“) | 1,25 |
| Weiß ich nicht | 1,0, Frage gilt als übersprungen |

**Fett** – „War Öl, Butter oder Soße dabei?“ (unverändert)

| Antwort | dazu |
|---|---|
| Nein | +0 kcal |
| Etwas | +45 kcal, +5 g Fett (½ EL Öl) |
| Viel | +90 kcal, +10 g Fett (1 EL Öl) |
| Weiß ich nicht | +0, Frage gilt als übersprungen |

Gerechnet wird in der App: `kcal = Σ items.kcal × portion + fett_kcal`, `protein = Σ items.protein_g × portion`
(ohne Posten: `total`). Bei Fett-Fragen bleibt `portion = 1`.

## Ehrlich simulieren

- **Portion:** `M` = wahre Masse des Tellers (Nutrition5k, Gramm), `G` = Σ `items[].grams` der KI-Antwort nach `finalize`
  (inklusive eines von der KI angelegten Öl-Postens). `M < 0,8·G` → **Klein**; `M > 1,25·G` → **Groß**; sonst **Mittel**.
- **Fett:** wie bisher aus den wahren Zutaten (die bestehende Regel des Test-Fadens), aber **nur** auf Tellern mit `q == fat`.
  Auf allen anderen Tellern wird kein Fett dazugerechnet (`+0`).
- Nur die Frage beantworten, die die App für diesen Teller stellt (`q`); Teller mit `q == none` bekommen keine Antwort.
- Ist die Wahrheit nicht bekannt, „Weiß ich nicht“ simulieren, nicht raten.

## Stufe und Spanne

```
tier = c   # c wie oben (gemischt „hoch“ → „mittel“)
if q != none and state != answered and tier == "medium": tier = "low"   # offen oder „Weiß ich nicht“
# „low“ der KI bleibt „low“ auch nach der Antwort; „high“ hat nie eine Frage.
```

Bis Hebel 2 ist die Spanne dann `range(kcal, tier)` / `proteinRange(protein, tier)` (Formeln unverändert, ohne
`mixedDish`, weil `tier` es schon enthält). Ab Hebel 3 (`MealEstimate.plateSpan`):

```
cap(t)  = factors(t).high / factors(t).low          # hoch 1,412, mittel 1,597, niedrig 2,154
pcap(t) = proteinFactors(t).high / proteinFactors(t).low
widen(r, v, m, step) = (min(r.low, max(floor((v-m)/step)*step, 0)), max(r.high, ceil((v+m)/step)*step))  # nur v > 0
fits(r, cap) = r.low > 0 and r.high <= r.low*cap
capped(w, base, cap, step) = w if fits(w, cap) or w == base
                             else base if base.low <= 0
                             else (base.low, max(min(w.high, floor(base.low*cap/step)*step), base.high))

k = range(kcal, tier); w = widen(k, kcal, 60, 10)
while kcal > 0 and tier != low and not fits(w, cap(tier)):
    tier = lower(tier)            # high → medium → low
    k = range(kcal, tier); w = widen(k, kcal, 60, 10)
kcal_range = capped(w, k, cap(tier), 10)
p = proteinRange(protein, tier); protein_range = capped(widen(p, protein, 5, 1), p, pcap(tier), 1)
shown = tier
```

`rounded()` in Swift rundet .5 von null weg (nicht wie Pythons `round`). Folge (wegen Rundung nicht ganz stetig): „mittel“
frühestens ab 270 kcal, durchgehend ab 332 kcal, darunter „niedrig“; „hoch“ frühestens ab 370, durchgehend ab 420 kcal. Eiweiß ändert die Stufe nie (nur die Kalorien).

## Was berichtet werden muss

- **Übersprungen oder unbeantwortet = Spanne „niedrig“** (bei KI „mittel“). Zwei Läufe melden: (a) alle Fragen mit der
  Wahrheit beantwortet, (b) alle Fragen „Weiß ich nicht“.
- **Teller mit Frage getrennt ausweisen** (Anzahl, Art `portion`/`fat`, Antwort, Treffer), Ziel: höchstens 4 von 10.
  Dazu Anzahl „niedrig“ (G-15: höchstens 3 von 10) – Hebel 3 macht kleine Teller bewusst „niedrig“, das kann die Grenze
  reißen und muss sichtbar sein.
- Je Hebel einzeln messen (`meta.recipe` zeigt die Fassung).

## Rezept-Fassung 6 (gainplate@6, nach dem Modell-Vergleich vom 30.11.2026)

Kein Modell besteht G-15; statt einer teureren KI eine ehrlichere Anzeige. Spannen-Faktoren unverändert, nichts an den
Testtellern abgestimmt.

- `amount_visible` (neu): Ist die Menge auf dem Foto nicht zu sehen (verdeckt, tiefe Schüssel, Soße über allem,
  Tellergröße unklar), setzt der Vermittler beim Teller-Foto „low“, und es gibt genau eine Rückfrage (ohne Wahl der KI
  die Portion). Text und weitere Foto-Arten: keine erzwungene Frage.
- `main_uncertainty` kennt zusätzlich `plate` (Tellergröße). Die Antwort klein/normal/groß setzt den Portionsregler mit
  denselben Schritten wie die Portionsfrage (¾ ×, 1 ×, 1¼ ×).
- `protein_confidence` (neu): eigene Eiweiß-Stufe, nie höher als die der Kalorien. Die Eiweiß-Spanne nimmt die
  unveränderten Eiweiß-Faktoren dieser Stufe; ohne das Feld bleibt alles wie in Fassung 5.
- Für die Messung zusätzlich melden: Anzahl Teller mit `amount_visible` false, Art `plate` getrennt, Eiweiß-Treffer je
  Eiweiß-Stufe. Mehr „niedrig“ kann die G-15-Grenze (höchstens 3 von 10) reißen; das muss sichtbar sein.

## Wiederholung am heutigen Rezept (Prüfung 8.12.2026, GP-0239): braucht Geld, darum nicht gestartet

Auftrag: G-15 (gleiches Foto, gleiches Ergebnis; Genauigkeit an Tellern mit bekanntem Wert) wie am 30.11. verdeckt
wiederholen, aber ohne neue Kosten oder Schlüssel. Ergebnis der Prüfung: **ohne Kosten nicht möglich.**

- **Abstand zur alten Messung:** Gemessen wurde am 30.11. mit den Fassungen `gainplate@2` bis `@4` und dem Modell Terra
  (`SOLL.md`, Abschnitt „G-15 mit Terra gemessen“). Heute gilt `gainplate@8` (`proxy/src/recipes/gainplate.ts`, für Gemini
  „8h“), Standard-Modell laut `proxy/wrangler.toml` `gpt-5.4-mini` (Testmodell). Die alte Messung sagt über den heutigen
  Stand also nichts Sicheres.
- **Weg:** GitHub Actions „KI-Testfotos“ (`.github/workflows/ki-testfotos.yml`) von Hand starten mit
  `recipes = teller`, `teller_satz = wertung` (20 frische Teller, G-15 Fassung d), `wiederholungen = 3`, `model` leer
  oder das Modell der Entscheidung. Der Lauf ruft den KI-Anbieter über das Geheimnis `OPENAI_API_KEY` der CI auf.
- **Kosten:** jeder Aufruf kostet Guthaben beim KI-Anbieter. Grobe Rechnung aus den Zahlen vom 30.11. (Terra etwa
  6,40–6,60 € je 1.000 Fotos): 20 Teller × 3 Wiederholungen = 60 Aufrufe, also etwa 0,40 € mit Terra; mit einem
  stärkeren Modell laut derselben Tabelle etwa 30–60 € je 1.000 Fotos, also etwa 2–4 €. Die Kostenbremse
  (`scripts/qa_ki_eval.py`, 25 € im Monat als Anteil am Deckel von 50 €, Niels 28.11.2026) würde greifen; der Masterplan
  Nr. 1 sieht für den KI-Prüflauf aber ausdrücklich ein Aufladen in Block 1 vor (Vorschlag 20 €).
- **Verdeckt bleibt verdeckt nur einmal:** Ein Lauf mit `teller_satz = wertung` verbraucht den verdeckten Satz für diesen
  Zweck. Ein Probelauf vor dem Rezept, das eingereicht werden soll, würde den Prüflauf vom 11.–14.1. (Masterplan,
  Meilensteine) schwächen. Für Zwischenstände gehört `teller_satz = einstellen` (40 öffentliche Teller), das kostet etwa
  doppelt so viel wie oben.
- **Ohne Kosten machbar (erledigt bzw. bleibt):** Rechnung und Darstellung sind mit Tests abgesichert
  (`EstimateHonestyTests`, `Z2Da0028ApproxRuleTests`); der Rezept-Text wird in den Proxy-Tests der CI geprüft. Das ersetzt
  keine Messung.

Entscheidung über einen bezahlten Lauf (wann, welches Modell, welcher Satz): Koordinator bzw. Inhaber (Block 1).
