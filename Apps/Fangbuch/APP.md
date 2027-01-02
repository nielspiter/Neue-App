# Fangbuch

**Zweck:** Fang fotografieren und sofort Fischart, geschätzte Länge und das Schonmaß der eigenen Region auf einem
digitalen Messbrett sehen, dann mit Gewässer und Köder ins persönliche Fangbuch eintragen.

**Zielgruppe:** Anglerinnen und Angler in Deutschland, Österreich und der Schweiz, vom Einsteiger mit frischem
Fischereischein bis zum Vereinsangler, der Fänge melden muss.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Fangbuch` / „Finmetra“ (Name im Store und in der App) |
| Bundle-ID | `com.nielspiter.fangbuch` |
| Proxy-ID | `fishing` (`proxy/src/recipes/fishing.ts`) |
| Abos | `fangbuch.premium.yearly` (Vorschlag 24,99 €, 7 Tage gratis laut `Recipe.swift`), `fangbuch.premium.monthly` (4,99 €); bewusst **kein Wochenabo** |
| Gratis | 3 Fänge bestimmen; Fangbuch, Rekorde, Köder-Statistik und Fangliste bleiben ohne Abo nutzbar |
| Aufbau | eigene Leiste (`Views/FangShell.swift`, liegt unter dem Inhalt) mit vier Reitern: Heute · Gewässer · Beißzeit · Ich (Fangbuch und Rekorde unter Ich); der volle Knopf „Fang fotografieren“ nur auf Heute, auf den anderen Reitern leise als beschriftete Kamera neben dem Titel; vorher Menü klassisch, Fragebogen mit Zähler, Zeilen, Titel mittig, Fragen → Plan → App (Bezahlseite erst nach den Gratis-Fängen, Messlatte A1), eigene Bezahlseite (`Views/FangPaywall.swift`), Analyse mit kreisendem Ring, Rahmen mit Ecken, Fahrplan als Zeitleiste, Karten mit Rand, Knöpfe eckig mit Verlauf, Hintergrund gruppiert, Schrift normal/halbfett |
| Farben | Petrol `#0E9AA7` (Flächen `#0A7F8A`, dunkel `#2CC2CF`), weißer Grund, Rot `#D5302F` nur bei Unterschreitung, Schonzeit und Löschen, immer mit Wort; alle Werte in `Sources/Style/FangStyle.swift` |

## Eigener Nutzen
- **Fangkarte mit Lineal:** oben die Antwort mit dem Kreuz daneben, dann das eigene Foto als Hauptbild mit Strichen an Maul und Schwanzende, dem Schonmaß als Linie bis vor die Ziffern des Maßbands und der Schätzspanne als grauem Band, darunter Art und Länge; liegen die Enden nicht im Bild, stattdessen die Zeichnung am Lineal (Antippen ändert die Art oder misst nach, bei Schätzung „Nachmessen“ als Knopf), unter der Antwort genau eine Zeile, unter Foto und Name immer sichtbar der Vorbehalt „nicht amtlich bestätigt“ mit „Beim Amt prüfen“, bei Verbot und Warnung alles offen, Gewässer und Köder; Verbleib direkt umschaltbar. Merkmale, Verwechslung und Umgang auf dem Blatt zur Art (`SpeciesSheet`). Fisch hängt am Lineal, Schätzspanne als helles Band, Schonmaß als Linie (rot nur, wenn der Fisch sicher darunter liegt).
  Urteil in Worten, gerechnet auf dem iPhone aus der Tabelle; grün nur auf belegtem Eintrag, ohne Beleg gelb: zuerst die Antwort für den Fangtag („Laut Tabelle über dem Schonmaß, heute keine Schonzeit“) oder die Warnung, dann die Schonzeit und
  immer „Tabelle Bayern, nicht amtlich bestätigt“, solange der Eintrag unbelegt ist. Liegt eine geschätzte
  Spanne ganz über dem Schonmaß, heißt es „Geschätzt über dem Schonmaß“ mit „Vor dem Mitnehmen nachmessen“. Fälle: über dem Schonmaß, wohl darüber, knapp (nachmessen), bitte nachmessen, untermaßig, Schonzeit, ganzjährig geschont, Art bestätigen, Gewässer prüfen, nicht geprüft.
