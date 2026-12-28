# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Summen, Tabelle, Sicherung, Blättern, nächster Schritt und Beleg-Lesen unter Linux mit den echten Dateien der App nachgerechnet (Datenbank und Oberfläche durch einfache Nachbauten ersetzt). Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Heute | `d329406ef` (26.12.) | **kein Prüflauf bei GitHub**, weder zu diesem Commit noch zum Zweig `claude/pruefung-habgut`; 58 Tests im Quelltext |
| Letzter Stand mit grünen Tests laut Commit-Text | `b470d3686` (25.12.) | „52 Tests gruen“, kein Lauf dazu bei GitHub |

Dazwischen liegen sieben Commits, mehrere ausdrücklich „ungetestet“. Pfade ohne Ordner liegen unter `Apps/Habgut/Sources/` oder `Sources/Views/`. Einen älteren Funktionsbericht mit Aufgaben (`koordination/pruefung-apps/Habgut.md`) gibt es nicht, also auch keine offenen alten Funktionsaufgaben. Die Design-Aufgaben D1 bis D6 sind hier nicht geprüft.

**Urteil: nicht bestanden.** Rechnen, Trennung von Kaufpreis und Schätzung, Sicherung und ehrliche Texte sind gut. Aber beim Eintragen eines eigenen Werts springt die Seite nach der ersten Ziffer auf eine andere Sache (N1, schwer). Dazu sieben mittlere Mängel.

## 1. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Summen | bestanden | 3.000 Zufallslisten (Mengen, verschobene und gelöschte Sachen, bis 6 Räume), 0 Fehler: Räume zusammen = Gesamt, eigene Angabe + Schätzung + nur Kaufpreis = Gesamt |
| Kaufpreis gegen Schätzwert | bestanden | Valuation:131-165, 275-300. Kaufpreis zählt nur als Wert, wenn sonst nichts bekannt ist, und heißt dann so |
| KI-Vorschlag zählt erst nach Bestätigung | bestanden | RoomResultView:325-345; nur „sicher erkannt“ ist vorab angehakt, gespeichert wird erst mit dem Knopf |
| Dasselbe Stück auf zwei Fotos | **nicht bestanden** | N3 |
| Eigenen Wert eintragen | **nicht bestanden** | N1 |
| Belege | teilweise | Lesen auf dem iPhone und Trennung gut; N7, N8, K3 |
| Garantien | bestanden | Search:40-97: 30 Tage vorher, höchstens 40 vorgemerkt, bei jedem Öffnen abgeglichen; Text verspricht nur, was iOS erlaubt |
| Tabelle = App | bestanden | im Zufallslauf je Zeile und Summe gleich; Spalte „Herkunft des Werts“ |
| PDF = App, Schätzung heißt Schätzung | bestanden, nur gelesen | Export:203-230, 326-356; dieselben `Totals`, je Zeile die Herkunft, Satz „kein Nachweis“ |
| Sicherung und neues iPhone | teilweise | Datei enthält Räume, Sachen, Fotos, Belege, Akte, Summe; Zufallslauf und `testCorrectedListOpensCompletelyOnSecondDevice`. Erinnerung bleibt aus: N4 |
| Gerät im Schadensfall weg | bestanden | ehrlich gesagt: `next.backup.d`, `backup.body`, `export.auto` („diese Kopie auch weg“); Weg zurück über „Sicherung öffnen“. Rest K5 |
| Schadensfall-Ablauf | teilweise | Schritte ohne feste Frist, kein Versprechen zur Zahlung. Teilmengen: N5 |
| Privatsphäre | bestanden | Sperre über allen Fenstern (Lock:67-82), Belege gehen nie weg, Grenzen der Sperre stehen dabei. Rest K2, K4 |
| Alles löschen | bestanden | Backup:310-336, ProfileScreen:113; dazu löscht der Kern gespeicherte Antworten und die Zustimmung (CoreServices:209) |
| Viele Fotos | **nicht prüfbar** | K6 |
| Bau ohne KI-Adresse | **nicht bestanden** | N2 |
| C617.1 und Geräte-Kennung | **nicht bestanden** | K1 |
| Acht Sprachen | bestanden | je 464 Texte, `check_strings.py` „Übersetzungen OK“; Kamera-Hinweis in allen acht |
| Währung | **nicht bestanden** | N8 |
| Datenblatt | bestanden | `APP.md` stimmt mit Recipe:107-112 und AnalysisClient:131-142 überein |
| Erinnerung vor Testende | bestanden | HabgutPaywall:275-283, 337-339: zwei Tage vorher, gleicher Tag im Text |

