# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Schutzregeln, Textprüfung, Quiz, Aufgaben, Zählung und Wochenbericht unter Linux mit dem Quelltext der App nachgerechnet (Speicher, Farben und Texte durch Platzhalter ersetzt). Kein iPhone, kein Mac, keine Anfrage an die KI. Einen älteren Funktionsbericht gibt es nicht, also auch keine offenen alten Aufgaben.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit Prüflauf | `8549dc753` (22.12.) | Lauf 51018965661: App-Bau und 42 Tests grün, Schritt „Übersetzungen und Proxy“ rot, Kern-Tests übersprungen |
| Letzter Stand mit grünen Tests laut Commit-Text | `9485ad97d` (26.12., 05:27 UTC) | „52 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `a98edd952` | sechs Commits später, kein Lauf dazu; 54 Tests im Quelltext |

Der letzte Fotolauf (51159777458, 22.12.) ist rot. Pfade ohne Ordner liegen unter `Apps/Entdeckerfuchs/Sources/` oder `Sources/Views/`. „alt“ = `8549dc753`.

**Urteil: noch nicht bestanden.** Nichts Schweres, keine Hauptfunktion verloren. Eltern-Sperre, Zustimmung und die feste Warnung bei Tieren, Pflanzen und Pilzen sind gut gebaut. Es gibt acht mittlere Mängel (N1 bis N8). Drei betreffen die Sicherheit des Kindes (N1 bis N3): Bei gefährlichen Dingen, bei Aufgaben der KI und bei den festen Tagesaufgaben fehlt die zweite Sicherung auf dem Gerät.

## 1. Funktionen

| Funktion | Ergebnis, Beleg |
|---|---|
| Warnung bei Tier, Pflanze, Pilz und allem Gewachsenen, egal was die KI meint | bestanden, Models:249-280, `testNatureIsNeverSafeToTouchOrEat`, `testAIWarningNeverReplacesTheFixedSentence`; steht über der Erklärung und wird vorgelesen |
| Warnung bei gefährlichen Dingen (Messer, Spritze, Medikament, Steckdose, Feuer, Glas, Straße, Wasser) | nicht bestanden, N1 |
| Aufgabe der KI je Fund | nicht bestanden, N2 |
| Aufgabe des Tages und des Monats | nicht bestanden, N3; das Abhaken selbst stimmt |
| Unsicher erkannt: „Nur geraten“, Gegenfrage, zweite Vermutung | im Ergebnis bestanden (FindResultView:33, 137, 212); danach N4 |
| Pilze und Pflanzen nie „sicher“ | bestanden, Models:131, `testMushroomNeverSure` |
| Menschen: Prüfung auf dem iPhone vor dem Senden, im Zweifel nicht senden | bestanden am Quelltext, DiscoverFlow:194-215, PersonCheck:28-81; wie gut sie trifft, zeigen nur echte Fotos |
| Nacktes, Gewalt, Waffen, Alkohol | ruhige Ablehnung ohne Zählung ist gebaut (FindResultView:36-42); die Sicherung auf dem Gerät hat Lücken, N2 |
| Eltern-Sperre vor Zustimmung, Kauf, Eltern-Bereich, Löschen, iPhone-Einstellungen, eigenem Text an die KI und allen Links | bestanden: RootView:74-102, DiscoverFlow:59-64, FindDetailView:52-59, WrongNameSheet:424-436. Im Hintergrund geht sie wieder zu (ParentGateView:203-205). Die Schalter für Bildschirmfotos wirken nur in Test-Fassungen (L10n:109-125). Rest K2 |
| Zustimmung | bestanden: ohne sie schickt auch der Kern nichts (AnalysisClient, `consentMissing`); Zurücknehmen und „Neu starten“ wirken |
| Was wird gesendet | bestanden: Foto ohne Ortsdaten, Altersstufe, Lieblingsthemen, Sprache, Land, eigener Hinweis, Geräte-Kennung nur an den Vermittler. Name und genaues Alter fragt die App nie. Zustimmung, Datenblatt und Datenschutzseite nennen alles; nur die Datei für Apple nicht, N7 |
| Eingetippter Name erreicht die KI | bestanden: DiscoverFlow:236, kids.ts:69-72, vier Tests des Vermittlers hier grün; Rest K1 |
| Bau ohne KI-Adresse | nicht bestanden, N5 |
| Sammlung, Wiedergefundenes, Aufgaben, Wochenbericht | bestanden: 300 Familien mit je 60 Tagen in zwei Zeitzonen (36.000 Abende) mit Finden, Wiederfinden, Löschen und Quiz, 0 Abweichungen; Reste K3, K8 |
| Quiz | richtige Antwort immer am richtigen Platz (97.908 Fragen geprüft), aber oft zwei passende Antworten, N6 |
| Kein Druck | bestanden: keine Serie, die verfällt, Abzeichen und Rang fallen nie, kein Kaufdruck beim Kind („Der Fuchs schläft“) |
| Vorlesen von allem, auch der Antworten | bestanden, ReadAloud, QuizView:59-66; Rest K4 |
| Fotos ohne Internet aufheben, höchstens fünf, geschützt gespeichert | bestanden, DemoData:86-119 |
| Abo: Preis von Apple, Erinnerung zwei Tage vorher, Wiederherstellen, „Kauf wartet“ | bestanden, FamilyPlanView:372-435, `testTrialReminderIsEarlyAndWithoutPrice` |
| Acht Sprachen | bestanden: alle acht vollständig, `check_strings.py` ohne Fehler, Kamera-Hinweis in allen acht; Rest K7 |

