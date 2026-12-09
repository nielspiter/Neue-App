# GainPlate: Bedienhilfen-Prüfung und Simulator-Rundgang (9.12.2026)

Stand: Zugang 1, Pakete GP-0275 bis GP-0280. Werkzeug: Apples `performAccessibilityAudit` (iOS 17) in UI-Tests
(`UITests/BedienhilfenAuditUITests.swift`, `RundgangStufe1UITests.swift`, `ExportOhneAboUITests.swift`,
`BeendenWaehrendAuswertungUITests.swift`, `FotoBisEintragUITests.swift`). Läufe nur auf Nachweis-Zweigen (UI-Ziel im
Test-Schema), nie im normalen CI-Bau. **Alles im Simulator der CI, nicht am Gerät.** Die Bildschirmfotos der Prüfung liegen
nur im xcresult des Laufs, das die CI nicht hochlädt; die Aussagen unten stützen sich auf die Meldungen im Protokoll.

## Läufe

| Lauf | Zweig | Ergebnis |
| --- | --- | --- |
| 48240171883 | `claude/gp-0276-lauf` | Tipp-Test grün (mit Scrollen, vor GP-0276); 4 Audit-Tests rot |
| 48243165059 | `claude/gp-0278-lauf` | Tipp-Test ohne Scrollen grün (Karte oben, GP-0276); Beenden-Test grün; Export-Test rot (Navigation im Test, behoben); Rundgang: 4 Bildschirme je Aussehen erreicht, kein Absturz, rot nur wegen Audit-Meldungen (Audit dort entfernt, doppelt) |
| 48249079864 | `claude/gp-0281-lauf` (rszyxa `83ded0cc` mit Kern-PR 557 + GP-0281) | Rundgang Stufe 1 grün; Audit weniger Meldungen: Bezahlseite 36 → 14, Kamera/Zustimmung 29 → 14, Heute mit Karte 90 → 44 (28 begründete Ausnahmen), Ergebnis 23 (3 Ausnahmen); Export-Test: Knopf erreicht, Teilen-Blatt nicht erkannt (Erkennung erweitert) |
| 48262997723 | `claude/gp-0284b-lauf` (rszyxa mit Kern-PR 562, GP-0284 vor dem Nachtrag) | 18 Tests, 5 übersprungen, rot nur die 4 Audit-Tests; Export ohne Abo grün (keine Bezahlseite, App bleibt vorn; Teilen-Blatt nur Hinweis), Tipp-Test grün (3 Tipps), Rundgang Stufe 1 grün (0 Mängel); Audit: Bezahlseite 16, Kamera/Zustimmung 12, Heute mit Karte 28 (+28 Ausnahmen), Ergebnis 25 (3 Ausnahmen) |
| 48278926363 | `claude/gp-0285-lauf` (Audit wartet, bis die Seite steht) | rot nur die 4 Audit-Tests; Bezahlseite 16 → 12, Kamera/Zustimmung 12 → 8; Kontrast-Meldungen bleiben auch nach dem Warten |
| 48289456924 | `claude/gp-0285-lauf` (Mengen-Knöpfe fest nach Schriftgröße) | Ergebnis 27 → 21, „Dynamic Type teilweise“ an den Mengen-Knöpfen weg (GP-0285, PR 574) |
| 48311789352 | `claude/gp-0286-lauf` (rszyxa mit Kern-Runde 4, PR 576, + GP-0286) | rot nur die 4 Audit-Tests; Tipp-Test wieder grün (ohne `isHittable`); Bezahlseite 2, Kamera/Zustimmung 3, Ergebnis 21 (+8 Hinweise), Heute mit Karte 28 (+28 Ausnahmen) |

## Bedienhilfen-Meldungen nach Herkunft

**Kern (`Packages/PhotoCore`, an den Kern-Strang weitergegeben):**
- Menüleiste (`TabShell`): „Heute“, „Fortschritt“, „Profil“: Kontrast und „Dynamic Type unsupported“.
- Kamera (`CaptureView`): Titel und Tipp auf dem Kamerabild: Kontrast; Tipp abgeschnitten.
- Zustimmungsseite: Bild ohne lesbaren Namen („checkmark.shield.fill“), Texte abgeschnitten.
- Bezahlseite (`PaywallView`): Kontrast, 6 zu kleine Tippflächen, abgeschnittene Sätze (Testzeit, Erinnerung Tag 13).

**GainPlate:**

