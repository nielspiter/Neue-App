# Leitfaden für Design, Bedienung und Erlebnis: „Anmutung eines Marktführers“

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Fassung 2 · 30.11.2026 · ergänzt Messlatte Nr. 39 und Nr. 40 · verbindlich für GainPlate Etappe 2, danach für alle Apps.

Entstanden aus zwei unabhängigen Analysen und ihrer Zusammenführung: eigene Analyse (Claude, `docs/design/VORBILDER.md`)
und drei Antworten des zweiten Modells (gpt-6.2-astra: `docs/qualitaet/gegenlesen/leitfaden-premium-1.md`,
`strategie-ux-1.md`, `vorlage-macrofactor-1.md`). Belegstatus: Die Beobachtungen zu MacroFactor und BULKR stützen sich
auf die Bildschirmaufnahmen des Inhabers, alle anderen auf Wissen über die Apps ohne aktuelle Sichtprüfung. Jedes
Muster, das wir übernehmen, bekommt vor dem Bau einen eigenen Beleg (Bild, App-Fassung, Datum).

## 1. Auftrag und Grenze

Die App soll aussehen und sich anfühlen wie das Ergebnis jahrelanger Arbeit eines großen Anbieters. Der Inhaber vermutet:
Das entsteht durch Exzellenz in den Details, einen gut gewählten roten Faden und ein organisches Gefühl. Beide Analysen
bestätigen das. Derselbe Anspruch gilt für Bedienung, Erlebnis und Funktionslogik.

Grenze ohne Ausnahme: nur durch Gestaltung und Sorgfalt. Keine erfundenen Nutzerzahlen, Bewertungen, Auszeichnungen,
Logos, Zähler oder Fristen; kein Druck auf der Bezahlseite.

## 2. Die zwei Erkenntnisse, auf denen alles ruht

**Erkenntnis 1 (eigene Analyse): Nichts sieht zufällig aus.** Ein kleines Team erkennt man an Unregelmäßigkeiten:
wechselnde Abstände, drei Orange-Töne, gemischte Symbole, springende Bildschirme, wechselnder Ton. Große Anbieter
wirken groß, weil jedes Element einer Regel folgt.

**Erkenntnis 2 (zweites Modell): Die Übergänge sind zu Ende entworfen.** Man erkennt ein kleines Team weniger am
Aussehen als an dem, was zwischen den schönen Bildschirmen geschieht: Der zweite Tag ist so mühsam wie der erste.
„Gespeichert“ ist eine Animation, kein verlässlicher Zustand. Eine Korrektur kommt in der Wochenzahl nicht an. Jeder
leere Bildschirm verlangt etwas anderes. Auf Unsicherheit antwortet die App mit falscher Bestimmtheit.

Beides zusammen ist die Regel: **Erst der Kernablauf lückenlos, dann das System streng, dann der Feinschliff.** Ein
perfekt gestalteter Knopf, der das Falsche tut, bleibt der falsche Knopf. Und ein richtiger Ablauf in zufälliger
Gestaltung bleibt unglaubwürdig. Für den Inhaber zählt beides; deshalb sind beide Pflicht.

Zur Annahme „die Erfolgreichsten haben das beste Design“: Sie stimmt im Schnitt, nicht im Einzelfall (Erfolg durch
Werbung, Alter, Netzwerk). Wir vergleichen deshalb **Aufgaben, nicht Apps**: Ein Muster wird übernommen, wenn es bei
derselben Aufgabe unserer Nutzer einen Schritt spart oder eine Frage beantwortet.

## 3. Stufe A: Der Kernablauf ist lückenlos (Bedienung und Funktionslogik)

Kernablauf jeder App: **Foto, verständliches Ergebnis, einfache Korrektur, verlässlich gespeicherter Eintrag, Rückkehr
zum Stand.** Er muss auch bei falscher Erkennung, Unterbrechung, größter Schrift und am zweiten Tag tragen.

