# Zeilenweise (ManuLinea) · Vorprüfung nur Teil B (Funktion) · 22.12.2026
Zweig claude/uebersetzer-leitbild, 7ef0d8740 (Code 6b8119f4a). **Der Endstand ist nie gebaut** (Lauf 51065252907, 3. Versuch, wartet noch). Simulator-Belege stammen aus Lauf 51004664740 auf dem Vorgänger 1a6becd66: 29 Tests grün, im Protokoll nachgesehen.
Zwischen beiden Ständen kamen keine Tests dazu. Darum hier kein „bestanden“, höchstens „teilweise“. Keine Design-Noten. Pfade ohne Vorsatz: Apps/Zeilenweise/Sources/.
**Urteil:** Die Grundwege sind echt gebaut. Das Ändern von Wörtern hat aber mehrere Wege zu still falschem Text, und zwei Datenschutz-Aussagen stimmen nicht. Vor der Freigabe P8 bis P14 beheben.

## Aufgaben
| ID | Ergebnis | Beleg und Lücke |
|---|---|---|
| P2 Lesart durchziehen | teilweise | Simulator (1a6becd66): testReadingNeverChangesPartOfALongerWord, testNthPlaceAndSeparateModernSpelling, testChosenNameAndDateReachTheEvent. Widerlegt bei gleichen Wörtern, nach Handänderung und beim Zurücknehmen (P8, P9), falscher Monat (P10) |
| P3 Lesestand | teilweise | testOpeningKeepsTheLineAndScrollingToLineFiveSavesIt, testReadingPositionOnSecondPage: gut für 2 Seiten mit kurzen Zeilen. Seite 3–4 und lange Zeilen nicht geprüft, dort vermutlich falsch (P11) |
| P4 Zeile ändern | teilweise | testHandEditShowsInFolderCopyAndPDF prüft Speichern, Kopie, PDF-Text. Langes Drücken und das Blatt selbst prüft kein Test. Eigene Übersetzung kann verloren gehen (P12) |
| P5 Bildstreifen verschieben | teilweise | testMovedStripIsSavedAndCutElsewhere prüft nur Zahlen; „CutElsewhere“ (wirklich anderer Ausschnitt) wird nicht geprüft. Kleiner Fehler N1 |
| P6 Zielsprache am Ergebnis | teilweise | testPageSwitchesFromEnglishToFrench (nachgestellter Dienst, 0 Fotos). Auswahl in der Ansicht ungeprüft. Wirkt erst, wenn `zeilenweise_uebersetzen` veröffentlicht ist; auf dem Sammelzweig fehlt es, bis dahin Fehlermeldung. KI ungeprüft |
| 300 Seiten/Monat | teilweise | testMonthlyPagesCountOnceAndStopAtTheLimit: Doppelte, Grenze, Monatswechsel. Verdrahtung mit der Kamera nur am Quelltext geprüft; Lücken P15 |

## Funde als neue Aufgaben (Inhaber: überall nein)
- **P8 (hoch) Gleiche Wörter: eine Wahl ändert das falsche oder beide.** PageLogic.swift:144 (Schlüssel = Zeile + Wort, ohne Nummer), Models.swift:124, ReadingView.swift:10, PageLogic.swift:34 und 198–203.
  a) „N. N. und N. Meyer“, 1. und 3. „N.“ unsicher: beim ersten „H.“ wählen → „H. N. und H. Meyer“. Das zweite ist nie einzeln wählbar.
  b) „der Sohn der Tür, der alten“, 3. „der“ unsicher; erstes Wort von Hand in „Ein“ ändern, dann „den“ wählen → „Ein Sohn **den** Tür, der alten“ (Nr. 3 fehlt, darum nimmt der Code die erste Stelle).
  c) „den Brief dem Vater“ von Hand geändert (z. B. Großschreibung), im Wort-Detail erst „den“, dann zurück auf „dem“ → „**dem** Brief **den** Vater“. a–c mit einem Nachbau der Regeln durchgerechnet.
  Abnahme: Schlüssel mit Nummer (alte Schlüssel weiter lesbar), Stelle nach Handänderung mitführen, nie auf die erste Stelle ausweichen; je ein Test für a–c.
- **P9 (mittel) Getroffene Wahl lässt sich nicht wieder öffnen oder zurücknehmen.** PageLogic.swift:187 nimmt entschiedene Wörter aus der Liste, nur diese öffnen das Wort-Detail (ReadingView.swift:655, 729–733); LineEditView.swift:104 zeigt „Erste Lesung wiederherstellen“ bei reiner Wortwahl nicht.
  Ablauf: Lesart antippen, zurück, dasselbe Wort antippen → die Zeile klappt nur auf. Zurück geht es nur durch Abtippen. Nennt die KI das gelesene Wort nicht unter `readings` (das Rezept verlangt es nicht), fehlt es auch im Wort-Detail (WordDetailView.swift:41–45).
  Abnahme: entschiedene Wörter bleiben erreichbar, das ursprüngliche Wort steht immer zur Wahl, „Wiederherstellen“ auch nach einer Wortwahl.
