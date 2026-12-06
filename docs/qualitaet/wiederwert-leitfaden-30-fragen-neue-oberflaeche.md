# Wiederwert: die 30 Fragen des Leitfadens an der neuen Oberfläche

Stand 6.12.2026, Paket WW-0026, Zweig `claude/zugang2-ww-0026` ab e4wcma e6484fce (WW-0022 bis WW-0024 enthalten).
Fragen wie in `wiederwert-leitfaden-30-fragen.md` (die bestehende Datei für die alte Oberfläche bleibt unverändert).
Geprüft ist nur der Code hinter `NewSurface.isOn`, dazu, was die neue Oberfläche unverändert von der alten übernimmt.

Das ist eine **Selbstauskunft am Code, kein Urteil** und keine Punktzahl (`docs/MESSLATTE.md`: „Erfüllt“ nur aus Code zählt
höchstens als „teilweise“, sobald ein Foto oder eine Messung möglich wäre). Kein Bild dieses Stands ist angesehen.

Lesart der Spalte „Antwort“:

- **Ja**: Der Code spricht dafür (Datei:Zeile). Ein Bild oder Gerätetest fehlt in jedem Fall.
- **Nein**: Der Code spricht dagegen. Steht dahinter „behoben“, ist es in diesem Paket geändert (ungebaut bis zum Lauf).
- **nur am iPhone**: Am Code nicht zu entscheiden; Liste unten.

Zeilennummern gelten für den Stand dieses Zweigs (nach den Behebungen). Pfade ohne Ordner liegen unter
`Apps/Wiederwert/Sources/`.

## Tabelle

