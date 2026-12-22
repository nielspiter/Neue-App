# Preiswacht (LimitBell): Nachprüfung
**Lauf 1, 22.12.** · Zweig `claude/preisalarme-leitbild` @ f856523c2 · Pfade ab `Apps/Preiswacht/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 50931053200: grün, Commit 278d2a2e5 (Prüf-Zweig), 33 Tests. **Danach wurde noch Quelltext geändert:** `Sources/Views/WatchDetailView.swift:469` (drei Zahlen der Datumsachse). Der Endstand f856523c2 ist nicht gebaut (auch der Foto-Lauf 50973589634 enthält ihn nicht).

Ergebnis: 5 bestanden, 1 durchgefallen, 2 offen (Inhaber).

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 Alarm | bestanden | Preis eintragen `Sources/Views/WatchDetailView.swift:496-503` → `Sources/WatchService.swift:178-194` → Zustellung mit `trigger: nil` `:19-28`; `notifiedPrice` erst nach Annahme `:193`; Anzeige bei offener App `:41-48`. Schwäche: Die Tests nutzen `FakeCenter`; wäre `SystemAlertCenter` (`:16-38`) kaputt, blieben sie grün. Simulator-Abnahme „binnen 5 s“ liegt nicht vor |
| P2 echte Shops | offen (Inhaber) | keine einzige echte Shop-Seite in `Tests/`; Hinweis in der App ehrlich, `STORE.md:11` nicht (siehe N4) |
| P3 KI-Dienst | offen (Inhaber) | Guthaben; kein neuer Probelauf belegt |
| P4 Ausführung, Lieferbarkeit | **durchgefallen** | Einzeln gelistete Ausführungen und „ausverkauft“ stimmen (`Sources/PriceFetcher.swift:207-239`, `WatchService.swift:130,148`). Nennt die Seite aber nur `lowPrice`/`highPrice`, liest der Parser den Ab-Preis und setzt `isFrom` (`PriceFetcher.swift:153-156`); `WatchService.apply` (`:132-148`) wertet das nicht aus. Beispiel 79–129 €, Wunsch 100 €: Alarm „erreicht“ bei 79 €. Nur beim Anlegen über Link gibt es einen Hinweis (`Views/AddWatchView.swift:322`), bei geteilten Links und weiteren Shops nicht. Kein Test berührt `isFromPrice` |
| P5 Hintergrund | bestanden | älteste zuerst, 3 gleichzeitig, Speichern je Seite `WatchService.swift:76-112`; 8 s `PriceFetcher.swift:311-316`; Abbruch `:329`, `WatchService.swift:126`. Tests prüfen Reihenfolge, Höchstzahl, Speicherzahl, Abbruch echt. Lücke „ohne Netz“ siehe N2 |
| P6 Fristen | bestanden | speichern `Views/WatchDetailView.swift:559-563`, `Views/BoughtView.swift:211-213`; löschen/erledigt `BoughtView.swift:32-33,52-55`; Alles löschen `Views/ProfileView.swift:114`; Planung `WatchService.swift:197-208`. Test prüft Planung in 12 Tagen und 0 nach Löschen |
| P7 mehrere Shops, Teilen | bestanden | `Sources/Models.swift:101-140`, `WatchService.swift:154-174,216-235`, `Share/ShareViewController.swift:26-49`, `Shared/ShareInbox.swift`. Erweiterung selbst ungetestet; App-Gruppe muss bei Apple angelegt sein. Fremdwährung siehe N3 |
| P8 Bezahlseite | bestanden | `Sources/Recipe.swift:67-80` = Verhalten: 3 Wachen `Models.swift:162`, 5 Fotos, Hintergrund nur mit Plus `Sources/PreiswachtApp.swift:52`, Nachkauf-Wache frei |

Nachgerechnet (Python): „1.299,00“, „1,299.00“, „19.99“ richtig; Vorschlag 84,99 → 76, 200 → 180, 22,22 → 19,90 richtig. Falsch: „1299.000“ → 1.299.000 und „49.990“ → 49.990 (N5).
Sprachen: `check_strings.py` ohne Fehler, 8 Sprachen vollständig.

## Neue Aufgaben
- **Preiswacht-N1** (zu P4) Falscher Alarm bei „ab“-Preisen. Änderung: in `WatchService.apply` bei `found.isFromPrice` keinen Messpunkt schreiben und nicht melden, stattdessen eigener Stand „ab“-Preis (`link.error = "from"`) mit Text und Weg zu „Von Hand“; `settle` diesen Stand wie `variants` ausschließen. Abnahme: Test mit AggregateOffer 79–129 €, Wunschpreis 100 €: 0 Mitteilungen, 0 neue Messpunkte, Hinweis in der Shop-Zeile.
- **Preiswacht-N2** Ohne Netz geöffnet = eine Stunde blind. `apply` setzt `watch.lastCheck` auch bei `.network` (`WatchService.swift:142-144`), `isDue` sperrt dann 3.600 s (`Models.swift:301-304`). Änderung: bei Netzfehler `lastCheck` unverändert lassen, `checkedAt` und Fehler nur am Link. Dazu `RootView.refresh` gegen doppeltes Laufen sperren (Start löst `:42` und voraussichtlich `:44` aus). Abnahme: Test: Netzfehler, danach sofort `checkAll` ohne `force` mit Netz → 1 Preis gelesen; zwei gleichzeitige `refresh` → jede Seite einmal geladen, eine Mitteilung.
- **Preiswacht-N3** Shops in verschiedenen Währungen werden als gleiche Zahl verglichen. `ShopLink` hat keine Währung, `apply` überschreibt `watch.currency` mit der zuletzt gelesenen (`WatchService.swift:139`), `rankedLinks` sortiert nur die Zahl. Beispiel: 100 CHF gegen 101 € sortiert falsch, die Anzeige wechselt je nach Ladereihenfolge. Änderung: Währung je `ShopLink`; abweichende Währung anzeigen, aber nicht für „günstigster“, Treppe und Alarm verwenden. Abnahme: Test € + CHF: Alarm nur aus der Währung der Wache, `watch.currency` bleibt.
- **Preiswacht-N4** Text verspricht zu viel: `STORE.md:11` „bewacht jeden Preis, den Sie finden – im Laden, in jedem Online-Shop“. Ladenpreise werden nie geprüft, viele Shops lassen es nicht zu; gratis meldet die App nur nach dem Öffnen, `intro.3` sagt „meldet sich, sobald er erreicht ist“. Änderung: in 8 Sprachen „in Online-Shops, die ihren Preis lesbar mitliefern; Ladenpreise mit neuem Foto“ und „bei der nächsten Prüfung“. Abnahme: kein „jeder Online-Shop“/„jeden Preis“ mehr; jede Zusage mit Datei:Zeile.
- **Preiswacht-N5** Preis mit drei Nachkommastellen in Shop-Daten wird vertausendfacht (`PriceFetcher.swift:291-293`, für Shop-Daten gerufen in `amount` `:109-113` und bei den Meta-Angaben `:46-57`). Änderung: für maschinenlesbare Preise eigener Leser: nur Punkt vorhanden = immer Dezimalpunkt; `number` nur für Eingaben. Abnahme: Test „1299.000“ → 1.299, „49.990“ → 49,99; Eingabe „1.299“ bleibt 1.299.
- **Preiswacht-N6** Letzter Fristtag fällt aus, und Endstand ungebaut. `deadline` trägt die Uhrzeit des Kaufs (`BoughtView.swift:206`, `WatchDetailView.swift:551`), `alert` vergleicht `now > deadline` (`Models.swift:267`), die Karte zeigt aber den ganzen Tag „0 Tage“. Änderung: auf das Tagesende vergleichen (`daysLeft < 0`); danach Mac-Lauf des Endstands. Abnahme: Test Frist heute 9 Uhr, jetzt 20 Uhr → Meldung; grüner Lauf zum letzten Commit.


---
# Design neu benotet (blind), Lauf 1

# Preiswacht – Design-Blindprüfung
Gesehen: alle 10 Bilder. (`4-detail` und `6-ich` sind laut Dateizeit 3 Minuten älter als die übrigen.)

| Note | Punkte | Bilddetail |
|---|---|---|
| leicht/modern | 8 | `2-wache`: weiß, fast ohne Kästen, 284,00 € groß und dünn. Abzug: `6-ich` ist grauer Kartenstapel |
| menschlich statt KI | 8 | Preistreppe, die auf die goldene Wunschlinie sinkt, ist eine echte Idee. Abzug: `1-willkommen` Baukasten mit Symbol und drei Häkchen |
| eigenständig | 8 | Treppe + Gold zieht sich durch Hauptzahl, kleine Zeilen und `4-detail`; im Vergleich hat nur Notenpult eine Treppe, ohne Ziellinie. Es fehlt der Moment, in dem man sie anfasst |
| Klarheit | 6 | `2-wache`: Stehleuchte kostet 72,00 €, darunter „noch 1,90 € bis 75,00 €“. 72 liegt schon unter 75, die Aussage widerspricht sich |
| Handwerk | 6 | `4-detail`: Achse endet mit „16.…“; kleinste Schrift etwa 11 pt; `2-wache`: vierte Zeile von der Leiste zerschnitten; `5-gekauft` zur Hälfte leer |

## Aufgaben nach Wirkung
**Preiswacht-D1 Zahlen, die aufgehen** (`2-wache`, `8`, `9`, `6-ich`)
- Stört: 72,00 € gegen Ziel 75,00 € mit „noch 1,90 €“ (vermutlich fehlt der Versand); außerdem heißt der Kopfhörer mit 5,00 € Abstand „Am nächsten am Ziel“, obwohl die Leuchte nur 1,90 € entfernt ist.
- Lösung: Große Zahl ist immer der Preis, der mit dem Ziel verglichen wird, also samt Versand („76,90 €“, darunter 13 pt „mit 4,90 € Versand“, falls das der Grund ist). Reihenfolge und Überschrift nach demselben Abstand. Ist das Ziel erreicht: „Ziel erreicht“ in #007B83 statt „noch“.
- Abnahme: Für jede Zeile gilt Preis minus Ziel = gezeigter Abstand; oben steht der kleinste Abstand.
**Preiswacht-D2 Markenzeichen „Goldlinie ziehen“** (`4-detail`, `3-hinzufuegen`)
- Stört: Der Wunschpreis wird mit Minus/Plus in einer eigenen Zeile gestellt, obwohl die Linie darüber genau das ist.
- Lösung: Goldlinie 3 pt #F0BE00 mit Griff rechts (Pille 88 × 36 pt, Preis 17 pt, Trefferfläche 44 pt). Hoch- und Runterziehen ändert den Preis in 1-€-Schritten mit Tastgefühl; die Fläche zwischen Treppe und Linie füllt sich #FFF6D1, dazu live „noch 5,00 €“. Minus/Plus und das Etikett „Wunschpreis“ entfallen; Tipp auf die Pille öffnet die Zifferneingabe, Vorlesehilfe kann stufenweise ändern. Fällt der Preis darunter, läuft die Treppe einmal durch die Linie.
- Abnahme: Griff an der Linie sichtbar, keine Stellknöpfe, neues Bild `4b-ziehen` mit verschobener Linie.
**Preiswacht-D3 Diagramm sauber** (`4-detail`)
- Lösung: Nur zwei Datumsangaben, links „16. Nov.“ und rechts „Heute“, 13 pt; Preisachse nur höchster und jetziger Preis, die 250er-Linie entfällt. „1 M / 3 M / Alles“: gewählter Wert mit Strich 2 pt wie in `3-hinzufuegen`. Block Tiefster/Durchschnitt/Höchster kürzen auf „Tiefster Preis bisher“ 15 pt.
- Abnahme: Keine Auslassungspunkte, Shops beginnen über y = 560 pt.
**Preiswacht-D4 Gekauft mit Treppe** (`5-gekauft`)
- Stört: Einziger Schirm ohne Markenzeichen; der Gewinn (30 €) steht nirgends.
- Lösung: Ohne Rahmenkasten. „30,00 € zurückholen“ 34 pt, darunter „Akku-Staubsauger · jetzt 369 €, bezahlt 399 €“ 15 pt, Treppe 120 pt hoch mit Punkt „gekauft“, „Noch 8 Tage“ 15 pt #8A5A00. Knopf 56 pt. „Kauf hinzufügen“ nur als Textknopf.
- Abnahme: 30,00 € ist die größte Zahl, nur eine gefüllte Fläche.
**Preiswacht-D5 Einstieg** (`1-willkommen`)
- Lösung: Etikett-Symbol und Häkchen weg; dafür die Treppe über volle Breite, 220 pt hoch, die sich einmal bis zur Goldlinie zeichnet. Titel in der Schrift von „Wache“, 34 pt; ein Satz 17 pt #4B5B66 „Foto oder Link rein. Wir melden uns, wenn Ihr Preis da ist.“
- Abnahme: Treppe und Goldlinie sind schon auf Bild 1 zu sehen.
**Preiswacht-D6 Bezahlseite und Ich** (`7`, `6`, `…-groesste-schrift`): Fuß höchstens 130 pt (heute 280), Kleingedrucktes rollt mit; „erinnern wir Sie“ statt „dich“; Symbol flach #007B83 ohne Verlauf und Leuchten. `6-ich` auf #FFFFFF mit Trennlinien statt Karten; Funkel-Symbol weg. Abnahme: kein „du“, kein Grau, keine Karte.
