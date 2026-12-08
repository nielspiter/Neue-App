# GainPlate: interner Umsetzungsplan (nur für Claude, nicht für Niels)

Gilt für: **GainPlate · Masterplan Nr. 1 · 8.12.2026 00:55** (`docs/masterplan/GainPlate-Masterplan.html`).
Bei jeder neuen Masterplan-Nummer wird diese Datei im selben Zug angepasst; die Nummer oben muss immer der neuesten entsprechen.
Mit Niels wird nie über diese Datei gesprochen, nur über Masterplan und Fragebogen.
Bauzweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`, Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`.

## Reihenfolge
1. **Rückbau (widerspricht E10, E12, E13)** – zuerst, je ein kleines Paket:
   - GP-0177 Tageswertung 1–10 weg (E10): `NewDayScore` (GP-0118) aus der Tagesübersicht entfernen, Texte und Tests mit; Hilfe/FAQ-Verweise prüfen.
   - GP-0178 Verbrannte Kalorien nicht aufs Tagesziel (E10): Option aus GP-0116 (`Z2Activity`, Frage „Verbrannte Kalorien zum Tagesziel?“, D47) entfernen bzw. fest aus; Anzeige „Verbrannt“ getrennt darf bleiben.
   - GP-0179 Natrium von den Kacheln (E12): Seite 2 der Wisch-Karten ohne Natrium (`Z2MicroRings`), Werte im Eintrag-Detail bleiben.
   - GP-0180 Plus-Blatt nur Mahlzeiten (E13): `Z2PlusSheet` Kacheln Foto, Strichcode, Suchen, Gemerkte; Training und Gewicht an anderen Ort (Vorschlag: Fortschritt › Gewicht-Karte „Eintragen“, Training als Zeile auf Heute/Fortschritt „Bewegung“), Zielgewicht unter Ziele.
   - Gesundheitswert je Mahlzeit (DA-Z2-0016 + Hilfe-Artikel GP-0156): **erst nach F1**, Rückbau-PR vorbereiten, aber zurückhalten (Eintrag in STATUS „Zurückhalten“).
2. **Neubau nach E11, E12, E14, E15**:
   - Kalender Woche ↔ Monat ↔ Jahr auf Heute, zoombar (E11); baut auf `Z2WeekRings`, `Z2MonthDots`.
   - Kacheln neu: Varianten als Artefakt für Block 1 (E12, F7), danach Bau der gewählten Variante.
   - Fortschritt Soll/Ist mit schraffiertem Abstand und Zukunft, Phasen (E14); Körperfett freiwillig (F11), baut auf GP-0171/GP-0176.
   - Wochen-Anpassung schlank mit Zähler bis zum ersten Abgleich (E15); Art nach F2.
3. **Einstieg und Bezahlen (E3–E6)**: Einstieg kürzen, Ziel zuerst, neutraler Ton, Probe-Foto raus, Testzeit 7 Tage; Bezahlseite ist Kern → nur über Kern-Strang, Preise nach F9 (nicht vor 12.12.).
4. **Foto und Genauigkeit (E7, E8)**: KI-Rückfragen auf das Nötigste (Proxy-Rezept), öffentlicher Foto-Satz für den Prüflauf (Lizenz prüfen), F5 Öl-Knopf.
5. **Lebensmittel (E9)**: BLS-Einspielung (D20) mit Niels' Ja.

## Zuordnung bisheriger Pakete
| Paket | Stand zum Masterplan |
|---|---|
| GP-0156 Hilfe-Artikel Gesundheitswert (PR 306, eingemischt) | widerspricht vermutlich (F1); Rückbau nach Antwort |
| GP-0168 Kaskade (Liste) | passt |
| GP-0169 iCloud-Bericht | passt zu F8 |
| GP-0171 Körperwerte, GP-0176 Taille ÷ Größe | passt zu E14/F11 |
| GP-0172 Erfassungsstand vergangener Tage | passt (kein Fasten als Kategorie: Wort „Fastentag“ taucht nicht auf, nur „nichts gegessen“) |
| GP-0173 Weitere Auswertungen | passt |
| GP-0174 Zahlenarme Ansicht | passt (Schutz) |
| GP-0175 Serie abschaltbar | passt |
| GP-0115 / PR 222 Abnehmen | E3 + F10, zurückgehalten |
| GP-0170 Preismodell | F9, nicht vor 12.12.; dabei E5 umsetzen: Testzeit heute 14 Tage (`Recipe.swift:42` `trialDays: 14`, `Config/Store.storekit` `P2W`, Tests `CareStateTests:194`, `PremiumGateTests:109`) → 7 Tage, auch in App Store Connect |
| E6 Probe-Foto | nichts zu tun: es gibt keinen Probe-Foto-Ablauf im Code (geprüft 8.12.) |
| GP-0177–0182 | Rückbau E10/E12/E13 und Neubau E11/E14 (Kalender, Soll/Ist), gebaut 8.12., in CI-Reihenfolge |

## Vorbereitung der Blöcke
- Block 1 (9.–13.12.): Fragebogen Durchlauf 1 mit F1–F12 (fertig: `docs/masterplan/fragebogen/GainPlate-Durchlauf-01.html`, Artefakt https://claude.ai/artifact/4kK17HVWn9vEr9CagcZR5m, Antworten in Sammlung `antworten`), Kachel-Varianten (E12, fertig: `docs/masterplan/fragebogen/GainPlate-Heute-Varianten.html`, Artefakt https://claude.ai/artifact/DLu5sL4BGxTZSMDay2ScLv, im Fragebogen als F7 A/B/C), Vorschlag Wochen-Anpassung (F2), Preis-Vorschlag (F9), Hinweis Guthaben KI-Prüflauf.
- Block 2 (19.–23.12.): Test-Fassung (TestFlight), Modellvergleich für F3.
- Block 4 (15.–20.1.): Ergebnis KI-Prüflauf auf einer Seite.

## Ablauf Fragebogen → neuer Masterplan
Wie Wiederwert: Antworten lesen, beantwortete Fragen als neue E-Nummern, Nummer +1 mit Zeitstempel, Verlauf-Kopie, Artefakt am selben Link, diese Datei anpassen, Niels Nummer und Änderung in einem Satz nennen.
