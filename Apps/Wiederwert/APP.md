# Wiederwert

**Zweck:** Teil fotografieren (Schwerpunkt Kleidung, Schuhe, Taschen; auch andere gebrauchte Gegenstände, Umfang in SOLL.md) und daraus ein geprüftes Inserat machen: nur belegte Angaben, eine grobe Preis-Orientierung, der direkte Weg zu echten verkauften Artikeln, eigener Preis, Übergabe an Vinted, Kleinanzeigen oder eBay, dazu Stapel, Fahrplan und Einnahmen.

**Zielgruppe:** Menschen in Deutschland, die Kleidung, Schuhe und Accessoires privat verkaufen (Vinted,
Kleinanzeigen, eBay).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.wiederwert` |
| Proxy-ID | `resale` (`proxy/src/recipes/resale.ts`) |
| Abos | `wiederwert.premium.yearly` (39,99 €, 7 Tage gratis, entschieden 4.12. nach Autonomie-Regel, Einspruch bis 8.12.), `wiederwert.premium.monthly` (4,99 €). Einzige Preisquelle: `STORE.md`, Abschnitt „Abo-Angaben“ (Annahme bis zur Bestätigung in App Store Connect). Die App zeigt Preis, Testzeit und ersten Abbuchungstag immer aus dem geladenen Apple-Angebot; die Beispielpreise in `Recipe.swift` erscheinen nur auf Bildschirmfotos aus dem Simulator |
| Gratis | 3 erfasste Teile ohne Abo (kein Ablaufdatum); getrennt davon 7 Testtage beim Jahresabo, nur für neue Abonnenten |
| Faire Obergrenze | Vorläufig, Fragebogen 7.12. (`Sources/FairCap.swift`, eine Stelle): Abo bis zu 25 KI-Auswertungen am Tag und 150 im Monat, Testwoche bis zu 10 am Tag und 30 insgesamt. Hinweis „Heute noch …“ erst ab 20 (Test ab 8). Gezählt nur auf dem iPhone (UserDefaults `wiederwert.cap.*`), nur gelungene Auswertungen inklusive Neubewertung und Angebots-Prüfung; Fehlschläge, abgelehnte Fotos und Beispiel-Ergebnisse nicht (W-14). An der Grenze keine Kamera, sondern ein Satz mit nächstem Schritt; Stapel, Fahrplan, Teilen, Export bleiben. Die 3 Gratis-Teile zählt weiter der Kern |
| Aufbau | Menü klassisch, Fragebogen mit Zähler und mittig, direkt zur Kamera, Bezahlseite „Spotlight“, Analyse mit Ringen, Hochformat-Rahmen, Fahrplan als Stufen. Dazu die **nahe Fassung** der Oberfläche (Ergebnis als Inserat-Formular, Vorschau, Erfolgsseite, neue Stapel-Zeilen): in TestFlight ab Werk ein (Build 116), im App Store ab Werk aus, siehe Abschnitt „Was sich mit der nahen Fassung geändert hat“ (`Sources/NewSurface.swift`) |
| Farben | Violett `#5B3DF5`, Pink `#E0457B` |

## Eigener Nutzen
- Bis zu drei Fotos: Teil, Etikett, Mängel.
- Marke, Zustand und eine grobe Preis-Orientierung (ehrlich gekennzeichnet: „Nur grobe Orientierung. Vergleichsverkäufe können deutlich abweichen.“; im Profil abschaltbar, eigene Preise und Verkäufe bleiben dabei unverändert).
- Hauptknopf „Verkaufte Artikel ansehen“: eBay-Suche nach verkauften Artikeln, gefüllt nur mit belegten Angaben. Danach eigener Preis (eintippen, „Orientierung nehmen“ oder „Wie letzter Verkauf“).
- Geprüftes Inserat: nur belegte Angaben, abhaken, kopieren oder mit einem Knopf an die Plattform übergeben; „Dir bleiben“ nach Gebühren.
- Versandkosten nach Paketgröße: Die App schlägt aus der Art des Teils eine Größe vor, der Verkäufer wählt. Auf Vinted zahlt der Käufer (Erlös unverändert, die Größe steht im Inserat); bei Kleinanzeigen und eBay zahlt der Käufer das Porto zusätzlich oder, bei „Versand inklusive“, geht es vom Erlös ab. Die Rechnung nennt Paket, Quelle und Stand.
- Stapel als Arbeitsliste: Kopfzeile „2 Teile brauchen dich“ öffnet das erste offene Teil, je Zeile genau eine nächste Aufgabe (Angaben prüfen, Preis festlegen, Übergeben, „Preis bei Vinted ergänzen“, Online stellen, Verkauf eintragen, Verschicken). Summe „Bestätigte Inseratspreise“: nur Preise, die der Verkäufer selbst gesetzt hat. Nach der Übergabe: „Nächstes offenes Teil“ und „Weiter fotografieren“.
- Übergabe je Plattform am Teil: Teilen-Knopf, dazu einzeln „Titel kopieren“, „Text kopieren“, „Foto sichern“, „Vinted öffnen“ (Name der Plattform). „Ist online“ setzt nur der Verkäufer. „Inserat ohne Preis teilen“ (im Stapel „Ohne Preis für … teilen“) ist eine eigene Wahl; so ein Teil geht nicht zurück unter „Angaben prüfen“, sondern steht im Zustand „In Wiederwert fertig, Preis bei der Plattform ergänzen“ (siehe unten). Die Preisanzeige im Profil auszuschalten löscht keinen Preis.
- Eine Belegregel für jede Ausgabe (`Selling.safeTitle`, `safeKind`, `safeBrand`, `safeDescription`, `safeHashtags`): Name des Teils, Stapelzeile, eBay-Suchbegriff, Tabelle (CSV) und alle Plattformtexte nennen kein Material, keine Marke und keine Größe ohne Beleg oder Bestätigung des Verkäufers. Beispiel: Schuhe mit belegter Ledersohle heißen „Braune Schuhe“, nicht „Lederschuhe“. Mängel bleiben in Vorschau, Bestätigungszeile und Tabelle.
- Stapel für mehrere Teile nacheinander, Angebotsprüfung mit eigenem Vergleichspreis (ohne Vergleichspreis kein Urteil und kein Vorschlag, nur auf Wunsch ein „Verhandlungsbeispiel“).
- Verkaufs-Fahrplan je Teil wie eine Paketverfolgung: Preis festlegen, einstellen, verkaufen, verschicken. Seit 3.12. (im Code, immer, nicht nur mit dem Schalter): Preis festlegen und Teilen haben nur noch einen Platz, das Teil im Stapel; der Fahrplan zeigt in den ersten beiden Schritten einen Verweis dorthin („Am Teil festlegen“, „Am Teil teilen“, `plan.ref.price.go`, `plan.ref.share.go`, `Views/SellPlanView.swift`) und übernimmt ab „online“ (Preis senken, Verkauf eintragen, Versand). Karte: `docs/qualitaet/wiederwert-navigationskarte.md`.
- Einnahmen-Übersicht mit Sparziel; eigene Verkäufe („Für 28 € verkauft“, darunter klein die alte Orientierung) werden zum eigenen Richtwert.

## Was sich mit der nahen Fassung geändert hat (Zweig `claude/project-thread-e4wcma`, TestFlight Build 116)