| Nr. | Regel | Vorbild | Prüfung (Ja oder Nein) |
|---|---|---|---|
| A1 | Der erste Bildschirm beantwortet sofort eine echte Frage; die Kernhandlung ist von jedem Hauptbildschirm einen Tipp entfernt. | Apple Wetter, Cal AI | Ist die Frage ohne Scrollen beantwortet und die Kamera mit einem Tipp erreichbar? |
| A2 | Erfassen vor Empfehlen, Erfassen vor Einordnen. Die auffälligste Taste dient der Kernhandlung, nie einem Vorschlag. | Things, Cal AI | Ist die einzige farbige Taste auf dem Startbildschirm die Kernhandlung? |
| A3 | Vor dem Speichern ist eindeutig, was gespeichert wird; danach zeigt die App genau diesen Eintrag an seinem Ort, mit „Rückgängig“. | Revolut, Apple Fotos | Kann man vor dem Speichern den gezählten Wert nennen und ihn danach an einer Stelle wiederfinden? |
| A4 | Ein Objekt, eine Identität. Korrektur und Löschen wirken genau einmal überall (Tag, Woche, Widget), auch nach Neustart. Doppeltipp erzeugt einen Eintrag. | Linear, Airbnb | Stimmen Tageswert und Wochenwert nach Korrektur, Löschen, Doppeltipp und Neustart? |
| A5 | Zustände sind benannt: aufgenommen, in Auswertung, fehlgeschlagen, gespeichert. Nie nur durch Farbe. | Revolut | Sind die Zustände im Graustufenbild unterscheidbar? |
| A6 | Jede Ausnahme hat einen Ausgang: Kamera verweigert, Auswertung scheitert, ohne Netz, App im Hintergrund. Der Entwurf bleibt, ein anderer Weg steht bereit. | Google Maps, Things | Führt jeder dieser Fälle zu einem nutzbaren nächsten Schritt ohne Verlust? |
| A7 | Wiederholung ist billiger als Neuerfassung. Häufiges, Zuletzt und Favoriten stehen vorn und lassen sich anpassen, ohne das Original zu ändern. | MyFitnessPal, Revolut | Ist Eintrag dreißig messbar schneller als Eintrag eins? |
| A8 | Der Grund steht dabei. Was gesperrt, leer oder noch nicht möglich ist, sagt warum und was hilft. | Flighty, BULKR | Nennt jede „noch nicht“-Stelle die fehlende Grundlage? |
| A9 | Zahl plus Deutung plus Herkunft. Messwert und Schlussfolgerung bleiben getrennt; Fehlendes ist unbekannt, nicht null. | Apple Health, Oura, MacroFactor | Steht an jeder Zahl Einheit und Herkunft, und bleibt ein Tag ohne Eintrag „nicht erfasst“? |
| A10 | Geplantes und Tatsächliches sind getrennt. Ein Vorschlag oder Plan zählt nie, bevor der Nutzer ihn bestätigt. | N26 | Bleibt die Tagesbilanz gleich, wenn etwas nur geplant wird? |
| A11 | Tiefe in Schichten: erste Ebene für alle, zweite mit einem Tipp und einer Zweck-Zeile, dritte für Kenner. Jede Detailseite ist gleich gebaut. | Apple Health, MacroFactor | Hat jede Detailseite denselben Aufbau, und liegt nichts Wichtiges nur in der Tiefe? |
| A12 | Kaufzustand und eigene Daten sind getrennt. Nach Testende bleibt Lesen, Exportieren, Löschen. Bezahlseite und Systemdialog sagen dasselbe. | Apple, Revolut | Stimmen Preis, Zeitraum und Testzusage in App und Systemdialog überein? |

### 3a. Kaskaden-Prinzip (Vorgabe des Inhabers, 30.11.2026, Messlatte Nr. 41)

Viele Funktionen sind ein Verkaufsargument und werden nicht gestrichen, sondern geordnet wie in iOS: Ebene 1 für jeden Tag und sofort sichtbar, Ebene 2 benannte Bereiche mit Zweck-Zeile, Ebene 3 Feineinstellungen. Jede Funktion hat genau einen Stammplatz. Tiefe wird angekündigt, nicht versteckt, und die Einstellungen haben eine Suche. Voreinstellungen machen Ebene 3 für niemanden nötig. Weggelassen wird nur, was schadet, was Zahlen ohne Grundlage zeigt oder was ein Konto braucht (dann lokaler Ersatz).

