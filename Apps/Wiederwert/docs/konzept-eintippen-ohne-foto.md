# Konzept: Teil eintippen ohne Foto (WW-0013, nicht bauen)

- Datum: 6.12.2026, Zugang 2 (Opus 5.5). Nur Konzept, kein Code. Gebaut wird erst nach Freigabe durch den Wiederwert-Strang.
- Stände: Wiederwert, Kern und Vermittler auf `claude/project-thread-e4wcma` @ `382c779e` (das Paket nennt `024d78f8`;
  der Zweig ist seitdem nur um einen Bildschirmfoto-Commit weiter, Code gleich). GainPlate auf
  `claude/project-thread-rszyxa` @ `5dc55399`.
- Der im Bauplan genannte fertige Patch (`/mnt/project-files/wiederwert-korb2/`) war in dieser Arbeitsumgebung nicht
  erreichbar. Dieses Konzept stützt sich nur auf das Repo.
- Grenzen: Nur hinter dem Schalter `NewSurface` (ab Werk aus im App Store). Kern (`Packages/PhotoCore`) und Vermittler
  (`proxy/`) ändert nicht Wiederwert, sondern Zugang 1 (Teil 5 „Kern-Wunsch“).

## 1 Nutzen

Wer ein Teil verkaufen will, hat es nicht immer vor sich: Es liegt im Keller, beim Partner, oder das Licht ist schlecht.
Heute geht in Wiederwert ohne Foto nichts (Kamera ist der einzige Weg zum Ergebnis). Mit „Beschreiben statt
fotografieren“ tippt oder diktiert man „Levi's 501 Jeans, W32 L32, kaum getragen“ und bekommt dasselbe Inserat zum
Abhaken wie nach einem Foto: Titel, Text je Plattform, Angaben zum Bestätigen, Versand, „Dir bleiben“. Das Foto kommt
später dazu. Das Leitbild (Kleinanzeigen) bietet „Stichworte tippen oder diktieren“ ebenfalls (Bauplan K5).

Store-Satz liegt schon als Entwurf vor (`Apps/Wiederwert/STORE.md:395`, „Kein Foto zur Hand? …“), erst nach Beleg aufnehmen.

## 2 So macht es GainPlate (Vorlage)

| Was | Wo (rszyxa @ 5dc55399) |
| --- | --- |
| Text-Weg des Kerns: `analyze(_:text:context:recipeID:)`, setzt den Text als `context["description"]`, schickt keine Fotos | `Packages/PhotoCore/Sources/PhotoCore/AI/AnalysisClient.swift:59-71` (auf e4wcma gleich) |
| Rückfrage ohne Foto (`followUp`), braucht ebenfalls `allowsTextOnly` | `AnalysisClient.swift:73-88` |
| Vermittler lässt eine Anfrage ohne Foto nur durch, wenn das Rezept `allowsTextOnly` hat und Text da ist | `proxy/src/index.ts:263-268` (auf e4wcma gleich) |
| Schalter im Rezept-Typ | `proxy/src/recipes/types.ts:47-52` |
| GainPlate-Rezept: `allowsTextOnly: true`, eigene Regeln für `input = "text"` (nie „high“, Standardportion nennen, „kein Essen“ erkennen) | `proxy/src/recipes/gainplate.ts:57-58`, `:128`, `:131`, `:134-139` |
| Ganzer Text-Bildschirm liegt in der App, nicht im Kern | `Apps/GainPlate/Sources/Views/TextEntrySection.swift:1-246` |
| Feld mit Höchstlänge 200, Diktat-Knopf | `TextEntrySection.swift:35`, `:51-64` |
| Zustimmung zur KI vor dem ersten Senden (kurzer Satz + „mehr“) | `TextEntrySection.swift:70-79`, `:217` |
| Kern prüft den Text-Weg nicht: Bezahlschranke, Tagesgrenze und Gratis-Zähler prüft die App selbst | `TextEntrySection.swift:204-218` (Kommentar Zeile 206) |
| Senden mit Merker `input = "text"`; zählt nur bei brauchbarem Ergebnis | `TextEntrySection.swift:224-240`; `Apps/GainPlate/Sources/Recipe.swift:120-129` |
| Fehler: nichts gezählt, nichts eingetragen, anderer Weg „von Hand“ | `TextEntrySection.swift:90-103`, `:241-244` |
| Herkunft sichtbar („Text-Schätzung“), Hinweis „bitte prüfen“ | `TextEntrySection.swift:167`, `:176` |
| Einstieg aus zwei Blättern | `Apps/GainPlate/Sources/Views/QuickAddView.swift:1089`, `NewSearchSheet.swift:688` |
| Tests: App schickt kein Foto und nur Datenblatt-Felder | `Apps/GainPlate/Tests/DataSheetTests.swift:92-98` |
| Tests Vermittler | `proxy/test/gainplate.test.ts:32`, `proxy/test/proxy.test.ts:159-175` |