Quelle der Nummer 116: Auftrag DA-0023; im Repo steht sie nicht (nicht nachgeprüft). Alles Folgende gilt nur, wenn die **nahe Fassung** eingeschaltet ist: in TestFlight ab Werk ein (Beleg der Quittung `sandboxReceipt`), im App Store und in Entwicklungs-Läufen (Tests, Bilder) ab Werk aus. Der Schalter `released` steht auf `false`, die Freigabe für alle gibt erst der Inhaber (`Sources/NewSurface.swift`, `Tests/NewSurfaceTests.swift`). Einen Schalter in der App zum Zurückwechseln gibt es nicht (WW-0166 berichtigt; nur das Startargument `-newSurface YES` bzw. `NO` aus Xcode und den Bildschirmfoto-Läufen setzt den gespeicherten Wert `newSurface`). Ist der Schalter aus, bleibt die alte Oberfläche unverändert. Was gesendet wird, steht im Datenblatt unten; die nahe Fassung fügt nur die Übertragungsart `stream` (Wert true) hinzu (Zeile im Datenblatt). Der Abfang-Test läuft seit WW-0107 zusätzlich mit eingeschalteter naher Fassung (grün im Nachweis-Lauf 47997340401; seit WW-0122 auch mit 4 Fotos und für den eBay-Weg), dazu seit WW-0171 der Strom-Weg (`DataSheetTests.testStreamPathSendsSameFieldsPlusStream`: dieselben Felder wie am Stück, nur `stream` kommt dazu und bleibt beim Vermittler).

| Was | Wie es jetzt ist | Beleg |
| --- | --- | --- |
| Ergebnis als Inserat-Formular (WW-2/WW-0003) | Reihenfolge von oben nach unten: Fotoleiste (Teil, Etikett, Mängel; Antippen vergrößert, höchstens 3), Stand-Zeilen, Titel und Beschreibung, Rückfrage „Größe fehlt“ (nur wenn offen), Angaben, Preis, Versand (steht im Preis-Schritt, sobald ein Preis gewählt ist), Rest. Fester Knopf unten im neuen Stil. Früher stand der Titel zuerst | `Sources/ResultForm.swift` (`sections`, `maxPhotos`, `photoLabels`), `Views/ItemResultView.swift` (`formSection`, `photoStrip`), `Tests/ResultFormTests.swift` |
| Marke, Größe, Zustand als Auswahlzeilen (WW-3/WW-0004) | Drei Zeilen. Ohne Beleg oder Bestätigung steht „bitte wählen“, nie ein erfundener Wert. Menü: Wert übernehmen, Bestätigung zurücknehmen, „Ohne Marke“ / „Ohne Größe“ (nur wenn das Foto den Wert nicht belegt), „Ändern oder ergänzen“. Zustand als feste Liste (Neu mit Etikett, Sehr gut, Gut, Deutliche Gebrauchsspuren, Stark getragen); wer eine Stufe wählt, bestätigt den Zustand. Früher Abhak-Liste | `Sources/FactPick.swift` (`rows`, `options`, `grades`), `Views/FactPickRows.swift`, `Tests/FactPickTests.swift` |
| Preisart (WW-4/WW-0005) | Zum gesetzten eigenen Preis: Festpreis oder VB; dazu „Zu verschenken“ ohne Betrag als eigene Wahl. Im Text steht die Art **nur bei Kleinanzeigen** („Preis: 30 € VB“, „Zu verschenken“). Bei Vinted und eBay bleibt der Text wie bisher; „zu verschenken“ ersetzt dort die Pflichtangabe Preis nicht (der Preis fehlt weiter, Zustand „bei der Plattform ergänzen“). Ohne Preisart oder bei ausgeschalteter Preisanzeige: Text wie bisher. Die App wählt nie selbst eine Preisart. Einen Preis schlägt die neue Oberfläche nur vor (Mitte der Orientierung, WW-0079/0097); er bleibt „Preis offen“ und zählt nirgends, bis der Verkäufer ihn wählt, ändert oder weitergibt (WW-0102) | `Sources/PriceKind.swift` (`showsInText`, `coversPrice`, `listingLine`, `listingKind`), `Views/PriceKindRow.swift`, `Sources/Selling.swift` (`platformGaps` mit `coversPrice`), `Tests/PriceKindTests.swift` |
| Vorschau vor dem Teilen (WW-5/WW-0006) | Der Knopf „Inserat für … teilen“ öffnet zuerst das Blatt „So sieht dein Inserat aus“ (Foto, Titel, Preis oder „Ohne Preis“, Text). Es zeigt genau den Inhalt, der geteilt wird (`HandoverPayload`), erfindet nichts. Geteilt wird erst mit dem Knopf im Blatt; „Zurück und ändern“ geht zurück. Seit dem Fehler vom 6.12. erscheint sie auch beim ersten Tipp (Teil wird dafür zuerst abgelegt). Das ist ein Tipp mehr als bisher. Ausnahme (WW-0079, WW-0179): Sind Börsen gewählt, führt der Knopf zur Börsen-Karte im Ergebnis bzw. direkt in die Einstell-Hilfe der klaren Börse; die Vorschau bleibt über „Teilen“ erreichbar | `Sources/ListingPreview.swift`, `Views/ListingPreviewSheet.swift`, `Views/ItemResultView.swift` (`handOverOrPreview`), `Tests/ListingPreviewTests.swift` |
| Erfolgsseite nach der Übergabe (WW-6/WW-0007) | Eigene Seite „Übergeben, noch nicht online“ mit „Ja, ist online“ (nur solange das Teil noch nicht online ist), „Nächstes offenes Teil“, „Weiter fotografieren“, „Zurück zum Inserat“ und, wenn erlaubt, „Rückgängig“. „Online“ setzt nur der Tipp des Nutzers. Nach „Ja, ist online“ heißt die Überschrift „Als online eingetragen“. Kein Konfetti | `Sources/AfterShare.swift` (`showsOwnPage`, `PageAction`, `canMarkOnline`), `Views/AfterSharePage.swift`, `Tests/AfterShareTests.swift` |
| Stapel-Zeilen wie „meine Inserate“ (WW-7/WW-0008) | Foto links, Titel, Preis (nur ein bestätigter Inseratspreis, bei verkauften der Erlös; sonst „Preis offen“ in Orange oder „Ohne Preis“), Stand, eine nächste Aufgabe. Langes Drücken: „Bearbeiten“, „Als verkauft eintragen“ (nur bei online), „Löschen“. Gruppen, Suche, Summe bleiben | `Sources/StackRowContent.swift`, `Views/SurfaceStackRow.swift`, `Views/StackView.swift` (`stackRow`, `surfaceMenu`), `Tests/StackRowContentTests.swift` |
| Diktat-Hinweis (WW-8/WW-0009) | Das Beschreibungsfeld vor der Auswertung nennt „tippen oder diktieren“. Gilt immer, nicht nur mit dem Schalter | `Sources/Recipe.swift` (`descriptionPrompt`), `Resources/de.lproj/Localizable.strings` (`scan.describe`) |
| Gestaltungswerte (WW-1/WW-0002) | Farben, Abstände, Formen der nahen Fassung an einer Stelle; Violett, nicht Kleinanzeigen-Grün | `Sources/Design/SurfaceStyle.swift` |
| Fahrplan-Verweise vom 3.12. | In APP.md als „nicht gebaut“ geführt, im Code vorhanden (immer, nicht hinter dem Schalter) | `Views/SellPlanView.swift` (`referenceCard`) |

Gleich geblieben: Datenblatt, Zustimmung, faire Obergrenze, Gratis-Teile, Porto-Tabelle, Belegregel, Zustand „bei der Plattform ergänzen“, gescheiterte Auswertung, Angebot prüfen, Einnahmen. Die alte Oberfläche (Schalter aus) zeigt den Titel zuerst und teilt mit einem Tipp.