## 4. Stufe B: Das System ist streng (Aussehen)

Startwerte, bewährt und für alle Apps gleich; Abweichung nur mit Grund (native Komponente, größte Schrift, optischer
Ausgleich). Geprüft wird Lesbarkeit und Gruppierung, nicht Regeltreue als Selbstzweck.

| Baustein | Vorgabe |
|---|---|
| Farbe | Neutrale Flächen tragen die App. **Eine** Akzentfarbe je App, nur für die Hauptaktion der Ansicht und den Markenmoment, vollflächig, ohne Verlauf und ohne Leuchten, mit mindestens 4,5:1 Kontrast zur Schrift. Daten bekommen eigene, gedämpfte Farben nur in Diagrammen. Gewöhnliche Werte sind nie in Akzentfarbe. |
| Schrift | Systemschrift, vier Rollen, alle wachsen mit der eingestellten Schriftgröße: Titel 34 fett, Kennzahl 32 halbfett, Inhalt 17 normal (betont: 17 halbfett für Abschnitte und Tasten), Zusatz 13 normal. Tabellarische Ziffern bei wechselnden Zahlen. Einheit kleiner und leiser als die Zahl, 4 Abstand. |
| Abstände | Außenrand und Kartenpolster 16; eng Verwandtes 8; Listenzeile 12 oben und unten; Abschnitte 24; gemeinsame linke Kante für Titel, Karten, Listen. Bei großer Schrift wächst die Zeile, nichts wird abgeschnitten. |
| Formen | Karten 16, Haupttasten 12, kleine Marken 8, durchgehend weiche Ecken. Haupttaste mindestens 50 hoch, jede Tippfläche mindestens 44 × 44. Keine Schatten auf Listen und Karten. |
| Listen | Gruppierte Liste statt Kartenstapel: Bild links, Name und Zusatz in der Mitte, Wert rechts; bei großer Schrift rutscht der Wert unter den Namen. |
| Symbole | Systemsymbole in einer Strichstärke und Größe; eigene Zeichen nur für das Leitmotiv und das App-Symbol. Kein Schmuck-Symbol. |
| Bilder | Das echte Foto des Nutzers ist der Anker: groß im Ergebnis, derselbe Ausschnitt klein in der Liste. Keine Stock-Bilder, kein Maskottchen, keine Filter. |
| Diagramme | Dünne Linien, zurückhaltende Achsen, Messgröße und Zeitraum direkt am Wert, Punkte für Messungen und Linie für den Trend benannt. Eine Messung ergibt einen Punkt, keinen Trend. Lücken bleiben sichtbar. |
| Menüleiste | Vier Ziele gleich groß, aktives Ziel durch gefülltes Symbol und dunkle Schrift. Die Kamera bleibt als ruhige Taste in der Mitte (vollflächig, ohne Leuchten), klar als Aktion und nicht als fünfter Ort gestaltet. |
| Dunkel und groß | Dunkle Darstellung und größte Schrift sind eigene, geprüfte Fassungen jeder Kernansicht. |

## 5. Stufe C: Der Feinschliff (organisch)