## 3 Wiederwert heute (e4wcma)

- Einstieg nur über die Kamera: `ScanFlowView<ResaleAnalysis, ItemResultView>` in
  `Apps/Wiederwert/Sources/Views/RootView.swift:52-77`. Zählen über `FairCap.noteResult`
  (`Sources/FairCap.swift:90-95`), Prüfung vorher `FairCap.start(core)` (`FairCap.swift:84-86`, `RootView.swift:107-115`).
- Rezept der App: `Sources/Recipe.swift:110-137` (`scanConfig`, Kontext `preferred_markets`, `goal`, `mode`).
- Vermittler-Rezept `resale`: **kein** `allowsTextOnly` (`proxy/src/recipes/resale.ts:438-539`). Der Prompt geht
  ausdrücklich von 1 bis 4 Fotos aus (`resale.ts:482`), Belege heißen „wo im Foto gesehen“ (`resale.ts:507`).
  Eine Anfrage ohne Foto endet heute mit `missing_image` (`proxy/src/index.ts:268`).
- Belegregel: Ein Wert gilt als belegt, wenn sein Beleg nicht leer ist (`resale.ts:143-147`). Für Angaben des
  Verkäufers gibt es schon den Beleg „Angabe des Verkäufers“ / „seller's entry“ (`resale.ts:507`, bei `user_correction`).
- Ergebnis-Ansicht verlangt ein Foto: `ItemResultView.image: UIImage` (`Sources/Views/ItemResultView.swift:12`), 14
  Stellen nutzen es (Teilen-Karte `:152`, Fotostudio `:649`, `:1002`, Vorschaubild beim Speichern `:1304`).
- Gespeichertes Teil kommt schon ohne Foto aus: `ClosetItem.photo: Data?` (`Sources/Models.swift:141`, `:171`), Stapel
  zeigt dann einen Platzhalter (`ItemThumb(data: item.photo, …)`, z. B. `Views/StackView.swift:68`).
- Kern-Werkzeuge, die schon da sind: `ScanFlowConfig.alternateEntry` (Zeile unter der Kamera, App öffnet eigenes Blatt,
  `Packages/PhotoCore/Sources/PhotoCore/Capture/ScanFlow.swift:51-54`, `:145-155`), `core.hasAIConsent` /
  `core.giveAIConsent()` (`Shell/CoreServices.swift:24`, `:61`), `core.gate.canScan` / `recordSuccessfulScan()`
  (`Access/Purchases.swift:215-219`).
- Kern-Lücke: `ScanResult.image` ist `images[0]` (`ScanFlow.swift:141`) und stürzt bei leerer Fotoliste ab; der
  Kamera-Ablauf kennt keinen Text-Weg. Darum kann ein Text-Ergebnis heute nicht durch `ScanFlowView` laufen.

## 4 Ablauf für den Nutzer (6 Schritte)

1. **Einstieg.** Auf dem Kamera-Bildschirm unten die Zeile „Kein Foto zur Hand? Beschreiben“ (über `alternateEntry`).
   Kein eigener Knopf in der Menüleiste: der Mittelknopf bleibt „Teil fotografieren“.
2. **Beschreiben.** Ein Blatt mit einem Feld (höchstens 200 Zeichen), Beispiel als Platzhalter, Diktat über das
   Mikrofon der Tastatur. Darunter ein Satz, was gesendet wird. „Auswerten“ erst ab 3 Zeichen.
3. **Zustimmung und Grenzen.** Ohne Zustimmung zur KI zuerst die Zustimmung (gleicher Wortlaut wie beim Foto, mit
   „dein Text“ statt „dein Foto“). Dann wie bei der Kamera: faire Obergrenze (`FairCap.start`), Gratis-Teile, Bezahlseite.
4. **Auswerten.** Gleiche Warte-Anzeige wie beim Foto. Fehler: „Nichts gezählt, nichts abgelegt“, Text bleibt im Feld,
   „Noch einmal“ und „Doch fotografieren“.