**Noch offen (bewusst nicht entschieden oder nicht belegt):**
- **W-12 Gerätetest:** weiter nicht ausgefüllt, Sache des Inhabers am echten iPhone. Die Vorschau ersetzt ihn nicht.
- **Preisart bei Vinted und eBay:** Ob dort eine Entsprechung zu „VB“ besteht, ist nicht belegt. Darum steht die Art nur im Kleinanzeigen-Text (`PriceKind.showsInText`). Im Gerätetest mit abfragen.
- **KI-Preis später:** Die App schlägt keinen Preis vor und keine Preisart. Ein KI-Preis käme erst nach besserer Messung (die Preis-Orientierung traf an neuen Teilen 6 von 20), ist nicht gebaut.
- Freigabe der nahen Fassung für alle (`NewSurface.released`) liegt beim Inhaber; bis dahin im App Store aus.
- Gerätetest-Hinweis: Mit eingeschalteter nahen Fassung öffnet „Inserat für … teilen“ erst die Vorschau; der Teilen-Knopf steht darin. Ausnahme (WW-0079, WW-0166 nachgetragen): Sind Börsen gewählt (nach der Einrichtung oder mit der Vorauswahl des Landes), führt der Knopf zuerst zur Einstell-Hilfe der Börsen im Ergebnis; die Vorschau bleibt über „Teilen“ erreichbar.
- Gerätetest-Punkt für den ersten TestFlight-Rundgang (WW-0142, WW-0151): Profil › „Sicherung“ › „Sicherung einlesen“ mit einer Datei aus einem anderen Stapel. Danach ohne Neustart zum Stapel wechseln: Erscheinen die neuen Teile sofort? Das Einlesen speichert über einen eigenen Datenkontext im Hintergrund; ob die Stapel-Ansicht das unter iOS 17 gleich zeigt, ist nur am Gerät prüfbar. Falls nicht: Ansicht nach dem Einlesen neu laden lassen, aber nur die Liste (WW-0159 baute die ganze Stapel-Ansicht neu auf; WW-0161 hat das zurückgenommen, weil dabei ein offenes Teil, ungespeicherte Eingaben, Filter und die Scroll-Stelle verloren gingen). Auch nach einem Teilerfolg („Abgebrochen, nachdem n Teile eingelesen waren“) prüfen. **WW-0192:** Nach dem Einlesen (auch Teilerfolg mit mindestens einem Teil) stellen Stapel und Einnahmen nur ihre Abfrage neu (`StackReload`, Zähler `reloadToken`); die Ansichten bleiben stehen, offene Teile, Eingaben, Filter und Scroll-Stelle bleiben erhalten. Ob das unter iOS 17 reicht, bestätigt erst das Gerät.
- **Weitergeben und Einrichtung (WW-0163, 0166, 0168, 0170, 0173):** Die Börsen-Einrichtung kommt beim dritten Teil, das weitergegeben wird; gezählt wird je abgelegtem Teil, ein zweiter Tipp am selben Teil zählt nicht und fragt nicht. „Bei mehreren Börsen einstellen“ erscheint ab zwei tafelfähigen Teilen (nicht verkauft, brauchbare Auswertung) und zwei gewählten Börsen, auch vor der Einrichtung (WW-0174: Schwelle zählt tafelfähige Teile).
- **VoiceOver bei Fehlern (WW-0170, 0173, 0174):** Die Fehlerseite des Kerns sagt die App einmal an, wörtlich wie sichtbar. Die Ablehnungs- und die Qualitätsseite sagt der Kern seit Kern-PR 532 selbst an; die App schweigt dort. „App fehlt, Webseite geöffnet“ wird bei der Rückkehr zur App angesagt (verfällt nach 5 Minuten).
- **Bedienhilfen-Prüfung (WW-0181, 0185):** Apples Prüfung im Simulator auf fünf Seiten, hell/dunkel/größte Schrift, gemessen 2 s nach dem Erscheinen (sonst Messfehler durch die Einblendung). Stand Lauf 48279570347: 34 Befunde, kein „Contrast failed“; „Dynamic Type teilweise“ bei „Schließen“ ist eine Grenze der Navigationsleiste (dort gilt die vergrößerte Anzeige bei langem Drücken, WW-0184), bewusst so gelassen.
- **UI-Rundgänge im Simulator (WW-0172, 0175, 0176):** Ziel `WiederwertUITests` (eigenes Schema, nicht in der normalen CI), Start mit `-qaReset YES` (nur Debug-Bauten: Einstellungen, Schlüsselbund-Einträge der App und Teile gelöscht; `Sources/QAReset.swift`), Kamera mit `-qaShutter`, Auswertung mit dem Beispiel-Ergebnis. Wege und Grenzen (`UITests/HauptwegeUITests.swift`, Zeilen „QA-TIPPS“ im Protokoll): Erststart mit Fragebogen bis zum ersten Ergebnis (7, Grenze 8), zweites Teil bis Inserat (3, Grenze 4), Stapel bis Häkchen-Tafel (3, Grenze 3), Ergebnis bis Einstell-Hilfe einer Börse (2, Grenze 2; Messlatte 1). Belegt nicht: echte KI (das Beispiel zählt nicht als Gratis-Auswertung), Gerät, Bezahlseite, Übergabe in eine installierte Börsen-App (bis zur Webseite in Safari belegt, WW-0183), Zeit gegen einen KI-Chat. Ein Beispiel-Ergebnis legt die App beim bloßen Schließen nicht ab.
- **Häkchen-Tafel (WW-0175, 0177, 0178, 0182):** „Teile wählen“ wählt jedes tafelfähige Teil vor, das bei einer gewählten Börse noch nicht da ist. „Schon da“ heißt: im Assistenten abgehakt oder dort als Anzeige eingestellt bzw. verkauft (`ClosetItem.isAlreadyOn`). „Ist online? Ja“ setzt bei genau dieser Plattform Häkchen und Anzeige (`BoerseOnline.mark`); nur ältere Teile ohne jeden Vermerk zählen über Plattform und Stand. Die Tafel merkt sich keine „zuletzt benutzte“ Börse.
- **Übergabe in einem Tipp (WW-0179, 0182, 0185):** Ist von den gewählten Börsen nur eine offen (noch nicht eingestellt), oder ist die zuletzt selbst gewählte noch gewählt und offen, öffnet „Inserat weitergeben“ deren Einstell-Hilfe direkt (`BoerseDirect`); VoiceOver sagt die Börse und den Rückweg an. „Andere Börse wählen“ führt mit einem Tipp zurück zur Karte aller gewählten Börsen; VoiceOver steht danach auf der Überschrift der Karte (WW-0186). Karte und Tafel nutzen dieselbe „schon da“-Regel (`isAlreadyOn`, auch für älteren Bestand). Sonst wie bisher zur Karte.

- **Runde 6 (25.12.2026, nur neue Oberfläche):** Die Tafel „Bei mehreren Börsen einstellen“ öffnet jetzt dieselbe Reihe wie „Veröffentlichen“ (eigene Preise je Börse, Zustimmung, Tagesgrenze, Warnung vor doppelten Anzeigen); was vielleicht schon bei der Börse steht, ist nicht vorausgewählt. „Doch nicht online“ nimmt „online“ zurück (`Video12Offer.undoOnline`), vor dem nächsten Formular kommt die Warnung. Wo Etikami nicht weiß, ob eine Anzeige steht, fragt es „Schon online?“ und behauptet nichts. Beträge zeigen Cent, wenn sie welche haben (`Money.exact`). Eigene Bezahlseite `Sources/Showcase/Bezahlseite.swift` mit eigener Wurzel (`ShowcaseRoot`); Käufe weiter nur über den Kern. Der kurze Datenschutzsatz im Profil (`core.settings.privacy.body.short`) ist mit dem Datenblatt unten abgeglichen: Fotos und einige Angaben gehen über den Vermittler an den KI-Dienst, gespeichert wird bei uns nichts. Tests: `Tests/WWRound6Tests.swift`.

## Zustand „In Wiederwert fertig, bei der Plattform ergänzen“ (W-13)

Fehlt im übergebenen Inserat eine Pflichtangabe der Plattform, nennt Wiederwert sie und erfindet sie nicht (`Selling.platformGaps`, `PlatformGap`, `StackTask.completeAtPlatform`).

