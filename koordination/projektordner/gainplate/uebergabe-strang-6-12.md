# Übergabe GainPlate-Strang (Zugang 1), 6.12.2026 14:45 UTC

Anlass: Regel „Wechsel nach der ersten automatischen Zusammenfassung“ (Niels 6.12. 14:34/14:42 UTC, koordination/zugang1/ALLGEMEIN.md auf cznay1). Dieser Strang wurde schon zusammengefasst, darum Wechsel.

## Stand
- Zweig `claude/project-thread-rszyxa`, Kopf ed7f4ad9 (f5884fe6 grün; ed7f4ad9 nur EN-Text, Bau läuft).
- Stufe 2 „eigenes Aussehen“ von Niels freigegeben 6.12. 04:21 UTC: mindestens gleiche Funktionen, besser, nie schlechter. In TestFlight ab Werk an (`SurfaceStyle.stage2Default = NewSurface.testDefault`), App Store aus. Schalter nur über `SurfaceStyle.isStage2(...)` lesen (Test D237).
- Erstes Blindurteil: 12 besser, 2 gleich, 0 schlechter (/mnt/project-files/gainplate/neuaufbau/stufe2-urteil-6-12.md).
- Abgleich mit Cal AI: /mnt/project-files/gainplate/neuaufbau/abgleich-calai-6-12b.md.
- Aufgaben: Apps/GainPlate/AUFGABEN.md, 16 offene „| Z2“-Zeilen. Letzter Nachschub-Block D260–D267.

## Ablauf je Runde (Sparmodus bis Mi 9.12. 11:00 Wien)
1. Wecker alle 15 Min. (neu seit 6.12. 14:42) plus stündliche Runde; leere Runden still.
2. CI des Kopfs prüfen: `gh api repos/nielspiter/neue-app/commits/<sha>/check-runs` → „App bauen (GainPlate)“, „Übersetzungen und Proxy“. Rot sofort beheben (nur Apps/GainPlate).
3. Gemeldete PRs von Zugang 2 (Branchenführer-Strang meldet) prüfen: eigener grüner Lauf „App bauen“, nur Apps/GainPlate geändert → lokal `git merge` nach rszyxa, `python3 scripts/check_strings.py`, `git grep -n '^<<<<<<< '`, D-Zeile abhaken, push. Konflikte in screenshots.txt/Localizable.strings: beide Seiten behalten.
4. Z2-Vorrat ≥ 8; bittet der Branchenführer um Nachschub: neuen Block „Nachschub Z2 (Datum Uhrzeit)“ mit 8 Aufgaben ohne Niels' Ja eintragen und ihm melden.
5. Jede Runde eine Zeile in /mnt/project-files/dauerbetrieb/wecker-gainplate.csv.

## Offen / Nächstes
- D214 zweites Blindurteil (nach D243, D267): Fotolauf auf rszyxa (screenshots.yml, privat), s1/s2-Paare, blinder Sonnet-Prüfer, „schlechter“ zurücknehmen.
- PR 188 (GP-0094 Export, D264) baut noch.
- D7, D20, D47 warten auf Niels; D120, D173 erst nach 12.12. (Bezahlnähe). D154/D156/D163 bewusst nicht.

## Lehren heute
- Leistungstests: gemeinsame Messung nie mit knapper Grenze (GP-0071 schwankte 42–61 ms bei 50 ms; jetzt Summe 100 ms).
- PRs nur mit eigenem grünen Bau übernehmen; zwei gleichzeitig übernommene PRs sind zusammen ungebaut, Kopf-CI danach prüfen.
- `check_strings.py` warnt bei Pauschal-Datenschutzsätzen („photos … kept … iPhone“): umformulieren, Inhalt gleich.

## Feste Regeln (unverändert)
Nur Apps/GainPlate, proxy/src/recipes/gainplate.ts, proxy/test/gainplate.test.ts ändern; nie Packages/PhotoCore, nie Estimate.swift; nie ci.yml/testflight.yml/proxy.yml starten (screenshots.yml erlaubt); nie qa/testfotos/wertung_teller_gainplate.json öffnen; Push nur auf rszyxa; PR 6 Wächter nur protokollieren; keine Meldungen an Niels außer Ergebnis/Entscheidung.
