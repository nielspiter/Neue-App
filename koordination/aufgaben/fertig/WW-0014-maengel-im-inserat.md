# WW-0014 Wiederwert: bestätigte Mängel im Inserat-Text (V2)

| Feld | Inhalt |
| --- | --- |
| Ziel | Vom Nutzer bestätigte Mängel stehen sicher im Inserat-Text. |
| Abnahmekriterien | Test, der prüft, dass jeder bestätigte Mangel im erzeugten Inserat-Text steht; fehlen sie, eine Zeile „Mängel: …“ ergänzen, nur mit bestätigten Angaben (nichts von der KI Vermutetes). Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 81ec7554 (Build 119); Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert (Helfer Sonnet), Umfang von Zugang 2 geprüft (nur Apps/Wiederwert, Probelauf baut auf PR-Kopf); wartet auf Prüfung und Übernahme durch den Wiederwert-Strang. Zugang 2, seit 6.12.2026 09:33 UTC |
| Ergebnis | PR 132 (Basis e4wcma, b8ce0271). Probelauf auf Wegwerf-Zweig `claude/zugang2-ww-0014-lauf` (bd855a2a = PR-Kopf + nur `aktive_apps.txt`): „App bauen (Wiederwert)“ grün, 211 Tests, 0 Fehler (Lauf 47631880962). Befund: ein Text-Erzeuger für alle Plattformen (`Selling.listing`, Selling.swift:305) nennt Mängel immer (Selling.swift:326-327); Lücke war `Selling.applying` (Selling.swift:713): eigene Textänderung des Verkäufers ersetzte den Text, Mängel gingen verloren. Behebung nur mit `NewSurface.isOn`: neue Funktion `ensuringFlaws(in:analysis:confirmed:newSurface:)` ergänzt bei bestätigtem „Zustand“ (`CheckedFact` id `condition`) die im Text fehlenden Mängel als Zeile „Mängel: …“ (Schlüssel `listing.f.flaws` vorhanden), eingebaut in `handoverPayload`, ItemResultView-Übergabe und ListingCheckCard-Kopieren; Tests `FlawsInListingTests` (5). Hinweise: alte Oberfläche nennt Mängel weiter auch unbestätigt (unverändert); umschriebene Mängel zählen als fehlend, Zeile kommt dann zusätzlich (sichere Richtung). |

Angelegt von Zugang 1 am 6.12.2026 09:10 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0014` von e4wcma 81ec7554, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

Übernommen nach e4wcma (ee4eab3c) durch den Wiederwert-Strang, 6.12. 09:37 UTC.
