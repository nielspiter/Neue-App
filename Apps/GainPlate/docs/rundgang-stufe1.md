# GainPlate: automatischer Technik-Rundgang Stufe 1 (Simulator)

Messlatte A19 (Technik-Rundgang), Paket GP-0278. Test: `UITests/RundgangStufe1UITests.swift` (eigenes Ziel
`GainPlateUITests`, nur auf Nachweis-Zweigen). **Simulator der CI, nicht am Gerät.**

## Ablauf

Neue Oberfläche, Stufe 1 (ohne `-surfaceStage2`), Beispieldaten (`-seedDemo YES -shotStage 2`), Deutsch. Je Aussehen ein
frischer Start: hell, dunkel (`XCUIDevice.appearance`), größte Schrift (`AccessibilityXXXL`). Schritte:

1. Heute (Reiter „Heute“ sichtbar)
2. Plus-Blatt („Essen fotografieren“ in der Mitte → Blatt „Eintragen“)
3. Fortschritt (Reiter)
4. Profil (Reiter, Zeile „Meine Angaben“ sichtbar)

Geprüft wird: Die App bleibt im Vordergrund (kein Absturz), und jeder Bildschirm ist erreichbar. Zu jedem Schritt gibt es ein
Bildschirmfoto als Anhang (`privat-rundgang-<aussehen>-<schritt>`, nur im xcresult). Die Bedienhilfen-Prüfung steht getrennt in
`BedienhilfenAuditUITests` (siehe `docs/bedienhilfen-pruefung-2026-12-09.md`).

## Ergebnis

| Lauf | Stand | hell | dunkel | größte Schrift | Absturz |
| --- | --- | --- | --- | --- | --- |
| 48243165059 (`claude/gp-0278-lauf`) | rszyxa + GP-0275 bis 0278 | 4 von 4 | 4 von 4 | 4 von 4 | keiner |

In diesem Lauf hat der Rundgang zusätzlich die Bedienhilfen geprüft und war deshalb rot (196 Meldungen, fast alle aus der
Menüleiste des Kerns und „Dynamic Type partially unsupported“ der Wochenleiste). Diese Prüfung ist seitdem nur noch im
Audit-Test, damit Meldungen nicht doppelt erscheinen.

## Grenzen

- Nicht am Gerät, keine echte Kamera, kein Netz (Beispieldaten).
- Stufe 1 deckt nicht die Stufe-2-Bildschirme ab (dafür Tipp-Test, Audit und Belegfotos).
- Kein Vergleich mit anderen Apps.
