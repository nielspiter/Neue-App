# Neue App auf dem Kern hinzufügen

Jede App besteht aus einem **Rezept** (Name, Farben, Fragebogen, Bezahlseite, KI-Anleitung) und
**eigenen Ansichten** für Ergebnis, Start, Verlauf und Fortschritt. Alles andere kommt aus dem Kern
`Packages/PhotoCore`. Vorlage: `Apps/Restlos` (kleiner) oder `Apps/GainPlate` (umfangreicher).

## Checkliste (ca. 2 bis 5 Arbeitssitzungen)

1. **Echten eigenen Nutzen festlegen.** Apple lehnt Apps ab, die sich nur in Farbe und Name unterscheiden
   (Regel 4.3). Eigene Zielgruppe, eigene Ergebnis-Ansicht, eigene Funktionen.
2. **KI-Rezept im Proxy:** `proxy/src/recipes/<id>.ts` anlegen (Vorlage `fridge.ts`): `id`, JSON-Schema
   (streng, alle Felder Pflicht), System-Anleitung, Nutzertext aus dem Kontext. In `proxy/src/recipes/index.ts`
   eintragen. `cd proxy && npm test` muss grün sein.
3. **App-Ordner kopieren:** `cp -R Apps/Restlos Apps/<Name>`, dann:
   - `project.yml`: Name, `PRODUCT_BUNDLE_IDENTIFIER` (`com.nielspiter.<name>`), Kamera-Text.
   - `Sources/Recipe.swift`: `appID` (= Proxy-ID), `Theme` (eigene Farben, `fontDesign`, Radius, Kamera-Symbol),
     `AppConfig` (Name, Abo-IDs `<name>.premium.yearly/monthly/weekly`, Datenschutz-Links, Mindestalter,
     Gesundheits-Hinweise), Fragebogen, Bezahlseite, Abzeichen, Analyse-Texte.
   - `Sources/Models.swift`: `Codable`-Typ passend zum Proxy-Schema (snake_case über `CodingKeys`), SwiftData-Modelle.
   - `Sources/Views/*`: Ergebnis-Ansicht und Tabs. Bausteine aus dem Kern nutzen: `Card`, `StatTile`,
     `ProgressRing`, `RoadmapView` (Fahrplan), `BadgeGrid`, `CountUp`, `ConfettiView`, `InfoPill`, `EmptyStateView`.
   - `Resources/DemoXYZ.json`: Beispiel-Ergebnis für den Demo-Modus (im App-Init laden).
   - `Resources/<de|en>.lproj/Localizable.strings` und `InfoPlist.strings`: alle Texte (über `T("schlüssel")`).
   - App-Symbol: `python3 scripts/make_icon.py Apps/<Name>/Resources/Assets.xcassets/AppIcon.appiconset/icon.png <farbe1> <farbe2> <motiv>`
     (neues Motiv in `scripts/make_icon.py` ergänzen) und `AccentColor` anpassen.
   - `Tests/`: mindestens ein Test, dass das Demo-JSON dekodiert.
4. **Datenschutzseiten:** `docs/<name>/privacy.html` und `support.html` (Vorlage kopieren).
5. **Prüfen:** `python3 scripts/check_strings.py`. Hochladen: CI baut und testet jede App unter `Apps/` automatisch.
6. **Niels' Teil** (siehe `docs/EINRICHTUNG.md` 1c, 1d, 1f): App-ID, App in App Store Connect, drei Abos.
7. **TestFlight:** Workflow „TestFlight“ mit dem Ordnernamen starten.

## Regeln

- Nutzerdaten nur auf dem Gerät (SwiftData/UserDefaults). Kein Konto, kein Server-Speicher.
- Der Nutzer weiß immer, was als Nächstes kommt: jede Ansicht hat einen klaren nächsten Schritt.
- Bezahlseite ehrlich: Preis, Laufzeit, Schließen-Knopf sichtbar. Keine erfundenen Bewertungen.
- Gesundheit: Mindestalter, „keine medizinische Beratung“, Hilfe-Adressen (`showsEatingDisorderHelp`).
- Texte immer in Deutsch und Englisch.
- Am Kern nur allgemeine Verbesserungen; App-Spezifisches gehört in die App.
