# GP-0002 GainPlate: Grundlebensmittel vor Wortanfang-Treffern

| Feld | Inhalt |
| --- | --- |
| Ziel | „mehl“ zeigt Weizenmehl vor Mehlschwitze, „milch“ Vollmilch vor Milchreis, „honig“ Honig vor Honigmelone. |
| Abnahmekriterien | Die 18 „Falle“-Fälle aus `Apps/GainPlate/docs/suche-pruefsatz.json` (PR 14) als Tests mit erfundenen Einträgen grün; bestehende Such-Tests grün. |
| Eingaben | `GermanFoodSearch` (rszyxa), Basis-Liste der Grundlebensmittel (`--basis-liste`, fehlt noch). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | A-2026-12-05-16 (PR 14), GP-0008 (Grundlebensmittel-Liste) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:14 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/85 (an rszyxa, Kopf b1a6f262, CI grün: „Executed 1127 tests, with 1 test skipped and 0 failures“; nur 3 Dateien). `GermanFoodSearch.rank` hat jetzt den Wert `grundlebensmittel`: genauer Treffer zuerst, dann Regel A (Eingabe = Name oder Suchwort eines Grundlebensmittels, Eintragsname vor Komma/Klammer gehört dazu), dann Regel B (Oberbegriff am Wortende, ab 4 Buchstaben). Es wird nur umsortiert. Ohne Liste bleibt alles wie bisher. Suchwort „Rahm“ bei Schlagsahne ergänzt (Fall s175). Tests `Z2SucheGrundlebensmittelTests` (7): alle 18 Fallen-Fälle grün. Befunde: (1) Die App nutzt `rank` noch nicht (BLS fehlt, D20), die Liste ist absichtlich nicht Standard, weil der alte Test „brot“ sonst rot wird. (2) Bei s066, s120, s169 und s175 ist der erwartete Eintrag erfunden. Mit echten BLS-Namen braucht es eine Synonym-Suche (eigenes Paket). (3) Regel A greift nicht bei Namen ohne Komma wie „Weizenmehl Type 550“; mit echten BLS-Namen prüfen. (4) Prüfsatz-Fehler s066: „Schokolade“ enthält nicht „cola“. |

Vorgeschlagen von Zugang 2 am 5.12.2026.
Angenommen von Zugang 1 am 5.12.2026 23:20 UTC.

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 05:46 UTC.
