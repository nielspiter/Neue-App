# Prüfung der E-Rechnungen (XRechnung 3.0, Syntax CII) – 16.12.2026

Prüfprogramm: Mustang-CLI 2.27.0 (Maven Central, org.mustangproject), enthält die Schematron-Regeln EN 16931 (CII) und XRechnung 3.0.
Der KoSIT-Prüfer selbst war hier nicht ladbar (GitHub-Downloads gesperrt); Mustang nutzt dieselben Regelwerke.
Quelle der Dateien: Test `ZZXRechnungExportTests` im Prüflauf 49789347003 (Bau + 40 Tests grün), aus dem Protokoll entnommen.

| Datei | Inhalt | Ergebnis |
|---|---|---|
| standard.xml | Rechnung mit 19 % und 7 %, Leistungsdatum, Zahlungsziel, IBAN | gültig (valid), 0 Fehler |
| rabatt-teilzahlung.xml | dazu 3 % Rabatt und eine Teilzahlung | gültig (valid), 0 Fehler |
| kleinunternehmer.xml | § 19 UStG ohne USt-IdNr. | erst **ungültig** (BR-CO-26: Verkäufer-Kennung fehlt) → in `XRechnung.swift` behoben (Steuernummer als Kennung BT-29), Datei mit Korrektur: gültig |
| storno.xml | Stornorechnung (Typ 381) mit Verweis auf RE-2026-014 (17.12., Lauf 49953884039) | gültig (valid), 0 Fehler |

Nachprüfen: `java -jar Mustang-CLI-2.27.0.jar --action validate --source <datei>.xml`.
Keine rechtliche Zusage: Die Dateien entsprechen den Prüfregeln; steuerliche Fragen klärt der Steuerberater.