**Verlorene Funktionen: keine gefunden** (Vergleich mit `094b85a12` über Tests und Steckbrief). „Wo der Wert steckt“ und Abzeichen wurden laut SOLL absichtlich entfernt. **Tests:** Zwei Tests zum Grundriss wurden für die neue Zeichnung ersetzt, keiner zu Geld, Sicherung oder Schaden wurde entfernt oder abgeschwächt.

## 2. Mängel

### N1, schwer: Beim Eintippen eines eigenen Werts springt die Seite auf eine andere Sache
- **Ablauf:** Raum mit Sofa (900 bis 1.400 €), Fernseher und Regal. Sofa öffnen, „Eigenen Wert eintragen“, 1250 tippen. Nach der „1“ ist das Sofa 1 € wert und rutscht in der Sortierung ans Ende. Die offene Seite zeigt jetzt den Fernseher. Das Sofa bleibt mit 1 € gespeichert, Summe, PDF und Tabelle sind falsch. Wer weitertippt oder einen Beleg anhängt, tut das bei der falschen Sache.
- **Nachgerechnet:** Sofa öffnen, 1, 12, 125 getippt: Seite zeigt Fernseher. Fernseher öffnen: Seite zeigt Regal. Über „Noch prüfen“ fällt die Sache nach der ersten Ziffer aus dem Filter; war sie nicht die erste, ist die Seite leer.
- **Ursache:** `ItemPager` merkt sich nur die Platznummer (ItemEditView:622-642), bekommt aber laufend die neu sortierte Liste (RoomsView:64, 264). Der Wert wird bei jedem Tastendruck gespeichert (ItemEditView:84-85). Dasselbe bei Anzahl, Raum wechseln und „Anzahl stimmt“ im Filter.
- **Häufigkeit:** fast jedes Mal, wenn man in Liste oder Raum einen eigenen Wert einträgt und mehr als eine Sache da ist. Von Zuhause und nach „Raum erfasst“ nicht, dort wird nur eine Sache übergeben (RootView:42, RoomDoneView:39). War vor dem Umbau auch so (seit `f493879ca`).
- **Sicherheit:** Die Logik ist nachgerechnet; dass iOS das offene Blatt mit der neuen Liste versorgt, ist gelesen, nicht am Gerät gesehen.
- **Lösung:** Reihenfolge beim Öffnen einmal festhalten und die Sache über ihre Kennung merken, nicht über die Platznummer.
- **Test:** Drei Sachen, mittlere öffnen, Wert auf 1 setzen, Liste neu sortieren: gezeigt wird weiter dieselbe Sache. Dazu ein Durchlauf im Simulator: 1250 tippen, Name bleibt, Wert ist 1.250 €.

### N2, mittel: Ohne KI-Adresse kommt das Beispiel-Wohnzimmer als Ergebnis des eigenen Fotos
- **Ablauf:** Ein Bau ohne Adresse liefert zu jedem eigenen Foto sieben Beispiel-Sachen. Darüber steht zwar „Beispiel, nicht aus deinem Foto“, aber „übernehmen“ legt sie in die echte Liste, mit Ausschnitten aus dem eigenen Foto. Außerdem ist ein Gratis-Foto verbraucht.
- **Ursache:** Recipe:73 gibt immer ein Beispiel mit; AnalysisClient:110-116; ScanFlow:677-678 zählt mit; RoomResultView:325 prüft `isDemo` nicht.
- **Lösung:** Beispiel nur für Bildschirmfotos (`-shotScan`) mitgeben. Sonst Meldung „Zurzeit nicht möglich, es wurde nichts verschickt“ und Weg „Von Hand eintragen“.
- **Test:** ohne Adresse und ohne `-shotScan` ist das Beispiel leer, der Zähler bleibt bei 5.