5. **Ergebnis.** Das gewohnte Inserat-Formular, oben statt der Fotoleiste ein grauer Platz „Foto fehlt noch“ mit Knopf
   „Foto hinzufügen“. Oben ein Hinweis „Nur aus deinem Text erstellt“. Angaben aus dem Text stehen mit Beleg „deine
   Angabe“; der Zustand steht immer auf „bitte wählen“. Preis-Orientierung nur als breite Spanne mit „sehr grob“.
6. **Ablegen und später Foto.** „Im Stapel ablegen“ geht sofort (Teil ohne Foto, Stand „Foto fehlt“). Vor „Inserat
   teilen“ verlangt die Prüfkarte ein Foto, weil alle drei Plattformen eines brauchen. „Foto hinzufügen“ öffnet die
   Kamera; das Foto kommt ans Teil, auf Wunsch mit „neu bewerten“ (kostet kein weiteres Gratis-Teil).

## 5 Kern-Wunsch an Zugang 1

### 5.1 Pflicht: Vermittler-Rezept `resale` (`proxy/src/recipes/resale.ts`)

Ohne das geht der Text-Weg nicht (Vermittler lehnt ab, `index.ts:268`).

1. `allowsTextOnly: true` im Rezept (wie `gainplate.ts:58`).
2. Neue Regeln im System-Text, nur für `input = "text"` (App schickt den Merker wie GainPlate):
   - Kein Foto: alles nur aus dem Text. Was der Text nicht nennt, bleibt leer (Marke, Größe, Material, Modell).
   - Beleg jedes übernommenen Werts = „Angabe des Verkäufers“ / „seller's entry“ (gleiche Regel wie `resale.ts:507`).
     `evidence.kind` ebenso, `known_model` nur, wenn der Text das Modell wörtlich nennt.
   - `brand_confidence` höchstens „medium“, `material_basis` = „unknown“ außer der Text nennt das Material.
   - `condition.grade` nur aus ausdrücklichen Worten („neu mit Etikett“, „Loch am Ärmel“); sonst „good“ und in
     `condition.summary` „Zustand nicht gesehen, bitte prüfen“. `flaws` nur, wenn genannt. `tags_attached` nur, wenn genannt.
   - `close_up` false, `asking_price_seen` 0, `notable` nur aus dem Text.
   - Preis: Spanne breiter (wie bei unklarer Marke) und in `note` „nur aus dem Text geschätzt“.
   - Nennt der Text kein verkaufbares Teil (Person, Tier, Essen, Unsinn): `is_fashion_item` false, Felder leer.
   - Elektrogeräte: wie heute „Funktion nicht geprüft“.
3. `userText`: bei `input = "text"` statt „The seller adds“ den Satz „No photo is attached. The seller describes the item
   as: "…"“ (Vorbild `gainplate.ts:137-139`).
4. Nachschritt (`finalize`) bleibt unverändert; die Belegregel greift über den Beleg „Angabe des Verkäufers“.
5. Tests in `proxy/test/resale.test.ts`: `allowsTextOnly` ist an; System-Text enthält die Text-Regeln; Anfrage ohne Foto
   mit `description` ergibt 200 und null Bilder, mit leerem Text 400 (Muster `proxy.test.ts:159-175`); Nachschritt lässt
   „Angabe des Verkäufers“-Werte stehen und streicht nichts Unbelegtes zurück hinein.

Aufwand Zugang 1: etwa 60–90 Minuten.

### 5.2 Empfohlen: Text-Weg im Kern (`Packages/PhotoCore`)

GainPlate zeigt, dass es ohne Kern-Änderung geht. Dann muss aber jede App Zustimmung, Gratis-Zähler, faire Grenze,
Fehlerseite, Warte-Anzeige und „neu bewerten“ selbst nachbauen (GainPlate `TextEntrySection.swift:204-244`). Für
Wiederwert ist das heikel, weil der Zähler (W-14) und die Fehlerseite schon sauber im Kern laufen. Wunsch, nur
hinzufügend, keine bestehende Schnittstelle ändert sich:

- **Neue Datei `Capture/TextScanFlow.swift`**: `public struct TextScanFlowView<Output: Decodable, ResultContent: View>`
  mit demselben `init` wie `ScanFlowView` (`config`, `countsAsScan`, `rejection`, `onClose`, Inhalt), aber statt der
  Kamera ein Textfeld. Nutzt dieselbe Zustimmung (`AIConsentView`), dieselbe Schranke (`core.gate.canScan`,
  `isFreeOfCharge`), dieselbe Warte-Anzeige (`analyzingSteps`), dieselbe Fehlerseite (`failure.notCounted`) und zählt
  wie `ScanFlow.swift:638-639`.