- **Art berichtigen:** Verwechslungsarten mit Unterscheidungsmerkmal als Knöpfe oder Auswahl aus der Artenliste; das Urteil rechnet sofort neu.
- **Regel-Tabellen mit Beleg je Eintrag (95 von 119 belegt)** (`Sources/Rules.swift`): Bayern (AVBayFiG, Anlage), Baden-Württemberg (LFischVO § 1), Hessen (HFischV §§ 1–2, mit Entnahmefenstern), Niedersachsen (Binnenfischereiordnung) und Nordrhein-Westfalen (LFischVO), mit Quelle und Fassung; Prüftag nur bei belegten Einträgen (siehe unten). Die KI liefert keine Regeln. Andere Regionen zeigen „nicht geprüft“. Tabelle bei jeder Verordnungsänderung neu prüfen.
- **Schonzeit-Erinnerungen** für die Zielfische: nur für belegte Schonzeiten (derzeit nicht in Baden-Württemberg). Der Schalter erscheint erst, wenn das Bundesland belegte Einträge hat; alte Termine werden beim Start zurückgenommen.
- **Selbst nachgemessen:** Länge per Regler eintragen, die Einordnung rechnet auf dem iPhone sofort neu.
- **Region aus dem Fragebogen:** alle 16 Bundesländer, Österreich, Schweiz. Datum geht mit, damit die Schonzeit passt.
- **Zusatzfotos:** Foto auf dem Maßband (genauere Länge) und Detailfoto (sicherere Art), vor dem Auslöser über „Weitere Fotos“. Sonst beginnt die Auswertung sofort nach dem ersten Foto.
- **Von Hand nach gescheiterter Bestimmung:** Auf der Fehlerseite nimmt „Von Hand eintragen“ das Foto, seine Zeit und die eigenen Worte mit. Die Art bleibt offen: ohne gewählte Art kein Urteil und kein Speichern, danach gelten Schonzeit und Schonmaß wie überall. Die Fangzeit ist die der Aufnahme. Liegt sie mehr als zehn Minuten zurück, bleiben Gewässer, Ort und Wetter leer; ist sie unbekannt, fragt die App. Zählt nicht und läuft ohne Netz.
- **Fangbuch** nach Angeltagen mit Gewässer, Köder, zurückgesetzt/entnommen, Filter nach Art, nachträglich änderbar.
- **Fangliste teilen:** Jahr je Gewässer und Art zusammengefasst (Anzahl, entnommen, Längen), z. B. für die Fangmeldung.
- **Rekorde je Art**, alle an einem liegenden Lineal, das beim Rollen oben stehen bleibt; beim neuen Rekord zeigt das Band am Lineal den Zuwachs, **Köder-Statistik** (welcher Köder fängt welche Art).
- „Am Wasser“: Gewässer und Köder für heute einmal einstellen, jeder Fang übernimmt sie; Saisonziele als Zeitleiste.

- **Motiv „Der Fisch am Lineal“ (`Style/FishPicture.swift`, `FishFigure.swift`, `Views/MeasureTape.swift`):**
  Alle elf Artbilder (im Text „Zeichnung“) sind naturgetreu und mit KI erzeugt (Dezember 2026), von Maulspitze bis Schwanzende beschnitten; ihr Verhältnis Höhe zu Länge steht in `FishFigure.ratio`.
  Am Lineal ist immer die Zeichnung der Art zu sehen, maßstäblich; Geschätztes in den Rekorden und der erste Fisch auf leeren Seiten sind ein grauer Schatten. Das eigene Foto bleibt ein
  rechteckiges Foto: groß im Detail, auf dem Blatt zur Art und beim Teilen, über die volle Breite auf der Fangkarte und bei den Gewässern, auf Heute oben über die ganze Breite (zwei nebeneinander, `TodayPhotos`), klein (72 pt) in
  Listen und im Fangbuch; einfarbiger leerer Rand fällt im kleinen Bild weg (`PhotoTrim`). Fänge ohne Foto zeigen die Zeichnung; im Fangbuch steht die Länge als maßstäbliche Linie unter jeder Zeile. Ausgeschnitten wird nichts mehr; früher gespeicherte Ausschnitte bleiben erhalten, werden aber nicht gezeigt. Beißzeit: je Art eine Zeile über den Tag, ein Punkt je Fang genau auf seiner Uhrzeit (`BiteLanes`, `SunTimes.swift`).