| Frage | Regel |
| --- | --- |
| Welche Angaben? | Preis (alle drei Plattformen); Größe bei Kleidung und Schuhen (Vinted und eBay; bei Kleinanzeigen freiwillig). Annahme Stand 11/2026, im Gerätetest unten gegenprüfen (`ListingPlatform.requiredFields`) |
| Wann fehlt der Preis? | Wenn keiner im Inserat steht: bewusst ohne Preis übergeben (`PriceOrigin.none`) oder Preisanzeige im Profil aus |
| Wann fehlt die Größe? | Wenn das Teil eine braucht (Gruppe der Auswertung: Kleidung, Schuhe, Kindersachen; nicht Taschen, Kleines, Sonstiges) und sie weder belegt noch vom Verkäufer bestätigt ist. Dann steht sie auch nicht im Text |
| Wo steht das Teil? | Nach der Übergabe in einem eigenen Abschnitt „In Wiederwert fertig, bei der Plattform ergänzen“, vor „Inserat fertig“. Nicht unter „Angaben prüfen“ |
| Was steht in der Zeile? | Die Aufgabe mit Namen: „Preis bei Vinted ergänzen“, „Größe bei eBay ergänzen“, „Preis und Größe bei Vinted ergänzen“. Keine Zahl |
| Zählt die Übergabe als vollständig? | Nein (`Selling.handoverComplete`). Das Teil zählt bei „… brauchen dich“ mit, nicht in der Zahl „Inserat fertig“, und bleibt orange (Messlatte Nr. 37) |
| Wann ist es online? | Nur wenn der Verkäufer „Ja, ist online“ antippt. Die App setzt das nie selbst |

## Gescheiterte Auswertung (W-14)

| Fall | Was der Nutzer sieht | Gratis-Teil | Im Stapel |
| --- | --- | --- | --- |
| Kein Netz, Dienst antwortet nicht, Guthaben leer, Auswertung pausiert | Fehlerseite des Kerns: Grund, „Es wurde nichts abgelegt und kein Gratis-Teil gezählt.“, Knopf „Noch einmal“ (dasselbe Foto), „Neues Foto machen“ | nicht gezählt | nichts |
| Antwort nicht lesbar | wie oben | nicht gezählt | nichts |
| Antwort kam, aber ohne brauchbares Inserat (kein Name, kein Text) | „Die Auswertung war unvollständig“ mit demselben Satz, „Neues Foto machen“ | nicht gezählt | nichts |
| Kein verkaufbares Teil auf dem Foto | „Das konnten wir nicht bewerten“ | nicht gezählt | nichts |
| Beispiel-Ergebnis (Auswertung nicht eingerichtet) | Ergebnis mit dem Beispiel-Hinweis des Kerns | nicht gezählt | nur wenn der Nutzer selbst ablegt |

Gezählt wird im Kern erst nach einer brauchbaren Antwort (`ScanFlowView`, `countsAsScan`, `recordSuccessfulScan`); die App liefert die Regel dazu (`Selling.countsAsFreeItem`, `Selling.scanVerdict`, Test `HandoverTests`). Ein Teil entsteht nur auf der Ergebnisseite, und die gibt es ohne brauchbares Ergebnis nicht.

## Gerätetest Übergabe (W-12, füllt der Inhaber am echten iPhone aus)

So geht der Test: Für jede Plattform zwei verschiedene Teile direkt nacheinander übergeben (erst Teil 1 ganz, dann Teil 2), jeweils über „Inserat für … teilen“ (bis 3.12.2026 „An … übergeben“; der Tipp öffnet das Teilen-Menü des iPhones, in der nahen Fassung erst die Vorschau, darin derselbe Knopf) und, falls etwas fehlt, über „Titel kopieren“, „Text kopieren“, „Foto sichern“. Danach im Entwurf der Plattform nachsehen und je Feld eines eintragen:

- **richtig** = richtig angekommen, ohne Nacharbeit
- **Hand** = von Hand eingefügt (kopiert und dort eingesetzt, oder Foto aus der Mediathek gewählt)
- **offen** = nicht angekommen oder noch nicht geprüft

Wichtig bei Teil 2: In keinem Feld darf etwas von Teil 1 stehen. Steht dort etwas vom ersten Teil, in der Spalte „Rest vom vorigen Teil?“ „ja“ eintragen und das Feld nennen; das ist ein Sperrfehler.

| Plattform | Teil | Foto | Titel | Beschreibung | Preis | Rest vom vorigen Teil? | Datum, iOS, App-Stand |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Vinted | 1 | | | | | (entfällt) | |
| Vinted | 2 | | | | | | |
| Kleinanzeigen | 1 | | | | | (entfällt) | |
| Kleinanzeigen | 2 | | | | | | |
| eBay | 1 | | | | | (entfällt) | |
| eBay | 2 | | | | | | |

Zusätzlich je Plattform ankreuzen (für W-13): Verlangt die Plattform vor dem Veröffentlichen einen Preis? Vinted ☐ ja ☐ nein · Kleinanzeigen ☐ ja ☐ nein · eBay ☐ ja ☐ nein. Verlangt sie bei Kleidung eine Größe? Vinted ☐ ja ☐ nein · Kleinanzeigen ☐ ja ☐ nein · eBay ☐ ja ☐ nein.

Noch ein Handgriff für die Zwischenablage: Bei Teil 1 „Titel kopieren“ antippen, zurück in den Stapel, Teil 2 öffnen, nichts kopieren, zur Plattform wechseln und dort „Einfügen“ versuchen. Erwartet: Es wird nichts eingefügt (nicht der Titel von Teil 1). Ergebnis: ☐ nichts eingefügt ☐ Titel von Teil 1 eingefügt (Sperrfehler).

Was die App dafür tut: Der Teilen-Inhalt und jeder kopierte Text werden bei jedem Tipp neu aus genau diesem Teil gebaut (`Selling.handoverPayload`, Test `HandoverTests`). Öffnet der Verkäufer ein anderes Teil oder wechselt die Plattform, verwirft die App eigene Textänderungen und einen offenen Teilen-Inhalt des vorigen Teils und leert die Zwischenablage, falls darin noch ihr eigener Text vom vorigen Teil liegt (`HandoverClipboard`). Beworben wird nur, was diese Tabelle trägt (`STORE.md`, Regeln).

## Neue Gestaltung zum Testen (`LookVariant`)

Umschalten: Profil, „Gestaltung zum Testen“, nur in Testversionen mit der neuen Oberfläche; voreingestellt „Bisher“, „Alle Daten löschen“ stellt zurück. Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

