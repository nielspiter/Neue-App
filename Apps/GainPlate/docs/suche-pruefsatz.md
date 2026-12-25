# Prüfsatz für die deutsche Lebensmittel-Suche (Auftrag A-2026-12-05-16)

- Datum: 5.12.2026
- Erstellt von: Zugang 2, Modell Opus 5.5
- Quelle: Commit `b87f0d26` (git rev-parse --short HEAD), Zweig von `claude/project-thread-rszyxa`.
  Gelesen: `Sources/GermanFoodSearch.swift`, `Tests/GermanFoodSearchTests.swift`, `scripts/bls_umwandeln.py`,
  `Resources/BasicFoods.json` (nur deutsche Namen), `AUFGABEN.md` (P9, P10, D20), `PRUEFLISTE.md`.
  `bls-pruefung.md` gibt es in dieser Arbeitskopie nicht. BLS-Daten liegen nicht im Repo (D20 offen).
- Daten: `suche-pruefsatz.json` (250 Fälle, UTF-8, mit `python3 -m json.tool` geprüft).

## Zweck

250 typische deutsche Suchbegriffe mit der Art von Lebensmittel, die als erster Treffer erscheinen soll, und mit
dem, was nicht oben stehen darf. Damit lässt sich prüfen, ob `GermanFoodSearch.rank` mit den echten BLS-Daten
und der Grundlebensmittel-Liste (`--basis-liste`) brauchbare deutsche Treffer liefert.

## Felder

| Feld | Bedeutung |
|---|---|
| `id` | `s001` … `s250`, eindeutig |
| `begriff` | Eingabe genau so, wie getippt (Groß/Klein, Umlaute und Fehler absichtlich) |
| `gruppe` | siehe unten |
| `erwartet_erster_treffer` | Art bzw. Gruppe des ersten Treffers, **kein** exakter BLS-Name (BLS-Namen sind ungeprüft) |
| `nicht_oben` | Treffer, die nicht auf Platz 1 stehen dürfen; `„Nichts gefunden“` = leere Liste ist ein Fehler |
| `unsicher` | `true` (59 Fälle): unklar, ob der BLS so etwas führt, oder der Begriff ist mehrdeutig |
| `notiz` | `braucht: …` (83 Fälle) = die heutige Suchlogik kann das noch nicht (Synonym, Tippfehler-Toleranz, Mehrzahl/Einzahl, Wortzerlegung, Wortreihenfolge). `Falle: …` (18 Fälle) = ein falscher Wortanfang-Treffer droht nach oben zu rutschen |

## Gruppen

| Gruppe | Anzahl | Inhalt |
|---|---|---|
| `grund` | 28 | Grundlebensmittel (Apfel, Reis, Quark, Mehl …) |
| `gericht` | 28 | Gerichte (Gulasch, Käsespätzle, Leberkäse …) |
| `getraenk` | 28 | Getränke (Tee, Bier, Apfelschorle, Hafermilch …) |
| `tippfehler` | 28 | Tippfehler und Schreibvarianten (Spagetti, Champions, Expresso …) |
| `mehrzahl` | 28 | Mehrzahl/Einzahl (Kartoffeln, Äpfel, Erdbeere, Trauben …) |
| `umlaut` | 28 | ae/oe/ue/ss und Umlaut weggelassen (Kaese, Kase, Griessbrei …) |
| `regional` | 28 | regionale Wörter (Semmel, Topfen, Erdäpfel, Paradeiser, Karfiol, Obers …) |
| `zusammengesetzt` | 27 | zusammengesetzte Wörter, Leerzeichen, Bindestrich, mehrere Wörter |
| `klein` | 27 | Kleinschreibung, GROSS und gemischt |

## Wie Zugang 1 daraus Tests machen kann

1. **Ohne BLS-Daten (sofort):** Fälle mit `notiz` „klappt heute …“ oder mit `Falle:` als Swift-Tests mit
   erfundenen Einträgen nachbauen (wie in `GermanFoodSearchTests`), z. B. `honig` mit „Honig“ und „Honigmelone“,
   `mehl` mit „Weizenmehl“ (basic) und „Mehlschwitze“. Die `Falle`-Fälle zeigen echte Schwächen der heutigen
   Reihenfolge (Wortanfang schlägt „enthält“ auch bei Grundlebensmitteln).
2. **Mit BLS-Daten (nach D20):** kleines Python-Skript, das die JSON-Datei liest, die Suchlogik nachbildet (oder eine
   Swift-Testdatei die JSON aus dem Test-Bundle lädt) und je Fall prüft: Platz 1 passt zur Art (von Hand einmal eine
   Zuordnung Fall → erlaubte BLS-Codes anlegen), kein Eintrag aus `nicht_oben` auf Platz 1, kein leeres Ergebnis.
3. Fälle mit `braucht:` als „erwartet rot“ führen (z. B. `XCTExpectFailure`) oder zählen, bis Synonyme,
   Tippfehler-Toleranz oder Mehrzahl-Regeln gebaut sind. Fälle mit `unsicher: true` nicht als harte Tests nehmen.

## Bekannte Grenzen

- Die BLS-Namen sind nicht geprüft; `erwartet_erster_treffer` beschreibt nur die Art. Zuordnung zu echten Codes erst mit Daten.
- Reihenfolge hängt stark an der Grundlebensmittel-Liste (`basic`), die es noch nicht gibt.
- Regionale Wörter, Markennamen (nutella) und die meisten Tippfehler findet die heutige Suche grundsätzlich nicht;
  dafür braucht es eine Synonym-Liste bzw. Fehlertoleranz. Der BLS selbst enthält keine Marken.
- Mehrdeutige Begriffe (Pfannkuchen, Kakao, Bohnen, Rahm) sind regional verschieden; als `unsicher` markiert.
- Der Prüfsatz deckt nur die deutsche BLS-Suche ab, nicht Open Food Facts und nicht `BasicFoods` im Suchen-Blatt.