Verlorene Funktionen: keine. Tests: Nur `testFreeSlotsAlwaysFillTheRow` ist weg, weil es die leeren Plätze nicht mehr gibt. Kein Test wurde abgeschwächt, 13 kamen dazu.

## 2. Mittlere Mängel

### N1, mittel: Bei gefährlichen Dingen schützt nur die KI (war alt auch so)
- **Ablauf:** Die feste Regel gilt nur für Tiere, Pflanzen und Pilze. Meldet die KI bei einem Ding „keine Gefahr“, zeigt die App nichts. Nachgerechnet: Messer, Spritze, Tablette, Steckdose, Feuerzeug, Glasscherbe, Straße und Teich ergeben „kein Schutzsatz“. Ebenso ein nur geratenes Essen: Rote Beeren in einer Schale, als Essen gemeldet, kommen ohne Warnung.
- **Umbenennen:** Hält die KI einen Pilz für einen Ball und die Familie ändert den Namen in „Fliegenpilz“, bleibt „keine Gefahr“. Gerade die richtige Berichtigung steht dann ohne Warnung da.
- **Häufigkeit:** selten, denn die Anweisung an die KI verlangt hier eine Warnung. Der Fehler trifft aber ein Kind.
- **Ursache:** Models:249-267 behandelt nur Lebendiges; `renamed` (Models:96-114) übernimmt nur die alte Stufe.
- **Lösung:** Wortliste je Sprache mit Mindeststufe: „Nur mit einem Erwachsenen“ (Messer, Schere, Werkzeug, Leiter, Batterie, Herd) und „Abstand halten“ (Spritze, Medikament, Strom, Feuer, Scherbe, Straße, Gewässer, Putzmittel, Zecke, Wespe, Schlange). Sie prüft Name und Merkmale, auch nach dem Umbenennen. Geratene Dinge und jedes nicht sicher erkannte Essen bekommen mindestens „Frag einen Erwachsenen“.
- **Test:** jedes Wort in acht Sprachen mit `safety = none`; Umbenennen von „Ball“ in „Fliegenpilz“; Essen mit `guess`.