- **Herkunft der Länge (`LengthLabel` in `Models.swift`):** überall gleich. Selbst gemessen ist eine Zahl und kann Rekord sein, aus dem Foto
  geschätzt ist eine Spanne und nie ein Rekord.
- **Sichern und ausgeben (`CatchBackup.swift`):** Fangliste je Jahr, Tabelle (CSV) aller Fänge, Sicherungsdatei anlegen und einlesen.

- **Neue Gestaltung zum Testen (`LookVariant.bold`):** nur in Testversionen unter „Ich“ ganz unten umschaltbar, für Bildschirmfotos `-lookVariant bold`.
  „Heute“ (`Views/BoldToday.swift`, `Style/BoldWater.swift`): Wasserlinie als Lineal, Rekord zuerst. Ergebnis (`Style/BoldPhoto.swift`, Worte `CatchAnswer.swift`): oben in jedem Zustand dieselbe Urteilszeile,
  Schonmaß und Schonzeit zusammen („Maß erreicht, keine Schonzeit“ nur mit grünem Haken, „3 cm zu kurz“ nur bei eigener Messung), darunter das Schonmaß des Landes; dann das Foto über die volle Breite
  (bei einer Schätzung höchstens 298 hoch) nur mit den Strichen an Maul und Schwanzende, die eine feine Linie unter dem Fisch verbindet (`PhotoFrame.bracket`; wo das Maßband liegt, nennt die Auswertung nicht), ohne Schild und Band. Darunter Art und Länge, Warnungen mit Zeichen, der Fangtag mit Datum („Fangtag: 13. Juni“, auf dem kleinsten iPhone oben in der zweiten Zeile) und die Schonzeit fett, im selben Absatz klein die Quelle („AVBayFiG, Stand …, ohne Gewähr“, Langfassung auf dem Blatt „Beim Amt prüfen“), Gewässer und Verbleib. Ist die Art noch offen, steht oben trotzdem, was für sie gälte („Art bestätigen“, „Als Bachforelle: heute keine Schonzeit“); gilt ein Verbot, steht es zuerst und der Hauptknopf heißt „Als zurückgesetzt eintragen“. „Nachmessen“ steht immer unter der Länge, bei einer Schätzung als Knopf, auf voller Fläche, wenn es der nächste Schritt ist (ohne Länge und bei sehr großer Schrift unten). Der Umschalter „Zurückgesetzt/Entnommen“ steht nur, wo nichts dagegen spricht; bei Untermaß, Schonzeit, offener Art oder knapper Länge heißt der Knopf „Als zurückgesetzt eintragen“, daneben leise „Doch entnommen?“. Über der festen Leiste beginnt keine halbe Zeile. Bezahlseite (`Views/BoldPayScene.swift`, Entwurf blind 3:0 gegen die bisherige): Titel auf klarem Himmel ohne Ufer, der Fisch am Maßband in einem durchgehenden Wasser, darunter was gratis bleibt (bei sehr großer Schrift erst nach den Preisen), Preise, eine fette Bedingung am Knopf, klein Mengen und Kündigungsweg; das Bild gibt zuerst nach. Foto links mit Spalte daneben hat zweimal blind verloren und ist gelöscht. Das Foto gibt so weit nach, dass Regel, Gewässer und Verbleib ohne Rollen dastehen. Ohne Fang mit Länge, ohne ablesbares Foto und beim Ergebnis in sehr großer Schrift gilt die bisherige Seite.
  Beißzeit (`Views/BoldBite.swift`, Entwurf blind 3:0 gegen die bisherige): beste Zeit auf klarem Himmel, der Tag als Lineal an der Wasserlinie. Links eine ruhige Spalte mit Bild und Name je Art, erst rechts davon Skala, Sonnen, heller Streifen und „Jetzt“ (das Wort steht unter den Stundenzahlen, damit es ohne Rollen zu sehen ist). Je Fang ein einfacher Punkt genau auf seiner Uhrzeit, gleichzeitige stehen über- und untereinander, ab 5 Fängen in einer Stunde steht ein Kreis mit Zahl da; nichts überdeckt sich (`BoldBiteMath`). Arten ohne eigenes Bild sind ein heller Umriss. Sehr große Schrift: je Art die Uhrzeiten als Liste. Ohne Fänge gilt die bisherige leere Seite, unter 5 Fängen gibt es keine beste Zeit und keinen Balken.
  Kein Netz (`Views/BoldOffline.swift`, Logik `OfflineCatch.swift`): liegt über der Fehlerseite des Kerns, sobald er „offline“ meldet; andere Fehler behalten die Seite des Kerns. Vier Arten (eigene Zielfische zuerst) mit Schonmaß und laufender Schonzeit am Fangtag aus der Tabelle; ein Tipp öffnet den Eintrag von Hand mit Foto und Art. „Für alle vier heute keine Schonzeit“ steht nur, wenn es für alle vier belegt stimmt. „Erneut versuchen“ beginnt den Ablauf des Kerns mit denselben Fotos von vorn, Aufnahmezeit und eigene Worte kommen mit.
  Kein Fisch erkannt (`Views/BoldNoFish.swift`): Beispielbild mit Maßband, eigenes Foto, dann der Weg von Hand; Regeln werden nur versprochen, wenn es für das Land eine Tabelle gibt.
  Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen.