### N3, mittel: Ein zweites Foto desselben Raums trägt Sachen doppelt ein
- **Ablauf A:** „Weiteres Foto“ im Raum mit vielen Sachen. Die KI bekommt nur 280 Zeichen der bekannten Namen (Recipe:97, 110). Bei 16 üblichen Namen waren das nachgerechnet 10; der letzte Name kann mitten im Wort enden. Der Rest wird neu vorgeschlagen, sicher Erkanntes ist schon angehakt.
- **Ablauf B:** Sind alle Räume erfasst, fotografiert Zuhause ohne Raum (HomeView:85-86, Recipe:97). Dann geht gar kein Name mit, das Ergebnis landet trotzdem im passenden vollen Raum (RoomChoice, RoomResultView:367-372).
- **Dazu:** Bei zwei Fotos in einer Aufnahme („Die andere Raumseite“) sagt die Anweisung an die KI nicht, dass dieselbe Sache nur einmal gelistet werden soll (`inventory.ts`).
- **Wirkung:** zu hohe Summe und doppelte Zeilen beim Versicherer. Die App sagt nichts. `APP.md` und Datenschutzseite versprechen „damit nichts doppelt kommt“.
- **Lösung:** Auf dem iPhone gegen die Sachen des gewählten Raums vergleichen (Art und ähnlicher Name). Treffer nicht vorab anhaken und „Schon in der Liste?“ dazuschreiben, auch nach einem Raumwechsel im Ergebnis. Anweisung um einen Satz ergänzen.
- **Test:** Raum mit 16 Sachen, Vorschlag mit gleichem Fernseher auf „sicher“: nicht vorab angehakt, Hinweis steht da. Dasselbe ohne vorgegebenen Raum.

### N4, mittel: Nach der ersten Sicherung erinnert Habgut praktisch nie wieder
- **Ablauf:** Nach dem ersten Raum bittet die App um eine Sicherung. Der Nutzer speichert, erfasst dann fünf weitere Räume. In der Datei außer Haus steht weiter nur ein Raum. Brennt es, fehlt der Rest.
- **Ursache:** NextStep:25-36. Ein neuer Hinweis kommt erst nach 30 Tagen und nur, wenn kein Raum mehr leer ist **und** keine Sache ab 250 € ohne Beleg dasteht. Nachgerechnet: Sicherung 60 Tage alt mit neuen Sachen, dazu ein leerer Raum oder ein fehlender Beleg: kein Hinweis auf die Sicherung.
- Milderung: „Zuletzt am …“ steht unter „Versicherung“ und „Ich“; ein iPhone-Backup in iCloud kann helfen, die App erwähnt es nicht.
- **Lösung:** Sicherung vor Belegen und leeren Räumen prüfen, sobald seit der letzten etwas dazukam (zum Beispiel ein neuer Raum oder nach einem Tag). Text: „Seit der letzten Sicherung: 23 neue Sachen“.
- **Test:** `testNextStepOrder` um „alte Sicherung, danach geändert, leerer Raum und fehlender Beleg“ erweitern: Ergebnis ist die Sicherung. Die heutigen Tests prüfen nur Fälle ohne beides.

### N5, mittel: Im Schadensfall lässt sich nicht „2 von 4“ angeben
- **Ablauf:** Die KI fasst Gleiches zusammen („4 × Stuhl“, „60 × Bücher“). Sind nur zwei Stühle beschädigt, kann man nur den ganzen Eintrag markieren (Claim:31, ClaimView:286-324). PDF und Liste für die Polizei nennen dann vier Stühle und den vollen Betrag. Das ist eine falsche Angabe gegenüber Versicherer und Polizei.
- Umweg: Sache duplizieren und beide Mengen ändern. Das steht nirgends.
- **Lösung:** Bei Mengen über 1 „Wie viele davon?“ zeigen, in der Akte speichern; Summe, PDF, Polizeiliste und Sicherung rechnen mit dieser Zahl. Alte Akten ohne Zahl gelten als „alle“.
- **Test:** 4 Stühle zu 100 €, 2 betroffen: Summe 200 €, beide Listen „2 × Stuhl“, die Hauptliste bleibt bei 4.

