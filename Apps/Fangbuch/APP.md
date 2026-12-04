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
| Abos | `fangbuch.premium.yearly` (29,99 €, 7 Tage gratis), `fangbuch.premium.monthly` (3,99 €); von Claude entschieden am 4.12.2026 nach Regel des Inhabers, umkehrbar, siehe `STORE.md`; bewusst **kein Wochenabo** |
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
- **Angeltage ohne Fang** („Heute ohne Fang eintragen“) und **Erfolgsquote**; **Deine Gewässer** mit Fängen, Angeltagen, häufigster Art und (nur bei bekanntem Ort, nur auf Tipp) Apple Karten.
- **Fangbuch als Tabelle** (CSV, Profil → Deine Daten), ohne Ort und Fotos; unsichere Art und geschätzte Länge bleiben markiert.
- **Rekorde je Art** mit Konfetti beim neuen persönlichen Rekord, **Köder-Statistik** (welcher Köder fängt welche Art).
- „Am Wasser“: Gewässer und Köder für heute einmal einstellen, jeder Fang übernimmt sie; Saisonziele als Zeitleiste.

## Besonderheiten
- Schonmaß und Schonzeit immer als Hinweis „ohne Gewähr, bitte selbst prüfen“; Gewässerordnung geht vor.
- Umgang mit dem Fisch: schonend zurücksetzen oder nach Tierschutz versorgen (sachlich, kurz).
- Länge, Gewicht und Art als Schätzung gekennzeichnet. Kein Mindestalter, kein Gesundheitsthema.
- Standort nur „beim Verwenden“ und nur für das Wetter zu einem frischen Fang: ungefährer Ort (auf etwa 1 km gerundet) an Apples Wetterdienst. Das Gewässer wird als Name eingetragen. Ohne Erlaubnis: Wetter von Hand.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/fangbuch/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Familien-Baustein (Fangbuch ist Champion der Familie mit Entdeckerfuchs)

Aus Fangbuch soll ein Kern-Baustein **„Fundbuch“** werden, den Entdeckerfuchs (Natur-Funde: Pflanzen, Tiere, Pilze) übernimmt.
Er entsteht erst, wenn Fangbuch fertig ist (nach Wiederwert, Rotstift, GainPlate), und wird nicht von den Geschwistern nachgebaut.

| Teil | Heute in Fangbuch | Was der Baustein werden soll |
| --- | --- | --- |
| Fundbuch | `Catch` (SwiftData), `LogView`, `CatchDetailView` | Eintrag mit Foto, Art (bestätigt oder geschätzt), Maß, Ort-Name, Notiz, Datum, Wetter; Liste mit Suche und Filter nach Art und Ort |
| Verlauf | `CatchInsights` (Rekorde, Tageszeit, Monat, Mond, Luftdruck), `RecordsView` | Auswertung je Art und Zeit, Rekorde, Abzeichen; app-eigene Kennzahlen als Erweiterung |
| Teilen | `Catch.shareText`, ShareLink im Detail, Jahresliste | Eintrag mit Foto teilen (nie Koordinaten), Jahres- oder Sammelliste als Text/PDF |
| Wetter zum Fund | `CatchWeather` (WeatherKit, gerundeter Ort, nur lokal) | einmal beim Speichern, mit Eingabe von Hand als Rückfall |
| Regel-Ampel | `Rules.swift` (Tabellen mit Quelle und Ablaufdatum) | bleibt app-eigen (Entdeckerfuchs: z. B. geschützte Arten), nur die Form „Tabelle mit Ablaufdatum“ wird geteilt |

Trennlinie im Code: alles Fisch-Spezifische (Arten, Schonmaß, Köder, Montage) steckt in `Fish.swift`, `Rules.swift` und den
Ansichten; `CatchInsights`, `CatchWeather` und das Teilen hängen nur an Datum, Art-Namen, Länge und Wetter und lassen sich
herauslösen.

## Wünsche an den Kern / Apple-Einrichtung
- **Apple-Einrichtung (erledigt 28.11.2026):** Die App-ID `com.nielspiter.fangbuch` hat die Fähigkeit **WeatherKit**.
  `project.yml` setzt `FANGBUCH_WEATHERKIT: "YES"` und `CODE_SIGN_ENTITLEMENTS: Config/WeatherKit.entitlements`.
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

Wetter zum Fang (WeatherKit): beim Speichern eines Fangs, der gerade passiert,
geht **einmal** der ungefähre Ort (auf etwa 1 km gerundet, Freigabe „beim Benutzen“) an Apples Wetterdienst (WeatherKit).
Zurück kommen Temperatur, Luftdruck, Luftdruck-Verlauf und Himmel. Ort und Wetter werden nur im Fang auf dem iPhone
gespeichert. Ohne Freigabe oder ohne Netz trägt der Nutzer das Wetter selbst ein; dann verlässt nichts das iPhone.

Apple Karten: Nur wenn du in „Deine Gewässer“ auf das Karten-Zeichen tippst, öffnet Apple Karten mit dem Gewässernamen und dem ungefähren Ort (Mittel der gespeicherten Fangorte, auf etwa 1 km gerundet; Test `testWaterMapUsesRoundedPlaceOnlyWhenKnown`). Ohne Tipp geht nichts an Apple Karten. Die Tabelle zum Teilen enthält keinen Ort (Test `testTableKeepsUncertaintyAndNoLocation`).

Nicht gesendet: Gewässername, Standort an den KI-Dienst, Fangbuch, Länge von Hand, Köder, Regeln. Die Ampel rechnet das iPhone.
Bundesland und Zielfische färben nur die Wahrscheinlichkeit der Art, nicht das Urteil; die Regel kommt aus der Tabelle.