## Regel-Tabellen: Stand der Prüfung (30.12.2026)
- Eine Art, die in der Tabelle fehlt, gilt überall als „nicht geprüft“ und wird nie grün. Der Karpfen in Hessen steht dort nur als Wildform
  und führt immer zu „Gewässer prüfen“.

**Belegt: 95 von 119 Einträgen.** Beleg je Eintrag in `RegionTable.proofs` (Prüftag und Fundstelle). Verglichen wurde der amtliche Text,
abgerufen über ein Lesewerkzeug, das die Seite ausgewertet wiedergibt (nicht der Rohtext); alle Werte stimmten überein, kein Wert wurde
geändert. Eine Stichprobe von Hand an den amtlichen Seiten steht noch aus.

| Land | belegt | Gelesen (Stand des Abrufs) |
|---|---|---|
| Bayern | 38 von 38 | gesetze-bayern.de, AVBayFiG Anlage, gilt ab 01.06.2025 (29.12.2026) |
| Nordrhein-Westfalen | 19 von 19 | recht.nrw.de, LFischVO, Fassung 03.07.2026 (22.12.2026) |
| Hessen | 21 von 21 | rp-kassel.hessen.de, HFischV 14.04.2023; starweb.hessen.de, GVBl. 2025 Nr. 110: Änderung betrifft nur §§ 18 und 34 (29.12.2026) |
| Niedersachsen | 17 von 17 | NI-VORIS, BiFischO §§ 2 bis 4, „aktuelle Fassung“ (29.12.2026) |
| Baden-Württemberg | 0 von 24 | nicht belegt: landesrecht-bw.de erlaubt keinen automatischen Abruf; die erreichbare Fassung (Stand 2012) ist veraltet |

Ohne Beleg gibt es nie Grün, keinen Prüftag und keine Erinnerung; die Antwort, die sonst den Haken trüge, ist gelb. Warnungen bleiben.
`Tests/LieferstandTests.swift` hält den Stand fest. So wird ein weiterer Eintrag belegt: vollständigen amtlichen Text öffnen, Schonzeit,
Schonmaß und Fassung vergleichen, bei Abweichung zuerst den Wert berichtigen, dann in `proofs` ergänzen.