- **Neuer Typ `public struct TextScanResult<Output>`**: `text: String`, `output`, `isDemo`, `close`, `reanalyze`
  (schickt Text + Korrekturen erneut, ohne Foto), `ask`, `captureID`. Kein `image`, damit nichts abstürzen kann.
- **Neu in `ScanFlowConfig`** (`Capture/ScanFlow.swift`): `textEntry: TextEntryConfig?` mit `title`, `placeholder`,
  `maxLength` (Standard 200), `context: [String: String]` (für `input = "text"`). `nil` = kein Text-Weg (Standard).
- **Zustimmungs-Text**: ein Schlüssel `consent.what.lead.text`, über `AppConfig.texts` überschreibbar wie heute.
- **Tests im Kern**: Text-Weg schickt null Bilder und `description`; zählt nur bei `countsAsScan == true`; Fehler zählt
  nicht; `reanalyze` schickt Text und Korrektur, kein Bild; ohne Zustimmung geht nichts hinaus.

Aufwand Zugang 1: etwa 2–3 Stunden.

### 5.3 Ohne 5.2 (Ausweichweg)

Wiederwert baut ein eigenes Blatt wie GainPlate (`alternateEntry` → Blatt → `core.analysis.analyze(ResaleAnalysis.self,
text:context:)`), prüft selbst `FairCap.start`, `core.gate.canScan`, Zustimmung, und ruft nach Erfolg
`FairCap.noteResult` und `core.gate.recordSuccessfulScan()`. Mehraufwand in der App etwa 1,5–2 Stunden und ein
doppelter Zähl-Weg, der getrennt getestet werden muss.

## 6 Was die App selbst ändert (später, nur Wiederwert-Dateien)

- `Sources/Recipe.swift`: `alternateEntry` in `scanConfig` (nur wenn `NewSurface.isOn`), Kontext `input = "text"`.
- `Sources/Views/ItemResultView.swift`: `image: UIImage?`. Ohne Foto: Fotoleiste als Platzhalter, keine Teilen-Karte,
  kein Fotostudio, Vorschaubild `nil`; Hinweis „Nur aus deinem Text erstellt“.
- Prüfkarte / Übergabe (`Selling.swift`, `HandoverSteps`): fehlendes Foto als Pflichtpunkt wie fehlender Preis.
- Teil ohne Foto: „Foto hinzufügen“ in `StackItemView`, Foto ans `ClosetItem.photo`.
- `APP.md` Datenblatt: neue Zeile „Text ohne Foto (höchstens 200 Zeichen), Merker `input = text`“.
- `Tests/DataSheetTests.swift`: neuer Fall.

## 7 Datenschutz

- Gesendet wird nur der Text (höchstens 200 Zeichen), Sprache, Land, Fragebogen-Angaben (`preferred_markets`, `goal`)
  und der Merker `input = text`. Kein Foto, kein Standort, kein Bestand.
- Der Vermittler speichert nichts (wie heute). Der KI-Dienst ist derselbe wie beim Foto; die Zustimmung gilt für beide.
- Auf dem iPhone: Das Ergebnis liegt wie jedes Ergebnis bis zu 14 Tage im Zwischenspeicher des Kerns
  (`AI/ResultCache.swift:6-10`, nur auf dem Gerät); das Teil im Stapel nur, wenn der Nutzer es ablegt. Den eingetippten
  Text selbst speichert die App nicht gesondert.
- Ehrlich sagen: „Nur dein Text geht zur Auswertung“, nicht „nichts wird gespeichert“ (auf dem iPhone liegt das Ergebnis).

## 8 Risiken und ehrliche Grenzen

- **Kein Beleg aus dem Foto.** Marke, Größe, Material stehen nur, weil der Nutzer sie getippt hat. Die App zeigt sie
  als „deine Angabe“, nie als „erkannt“. Echtheit wird nie bestätigt (wie heute).
- **Zustand unbekannt.** Ohne Foto sieht niemand Flecken oder Löcher. Zustand bleibt „bitte wählen“, bis der Nutzer
  ihn bestätigt. Mängel nur, wenn getippt.
- **Preis weniger verlässlich.** Schon mit Foto traf die KI-Orientierung nur 1 bis 6 von 20 (Bauplan K9). Ohne Foto
  noch weniger: Spanne breiter, Wort „sehr grob“, Hauptweg bleibt „Verkaufte Artikel ansehen“ und eigener Preis.
