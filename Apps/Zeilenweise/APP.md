# Zeilenweise (Arbeitsname, Projekt-id `uebersetzer`)

**Zweck:** Alte und schwer lesbare Handschrift fotografieren (Briefe der Großeltern, Feldpost, Postkarten, Kirchenbuch-Einträge,
Rezepthefte, Urkunden) und Zeile für Zeile lesen und übersetzen: Abschrift im Original, heutige Schreibweise, Übersetzung in die
eigene Sprache, unsichere Wörter markiert, alte Begriffe erklärt.

**Nische gegenüber Apple Übersetzen (4.3):** Apple Übersetzen und iTranslate übersetzen gedruckten, gut lesbaren Text. Kurrent,
Sütterlin, alte Kanzleischrift, Latein in Kirchenbüchern und verblasste Tinte lesen sie nicht. Zeilenweise ist ein Übersetzer für
Handschrift aus der Vergangenheit, nicht für den Alltag.

**Zielgruppe:** Familienforscher (DE, AT, CH, US mit deutschen Vorfahren), Erben beim Ausräumen, Menschen, die Briefe der
Großeltern lesen möchten.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zeilenweise` / „Zeilenweise“ |
| Bundle-ID (Vorschlag) | `com.nielspiter.zeilenweise` |
| Proxy-Rezepte | `proxy/src/recipes/zeilenweise.ts` (Fassung 3 vom 28.12.2026: linker und rechter Rand je Zeile, Reihenfolge von Spalten und Randnotizen, Umgerechnetes als unsicher; seit Fassung 2 genaue Wortstellen und Zeile je Ereignis) und `zeilenweise_uebersetzen.ts` (nur Text, kein Foto; abgeschaltet, **nicht veröffentlichen** ohne Ja des Inhabers) |
| Abos (Annahme A4) | `zeilenweise.premium.monthly` 6,99 €, `zeilenweise.premium.yearly` 39,99 €, 7 Tage gratis; kein Wochenabo |
| Einmalkauf | `zeilenweise.pages100`: 100 Seiten, 9,99 € (für Erben, die einmal eine Kiste lesen) |
| Gratis | 3 Seiten |
| Abo-Menge | bis 300 Seiten je Kalendermonat, im Schlüsselbund gezählt (`Sources/PageCount.swift`), danach gelten gekaufte Paket-Seiten; eine Lesung mit bis zu 4 Fotos = 1 Seite |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil |

## Aufbau-Variante (Vorschlag für docs/VARIANTEN.md, Eintrag durch die Steuerung)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Zeilenweise (alte Handschrift) | quiet | counter | rows | links | straightToScan | calm | beam | none | timeline | outlined | capsule, solid | plain | default, semibold |

Begründung: Foto-Knopf in der Mitte des Menüs, verdeckt nichts (Designprüfung 21.12., D4), Bezahlseite ohne Verlaufssymbol, sofort zur ersten Seite (3 gratis), kein Rahmen (Briefe haben jedes Format),
Scan-Strahl passt zum zeilenweisen Lesen; Kombination ist in VARIANTEN.md noch frei. Farben/Schriften kommen aus dem gewählten Grundstil (Theme zentral).

## Bau (Stand 22.12.2026)
Grundstil zentral in `Sources/Style.swift` (Weiß, SF Pro, UV-Orchidee). Rechenlogik ohne Oberfläche in `Sources/PageLogic.swift`
(ganze Wörter tauschen, Handänderungen, Verschiebung, Übersetzungen je Sprache, Lesestand); Zähler in `Sources/PageCount.swift`.
Eine Wortwahl gilt nur für genau eine Stelle (Schlüssel mit Nummer); ist die Stelle nicht eindeutig, ändert sich nichts von selbst.
Die Lesung zeigt nur die Tinte auf dem Grund der Seite (Weiß, im Dunkeln helle Tinte auf Schwarz; `InkMask.clean`). Hebt sie sich nicht sauber ab (blass, Flecken,
Hilfslinien) oder fehlt danach ein Teil der Wörter (`InkMask.isVisible`), steht dort von selbst der Ausschnitt aus dem Foto auf einem Streifen in der Farbe des Papiers. Das Originalfoto ist oben einen Tipp entfernt, „Zeilen als Foto zeigen“ steht unten.
Meisterentwurf (24.12.2026): Streifen aus dem Foto mit geraden Kanten über die volle Breite (`Sources/LineCut.swift`, `Sources/Views/Bands.swift`),
darunter der Text. Geschnitten wird auf dem iPhone aus den Zeilenkoordinaten der Auswertung; fehlen sie, verteilt `LineGeometry.repaired` die
Zeilen gleichmäßig oder setzt einzelne zwischen ihre Nachbarn. „Lesen“ zeigt höchstens drei Originalzeilen und darunter den ganzen Satz
(`Sources/Passage.swift`); hervorgehoben sind genau die Wörter, die darunter stehen. In der Lesung steht eine Zeile (oder ihr Satz) in voller Farbe da, die übrigen etwas zurückgenommen, aber gut lesbar; ein Tipp wechselt sie.
Jeder Streifen richtet sich nach der Tinte: Ober- und Unterlängen ganz, Reste der Nachbarzeilen weich mit der Farbe des Papiers abgedeckt
(`Sources/LineInk.swift`, gerechnet im Hintergrund, Ergebnis im Zwischenspeicher `CutStore`). Alle Zeilen stehen ganz und in derselben Größe da, nur Ort und Datum rechts beginnen links und stehen größer (`LineCut.short`) (26.12.2026: kein Wechsel mehr zwischen großer und kleiner Handschrift); wer mehr sehen will, tippt auf das Originalfoto. Heutige Schreibweise und Übersetzungen stehen satzweise: die Briefzeilen eines Satzes als ein Bild, darunter der ganze Satz (`Passage.blocks`, höchstens vier Zeilen). Teilen sich zwei Sätze eine Briefzeile, zeigt jeder Block sie ganz, die Wörter des anderen blass (`LineCut.beside`); antippen und ändern gilt weiter der einzelnen Briefzeile. Unsichere Wörter
sind im Streifen und im Text markiert; antippen öffnet das Wort-Detail.
Die Mappe zeigt je Seite einen höheren Ausschnitt vom Anfang. „Namen und Daten“ zeigt nur Angaben, die sich in einer Zeile wiederfinden (`Sources/Facts.swift`).
Tinte freistellen und Wörter finden: `Sources/Ink.swift`. Eigener Einstieg `Sources/Views/ManuRoot.swift`, eigene Bezahlseite
`Sources/Views/ManuPaywall.swift` (Preise und Testzeit immer von Apple).
Zeile ändern und Originalfoto: `Sources/Views/LineEditView.swift`. Gelesene Seite in eine andere Sprache übersetzen: `Sources/LineTranslator.swift`,
**abgeschaltet** über `LineTranslator.isSwitchedOn = false`, weil gelesener Text zusätzlich an den KI-Dienst ginge (Ja des Inhabers fehlt)
(Beispiele: `Resources/DemoTranslations.json`). Kern-Texte in der gewählten Sprache, Deutsch in Sie-Form: `CoreWording` in `L10n.swift`
und `Resources/core-sie.json`. Vier echte Beispiele
(`Sources/Samples.swift`, Quellen in `BILDNACHWEISE.md` und in der App unter „Ich“, „Bildnachweise“); sie kosten keine Seite.

Eingang „PDF aus Dateien“ unten an der Kamera (`Sources/Views/ScanScreen.swift`, `Sources/PDFPages.swift`): bis zu 4 Seiten werden auf dem iPhone
Bilder und gehen nach einer Rückfrage als `presetImages` in denselben Kern-Ablauf (Zustimmung, Foto-Prüfung, Zählung unverändert); die PDF verlässt das iPhone nicht.
Mappe durchsuchen ab zwei Seiten (`Sources/FolderSearch.swift`): Abschrift, heutige Schreibweise, Übersetzungen, Titel, Namen, Orte, mit den eigenen Änderungen.

**Neue Gestaltung zum Testen (`LookVariant.bold`):** nur in Testversionen, unter „Ich“ ganz unten umschaltbar, für Bildschirmfotos `-lookVariant bold`; voreingestellt ist die bisherige. „Lesen“ zeigt die Handschrift als dunkle Tinte und unter jedem Wort das heutige (`Sources/WordPairs.swift`, `Sources/Views/BoldPassage.swift`); lassen sich die Wörter nicht sicher zuordnen, steht dort der bisherige Aufbau. Freier Platz über dem Knopf verteilt sich auf die Abstände, keine Zeile ist angeschnitten (`FoldBlocks`). Die Lesung steht Wort unter Wort (`Sources/Views/WordPage.swift`, zusammengesetzt in `ReadingView`): oben in einer Zeile, wie viele Zeilen sicher gelesen sind, fest unten die Zeilen, die gerade zu sehen sind („Zu sehen: Originalzeilen 1–2 von 14“, läuft beim Rollen mit, der Pfeil zeigt, dass es weitergeht), das nächste unsichere Wort und der Hinweis auf das Original; „Originalfoto“ liegt im Teilen-Menü und unten auf der Seite. Zeilennummern mitten im Text sind verworfen (Blindvergleich r82, 0:3). In der Übersetzung steht zuerst der Satz, darunter seine Briefzeilen („Zeile 2 bis 4 von 14“); die Handschrift zeigt der gewählte Satz, gleich groß wie über den deutschen Wörtern und auf Reihen umbrochen (`WordFlow.inkRows`), bei den anderen holt sie ein Tipp („Original zeigen“). Beim Öffnen endet der Text über der Leiste an einer ganzen Zeile (`SightEdge`). Zeilen ohne sichere Zuordnung stehen ganz da, „Zeilen als Foto zeigen“, Abschrift und sehr große Schrift behalten den bisherigen Aufbau. Die leere Mappe erklärt die drei Schritte (`FolderStart`), eine nicht gesicherte Seite bekommt eine eigene Seite statt des Hinweisfensters (`DraftOfferScreen`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen.

## Fotos vor dem Store
- Ein echtes Familienstück in Kurrent (Feldpost oder Brief um 1916) mit Einwilligung der Familie und geprüfter Umschrift, Foto ab 2400 px Breite.
  Bis dahin zeigt die App nur Stücke aus öffentlichen Sammlungen.
- Lizenz der vier Beispiele an der Originalquelle nachsehen (Zenodo, Staatsbibliothek zu Berlin), siehe `BILDNACHWEISE.md`.

## Offene Punkte
- Wörterbuch-Bedeutungen in allen 8 Sprachen (FR, ES, IT, PT, NL, PL am 14.12. ergänzt; Gegenlesen durch Astra beantragt).
- Name „Zeilenweise“ ist Arbeitsname: Namens- und Logo-Abstimmung (Auftrag 19:40/19:50) steht aus; Symbol ist Platzhalter.
- Schärfere Fotos (`sendsFineDetail`) an: Kosten je Seite messen (Hürde H4).

## Wünsche an den Kern
- Beispielpreis des Seiten-Pakets ist im Kern fest 4,99 € (`PlanOffer.samples`), hier kostet es 9,99 €. Betrifft nur Bildschirmfotos.
