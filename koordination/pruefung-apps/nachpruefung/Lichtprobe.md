# Nachprüfung Lichtprobe (Gradino) · Zweig claude/fotobearbeitung-leitbild

## Lauf 1 · 22.12.2026 · Code 39e97ae7a · CI 50979594191 grün (35 Tests) · Fotos 50983776463
Nachprüfer: frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel. Die Noten sind nicht ganz blind (Aufgabenliste vor den Bildern geöffnet).
**Ergebnis: nicht bestanden → Lauf 2.**

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | 7 | 8,5 |
| menschlich statt KI | 7 | 8 |
| eigenständig | 8 | 8,5 |
| Klarheit | 8 | 7,5 |
| Handwerk | 6 | 7,5 |

Verfahrensfehler von mir: Ich habe `aufgaben.md` vor den Bildern geöffnet. Die Noten standen vor dem Quelltext fest, waren aber nicht blind gegenüber den Gestaltungsaufgaben.
**Urteil: nicht freigeben.** Die alten Fehler P1–P8 sind weitgehend behoben. Die Hell/Dunkel-Regel schlägt aber bei guten Fotos ständig falsch an, und „Alles richten“ und die Serie verschlechtern diese Fotos dann.

### 1. Noten
- leicht/modern **8,5**: Weißer Grund, wenige Linien, ein Hauptknopf (2-start-leer, 5-ergebnis).
- menschlich **8**: Kein Karten-Stapel. 1-fragebogen mit Häkchenliste und kleinem Symbol wirkt aber nach Vorlage.
- eigenständig **8,5**: Das Foto in fünf Lichtstufen (2, 4) hat keine andere App in `vergleich/`.
- Klarheit **7,5**: In 3-befund ist „0“ gewählt, obwohl darüber das dunkle Original steht; „0“ bedeutet hier „unser Vorschlag“.
- Handwerk **7,5**: 9-bezahlseite schneidet „Für immer“ an und lässt unten viel tot; 7b ist halb leer; in 8-profil sitzt der Titel anders als auf den übrigen Seiten.