### N6, mittel: Vom zweiten und dritten Foto bleibt nichts, und die Sache bekommt ein falsches Bild
- **Ablauf:** „Die andere Raumseite“ mitfotografieren. Sachen, die nur dort zu sehen sind, bekommen als Bild das ganze erste Foto, auf dem sie nicht sind (RoomResultView:333-339, Anweisung: Stelle -1). Gespeichert wird nur das erste Foto als Raumfoto (346-350); die anderen verschwinden still.
- **Wirkung:** Im PDF steht neben dem Schrank ein Bild ohne Schrank. Im Schadensfall ist das Foto der Beleg.
- **Lösung:** Alle Raumfotos beim Raum speichern. Ohne Stelle im ersten Foto kein Bild der Sache setzen, sondern „Foto hinzufügen“ anbieten.
- **Test:** zwei Fotos, eine Sache mit Stelle -1: Raum hat zwei Fotos, die Sache kein falsches Bild.

### N7, mittel: „Rechnung oder Kassenzettel fotografieren“ öffnet keine Kamera
- **Ablauf:** Der Hinweis auf Zuhause (`next.receipt.d`) führt zur Sache. „Beleg hinzufügen“ öffnet nur die Mediathek (ItemEditView:266), ebenso „Foto hinzufügen“ (99, 130). Der Nutzer muss die Seite verlassen, mit der Kamera-App fotografieren und zurückkehren. Rechnungen als PDF, der übliche Fall beim Online-Kauf, gehen gar nicht.
- **Lösung:** Auswahl „Fotografieren“, „Aus der Mediathek“, „PDF aus Dateien“ (erste Seite als Bild). Bis dahin den Satz ändern.
- **Test:** Knopf bietet alle drei Wege; aus einer PDF-Rechnung entsteht ein lesbarer Beleg.

### N8, mittel außerhalb des Euro-Raums: fremde Beträge werden zu Euro
- **Ablauf:** Die App gibt es auf Polnisch, und die Anweisung an die KI nennt die Schweiz. Alles steht fest in Euro (Valuation:64-85). Ein Beleg über 1 299,00 zł oder CHF 1'299.00 wird als 1.299 € vorgeschlagen (nachgerechnet) und nach „Übernehmen“ im PDF als „Kaufpreis 1.299 € (laut Beleg)“ geführt.
- Im Euro-Raum ohne Wirkung. SOLL nennt andere Währungen selbst als offen.
- **Lösung, klein:** Steht auf dem Beleg eine andere Währung, keinen Betrag vorschlagen. Die App zunächst nur in Euro-Ländern anbieten. **Groß:** eine Währung je Liste wählbar, auch in Anweisung, PDF, Tabelle und Sicherung.
- **Test:** beide Beleg-Zeilen ergeben keinen Euro-Betrag; „1.299,00 €“ weiter schon.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | **Vor dem Hochladen Pflicht:** `Resources/PrivacyInfo.xcprivacy` ohne C617.1, obwohl der Kern Dateizeiten liest (ResultCache:40-41, 62-65), und ohne die Geräte-Kennung, die mit jedem Foto mitgeht (AnalysisClient:136) | beides ergänzen (Kennung: App-Funktion, nicht verknüpft, kein Tracking). Test auf die Datei |
| K2 | „Nur das Raumfoto geht zur Auswertung“ (`welcome.privacy`, `privacy.photo`) ist zu knapp: Es gehen auch Raumart, Land und Namen schon erfasster Sachen mit, also auch „Goldring“. Datenblatt und Datenschutzseite sagen es richtig | Satz ergänzen, 8 Sprachen |
| K3 | „laut Beleg“ steht im PDF, sobald irgendein Beleg da ist, auch wenn der Preis aus dem Kopf kam oder der gelesene Betrag abgelehnt wurde (Export:341) | „Beleg vorhanden“ schreiben, „laut Beleg“ nur nach „Übernehmen“. Test für beide Fälle |
| K4 | Datenschutzseite: „Löschen der App entfernt sie ebenfalls“. Zähler und Kennung im Schlüsselbund bleiben | einen Satz ergänzen |
| K5 | Neues iPhone: Beim Einstieg steht nichts von „Ich habe schon eine Sicherung“. „Alles auf den Stand der Sicherung bringen“ lässt vorhandene Raumfotos, Versicherungssumme und offene Akte unverändert (Backup:167, 191-192; CheckView:283). Raumreihenfolge kommt in leere Räume nicht mit (152-157). Klappt das Speichern nicht, steht trotzdem „Sicherung geöffnet“ (193) | Zeile beim Einstieg; Text oder Verhalten angleichen; Reihenfolge übernehmen; Fehler melden |
| K6 | Viele Fotos: Bei jedem Verlassen wird die ganze Liste samt Bildern im Speicher als Text verpackt (Backup:281-299); die Listenseite baut alle Zeilen auf einmal mit den vollen Bildern bis 1.400 Punkte (RoomsView:28-53, Pieces:289). Ob das bei 300 Fotos reicht, ist am Quelltext nicht zu entscheiden | Zeilen erst beim Rollen laden, kleine Vorschaubilder, Sicherung nur bei Änderung. Am iPhone mit 300 Sachen und Fotos messen |
| K7 | Garantie ohne Kaufdatum einschalten trägt „heute plus zwei Jahre“ ein; ein später gesetztes Kaufdatum ändert das nicht (ItemEditView:387-391) | nachziehen, solange nicht von Hand geändert |
| K8 | Sachen ohne Wert stehen in der Tabelle mit 0,00 € (Export:80); nur Kaufpreis erscheint in der Spalte „Neuwert“ | leer lassen; Kaufpreis nur in seiner Spalte |
| K9 | Die neue Anweisung an die KI steht noch nicht auf `claude/project-thread-hebc7k` (`870de4ef4`). Dort fehlen Stelle im Foto und Möbelform. Wird von dort veröffentlicht, gibt es keine Nummern auf dem Foto, und jede Sache bekommt das ganze Raumfoto statt ihres Ausschnitts | vor dem ersten echten Test übernehmen und veröffentlichen |

