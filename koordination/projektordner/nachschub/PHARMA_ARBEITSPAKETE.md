# Arbeitspakete Pharmazie-Apps P1 bis P4 (15.12.2026)

**VERWORFEN (Inhaber 15.12.2026 22:19): nur Archiv, nicht bauen, nicht weiter planen.**

Annahme des Inhabers: Claude programmiert alles selbst (stärkstes Modell für Konzept und Prüfung), Lizenzen werden gekauft.
Design ist hier bewusst ausgeklammert. Zeiten = Arbeitstage Claude, grobe Schätzung. [I] = braucht den Inhaber (Geld, Vertrag, Recht).
**STANDBY (Inhaber 15.12.2026 21:21): nur Planung, kein Bau ohne ausdrückliches Ja.** Vor Bau: Standardabfrage `koordination/INNOVATIONS_CHECKLISTE.md`.

## Gemeinsame Grundlage für alle vier (einmal bauen)

| Nr. | Paket | Inhalt | Dauer |
|---|---|---|---|
| G1 | Einstufung Medizinprodukt [I] | je App Zweckbestimmung schreiben (was die App tut und was nicht); Klasse nach MDR Regel 11 einschätzen; Termin bei Regulatorik-Beratung | 3 Tage + Beratung |
| G2 | Datenquelle und Lizenz [I] | Anbieter für geprüfte Arzneimitteldaten vergleichen (Wechselwirkungen, Teilbarkeit, Verfügbarkeit, PZN); Angebot einholen, Vertrag | 3 Tage + Vertrag |
| G3 | Arzneimittel-Datenbaustein | Lizenzdaten einlesen, auf dem Gerät/vor Ort speichern, regelmäßig aktualisieren, Version und Datum anzeigen | 8 Tage |
| G4 | Medikament erkennen | Packung per Kamera (PZN, Barcode/Data-Matrix, Text), Eingabe per Name; Zuordnung zum Datenbaustein | 6 Tage |
| G5 | Regel- und Begründungsmaschine | prüft Fall gegen Daten, liefert Ampel, Begründung und Quelle; KI nur zum Erkennen und Formulieren, nie als Quelle | 8 Tage |
| G6 | Sicherheitsnetz | „Im Zweifel Apotheke fragen“, keine Antwort bei Unsicherheit, Protokoll jeder Antwort, Notfallhinweise | 3 Tage |
| G7 | Datenschutz | Gesundheitsdaten nur auf dem Gerät bzw. vor Ort; Einwilligung; Datenschutzerklärung; Löschen | 4 Tage |
| G8 | Fachliche Prüfung | Testkatalog mit 200 bis 500 Fällen, von Pharmazie geprüft (Inhaber + Apotheker); automatische Tests | 10 Tage + Prüfung [I] |
| G9 | Technische Akte | Unterlagen für die Zulassung: Risikoanalyse (ISO 14971), Software-Lebenszyklus (IEC 62304), Gebrauchstauglichkeit, Nachbeobachtung | 10 Tage (nur wenn Medizinprodukt) |

## P1 Essen-und-Medikamente-Abgleich

| Nr. | Paket | Dauer |
|---|---|---|
| P1.1 | Medikamentenliste des Nutzers (Scan, Einnahmezeiten) | 4 Tage |
| P1.2 | Essen erkennen: aus GainPlate übernehmen, Zutaten statt nur Kalorien | 5 Tage |
| P1.3 | Lebensmittel-Wechselwirkungen (Grapefruit, Milch/Calcium, Vitamin K, Alkohol, Tyramin …) als Regeln aus Lizenzdaten | 6 Tage |
| P1.4 | Stufe 1 ohne Zulassung: Nachschlagen „Was darf ich zu Medikament X nicht essen?“ | 4 Tage |
| P1.5 | Stufe 2 mit Zulassung: persönliche Warnung beim Mahlzeiten-Foto | 6 Tage + G9 |
| P1.6 | Test mit 10 bis 20 Nutzern (z. B. Angehörige) [I] | 10 Tage |