### 2. Gestaltungsaufgaben
1. **3-befund:** Mitte statt „0“ mit „Vorschlag“ beschriften (13 pt, #006F91). Abnahme: Kein „0“ unter einem Bild, das heller ist als das große Foto.
2. **3-befund:** Die gestrichelte Linie liegt in Bildmitte quer über der Person, der echte Horizont etwa 100 pt höher. Linie auf den Horizont legen oder nur 60 pt kurz am Rand zeigen. Abnahme: Linie schneidet die Person nicht.
3. **9-bezahlseite:** Die drei Verweise in eine Zeile (12 pt), Untertitel auf einen Satz kürzen. Abnahme: Alle drei Tarife ohne Scrollen ganz sichtbar.
4. **6-serie:** „12 Fotos · 5 gerichtet · 3 ansehen“ lässt 4 Fotos offen. „4 waren gut“ ergänzen. Abnahme: Zahlen ergeben 12.
5. **7b-archiv-offen:** Untere Hälfte leer, „Teilen“ und „Löschen“ fehlen. Foto mittig, darunter zwei Textknöpfe. Abnahme: Keine leere Hälfte.
6. **8-profil:** Titel auf dieselbe Höhe und denselben 18-pt-Rand wie „Serien“ und „Gradino“. Abnahme: Bilder deckungsgleich.

### 3. Aufgaben
Lauf 50979594191: 35 Tests, 0 Fehler; 31 davon einzeln in tests.txt belegt.
| ID | Urteil | Beleg |
|---|---|---|
| P1 | bestanden | `testHorizontWirdGerade` misst unabhängig von Vision nach, `testWaermerMachtWaermer`; Bild 5 waagrecht. Wärme ist zu schwach, siehe Fehler 5 |
| P2 | Abnahme bestanden, Wirkung durchgefallen | `testZuDunkel…/ZuHellIstNachDemRichtenWeg` nur mit grauen Flächen, siehe Fehler 1 |
| P3 | bestanden | CI-Log: 29 Fotos, 0 Fehlalarme, 0 übersehen. Geeicht und geprüft an denselben Fotos; Verwackeln ohne CI-Test (laut Kommentar in Schaerfe.swift 48 von 58) |
| P4 | bestanden | `testSerieLaesstFarbeOhneSchalter`, Schalter in Bild 15 aus |
| P5 | halb | Entscheidungslogik getestet. Großansicht ohne Bild, Sichern in Fotos nur am Gerät prüfbar |
| P6 | halb | Datum, Ort, P3, Größe, HEIC getestet. Platz neben dem Original nur am Gerät prüfbar; HDR fehlt, siehe Fehler 3 |
| P7 | bestanden, Rest am Gerät | `testLadefehler…`, Bild 13 (künstlich ausgelöst). Flugmodus mit iCloud-Foto offen |
| P8 | halb | App sagt „Wirkt kühl/warm“, `testBlauerHimmel…` grün. Store-Text sagt weiter „Farbstich (zu blau, zu warm)“, Hilfeseite „Farbstich“ |
| D1 | bestanden | Bild 3 |
| D2 | bestanden | Bilder 2 und 4 |
| D3 | bestanden | Bild 2 |
| D4 | bestanden | Bild 6 |
| D5 | bestanden | Bild 5 |

### 4. Fehler, schwerster zuerst
1. **Hell/Dunkel ist ein Fehlalarm-Generator** (Befund.swift:44–60). Jedes Foto wird auf mittleres Grau gezogen. Ich habe die Formel mit den 29 Testfotos des Projekts nachgerechnet: **15 „zu hell“, 2 „zu dunkel“**. Ein weißes Schulheft (demo-rechnen) wird um 2 Stufen dunkler, also grau; Haferbrei auf Weiß ebenso. Der dunkle Barsch wird um 3 Stufen heller. Es gibt keine Obergrenze und keinen Schutz für Lichter. Meine Rechnung sagt für Bild 6 genau „5 gerichtet, 3 ansehen“ voraus; Käfer und Uhr, dort unverändert geladen, werden dabei abgedunkelt. In der Serie geschieht das ohne Blick darauf. *Abnahme:* Test mit den 29 Originalen: höchstens 3 Hell/Dunkel-Befunde, weißes Blatt und Nachtbild ohne Befund, Korrektur begrenzt.
2. **Falscher Horizont bei 5 von 29 Fotos** (CI-Log): Tofu-Pfanne −4,4°, Teller −3,1°, Vase 1,0°, Haare −1,1°, Heft 1,8° (beim Heft strittig). „Alles richten“ kippt und beschneidet sie. Der Test erlaubt 6 Fehlalarme (WirkungTests.swift, `testKaumFalscherHorizont…`), rund 20 %. Mit Fehler 1 zusammen sind **20 von 29** Fotos betroffen. *Abnahme:* Grenze höchstens 1; ab etwa 3° in der Serie „ansehen“ (heute erst über 6°).
3. **HDR und Live-Foto gehen still verloren** (Werkstatt.swift:164, 250). Die Kopie hat 8 Bit und keine HDR-Zusatzdaten, gesichert wird nur ein Standbild. Weder App noch Hilfe noch Store sagen es; versprochen wird „volle Auflösung“. *Abnahme:* HDR erhalten oder vor dem ersten Sichern ein klarer Satz; Hilfe ergänzt.
4. **Teilen gibt den Aufnahmeort mit** (LichtView.swift `richten()`, Werkstatt.swift:195 ff.). Die geteilte Datei enthält GPS, ohne Hinweis oder Wahl; die Datenschutzseite schweigt dazu. Außerdem legt jedes Richten eine Datei in voller Größe im Zwischenspeicher ab, die die App nie löscht, auch nicht bei „Archiv löschen“. *Abnahme:* Geteilte Datei ohne GPS oder mit Schalter; Zwischendateien nach Teilen und Löschen weg.
5. **Wärme und Gesicht sind deutlich zu schwach** (Befund.swift:82, 102, 219, 241). Überschlag: 20 % Blaustich ergibt 600 K, das ändert Blau/Rot nur um etwa 6 %; danach wieder „Wirkt kühl“. Gesicht 3 Stufen im Schatten wird höchstens 1,5 Stufen heller. Der Wärme-Test verlangt nur 0,02. *Abnahme:* Nach dem Richten kein gleicher Befund mehr, für 1,2 / 0,8 und Gesicht 3 Stufen.
6. **„Licht, Farbe, Horizont und Schärfe sind unauffällig“ stimmt oft nicht** (`befund.keiner.text`). Der Satz erscheint auch, wenn nichts messbar war oder das Foto über 12° schief ist. *Abnahme:* „Horizont nicht erkannt“ bzw. neutraler Satz.
7. **Sprachwechsel: Bezahlseite bleibt in der alten Sprache** bis zum Neustart (Recipe.swift `static let paywall`, Kern-Texte), ohne Hinweis. Offenes Foto und Serie dürften beim Wechsel verloren gehen (`.id(language)`). *Abnahme:* Bild der Bezahlseite direkt nach Wechsel auf Französisch oder Hinweis „App neu öffnen“.
8. **Falsches Versprechen im Fragebogen:** „Damit die Beispiele passen“. Die Antwort wird nirgends benutzt (LichtprobeApp.swift `onAnswers: { _ in }`). *Abnahme:* Frage streichen oder nutzen.
9. **Bezahlseiten-Bild irreführend:** „Für immer“ 19,99 € ist billiger als das Jahr mit 24,99 €. Der Wert steht fest im Kern (PaywallView `samples`), der Store-Entwurf nennt 49,99 €. *Abnahme:* Beispielpreis aus der App. Den echten Preis entscheidet der Inhaber.
10. **Kleineres:** Hilfe und Store zitieren „lieber anderes Foto nehmen“, die App sagt „nicht zu retten“. „Gerade gerichtet“ erscheint auch, wenn der Nutzer weiter schief dreht (Werkstatt.swift:84).

**Geprüft und in Ordnung:** Eigenes Profil ohne KI-Block; „keine Fotos hochgeladen“ passt zum Code. „Archiv löschen“ fragt nach. Ohne Antwort von Apple keine erfundenen Preise und gesperrter Kaufknopf. Keine nicht öffentlichen iOS-Felder gefunden. Texte in allen 8 Sprachen vollständig.
**Braucht Inhaber:** Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite sind noch Platzhalter.

### 5. Nicht prüfbar
- Swift lief hier nicht. Fehler 1 und 5 sind in Python bzw. von Hand nachgerechnet, nicht in der App gemessen.
- Vorgegeben statt gemessen: Horizont 2,5° in 3, 5, 7, 10, 11; Schieflagen und Unschärfe der Serie in 6 und 12; Archiv-Einträge in 7 und 7b.
- Ohne Bild: „Zu hell“, Gesicht, Farbe und Unschärfe im Einzelfoto, Großansicht der Serie, „Nichts zu richten“, Profil ab „Hilfe“, Löschfrage, Bezahlseite ohne Apple-Antwort.
- Nur am Gerät: Fotos-Erlaubnis ablehnen, echtes HDR/Live/RAW, 50 Fotos mit 48 Megapixeln (Speicher), Kauf.

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Geprüft wurde der Quelltext; dazu liefen die Messregeln der App (`Raster.swift`, `Horizont.swift`, Regelteil von `Befund.swift`) unverändert auf Linux mit Fotos.

| Stand | Commit | Tests |
|---|---|---|
| vor dem Umbau, letzter geprüfter Stand | 39e97ae7a (22.12.) | 35, CI 50979594191 grün |
| Umbau beginnt | 9d8db4973 (25.12.) | – |
| letzter Stand mit grünen Tests laut Commit-Text | b6e73b784 (26.12. 05:59) | „89 Tests grün“, von hier aus nicht nachgesehen |
| heute | 1f3b043f7 (26.12. 14:53) | 91 im Quelltext; Lauf 52141512632 noch offen (siehe 3) |

Pfade ohne Zusatz liegen unter `Apps/Lichtprobe/`, Ansichten unter `Sources/Views/`.

**Urteil: noch nicht bestanden.** Keine Hauptfunktion ging beim Umbau verloren, Originalfotos sind sicher, kein schwerer Mangel gefunden. Offen sind drei mittlere Punkte (N1–N3), elf kleine und der Mac-Lauf auf dem heutigen Stand.

## 1. Funktionen vorher und heute

| Funktion | Heute | Ergebnis, Beleg |
|---|---|---|
| Fragebogen beim ersten Start | entfernt, Start zeigt gleich die App | absichtlich (`APP.md`, Umbau 9d8db4973); die Antwort wurde nie genutzt. „Einführung neu zeigen“ ist noch da (ProfileScreen:135) |
| Foto-Knopf in der Menüleiste | „Foto prüfen“ auf Start und im leeren Archiv | absichtlich verschoben (RootView:7) |
| Rest der Gratis-Fotos | Start erst ab 2 übrigen, immer im Profil | verschoben (ProfileScreen:72–73) |
| Prüfen, Richten, anderes Foto, Beispielfoto, Original durch Halten | da, dazu Vergleichslinie | erhalten (BefundSeite) |
| Probestreifen | Original, zwei Stufen um den Vorschlag, Doppeltes; Umschalter statt „Weiter“ | umgebaut. **Weggefallen:** Feinregler in die Gegenrichtung (z. B. ein zu hell gemeldetes Foto heller machen) |
| Liste der gerichteten Punkte im Ergebnis | ein Satz und ein Verweis zum Ändern | gekürzt; Farbe ist dort über den Umschalter erreichbar, der Verweis nennt sie nicht (BefundSeite:282) |
| Sichern, Teilen | da; Teilen jetzt ohne Aufnahmeort, Datei wird danach gelöscht | erhalten, verbessert |
| Archiv | da, dazu Teilen und Löschen im großen Bild | erhalten; Zeile zeigt nur noch den Tag, nicht die Uhrzeit |
| Serie (Farbe, Ansehen, Weglassen, Trotzdem sichern, Neue Serie) | da; „Sichern“ steht jetzt vor „Ansehen“ | erhalten; „ansehen“ schon ab 3° statt über 6° (SerieView:39) |
| Profil, Käufe wiederherstellen, Abo verwalten, Sprache, Archiv löschen, Hilfe | da | erhalten (ProfileScreen:66–137) |
| Bezahlseite | eigene Seite `VollSeite` | erhalten |

`VERLAUF.md` endet am 15.12.; der Umbau ist nur in Commit-Texten und `APP.md` festgehalten.

## 2. Neue Mängel

**Schwer:** keine gefunden.

**N1 (mittel) · Beim Laden aus iCloud gibt es keinen Weg zurück.**
- Ablauf: Foto wählen, das nur in iCloud liegt, langsames Netz. Es steht nur „prüft“ da, ohne Zurück-Knopf und ohne Menüleiste, bis das Foto da ist oder iOS aufgibt.
- Ursache: LichtView:30 blendet die Menüleiste aus, sobald gearbeitet wird; `laedt` (LichtView:47–56) hat keinen Knopf. Erst `prueft` (Zeile 35) hat einen. Vor dem Umbau blieb die Menüleiste sichtbar.
- Lösung: Abbrechen-Knopf in `laedt`, der `pruefung.schliessen()` aufruft. Ein spät eintreffendes Foto wird schon richtig verworfen (Werkstatt:515).
- Test: `laden` mit angehaltenem Laden starten, `schliessen()` aufrufen, Laden freigeben: `hatFoto` und `arbeitet` sind falsch, Rückgabe falsch (kein Gratis-Foto gezählt). Dazu ein Bedien-Test auf den Knopf.

**N2 (mittel) · Schiefer Horizont wird meist nicht erkannt und lässt sich nicht von Hand richten.**
- Nachgerechnet: fünf Weitblick-Fotos des Prüfsatzes (Meer, Regenbogen, Gletscher, Wolken, Schiffsdeck), je um ±2,5° und ±4° gedreht: nur das Meerfoto wird erkannt (4 von 20 Fassungen, dort auf 0,1° genau). `docs/messung.md` nennt selbst nur 6 bis 9 von 26.
- Ursache: strenge Regel gegen Fehlalarme; Drehen steht aber nur zur Wahl, wenn ein Horizont-Befund da ist (BefundSeite:289–295, SerieView:594–597). „Selbst einstellen“ öffnet nur die Helligkeit (BefundSeite:217).
- Ehrlich ist die Anzeige: Der Horizont steht dann als „nicht zu beurteilen“ da.
- Lösung: Horizont im Umschalter immer anbieten, ohne Befund mit Original in der Mitte (Fassungen in beide Richtungen). Die Erkennungsregel nicht lockern.
- Test: `punkte` ohne Befund enthält Horizont; Stufen ohne Vorschlag reichen in beide Richtungen; gewählter Winkel kommt in der gesicherten Datei an.

**N3 (mittel, alle Apps) · Datenschutz-Datei nennt einen genutzten Grund nicht.**
- Ablauf: Hochladen zu Apple. Apple verlangt für das Lesen von Datei-Zeiten einen Grund; ohne ihn droht Beanstandung oder Ablehnung.
- Ursache: Der Kern liest Datei-Zeiten (`Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift`:40, 62, 65). `Resources/PrivacyInfo.xcprivacy` nennt nur UserDefaults (CA92.1), der Kern bringt keine eigene Datei mit. Lichtprobe nutzt den Zwischenspeicher nicht zum Auswerten, der Code ist trotzdem eingebaut.
- Lösung: `NSPrivacyAccessedAPICategoryFileTimestamp` mit C617.1 ergänzen, am besten einmal im Kern.
- Test: Skript in der CI, das bei Datei-Zeiten im Quelltext von App oder Kern den Eintrag verlangt.

| Nr. | Klein | Beleg | Lösung | Test |
|---|---|---|---|---|
| K1 | „Trotzdem sichern“ bei einem Foto ohne Korrektur oder „Original“ im Streifen übernommen: Es entsteht eine unveränderte zweite Kopie in Fotos | SerieView:49, 553–557, 618–622 | Korrektur null: nicht sichern, als „gut“ führen | `lage` bei Entscheidung „sichern“ ohne Korrektur |
| K2 | „Farbe mitrichten“ nach dem Sichern macht gesicherte Fotos wieder ungesichert, nächstes Sichern legt zweite Kopien an | SerieView:145–164 | Gesicherte auslassen | `farbeUmstellen` mit gesichertem Foto |
| K3 | Während des Sicherns der Serie steht „Prüfe 1 von 5 …“ (schon vorher so) | SerieView:287 | Eigener Text „Sichere …“ in 8 Sprachen | Kopfzeile je Zustand |
| K4 | Prüfen und Sichern einer Serie (bis 50 Fotos) lässt sich nicht abbrechen; „Neue Serie“ verwirft Ungesichertes ohne Frage | SerieView:118–142, 294, 311 | Abbrechen; Rückfrage, wenn `zuSichern` nicht leer ist | Abbruch nach dem zweiten Foto |
| K5 | Leeres Archiv verspricht „jedes Foto davor und danach“; Serienfotos und Fotos ohne Korrektur kommen nie hinein (schon vorher so) | `archiv.leer.text`; SerieView `sichern` | Text eingrenzen oder Serie eintragen | Serie sichern, Einträge zählen |
| K6 | Gewählte Helligkeit geht verloren, wenn man danach die Farbzeile öffnet und übernimmt: Es gilt wieder der Vorschlag | BefundSeite:26, 37, 185 | Gewählte Stufe in die Korrektur übernehmen, bevor der Streifen öffnet | Stufe 4, dann Farbe: Helligkeit bleibt |
| K7 | Zurück ohne Sichern lässt den Archiv-Eintrag stehen, obwohl nichts gesichert wurde | BefundSeite:149–160, 244 | Eintrag erst beim Sichern oder Teilen, oder beim Zurück löschen | Richten, zurück: kein Eintrag |
| K8 | Klappt das Teilen nicht, steht „Das Sichern hat nicht geklappt“ da | BefundSeite:312 | Eigener Text | Fehlerfall Teilen |
| K9 | „Abo verwalten“ erscheint auch nach dem Einmalkauf und führt ins Leere | ProfileScreen:68–70 | Bei `hasLifetime` ausblenden, außer ein Abo läuft noch | Profil mit Einmalkauf |
| K10 | Store-Texte veraltet: „in Blendenstufen“ und „Kein Regler“, die App hat Wörter und einen Schieber | `docs/store-texte.md`:35, 41, 75, 81, 275, 343 | Alle Sprachen angleichen | Wortprüfung beim Abgleich |
| K11 | Datenschutzseite sagt nicht, dass das Archiv in der iCloud-Sicherung des iPhones liegen kann; englische Fassung ist deutlich kürzer; 6 der 8 Sprachen fehlen | `docs/lichtprobe/privacy.html` | Satz ergänzen, Englisch angleichen | Lesen |

Geprüft und in Ordnung:
- **Originale:** Gradino legt nur neue Kopien an und fragt nur nach dem Recht zum Hinzufügen (Werkstatt:334–348). Überschreiben oder Löschen eines Originals ist im Code nicht vorhanden. Was der Kopie fehlt (Live, HDR), steht vor dem Sichern da (BefundSeite:268–270, SerieView:137–140).
- **Gratis-Grenze:** Ein Foto zählt erst nach gelungener Prüfung; Ladefehler, Abbruch und Beispielfoto zählen nicht (RootView:66–70).
- **Bezahlseite:** Betrag, Laufzeit, Verlängerung, Kündigung, Bedingungen, Datenschutz und Wiederherstellen stehen da. Ohne Preise von Apple gibt es keinen Kauf-Knopf mit erfundenem Preis; Beispielpreise nur in Bildschirmfotos.
- **Archiv löschen:** löscht alle Einträge und die Teilen-Dateien (ProfileScreen:54–57). Sprache und Wochen-Zähler bleiben, das passt zum Namen der Zeile.
- **Texte:** 270 Einträge je Sprache in 8 Sprachen, gleiche Schlüssel und gleiche Platzhalter, `scripts/check_strings.py` ohne Fehler für Lichtprobe. Alle App-Texte im Code sind vorhanden, `InfoPlist.strings` ebenso in 8 Sprachen.

## 3. Übersetzungsfehler und Tests

- **Übersetzungsfehler:** beim Lesen keiner gefunden. Alle Dateien in `Sources` und `Tests` bestehen die reine Schreibprüfung (Swift 6.0.3, Linux); die Messdateien ließen sich übersetzen. Typfehler in den Ansichten kann nur der Mac finden.
- **Mac-Lauf 52141512632** (Zweig `claude/pruef-lichtprobe1`, 796498ce7; gegenüber 1f3b043f7 nur `ci.yml`, `screenshots.yml` und `aktive_apps.txt` anders): **Lauf offen.** Texte und Vermittler grün, „App bauen (Lichtprobe)“ wartet noch auf einen Mac, Kern-Tests übersprungen.
- **Umfang:** 35 → 91 Tests (letzter laut Text grüner Stand: 90 Testfunktionen im Quelltext).
- **Entfernt:** `testHorizontNurMitMehrheit` (altes Verfahren gibt es nicht mehr), `testZuDunkelInHalbenStufen` und die beiden alten Richt-Tests; ersetzt durch strengere Wirkungs-Tests (`testWeg…`). Erlaubte falsche Horizonte sanken von 6 auf 1. Nicht abgeschwächt.
- **Schwachstellen:** `testHdrBleibtErhalten` überspringt sich, wenn der Simulator HDR nicht liest; ein grüner Lauf beweist HDR also nicht. `testBeispielfotosHabenIhrenBefund` lässt beim Regenbogen die Farbe außer Acht.
- **Nicht abgedeckt:** alle Bedien-Abläufe, Abbrechen beim Laden (N1), Archiv-Einträge aus der Befund-Seite (K6, K7), Prüfen und Sichern der Serie (K1–K4), Datenschutz-Datei (N3).
- **24 Bilder in `docs/screenshots`:** zuletzt geändert zwischen 18.12. und 23.12. 00:42 (08c25f9f5), also alle **vor dem Umbau**. Sie zeigen die heutige App nicht; die heutige Liste hat 26 andere Namen.

## 4. Offene Punkte aus Lauf 1

Nachgerechnet mit 29 Projektfotos, 27 Prüffotos (JPG) und 75 Bildern aus anderen Apps. Verkleinert wurde mit einem anderen Programm als in der App, kleine Abweichungen sind möglich. Teils sind es dieselben Fotos, an denen geeicht wurde; unabhängig sind nur Bilder, die nicht zum Eichen dienten.

| Punkt | Ergebnis heute | Beleg |
|---|---|---|
| 1 Hell/Dunkel schlägt bei guten Fotos an | **behoben** | 0 von 29 und 0 von 27. Fremde Bilder: 2 von 75, eine gezeichnete Sammelkarte („zu hell“) und ein tatsächlich dunkles Wandfoto. |
| Gegenprobe: Fehler noch erkannt? | ja, mit Lücke | Zwei Stufen zu dunkel: 122 von 131 erkannt. Zwei Stufen zu hell: 68 von 131, also bleibt etwa die Hälfte unbemerkt (`docs/messung.md` nennt ein Drittel). |
| 2 Horizont schlägt bei guten Fotos an | **behoben, mit Preis** | 0 von 29 und 0 von 27. Fremde Bilder: 2 von 75, dieselbe Fliesenfuge in zwei Fassungen, sichtbar schräg. Preis siehe N2. |
| 3 HDR und Live gehen still verloren | im Code behoben | Verluste stehen vor dem Sichern da; echtes HDR nur am Gerät prüfbar |
| 4 Teilen gab den Aufnahmeort weiter | behoben | eigene Datei ohne Ort, danach gelöscht; Test vorhanden |
| 5 Farbe und Gesicht: Richten half nicht | Farbe behoben, Gesicht nicht nachgerechnet | Nach dem Ausgleich blieb bei keinem der 21 Farb-Befunde ein Farbstich gemeldet, bei hell/dunkel nur 1 von 246 (vereinfachte Nachrechnung). Gesicht: `testWegGesichtImSchatten`, nur auf dem Mac |
| 6 „Unauffällig“, obwohl nicht beurteilt | behoben | offene Punkte werden genannt (BefundSeite:194–198) |
| 7 Sprachwechsel verlor Texte oder Serie | im Code behoben | Zustand liegt in `LichtprobeApp`; am Gerät ansehen |
| 8 Fragebogen versprach zu viel | erledigt | Fragebogen entfernt |
| 9 Beispielpreise | behoben | nur in Bildschirmfotos |
| 10 Hilfe und Anzeige widersprachen sich | behoben | dafür Store-Texte veraltet (K10) |
| Name, Anschrift, E-Mail auf Hilfe- und Datenschutzseite | **offen, nur der Inhaber** | Platzhalter stehen noch da; vor dem Einreichen nötig |

## 5. Funde für alle Apps

- **C617.1 fehlt:** 28 von 29 Apps auf diesem Zweig (nur GainPlate hat den Eintrag), siehe N3. Derselbe Fund wie bei JagdKarte; einmal im Kern lösen.
- **Kein Zurück beim Laden aus iCloud:** jede App prüfen, die Fotos selbst lädt und dabei die Menüleiste ausblendet.
- **Bildschirmfotos im Repo können einen alten Stand zeigen:** Commit neben den Bildern festhalten.

## 6. Nicht prüfbar

- Laufende App: Es gibt keinen Mac und kein Bild des heutigen Stands. Alle Abläufe sind aus dem Code gelesen.
- Erkennung von Gesicht und Schärfe (Apple-Bausteine), die zwei HEIC-Prüffotos, echtes HDR, Live und RAW.
- 50 Fotos mit 48 Megapixeln (Speicher), abgelehnte Fotos-Erlaubnis, echter Kauf und Wiederherstellen.
- Sprachgefühl der 8 Sprachen: nur Vollständigkeit, Platzhalter und eine Stichprobe von 18 Texten geprüft.

# 27.12., Funktion nach N1–N3

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Geprüfter Stand: **79f5c8687**, verglichen mit 1f3b043f7 (zuletzt nachgeprüft). Einen Bericht des Bauers gab es nicht. Prüfung am Quelltext, dazu das Protokoll des roten Laufs 52145611248.

Pfade ohne Zusatz liegen unter `Apps/Lichtprobe/`, Ansichten unter `Sources/Views/`.

**Urteil: bestanden, unter Vorbehalt des grünen Laufs 52163275883.** N1–N3 und K1–K11 sind behoben. Kein schwerer und kein mittlerer neuer Mangel, sechs kleine (P1–P6).

## 1. Der rote Lauf 52145611248

**Ursache: Schwäche des Tests, kein Fehler der App.**

- 112 Tests liefen, 110 bestanden, 1 übersprungen (`testHdrBleibtErhalten`), 1 rot: `testPruefenEinerSerieLaesstSichAbbrechen`. Alle fünf Fehlermeldungen gehören zu diesem einen Test.
- Der Test wartete höchstens etwa 5 Sekunden (500 × 10 ms) auf das dritte Foto. Der Mac war sehr langsam (112 Tests in 43 Minuten) und maß da noch das **erste** Foto. Der Test brach also zwei Fotos zu früh ab.
- Die App verhielt sich dabei richtig: Das unfertige Foto wurde verworfen, die Meldung hieß „0 von 5“, und danach wurde kein weiteres Foto geladen (1 statt 3 geholt). Alle fünf Abweichungen folgen aus dem zu frühen Abbruch.
- **Verdeckt 79f5c8687 etwas? Nein.** Geändert ist nur `warteBis` (`Tests/NachUmbauTests.swift`:31–36), jetzt bis 180 Sekunden. Gewartet wird nur **vor** dem Abbruch. Die Prüfungen danach (sofort frei, 2 Fotos bleiben, Meldung, nichts wird nachgeladen) sind wortgleich und warten nicht. Bleibt die App hängen, wird der Test weiter rot.
- Der App-Code im roten Lauf (bc3df7fe1), im wartenden Lauf (221e4eadf) und in 79f5c8687 ist gleich. Unterschiede: nur dieser Test und Dateien für die Läufe. Die 110 grünen Tests gelten also auch für den geprüften Stand.
- **Lücke:** Der Abbruch *während des Messens* ist seither in keinem Test mehr fest geprüft, nur der beim Laden. Vorschlag: eigener Test, der ab `geholt == 1` beim Messen abbricht.

## 2. Offene Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Laden aus iCloud abbrechen | **bestanden** | Abbrechen-Knopf LichtView:55–57; spätes Foto wird verworfen, zählt nicht, das vorige Foto bleibt (Werkstatt:515, 570–574; RootView:67–68). `testLadenAusICloudLaesstSichAbbrechen`, `testAbbrechenBehaeltDasVorigeFoto`. Kein Bedien-Test auf den Knopf |
| N2 Horizont von Hand | **bestanden** | Immer im Umschalter, auch in der Serie (Befund.swift:89–94, BefundSeite:36, SerieView:628); beide Richtungen, Winkel kommt in der Datei an: `testVonHandGedrehtKommtInDerDateiAn`. Erkennungsregel unverändert. Bei einem anderen Befund (z. B. „Zu dunkel“) erst nach dem Richten erreichbar (BefundSeite:281) |
| N3 Datenschutz-Datei, C617.1 | **bestanden** | `Resources/PrivacyInfo.xcprivacy` gelesen: C617.1 und CA92.1; `testDatenschutzDateiNenntDateiZeiten` prüft die Datei im gebauten Paket |
| K1 Unveränderte zweite Kopie | **bestanden** | Lage „bleibt unverändert“ (SerieView:50–52), auch im Einzelfoto kein Sichern-Knopf (BefundSeite:274); `testOhneAenderungEntstehtKeineZweiteKopie` |
| K2 Farbe nach dem Sichern | **bestanden** | SerieView:191, 199; `testFarbeMitrichtenLaesstGesichertesInRuhe` |
| K3 „Sichere …“ statt „Prüfe …“ | **bestanden** | SerieView:107; `testKopfzeileSagtSichernOderPruefen` |
| K4 Serie abbrechen, Rückfrage | **bestanden** | SerieView:170–181, 282–287, 365–367, 386. Eine gerade geschriebene Kopie zählt noch, nichts wird doppelt gesichert: `testSichernEinerSerieLaesstSichAbbrechen`, `testNeueSerieFragtNurBeiUngesichertem` |
| K5 Text im leeren Archiv | **bestanden** | nennt die Serien als Ausnahme, 8 Sprachen; `testLeeresArchivNenntDieAusnahme` |
| K6 Gewählte Helligkeit bleibt | **bestanden** | BefundSeite:38, Befund.swift:162–167; `testAngetippteStufeBleibtBeimOeffnenDerFarbe` |
| K7 Archiv erst nach Sichern oder Teilen | **bestanden** | BefundSeite:248–251, 324; abgebrochenes Teilen zählt nicht (Bausteine: `if fertig { geteilt() }`); `testArchivErstNachDemSichernOderTeilen` |
| K8 Eigener Text beim Teilen | **bestanden** | BefundSeite:291, ArchivView:230–241; `testTeilenHatEineEigeneFehlermeldung` |
| K9 „Abo verwalten“ nach Einmalkauf | **bestanden** | Recipe:116–125, ProfileScreen:76; läuft daneben noch ein Abo, bleibt die Zeile. `testAboVerwaltenNurWennEsEinAboGibt`; echter Kauf nur am Gerät |
| K10 Store-Texte | **bestanden** | „Blendenstufen“ und „Kein Regler“ sind in allen 8 Sprachen und im Prüfhinweis weg; angegebene Zeichenzahlen nachgezählt, alle richtig |
| K11 Datenschutzseite | **bestanden** | `docs/lichtprobe/privacy.html`: 8 Sprachen mit je 10 Abschnitten, iCloud-Sicherung in jeder |
| Weggefallen: Feinregler in Gegenrichtung | **bestanden** | Befund.swift:189–197, `testSchieberGehtAuchGegenDenVorschlag`; dafür P4 |
| Weggefallen: Uhrzeit im Archiv | **bestanden** | ArchivView:185, `testArchivZeigtTagUndUhrzeit` |
| Name, Anschrift, E-Mail auf beiden Webseiten | **offen, nur der Inhaber** | Platzhalter stehen noch da; vor dem Einreichen nötig |

## 3. Neue Mängel

Schwer: keiner. Mittel: keiner.

| Nr. | Klein | Häufigkeit | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|---|---|
| P1 (neu durch den Umbau) | „Gesichert“ steht bei einer Fassung, die nie gesichert wurde | selten: Zurück genau in den Sekunden des Sicherns | Stufe 4 richten, „In Fotos sichern“, sofort Zurück. Zurück ist dabei nicht gesperrt (BefundSeite:92, 150–157) und stellt den Vorschlag ein; danach setzt das Sichern `gesichert` (328). „Aufhellen“ übernimmt nun denselben Vorschlag, also bleibt `gesichert` stehen (Werkstatt:631–634). Früher setzte `richten` es immer zurück. Sehr schnell getippt, wird sogar der Vorschlag statt Stufe 4 gesichert, weil jetzt erst das Archivbild gerechnet und dann die Einstellung gelesen wird (BefundSeite:321–322). Original unberührt | Einstellung beim Tippen festhalten und an `datei` und `archivEintrag` geben; `gesichert` nur setzen, wenn sie noch gilt. Oder Zurück während des Sicherns sperren | Sichern anhalten, `zumBefund()`, freigeben: gesicherte Datei = Stufe 4, `gesichert` falsch |
| P2 (neu) | Nach dem Abbrechen der Prüfung fehlt der Hinweis auf verlorene Bewegung, HDR und nicht geladene Fotos | selten abgebrochen, dann aber fast immer, weil iPhone-Fotos meist Live-Fotos sind | `abgebrochen()` schreibt nur „Geprüft: 2 von 5“ (SerieView:176–181); die Sätze aus 161–165 entfallen. Die geprüften Fotos lassen sich trotzdem sichern. Die Hilfeseite verspricht den Hinweis vor dem Sichern | Dieselben Sätze an die Abbruch-Meldung anhängen | Serie mit Live-Foto abbrechen: Meldung enthält `serie.live` |
| P3 (durch N2 häufiger) | Archiv nennt ein von Hand gedrehtes, schiefes Foto „Alles gut“ | gelegentlich: jedes Foto ohne Befund, das von Hand eingestellt wird | Horizont nicht erkannt, 3° gedreht, gesichert: Eintrag ohne Punkte, Titel `satz.gut`, darunter „3,0°“ (BefundText:17–24, 33–35; ArchivView:173, 228) | Ohne Punkte, aber mit Korrektur: `jetzt.anders` als Titel | `archivTitel` mit leerer Liste und Drehung |
| P4 (neu) | Streifen und Schieber laufen in entgegengesetzte Richtungen | bei „Zu hell“, „Wirkt warm“ und nach rechts abfallendem Horizont, nur mit „Feiner einstellen“ | Beispiel „Zu hell“: Streifen werden nach rechts dunkler, der Schieber nach rechts heller (StreifenSeite:154–160, Befund.swift:173). Vorher lief beides gleich | Schieber wie die Streifen ausrichten: Vorzeichen des Vorschlags; ohne Vorschlag wie jetzt | Für jede Art: rechter Streifen liegt auf der rechten Schieberhälfte |
| P5 (alt, seit K7 auch beim Einzelfoto) | Beendet iOS die App, sind ungesicherte Einstellungen und die ganze Serie weg | selten; eher bei großen Serien und langem Wechsel in andere Apps | `Pruefung` und `Serie` liegen nur im Arbeitsspeicher (LichtprobeApp). Originale und schon gesicherte Kopien bleiben. Wer die Serie danach wiederholt, sichert schon Gesichertes doppelt. Ein kurzer Anruf hält nur an | Entscheidungen und Stand der Serie klein ablegen und beim Start anbieten; mindestens beim Sichern um Restzeit bitten | Stand ablegen, neu laden: Entscheidungen und „gesichert“ sind da |
| P6 (alt) | „Farbe mitrichten“ und sofort „Sichern“: Kopien ohne Farbe, die App zeigt sie mit Farbe als gesichert | selten, nur in den ersten Sekunden nach dem Umlegen | `sichern` nimmt die Liste von vorher (SerieView:208, 223), `farbeUmstellen` trägt danach neue Werte ein (198–203) | Sichern erst nach dem Umrechnen freigeben | Umstellen und Sichern gleichzeitig: gesicherte Korrektur = angezeigte |

## 4. Versprochene Funktionen

| Versprechen | Ergebnis, Beleg |
|---|---|
| Prüfen, Richten, Probestreifen, Selbst einstellen | bestanden; Wirkungs-Tests `testWeg…`, `testAllesRichtenBisZurFertigenDatei` im Lauf grün |
| Farbe nie ungefragt | bestanden, `testSerieLaesstFarbeOhneSchalter` |
| Serien bis 50, Voll | bestanden (Recipe:132, SerieView:280, 381); 50 große Fotos nur am Gerät |
| Original bleibt, immer neue Kopie | bestanden; nur Hinzufügen-Recht (Werkstatt:334–348), Original Byte für Byte gleich im Test |
| Abbruch | bestanden bis auf P2 |
| Voller Speicher, Sichern scheitert | im Code bestanden: Fehlertext, Foto bleibt ungesichert und lässt sich noch einmal sichern (BefundSeite:322–332, SerieView:236–249); am Gerät ungeprüft |
| Anruf, App-Ende | Bilder sicher; ungesicherte Einstellungen siehe P5 |
| Fehler klar gesagt, nicht als Gratis-Foto gezählt | bestanden. Einen Dienst im Netz gibt es nicht; Ladefehler und Abbruch zählen nicht (RootView:67–68), `testLadefehlerWirdGemeldetUndZerstoertNichts` |
| Beispielergebnis auf eigenem Foto (Fund bei Schaltpult) | trifft nicht zu, `AnalysisClient` wird nicht benutzt |
| Nichts verlässt das Gerät | bestanden: keine Netz-Aufrufe in `Sources`, nur zwei Links. Datenblatt, `STORE.md` und Datenschutzseite sagen dasselbe; Teilen ohne Ort: `testGeteilteDateiOhneOrtUndDanachWeg` |
| Bezahlseite | unverändert; Versprechen (unbegrenzt, bis 50 auf einmal) stimmen. Kein Gratis-Test eingestellt, der Fund zur späten Erinnerung trifft nicht zu |

## 5. Sprachen und Tests

- `scripts/check_strings.py`: „Übersetzungen OK“. 280 Texte je Sprache, 8 Sprachen, gleiche Schlüssel und Platzhalter; alle im Code genannten Texte vorhanden. `InfoPlist.strings` mit Foto-Hinweis in 8 Sprachen.
- Tests: 91 → 112, keiner entfernt. In `WirkungTests` ist eine Erwartung an K1 angepasst und um eine Prüfung ergänzt, nicht abgeschwächt. Die längere Wartezeit ist ebenfalls keine Abschwächung (siehe 1).
- Der Kern (`Packages/`) ist unverändert; seine Tests liefen in 52145611248 nicht.

## 6. Nicht prüfbar

- **Grüner Lauf:** 52163275883 wartet auf einen Mac.
- **Wartet auf Fotos** (Bilder im Repo sind vom 23.12. oder älter, also vor dem Umbau): 20, 33e, 36, 41 Abbrechen beim Laden; 25, 25b, 26, 33, 34b, 35b, 43 Horizont und Schieber samt „links/rechts“ in FR und PL; 27 Gesichert; 28, 06, 47 Archiv mit Uhrzeit; 29c, 29d Profil mit Abo und Einmalkauf; 31, 31b, 34c, 46 laufende Serie mit Abbrechen; 32, 35c Rückfrage; 07, 34, 35 leeres Archiv.
- **Nur am Gerät:** langsames iCloud, echtes HDR, Live und RAW, abgelehnte Erlaubnis, voller Speicher, 50 Fotos mit 48 Megapixeln, Kauf und Wiederherstellen, Beenden durch iOS.
- Sprachgefühl der neuen Texte: nur gelesen, nicht von Muttersprachlern geprüft.