- **Startseite** (`Sources/Showcase/FreeStart.swift`): Das dringendste Teil ist die Überschrift, sein offener Schritt steht farbig darunter („Größe fehlt noch“, passend zum Knopf; was danach fehlt, sagt die Seite des Teils), dann das Bild groß und ein Knopf, der hinführt; unter „Weitere Teile“ die übrigen klein ohne Kasten zu dritt (lange Wörter: zu zweit), „Online“ mit vollem Haken, „Begonnen“ mit leerem Kreis. Ist nichts offen, steht das neueste Teil mit seinem Stand da. Prüfen, Begonnen, Online und Verkauft (mit den Einnahmen) liegen mit Zahlen im „…“-Menü. Sehr große Schrift: Zeilen statt Spalten.
- **Seite eines Teils** (`Sources/Showcase/BoldDraft.swift`, nach dem Foto und aus der Startseite): eine Frage als Überschrift (Größe, Zustand, Marke, Preis, dann die Börsen), darunter Preis, Angaben, Text und ein Knopf. Ein Vorschlag wird erst mit eigenem Tipp zum Preis; sonst heißt der Knopf „Inserat ohne Preis teilen“ und der Preis bleibt draußen. War die Zeile mit den Angaben noch nicht über dem Knopf zu sehen, nennt eine Rückfrage, was der Tipp bestätigt. Fehlen Angaben, stehen sie über dem Knopf als Zeile „Noch offen: 5“ mit den Namen darunter (ab vier: die ersten zwei „und 3 weitere“, VoiceOver nennt alle) und „Ergänzen“ zur nächsten offenen Angabe (den Ort zum Ergänzen hört VoiceOver). Solange eine Frage offen ist, ist der Knopf nur Text ohne Rand und heißt „Bestätigen, mit Lücken teilen“ („Bestätigen“ bleibt: Der Tipp bestätigt Marke, Zustand und Mängel durch den Verkäufer). Bestätigt er noch Angaben, lautet die Überschrift „Stimmt alles?“, danach „Bereit zum Teilen“.
- **Freistellen** (`Sources/Showcase/Cutout.swift`): macht das iPhone selbst (`VNGenerateForegroundInstanceMaskRequest`), ein Bild nach dem anderen im Hintergrund, nichts wird gesendet. Berührt das Teil den Bildrand, ist die Maske zu klein, zu groß oder zerfasert, oder klappt es nicht, bleibt das runde Foto. Grenzwerte: `CutoutMask`.
- **Ablage:** Ordner `Ausschnitte` im Zwischenspeicher der App, je Teil einer, nicht in der Sicherung. Wird mit dem Teil und mit „Alle Daten löschen“ gelöscht; jede neue Stelle, die ein Teil löscht, muss `CutoutStore.shared.forget` rufen (Test `testEveryDeleteForgetsTheCutout`).
- **Belegbilder:** Der Simulator kann nicht freistellen. `FreeSamples` legt fertige Ausschnitte bei (`Resources/Samples/frei-*.png`), jedes Teil mit eigenem Bild und Namen in allen acht Sprachen (`sample.name.*`); `-shotStock 12` und `30` zeigen darum beide zwölf offene Teile.
- **Nur am Gerät zu prüfen:** Güte und Dauer des Freistellens an echten Fotos.
- **Gescheiterte Auswertung** (`Sources/Showcase/BoldFailure.swift`): Lag es nicht am Foto, bleibt es groß da, und „Selbst ausfüllen“ ist eine eigene Zeile (ohne Internet der einzige Weg, der weiterführt). War kein Teil zu erkennen, steht das eigene Foto neben dem Beispiel, darunter die drei Tipps. Belegbild dafür: `-shotRejected YES` zusammen mit `-shotScan YES -shotError YES`, nur Debug.

## Besonderheiten
- Hinweis in der App: unabhängig, nicht mit Vinted, Kleinanzeigen oder eBay verbunden. Preise sind grobe Orientierung, keine Vorhersage.
- Gebühren der Marktplätze stehen im Kern (`Marketplaces`, Stand 11/2026) und müssen vor dem Start geprüft werden.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Porto-Tabelle (Stand 11/2026, vor dem Start prüfen)

Hinterlegt in `Sources/Shipping.swift` (`Postage`). Privatkunden, online frankiert, Versand innerhalb Deutschlands. Nachgeschlagen am 30.11.2026. In der App steht neben jedem Porto „Quelle: dhl.de, Stand 11/2026“.

| Wahl in der App | Paket | Grenzen | Preis | Quelle |
| --- | --- | --- | --- | --- |
| Päckchen S | DHL Päckchen S | bis 2 kg, 35 × 25 × 10 cm, ohne Sendungsverfolgung | 4,19 € (ab 1.1.2027: 4,49 €, in der App nach Datum umgestellt) | dhl.de, Seite „Paket und Päckchen deutschlandweit versenden“; Änderung laut Pressemitteilung DHL Group vom 13.11.2026 |
| Päckchen M | DHL Päckchen M | bis 2 kg, 60 × 30 × 15 cm, ohne Sendungsverfolgung | 5,19 € | dhl.de |
| Paket bis 5 kg | DHL Paket 5 kg | bis 5 kg, 120 × 60 × 60 cm, mit Sendungsverfolgung | 7,69 € | dhl.de |
| (nicht wählbar, nur in der Tabelle) | DHL Paket 2 kg | bis 2 kg, 60 × 30 × 15 cm, mit Sendungsverfolgung | 6,19 € | dhl.de |
| Vergleich zu Päckchen S | Hermes S-Paket, Haustür | längste plus kürzeste Seite bis 50 cm | 5,79 € | onlinemarktplatz.de (Bericht über die Preisliste seit 2.3.2026); nicht auf myhermes.de gegengelesen, bitte prüfen |
| Vergleich zu Päckchen M | Hermes M-Paket, Haustür | längste plus kürzeste Seite bis 80 cm | 6,99 € | wie oben, bitte prüfen |
| Abholung | – | – | kein Porto | – |

Gerechnet wird nur mit den DHL-Werten; Hermes steht als Vergleichszeile darunter. Ohne gewählte Größe rechnet die App mit keinem Porto. Die Paketgröße ist ein Vorschlag nach Art des Teils (Schuhe, Strick, Hosen: Päckchen M; Jacken, Stiefel: Paket; Oberteile, Kleines: Päckchen S) und gilt erst, wenn der Verkäufer sie übernimmt. Gespeichert je Teil (`ClosetItem.parcelSize`, `shippingIncluded`), nur auf dem iPhone.

## Offene Punkte
- Keine Live-Daten der Marktplätze (Entscheidung des Inhabers 29.11.: Orientierung plus Weg zu echten Verkäufen, kein eBay-Datenzugang).
- Store-Text, Store-Bilder, Hinweise für die Apple-Prüfung und die Abo-Prüfliste liegen in `STORE.md` (Entwurf, Stand 30.11.2026).
- Weitere Länder (eigene Marktplätze je Land) folgen über `Marketplaces` im Kern.
- Nahe Fassung: Freigabe für alle, Gerätetest W-12, Preisart bei Vinted und eBay, KI-Preis später: siehe Abschnitt „Was sich mit der nahen Fassung geändert hat“.

## Wünsche an den Kern
- Begrüßung: eigene Beschriftung für den Knopf der ersten Seite (heute fest „Weiter“). Wiederwert möchte dort „Erstes Teil fotografieren“ (Astra 4, Nr. 8); heute steht das erst auf der letzten Fragebogen-Seite (`finishTitle`).
- Profil: Gratis-Zeile als ein Satz mit Zahl (z. B. „Noch %d Teile gratis erfassen“). Heute stehen Text (`settings.freeLeft`, ohne Platzhalter) und Zahl getrennt; Wiederwert setzt „Teile noch gratis erfassen“ mit der Zahl rechts.
- Bezahlseite: Satz „was der gewählte Tarif zusätzlich ermöglicht“ je Tarif und eine eigene Zeile für die Gratis-Teile direkt über den Tarifen (heute nur Unterzeile und Hinweis unter den Tarifen).
- W-14: Die Seite „Foto passt nicht“ (`ScanRejection`) kennt nur „Neues Foto machen“. Für eine unvollständige Antwort wäre ein zweiter Knopf „Noch einmal“ mit demselben Foto richtig (wie auf der Fehlerseite).
- W-14: Der Kern zählt ein Beispiel-Ergebnis (Auswertung nicht eingerichtet) wie eine echte Auswertung, wenn die App es nicht ausschließt. Wiederwert schließt es über `countsAsScan` aus; besser wäre die Regel im Kern.
- Zustimmung: eigene vierte Zeile für einen getrennten Vorgang (bei Wiederwert die eBay-Suche). Heute steht sie als Hinweis (`consentNote`) unter den drei Punkten.

## Datenblatt (Messlatte 3.0, Punkt 4)

