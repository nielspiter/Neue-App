# Pulsbuch

**Zweck:** Blutdruck, Puls und auf Wunsch Gewicht in Sekunden eintragen, Verlauf und Mittelwerte sehen und dem Arzt einen
Bericht (PDF/CSV) mitgeben. Nur Tagebuch: misst nicht, deutet nicht, ersetzt keinen Arzt (kein Medizinprodukt).

**Zielgruppe:** Erwachsene, die auf Rat ihres Arztes regelmäßig Blutdruck messen, und Angehörige, die Werte für sie führen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Pulsbuch` / „TensiNote“ (seit 23.12., Markenprüfung vor Veröffentlichung) |
| Bundle-ID | `com.nielspiter.pulsbuch` |
| Proxy-ID | keine (keine KI-Auswertung) |
| Abos | `pulsbuch.premium.yearly` 39,99 € (7 Tage gratis), `pulsbuch.premium.monthly` 6,99 €; **kein Wochenabo** |
| Gratis | eintragen ohne Grenze, Verlauf, Filter, Diagramm 30 Tage, Arzt-Bericht PDF/CSV, Erinnerungen, Apple Health |
| Abo | mehrere Personen, Vergleich mit dem Zeitraum davor (morgens/abends), 90 Tage/alles im Diagramm |
| Aufbau | Wort-Leiste Heute · Verlauf · Bericht, Einstellungen oben rechts; Eintragen als ein Knopf unten; Fragen → Plan → App; eigene Bezahlseite (`OfferView`) |
| Eigenes Bild | „Der Strich“ vom oberen zum unteren Wert, mit beiden Zahlen: Heute, Eintragen, Verlauf, Bericht, PDF, Bezahlseite, Leiste (`Sources/Views/Pressure.swift`) |
| Farben | kühl-heller Grund, Akzent Himbeere, Messwerte neutral (`Sources/Views/Style.swift`) |

## Eigener Nutzen (Apple 4.3)
Schnellster Eintrage-Ablauf (3 Zahlen + 1 Tipp), Arzt-Bericht gratis, eigener Zielbereich statt fremder Ampel, keine Werbung,
kein Konto, alles lokal. Keine zweite Gesundheits-App mit gleichem Zweck im Portfolio.

## Restrisiko ohne Prüfung
Keine Aussage „gesund/krank“, keine Diagnose, keine Therapie-Empfehlung; Leitlinien-Farben nur auf Wunsch mit Quelle und
Satz „Orientierung, keine Diagnose“. Damit kein Medizinprodukt (MDR) – bleibt Einschätzung ohne Fachprüfung.

## Offene Punkte
- Name/Marke prüfen (Niels). Datenschutz/Impressum: Name und Anschrift (Niels).
- Apple Health: Fähigkeit HealthKit für die App-ID einschalten (vor dem ersten signierten Bau). Leitlinien-Farben: rechtliche Einschätzung offen, nicht gebaut.
- Nicht gebaut: Foto-Ablesen (Entscheidung), Medikamenten-Erinnerung, CSV-Einlesen, Widget/Watch, iCloud-Abgleich.
