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
- **Geprüfte Regel-Tabellen** (`Sources/Rules.swift`): Bayern (AVBayFiG, Anlage), Baden-Württemberg (LFischVO § 1), Hessen (HFischV §§ 1–2, mit Entnahmefenstern), Niedersachsen (Binnenfischereiordnung) und Nordrhein-Westfalen (LFischVO), mit Quelle, Fassung und Prüfdatum 28.11.2026. Die KI liefert keine Regeln. Andere Regionen zeigen „nicht geprüft“. Tabelle bei jeder Verordnungsänderung neu prüfen.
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

## Wünsche an den Kern / Apple-Einrichtung
- **Apple-Einrichtung:** Die App-ID `com.nielspiter.fangbuch` braucht die Fähigkeit **WeatherKit** (im Apple-Entwicklerkonto
  bei der App-ID anhaken, dazu WeatherKit unter „Services“). Danach in `project.yml` `FANGBUCH_WEATHERKIT: "YES"` setzen und
  `CODE_SIGN_ENTITLEMENTS: Config/WeatherKit.entitlements` ergänzen. Bis dahin ist das automatische Wetter aus, der Upload
  scheitert nicht, und Wetter lässt sich von Hand eintragen.
- Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21).
- Tägliche Gratis-Auswertung statt fester Gesamtzahl (Messlatte B6.4).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung wird nach der Zustimmung (Kern) bei jedem Foto an den Vermittler
(Cloudflare Workers) und von dort an den KI-Dienst (derzeit OpenAI) gesendet:

| Feld | Inhalt | Wann |
| --- | --- | --- |
| Fotos | 1 bis 4 verkleinerte JPEGs des Fangs (ohne Ortsangaben laut Kern, noch zu prüfen) | bei jeder Auswertung |
| app, locale, region | `fishing`, Sprache, Land des Geräts | bei jeder Auswertung |
| context.state | gewähltes Bundesland oder Land (Name) | bei jeder Auswertung |
| context.targets | Kennungen der Zielfische, z. B. `pike, zander` | wenn gewählt |
| context.description | eingetippte Notiz | nur wenn eingetippt |

Wetter zum Fang (erst aktiv, wenn WeatherKit freigeschaltet ist): beim Speichern eines Fangs, der gerade passiert,
geht **einmal** der ungefähre Ort (auf etwa 1 km gerundet, Freigabe „beim Benutzen“) an Apples Wetterdienst (WeatherKit).
Zurück kommen Temperatur, Luftdruck, Luftdruck-Verlauf und Himmel. Ort und Wetter werden nur im Fang auf dem iPhone
gespeichert. Ohne Freigabe oder ohne Netz trägt der Nutzer das Wetter selbst ein; dann verlässt nichts das iPhone.

Nicht gesendet: Gewässername, Standort an den KI-Dienst, Fangbuch, Länge von Hand, Köder, Regeln. Die Ampel rechnet das iPhone.
Bundesland und Zielfische färben nur die Wahrscheinlichkeit der Art, nicht das Urteil; die Regel kommt aus der Tabelle.