## P2 KI-Beratungshilfe für die Apotheke

| Nr. | Paket | Dauer |
|---|---|---|
| P2.1 | Wissensbasis aus geprüften Quellen (Leitlinien, Fachinfos, Lizenzdaten); nur eigene Texte, keine Fremdtexte kopieren | 10 Tage |
| P2.2 | Beratungsablauf: Beschwerde → Rückfragen → Warnzeichen (Arzt nötig?) → Empfehlung mit Quelle | 8 Tage |
| P2.3 | KI vor Ort/austauschbar (Apotheken-Gehirn-Regel: keine Cloud-Pflicht, keine Patientendaten nach außen) | 6 Tage |
| P2.4 | Einbau als Bereich ins Apotheken-Gehirn, Oberfläche nach `docs/Oberflaeche_Regeln.md` | 6 Tage |
| P2.5 | Praxistest in 2 bis 3 Apotheken (Pilotverbund Berlin/Schwerin) [I] | 20 Tage |

## P3 Tabletten-Check für Pflege

| Nr. | Paket | Dauer |
|---|---|---|
| P3.1 | Teilbarkeits-/Mörserdaten (Retard, magensaftresistent, Zytostatika, Hormone) aus Lizenz | 5 Tage |
| P3.2 | Alternativen vorschlagen (Saft, Tropfen, andere Form) aus Daten | 5 Tage |
| P3.3 | Bewohner-/Patientenliste für Heime, nur lokal | 5 Tage |
| P3.4 | Hinweise für Sonde und Schluckstörung | 3 Tage |
| P3.5 | Test mit einem Pflegedienst oder Heim [I] | 15 Tage |

## P4 Lieferengpass-Assistent

| Nr. | Paket | Dauer |
|---|---|---|
| P4.1 | Engpass-Daten einlesen (amtliche Engpassliste, Großhandels-Verfügbarkeit) [I für Großhandels-Zugang] | 6 Tage |
| P4.2 | Austausch-Suche: gleicher Wirkstoff, Stärke, Menge, Darreichungsform | 8 Tage |
| P4.3 | Austausch-Regeln (was ohne Arzt erlaubt ist, Rabattverträge), mit Quelle und Datum | 8 Tage |
| P4.4 | Arzt-Rückfrage vorbereiten (Fax/E-Mail-Text, Dokumentation) | 4 Tage |
| P4.5 | Einbau ins Apotheken-Gehirn (Warenwirtschafts-Spiegel lesen) | 6 Tage |
| P4.6 | Praxistest im Pilotverbund [I] | 20 Tage |

## Was nur der Inhaber kann (Geld, Verträge, Recht)

- Datenlizenz kaufen (G2), Großhandels- und Software-Schnittstellen vertraglich (P4.1, P2.4)
- Regulatorik-Beratung beauftragen, ggf. Prüfstelle (G1, G9)
- Fachliche Freigabe der Testfälle durch Apotheker (G8)
- Testpartner gewinnen: Apotheken, Pflegedienst/Heim (P2.5, P3.5, P4.6)
- Firma (UG) und App-Store-Konto, Förderantrag (EXIST über enaCom Uni Bonn)

## Grobe Gesamtschätzung (ohne Design)

- Gemeinsame Grundlage G1–G8: ca. 45 Arbeitstage Claude (G9 zusätzlich ca. 10, nur bei Zulassung)
- Je App zusätzlich ca. 20 bis 35 Arbeitstage plus Praxistest
- Fremdkosten: Datenlizenz einige tausend Euro pro Jahr; Regulatorik-Beratung einige tausend Euro; Zulassung Klasse IIa grob 50.000–150.000 Euro (nur wenn nötig)
- Empfohlene Reihenfolge: G1/G2 → G3–G8 → P2 und P4 (Apotheken-Gehirn, zahlende Kunden, kleineres Zulassungsrisiko) → P3 → P1
