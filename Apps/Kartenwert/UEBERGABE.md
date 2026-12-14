# Kartenwert – Übergabe (Stand 14.12.2026, Entwurfsseite fertig)

Zweig: `claude/kartenwert-leitbild` (von `claude/project-thread-hebc7k`). Chat: „1 App-Programmierung › Kartenwert (Konto 2)“.
Startsatz für einen Nachfolger: „Lies Apps/Kartenwert/UEBERGABE.md auf deinem Zweig claude/kartenwert-leitbild und mach weiter.“
Rangliste Platz 1 („Sammelkarten & Münzen bewerten“, `docs/LEITBILD_VERFAHREN.md`). Vorher erledigt: Wandklar (`Apps/Wandklar/UEBERGABE.md`
auf `claude/wandklar-leitbild`, Entwurfsseite https://claude.ai/artifact/8VE8YvKPJKwNScyCvBhSwM).

## Stand je Schritt des Leitbild-Verfahrens

| Schritt | Stand |
|---|---|
| 1 Branchenführer | erledigt: **CoinSnap** (Münzen, ca. 310–344 Tsd. Bewertungen, Schätzung 200–550 Tsd. $/Monat); Abgleich **Collectr** (Karten) |
| 2 Leitbild | erledigt, aus Suchausschnitten (Store-Seiten aus der Umgebung gesperrt): `LEITBILD.md` Abschnitt 1–2 |
| 3 Soll | erledigt: `LEITBILD.md` Abschnitt 3 (Menü Start · Sammlung · [Kamera] · Wert · Profil; Karte + Münze) |
| 4 Entwurfsseite | **erledigt, veröffentlicht (privat):** https://claude.ai/artifact/ATicxdbEdMzGWui9aa7A2c – 42 Entwürfe (Satz A eigenes Modell, Satz B zweites Modell), Auswahl Platz 1–4 je Bildschirm (`entwuerfe/rank.json`) |
| 5 Bau | **läuft** mit Platz 1 je Bildschirm als vorläufiger Wahl (Auftrag Steuerung 14.12. 00:44 UTC), Nachfolger-Chat „Kartenwert (Teil 2)“ |

Videos: 6 Links im Block „2026-12-14 | Kartenwert“ in `docs/leitbild/videos/auftraege.md` (auf `cznay1`) für den Video-Chat.

## Nächste Schritte

**Auftrag der Steuerung Konto 2 (14.12.2026 00:44 UTC, gilt als Anweisung des Inhabers):** „Kartenwert bitte NICHT warten lassen: wie bei
Fangbuch und Mitschrift jetzt mit Platz 1 je Bildschirm als vorläufiger Wahl bauen (eigene Dateien, offline prüfen, kein Prüflauf ohne Ja
des Inhabers), UEBERGABE.md nachführen. Die Wahl des Inhabers wird später eingearbeitet. Die Projektseite pflegt Konto 1; Stand nur in
UEBERGABE.md und Meldungsdatei.“

Bau mit Platz 1 je Bildschirm (Vorlage = die jeweilige Datei in `entwuerfe/setA.html` bzw. `setB.html`, Bild in der Entwurfsseite):

| Bildschirm | Platz 1 | Was gebaut wird |
|---|---|---|
| 1 Startseite | A1 | Umschalter Karte · Münze, großer Kamera-Kreis, darunter „Bestimmen“ und „Zustand schätzen“, Sammlungs-Kurzblick (Wert, Stücke, Ordner), „Heute noch N von 3 gratis“ |
| 2 Kernablauf | B3 | nach dem Foto bei Unsicherheit „Welche Ausgabe ist es?“: Zeilen mit Bild, Sprache + Variante, Set/Nummer, Preisspanne; „Keine passt? Selbst eintragen“; Münze: Vorderseite, dann Rückseite (Pflicht) |
| 3 Menüleiste | A1 | Kern-`TabShell` mit 5 Plätzen Start · Sammlung · [Kamera, erhöht] · Wert · Profil, Wörter unter allen Symbolen (nur Kern-Optionen nutzen, Kern nicht ändern) |
| 4 Sammlung | A1 | Gesamtwert-Kasten oben, Ordner-Karten mit Anzahl, Wert, Füllstand; Umschalter Liste/Raster (Raster = vorhandene Ordnerseite zu neun) |
| 5 Ergebnis | A1 | oben Urteil-Band (Wertvoll/Ein paar Euro/Kleinkram + ein Satz), Name, Set/Nummer/Variante, „Deutsch · ändern“, Seltenheits-Regler, Wert als Spanne mit Quelle/Abrufzeit, Hinweis englische Fassung, „Echte Verkäufe ansehen“ (öffnet Suche im Browser, App sendet nichts), „In die Sammlung“ |
| 6 Profil | A3 | Abo-Karte oben (Plan, nächste Abbuchung als Datum, Kündigen ein Tipper), Einstellungen (Sprache der Karten, Währung, Herkunft der Preise, Erinnerungen), Datenschutz-Satz, Hinweis „unabhängig“ |
| 7 Gesamtbild | A2 | Startseite mit Petrol-Kopf (Sammlungswert) und überlappender weißer Karte; als Stimmung für Start übernehmen |

Reihenfolge: (1) Code lesen (`Sources/Views/RootView.swift`, `CardResultView.swift`, `BinderView.swift`, `ValueView.swift`, `Recipe.swift`,
`Models.swift`, `proxy/src/recipes/cards.ts`) und Kern-Schnittstellen (`Packages/PhotoCore`, `TabShell`, `CoreSettingsView`, Theme/LayoutVariants),
(2) Menü, (3) Start, (4) Ergebnis + Urteil, (5) Ausgabe-Auswahl, (6) Sammlung, (7) Profil, (8) Münzen (Modell-Feld Art Karte/Münze,
Rezept um Münzen erweitern, eigene Proxy-Rezeptdatei, Datenblatt in `APP.md` nachführen), (9) Texte DE+EN (`T()`, `scripts/check_strings.py`),
Tests anpassen. Offline prüfen (kernimport, Quelltext-Wächter wie bei GainPlate/Fangbuch, `check_strings`), alles [skip ci], **kein CI-/Mac-Lauf
ohne Ja des Inhabers**. Nach jedem Schritt diese Datei und eine Zeile in der Meldungsdatei nachführen.

Später: Wahl des Inhabers einarbeiten; Videos (Block in `docs/leitbild/videos/auftraege.md`) in `LEITBILD.md` nachtragen.

## Entwurfsseite ändern

Dateien: `entwuerfe/setA.html`, `setB.html` (Entwürfe, je 21), `rank.json` (Rangliste), `build.py` (baut `entwuerfe/project/`),
`gen_a.py`/`gen_b.py` (Erzeuger der Sätze, Pfade evtl. anpassen). Ändern: Satz/Rangliste anpassen, `python3 entwuerfe/build.py`,
dann mit dem Artifact-Werkzeug an dieselbe `url` veröffentlichen (`root` = `Apps/Kartenwert/entwuerfe`, nur geänderte Dateien unter `project/`).

## Offene Punkte / Vorschläge (gelten bis zur Antwort)

- Münzen in derselben App (Rangliste sagt „Sammelkarten & Münzen“). Empfehlung: ja, Umschalter Karte · Münze.
- Schmelzwert in Euro erst mit geprüfter freier Edelmetall-Quelle; bis dahin nur Metall und Gewicht.
- Projektseite (Datenablage der Steuerungs-Seite): aus Konto 2 nicht erreichbar („kein Zugriff“); Stand deshalb nur hier und in der Meldungsdatei.

## Verlauf

- 2026-12-14 Konto 2: Zweig angelegt, Leitbild und Soll geschrieben, Entwurfs-Auftrag, Video-Links bestellt.
- 2026-12-14 Konto 2: 42 Entwürfe (A/B), Rangliste, Entwurfsseite veröffentlicht und gemeldet. Wartet auf die Wahl des Inhabers.
- 2026-12-14 Konto 2: Auftrag „mit Platz 1 bauen“; Bauplan oben; Nachfolger-Chat „1 App-Programmierung › Kartenwert (Teil 2)“ gestartet (Teil 1 voll).