**Offen:** `STORE.md` nennt noch „keine Werte bestätigt, nie Grün“ und muss vor dem Einreichen angepasst werden.

- Bodensee (Bayern, Baden-Württemberg) und Küste (Niedersachsen) haben eigene Verordnungen: Bei passendem Gewässernamen gibt es keine
  Auskunft (`WaterScope`), sonst steht der Geltungsbereich an der Tabelle. Felchen/Renke heißt dort immer „Gewässer prüfen“.
- Ein Fang von vor dem Beginn der Fassung (`validFrom`) oder nach ihrem Ablauf wird nicht beurteilt. Niedersachsen: Das Datum der
  letzten Änderung ist als Beginn eingetragen.

**Kern-Wunsch:** „Alle Daten löschen“ im Profil des Kerns setzt den Fragebogen auch dann zurück, wenn die App das Löschen der Fänge
nicht schafft. `onDeleteAllData` sollte einen Fehler zurückgeben und den Kern dann anhalten. Bis dahin meldet die App „Nicht gelöscht“.

- **Karte der eigenen Fangplätze** (`Views/SpotMapView.swift`, Knopf oben auf „Gewässer“): Apple-Karte, Nadeln nur aus Fängen mit Ort (auf etwa 1 km gerundet), kein eigener Standort, keine Nadel durch Antippen. Im Fang lässt sich der Ort entfernen.
- **Art bei Zweifel** (`SpeciesChoice.swift`): Ist die Art nicht sicher, stehen zwei bis drei Arten mit Merkmal zur Wahl; die Länge heißt „geschätzt“. Trefferquote an echten Fangfotos ist noch nicht gemessen.

## Besonderheiten
- Schonmaß und Schonzeit immer als Hinweis „ohne Gewähr, bitte selbst prüfen“; Gewässerordnung geht vor.
- Für Schonzeiten zählt der deutsche Kalendertag (`RuleCheck.calendar`), auch wenn das iPhone in einer anderen Zeitzone ist. Uhrzeiten, Nacht,
  Beißzeiten und Angeltage rechnen ebenso in der Ortszeit des Gewässers (`WaterTime`, je Fang `Catch.clock`).
- Verwechslungsarten aus der festen Liste geben nur einen Hinweis und „Art bestätigen“, nie ein Verbot und nie Entwarnung. Nur eine von der
  Auswertung selbst genannte Art bindet das Urteil.
- Art, Länge, Tag und Region eines Fangs lassen sich im Detail berichtigen; die Einordnung folgt sofort.
- Das Originalfoto bleibt zum Fang gespeichert.
- Umgang mit dem Fisch: schonend zurücksetzen oder nach Tierschutz versorgen (sachlich, kurz).
- Länge und Art als Schätzung gekennzeichnet. Ein Gewicht zeigt die App nicht: Es gibt keine belegte Formel dafür. Kein Mindestalter, kein Gesundheitsthema.
- Standort nur „beim Benutzen“ und nur für das Wetter zum Fang (WeatherKit, ungefährer Ort an Apple, gespeichert nur im Fang auf dem iPhone); ohne Erlaubnis Wetter von Hand. Das Gewässer wird als Name eingetragen, die Fotoauswertung bekommt keinen Standort.

## Fotos vor dem Store
- Forelle, kleine Forelle, Hecht und Barsch sind seit dem 26.12.2026 ganze Fische neben einem Maßband auf Beispielbildern (mit KI erzeugt, `Resources/DemoPhotos/LIZENZEN.md`); die Beispiellängen stehen so auf dem Band.
- Striche an Maul und Schwanzende (`Style/MeasuredPhoto.swift`) kommen aus dem Feld `fish_ends` der Auswertung (`proxy/src/recipes/fishing.ts`). Fehlt es oder ist es unglaubhaft, steht kein Strich da. Vor dem Store an echten Fotos prüfen, wie genau die Punkte sitzen.
- Für die App-Prüfung fehlt ein echtes Foto von einem Fisch neben einem Maßband: Ohne Maßband nennt die Auswertung keine Länge.