- **P10 (hoch, selten) Namenskorrektur verfälscht still das Datum.** PageLogic.swift:361–377: Monat wird am Wortanfang erkannt, auch bei Namen (Marie = März, Julie/Julius = Juli, Maier = Mai, Auguste = August).
  Ablauf: Geburt 1843-03-14 in derselben Zeile, „Marie“ → „Julie“ → Ereignis 1843-**07**-14 in Mappe und kopierter Liste, ohne „?“. Ebenso kann „14 Jahre“ → „19 Jahre“ den Tag ändern (Z. 358).
  Abnahme: nur ganze Monatsnamen und -kürzel; Wörter aus Personennamen nie; Test Marie → Julie lässt das Datum stehen.
- **P11 (mittel) Weiterlesen auf Seite 3–4 landet wahrscheinlich an falscher Stelle.** ReadingView.swift:219–225: Der Sprung erfolgt einmal nach 0,25 s, die Zeilen davor werden erst danach freigestellt. Platzhalter 44 pt (Parts.swift:104, 118), fertige lange Zeilen 88–132 pt (RulerLine.swift:41–61).
  Ablauf: 4 Seiten zu je 30 langen Zeilen, gemerkt Seite 4 Zeile 10 → Zeilen davor wachsen nach dem Sprung, sichtbar ist eine viel frühere Zeile; nach 20 pt Rollen wird diese als Lesestand gespeichert. Der Test merkt es nicht: Beispielzeilen passen bei 15 pt meist in eine Reihe (rund 262–314 von 327 pt; eine Zeile mit 71 Zeichen braucht rund 500). Im Simulator zu belegen.
  Abnahme: Test mit 4 Seiten und Zeilen über 70 Zeichen, gemerkte Zeile nach vollständigem Laden oben (±1).
- **P12 (mittel) Verlust ohne Warnung.** a) „Neues Foto“ im frischen Ergebnis (ReadingView.swift:482 → RootView.swift:121) verwirft Lesung und Handänderungen sofort; „Schließen“ fragt dagegen nach. b) Eigene Übersetzung: eintippen, später in der Zeile eine Lesart ändern, „Neu übersetzen“ → überschrieben (PageLogic.swift:250–265). Der Kommentar „bleiben unangetastet“ stimmt nicht; `byHand` wird gesetzt, aber nie gelesen.
  Abnahme: gleiche Rückfrage wie beim Schließen; eigene Übersetzung bleibt oder es wird gefragt; je ein Test.
- **P13 (hoch, falsche Aussage) Datenschutztexte widersprechen sich, in allen 8 Sprachen.** `q.welcome.foot` und `scan.privacy` sagen, der Lesedienst speichere Fotos nach der Auswertung nicht. Zustimmungsseite (`consent.who.lead`) und Datenschutzseite sagen, er könne Anfragen kurz vorhalten. Auch STORE.md:43, 70 und 136.
  Dazu: `me.data.text` „nur Fotos und Text“ und Datenschutzseite „nur Zielsprache, App-Sprache, Hinweis“: Tatsächlich geht auch das **Land** mit (AnalysisClient.swift:138; Kennung ist genannt); in „Ich“ fehlt der eigene Hinweis. `PrivacyInfo.xcprivacy` nennt nur Fotos, nicht den gesendeten Text und die Kennung. Neben den Zählern überlebt auch die Kennung im Schlüsselbund das Löschen der App; das steht nirgends.
  Abnahme: überall „von uns nicht gespeichert, Dienst kann kurz vorhalten“, Land genannt oder nicht gesendet, Datenblatt ergänzt.
- **P14 (mittel) Sehr blasse oder fleckige Seite: Freistellen macht es schlechter statt aufs Foto auszuweichen.** Ink.swift:143–157. Nachgerechnet am Beispielbild mit künstlicher Störung (kein echtes Papier): Kontrast ab 14 % und Rauschen gut. Bei 7 % erscheint die Tinte deutlich blasser als gewollt (nur 15–19 % der Strichfläche kräftig), erst unter 6 % kommt das Foto. Harte Flecken (30 % dunkler) werden als dicke schwarze Ringe über Wörter gelegt, Hilfslinien auf dem Papier werden zu kräftigen Strichen; die 40-%-Grenze greift nicht.
  Abnahme: Test mit Kontrast 7 % und mit Fleck: lesbar oder Foto-Ausschnitt; Schalter „Originalausschnitt“ je Seite. Am echten Papier ungeprüft.
- **P15 (mittel) Monatszähler.** PageLogic.swift:409–452, RootView.swift:52 und 88. a) Wer im Abo noch gekaufte Paket-Seiten hat, ist nach 300 gesperrt und kann sie nicht nutzen, obwohl „Ich“ sie anzeigt; der Hinweis sagt dazu nichts. b) App löschen und neu laden oder iPhone-Datum einen Monat verstellen → wieder 0 (liegt in den App-Einstellungen, Gratis-Seiten dagegen im Schlüsselbund). Der Vermittler hat nur 30 Anfragen/Minute, keine Monatsgrenze.
  In Ordnung (Quelltext): Fehlschlag und „keine Handschrift“ zählen nicht, Neustart behält den Stand, Sperre auch bei „Neues Foto“, Bezahlseite sagt in allen 8 Sprachen „bis zu 300 Seiten im Monat“ passend zum Code.
  Abnahme: Paket-Seiten nach 300 nutzbar; Zähler im Schlüsselbund, Zurückstellen der Uhr setzt nicht auf 0.