| Nr. | Frage | Antwort | Beleg (Datei:Zeile) |
| --- | --- | --- | --- |
| 1 | Beantwortet der Startbildschirm seine Frage ohne Scrollen? | Ja | Stapel oben: „N Teile brauchen dich“ öffnet das erste offene Teil (`Views/StackView.swift:273`–`291`); ein Fehler-Hinweis steht direkt darunter (`:66`). Ohne Teile der ruhige erste Schritt (`:85`–`87`). |
| 2 | Kernhandlung von jedem Hauptbildschirm einen Tipp entfernt, einzige farbige Taste? | Ja | Kamera als Mitteltaste auf allen vier Reitern (`Views/RootView.swift:37`–`39`). Je Ansicht der neuen Oberfläche genau eine gefüllte Taste: Ergebnis (`Views/ItemResultView.swift:356`, `:367`, Stil `:1548`), Seite nach der Übergabe nur „Ja, ist online“ (`Views/AfterSharePage.swift:46`), Vorschau nur „Inserat teilen“ (`Views/ListingPreviewSheet.swift:58`); alle anderen sind weiße Nebentasten (`Design/SurfaceStyle.swift:211`). |
| 3 | Vom Foto bis zum gespeicherten Eintrag höchstens drei Handlungen? | Ja | Kamera, Auslöser, fester Knopf: Der Knopf legt das Teil sofort ab, noch vor der Vorschau (`Views/ItemResultView.swift:875`). Siehe auch Nebenbefund unten (Teilen-Menü nach der Vorschau). |
| 4 | Kann man vor dem Speichern den gezählten Wert nennen? (Sperrpunkt) | Ja | Gewählter Preis als Kennzahl im Preis-Schritt (`Views/ItemResultView.swift:1244`), Zeile „Du bestätigst: … · Preis …“ über dem Knopf (`:734`), Preis in der Vorschau vor dem Teilen (`Views/ListingPreviewSheet.swift:37`). Vor einer Preiswahl gibt es keinen Einzelpreis. |
| 5 | Erscheint nach dem Speichern genau dieser Eintrag, mit „Rückgängig“? | Nein, behoben | Nach der Übergabe: eigene Seite mit Stapel-Karte und „Rückgängig“ (`Views/AfterSharePage.swift:27`, `:75`–`80`). **Lücke:** Der Knopf legt das Teil schon vor der Vorschau ab; nach „Zurück und ändern“ lag es still im Stapel, ohne Zeile und ohne „Rückgängig“. **Behoben:** Zeile „Im Stapel abgelegt. Noch nicht online.“ mit „Rückgängig“ im Formular (`Views/ItemResultView.swift:469`–`471`, `:965`; Regel `ResultForm.swift` `showsSavedNote`, Test `Tests/WW0026LeitfadenTests.swift`). Nur neue Oberfläche, vorhandene Texte. |
| 6 | Doppeltipp genau ein Eintrag, nach Neustart genau einmal? (Sperrpunkt) | Ja | Ablegen nur, solange nichts abgelegt ist (`Views/ItemResultView.swift:1334`); der Knopf ruft es vor der Vorschau auf (`:875`). Test `testDoubleTapStoresExactlyOneItem` (`Tests/ResultFlowTests.swift:134`). Echter Neustart am Gerät nicht gezeigt. |
| 7 | Wirken Korrektur und Löschen überall gleich? (Sperrpunkt) | Ja | Eine Quelle: das gespeicherte Teil (`Views/StackView.swift:13`). Neue Zeile liest nur daraus (`StackRowContent.swift:89`–`101`); Löschen im Zeilenmenü nutzt dieselbe Rückfrage wie bisher (`Views/StackView.swift:207`–`211`, `:137`–`147`). |
| 8 | Bleibt bei Netzfehler, Abbruch und Hintergrund der Entwurf erhalten? (Sperrpunkt) | Ja | Netzfehler: Fehlerseite des Kerns mit „Noch einmal“ und neu „Zum Stapel“ (`Views/RootView.swift:126`–`132`), Hinweis auf dem Stapel (`:118`–`123`). Abbruch: Rückfrage (`Views/ItemResultView.swift:135`). Hintergrund: Sicherung im Stapel (`:410`–`422`, `:1537`). Rest wie bisher: halb getippte Größe oder halber Preis. |
| 9 | Bei verweigerter Kamera ein anderer Weg? | Ja | Kern unverändert: Weg in die Einstellungen und Foto-Auswahl (`Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift:153`, `:280`). |
| 10 | Früheren Eintrag mit einem Tipp übernehmen und anpassen? | Ja | „Noch einmal so ein Teil“ am Teil (`Views/StackView.swift:519`–`528`), Vorlage im Ergebnis vorbelegt (`Views/ItemResultView.swift:385`). Grenze wie bisher: Art, Zustand, Preis kommen aus dem neuen Foto. |
| 11 | Nennt jede „noch nicht“-Stelle Grund und nächsten Schritt? | Ja | Seite nach der Übergabe: „Nächstes offenes Teil“ gesperrt mit Hinweis und Satz, was stattdessen geht (`Views/AfterSharePage.swift:55`, `:61`–`66`). Angaben ohne Beleg: „bitte wählen“ in Orange (`Views/FactPickRows.swift:91`–`93`). Ruhige Fehler-Hinweise mit nächstem Schritt (`QuietStates.swift:156`–`170`). |
| 12 | Fehlendes bleibt „nicht erfasst“, eine Messung ohne Trend? | Ja | Kurve erst ab zwei Verkäufen, Monatsbalken erst ab zwei Monaten (`Views/OtherViews.swift:112`, `:115`); Zeile ohne Preis zeigt „Preis offen“ statt 0 € (`StackRowContent.swift:105`–`117`). |
| 13 | Zählt nichts Geplantes ohne Bestätigung? | Ja | Summe nur selbst gesetzter Preise (`Selling.swift:611`); in der neuen Zeile steht nie eine geschätzte Zahl (`StackRowContent.swift:105`). |
| 14 | Höchstens eine vollflächige Akzent-Taste, kein Verlauf, kein Leuchten? | Ja | Hauptknopf einfarbig ohne Verlauf (`Design/SurfaceStyle.swift:198`–`208`). Karten ohne Schatten (siehe 17). „Freistellen“ ist eine getönte, keine vollflächige Taste (`Views/ItemResultView.swift:648`). |
| 15 | Alle Texte in den vier Rollen, Einheit an jeder Zahl? | Nein, behoben | Seite nach der Übergabe hatte 22 pt (Titel 2) und 15 pt, Vorschau 20 pt (Titel 3). **Behoben:** nur noch Titel, Inhalt, betont, Zusatz (`Views/AfterSharePage.swift:30`, `:36`, `:63`, `:72`, `:77`; `Views/ListingPreviewSheet.swift:19`, `:34`, `:38`, `:41`, `:49`, `:54`). Knopfschrift `.headline` = 17 halbfett (`Design/SurfaceStyle.swift:202`, `:215`). Einheit: Preise über `Money.format`. Test: Quelltext-Prüfung in `Tests/WW0026LeitfadenTests.swift`. |
| 16 | Gemeinsame Kante mit 16, 8, 12, 24? | Ja | Abstände 4, 8, 16, 24 und 12 als `cozy` (`Design/SurfaceStyle.swift:130`, `:60`); 32 (`xl`) wird nirgends benutzt. Kartenpolster 16 (`:183`). |
| 17 | Höchstens drei Eckenradien, keine Schatten auf Listen? | Nein, behoben | Vorher fünf Radien (Karte 16, Taste 14, Vorschaubild 10, dazu 12 und 8 aus dem Kern) und Schatten unter jeder Stapel-Zeile. **Behoben:** Taste 12, Vorschaubild 8, Karten mit feinem Rand statt Schatten (`Design/SurfaceStyle.swift:122`–`129`). Test `Tests/WW0026LeitfadenTests.swift` (Radien = Kern, kein Schatten). |
| 18 | Zustände im Graustufenbild unterscheidbar? | Ja | Jeder offene Stand hat ein Wort („Preis offen“, Aufgabe), Farbe nie allein (`Views/SurfaceStackRow.swift:31`–`48`); Angaben: Haken gefüllt oder leerer Kreis plus Wert oder „bitte wählen“ (`Views/FactPickRows.swift:73`–`93`). |
| 19 | Dasselbe Teil von Ergebnis zu Liste am gleichen Bildausschnitt? | Ja | Seitenverhältnis 1 zu 1,25 in Fotoleiste (`Views/ItemResultView.swift:620`), Stapel-Zeile (`Views/SellPlanView.swift:572`) und Karte nach der Übergabe (`Views/StackDropMark.swift`). Ausnahme mit Absicht: Die Vorschau zeigt das ganze Foto wie für Käufer (`Views/ListingPreviewSheet.swift:26`–`30`). |
| 20 | Diagramm mit Messgröße und Zeitraum, sichtbare Lücken? | Ja | Unverändert von der alten Oberfläche (`Views/OtherViews.swift:115`–`138`, „Kein Verkauf“ für VoiceOver `:138`). |
| 21 | Druckreaktion höchstens 0,1 Sekunde? | nur am iPhone | Hauptknopf reagiert sofort mit Deckkraft 0,8 (`Design/SurfaceStyle.swift:206`); messen nur mit Zeitlupe. |
| 22 | Foto bleibt bei langer Auswertung stehen? | nur am iPhone | Analyse-Moment gehört dem Kern, die neue Oberfläche ändert ihn nicht. |
| 23 | Genau ein Signatur-Moment, auch im Fehlerfall? | Ja | Stapel-Karte nur auf der Seite nach der Übergabe (`Views/AfterSharePage.swift:27`, `Views/StackDropMark.swift:40`–`43`); ohne abgelegtes Teil keine Seite (`AfterShare.swift` `showsOwnPage`). Ob ruhig genug: am iPhone. |
| 24 | Bei „Bewegung reduzieren“ keine räumlichen Übergänge? | Ja | Einzige eigene Bewegung der neuen Oberfläche ist die Stapel-Karte, sie blendet dann nur über (`Views/StackDropMark.swift:13`, `ResultFlow.swift:123`–`127`). Keine weiteren Animationen in den neuen Dateien. |
| 25 | Leer, Laden, Fehler, ohne Netz je Kernansicht gestaltet? | Ja | Leer: Stapel und Verdienst (`Views/StackView.swift:85`–`87`, `Views/OtherViews.swift:103`–`104`). Fehler und ohne Netz: ruhige Hinweise mit nächstem Schritt (`QuietStates.swift:156`–`170`), Ausweg auf der Fehlerseite (`Views/RootView.swift:126`). Laden: Kern. Bilder fehlen. |
| 26 | Größte Schrift lesbar, Kernablauf mit VoiceOver bedienbar? | nur am iPhone | Große Schrift: Zeilen stellen um (`Views/SurfaceStackRow.swift:15`–`18`, `Views/FactPickRows.swift:78`–`81`), Knopftext bricht um (`Views/ItemResultView.swift:365`). VoiceOver-Texte an Zeilen und Schaltern (`Views/FactPickRows.swift:109`–`111`, `Views/PriceKindRow.swift:26`–`27`). Bedient hat es niemand. |
| 27 | Kontrast 4,5:1 hell und dunkel, Tippflächen 44 × 44? | nur am iPhone | Farben: 13 Paare gerechnet (`Tests/SurfaceContrastTests.swift:28`–`36`). Tippflächen am Code: Haupt- und Nebenknöpfe mindestens 44 (`Design/SurfaceStyle.swift:166`), Textknöpfe (`Views/AfterSharePage.swift:74`, `:79`), „Freistellen“ (`Views/ItemResultView.swift:646`). Offen: Segmentwahl Festpreis/VB (`Views/PriceKindRow.swift:28`, der Rahmen vergrößert die Segmente selbst nicht) und Menü „Original/freigestellt“ (`Views/ItemResultView.swift:652`). |
| 28 | Ergebnis ohne Plan, Kamera-Frage erst beim Auslöser? | Ja | Keine Plan-Seite (`WiederwertApp.swift:24`); die neue Oberfläche fügt keine hinzu. |
| 29 | Bezahlseite deckungsgleich mit dem Systemdialog? (Sperrpunkt) | nur am iPhone | Bezahlseite gehört dem Kern; die neue Oberfläche ändert sie nicht. |
| 30 | Erste drei Store-Bilder zeigen den echten Kernablauf? | Nein | Die neue Oberfläche ist nicht freigegeben (`NewSurface.swift:8`) und steht nur in privaten Bildzeilen (`screenshots.txt:117`–`127`). Store-Bilder können sie erst nach Niels' Ja zeigen. Groß: Folgepaket. |