- **Plattformen brauchen ein Foto.** Ohne Foto ist das Inserat nicht fertig. Die App sagt das, statt so zu tun, als
  könne man gleich teilen.
- **Missbrauch / Kosten.** Text ist schneller als ein Foto; darum gilt dieselbe faire Obergrenze und derselbe
  Gratis-Zähler. Unbrauchbare Antworten zählen nicht (W-14).
- **Erfundene Angaben.** Die KI könnte aus „Jeans“ eine Marke machen. Gegenmittel: Regel „leer, was der Text nicht
  nennt“ und Proxy-Test dafür.

## 9 Texte (Entwurf, DE / EN)

| Schlüssel | Deutsch | English |
| --- | --- | --- |
| `text.entry` | Kein Foto zur Hand? Beschreiben | No photo at hand? Describe it |
| `text.title` | Beschreiben statt fotografieren | Describe instead of taking a photo |
| `text.placeholder` | z. B. Levi's 501 Jeans, W32 L32, kaum getragen | e.g. Levi's 501 jeans, W32 L32, hardly worn |
| `text.footer` | Nur dein Text geht zur Auswertung, kein Foto. Das Foto fügst du später hinzu. | Only your text is sent for analysis, no photo. You add the photo later. |
| `text.analyze` | Auswerten | Analyse |
| `text.error` | Hat nicht geklappt. Nichts gezählt, nichts abgelegt. Dein Text bleibt stehen. | That did not work. Nothing counted, nothing saved. Your text is still here. |
| `text.notItem` | Darin steht kein Teil, das man verkaufen kann. Beschreib es etwas genauer. | We could not find an item to sell in that. Describe it in more detail. |
| `text.origin` | Nur aus deinem Text erstellt | Created from your text only |
| `text.yourEntry` | deine Angabe | your entry |
| `text.condition` | Zustand nicht gesehen. Bitte wählen. | Condition not seen. Please choose. |
| `text.price.rough` | Sehr grobe Orientierung, nur aus deinem Text | Very rough guide, from your text only |
| `text.photoMissing` | Foto fehlt noch | Photo still missing |
| `text.addPhoto` | Foto hinzufügen | Add photo |
| `text.needsPhoto` | Vinted, Kleinanzeigen und eBay brauchen mindestens ein Foto. | Vinted, Kleinanzeigen and eBay need at least one photo. |
| `core.consent.what.lead.text` | Die Angaben: Sprache, Land, deine Antworten zu Marktplätzen und Ziel und dein Text. Verschlüsselt, ohne Standort. | The details: language, country, your answers on marketplaces and goal, and your text. Encrypted, without location. |

Beim Bau: in beide `Localizable.strings`, dann `python3 scripts/check_strings.py`.

## 10 Tests (beim Bau)

- `DataSheetTests`: Text-Weg schickt null Bilder, `description` beginnt mit dem Text, `input = text`, sonst nur
  `preferred_markets`, `goal` (Muster GainPlate `DataSheetTests.swift:92-98`).
- `FairCapTests`: Text-Ergebnis zählt genau wie ein Foto-Ergebnis; unbrauchbare Antwort zählt nicht.
- `ResultFormTests`: ohne Foto Platzhalter statt Fotoleiste; keine Teilen-Karte; Prüfkarte nennt „Foto fehlt“.
- `HandoverTests`: Werte mit Beleg „Angabe des Verkäufers“ gehen in den Text; Zustand ohne Bestätigung nie.
- `NewSurfaceTests`: Schalter aus = keine Zeile „Beschreiben“.
- Vermittler (Zugang 1): siehe 5.1 Nr. 5.

## 11 Aufwand

| Teil | Wer | Aufwand |
| --- | --- | --- |
| Rezept `resale` mit Text-Regeln und Tests (5.1) | Zugang 1 | 60–90 Min |
| Text-Weg im Kern (5.2, empfohlen) | Zugang 1 | 2–3 Std |
| Wiederwert mit Kern-Text-Weg (Teil 6, Texte, Tests) | Wiederwert-Strang | 3,5–4,5 Std |
| Zusätzlich, falls ohne 5.2 (5.3) | Wiederwert-Strang | +1,5–2 Std |

Summe mit Kern-Wunsch etwa 7–9 Stunden, davon 3–4,5 bei Zugang 1. Reihenfolge: 5.1, dann 5.2, dann die App. Wiederwert
ist in der CI pausiert; der Bau braucht einen Lauf mit Wiederwert, bevor es zu Niels geht.
