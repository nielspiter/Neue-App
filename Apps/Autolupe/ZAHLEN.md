# Feste Zahlen in Autolupe – Quelle und Stand je Zeile

Jede Zahl, die die App ohne KI benutzt. Vor jeder neuen Fassung prüfen; Änderungen nur hier und in der genannten Code-Stelle.
„Zu prüfen“ = Annahme aus allgemeinem Wissen, vor der Veröffentlichung mit Quelle belegen (Hürde in koordination/HUERDEN.md).

| Zahl | Wert | Code-Stelle | Quelle | Stand | Status |
|---|---|---|---|---|---|
| Mindestprofil gesetzlich (DE) | 1,6 mm | `Rules.legalTreadMm` (Sources/Model/Inspection.swift) | StVZO § 36 Abs. 2 | 14.12.2026 | belegt (Gesetzestext) |
| Empfohlenes Profil Sommerreifen | 3,0 mm | `Rules.recommendedTreadMm` | ADAC „Profiltiefe: Test zeigt, wie gefährlich abgefahrene Reifen sind“ (adac.de/rund-ums-fahrzeug/ausstattung-technik-zubehoer/reifen/sicherheit/abgefahrene-reifen/): Sommerreifen ab 3 mm tauschen, Winterreifen unter 4 mm | 14.12.2026 | belegt |
| Übliche Laufleistung je Jahr | 9.000–13.500 km | `Rules.kmPerYear` | KBA „Verkehr in Kilometern“ 2024: Pkw im Mittel 12.309 km (Benziner ≈ 9.555, Diesel ≈ 16.984; berichtet von zdfheute/vision-mobility) | 14.12.2026 | belegt für Benziner/Mittel; **Lücke:** Diesel liegen darüber → Verbesserung: Spanne je Kraftstoff (Aufgabe), USA: FHWA nennt im Mittel rund 13.500 Meilen (≈ 21.700 km) im Jahr – vor US-Start mit aktueller Tabelle VM-1 belegen |
| Höchster Verhandlungsspielraum | 35 % des Angebotspreises | `Rules.maxDiscountShare` | eigene Festlegung: darüber ist es kein Rabatt mehr, sondern ein Fall für die Werkstatt | 14.12.2026 | Annahme (koordination/entscheidungen/fahrzeugcheck.md) |
| Gratis-Auswertungen je Station | 2 | `Rules.freeAnalysesPerStation` | eigene Festlegung (eine vollständige Besichtigung gratis) | 14.12.2026 | Annahme, Preisfrage beim Inhaber |
| Faire Grenze im Abo | 60 Auswertungen/Tag | `Rules.dailyAnalysisCap` | eigene Festlegung (4 volle Rundgänge à 12 Stationen + Wiederholungen) | 14.12.2026 | Annahme |
| Rundung Verhandlungsspanne | auf 50 € | `Rules.negotiation` | eigene Festlegung (keine Scheingenauigkeit) | 14.12.2026 | Annahme |
| Stationen für ein Urteil | 9 von 12, darunter Motorraum, Innenraum, Reifen | `Rules.conclusiveStations`, `keyStations` | eigene Festlegung: ohne diese drei fehlen die teuren und sicherheitswichtigen Mängel | 22.12.2026 | Annahme |
| Tacho weicht vom Inserat ab | mehr als 2.000 km und mehr als 3 % | `Rules.odometerConflict` | eigene Festlegung: gerundete Inserate und Fahrten während des Verkaufs lösen keinen Hinweis aus | 22.12.2026 | Annahme |
| Modelljahr aus Stelle 10 | nur Marken, die das Zeichen in Europa durchgehend setzen | `Manufacturer.usesYearCode` | ISO 3779 schreibt das Modelljahr nicht vor; bei anderen Marken keine Angabe statt eines falschen Jahres | 22.12.2026 | Markenliste vorsichtig gewählt, vor Ausbau je Marke belegen |
| Prüfziffer Stelle 9 | Gewichte 8-7-6-5-4-3-2-10-0-9-8-7-6-5-4-3-2, Rest 10 = X | `VIN.expectedCheckDigit` (Sources/Model/Vin.swift) | 49 CFR Part 565.15 (USA) | 14.12.2026 | belegt (Test mit Lehrbuch-Nummer) |
| Modelljahr-Zeichen Stelle 10 | A…Y, 1…9 ab 1980, 30-Jahre-Zyklus | `VIN.yearCodes` | 49 CFR Part 565.15, ISO 3779 | 14.12.2026 | belegt |
| Hersteller-Kennungen (WMI) | 69 Kennungen (EU, Asien, USA, Tesla-Werke) | `Manufacturer.table` | SAE-Zuteilung (WMI-Liste), ISO 3780 | 18.12.2026 | Stichprobe geprüft (Claude, 18.12.: alle 69 Zuordnungen plausibel, u. a. VR3/VR7 Stellantis-neu, XP7 Tesla Grünheide); amtliche SAE-Liste ist kostenpflichtig → unbekannte Kennungen zeigt die App ehrlich als „unbekannt“ |
| Werke VW-Konzern Stelle 11 | VW: W Wolfsburg, E Emden, H Hannover, P Zwickau; Audi: A Ingolstadt, N Neckarsulm, 1 Győr | `VIN.plants` | Herstellerangaben/Werkslisten | 18.12.2026 | Stichprobe geprüft (bekannte Zuordnungen); andere Werke werden nicht angezeigt statt geraten |
| Code-39-Vorsatz beim Scan | führendes „I“ bei 18 Zeichen | `VIN.candidates` (Sources/Model/VinScan.swift) | AIAG B-2 / US-Türschild-Praxis | 14.12.2026 | belegt (Test) |
