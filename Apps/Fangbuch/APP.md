# Fangbuch

**Zweck:** Fang fotografieren und sofort Fischart, geschätzte Länge und das Schonmaß der eigenen Region auf einem
digitalen Messbrett sehen, dann mit Gewässer und Köder ins persönliche Fangbuch eintragen.

**Zielgruppe:** Anglerinnen und Angler in Deutschland, Österreich und der Schweiz, vom Einsteiger mit frischem
Fischereischein bis zum Vereinsangler, der Fänge melden muss.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Fangbuch` / „Fangbuch“ |
| Bundle-ID | `com.nielspiter.fangbuch` |
| Proxy-ID | `fishing` (`proxy/src/recipes/fishing.ts`) |
| Abos | `fangbuch.premium.yearly` (Vorschlag 24,99 €, 3 Tage gratis), `fangbuch.premium.monthly` (4,99 €); bewusst **kein Wochenabo** |
| Gratis | 3 Fänge bestimmen; Fangbuch, Rekorde, Köder-Statistik und Fangliste bleiben ohne Abo nutzbar |
| Aufbau | Menü klassisch, Fragebogen mit Zähler, Zeilen, Titel mittig, Fragen → Plan → App (Bezahlseite erst nach den Gratis-Fängen, Messlatte A1), Bezahlseite „Vergleich“, Analyse mit kreisendem Ring, Rahmen mit Ecken, Fahrplan als Zeitleiste, Karten mit Rand, Knöpfe eckig mit Verlauf, Hintergrund gruppiert, Schrift normal/halbfett |
| Farben | Schilfoliv `#4D6A1F`, Blinker-Gold `#E0A21B` |

## Eigener Nutzen
- **Fangkarte mit Messbrett:** Länge als Balken auf einem Maßband, Schätzspanne dahinter, Schonmaß als rote Linie.
  Ampel in Farbe, gerechnet auf dem iPhone aus der geprüften Tabelle: maßig, knapp (nachmessen), bitte nachmessen, untermaßig, Schonzeit, ganzjährig geschont, Art bestätigen, Gewässer prüfen, nicht geprüft.
- **Art berichtigen:** Verwechslungsarten mit Unterscheidungsmerkmal als Knöpfe oder Auswahl aus der Artenliste; die Ampel rechnet sofort neu.
- **Geprüfte Regel-Tabellen** (`Sources/Rules.swift`): Bayern (AVBayFiG, Anlage) und Nordrhein-Westfalen (LFischVO), mit Quelle, Fassung und Prüfdatum 28.11.2026. Die KI liefert keine Regeln. Andere Regionen zeigen „nicht geprüft“. Tabelle bei jeder Verordnungsänderung neu prüfen.
- **Schonzeit-Erinnerungen** für die Zielfische (nur geprüfte Regionen).
- **Selbst nachgemessen:** Länge per Regler eintragen, die Einordnung rechnet auf dem iPhone sofort neu.
- **Region aus dem Fragebogen:** alle 16 Bundesländer, Österreich, Schweiz. Datum geht mit, damit die Schonzeit passt.
- **Zusatzfotos:** Foto auf dem Maßband (genauere Länge) und Detailfoto (sicherere Art).
- **Fangbuch** nach Angeltagen mit Gewässer, Köder, zurückgesetzt/entnommen, Filter nach Art, nachträglich änderbar.
- **Fangliste teilen:** Jahr je Gewässer und Art zusammengefasst (Anzahl, entnommen, Längen), z. B. für die Fangmeldung.
- **Rekorde je Art** mit Konfetti beim neuen persönlichen Rekord, **Köder-Statistik** (welcher Köder fängt welche Art).
- „Am Wasser“: Gewässer und Köder für heute einmal einstellen, jeder Fang übernimmt sie; Saisonziele als Zeitleiste.

## Besonderheiten
- Schonmaß und Schonzeit immer als Hinweis „ohne Gewähr, bitte selbst prüfen“; Gewässerordnung geht vor.
- Umgang mit dem Fisch: schonend zurücksetzen oder nach Tierschutz versorgen (sachlich, kurz).
- Länge, Gewicht und Art als Schätzung gekennzeichnet. Kein Mindestalter, kein Gesundheitsthema.
- Kein Standort-Zugriff: das Gewässer wird als Name eingetragen (weniger Berechtigungen, alles lokal).

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/fangbuch/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21).
- Tägliche Gratis-Auswertung statt fester Gesamtzahl (Messlatte B6.4).