Wortlaut in App, Store-Text und Datenschutzseite (B-3): „Dein Bestand wird nur auf dem iPhone gespeichert.“ Bestand heißt: Teile, Inserate, eigene Preise, Verkäufe, Prüfungen. Das gilt nicht pauschal für alles: Zur Auswertung gehen Fotos und die folgenden Angaben über den Vermittler an OpenAI. Getrennt davon die eBay-Suche: Nur beim Tipp auf „Verkaufte Artikel ansehen“ geht ein Suchbegriff an eBay. Vor der ersten Auswertung zeigt die Zustimmungs-Seite genau das (eigene Wortlaute in `Recipe.swift`, `texts:` und `consentNote`; Schlüssel `core.consent.*`, `consent.note.ebay`, `core.settings.privacy.*`). Bei „Nicht jetzt“ wird nichts gesendet (der Kern schließt den Ablauf und sperrt den Versand); Stapel, Fahrplan und Einnahmen bleiben nutzbar. Der Satz der Begrüßung (`q.welcome.b3`) wurde am 23.12.2026 richtiggestellt: Er sagte „nur Sprache, Land und Antworten“, es gehen aber auch der eigene Text und eine zufällige Kennung mit. Stand: 2026-11-28, Code-Stand Zweig `claude/project-thread-e4wcma`. Am gebauten Stand geprüft durch den Abfang-Test `Tests/DataSheetTests.swift` (Muster GainPlate): Jede Anfrage wird im Simulator abgefangen und Feld für Feld mit dieser Tabelle verglichen (Teil-Auswertung mit 3 Fotos, Angebot prüfen, Fragebogen-Angaben, Suchbegriff für verkaufte Artikel). Seit WW-0031 prüft er zusätzlich mit dem Absender wie in der App (mit Zustimmung) und ordnet jedes gesendete Feld einer Zeile dieser Tabelle zu; die Tabelle wird dafür aus dieser Datei gelesen. Beleg am gebauten Stand: Lauf https://github.com/nielspiter/Neue-App/actions/runs/47658158535/job/146110772620 (Stand 3b81dd04 auf Wegwerf-Zweig, „Executed 260 tests, with 0 failures“). Der ältere Abfang-Test ohne diese Zuordnung hatte keinen Lauf-Beleg im Datenblatt.

| Angabe | Wann | An wen | Wofür |
| --- | --- | --- | --- |
| Fotos (in Wiederwert 1 bis 4: von der Kamera das Teil und bis zu zwei Zusatzfotos, aus „Fotos sortieren“ bis zu vier Fotos eines Artikels (WW-0111); der Kern lässt höchstens 4 zu; als JPEG neu gespeichert, ohne Ortsangaben) | bei „Auswerten“, erst nach der Zustimmung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) | Auswertung |
| Sprache und Land des iPhones (z. B. „de“, „DE“) | mit jeder Auswertung | Vermittler → KI-Dienst | Sprache der Antwort, Währung und Marktplätze |
| Optionaler Text des Nutzers zum Foto | nur wenn eingetippt | Vermittler → KI-Dienst | Auswertung |
| Korrekturen des Nutzers (`user_correction`): Eingaben im Korrektur-Blatt, der gewählte Zustand oder der Text vom Etikett, den das iPhone liest und der Nutzer vorher sieht und bestätigt (das Foto vom Etikett wird weder gesendet noch gespeichert) | nur bei „neu bewerten“ | Vermittler → KI-Dienst | neue Auswertung derselben Fotos |
| Bevorzugte Marktplätze und Verkaufsziel aus dem Fragebogen (`preferred_markets`, `goal`) | mit jeder Auswertung | Vermittler → KI-Dienst | Empfehlung des Marktplatzes, Preisstrategie. Färbt das Urteil nicht über Echtheit oder Zustand |
| Art der Auswertung (`mode` = `check_offer`) | nur bei „Angebot prüfen“ | Vermittler → KI-Dienst | Auswertung als Kaufangebot statt als eigenes Teil. Nur der feste Wert `check_offer` geht als Zeile in den Nutzertext des Rezepts `resale` (`proxy/src/recipes/resale.ts`, „mode: "check_offer"“), kein Freitext (WW-0165 berichtigt; Stand WW-0031 war „nicht weitergegeben“) |
| Rückfrage des Nutzers zum Ergebnis (`user_question`) | nie: von Wiederwert nicht genutzt, wird nie gesendet (der Kern könnte es, Wiederwert bietet keine Rückfrage an; Stand WW-0031) | niemand | – |
| Suchbegriff für verkaufte Artikel, ohne Preise: Marke (mit Beleg oder vom Verkäufer bestätigt), Modell (nur mit Fundstelle), Art des Teils, Größe (mit Beleg, auch die vom Verkäufer eingetippte); ist nichts davon da, ersatzweise der bereinigte Suchbegriff (`search_query`) oder Name aus der Auswertung. Bei „Angebot prüfen“ stammen die Angaben aus dem fremden Angebot | nur bei Tipp: „Verkäufe ansehen“ im Preis-Schritt des Ergebnisses (Webseite im Browser der App) oder „Verkaufte Artikel ansehen“ bei „Angebot prüfen“ (öffnet Safari) | eBay, als Webseite | Vergleich mit echten Verkäufen |
| Zeitpunkt „Inserat fertig“ (`listingReadyAt`) | beim ersten Kopieren | niemand, bleibt auf dem iPhone | Messung für den Pilot-Test |
| Gemeinsamer App-Schlüssel, App-Kennung und eine zufällige Gerätekennung (`X-Device-Id`, Kern `DeviceID`) | mit jeder Auswertung | Vermittler | Zugang, Wahl des Rezepts, Missbrauchsgrenze. Laut Kern-Strang: zufällig, ohne Personenbezug, vom Vermittler nicht gespeichert; nur Schlüssel der Cloudflare-Begrenzung (Zähler ca. 1 Minute) |
| Kennung des KI-Dienstes, dem der Nutzer zugestimmt hat (`services`, hier „openai“; Eintrag ergänzt mit WW-0031, gesendet wurde das Feld schon vorher) | mit jeder Auswertung, erst nach der Zustimmung | Vermittler | Der Vermittler schickt Fotos und Angaben nur an diesen Dienst |
| Kennung für den Zwischenspeicher des KI-Dienstes (`prompt_cache_key`, z. B. „resale-de“: nur App-Kennung und Sprache, keine Nutzerdaten) | mit jeder Auswertung; setzt der Vermittler, nicht die App | Vermittler → KI-Dienst | Der KI-Dienst rechnet die immer gleiche feste Anweisung günstiger ab |
| Anfrage-Art Strom (`stream`, Wert true) | mit jeder Auswertung eines eigenen Teils in der neuen Oberfläche (Inserat baut sich beim Warten auf); nicht bei „Angebot prüfen“ | Vermittler | Nur die Übertragungsart (Teil-Ergebnisse während des Wartens); kein Inhalt, keine Nutzerdaten (WW-0165 nachgetragen) |

Fenster der Börse (WW-0083, nur Test-Fassungen, Stand 23.12.2026): „Bei … einstellen“ öffnet die Seite „Anzeige aufgeben“ der Börse in
der App; sie lädt direkt von dort. Die Anmeldung macht der Nutzer selbst auf dieser Seite (Etikami liest und speichert kein Passwort).
Ist ein Formular da, kommen Titel, Beschreibung, Preis, Preisart, Zustand, Postleitzahl (falls eingetragen) und bis zu 6 Fotos dieses
Teils von selbst hinein, nur auf Adressen dieser Börse (`MarketWindow.hosts`); abgeschickt wird nur vom Nutzer. Diese Angaben gehen also
an die Börse, nichts an uns. Eigene Eingaben werden nie überschrieben. Anmeldung, Cookies und Zwischenspeicher der Börse bleiben in der
App auf diesem iPhone; „Alle Daten löschen“ entfernt sie (`MarketWebData.clear`) und sagt das vorher. Danach löscht es jeden übrigen eigenen Wert
in den Einstellungen (`DataReset.clearStored`, Test über alle Schlüssel); nur die Zähler der Gratis- und Tagesgrenze bleiben, auch das steht in der Rückfrage. Belegt in
`Tests/MarketWindowRealDataTests.swift` und `Tests/WWRound4Tests.swift` an nachgebauten Formularen, nicht an den echten Seiten.

„Selbst ausfüllen“ (`ManualItem`, neue Oberfläche): Foto, Titel, Text, Zustand und Preis trägt der Nutzer ein. Nichts wird dafür gesendet
oder geschätzt, und es zählt nicht als Auswertung.

Nicht übertragen: Name, Konto, gespeicherte Teile/Inserate/Karten, Verkaufspreise, Kaufpreise, Standort.