| Bereich | Vorgabe |
|---|---|
| Reaktion | Jeder Tipp zeigt sofort einen Druckzustand (Ziel: höchstens 0,1 Sekunde, gemessen am ältesten unterstützten iPhone), unabhängig von Netz und Auswertung. Drei Zeiten werden getrennt gemessen: Druckreaktion, erste bedienbare Ansicht, fertige Auswertung. |
| Warten | Dauert die Auswertung länger als etwa 0,4 Sekunden, bleibt das eigene Foto stehen, darunter in Worten, was geschieht. Platzhalter haben die Form des Ergebnisses; nichts springt. Keine künstliche Wartezeit, keine Scan-Effekte. |
| Bewegung | Zwei Fragen rechtfertigen Bewegung: Woher kommt das Objekt? Was hat sich geändert? Loslassen 0,12 Sekunden, Auswahl und Wertwechsel 0,18, eigener räumlicher Übergang 0,28 ohne Nachfedern. Blättern und Blätter des Systems bleiben unverändert. Bei „Bewegung reduzieren“ nur kurze Überblendung. |
| Signatur-Moment | Genau einer je App, im Kernablauf (siehe 6). Dafür wird der Aufwand gesammelt statt über viele kleine Effekte verteilt. |
| Haptik | Bedeutung statt Stärke: Auswahl-Rückmeldung nur bei Wertwechsel eigener Regler, einmal „Erfolg“ beim bestätigten Eintrag, einmal „Fehler“ nur mit Text. Nichts bei Reiterwechsel, Laden oder erreichten Körperwerten. |
| Ton | Sachlich, ruhig, nicht wertend, Du-Form, gleiche Wörter für gleiche Dinge (Wörterliste je App), keine Ausrufezeichen. „Ins Tagebuch eingetragen“ statt „Geschafft“. Bei jeder Schätzung: Was sehe ich, was wird gespeichert, was ist unsicher. |
| Erster Start | Erst der Nutzen, dann die Fragen: Ein erstes Ergebnis ist ohne vollständigen Plan möglich. Berechtigungen erst beim Auslöser. Vor dem Kauf ist der Gegenwert gezeigt und der Preis danach genannt. |
| Leer, Laden, Fehler | Jeder Zustand ist gestaltet und nennt den einen passenden Schritt. Jeder leere Bildschirm hat genau eine Haupthandlung, die zur Aufgabe passt („kein Gewicht“ führt zum Wiegen oder Nachtragen, „kein Rezept“ zu Filter ändern oder eigenem Gericht), nicht alle zur Kamera (berichtigt nach dem BULKR-Video, 30.11.). |
| Zeit | Tag 1 endet mit einem gültigen Abschluss. Woche 1 hat einen Moment, in dem die App mehr weiß (erster Abgleich); bis dahin sagt sie, was fehlt. Monat 3: Die Historie beantwortet Fragen (von der Woche zu ihren Einträgen und zurück). Pausen sind neutral. |
| Außerhalb der App | Widget, Kurzbefehl und Mitteilung in derselben Handschrift, wenn ein wiederkehrender Nutzen da ist; frei wählbar, nie mahnend. |
| Store | Die ersten drei Bilder zeigen den echten Kernablauf mit den Worten der App, lesbar in Vorschaugröße, ohne Genauigkeitsversprechen. App-Symbol schlicht, aus dem Leitmotiv. |

### 5a. Bewegungsregeln aus den dichten Bildfolgen (30.11., zehn Übergänge im MacroFactor-Video, 8 Bilder je Sekunde)

Quelle: `docs/qualitaet/gegenlesen/video-bewegung-macrofactor-1.md`. Die Zeiten sind Zielwerte für eigene Bewegungen; Seitenwechsel, Blätter und Tastatur des Systems werden nicht mit eigenen Zeitgebern nachgebaut.

**Grundsatz:** Ein Ortswechsel bewegt die Seite. Eine vorübergehende Aufgabe legt eine Fläche darüber. Eine Wertänderung bleibt am Ort. Die Wirkung entsteht durch Vorhersagbarkeit und durch das, was nicht bewegt wird.

