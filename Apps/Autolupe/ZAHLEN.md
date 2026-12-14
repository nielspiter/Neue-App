# Feste Zahlen in Autolupe – Quelle und Stand je Zeile

Jede Zahl, die die App ohne KI benutzt. Vor jeder neuen Fassung prüfen; Änderungen nur hier und in der genannten Code-Stelle.
„Zu prüfen“ = Annahme aus allgemeinem Wissen, vor der Veröffentlichung mit Quelle belegen (Hürde in koordination/HUERDEN.md).

| Zahl | Wert | Code-Stelle | Quelle | Stand | Status |
|---|---|---|---|---|---|
| Mindestprofil gesetzlich (DE) | 1,6 mm | `Rules.legalTreadMm` (Sources/Model/Inspection.swift) | StVZO § 36 Abs. 2 | 14.12.2026 | belegt (Gesetzestext) |
| Empfohlenes Profil Sommerreifen | 3,0 mm | `Rules.recommendedTreadMm` | ADAC-Reifentests/Ratgeber „Profiltiefe“ | 14.12.2026 | zu prüfen (Link mit Datum nachtragen) |
| Übliche Laufleistung je Jahr | 9.000–13.500 km | `Rules.kmPerYear` | KBA „Verkehr in Kilometern“ (Mittel Pkw etwa 12.000 km/Jahr), Spanne als Faustregel ±25 % | 14.12.2026 | zu prüfen (aktuelle KBA-Zahl eintragen; USA: FHWA etwa 13.500 mi) |
| Höchster Verhandlungsspielraum | 35 % des Angebotspreises | `Rules.maxDiscountShare` | eigene Festlegung: darüber ist es kein Rabatt mehr, sondern ein Fall für die Werkstatt | 14.12.2026 | Annahme (koordination/entscheidungen/fahrzeugcheck.md) |
| Gratis-Auswertungen je Station | 2 | `Rules.freeAnalysesPerStation` | eigene Festlegung (eine vollständige Besichtigung gratis) | 14.12.2026 | Annahme, Preisfrage beim Inhaber |
| Faire Grenze im Abo | 60 Auswertungen/Tag | `Rules.dailyAnalysisCap` | eigene Festlegung (4 volle Rundgänge à 12 Stationen + Wiederholungen) | 14.12.2026 | Annahme |
| Rundung Verhandlungsspanne | auf 50 € | `Rules.negotiation` | eigene Festlegung (keine Scheingenauigkeit) | 14.12.2026 | Annahme |
| Prüfziffer Stelle 9 | Gewichte 8-7-6-5-4-3-2-10-0-9-8-7-6-5-4-3-2, Rest 10 = X | `VIN.expectedCheckDigit` (Sources/Model/Vin.swift) | 49 CFR Part 565.15 (USA) | 14.12.2026 | belegt (Test mit Lehrbuch-Nummer) |
| Modelljahr-Zeichen Stelle 10 | A…Y, 1…9 ab 1980, 30-Jahre-Zyklus | `VIN.yearCodes` | 49 CFR Part 565.15, ISO 3779 | 14.12.2026 | belegt |
| Hersteller-Kennungen (WMI) | 18 Kennungen | `Manufacturer.table` | SAE-Zuteilung (WMI-Liste), ISO 3780 | 12/2026 | zu prüfen (gegen aktuelle SAE/NHTSA-Liste abgleichen, Lücken ergänzen) |
| Werke VW-Konzern Stelle 11 | Werkcodes | `VIN.plantName` | Herstellerangaben/Werkslisten | 12/2026 | zu prüfen |
| Code-39-Vorsatz beim Scan | führendes „I“ bei 18 Zeichen | `VIN.candidates` (Sources/Model/VinScan.swift) | AIAG B-2 / US-Türschild-Praxis | 14.12.2026 | belegt (Test) |