## Zählung

| | Vor den Behebungen | Nach den Behebungen (ungebaut bis zum Lauf) |
| --- | --- | --- |
| Ja | 21 | 24 (neu: 5, 15, 17) |
| Nein | 4 (5, 15, 17, 30) | 1 (30) |
| nur am iPhone | 5 (21, 22, 26, 27, 29) | 5 (21, 22, 26, 27, 29) |

Ehrlich gelesen: Jedes Ja stützt sich auf Code oder Test, keines auf ein angesehenes Bild der neuen Oberfläche.

## Behebungen in diesem Paket (alle nur in der neuen Oberfläche)

1. **Frage 17:** `SurfaceStyle.stage1` mit den drei Radien des Kerns (Taste 12 statt 14, Vorschaubild 8 statt 10) und Karten
   mit feinem Rand statt Schatten. `SurfaceStyle` wirkt nur in der neuen Oberfläche.
2. **Frage 15:** Seite nach der Übergabe und Vorschau nur noch in den vier Textrollen des Kerns (`textRole`).
3. **Frage 5:** Zeile „Im Stapel abgelegt. Noch nicht online.“ mit „Rückgängig“ im Formular, wenn das Teil abgelegt, aber
   noch nicht übergeben ist (vor allem nach „Zurück und ändern“ in der Vorschau). Nur vorhandene Texte (DE + EN).