| Meldung | Bewertung | Stand |
| --- | --- | --- |
| „Kalender“ auf Heute: Tippfläche zu klein | echt: Rahmen 44×44 ohne `contentShape` | **behoben** (GP-0280) |
| Foto-Karte: „Ins Tagebuch eintragen“ bei normaler Schrift außerhalb des Bildschirms | echt (Rückschritt am Hauptweg) | **behoben** (GP-0276: Karte in Stufe 2 oben, Hinweis unter den Knöpfen; Tipp-Test ohne Scrollen grün) |
| Wochenleiste: Tage und Zahlen „Dynamic Type partially unsupported“ | bewusst: `.dynamicTypeSize(...xxxLarge)`, sieben Kreise passen bei Bedienungshilfen-Größen nicht nebeneinander; jeder Tag hat einen eigenen Vorlesetext | **begründete Ausnahme** im Audit-Test (GP-0281, Absprache Koordinator): nur diese Elemente, nur diese Meldung, nur solange nicht abgeschnitten und Tippfläche ≥ 44 pt |
| Ergebnis-Seite: „Ins Tagebuch eintragen“ Dynamic Type begrenzt | bewusst: fester Fuß wächst nur bis xxxLarge, damit er den Inhalt nicht verdeckt | **begründete Ausnahme** wie oben (GP-0281) |
| Kontrast „failed“ bei Karte (Werte-Zeile, „Ansehen und eintragen“), Fett-Knöpfen „Nein/Etwas/Viel“, Grund- und Quellen-Zeile | **rechnerisch ok**: alle Farben fest und undurchsichtig (Knopf #111111 auf #FFFFFF ≈ 19:1, dunkel #FFFFFF auf #2C2C2E ≈ 14:1; Primärtext; secondaryText 5,3–8,2:1). Seit 48302276475 in hell und dunkel gleich gemeldet. Elemente unter fester Leiste zählen seit GP-0286 als Hinweis „[verdeckt]“ | offen bis zur Sichtprüfung im gebündelten Fotolauf; nicht auf Verdacht umgefärbt |
| „Text clipped“ bei den Mengen-Knöpfen „Etwa die Hälfte“, „Menge ändern“ | echt: `lineLimit(1)` in einer Reihe | **behoben** (GP-0282, dann GP-0284: eine Reihe nur, wenn alles ganz passt, sonst zwei mal zwei; in 48262997723 nicht mehr gemeldet) |
| „Dynamic Type partially unsupported“ bei „Etwa die Hälfte“, „Alles“, „Menge ändern“ (nur normale Größe) | echt: feste Zeilenzahl, dann feste Breite in der Reihe, dann `ViewThatFits` | **behoben** (GP-0285, PR 574): feste Anordnung nach Schriftgröße; in 48289456924 nicht mehr gemeldet |
| „Text clipped“ bei übrigen Texten (Fett-Hinweis, Mengen-Titel, „Foto-Entwurf“, „Für: Heute · …“, Karte, Datum) | im Code ohne feste Höhe oder Zeilengrenze (`fixedSize(vertical: true)`); vermutlich Text am Rand des sichtbaren Bereichs bzw. unter dem festen Fuß | offen bis Sichtprüfung |
| „Contrast nearly passed“ | nur Hinweis (Absprache Koordinator) | – |

## Kontrast rechnerisch (WCAG, Ziel ≥ 4,5:1)

| Farbpaar | hell | dunkel |
| --- | --- | --- |
| Haupttext auf Karte (`primaryText` auf `card`) | 18,88:1 | 17,01:1 |
| Nebentext Stufe 2 auf Karte (`secondaryText` 0x65656A / 0xA1A1A6) | 5,80:1 | 6,61:1 |
| Nebentext auf Hintergrund | 5,28:1 | 8,16:1 |
| Zweitknopf (`secondaryButtonText` auf `secondaryButtonFill`) | 18,88:1 | 13,94:1 |
| Hauptknopf | 18,88:1 | 18,88:1 |
| Fett-Knöpfe (`Color.primary` auf `tertiarySystemFill`, ungewählt) | etwa 18:1 (Systemfarben) | etwa 15:1 |

## Weitere Simulator-Belege (nicht Gerät)

- **Tipps (Nr. 33, G-23):** Foto = 3 (UI-Test mit Grenze 3, ohne Scrollen), Lauf 48243165059.
- **Beenden während der Auswertung (U-1):** Foto auslösen, App beenden, neu starten: keine doppelte Karte, keine Karte
  „läuft“ ohne Auswertung, kein Eintrag ohne Tipp, Tagessumme unverändert. Grün in Lauf 48243165059.
- **Datenblatt-Mitschnitt (V1/X6):** in der normalen CI schon vorhanden (`Tests/DataSheetTests.swift`,
  `Tests/Z2Gp0250DataSheetConsentTests.swift`, `Tests/DepthSensorTests.swift` für `scene_size`).
- **Export ohne Abo (A17):** Test gebaut; der erste Lauf scheiterte an der Navigation im Test (Seite „Export“), Ergebnis
  folgt im nächsten Lauf.
- **Zeit Foto bis Tagebuch (A16):** Der Tipp-Test schreibt die Sekunden ins QA-Protokoll (Simulator, mit Wartezeiten des
  Tests); kein Vergleich mit anderen Apps.
