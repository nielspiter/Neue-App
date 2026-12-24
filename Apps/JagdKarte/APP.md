# Jagd-Karte

**Zweck:** Das eigene Revier mit Grenze, Hochsitzen, Strecke und Sichtungen auf einer Apple-Karte im iPhone; vor dem Ansitz
zeigt die App, welcher Sitz zum Wind passt, dazu Büchsenlicht und Mond. Kein Konto, alle Einträge nur auf dem Gerät.

**Zielgruppe:** Jägerinnen und Jäger in Deutschland, Österreich und der Schweiz: Pächter, Begehungsscheininhaber, Jungjäger.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/JagdKarte` / „Jagd-Karte“ (Arbeitsname, Marke prüfen) |
| Bundle-ID | `com.nielspiter.jagdkarte` |
| Proxy-ID | keine (`jagdkarte` nur als Kennung im Kern; keine KI, kein Proxy-Rezept) |
| Abos | `jagdkarte.premium.yearly` (Vorschlag 22,99 €, 7 Tage gratis), `jagdkarte.premium.monthly` (2,99 €); **kein Wochenabo** |
| Preis-Grund | Preis-Regel: Leitbild Jagdgefährte PLUS 24,99 €/Jahr (hunterco.de/pricing, 14.12.2026), bis 10 % darunter; Umfeld Waidly einmalig 12,99 €, onX 34,99 $/Jahr |
| Gratis | 1 Revier, 8 Einrichtungen, Strecke und Sichtungen unbegrenzt, „Welcher Sitz passt heute?“, Streckenliste als Text |
| Premium | unbegrenzt Reviere und Einrichtungen, Strecke je Sitz, Streckenliste als Tabelle (CSV); Wind aus Apple Wetter ist gratis |
| Aufbau (Vorschlag für `docs/VARIANTEN.md`) | dock · segments · tiles · mittig · planThenMain · comparison · calm · none · cards · outlined · capsule, solid · grouped · default, bold (Abstand zu den vergebenen Zeilen neu prüfen); strenge Gestaltung `system = .premium` |
| Schrift | Public Sans, zwei Schnitte (SIL Open Font License, `Resources/Fonts/PublicSans-OFL.txt`) |
| Farben | Tinte fast Schwarz `#111214` für Knöpfe, Warnwesten-Gelb nur als kleine Fläche; Ampel `#00472E` · `#A26800` · `#AD0A22` |
| Leitbild | Jagdgefährte (DACH), Abgleich onX Hunt, Gegner Waidly (`LEITBILD.md`); Entwürfe `entwuerfe/`, Seite https://claude.ai/artifact/EC5T4SgGJZWNZYGr4n7igT |

## Eigener Nutzen (Apple 4.3)
- **„Welcher Sitz passt heute?“:** Wind gegen die guten Windrichtungen jedes Sitzes, grün/gelb/rot auf der Karte und als Liste mit Begründung; Witterungspfeil am Sitz.
- **Büchsenlicht, Nachtzeit (§ 19 BJagdG), Mondphase, Mondauf- und -untergang auf dem Gerät gerechnet**, ohne Netz.
- **Sitz-Karte:** Entfernungsringe 100/200/300 m, letzte Erlegung und Sichtung am Sitz, „Abschuss hier“.
- **Strecke nach Jagdjahr** mit weidmännischen Namen (Rehbock, Ricke, Überläufer …), Balken je Wildart, Streckenliste als Vorlage.
- **Strecke je Sitz** (Premium) aus eigenen Einträgen.

## Datenblatt
Nichts wird an eigene Server gesendet. Standort nur auf dem Gerät. Kartenbild von Apple-Karten (Apple lädt Ausschnitte).
Keine KI, keine Analyse-Dienste, kein Konto. `PrivacyInfo.xcprivacy`: keine gesammelten Daten.
Wind aus Apple Wetter (WeatherKit, Schalter „Wind aus Apple Wetter“, Vorgabe aus): nur dann geht der auf ~1 km gerundete Ort des Reviers an Apple;
Apple-Wetter-Hinweis (Logo + „Datenquellen“) wird angezeigt. In App Store Connect als „Standort (ungefähr), nicht verknüpft, App-Funktion“ angeben.

## Besonderheiten
- Keine Flurstücke, Eigentümer oder Katasterdaten (Rahmen der Steuerung 14.12.2026).
- Keine Offline-Kartenpakete (MapKit bietet das nicht); ehrlich auf Bezahlseite und Hilfe.
- Jagdzeiten erst mit geprüfter Tabelle (Quelle, Fassung, Prüfdatum je Land), bis dahin nicht angezeigt.
- Streckenliste ist eine Vorlage, keine Meldung an Behörden.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels). Name und Anschrift in `docs/jagdkarte/privacy.html`, Support-Adresse in `support.html` (Niels).
- App-ID und zwei Abos in App Store Connect (Niels, `docs/EINRICHTUNG.md`).

## Wünsche an den Kern
- `CoreSettingsView` ohne KI-Abschnitt für Apps ohne Foto-Auswertung (Jagd-Karte baut deshalb eine eigene Profilseite).
- `CoreServices` ohne `AnalysisClient`/`freeScans` für Apps ohne KI (heute `freeScans: 0`, `usesAI: false`, Client ungenutzt).
- Schließen-Kreuz der Bezahlseite wächst bei größter Schrift über seinen Kreis hinaus.