## 3. Bauaufgaben und Entscheidungen

- **Sprachen:** keine fehlt, alle acht sind da.
- **Reihenfolge:** N1, dann N2, N5, N3, N4, N6, N7, N8, K1 vor dem Hochladen.
- **Inhaber, nicht dringend:** in welchen Ländern Habgut erscheint (N8); Name, Anschrift und Hilfe-Adresse auf den beiden Internetseiten.
- Danach neuer Prüflauf: Der heutige Stand ist nie bei GitHub gelaufen.

## 4. Nicht prüfbar

- **Mac:** ob der Stand übersetzt und die 58 Tests grün sind.
- **iPhone:** N1 mit echter Tastatur; Speicher mit 300 Fotos (K6), auch PDF und ZIP; Sicherung über iCloud Drive auf ein zweites iPhone; Sperre über Kamera und Teilen-Blatt; Kauf mit Testkonto.
- **KI:** Trefferquote, doppelte Vorschläge, Lage der Nummern; kein echter Lauf.
- **Wartet auf Fotos:** Seite einer Sache nach getipptem Wert, Meldung ohne KI-Adresse, Schadensliste mit Teilmenge, PDF mit zweitem Raumfoto.

# 28.12., Funktion nach Lauf 1

Geprüft: `8aa1c84552776e912090765fd3bf5b5f1f3d2444` gegen `d329406efac3e24956bbad85367cbae5fddfeefc`, frischer Prüfer, am Quelltext und mit eigenen Zufallsabläufen unter Linux.
Die Rechenteile der App liefen dabei echt, SwiftData, Ansichten und Bilder waren ersetzt.

**Urteil: noch nicht bestanden, ein mittlerer Mangel (N9).** N1 und N2, N4 bis N8 sind behoben, N3 bis auf einen kleinen Rest. Schwer: 0, mittel: 1, klein: 5. Keine Funktion ging verloren.

