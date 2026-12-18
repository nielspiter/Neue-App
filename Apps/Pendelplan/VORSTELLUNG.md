# Alternio – Vorstellung (Stand 18.12.2026)

**Für wen:** Eltern, die getrennt leben und die Betreuung ihrer Kinder teilen.
**In einem Satz:** Alternio zeigt auf einen Blick, wo die Kinder heute sind, wann die nächste Übergabe ist und wer wem bei den Kinderkosten noch etwas schuldet – alles nur auf dem eigenen iPhone.

## Was die App kann
- **Heute:** „Leo und Mia sind bei dir.“ – dazu eine 14-Tage-Leiste in zwei Farben mit Übergabe-Zeit, die nächste Übergabe mit Mitbring-Liste und was noch offen ist.
- **Plan:** Betreuungsmodell aus Vorlagen (7-7, 2-2-5-5, 3-4-4-3, 5-2-2-5, jedes zweite Wochenende, eigenes), Tausch eintragen, Feiertage und Sommerferien des Bundeslands, Ferien hälftig teilen, als Kalenderdatei weitergeben.
- **Ausgaben:** Kinderkosten mit Aufteilung (halbe-halbe oder nach Einkommen), Ausgleich als eine Zahl, Abrechnung als PDF.
- **Foto → Termin/Ausgabe:** Elternbrief, Aushang oder Beleg fotografieren; die App schlägt Termine bzw. die Ausgabe vor, unsichere Stellen sind markiert.
- **Kinder:** Größen, Ärzte, Allergien, Medikamente, Schule, Notfallausweis.
- **Bericht:** PDF mit Prüfsumme für Gespräche (Jugendamt, Mediation) – „geordnet und nachvollziehbar“, keine Rechtsberatung.
- 8 Sprachen mit Sprachauswahl, Face-ID-Sperre, verschlüsselte Datensicherung, Dunkelmodus, große Schrift.

## Wichtigste Entscheidungen (Details: `BEGRUENDUNG.md`, Weg: `koordination/entscheidungen/eltern.md`)
1. **Keine Daten auf Servern, kein Abgleich mit dem anderen Elternteil** (Wunsch des Inhabers). Weitergeben nur selbst per PDF, Kalenderdatei oder Text. Unterschied zum Marktführer OurFamilyWizard, der Konto, Server und beide Abos verlangt.
2. **Design „Leicht Duo“:** weiß, Systemschrift, schwarze Knöpfe; zwei gleichwertige Farben (Aprikose = bei mir, Iris = beim anderen, zusätzlich schraffiert), damit keine Seite bevorzugt wirkt. Blindprüfung 82 von 100, vor zwei Alternativen.
3. **Name Alternio, Symbol „Pendel“** – dasselbe Bild wie die Leiste auf „Heute“.
4. **Preis:** Grundfunktionen gratis; Plus 3,99 €/Monat oder 29,99 €/Jahr mit 7 Tagen gratis, nur ein Elternteil zahlt.
5. **KI nur für Papiere**, nie für Kinderfotos; es gehen keine Namen oder Plan-Daten mit.

## Stand
- Gebaut und in der CI geprüft (Bau + alle Tests grün, Läufe 50255185932 und 50327500825), Bildschirmfotos in `docs/screenshots/Pendelplan-*.jpg`.
- **TestFlight:** Testversion **266** am 18.12.2026 hochgeladen (Lauf 50341002187; behebt den leeren Ausgaben-Bildschirm aus Version 262 und zeigt den Kalender mit zarten Flächen). Sie erscheint nach Apples Verarbeitung in der TestFlight-App auf dem iPhone.
- Vor der Einreichung offen (bei Niels): Abos anlegen, Markenprüfung, Ferien-Abgleich mit KMK, Kontaktdaten auf der Datenschutzseite, rechtliche Durchsicht der Texte.