## Offene Punkte
- Regel-Tabellen am Volltext der amtlichen Seiten vergleichen (Liste oben), dann `proofs` ergänzen.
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
- **Erledigt:** Kern-Texte (Bezahlseite, Zustimmung, Einstellungen) folgen der Sprachwahl sofort (`FangLanguage.syncCore`, `CoreText.apply`).
- Verweise unten auf der Bezahlseite sollen in allen 8 Sprachen in eine Zeile passen (hier: kürzeres Wort für die AGB).
- Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21).
- Tägliche Gratis-Auswertung statt fester Gesamtzahl (Messlatte B6.4).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung wird nach der Zustimmung (Kern) bei jedem Foto an den Vermittler
(Cloudflare Workers) und von dort an den KI-Dienst (derzeit OpenAI) gesendet:

| Feld | Inhalt | Wann |
| --- | --- | --- |
| Fotos | 1 bis 4 verkleinerte JPEGs des Fangs (neu geschrieben, ohne Ortsangaben der Kamera) | bei jeder Auswertung |
| app, locale, region | `fishing`, Sprache, Land des Geräts | bei jeder Auswertung |
| X-Device-Id | zufällige Kennung ohne Bezug zur Person, nur für die Begrenzung der Anfragen (in `PrivacyInfo.xcprivacy` als Device ID) | bei jeder Auswertung |
| context.state | gewähltes Bundesland oder Land (Name) | bei jeder Auswertung |
| context.targets | Kennungen der Zielfische, z. B. `pike, zander` | wenn gewählt |
| context.description | eingetippte Notiz | nur wenn eingetippt |

Wetter zum Fang (WeatherKit): beim Speichern eines Fangs, der gerade passiert,
geht **einmal** der ungefähre Ort (auf etwa 1 km gerundet, Freigabe „beim Benutzen“) an Apples Wetterdienst (WeatherKit).
Zurück kommen Temperatur, Luftdruck, Luftdruck-Verlauf und Himmel. Ort und Wetter werden nur im Fang auf dem iPhone
gespeichert. Ohne Freigabe oder ohne Netz trägt der Nutzer das Wetter selbst ein; dann verlässt nichts das iPhone.
Fotos aus der Mediathek: Aufnahmezeit und ungefährer Ort (auf etwa 1 km gerundet) werden nur auf dem iPhone aus der Datei gelesen und nur im
Fang gespeichert, nie gesendet, auch nicht an den Wetterdienst. Solche Fänge bekommen weder den jetzigen Standort noch das jetzige Wetter, außer
der Nutzer antwortet auf die Frage nach der Zeit mit „Gerade eben, hier“. Eine eigene Freigabe braucht das nicht (Auswahl über Apples Foto-Fenster).

Route zum Gewässer (Gewässer-Seite, nur auf Tippen): öffnet Apple Karten mit dem gemittelten, gerundeten Ort der eigenen Fänge dort; Finmetra selbst sendet dabei nichts.

Sichern und Teilen: nur auf Tippen, an den Ort, den der Nutzer im Apple-Fenster wählt. Der Fang-Text nennt das Gewässer nur, wenn der
Nutzer es einschaltet, nie Koordinaten. Die Sicherungsdatei enthält den gerundeten Ort (steht dort als Hinweis).

Eigene Karte (nur beim Öffnen): Apple Karten lädt die Kartenbilder des angezeigten Gebiets; Fänge und Nadeln werden nicht übertragen.

Nicht gesendet: Gewässername, Standort an den KI-Dienst, Fangbuch, Länge von Hand, Köder, Regeln. Die Ampel rechnet das iPhone.
Bundesland und Zielfische färben nur die Wahrscheinlichkeit der Art, nicht das Urteil; die Regel kommt aus der Tabelle.