| Nr. | Regel | Prüfung |
|---|---|---|
| B-1 | Druckzustand genau am berührten Element, ohne Verzögerung, ohne Verschiebung; der Wechsel wartet nicht auf den Effekt. | Tippen, dann drücken und herausziehen: Nur das berührte Element reagiert, beim Abbruch geschieht nichts. |
| B-2 | Weiter und Detail kommen von rechts, zurück geht nach rechts, mit dem Seitenstapel des Systems. | Vor, zurück und abgebrochener Randwisch: Quelle, Auswahl und Blätterstand bleiben. |
| B-3 | Unten steht immer genau eine Hauptaktion an fester Stelle. Wechselt „Weiter“ zu „Fertig“, wechselt nur die Beschriftung im selben Schritt. | Zeitlupe und größte Schrift: nie zwei Hauptaktionen sichtbar. |
| B-4 | Zahlen stehen sofort. Nur Ring oder Balken läuft auf seiner Spur zum Wert (etwa 0,75 Sekunden) und setzt bei einer weiteren Änderung am sichtbaren Stand an. | Zwei Werte schnell nacheinander: Zahl sofort richtig, Bogen springt nicht auf null, nichts verschiebt sich. |
| B-5 | Auswahl und Kurzbefehle kommen als Blatt von unten; die Liste dahinter bewegt sich nicht. | Dieselbe Zeile vorher und nachher an derselben Stelle. |
| B-6 | Auswahlzeichen und angezeigter Wert stammen aus demselben Zustand. Das Blatt nennt im Titel, was bearbeitet wird. | Kein Bild zeigt neuen Wert mit altem Auswahlzeichen. |
| B-7 | Öffnet eine Suche mit Schreibfokus, bewegt sich nur die Tastatur. Das Feld steht fest im Kopf, der Zusammenhang (zum Beispiel die Uhrzeit) ist übernommen. | Sofort tippen: erstes Zeichen bleibt erhalten, Feldhöhe bleibt gleich. |
| B-8 | Verlustwarnung liegt vollständig über der Tastatur. Nach „Verlassen“ schließt erst die Warnung, dann beginnt der Rückweg. | Mit offener Tastatur abbrechen und bestätigen: beide Knöpfe frei, kein Dialogrest über der nächsten Seite. |
| B-9 | Nur ein wirklich gespeicherter Eintrag bekommt eine Bestätigung („Skyr · 11:00 hinzugefügt“), ohne Verschiebung, etwa 1,8 Sekunden. Bloßes Zurückgehen bestätigt nichts. | Hinzufügen, Zurück und Speicherfehler getrennt: genau ein Eintrag, genau eine Bestätigung, mit VoiceOver hörbar. |
| B-10 | Kamera, Scanner und Assistent zeigen ab dem ersten Bild Kopf, Schließen und ehrlichen Stand. Kein schwarzes oder weißes Zwischenbild, kein vorgetäuschtes Kamerabild. | Kamera verweigern, Antwort verzögern: Ziel und Ausweg bleiben durchgehend sichtbar. |

**Nur am Gerät prüfbar:** Zeit von der Berührung bis zur ersten Reaktion (Zeitlupenaufnahme von Finger und Bildschirm), ausgelassene Bilder auf einem Gerät mit 60 Hertz und einem mit 120 Hertz, Haptik. Die entscheidende Prüfung bleibt: Ist jede Antwort („Für welche Uhrzeit?“, „Wurde es hinzugefügt?“, „Was geht verloren?“) auch ohne die Bewegung eindeutig.

## 6. Was „atemberaubend“ macht

Beide Analysen kommen zum selben Schluss: Atemberaubend ist, wenn **eine sonst mühsame Information in einem Augenblick
klar wird**, an einem einzigen, sehr gut gemachten Moment. Fünf Mittel:

1. **Ein wiedererkennbares Ergebnis-Objekt**, das durch die ganze App wandert (Apple-Ringe, Strava-Karte).
2. **Daten als Bild**, das man gern ansieht und das Lücken ehrlich zeigt.
3. **Bewegung, die einen Ortswechsel erklärt.**
4. **Das eigene Material des Nutzers** statt Illustration.
5. **Ein präziser Satz im richtigen Zustand** („Für einen Vergleich fehlt noch eine Wägung“).

**Signatur-Moment GainPlate: das Teller-Etikett.** Nach der Auswertung bleibt der fotografierte Teller groß sichtbar.
Daneben steht ein ruhiges Etikett: „Geschätzt“, was fürs Tagebuch gezählt wird, die Spanne, der Grund der Unsicherheit,
„Portion ändern“. Beim Speichern wandert genau dieses Objekt an seinen Platz im Tagebuch, und der Tagesstand wächst um
diesen Anteil. Dasselbe Etikett ist die Zeile in jeder Liste. Zweiter Moment für später: „Wie gestern gegessen“ mit der
eigenen korrigierten Portion.

## 7. Verbotsliste (wirkt billig oder unreif)