## 1. Mängel aus Runde 1

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Wert landet bei falscher Sache | bestanden | Das Blatt hängt an der Kennung (ItemWalk:15, ItemEditView:754-756), Beträge gelten erst beim Verlassen (ItemWalk:45-55). 5.000 Abläufe mit 112.377 Schritten (tippen, blättern, andere Sache löschen, Raum wechseln, neu sortieren, Beleg übernehmen): 0 falsche Werte, 0 Sprünge. Am Quelltext: Ein spät gelesener Beleg gilt nur, wenn er noch an derselben Sache hängt (644). Das KI-Ergebnis arbeitet auf einer festen Liste |
| N2 Beispiel als eigenes Ergebnis | bestanden | Recipe:78-81, Meldung in 8 Sprachen, „Von Hand eintragen“ (RootView:115-119); ein Beispiel lässt sich nicht mehr speichern (RoomResultView `save`) |
| N3 Doppelte | bestanden, Rest klein (K10) | 5.000 Auswahl-Abläufe: nie kam eine offene oder als „Dieselbe“ beantwortete Sache in die Liste |
| N4 Sicherung geht vor | bestanden | NextStep:24-25, 60-90 (gelesen) |
| N5 Teilmengen | bestanden | 3.000 Akten: Anzahl, Summe und Polizeiliste stimmen; PDF nutzt dieselbe Menge (Export:246, 281) |
| N6 alle Fotos | bestanden | Duplicates:169-189, RoomResultView `save`; ohne sichere Stelle kein Bild statt eines falschen |
| N7 Belege aus Kamera und PDF | bestanden am Quelltext | ReceiptFile, ItemEditView:600-648; gesperrte und zu lange Dateien werden genannt |
| N8 fremde Währung | bestanden, Rest klein (K13) | 4.000 Belege mit 12 Schreibweisen: keiner als Euro gelesen, keiner in einer Summe; in der Tabelle mit Zeichen |
| K1, K2, K4, K7, K8 | bestanden | Datenschutz-Datei, Texte, Internetseite, Garantie, leere Zellen |
| K3 „laut Beleg“ | **teilweise** | nach Übernehmen und nach Ändern von Hand richtig, nach Ändern der Anzahl falsch: N9 |
| K5 neues iPhone | bestanden | 1.500 Sicherungen, je zweimal eingelesen: nichts verloren, nichts doppelt, neue Felder und Reihenfolge da. Rest: K11 |
| K6 viele Fotos | umgesetzt, nicht gemessen | Zeilen erst beim Rollen, kleine Bilder, stille Sicherung nur bei Änderung. Rest: K12 |
| K9 KI-Anweisung | im Zweig fertig, nicht veröffentlicht | vor dem ersten echten Test nötig, sonst fehlen Fotonummer und Typenschild |

## 2. Offene Mängel

**N9, mittel: Belegpreis vervielfacht sich, wenn die Anzahl danach geändert wird, und heißt weiter „laut Beleg“.**
- **Häufigkeit:** Alltag, wenn mehrere gleiche Stücke auf einem Beleg stehen und die Anzahl erst nach dem Beleg berichtigt wird. Bestand schon vor Lauf 1, ich hatte es in Runde 1 nicht genannt.
- **Ablauf:** Stuhl mit Anzahl 1, Beleg über 600 € übernehmen, Anzahl auf 4 stellen. Im PDF steht „Kaufpreis 2.400 € (laut Beleg)“ (nachgerechnet). `take` teilt einmal durch die Anzahl (ReceiptReader, `extension Item`), der Zähler ändert später nur die Menge (ItemEditView:288-293). Hat die Sache keinen anderen Wert, zählen die 2.400 € auch in die Summe. Gegenüber der Versicherung ist das eine falsche Angabe.
- **Lösung:** Stammt der Preis vom Beleg, beim Ändern der Anzahl den Belegbetrag halten und je Stück neu teilen, das Feld auf dem Blatt gleich mit. Ein von Hand getippter Stückpreis bleibt.
- **Test:** 600 € bei Anzahl 1 übernehmen, auf 4 stellen: gesamt 600 €, je Stück 150 €. Dasselbe von 4 auf 2. Von Hand 150 € bei Anzahl 1, auf 4: 600 €, „eigene Angabe“.