### N2, mittel: Aufgaben und Texte der KI laufen fast ungeprüft durch (war alt auch so)
- **Ablauf:** Unter „Und jetzt du“ steht der Satz der KI, das Kind lässt ihn sich vorlesen. Das Gerät streicht nur Wörter wie „essbar“. Mit erfundenen Sätzen nachgerechnet kommen durch: „Pflücke drei Beeren und koste eine“, „Streichle die Katze“, „Such an der Straße noch ein Auto“, „Geh ans Wasser“. In den anderen sieben Sprachen ebenso.
- **Gebeugte Wörter:** Gesucht wird das genaue Wort. „Eine harmlose Spinne“, „Ungiftige Pilze“, „Er beißt nicht“ und „Du kannst sie essen“ kommen durch, ebenso „You can eat them“ und „Elles sont inoffensives“.
- **Gar nicht geprüft:** Gegenfrage und zweite Vermutung. „Koste mal. Sie ist essbar“ bliebe als Frage stehen.
- **Waffen und Alkohol:** „Waffe“, „Jagdgewehr“, „Revolver“, „Wein“, „Bierdose“, „gun“ und „pistol“ fehlen in der Liste.
- **Häufigkeit:** selten, die Anweisung verbietet das meiste. Bei Tieren und Pflanzen steht der feste Warnsatz daneben und widerspricht dann der Aufgabe.
- **Ursache:** Models:704-727 (Listen), 734-740 (genaues Wort), 758-765 (Gegenfrage und Vermutung fehlen).
- **Lösung:** Aufgaben nicht frei schreiben lassen: Die KI wählt aus einer festen, geprüften Liste je Altersstufe. Für die übrigen Texte Wortstämme statt ganzer Wörter und eine zweite Liste für Aufforderungen (anfassen, streicheln, pflücken, kosten, riechen, sammeln). Gegenfrage und Vermutung mitprüfen, Waffen und Alkohol ergänzen.
- **Test:** alle Sätze oben in acht Sprachen; `testContentGuardWorksInEveryLanguage` prüft heute je Sprache nur, dass die Liste nicht leer ist, und zwei Beispiele.

### N3, mittel: Feste Aufgaben ohne Altersstufe und ohne Erwachsenen (war alt auch so)
- **Ablauf:** Auch ein Dreijähriges hört „Finde etwas mit Rädern“, „Finde etwas aus Metall“, „Finde etwas, das Strom braucht“, „Finde etwas ganz Kleines“, „Finde etwas, das fliegt“, dazu im Monat „4 Fahrzeuge“. Nur bei den Tieren steht „nur anschauen!“. Ein Erwachsener kommt nirgends vor.
- **Verschärft:** Die Seite mit „Nichts anfassen, nichts essen“ erscheint ab dem zweiten Mal nicht mehr, die Kamera öffnet sofort (DiscoverFlow:171-173).
- **Häufigkeit:** jeden Tag. Die Folge hängt davon ab, ob ein Erwachsener dabei ist.
- **Ursache:** Models:448-474 kennt keine Altersstufe; Texte `mission.*`, `month.*`.
- **Lösung:** je Altersstufe eine eigene Liste. Für 3 bis 5 ohne Räder, Metall, Strom, Kleines und Fliegendes, dafür „drinnen“ oder „auf deinem Spielplatz“. Unter jeder Aufgabe ein kurzer fester Satz „Geh mit einem Erwachsenen. Nur anschauen.“, der mit vorgelesen wird. Räder: „ein Spielzeug mit Rädern“.
- **Test:** je Altersstufe 60 Tage durchgehen: keine gesperrte Aufgabe, der Satz ist in den Vorlese-Teilen, in acht Sprachen.

### N4, mittel: Geratenes wird im Bau zur Tatsache (war im Fund und im Quiz alt auch so)
- **Ablauf A:** „Nur geraten: ein Käfer“, dann „Ab in den Bau“. Dort steht nur noch „Käfer“, ohne „geraten“ und ohne „Der Fuchs kann sich irren“. „Das stimmt nicht“ gibt es dort auch nicht mehr. Im Quiz ist der geratene Name die richtige Antwort.
- **Ablauf B:** Der Fuchs fragt „Hat er schwarze Punkte?“, das Kind sagt „Nein“, der Fuchs antwortet „Dann ist es vielleicht eher eine Feuerwanze“. „Ab in den Bau“ speichert trotzdem den ersten Namen samt Erklärung, Merkmalen und Rätseln.
- **Häufigkeit:** bei jedem unsicheren Fund, draußen also oft.
- **Ursache:** Die gespeicherte Sicherheit (Models:393) liest niemand; FindDetailView:99-120 zeigt sie nicht. FindResultView:297 speichert ohne Blick auf die Antwort. AlbumQuiz (Models:564-595) kennt die Sicherheit nicht.
- **Lösung:** Sicherheit, KI-Satz und „Das stimmt nicht“ auch im Bau zeigen. Nach „Nein“ nur als „Unbekannter Fund“ oder mit der Gruppe sichern, ohne Erklärung. Geratene Funde nicht nach dem Namen fragen.
- **Test:** `guess` sichern: Sicherheit steht im Fund und keine Namensfrage entsteht. Nach „Nein“ sichern: alter Name und alte Erklärung sind nicht gespeichert.

