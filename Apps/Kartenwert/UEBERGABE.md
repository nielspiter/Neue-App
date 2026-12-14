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
| 5 Bau | **wartet auf die Wahl des Inhabers** je Bildschirm |

Videos: 6 Links im Block „2026-12-14 | Kartenwert“ in `docs/leitbild/videos/auftraege.md` (auf `cznay1`) für den Video-Chat.

## Nächste Schritte

1. Wahl des Inhabers abwarten (Platz 1–4 oder eigener Wunsch je Bildschirm); bis dahin gilt Platz 1 als Empfehlung.
2. Bau nach der Wahl: vorhandener Code in `Sources/` (Menü heute Ordner · Wert · Profil → neu Start · Sammlung · [Kamera] · Wert · Profil),
   Karte/Münze-Umschalter, Laien-Urteil, Ausgabe-Auswahl, Beleg-Link; Rezept `proxy/src/recipes/cards.ts` um Münzen erweitern
   (Proxy-Änderung = eigene App-Datei, Kern nicht ändern). Offline prüfen (kernimport, Quelltext-Wächter, `scripts/check_strings.py`),
   ein Prüflauf nur mit Ja des Inhabers.
3. Videos (Block in `docs/leitbild/videos/auftraege.md`) nach Auswertung durch den Video-Chat in `LEITBILD.md` nachtragen
   (Menü-Namen sind bisher erschlossen, nicht gesehen).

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