| Nr. | Schwere | Ablauf | Lösung |
|---|---|---|---|
| K10 | klein | Gleiche Sache mit ganz anderem Namen wird nicht gefragt: 7 von 12 eigenen Paaren erkannt, verpasst z. B. Laptop/Notebook, Stehlampe/Stehleuchte, Kaffeevollautomat/Kaffeemaschine. Die KI bekommt die vorhandenen Namen zusätzlich mit | `laptop` zu den seltenen Formen, kurze Liste gleichbedeutender Wörter |
| K11 | klein | „Alles auf den Stand der Sicherung bringen“ löscht Raumfotos, die nach der Sicherung dazukamen (Backup:201-203, nachgerechnet). Neuere Sachen bleiben dagegen. Die Rückfrage sagt nur „unterscheiden sich“ | neuere Fotos behalten oder es in der Rückfrage sagen |
| K12 | klein | Eine Sache in einen anderen Raum zu legen, gilt nicht als Änderung (der Vergleich in ItemEditView:725 kennt den Raum nicht). Die stille Sicherung kommt dann erst nach bis zu 24 Stunden, der Hinweis gar nicht | Raum in den Vergleich aufnehmen |
| K13 | klein | Beleg mit Summe ohne Währung und nur einer Zeile „Betrag in EUR 102.50“: 95.00 Franken gelten als 95 €. Der Nutzer sieht den Betrag vor dem Übernehmen | nachfragen, wenn der Euro-Betrag ein anderer ist |
| K14 | klein | „499,- €“ und „4 990 Kč“ (ohne Nachkommastellen) werden nicht gelesen. Kein falscher Wert, nur Tipparbeit | Schreibweise in der Summenzeile zulassen |

## 3. Tests und Texte

- Die alten App-Tests sind unverändert. Ein Test der KI-Anweisung wurde angepasst: Die Stelle gilt jetzt für das genannte Foto statt nur für das erste. Das ist richtig und nicht schwächer.
- `NachpruefungTests.swift` ist neu und prüft die Aussagen sinnvoll. Es fehlen N9, K11 und K12; für „Speichern gescheitert“ gibt es keinen Test.
- 8 Sprachen: alle 499 Texte vorhanden, Platzhalter gleich, `check_strings.py` „Übersetzungen OK“.
- Neue Ansichten auf Typfehler gelesen: nichts gefunden. Das ersetzt keine Übersetzung in Xcode.

## 4. Nicht prüfbar

- **GitHub-Lauf 52212729542** (Stand `5cb531949`, App-Code gleich, nur Foto- und Laufskripte anders): „Übersetzungen und Proxy“ grün, „App bauen (Habgut)“ beim Nachsehen noch ohne Ergebnis. Die KI-Tests liefen bei mir nicht (Lauf brach ab, Ursache nicht untersucht), der grüne GitHub-Teil deckt sie ab.
- **iPhone:** N1 mit echter Tastatur und Wischen, Kamera und PDF aus Dateien, 300 Fotos im Speicher, Wiederherstellen auf einem zweiten Gerät, volles Gerät beim Speichern.
- **KI:** ob Fotonummer und Typenschild stimmen.
- **Wartet auf Fotos:** Frage nach derselben Sache, Beleg in fremder Währung, Teilmenge im Schadensfall, Meldung ohne KI-Adresse, Einstieg mit Sicherung.

# 28.12., Funktion nach Lauf 2

Geprüft: `2734b476e85dcb97b3c86b8465c19a7d3b2c5b27` gegen `8aa1c84552776e912090765fd3bf5b5f1f3d2444`, nur N9, K10 bis K14, Reste von N3 und K3, geänderte Tests, neue Fehler. Rechenteile unter Linux mit eigenen Zufallsabläufen, Ansichten nur gelesen.

**Urteil: Funktion am Quelltext bestanden.** Schwer 0, mittel 0, klein 3 (K15 bis K17). Keine Funktion ging verloren. Bau und Tests in Xcode sind **offen**.