Mehr als eine Schmuckfarbe; Verläufe, Leuchten, Schatten als Dekoration; Akzentfarbe an gewöhnlichen Werten; Emoji als
Symbole; Maskottchen, Konfetti, Scan-Strahlen; gemischte Symbolstile; Kartenstapel statt Listen; Großbuchstaben als
Schmuck; Ausrufezeichen; springende Layouts; technische Fehlermeldungen; abgeschnittene Wörter und umbrochene
Tastentexte; Zahlen ohne Einheit oder Bezug; Abkürzungen, die Vorwissen verlangen; Serien, Abzeichen und Gratis-Zähler
im Tagesstand; eine Taste, die einen Vorschlag als gegessen bucht; Druck oder künstliche Fristen auf der Bezahlseite;
erfundene Belege jeder Art.

## 8. Abnahme: 30 Fragen, jede mit Ja oder Nein

**Kernablauf**
1. Beantwortet der Startbildschirm seine Frage ohne Scrollen?
2. Ist die Kernhandlung von jedem Hauptbildschirm einen Tipp entfernt und die einzige farbige Taste dort?
3. Sind es vom Foto bis zum gespeicherten Eintrag ohne Korrektur höchstens drei Handlungen?
4. Kann man vor dem Speichern den gezählten Wert nennen?
5. Erscheint nach dem Speichern genau dieser Eintrag an seinem Ort, mit „Rückgängig“?
6. Erzeugt ein Doppeltipp genau einen Eintrag, und ist er nach Neustart genau einmal da?
7. Wirken Korrektur und Löschen in Tag, Woche und Widget gleich?
8. Bleibt bei Netzfehler, Abbruch und Hintergrund der Entwurf erhalten?
9. Bleibt bei verweigerter Kamera ein anderer Weg erreichbar?
10. Lässt sich eine frühere Mahlzeit mit einem Tipp übernehmen und anpassen?
11. Nennt jede „noch nicht“-Stelle den Grund und den nächsten Schritt?
12. Bleibt ein Tag ohne Eintrag „nicht erfasst“ und eine einzelne Messung ein Punkt ohne Trend?
13. Zählt nichts Geplantes oder Vorgeschlagenes ohne Bestätigung?

**System**
14. Hat jede Ansicht höchstens eine vollflächige Akzent-Taste und keinen Verlauf, kein Leuchten?
15. Liegen alle Texte in den vier Rollen, mit Einheit an jeder Zahl?
16. Liegen Titel, Karten und Listen an einer gemeinsamen Kante mit den Abständen 16, 8, 12, 24?
17. Gibt es höchstens drei Eckenradien und keine Schatten auf Listen?
18. Sind Zustände im Graustufenbild unterscheidbar?
19. Erkennt man denselben Teller von Ergebnis zu Liste am gleichen Bildausschnitt?
20. Trägt jedes Diagramm Messgröße und Zeitraum am Wert, mit sichtbaren Lücken?

**Feinschliff**
21. Liegt die Druckreaktion am ältesten unterstützten iPhone bei höchstens 0,1 Sekunde?
22. Bleibt das Foto bei langer Auswertung stehen, ohne dass etwas springt?
23. Gibt es genau einen Signatur-Moment, und funktioniert er auch im Fehlerfall?
24. Entfallen bei „Bewegung reduzieren“ alle räumlichen Übergänge?
25. Sind leer, Laden, Fehler und ohne Netz je Kernansicht gestaltet und belegt?
26. Sind bei größter Schrift alle Hauptaktionen lesbar und erreichbar, und ist der Kernablauf mit VoiceOver bedienbar?
27. Erreichen Texte hell und dunkel mindestens 4,5:1 Kontrast und alle Tippflächen 44 × 44?
28. Ist beim ersten Start ein Ergebnis ohne vollständigen Plan möglich, und kommt die Kamera-Frage erst beim Auslöser?
29. Zeigt die Bezahlseite Preis, Zeitraum, erste Abbuchung und was ohne Abo bleibt, deckungsgleich mit dem Systemdialog?
30. Zeigen die ersten drei Store-Bilder den echten Kernablauf mit den Worten der App?

Bestanden ist der Leitfaden für eine App mit 30 Ja. Unter 26 Ja gilt Nr. 39 als „nicht erfüllt“, von 26 bis 29 als
„teilweise“. Die Fragen 4, 6, 7, 8 und 29 sind Sperrpunkte.

## 9. Ersatz für große Nutzertests (Rangfolge)

