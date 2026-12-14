# Kartenwert – Übergabe (Stand 14.12.2026)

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
| 4 Entwurfsseite | läuft: Auftrag `entwuerfe/brief.md`; Satz A und Satz B (zweites Modell) werden gezeichnet → `entwuerfe/setA.html`, `setB.html` |
| 5 Bau | wartet auf die Wahl des Inhabers |

Videos: 6 Links im Block „2026-12-14 | Kartenwert“ in `docs/leitbild/videos/auftraege.md` (auf `cznay1`) für den Video-Chat.

## Nächste Schritte

1. Sätze A und B prüfen (21 Entwürfe je Satz, Format wie Wandklar), Rangliste `entwuerfe/rank.json` (Platz 1–4 je Bildschirm, je ein Satz).
2. `entwuerfe/build.py` (aus Wandklar übernommen, Pfade auf diesen Ordner) baut `entwuerfe/project/` (canvas.json, Main, 7 Bildschirme, Auswahl).
3. Als privates Design-Artifact veröffentlichen (Artifact quickstart intent „design“ → `type_url` Design → Dateien unter `project/`),
   Link hier, in `LEITBILD.md` und als Meldung eintragen.
4. Danach Bau nach Wahl des Inhabers (vorhandener Code in `Sources/`, Kern nicht ändern), offline prüfen, ein Prüflauf nur mit Ja.

## Offene Punkte / Vorschläge (gelten bis zur Antwort)

- Münzen in derselben App (Rangliste sagt „Sammelkarten & Münzen“). Empfehlung: ja, Umschalter Karte · Münze.
- Schmelzwert in Euro erst mit geprüfter freier Edelmetall-Quelle; bis dahin nur Metall und Gewicht.
- Projektseite (Datenablage der Steuerungs-Seite): aus Konto 2 nicht erreichbar („kein Zugriff“); Stand deshalb nur hier und in der Meldungsdatei.

## Verlauf

- 2026-12-14 Konto 2: Zweig angelegt, Leitbild und Soll geschrieben, Entwurfs-Auftrag, Video-Links bestellt, Entwürfe in Arbeit.