## Kleinere Funde (niedrig)
- N1 PageLogic.swift:232–239: „Zeilen darunter mitverschieben“ um +0,10 und zurück um −0,10: Die unterste Zeile stößt unten an und steht danach rund 0,03 zu hoch.
- N2 ReadingView.swift:514–525: Während einer laufenden Übersetzung eine andere Sprache wählen → sie startet nicht, stattdessen „passt noch nicht zum Wortlaut“; Fehler der ersten Sprache steht unter der zweiten.
- N3 Zustimmung widerrufen, dann Sprache wählen → „Stimmen Sie zu, dann geht es weiter“, aber ohne Knopf. Gefragt wird nur auf dem Weg zur Kamera, und dort kommt ohne freie Seiten zuerst die Bezahlseite (ScanFlow.swift:372–376).
- N4 Rezept zeilenweise.ts setzt kein `detail: "high"`, die Rezepte letter, correction und resale schon. Die App schickt eigens schärfere Fotos (Recipe.swift:97). Wirkung nur mit echten Seiten messbar.
- N5 proxy/src/index.ts:189 kürzt jede Zeile ohne Hinweis auf 300 Zeichen; längere „Zeilen“ werden nur halb übersetzt und gelten als fertig.
- N6 Doppelte Zeilennummern der KI (z. B. Randnotiz) teilen sich alle Änderungen, da die Kennung nur Seite-Zeile ist (Models.swift:87); wird nicht abgefangen.

## Übersetzen in eine andere Sprache: Was verlässt das Gerät?
**Wann:** sofort beim Antippen einer Sprache, wenn dort noch keine Zeile übersetzt ist (ReadingView.swift:521); sonst erst bei „Neu übersetzen“. Wieder öffnen sendet nichts. Beispielseite: nichts. Gleiche Anfrage innerhalb von 14 Tagen: aus dem Zwischenspeicher, nichts.
**An unseren Vermittler (Cloudflare):** heutige Schreibweise aller offenen Zeilen samt Handänderungen, also auch Namen, Orte, Daten (je bis 60 Zeilen pro Anfrage); Ausgangs- und Zielsprache; festes Wort „lines“; Rezeptname; iPhone-Sprache; Land; zufällige Gerätekennung; App-Schlüssel; Name des zugestimmten Dienstes; technisch die IP-Adresse.
**Weiter an OpenAI:** Zeilen, Ausgangs- und Zielsprache, feste Anweisung, Speicherkennung aus Rezept + Sprache; `store: false`. Nicht: Fotos, Abschrift im Original, Titel, Personenliste, Land, Kennung.
**Zustimmung:** ja. Ohne sie bricht der Kern vor dem Versand ab (AnalysisClient.swift:129). Der Satz „geht nur der schon gelesene Text …“ steht auf der Zustimmungsseite in 8 Sprachen und auf der Datenschutzseite. Beim Antippen selbst kommt kein Hinweis mehr. Kein Test prüft „widerrufen → nichts gesendet“ in dieser App.

## Weitere Schwerpunkte
- Übersetzungsfehler: ganze Änderung 1a6becd66 → 6b8119f4a gelesen, keinen gefunden. Beweis nur der Mac-Lauf.
- Alte gespeicherte Daten: neue Felder haben Vorgaben, alte Wahl bleibt lesbar (testPagesFromOlderVersionsKeepTheirChoices). Eine wirklich alte Datenbank wird in keinem Test geöffnet.
- Löschen: Mappe, Fotos, Zwischenspeicher, Abzeichen, Zustimmung, PDF-Reste weg; Zähler bleiben und das steht in der Rückfrage. Nicht genannt: App-Sprache bleibt. Kein Test.
- Rezept abwärtsverträglich: nur Zusätze, alte Felder bleiben (proxy/test/zeilenweise.test.ts). Hier 92 von 98 Vermittler-Tests grün; die 6 übrigen gehören zu Wiederwert und scheitern nur an meiner Kopie ohne dessen Datei. In 51065252907 ist der Schritt „Übersetzungen und Proxy“ grün.
- Liste „Funde der Nachprüfer“ am Quelltext: keine nicht öffentlichen iOS-Felder, keine Erinnerungen, Beispielpreise nur im Test-Bau, Texte in 8 Sprachen vollständig (check_strings OK). Fragebogen-Antwort wirkt. Offen: Beispielpreis Paket 4,99 statt 9,99 € (Kern, nur Bilder), Anbieter-Name auf der Datenschutzseite (Inhaber).
- Am Gerät oder erst mit Bildern prüfbar: Kamera verweigert, kein Netz, große Schrift, dunkel, „Ich“ ganz unten, Bezahlseite, Lineal-Geste. KI-Erkennung ungeprüft (P1).