Einkaufspreis je Teil (DA-Z2-0011, nur neue Oberfläche): freiwillige Angabe, liegt nur in den App-Daten am Teil (`ClosetItem.purchasePrice`) und dient allein dem Gewinn unter Einnahmen. Er geht in keine Anfrage an den Vermittler, in kein Inserat und nicht in die CSV (belegt in `Tests/DAZ20011PurchasePeriodTests.swift`). Wie alle App-Daten kann er in einer Sicherung des Geräts (iCloud oder Computer) stecken.

Postleitzahl (WW-0070, nur neue Oberfläche, WW-0107 ins Datenblatt): freiwillige Angabe in der Börsen-Einrichtung, nur für Börsen, die beim Einstellen eine PLZ verlangen. Sie liegt nur in den App-Einstellungen dieses iPhones (`BoerseSetup.zipKey`) und geht nur auf Tipp „Kopieren“ im Börsen-Assistenten in die Zwischenablage dieses iPhones (von dort setzt der Verkäufer sie selbst bei der Börse ein). Sie geht in keine Anfrage an den Vermittler, nicht in die eBay-Veröffentlichung und nicht in die CSV; „Alle Daten löschen“ entfernt sie. Belegt in `Tests/WW0107DataSheetTests.swift`. Seit WW-0195 kann sie (wie Versandart, Versanddienst, Preisart und fester Satz) auch je Börse als feste Angabe gespeichert sein (`BoersePreferences`, ebenfalls nur in den App-Einstellungen dieses iPhones); sie fließt dann nur in den Vorschlag der Anzeige dieser Börse (`BoerseDrafts`) und von dort nur per „Kopieren“ in die Zwischenablage. „Alle Daten löschen“ entfernt auch diese Angaben.

Sicherung des Stapels (WW-0110, nur neue Oberfläche, Profil › „Sicherung“): Auf Tipp „Sicherung erstellen“ schreibt Wiederwert alle Teile mit Fotos, Preisen, Einkaufspreisen und Verkäufen in eine JSON-Datei (`StackBackup`) und öffnet das Teilen-Menü; wohin die Datei geht (z. B. „Dateien“, iCloud Drive), wählt der Nutzer. Danach wird die Zwischendatei gelöscht. „Sicherung einlesen“ liest so eine Datei über die Dateiauswahl; vorhandene Teile werden nie überschrieben. Nichts davon geht an Wiederwert oder den Vermittler. Belegt in `Tests/WW0110BackupTests.swift`.

eBay-Verbindung (WW-0081, vorbereitet, noch nicht aktiv): Erst wenn eBay-Schlüssel hinterlegt sind und der Vermittler den Code tauschen kann, erscheint „Mit eBay verbinden“. Die Anmeldung läuft im Systemfenster bei eBay (Passwort nur bei eBay); der einmalige Code (später das Erneuerungs-Zeichen) geht mit dem App-Schlüssel über den Vermittler (`POST /v1/ebay/token`, `EbayProxyExchange`) an eBay (der Vermittler speichert nichts), das Zeichen liegt nur im Schlüsselbund dieses Geräts (`EbayTokenStore`, „nur dieses Gerät“) und wird bei „Trennen“ und „Alle Daten löschen“ entfernt. Inserate gehen dann nur auf Tipp „Bei eBay veröffentlichen“ direkt an eBay (WW-0100, `EbayHTTP`): Titel, Text, Zustand, belegte Marke/Größe, Preis, Menge und die Fotos dieses Teils (Media API), mit dem Zeichen des Nutzers; keine Postleitzahl, nichts an Wiederwert. Ungeprüft bis zur eBay-Sandbox. Diese Zeile wird zur Tabellenzeile, sobald die Verbindung aktiv ist.

Kopiertes bleibt nur auf diesem iPhone (kein Einfügen am Mac per Universeller Zwischenablage) und wird nach 10 Minuten entfernt (`BoerseClipboard`, WW-0076); „Kopieren“ im Teilen-Menü löst der Nutzer selbst aus. Nur auf dem iPhone, ohne Übertragung durch Wiederwert: die Zwischenablage (Titel und Text beim Kopieren; liegt beim iPhone, die Ziel-App liest sie erst beim Einfügen), das Teilen-Menü (der Nutzer wählt das Ziel selbst) und „Foto sichern“ (Mediathek des iPhones). Dazu legt der Börsen-Assistent (neue Oberfläche) beim ersten Tipp auf den großen Knopf je Börse die Fotos des Teils in der Mediathek ab (`BoersePhotoHook`, WW-0073), damit die Börsen-App sie findet; ist „Fotos“ mit iCloud abgeglichen, lädt iOS sie dorthin hoch (Einstellung des Nutzers, nicht Wiederwert). WW-0165 nachgetragen.


Seit 30.11. (Einreich-Stand, W-A): Das Originalfoto eines Teils bleibt immer gespeichert (`ClosetItem.photo`); ein freigestelltes Bild kommt nur dazu (`studioPhoto`) und geht nur in die Übergabe, wenn der Verkäufer es wählt (`useStudioPhoto`, `handoverPhoto`). Beides liegt nur auf dem iPhone. Die Ladenhüter-Erinnerung ist eine Mitteilung des iPhones und wird nur gesetzt, wenn der Schalter „An Ladenhüter erinnern“ im Profil an ist (Standard: aus, `Selling.staleReminderKey`); ohne den Schalter fragt die App dafür auch nicht nach der Erlaubnis für Mitteilungen. „Privatverkauf“ steht in jedem Inseratstext: Fehlt der Hinweis in der Beschreibung, hängt die App ihn an (`Selling.withPrivateSale`, gemeinsamer Fall in `Tests/export-faelle.json`, Nachbau `proxy/test/export_text.ts`). Einstellpreis und Spielraum zum Handeln kommen nur aus dem eigenen Preis (`Selling.haggleFloor`, rund 10 % darunter); aus der groben Orientierung wird keine Untergrenze mehr gebildet. Zahlen aus der Orientierung stehen im Fahrplan nur mit „etwa“ und dem Zusatz „nur geschätzt“. Datenschutzseite `docs/wiederwert/privacy.html` folgt diesem Datenblatt (Stand 30.11.2026; den Verantwortlichen trägt der Inhaber ein).

## Familien-Bausteine (Wiederwert ist Champion der Familie mit Kartenwert, Fundwert, Habgut; Stand 28.11.)

Diese Teile sind so gebaut, dass sie sich später als Baustein in den Kern ziehen lassen (keine Abhängigkeit von Kleidung):

| Baustein | Heute in Wiederwert | Wird im Kern zu |
| --- | --- | --- |
| Sammlung mit Stand | `StackStatus`, `StackGroup`, `Selling.stack`, `StackView` (Suche, Gruppen, Gesamtwert, CSV) | Sammlung mit frei benennbaren Ständen, Suche, Gesamtwert und Export |
| Bestätigen vor Weitergabe | `CheckedFact`, `Selling.factsToConfirm`, `ListingCheckCard` | Liste „Angaben bestätigen“, Knopf erst nach Bestätigung frei |
| Text je Plattform | `ListingPlatform` (Titel-Länge, Hashtags, Seite „einstellen“), `Selling.listing`, `Selling.applying` | Plattform-Profile je Familie (Vinted/Kleinanzeigen/eBay, Cardmarket-frei für Karten) |
| Übergabe | Kern `ShareSheet`, `ListingHandover.items`, Link „… öffnen und Text einfügen“ | Kern `HandoverBar` mit Plattform-Link |
| Ladenhüter und Wochenrückblick | `Selling.staleSuggestion`, `Selling.week` | Erinnerung nach X Tagen, Rückblick-Karte |
| Angebot prüfen | `BargainVerdict`, `Selling.bargainVerdict/counterOffer/resaleMargin`, `BargainView` | Kauf-Prüfung für jede Wert-App (verlangter Preis gegen Schätzung) |
| Ehrliche Sicherheitsstufe | `Selling.confidence` (Spanne, Echtheitszweifel, Beleg vom Etikett) | Regel im Kern-Baustein `ConfidenceBadge` |