1. **Aufgaben-Durchlauf auf frischer Installation** durch jemanden, der den Bildschirm nicht gebaut hat: „Trag dieses
   Essen ein, ändere die Portion, finde es später wieder.“
2. **Zustands- und Unterbrechungsliste:** derselbe Eintrag bei verweigerter Kamera, Fehler, App-Wechsel, Doppeltipp,
   Neustart; dazu die Kauf-Fälle (testberechtigt, nicht berechtigt, abgelaufen, wiederhergestellt).
3. **Zeitreise:** die App mit vorbereiteten Tagebüchern öffnen (leer, ein Tag, lückenhafte Woche, drei Monate).
4. **Größte Schrift, VoiceOver, Bewegung reduzieren.**
5. **Dieselbe Aufgabe im Vergleich** mit zwei Marktführern: Wo muss man sich etwas merken oder neu eingeben?
6. **Fünf-Sekunden-Prüfung** je Kernansicht durch einen Fremden: Was weißt du jetzt, was ist unsicher, was kannst du ändern?
7. **Der Inhaber am iPhone** nach jeder Runde. Ein einziger fremder Tester wird dafür eingesetzt, das Ergebnis in
   eigenen Worten erklären zu lassen.

## 10. Wo wir dem zweiten Modell nicht folgen

- **Kamera aus der Menüleiste nehmen:** nein. Das Foto ist der Kern; das ist eine eigene Entscheidung von GainPlate
  (BULKR hat keine mittlere Kamerataste, sondern eine feste Suchleiste mit Strichcode; berichtigt am 30.11.). Übernommen wird die Kritik am Leuchten und an der doppelten Markierung.
- **Hochwertige Anmutung sei kein Ziel:** Das zweite Modell prüft lieber, ob ein Neuling den Kernablauf schafft. Beides
  gilt. Die Anmutung ist ausdrücklicher Auftrag des Inhabers und bleibt mit Stufe B und C Pflicht.
- **Wochenplan, Rezepte, Abzeichen streichen:** bleiben auf Wunsch des Inhabers, in der zweiten Ebene, nie im
  Tagesstand; Abzeichen abschaltbar und im Schutzfall aus.
- **Fragebogen erst nach dem ersten Nutzen:** für GainPlate nur teilweise. Alter und Schutzfragen kommen aus
  Schutzgründen zuerst; Ziel und Trainingstage dürfen nach dem ersten Ergebnis folgen.
- **Tagebuchwert groß, Spanne klein:** teilweise. Der gezählte Wert steht zuerst, die Spanne unmittelbar darunter im
  selben Block und gut lesbar; eine Schätzung darf nie wie eine Messung aussehen (Messlatte Nr. 38).

## 11. GainPlate Etappe 2: Reihenfolge

1. **Kernablauf lückenlos** (Stufe A): Heute mit „Mahlzeit fotografieren“ als einziger Akzent-Taste und der Idee als
   Angebot darunter; Ergebnis als Teller-Etikett; „Ins Tagebuch eintragen“ mit sichtbarem Eintrag und „Rückgängig“;
   Entwurf bei Fehler; gegessener Anteil; Wiederholen.
2. **System** (Stufe B) im Kern festlegen und auf Heute, Ergebnis, Tagebuch, Fortschritt anwenden: eine Akzentfarbe ohne
   Verlauf, vier Textrollen, Raster, gruppierte Listen, ruhige Menüleiste, Orange aus Eiweißwerten und Schmuck entfernen.
3. **Die zwölf Einzeländerungen** des zweiten Modells an den gezeigten Bildschirmen (`leitfaden-premium-1.md`, Teil E),
   mit den Abweichungen aus Abschnitt 10; darunter Wochentage „Mo · Di · Mi“, „Trainingszuschlag“ mit beiden Werten,
   Gewicht mit Bezugsgröße und Zeitraum, Rezeptfilter als „Mahlzeit“ und „Filter“.
4. **Feinschliff** (Stufe C) im Kernablauf: Reaktion, Warten mit eigenem Foto, der eine Übergang, Haptik, Ton.
5. **Rand-Zustände, erster Start, zweite Ebene** in Schichten mit Zweck-Zeilen.
6. **Abnahme** nach Abschnitt 8 und 9, dann Store-Bilder.