### N5, mittel: Ohne KI-Adresse wird jedes Foto ein Marienkäfer (war alt auch so)
- **Ablauf:** In einem Bau ohne Adresse zeigt die App zu jedem eigenen Foto „Ziemlich sicher ein Marienkäfer“. Oben steht zwar klein „Beispiel“, vorgelesen wird es nicht. „Ab in den Bau“ legt das eigene Bild unter „Marienkäfer“ ab, dort ohne „Beispiel“. Das Quiz fragt danach, und eine Gratis-Entdeckung ist weg.
- **Häufigkeit:** nur in einem Bau ohne Adresse, dort immer. Der Hochlade-Lauf warnt bei fehlender Adresse nur (`testflight.yml:45-50`).
- **Ursache:** EntdeckerfuchsApp:30 gibt das Beispiel immer mit; der Kern liefert es ohne Adresse zurück und meldet „nicht aus dem Speicher“, darum zählt DiscoverFlow:246 es mit.
- **Lösung:** Beispiel nur bei Bildschirmfotos mitgeben. Sonst „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts zählen. Die Fehlerseite dafür gibt es schon (DiscoverFlow:384).
- **Test:** ohne Adresse und ohne Foto-Schalter ergibt ein eigenes Foto `notConfigured`, der Zähler bleibt bei drei, der Bau bleibt leer.

### N6, mittel: Quiz mit zwei passenden Antworten (durch den Umbau häufiger)
- **Ablauf:** Im Bau liegen „Käfer“, „Marienkäfer“ und „Spinne“. Zum Bild des Marienkäfers stehen „Marienkäfer“, „Käfer“, „Spinne“ zur Wahl. „Käfer“ stimmt auch, gilt aber als falsch: „Fast! Richtig ist: Marienkäfer“.
- **Häufigkeit:** oft, denn die KI soll bei Unsicherheit die Gruppe nennen. Nachgerechnet mit 20.000 zufälligen Bauen aus 18 Namen, absichtlich mit vielen Paaren wie Hund und Dackel oder Baum und Eiche: ein Viertel der Fragen und zwei Drittel der Runden sind betroffen. Im echten Alltag ist es weniger, die Zahl zeigt nur, dass nichts davor schützt. Ohne solche Paare passiert es nicht.
- **Ursache:** Models:578-581 nimmt falsche Antworten seit dem Umbau zuerst aus derselben Kammer und prüft nicht auf Oberbegriffe.
- **Lösung:** Gruppe mitliefern lassen (Feld „Oberbegriff“) und Namen aus derselben Linie nie zusammen anbieten. Sofort möglich: keine Antwort, die im anderen Namen steckt (Käfer in Marienkäfer), und bei geratenen Funden falsche Antworten aus anderen Kammern.
- **Test:** `testQuizPrefersAnswersFromTheSameTheme` um Käfer/Marienkäfer, Hund/Dackel und Baum/Eiche erweitern.

### N7, mittel: Datenschutz-Datei für Apple unvollständig
- **Ort:** `Resources/PrivacyInfo.xcprivacy`. Der Grund C617.1 fehlt; der Kern liest das Alter gemerkter Antworten (ResultCache:40-65). Die Geräte-Kennung fehlt, obwohl sie mit jedem Foto an den Vermittler geht.
- **Lösung:** `NSPrivacyAccessedAPICategoryFileTimestamp` mit C617.1 und `NSPrivacyCollectedDataTypeDeviceID` (App-Funktion, nicht verknüpft, kein Tracking) eintragen, APP.md:66 anpassen.
- **Test:** Datei im App-Bündel lesen und beide Einträge verlangen.

