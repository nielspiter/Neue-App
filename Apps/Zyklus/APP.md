# Calendula (früher Zyklusbuch)

**Zweck:** Periode, Symptome und Stimmung in wenigen Tipps eintragen, die nächste Periode und die fruchtbaren Tage
geschätzt sehen und der Frauenärztin einen Bericht (PDF/CSV) mitgeben. Nur Tagebuch: keine Diagnose, nicht zur Verhütung
(kein Medizinprodukt). Endet beim positiven Schwangerschaftstest (Geschwister-App „Schwangerschaft“).

**Zielgruppe:** Frauen und Mädchen ab 16, die ihre Periode verfolgen; Paare mit Kinderwunsch.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zyklus` / „Calendula“ (Einigung Name 15.12.2026, entwuerfe/abstimmung.md; Marke Klasse 9/44 vor Veröffentlichung prüfen) |
| Bundle-ID | `com.nielspiter.zyklus` |
| Proxy-ID | keine (keine KI-Auswertung, kein Server) |
| Abos | `zyklus.premium.yearly` 35,99 € (7 Tage gratis), `zyklus.premium.monthly` 6,99 €; **kein Wochenabo** |
| Gratis | eintragen ohne Grenze, Kalender, Vorausschau, Erinnerungen, Bericht der letzten 3 Zyklen, CSV-Export |
| Abo | Muster rund um die Periode, Bericht über alle Zyklen |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Auswahl unter Ich → Sprache (sofort) |
| Aufbau | classic (ohne Mittelknopf) · counter · tiles · mittig · planThenMain · calm · calm · none · cards · filled · capsule, solid · grouped · default, semibold |
| Farben | hell (Weiß/kühles Grau), Ringelblumen-Orange #E27900 (Periode, Fläche), App-Knöpfe #F39320 mit dunkler Schrift, Text-Orange #9D4F00, Kern-Akzent #B35C00 mit weißer Schrift (Bezahlseite, Fragebogen; dunkel #F39320); eine Markenfarbe, seit 18.12. statt Koralle, seit 19.12. gelblicher (Blindtest v12); Himmelblau #3B8FE8 (fruchtbar), Eisprung #1D5FAF (Raute) – gültig: Sources/Recipe.swift (Palette) |

## Eigener Nutzen (Apple 4.3)
Nichts verlässt das iPhone (kein Konto, keine Cloud, keine Gemeinschaft), Bericht für die Frauenärztin (letzte 3 Zyklen gratis, alle mit Premium),
Periode in 1 Tipp, keine Kaufaufforderung vor dem ersten Eintrag. Klar getrennt von „Schwangerschaft“ (andere Lebensphase).

## Datenblatt
Perioden, Merkmale, Notizen, Temperaturen nur auf dem iPhone (SwiftData). Kein Server, keine KI, kein Konto.
Bericht verlässt das Gerät nur, wenn die Nutzerin ihn selbst teilt. `PrivacyInfo.xcprivacy`: keine erhobenen Daten.

## Restrisiko ohne Prüfung
Vorausschau nur nach dem Kalender, überall „geschätzt“ und „nicht zur Verhütung“; keine Krankheitsnamen. Damit kein
Medizinprodukt (MDR) – Einschätzung ohne Fachprüfung. Fruchtbare Tage hinter `FertileWindow.enabled` (vor Veröffentlichung
Ja des Inhabers, Frage `zyklus-fruchtbar`).

## Offene Punkte
- Name/Marke prüfen. Datenschutz-/Hilfeseiten unter `docs/zyklus/` (Name, Anschrift trägt der Inhaber ein).
- Apple Health (Zyklusprotokoll) in Runde 2, nur nach Zustimmung, auf dem Gerät.