## Archiv (Video 10.12.)

Quelle: Video des Inhabers vom 10.12.2026 („Mein Film 12“, `wiederwert-soll-video-2026-12-10.md`). „Archiv“ heißt: aus der
Werks-Ansicht der Testversion (neue Oberfläche an, Vorschau-Schalter ab Werk) heraus, der Code bleibt. Zuschalten im Profil
unter „Archiv“ (nur Test-Fassungen, `PreviewPage.isAvailable`, und nur mit neuer Oberfläche). Jeder Schalter ist ab Werk aus.
Eine Stelle im Code: `Sources/Video12.swift` (`Video12Archive.Item`). App-Store-Fassung (neue Oberfläche aus) ist unverändert.

| Teil | Punkt im Video | Schalter | Zuschalten bringt zurück |
|---|---|---|---|
| Karte „Ein fester Satz am Ende jedes Inserats?“ auf der Übersicht | B5 | `wiederwert.archive.signatureCard` | die Karte auf der Übersicht (ab dem 3. übergebenen Teil); der feste Satz im Profil bleibt immer |
| Abschnitte „Angaben prüfen“ und „In Wiederwert fertig, bei der Plattform ergänzen“ | B6 | `wiederwert.archive.checkSections` | die getrennten Abschnitte der Liste, die Zeile „… fehlt noch eine Angabe“ im Kopf und die Zählung, bei der diese Teile unter „Übergeben“ stehen (erste Kachel wieder „Angaben prüfen“) |
| Reiter „Einnahmen“ | D15 | `wiederwert.archive.earningsTab` | den Reiter in der Leiste unten (und mit Vorschau „Einnahmen neu“ die antippbare Kachel „Verkauft“ im neuen Ablauf) |
| „Einmal fragen statt jedes Mal“ mit Postleitzahl in „Börsen und Angaben“ | E19 | `wiederwert.archive.setupOnce` | Überschrift und Postleitzahl-Feld; die Postleitzahl je Börse bleibt ohnehin unter „Deine Börsen“ bzw. der Seite der Börse |
| „Versandart im Inserat“ als eigene Zeile im Profil | E18 | `wiederwert.archive.profileShipping` | die eigene Zeile im Profil; der Unterpunkt „Versandart“ unter „Versand“ in „Börsen und Angaben“ entfällt dann |
| Antwort-Vorschläge für Käufer („Hallo, danke für dein Interesse …“) im Teil | C12 | `wiederwert.archive.replies` | die Karte mit den fertigen Antworten im Teil |
| Maße-Felder (Länge, Breite, Höhe) unter „Teil ändern“ | C12 | `wiederwert.archive.measures` | die drei Felder; schon eingetragene Maße stehen ohnehin weiter im Inserat |
| „Dein Inserat“ mit „Ändern“/„Kopieren“ je Feld, Teilen für eine Plattform Schritt für Schritt, „Ist online?“ darunter | C12 | `wiederwert.archive.singleSteps` | die bisherige Inserat-Karte im Teil und den Teilen-Block darunter (Preis-Karte bleibt immer) |
| Gruppe „Als Nächstes“ (Nächstes offenes Teil, Weiter fotografieren, Noch einmal so ein Teil, Fahrplan) | C12 | `wiederwert.archive.nextUp` | die Gruppe am Ende des Teils statt des einen Knopfs „Weiter fotografieren“ |
| Börsen-Wahl am Ende des Teils („Bei den Börsen einstellen“ mit „Börsen ändern“) | C12 | `wiederwert.archive.boerseChoiceEnd` | die Karte unten im Teil (Feld-für-Feld-Hilfe je Börse) |
| Reiter „Angebot prüfen“ in der Leiste unten (Inhaber 14.12.2026 nach Test 147: „brauche ich nicht“) | – | `wiederwert.archive.bargainTab` | den Reiter „Angebot prüfen“ |
| Ergebnisseite direkt nach dem Foto: „Inserat weitergeben“ (fester Knopf unten mit den Hinweisen davor), „Dein Inserat“ mit „Ändern“/„Kopieren“ je Feld, Karte „Bei den Börsen einstellen“ | C12 | `wiederwert.archive.resultHandover` | den bisherigen Weg auf der Ergebnisseite (Vorschau, Börsen-Einrichtung beim dritten Weitergeben, Einstell-Hilfe je Börse); ab Werk dort nur Börsen mit Häkchen, „Angebot erstellen“, Inserate je Börse und „Veröffentlichen“ |

Neu ab Werk (kein Archiv, nur neue Oberfläche): Suchfeld „Teil suchen“; vier Kacheln „Angebot prüfen und einstellen“,
„Übergeben“, „Online“, „Verkauft“ (Antippen filtert); Knopf „Angebot einstellen +“ (öffnet die Kamera; steht immer, auch
bei leerer Liste, statt „Teil fotografieren“); im Profil ganz oben jede Börse mit Zustand und Schalter „Hier verkaufe ich“
(„Übergabe an die App“, bei eBay „Verbunden“ nur mit echter Verbindung über eBay selbst); Unterpunkt „Versandart“ nur bei
„Mit Versand“; Frage „Festpreis oder VB“ (vorhandene Voreinstellung `BoerseSetup.negotiable`); Name im Kopf aus
`AppName.display` mit Platz für das Logo rechts (Systemsymbol als Platzhalter).

Teil C (Video 10.12., Punkte 8–14), ab Werk nur mit neuer Oberfläche (`Video12Offer`, Ansichten `Video12OfferViews.swift`):
Fotos eines Teils (Kamera des Kerns bis 4 Fotos bzw. Fotos am Teil bis 10), darunter „Wo soll das Angebot erscheinen?“ mit den
Börsen aus dem Profil als Häkchen (alle vorgewählt, letzte Wahl gemerkt in `wiederwert.offer.checked`) und „Angebot erstellen“:
je Teil und angehakter Börse eine Anzeige je Börse (`BoerseDraft`), Felder genau nach `Boerse.fields`, Festpreis/VB aus
`BoerseSetup.negotiable` bzw. den festen Angaben je Börse. Mehrere Teile: „Fotos sortieren“ → „Alle der Reihe nach auswerten“
(jetzt auch ohne „Neuer Ablauf“), auf jeder Ergebnisseite „Angebot erstellen und nächstes Teil“; jede Auswertung über den Kern.
Darunter „Deine Inserate je Börse“ mit Häkchen je Inserat, „Korrigieren“ (`AdReviewView`) und „Veröffentlichen (n)“; auf der
Übersicht „Inserate prüfen und veröffentlichen“ für alle Teile. Veröffentlichen: eBay direkt nur mit
`BoerseSafety.connectingAvailable` und echter eBay-Verbindung (`EbayConnectCard`); sonst ein Tipp „An <Börse> übergeben“
(Fotos in Fotos, Titel und Beschreibung kopiert, App oder Webseite öffnet sich), abgeschickt wird bei der Börse. Keine
Anmeldung mit Passwort, nichts wird von selbst eingestellt. Der bisherige Weg der Ergebnisseite („Inserat weitergeben“,
Ändern/Kopieren, „Bei den Börsen einstellen“) liegt im Archiv (`resultHandover`). Knopf „Angebot einstellen +“ steht in der
neuen Oberfläche immer (fester Name `createListing`). Feste Namen für die Oberflächen-Tests (`FotoBisInseratUITests`,
`HauptwegeUITests`, `PruefBedienhilfenUITests` gehen den neuen Weg): `offerMarket.<Börse>` (Häkchen), `createOffers`,
`offerRow.<Börse>` (Inserat je Börse), `isOnline.<Börse>`, `publishOffers`, im Blatt „Veröffentlichen“ `handOver.<Börse>`,
`publishNext` und `closePublish`.