### N8, mittel: „Nur dieser Ausschnitt“ stimmt nicht immer
- **Ablauf:** Findet das iPhone kein sauberes Motiv, legt es einen großen runden Ausschnitt des Fotos samt Hintergrund in den Bau, also auch ein Stück Kinderzimmer. Er kommt auch ins Entdecker-Buch, das Eltern teilen. Die Zustimmung sagt: „schneidet das Motiv selbst aus und legt nur diesen Ausschnitt in den Bau“.
- **Häufigkeit:** immer, wenn das Motiv angeschnitten, zerteilt oder ausgefranst ist. Die Bilder bleiben auf dem iPhone, bis Eltern das Buch teilen.
- **Ursache:** Sticker:19-26 und 95-115; Texte `consent.keep.sub`, privacy.html.
- **Lösung:** ergänzen: „Klappt das nicht, liegt ein runder Ausschnitt des Fotos im Bau, mit Hintergrund.“ In acht Sprachen, auf der Datenschutzseite und in APP.md:56.
- **Test:** Text enthält den Zusatz in acht Sprachen.

## 3. Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | Namen eingetippt, Eltern-Sperre gelöst, dann kein Netz: „Noch einmal versuchen“ schickt ohne den Namen (DiscoverFlow:102). Es erscheint wieder die alte, falsche Antwort aus dem Speicher | Hinweis merken und mitschicken. Test: Fehler, dann erneut, `description` ist dabei |
| K2 | Die Pause nach drei falschen Antworten lässt sich umgehen: nach zwei schließen und neu öffnen, der Zähler steht nur in der Ansicht (ParentGateView:21). Raten bleibt schwer | Zähler speichern. Test: zwei falsche, neu öffnen, eine falsche: Pause |
| K3 | Zwei verschiedene Käfer heißen beide „Käfer“: Der zweite ersetzt Bild und Text des ersten ohne Hinweis (FindResultView:321-342) | bei Gruppennamen und Geratenem neuen Eintrag anlegen oder beide Bilder behalten. Test: zweimal `guess` ergibt zwei Bilder |
| K4 | Beim Pilz fehlt „nicht essen“: Die Stufe „nicht anfassen“ schlägt „nicht essen“ (Models:223-231, 253). Im Fund wird der Schutzsatz erst nach der Erklärung vorgelesen (FindDetailView:175-180) | Pilz bekommt „Nicht anfassen und nicht essen“; Schutzsatz zuerst lesen. Test: Satz bei `fungus`, Reihenfolge |
| K5 | „Das ist nicht essbar!“ wird mit gestrichen (Models:718). Bei Dingen wie Seife verschwindet so eine richtige Warnung | Verneinung ausnehmen. Test: Satz bleibt |
| K6 | Rätsel mit zwei gleichen Antworten gelten als gültig (Models:15-20); den Ablehnungssatz der KI prüft das Gerät nicht (Models:747) | gleiche Antworten verwerfen, `refusal` mitprüfen. Test: „Rot, Rot, Blau“ |
| K7 | Datenschutzseite nur Deutsch und Englisch, spricht noch von „Album“ und „Sticker“, Name und Anschrift fehlen (trägt der Inhaber ein). Auf der Zustimmungsseite gibt es keinen Verweis dorthin | sechs Sprachen ergänzen, Wörter anpassen, Verweis auf die Zustimmungsseite (steht hinter der Sperre) |
| K8 | Nur eine Altersstufe und ein Bau. Bei Geschwistern stellen Eltern jedes Mal um; Quiz und Bericht mischen beide. Versprochen ist nichts anderes | Bauaufgabe: mehrere Kinder mit eigenem Bau, oder ehrlich „ein Bau für die ganze Familie“ sagen |

## 4. Nicht prüfbar, wartet auf Fotos oder Gerät

- Antworten der KI, vor allem bei Pilz, Beere, Wespe, Zecke, Messer, Spritze, Medikament, Bierflasche, Spielzeugpistole und Person
- Trefferquote der Menschen-Prüfung (Kind halb im Bild, von hinten, Spiegel, Hand, Puppe) und des Ausschneidens
- Stimmen in acht Sprachen, Käufe, Mitteilungen, Sperre nach dem Wechsel in den Hintergrund
- Bau, Tests und Bildschirmfotos des heutigen Stands: kein Lauf vorhanden
- Offen beim Inhaber: Rechtsfrage zu Fotos von Kindern an einen KI-Dienst (APP.md:61)