4. **Nebenbefund (keine der 30 Fragen, zum Kernablauf):** Nach „Inserat teilen“ in der Vorschau wechselt das Ergebnis im selben
   Schritt auf die Seite nach der Übergabe. Das Teilen-Menü hing aber am bisherigen Inhalt, der dabei verschwindet; es konnte
   so nicht erscheinen. Jetzt hängt es an der Seite nach der Übergabe (`Views/ItemResultView.swift:207`); am bisherigen Inhalt
   nur noch, solange diese Seite nicht gezeigt wird (`:450`, alte Oberfläche damit unverändert). Am iPhone bestätigen.

## Vorschläge für Folgepakete (groß oder nicht am Code lösbar)

1. **Store-Bilder der neuen Oberfläche (Frage 30):** erst nach Niels' Ja und `NewSurface.released`; Bildzeilen aus den
   privaten `privat-w…` übernehmen, mit den Worten der App.
2. **Tippflächen der Segmentwahl Festpreis/VB und des Menüs „Original/freigestellt“ (Frage 27):** am Gerät messen; falls unter
   44, durch Auswahlzeilen wie bei Marke, Größe und Zustand ersetzen (mittel, berührt Preis-Schritt und Fotoleiste).
3. **Doppelter Leer-Zustand im Stapel (Frage 1 und 2, Feinschliff):** Ohne Teile zeigt die neue Oberfläche oben den bisherigen
   Satz mit Knopf „Erstes Teil fotografieren“ und darunter den ruhigen Hinweis mit eigenem Knopf (`Views/StackView.swift:85`,
   `:349`–`356`). Zusammenlegen braucht eine Gestaltungsentscheidung.
4. **Gleichklang mit GainPlate prüfen:** Die Gestaltungswerte der nahen Fassung folgten dem Vorbild GainPlate. Ob dort Taste 14,
   Vorschaubild 10 und Kartenschatten bleiben sollen, entscheidet der Strang, der beide Apps abgleicht (Apple 4.3: nicht
   gleich aussehen ist hier eher ein Vorteil).

## Nur am iPhone prüfbar

1. Frage 21: Druckreaktion des Hauptknopfs mit Zeitlupe (ältestes iPhone).
2. Frage 22: Foto bleibt bei langer Auswertung stehen (Kern).
3. Frage 23: Ist die Stapel-Karte auf der Seite nach der Übergabe ruhig genug?
4. Frage 26: Größte Schrift ansehen (Bilder `privat-w07` bis `privat-w10`) und Kernablauf mit VoiceOver bedienen
   (Foto, Angaben wählen, Preis, Vorschau, Teilen, „Ja, ist online“, Rückgängig).
5. Frage 27: Tippflächen der Segmentwahl Festpreis/VB und des Menüs „Original/freigestellt“ messen; Kontrast am Bild.
6. Frage 29: Bezahlseite mit echten Store-Preisen gegen den Systemdialog.
7. Zu den Behebungen: Erscheint nach „Inserat teilen“ in der Vorschau das Teilen-Menü über der Seite „Übergeben, noch nicht
   online“? Steht nach „Zurück und ändern“ die Zeile mit „Rückgängig“, und nimmt sie das Teil wieder aus dem Stapel? Wirken die
   Karten mit Rand statt Schatten ruhig, hell und dunkel?