## 1. Mängel aus Lauf 1

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N9, K3 Belegpreis | bestanden | 120.000 zufällige Schritte (Anzahl, Beleg übernehmen, ersetzen, entfernen, Preis tippen, Blatt neu öffnen, Sicherung, Duplizieren): 0 Fehler bei Gesamtbetrag, Summe, Tabelle und Herkunft |
| Cent-Reste | bestanden | Der ganze Belegbetrag bleibt auf den Cent gleich, auch 100 € für drei. Teil und Rest weichen zusammen höchstens einen Cent ab; die App zeigt sie nie nebeneinander. Summe und Angaben im PDF nutzen denselben gerundeten Teil |
| Teilmenge im Schadensfall | bestanden | Der Teil ist nie größer als das Ganze; das PDF nennt den ganzen Belegbetrag dazu |
| Beleg ersetzen, entfernen | bestanden | Der Preis bleibt, heißt aber „eigene Angabe“, bis ein neuer Betrag übernommen ist |
| Duplizieren | bestanden | Belegbetrag und Beleg gehen nicht mit, ein eigener Preis schon; der Hinweis sagt es |
| Alte Sicherungen | bestanden | Ohne Belegbetrag, auch mit dem früheren Feld: Der Gesamtpreis bleibt, die Herkunft wird vorsichtig „eigene Angabe, Beleg vorhanden“. Ob der Betrag vom Beleg kam, ist dort nicht sicher zu erkennen; „laut Beleg“ kommt mit erneutem Übernehmen zurück |
| Alte Daten auf dem iPhone | am Quelltext bestanden | Das neue Feld ist freiwillig und startet leer, Folgen wie bei alten Sicherungen. Das Update selbst ist nur auf einem Gerät prüfbar |
| K10, N3 Namen | bestanden, Rest K16 | Laptop/Notebook, Kommode/Sideboard, Stehlampe/Stehleuchte, Kaffeevollautomat/Kaffeemaschine werden erkannt |
| Nur als Frage? | ja | Der Namensvergleich wird nur für die Frage „Ist das dieselbe Sache?“ benutzt (RoomResultView:413). „Dieselbe“ ändert Anzahl und Preis der vorhandenen Sache nicht; nichts wird still zusammengelegt |
| K11 Rückfrage | bestanden, Rest K17 | Zahl der wegfallenden Fotos steht da |
| K12 Umräumen | bestanden | ItemState vergleicht den Raum mit |
| K13 Umrechnung | bestanden | „Total 95.00“ und „Betrag in EUR 102.50“: Die App fragt |
| K14 ohne Cent | bestanden, Rest K15 | 4.000 Beträge in 7 Währungen: keiner verpasst, keiner falsch |

## 2. Neue Mängel

| Nr. | Schwere | Ablauf | Lösung und Test |
|---|---|---|---|
| K15 | klein | Durch K14 neu: Liest das iPhone eine Lücke in den Betrag, kommt ein falscher Vorschlag: „Summe 45, 90 €“ wird 90 €, „Summe € 45, 90“ wird 45 €. „SUMME EUR 3 Artikel“ wird 3 €, auch wenn darunter „Karte EUR 45,90“ steht. Der Nutzer sieht den Betrag vor dem Übernehmen | Zahl ohne Cent nicht nehmen, wenn davor oder dahinter noch „Ziffer, Komma, Lücke“ steht oder ein Wort wie „Artikel“ folgt. Test mit diesen drei Zeilen |
| K16 | klein | Durch K10 neu: Gartenbank/Bank, Schlafcouch/Couch, Mountainbike/Bike werden dem Namen nach nicht mehr erkannt, weil nur eines der beiden Wörter ersetzt wird. Beim Sofa hilft meist noch die Form | zuerst die Wörter wie bisher vergleichen, danach die ersetzten. Test mit den drei Paaren |
| K17 | klein, sehr selten | Raum ohne Sachen, aber mit Foto, auf dem iPhone; die Sicherung hat denselben Raumtyp mit anderer Kennung. Die Rückfrage zählt 0 verlorene Fotos, beim Ersetzen ist das Foto trotzdem weg (nachgerechnet) | in `restore` ein Foto eines solchen Raums behalten oder mitzählen |

## 3. Tests und Texte

- Drei Tests aus Lauf 1 setzen den Preis jetzt über den Belegbetrag. Ihre Aussagen sind gleich streng, der Test zur Teilmenge verlangt sogar mehr. `HabgutTests.swift`, KI-Anweisung und Kern sind unverändert.
- Neue Tests decken N9 und K10 bis K14 ab; es fehlen K15 bis K17 und weiter „Speichern gescheitert“.
- `check_strings.py`: „Übersetzungen OK“. Geänderte Ansichten auf Typfehler gelesen: nichts gefunden.

## 4. Nicht prüfbar

- **Offen:** Prüflauf 52215104857 und Fotosatz 52215122045 laut Bauer gestartet, von mir nicht abgewartet. Bis dahin ist nicht belegt, dass App und Tests in Xcode übersetzen.
- **iPhone:** Update mit vorhandener Liste, echte Tastatur beim Ändern der Anzahl, Texterkennung an echten Belegen; sonst wie nach Lauf 1.
- **Wartet auf Fotos:** Beleg für mehrere Stück, Rückfrage vor dem Einlesen, dazu die Bilder aus Lauf 1.
