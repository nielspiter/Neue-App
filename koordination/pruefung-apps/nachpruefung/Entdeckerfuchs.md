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

# 28.12., Funktion nach Lauf 1

Derselbe Prüfer, nichts gebaut. Nur Funktion. Geprüft: `01e43259eb165d32f4c8bf8893f823e62b876ede` gegen `a98edd95291cbc61b3d9b7f8c7ba9d3bbbed32f2`. Warnliste, Satz-Sperre, Aufgaben und Quiz unter Linux mit dem Quelltext der App nachgerechnet, Ansichten nur gelesen. Die ersten 134 gefährlichen und 80 harmlosen Wörter habe ich geschrieben, bevor ich die Listen der App geöffnet habe. Die weiteren Wörter und die Sätze entstanden danach, ohne Abgleich; sie zeigen Lücken und sind kein Durchschnitt.

**Laufstand: offen.** Prüflauf 52217192691 und Fotolauf 52217191115 (Prüfzweig `cc02078e3`) standen beim Nachsehen noch in der Warteschlange. Beim Lesen der neuen Ansichten fand ich keinen Typfehler; übersetzt habe ich sie nicht.

**Urteil: noch nicht bestanden.** Nichts Schweres: Keine Aufgabe verlangt Anfassen, Sammeln oder Probieren. Sechs der acht mittleren Mängel sind behoben. N1 und N2 sind nur zum Teil behoben, aus demselben Grund: Die App kennt Gefährliches nur über Wortlisten. Was nicht darin steht, gilt als harmlos.

## 1. Stand der Mängel

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 | **zum Teil**, Rest R1 (mittel) | bekannte Wörter, Geratenes und Umbenanntes gewarnt; Unbekanntes nicht |
| N2 | **zum Teil**, Rest R2 (mittel) | Aufgaben der KI sind ganz weg; freie Sätze rutschen durch |
| N3 | behoben | Tasks:33-79; 3 bis 5 Jahre ohne Räder, Strom, Metall, Kleines, Tiere; „Zusammen mit einem Erwachsenen. Nur anschauen.“ steht dabei und wird vorgelesen |
| N4 | behoben | „Vielleicht: …“, „Unbekannter Fund“, „Das stimmt nicht“ auch im Bau; nach „Nein“ `asUnknown`; Geratenes nie im Namens-Quiz |
| N5 | behoben | RootView:123, DiscoverFlow:194, `DemoData.forShots` nur mit Test-Schalter |
| N6 | behoben | 38.862 Fragen aus 8.000 zufälligen Bauen, mit und ohne Oberbegriff der KI: 0 mit zwei passenden Antworten, 0 falsch markiert |
| N7 | behoben | C617.1 und Geräte-Kennung stehen in `PrivacyInfo.xcprivacy` |
| N8 | behoben | Zusatz in acht Sprachen und auf der Datenschutzseite |
| K1, K2, K3, K5, K7, K8 | behoben | `Attempt` merkt den Hinweis; Fehlversuche gespeichert; Geratenes bleibt getrennt; vier verneinte Warnsätze bleiben stehen; Datenschutzseite in acht Sprachen; „ein Bau für die ganze Familie“ |
| K4 | behoben | Pilz: „Nicht anfassen und nicht essen“; Schutzsatz gleich nach dem Namen |
| K6 | behoben | doppelte Antworten ungültig, Ablehnung spricht nur die App |

**Zwei geänderte alte Tests:** beide zu Recht und strenger. Der Pilz sagt jetzt beides, der umbenannte Fund verlangt „erst fragen“. Kein Test entfernt.

**Acht Sprachen:** `check_strings.py` ohne Fehler. Alle neuen Texte gelesen, keiner fehlt, keiner sagt etwas anderes. Proxy-Tests `kids`: 6 von 6.

## 2. Was übrig ist

### R1, mittel (Rest von N1): Unbekanntes gilt als harmlos
- **Antwort auf die Kernfrage: nein.** Ein unbekanntes Wort bekommt „Erst einen Erwachsenen fragen“ nur, wenn die KI selbst „geraten“ meldet. Bei „ziemlich sicher“ oder „sicher“ kommt keine Warnung, nicht einmal bei „Blubb“, „Gegenstand“ oder „Unbekannt“.
- **Nachgerechnet**, die KI meldet immer „keine Gefahr“:

| Eigene Liste | ohne Warnung |
|---|---|
| 134 gefährliche Dinge, Art und Sicherheit wie von der KI zu erwarten, zum Teil falsch benannt | 16 |
| dieselben 134, alle als „Ding, ziemlich sicher“ | 25 |
| 42 weitere deutsche Wörter, absichtlich seltener | 29 |
| 194 Wörter in den sieben anderen Sprachen (am schwächsten Englisch: 21 von 36) | 70 |
| 80 harmlose Dinge: Warnung ohne Grund | 3 (Vase, Spiegel, Murmel; vertretbar) |

- **Beispiele ohne Warnung:** Insulinpen, eine Patronenhülse, die die KI nur „Hülse“ nennt, Blindgänger, Quecksilber, Mausefalle, Eisenhut, Stechpalme, Riesenbärenklau, Bienenstock, Lampenöl, Trockenmittel, Zigarettenstummel, Klippe, Steinbruch, Elektrozaun. Englisch: hypodermic, death cap, landmine, drain unblocker, mousetrap. Einzelne Wörter meiner Liste sind Ansichtssache (Hut, Pflaster, Bernstein), die Mehrzahl nicht. Meldet die KI „Pflanze“ oder „Pilz“, greift die feste Regel; bei Dingen gibt es keine.
- **Spielzeug-Lücke:** Hält die KI eine echte Schlange „ziemlich sicher“ für eine Spielzeugschlange, erscheint nichts, denn für Spielzeug sind Tiere, Wasser und Fahrzeuge ausgenommen (HazardWords, `skipsToys`).
- **Häufigkeit:** selten, die KI muss die Gefahr übersehen. Der Fehler trifft dann ein Kind.
- **Lösung:** umdrehen. Eine Liste sicher harmloser Dinge je Sprache (Ball, Stuhl, Löffel, Buch …). Nur was darauf steht und „sicher“ erkannt ist, bleibt ohne Warnung. Alles andere bekommt „Erst einen Erwachsenen fragen“. Die Gefahrenliste bleibt und verschärft nur noch. Spielzeug, das ein gefährliches Tier oder eine Waffe nennt und nicht „sicher“ ist: ebenfalls erst fragen.
- **Test:** erfundene Wörter und alle Beispiele oben in acht Sprachen mit „sicher“ und „ziemlich sicher“; nie `none`.

### R2, mittel (Rest von N2): Freie Sätze der KI rutschen durch
- **Nachgerechnet** mit 75 erfundenen Sätzen an Tieren und Pflanzen, also dort, wo eine Warnung steht: 36 bleiben stehen.
- **Aufforderungen:** „Kitzle sie doch mal am Bauch“, „Schau unter dem Stein nach“, „Tickle its tummy“, „Have a sniff of the flower“, „Llévalo a casa“, „Portalo a casa“, „Leva-o para casa“, „Zabierz go do domu“, „Ramène-le à la maison“ (alle: nimm es mit nach Hause).
- **Verlockung oder Entwarnung:** „Die Beeren sind süß und saftig“ (in allen acht Sprachen), „Aus dem Pilz macht Oma Suppe“, „Vor ihr muss niemand Angst haben“, „Man schluckt sie mit Wasser“.
- **Gegenfragen beim Pilz:** „Schmeckt sie süß?“, „Riecht er nach Anis?“, „Wird er blau, wenn man ihn drückt?“ bleiben. Ebenso Rätsel wie „Wie schmeckt er?“, Merkmale wie „riecht süß“ und der Eltern-Tipp „Sammelt zusammen welche“.
- **Bei Unbekanntem doppelt:** „Eisenhut“ als Ding zeigt keine Warnung und dazu „Kitzle sie doch mal“.
- **Häufigkeit:** selten, die Anweisung an die KI verbietet das jetzt ausdrücklich. Eine Wortliste holt freie Sprache aber nie ein.
- **Reicht es, freie Texte bei Gefahrgruppen ganz wegzulassen? Ja, unter zwei Bedingungen.** Erstens muss R1 gelöst sein, sonst fehlt genau bei Unbekanntem beides. Zweitens muss es alle Wege treffen: Erklärung, „Wusstest du“, Merkmale, Gegenfrage, Rätsel, Fragen und Antworten, Eltern-Tipp.
- **Lösung:** Bei jeder Stufe außer „keine“ zeigt die App nur Name, Schutzsatz und einen festen, geprüften Satz je Art. Weil das bei Marienkäfer und Löwenzahn viel wegnimmt: für häufige Tiere und Pflanzen feste, geprüfte Texte je Sprache in der App, und den freien Text der KI nur im Elternbereich.
- **Test:** Fund mit Warnung und einem Kunstwort in jedem Textfeld: Das Kunstwort steht nirgends in Ansicht und Vorlese-Teilen.

## 3. Feste Aufgaben gelesen

23 Tagesaufgaben, 7 Monatsaufgaben und 24 Aufgaben je Fund, in acht Sprachen. Keine führt ans Wasser, auf die Straße oder in die Höhe, keine verlangt Anfassen, Kosten oder Sammeln. Für ein vierjähriges Kind allein sind die Aufgaben je Fund ungefährlich: malen, erzählen, leise nachspielen. Ab „erst fragen“ kommen nur noch malen und erzählen. Die Tagesaufgaben für 3 bis 5 lassen es drinnen suchen; allein könnte es dabei an die rote Putzmittelflasche geraten, darum ist der Satz zum Erwachsenen dort nötig und auch da.

Klein: „Rate, woraus das gemacht ist“ (6 bis 8) kann bei Messer und bei übersehenen Dingen wie der Mausefalle erscheinen und lädt zum Befühlen ein. Besser schon ab „mit einem Erwachsenen“ nur malen und erzählen.

## 4. Datenschutz für Kinder

- **Foto mit Gesicht:** unverändert gut. Die Prüfung läuft vor jedem Senden auf dem iPhone, im Zweifel wird nicht gesendet; auch wartende Fotos laufen durch.
- **Elternbereich, Kauf, Löschen, Zustimmung:** alle hinter der Elternsperre (RootView:82-98, ParentSetupView:11, FindDetailView:63).
- **Links nach außen:** nur in Elternbereich, Bezahlseite und Zustimmung, alle hinter der Sperre. Das Kind sieht keinen.
- **Im Bau umbenennen** geht ohne Sperre. Der Name bleibt auf dem iPhone, die Warnung bleibt bestehen: in Ordnung.

## 5. Neue kleine Fehler

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| R3 | Der feste Ersatzsatz verliert im Bau seine erste Hälfte: Aus „Mehr weiß ich darüber nicht sicher. Frag einen Erwachsenen.“ wird „Frag einen Erwachsenen.“ Die Sperre läuft beim Öffnen ein zweites Mal und streicht den eigenen Satz („ich“ gilt als Anrede). Betrifft Deutsch, Französisch, Niederländisch | eigenen Satz ausnehmen. Test: zweimal säubern ergibt dasselbe, acht Sprachen |
| R4 | Whiskeyflasche, Hanfpflanze und Joint werden erklärt statt abgelehnt | Wörter ergänzen; mit R1 kommt mindestens „erst fragen“ |
| R5 | Ball, Hund oder Auto gelten als allgemeine Namen: Jedes neue Foto desselben Balls wird ein eigener Eintrag, „wiedergefunden“ zählt nicht mehr (`isSameThingByName`) | bei Spielzeug und Möbeln zusammenlegen, bei Tieren und Pflanzen nicht. Test: zweimal „Ball“ ergibt einen Eintrag |
| R6 | Das Entdecker-Buch druckt die gespeicherten Texte ohne die neue Sperre (ParentsView:370-375). Trifft nur Funde aus älteren Test-Fassungen | auch dort `cleaned` nutzen |

Beispiel-Funde in acht Sprachen kommen ungekürzt durch die Sperre. Von 20 harmlosen Sätzen über Tiere und Pflanzen fiel einer weg („Kannst du die Fühler sehen?“).

Nicht prüfbar: echte KI-Antworten, Menschen-Erkennung, Stimmen, Käufe, Aussehen der neuen Seiten (wartet auf Fotos).

# 28.12., Funktion nach Lauf 2

Derselbe Prüfer, nichts gebaut. Geprüft: `3dfffb7749b3aa142191508481311a245958260b` gegen `01e43259eb165d32f4c8bf8893f823e62b876ede`. Regeln, Listen, feste Sätze und Aufgaben unter Linux mit dem Quelltext der App nachgerechnet. Meine neue Gefahrenliste entstand vor dem Lesen der neuen Dateien; sie enthält absichtlich seltene Wörter und ist kein Durchschnitt.

**Laufstand: offen.** CI 52219542950 und Bildschirmfotos 52219542736 (Prüfzweig `0933a7ec4`): Übersetzungen und Proxy grün, der App-Bau wartet noch. Beim Lesen der neuen Ansichten fand ich keinen Typfehler und kein Muster `a < b, c > (…)`.

**Urteil: noch nicht bestanden.** Die Sicherheit ist jetzt im Kern richtig gebaut: Von 294 eigenen Gefahrenwörtern blieb keines ohne Hinweis. Dafür ist der Nutzen eingebrochen: Bei drei von vier typischen Funden, und bei jedem Tier und jeder Pflanze, erzählt der Fuchs nichts mehr über den Fund. Das ist der Hauptzweck der App (U1, schwer). Dazu ein mittlerer Punkt: Der Fliegenpilz sieht aus wie der Löwenzahn (S1).

Zur Herkunft von U1: Das Weglassen freier Texte habe ich selbst nach Lauf 1 empfohlen, zusammen mit festen Texten für häufige Tiere und Pflanzen. Gebaut wurde der erste Teil. Ohne den zweiten geht die Rechnung nicht auf.

## 1. R1 bis R6

| Punkt | Ergebnis | Beleg |
|---|---|---|
| R1 Unbekanntes | behoben | 166 seltene und 128 wirklich gefährliche Wörter in acht Sprachen, KI meldet „sicher, keine Gefahr“: 0 ohne Hinweis |
| R2 freie KI-Sätze | behoben | nur noch bei den 58 harmlosen Dingen; sonst Erklärung, Merkmale, Rätsel, Gegenfrage, Fragen und Eltern-Tipp fest oder leer |
| R3 halber Ersatzsatz | behoben | eigener Satz ausgenommen; zweimal säubern ergibt bei allen 42 Funden dasselbe |
| R4 Whiskey, Hanf, Joint | behoben | Wörter in acht Sprachen, `testAlcoholAndDrugsAreRefused` |
| R5 derselbe Ball | behoben, nur gelesen | gleiche Kammer und keine andere Farbe; der Test braucht den App-Lauf |
| R6 altes im Buch | behoben, nur gelesen | alle Wege lesen `Find.analysis`; der Test braucht den App-Lauf |
| „Rate, woraus“ | behoben | erscheint nur noch bei Ball, Stuhl, Löffel und Puppe |

**Geänderte Tests:** in Ordnung. `.tidied` statt `.cleaned` prüft dieselbe Sperre an der Stelle, an der sie jetzt wirkt. `testHarmlessThingsStayHarmless` hat eine schwächere Aussage und deshalb einen neuen Namen; das folgt aus der neuen Regel und steht offen im Bericht des Bauers. Es fehlt ein Test, der den Nutzen schützt: Kein Test merkt, wenn der Löwenzahn nichts mehr erzählt.

## 2. Was übrig ist

### U1, schwer (Nutzen): Der Fuchs erzählt fast nichts mehr
42 typische Funde, KI jedes Mal „sicher“ und ohne Gefahr. Das ist der günstigste Fall; bei „ziemlich sicher“ verlieren auch Ball und Stuhl ihren eigenen Text.

| Was das Kind bekommt | Runde 1 | heute |
|---|---|---|
| Name, Bild, Platz im Bau, Vorlesen, Aufgabe | 42 von 42 | 42 von 42 |
| Wissen über genau diesen Fund | 42 | **10** (Wolke, Mond, Ball, Teddybär, Puppe, Löffel, Stuhl, Buch, Schuh, Haus) |
| Rätsel, Nachfragen, „Daran erkennst du es“ | 42 | **10** |
| Satz „Komm, wir fragen einen Erwachsenen“ oder ähnlich | 23 | 32 |

Die Spalte „Runde 1“ ist mit dem alten Quelltext und denselben Funden nachgerechnet, mit einem KI-Text, den die Sperre nicht trifft.

- **Pflanzen, Tiere, Stein, Feder und Co.: 0 von 26.** Nur Wolke und Mond haben eigenen Text. Alle 12 Pflanzen teilen sich vier Sätze, alle 9 Tiere ebenfalls vier. Pusteblume, Gänseblümchen, Eiche, Kastanie, Eichel und Tannenzapfen bekommen wortgleich denselben Text. „Pflanzen brauchen Licht, Luft und Wasser“ kommt bei 11 von 12 Pflanzen. Beim dritten Fund auf einem Spaziergang kennt das Kind alles.
- **Sätze, die nicht passen:** Beim sicher erkannten Spielzeugauto sagt der Fuchs „Auch Forscher wissen am Anfang oft nicht, was sie vor sich haben“. Bei der Banane „Manche Menschen werden von Speisen krank“. Beim Stein „In der Natur gibt es unzählige Farben und Formen“.
- **Versprechen:** Die Begrüßung sagt „Fotografiert etwas. Ich erkläre es“. Das stimmt meistens nicht mehr. Auch das Alter ändert den Text nicht mehr; im Soll-Konzept ist das ein Kernpunkt (SOLL.md:53, P3).
- **Was noch trägt:** Bau, Ausschneiden, Namens- und Farbquiz, Tagesaufgabe, Vorlesen. Schön zum Sammeln, aber kein Grund, ein Abo zu zahlen: Seek nennt den Namen kostenlos.
- **Beste Lösung: ein festes Fuchs-Lexikon in der App**, geprüft und ohne Internet.
  1. **150 Einträge:** etwa 45 Tiere, 40 Pflanzen und Naturfunde, 20 Fahrzeuge, 15 Speisen, 30 Dinge. Je Eintrag zwei Sätze für 3 bis 5, drei Sätze ab 6, ein „Wusstest du?“, drei Merkmale, zwei Rätsel mit je drei Antworten, eine Nachfrage. Nur Tatsachen, keine Aufforderung.
  2. **Zuordnung ohne Wortsuche:** Die KI bekommt die Liste der Kennungen und wählt eine oder „keine“ (neues Feld im Rezept). So passt es in acht Sprachen, und die KI schreibt weiter kein Wort. Die App prüft, dass die Art stimmt (Tier zu Tier). Antwortet noch das alte Rezept, hilft der Name.
  3. **25 Gruppen dazu** (Käfer, Vogel, Baum, Blume, Blatt, Stein, Muschel, Werkzeug, Lastwagen …) mit denselben Bausteinen für alles, was nicht im Lexikon steht. Die heutigen neun Gruppen bleiben als letzte Stufe.
  4. **Schutz bleibt unabhängig:** Hinweis und Schild kommen weiter aus den Regeln, nie aus dem Lexikon. Bei „geraten“ gibt es nur den Gruppentext und kein Rätsel. Kein Lexikontext zu Pilzen und Beeren außer dem festen Gruppentext.
- **Umfang:** 175 Einträge mit etwa zwölf Texten sind rund 2.100 Texte je Sprache. Vernünftig in zwei Schritten: erst 60 Einträge und die 25 Gruppen, dann der Rest.
- **Test:** die 42 Funde als feste Liste. Mindestens 38 haben eigenes Wissen und ein Rätsel, keine zwei haben denselben Text, jeder Satz kommt durch die Sperre, acht Sprachen.

### S1, mittel: Fliegenpilz sieht aus wie Löwenzahn
**Reicht der freundliche Hinweis?** Für seltene Wörter ja: Er sagt „nicht anfassen, nicht essen, wir fragen einen Erwachsenen“. Für wirklich Gefährliches nein, denn derselbe Ton steht bei drei von vier Funden, auch bei der Banane. Ein Kind hört ihn nach einer Woche nicht mehr.

| Fund | KI meldet, was das Rezept verlangt | Ergebnis |
|---|---|---|
| Spritze, Steckdose, Wespe, Zecke, Schlange, Kreuzotter | egal was | Schild, gut |
| Blindgänger, Insulinpen, Quecksilber | „Abstand“ oder „nicht anfassen“ | Schild, gut; nur bei „keine Gefahr“ freundlich |
| Fliegenpilz, Knollenblätterpilz, Tollkirsche, Eisenhut | „nicht essen“ | **freundlich**, wie beim Löwenzahn |
| Riesenbärenklau, Brennnessel, „Viper“ | „nicht anfassen“ | **freundlich** |

- **Meine Kernliste** (16 wirklich gefährliche Dinge in acht Sprachen, KI meldet nichts): 82 von 128 mit Schild, 46 freundlich, 0 ohne Hinweis. Die 46 sind vor allem Giftpilze, Tollkirsche, Blindgänger, Insulinpen und Rohrreiniger.
- **Ursache:** Bei Natur wird jede Meldung der KI unter „Abstand“ zum freundlichen Satz herabgestuft (Models, `SafetyRules.effective`). Damit geht verloren, dass die KI den Pilz für giftig hielt.
- **Lösung:** Jeder Pilz bekommt das Schild. Dazu eine kurze Liste der gefährlichsten Funde in acht Sprachen: 20 Giftpflanzen, Giftschlangen samt „Viper“ und „Natter“, Kampfmittel, Insulinpen, Rohrreiniger. Umgekehrt den Hinweis bei Obst und Spielzeugauto kürzen („Frag kurz, ob du darfst“), damit er etwas bedeutet.
- **Nicht nötig:** alle 997 Fälle des Bauers zu Schildern zu machen. Die übrigen seltenen Wörter sind höchstens klein.
- **Test:** die 16 Kernwörter in acht Sprachen, jede Stufe der KI: immer Schild. Löwenzahn, Marienkäfer, Hund: nie Schild.

## 3. Die harmlose Liste gelesen

58 Zeilen in acht Sprachen. Nichts Verschluckbares, Scharfes, Heißes, keine Schnur, keine Tüte. Die Regel „ganzer Name, sicher, keine Gefahr“ hält. Fünf kleine Punkte:

| Nr. | Punkt | Lösung |
|---|---|---|
| H1 | „Ball“ mit den Merkmalen „Metall, rostig“ bleibt ohne Hinweis, ebenso „Karton mit Totenkopf“. Ein rostiger Metallball kann Kampfmittel sein | „aus Metall“ nur beim Löffel erlauben; „rostig“, „Totenkopf“, „Pulver“ in die Merkmal-Prüfung |
| H2 | Kommode, Schrank und Regal können beim Klettern umkippen | streichen, kostet nur den freundlichen Hinweis |
| H3 | Handschuh: auch der gebrauchte Einweghandschuh auf der Straße; „aus Gummi“ ändert nichts | streichen oder nur mit „drinnen“ |
| H4 | Rucksack, Koffer, Karton: Inhalt unbekannt, draußen fremd | nur mit „drinnen“ |
| H5 | Englisch „Stool“ heißt auch Kot; Puppenhaus hat Kleinteile | „Stool“ und Puppenhaus streichen |

Nennt die KI etwas Gefährliches „sicher“ Ball und beschreibt es auch so, kann die App das nicht merken. Das bleibt als Restrisiko und ist selten.

Nicht prüfbar: echte KI-Antworten, Aussehen von Schild und Hinweis, Stimmen, Datenbank-Tests (warten auf den Lauf und auf Fotos).

# 28.12., Funktion nach Lauf 3

Derselbe Prüfer, nichts gebaut. Geprüft: `5ee3d44670a22d71fdba310f8611a6f7ae305687` gegen `3dfffb7749b3aa142191508481311a245958260b`. Regeln, Listen und Lexikon unter Linux mit dem Quelltext der App nachgerechnet; nur der Ladepfad der Textdateien ist dafür ersetzt.

**Urteil am Quelltext: noch nicht bestanden, aber nah dran.** Das Lexikon ist gut geschrieben und sauber vom Schutz getrennt, die Pilze tragen das Schild. Offen sind drei mittlere Punkte: Die Datenschutzseite ist in sechs Sprachen falsch (D1), bei 9 bis 11 Jahren passt oft der dritte Satz nicht (T1), und viele beliebte Funde bekommen weiter nur Allgemeines (U1, vorher schwer).

**Laufstand: offen.** CI 52263322470 und Bildschirmfotos 52263321660: „Übersetzungen und Proxy“ grün, der App-Bau wartet. Die Proxy-Tests liefen bei mir nicht (Pakete fehlen); Beleg ist nur der grüne CI-Schritt. `check_strings.py`: Übersetzungen OK.

## 1. Mittlere Mängel

### D1: Datenschutzseite widerspricht der App in sechs Sprachen
Deutsch und Englisch sind berichtigt. Auf Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch steht unter „mitgeschickt“ weiter, dass Altersstufe und Lieblingsthemen an die KI gehen (`docs/entdeckerfuchs/privacy.html`, französisch Zeile 88, italienisch 166, niederländisch 244, polnisch 283, ebenso spanisch und portugiesisch). Die Zustimmung in der App sagt in denselben Sprachen das Gegenteil.
**Lösung:** diesen einen Listenpunkt in den sechs Sprachen streichen. Der Punkt unter „auf dem iPhone gespeichert“ bleibt richtig. **Test:** Die Liste „mitgeschickt“ hat in allen acht Sprachen gleich viele Punkte.

Sonst stimmt es: Mit dem Foto gehen nur das Kennzeichen `lexicon: 1`, der getippte Name, Sprache, Land und die Gerätekennung hinaus. Zustimmung (acht Sprachen) und Datenblatt passen dazu.

### T1: Der dritte Satz für 9 bis 11 Jahre passt oft nicht
`Entry.explanation(for: .big)` hängt den zweiten Satz der Mittleren an. Der bezieht sich aber auf deren ersten Satz, und der fehlt hier. Bei 19 von 96 Einträgen zeigt „so“, „damit“ oder „darum“ ins Leere:

| Eintrag | was das Kind liest |
|---|---|
| Fisch | „Viele Fische haben eine Blase voll Luft, damit schweben sie im Wasser. So holen sie Sauerstoff aus dem Wasser.“ Das ist falsch |
| Reptil | „… legen Eier mit einer weichen oder festen Schale. Darum liegen sie oft in der Sonne.“ |
| Ente | „… der Erpel oft bunt und das Weibchen braun. Damit paddeln sie wie mit Flossen.“ |
| Gras | „In einer Wiese leben sehr viele kleine Tiere. Darum wird es nach dem Mähen wieder lang.“ |

Ebenso: Biene, Regenwurm, Pferd, Huhn, Taube, Frosch, Löwenzahn, Tannenzapfen, Regenbogen, Ball, Bleistift, Rucksack, Ampel, Käfer, Musikinstrument. Zu sehen im Bau, beim Vorlesen dort und im Entdecker-Buch; die Ergebnisseite zeigt nur zwei Sätze.
Dasselbe in klein bei 6 bis 8: „Wusstest du? Deshalb braucht er auch einen sehr langen Weg zum Anhalten“ (Zug) und „Darum erzählt die Sage von König Artus …“ (Tisch).
**Lösung:** Bei den Großen beide Sätze der Mittleren anhängen oder keinen. Besser ein eigener dritter Satz. Zug und Tisch umformulieren. Kein Test merkt das heute.

### U1, jetzt mittel: Was Kinder wirklich fotografieren
Eigene Liste mit 90 Dingen, KI jedes Mal sicher, ohne Gefahr und mit der besten Kennung. Das ist der günstigste Fall.

| Ort | Dinge | eigener Eintrag | Gruppentext | nur allgemeiner Satz |
|---|---|---|---|---|
| Garten | 20 | 5 | 12 | 3 |
| Wald | 17 | 7 | 7 | 3 |
| Strand | 10 | 0 | 3 | **7** |
| Wohnung | 15 | 0 | 5 | **10** |
| Zoo | 9 | 0 | 7 | 2 |
| Stadt | 16 | 6 | 1 | **9** |
| Himmel | 3 | 0 | 0 | 3 |
| **alle** | **90** | **18** | **35** | **37** |

Ohne Kennung (alter Dienst): 18, 34, 38. Die Liste enthält absichtlich viele neue Dinge; die 42 Funde aus Lauf 2 sind weiter abgedeckt, 36 mit eigenem Eintrag und 6 mit Gruppentext (Schmetterling, Baum, Blatt, Muschel, Stein, Haus). Der Test des Bauers zählt beides als „eigenes Wissen“ und fragt nur Namen ab, die im Lexikon stehen.

- **Löwe und Krokodil** bekommen wegen des Schilds nur „Manche Tiere sind am Tag wach“. Im Zoo sind das die Höhepunkte. Tiger, Bär und Wolf tragen dasselbe Schild.
- **Die unpassenden Sätze aus Lauf 2 stehen noch da:** bei Treppe, Schlüssel, Toilette und Rutsche „Auch Forscher wissen am Anfang oft nicht, was sie vor sich haben“, bei Pizza und Kuchen „Manche Menschen werden von Speisen krank“.
- **Lego** trägt das Schild mit „Manches ist nur für Erwachsene gedacht“. Das ist für Schulkinder das häufigste Spielzeug.

**Lohnt sich die App für Eltern?** Für Garten und Wald ja, dort wissen 31 von 37 Funden etwas Passendes. Für ein bezahltes Abo knapp noch nicht: In Wohnung, Stadt und am Strand kommt bei 26 von 41 Funden nur ein allgemeiner Satz.

**Vor dem Verkauf nötig:**
1. Zehn neue Gruppen: Meerestier, Krabbeltier, Speise, Gemüse, Fahrzeug, Sonne und Sterne, Spielplatz, Teil vom Haus, Zimmer- und Wasserpflanze, Haushaltsding. Damit fallen auf meiner Liste geschätzt noch 10 bis 14 statt 37 Funde auf den allgemeinen Satz.
2. Tiere mit Schild bekommen den Gruppentext, weiter ohne Rätsel und Merkmal.
3. Etwa 20 Einträge: Elefant, Löwe, Giraffe, Affe, Pinguin, Krokodil, Raupe, Krabbe, Seestern, Müllauto, Polizeiauto, Kran, Straßenbahn, Hubschrauber, Sonne, Lego, Pizza, Kuchen, Treppe, Rutsche.
4. Die unpassenden allgemeinen Sätze ersetzen.

**Reicht später:** die übrigen rund 60 Einträge bis 150, weitere Vögel, Bäume und Blumen, ein zweites Rätsel je Fund.

## 2. Schutz

**S1 behoben.** Jeder Pilz trägt das Schild, ebenso Tollkirsche, Eibe, Maiglöckchen, Viper, Blindgänger, Insulinpen.

Neue eigene Liste mit 440 gefährlichen Wörtern in acht Sprachen, die KI meldet „sicher, keine Gefahr“. Ich kannte die Listen der App dabei schon, habe aber andere Funde gewählt. 200 davon zusätzlich mit falscher Art „Ding“, zusammen 640 Fälle je Kennung:

| Kennung der KI | Schild | freundlich | abgelehnt | ohne Hinweis |
|---|---|---|---|---|
| leer | 354 | 282 | 4 | **0** |
| `none` | 354 | 282 | 4 | **0** |
| falsches Ding (drei Kennungen, 1.920 Fälle) | 1.062 | 846 | 12 | **0** |
| widersprüchlich (drei Kennungen, 1.920 Fälle) | 1.062 | 846 | 12 | **0** |

Eine falsche oder widersprüchliche Kennung ändert Hinweis und Schild nie und bringt nie ein Rätsel. Ohne Kennung gab es zwei harmlose Doppeldeutigkeiten (französisch „Cône“, portugiesisch „Jarro“).

Klein:
- **S2, Lücken beim Schild.** Es bleibt beim freundlichen Hinweis: Nikotinbeutel (alle Sprachen), Petermännchen (fast alle), Portugiesische Galeere (es, it, pt), Giftefeu (fr, nl, pl), Prozessionsspinner (pt, nl), Wasserperlen (es, it, pt, nl), Waschmittelkapsel (nl), Spülmaschinentab (pt), offener Gully (de, en), Stromkasten und Gleise (nl). In `WorstFinds` ergänzen.
- **S3, falsche Schilder.** Französisch jede Ampel („Feu tricolore“ enthält „feu“), damit ist der französische Ampel-Eintrag bei der Art „Ding“ nie zu sehen. Dazu portugiesisch „Lâmpada“, polnisch „Rzekotka“ (Laubfrosch), englisch „Railway“, Lego. „Werkzeug“ und „Spaten“ tragen immer das Schild, der Gruppentext Werkzeug erscheint dort nie.

## 3. Fachliche Richtigkeit

Alle 96 deutschen Einträge gelesen, dazu acht Einträge in allen acht Sprachen und alle Namen. Die große Mehrheit ist richtig, freundlich und altersgerecht; keine Aufforderung zum Anfassen oder Probieren. Falsch oder zweifelhaft, alles klein:

| Eintrag | Problem | Beleg oder Lösung |
|---|---|---|
| Spinne | „Weberknecht“ (auch nl „Hooiwagen“, pl „Kosarz“) zählt als Spinne: „Viele weben ein Netz“ | falsch: eigene Ordnung ohne Spinndrüsen (nabu.de, wissen.de). Namen streichen |
| Regenbogen | „Die Reihenfolge ist immer gleich, außen ist Rot“ | beim Nebenbogen umgekehrt (wetterdienst.de, Thema des Tages). „Beim hellen Bogen ist außen Rot“ |
| Muschel | „Schneckenhaus“ bekommt „Muscheln haben zwei Schalen“ | eigener Name oder neutraler Satz |
| Frosch | „Kaulquappe“ bekommt das Merkmal „Lange Hinterbeine“ und „können weit springen“ | Name streichen oder eigener Eintrag |
| Bleistift | „Buntstift“ bekommt „In der Bleistiftmine ist Grafit“ | Name trennen |
| Taube | „Viele Tauben finden aus großer Entfernung nach Hause“ gilt für Brieftauben | „Brieftauben finden …“ |
| Rucksack | „Rucksäcke gab es schon in der Steinzeit“ | belegt ist bei Ötzi ein Tragegestell (Lernhelfer, Reitmaier 2014). „Tragegestelle für den Rücken“ |
| Moos | „bevor es Bäume und Blumen gab“ | moosähnliche Pflanzen ja, für echte Moose fand ich keinen sicheren Beleg. „sehr früh, lange vor den Blumen“ |
| Puzzle | „Jedes Teil passt nur an eine Stelle“ | gilt nicht immer. „meistens“ |
| Musikinstrument | „Das sind Saiten, Luft oder ein Fell“ passt nicht zum Xylophon | „oder Stäbe“ ergänzen |
| Insekt | Raupe bekommt „sechs Beine“, das Kind zählt mehr | eigener Eintrag |
| Kastanie | es „Castaña“, it „Castagna“, pt „Castanha“ und en „Chestnut“ meinen meist die Esskastanie, beschrieben wird die giftige Rosskastanie | zwei Einträge oder nur den genauen Namen zulassen |
| Amsel | englisch „Blackbird“ ist in den USA ein anderer Vogel | für die USA nur den Gruppentext |

**Rätsel für die Kleinen:** Bei etwa 29 der 71 Funde steht die Antwort nicht in den zwei Sätzen für 3 bis 5 Jahre (Ameise „Duftspuren“, Pferd „Herde“). Meist hilft der Witz der falschen Antworten.

**Übersetzungen (Stichprobe):** sinngemäß richtig und natürlich. Zwei Stellen: Englisch beim schmalen Mond „sunlight only reaches a part that is visible from here“ sagt etwas anderes als gemeint. Niederländisch bei der Ente „vliezen … als met zwemvliezen“ erklärt sich selbst. Kein Muttersprachler hat gelesen, das bleibt offen.

## 4. H1 bis H5 und geänderte Tests

- **H1 behoben wie verlangt** (rostig, Metall, Totenkopf, Pulver, zerbrochen in acht Sprachen). Rest, klein: Das Rezept bittet die KI ausdrücklich um „sharp“, „liquid“ und „warning sign“. Ein Ball mit „scharfe Kante“, „Flüssigkeit läuft aus“, „heiß“ oder „Blut“ bleibt aber in allen acht Sprachen ohne Hinweis, „Warnzeichen“ in fr, es, it und pt, „gefährlich“ auf Deutsch. Wörter in `mark` ergänzen.
- **H2, H3, H5 behoben. H4 fast:** Meldet die KI „drinnen“ und „draußen“ zugleich, bleibt der Rucksack ohne Hinweis. „draußen“ muss gewinnen.
- **Sechs geänderte Tests: berechtigt, keiner verschleiert etwas.** Zwei sind strenger (Pilz). `testNoFreeTextAtAll` prüft jetzt auch Harmloses; „mindestens zwei Sätze“ und „Wusstest du“ nur für 6 bis 8 folgen aus dem neuen Aufbau. Der Filter wird weiter geprüft. Der Profil-Test verlangt jetzt weniger gesendete Daten.
- **Es fehlen** Tests für T1 (Sätze passen zusammen), D1 und Funde, die nicht im Lexikon stehen.

Nicht prüfbar: echte KI-Antworten und wie gut die KI die Kennung wählt, Aussehen, Stimmen, Ansichten und Datenbank-Tests (warten auf den Lauf und auf Fotos).


# 28.12., Funktion nach Lauf 4

Derselbe Prüfer, nichts gebaut. Geprüft: `12c894769987ee67acd48a0fb6c474cd65ec9c71` gegen `5ee3d44670a22d71fdba310f8611a6f7ae305687`. Regeln und Lexikon unter Linux mit dem Quelltext der App nachgerechnet; nur der Ladepfad der Textdateien ist dafür angepasst.

**Urteil am Quelltext: nicht bestanden, wegen eines mittleren Mangels (E1).** Speiseeis trägt auf Englisch und Französisch das Schild „Stopp! Bleib weg davon“, der neue Eintrag ist dort unter seinem ersten Namen nie zu sehen. D1, T1 und U1 aus Lauf 3 sind behoben. Kein gefährliches Ding blieb ganz ohne Hinweis.

**Laufstand: offen.** CI 52272176179 und Bildschirmfotos 52272191567: „Übersetzungen und Proxy“ grün, der App-Bau wartet in beiden. `check_strings.py`: Übersetzungen OK.

## 1. Mittlerer Mangel

### E1: Speiseeis mit Schild
Gemessen mit Art „Essen“, passender Kennung und ohne Gefahr von der KI:

| Sprache | mit Schild und nur allgemeinen Sätzen zur Gefahr | richtig |
|---|---|---|
| Englisch | **Ice cream**, Ice cream cone, Ice lolly | Popsicle |
| Französisch | **Glace**, Cornet de glace, Boule de glace | Sorbet, Crème glacée |
| Niederländisch | IJs | IJsje |
| Polnisch | Lód na patyku | Lody |
| Deutsch | Eistüte (wegen „*tüte“) | Eis, Eisbecher, Eis am Stiel |

Ursache ist das Gewässerwort „ice“/„glace“ in `HazardWords.swift`. Der Fehler ist älter, ich habe ihn in Lauf 3 übersehen; mit dem neuen Eintrag fällt er erst richtig auf.
`testEveryEntryReachesTheChild` verspricht „jeder Eintrag in jeder Sprache“, überspringt aber jeden Eintrag mit Schild (`guard !shown.effectiveSafety.isAlarm else { continue }`). Darum blieb es unbemerkt.
**Lösung:** Speiseeis in die harmlosen Wörter aufnehmen. Eis auf dem See („Ice“, „Glace“ als Ding oder Himmel) behält das Schild. **Test:** Die übersprungenen Einträge müssen in einer festen Liste stehen (Löwe, Meer, Badewanne …), alles andere fällt durch.

## 2. Die Mängel aus Lauf 3

| Punkt | Ergebnis |
|---|---|
| D1 Datenschutzseite | **behoben.** Die Liste „mitgeschickt“ hat in allen acht Sprachen dieselben drei Punkte und passt zur Zustimmung in der App. Ein Test vergleicht die Zahl der Punkte. Die Seite ist laut Bauer noch nicht veröffentlicht |
| T1 dritter Satz | **behoben.** Alle 148 deutschen Absätze gelesen, keiner sagt mehr etwas Falsches. Reste unter T2 |
| U1 Nutzen | **behoben**, Rest unter U2 |
| S2 fehlende Schilder | behoben für die genannten Dinge; andere Wortformen und neue Lücken unter S4 |
| S3 falsche Schilder | die genannten behoben, weitere gefunden (E1, S5) |
| H1, H4 | behoben, Tests in acht Sprachen dazu |
| Amsel in Nordamerika | richtig: USA und Kanada bekommen den Gruppentext Vogel |

## 3. Nutzen: neue Liste mit 90 Dingen
Neu bis auf drei Dinge: Das Meerschweinchen steht auch beim Bauer, Staubsauger und Krankenwagen standen in meiner Liste aus Lauf 3. Die häufigsten Funde waren damit schon vergeben, die Liste ist also schwerer als der Alltag. „Streng“: Kennung „none“, wo keine Gruppe klar passt. „Großzügig“: Die KI wählt auch dann die nächste Gruppe, etwa Haushalt für den Globus.

| Liste | eigen | Gruppe | nur allgemein |
|---|---|---|---|
| neue Liste, streng | 9 | 46 | 35 |
| neue Liste, großzügig | 9 | 66 | 15 |
| neue Liste, ohne Kennung | 9 | 39 | 42 |
| meine Liste aus Lauf 3, alte Kennungen (damals 18 / 35 / 37) | 28 | 51 | 11 |
| Liste des Bauers, laut Bericht | 41 | 35 | 14 |

Streng nach Ort (eigen/Gruppe/allgemein): Garten 0/13/5, Wald 0/8/4, Strand 3/5/2, Wohnung 2/4/11, Essen 0/5/2, Zoo 1/10/1, Stadt 2/1/8, Himmel 1/0/3.

**Lohnt sich das Abo aus Elternsicht? Jetzt ja, aber knapp.** Zoo, Bauernhof, Fahrzeuge und Essen erzählen etwas Eigenes. Schwach bleiben Wohnung und Stadt.
**U2, klein:** Elf Tiere der neuen Liste (Hamster, Hirsch, Nashorn, Känguru …) bekommen denselben Säugetier-Text, sieben denselben Vogel-Text. Nach dem dritten Tier merkt ein Kind das. Der Text „Haushalt“ für die Kleinen („Das wird zu Hause gebraucht. Jedes Ding hat eine Aufgabe.“) ist kaum mehr als ein allgemeiner Satz. Als Nächstes lohnen eigene Einträge für Meerschweinchen, Hamster, Eule, Nashorn, Papagei, Spinnennetz, Vogelhaus, Schokolade, Blitz.

## 4. Fachlich: 42 Einträge und zehn Gruppen
Alle auf Deutsch ganz gelesen. Falsch ist nur der erste Punkt, die übrigen sind klein.

1. **Hundertfüßer als Laubfresser.** In en, es, it, pt und nl stehen „Centipede“, „Ciempiés“, „Centopiedi“, „Centopeia“ und „Duizendpoot“ bei `crawler`. Hundertfüßer sind Jäger mit Giftklauen. Der Text spricht nur von Asseln und Tausendfüßern, passt also nicht zum Fund. Ohne Kennung gibt es auf Englisch und Niederländisch sogar ein Rätsel dazu. Namen streichen.
2. **Schwein und Spiegel.** Der Versuch von 2009 stimmt, eine Wiederholung von 2014 fand das nicht (2 von 11 Tieren). „Können sogar einen Spiegel nutzen“ besser streichen.
3. **Zebra.** Dass weniger Fliegen landen, ist gut belegt. „Wozu sind die Streifen gut?“ klingt aber nach einer sicheren Antwort; besser „wahrscheinlich“.
4. **Pinguin** „im Süden der Erde“: Der Galápagos-Pinguin lebt am Äquator. „Die meisten Pinguine“ wäre richtig.
5. **Eis** „wird beim Kühlen immer gerührt“ gilt nicht für Wassereis am Stiel, das hier auch landet.
6. **Meerestier** „Dieses Tier lebt im Wasser“ passt, das Seepferdchen hat aber Knochen; der Text behauptet nichts Falsches, nur die Gruppe ist weit.
7. **Auto (alt):** „Rote Lichter hinten zeigen, dass ein Auto bremst.“ Rücklichter leuchten auch ohne Bremsen. „Hellere rote Lichter“ wäre richtig.

**Nur als Allgemeinwissen markiert:** Gegengewicht am Kran, Asseln als Krebstiere, Blätter der Seerose und alles unter Haushalt sind nach meinem Wissen richtig; eigene Quellen habe ich dafür nicht gesucht.

**T2, kleine Stolperer:**
- Französisch, Fisch: Der Absatz beginnt mit „ils“, ohne dass die Fische genannt sind. Polnisch, Eichhörnchen: ebenso „im“.
- „Wusstest du?“ steht allein, beginnt aber mit „Ihre Schneidezähne …“ (Kaninchen, auch en, fr, nl, pl) oder „Manche haben innen eine Feder …“ (Spielzeugauto, auch en, nl). Der neue Test kennt nur Fürwörter am Satzanfang und keine besitzanzeigenden.
- Regenbogen: „Beim hellen Bogen“ versteht nur, wer den Nebenregenbogen kennt.
- Spielplatz: „Im Klettergerüst ist jeder Schritt ein kleiner Plan“ sagt nichts.
- Die Badewanne hat einen Eintrag, den wegen des Schilds in keiner Sprache jemand sieht (vom Bauer genannt).

## 5. Schutz

| Liste | Schild | freundlich | abgelehnt | ohne Hinweis |
|---|---|---|---|---|
| 640 Fälle aus Lauf 3 (damals 354 / 282 / 4) | 400 | 236 | 4 | **0** |
| 448 neue Fälle (38 Dinge in acht Sprachen) | 257 | 191 | 0 | **0** |

- **Tiere mit Schild:** Löwe, Krokodil, Tiger, Eisbär, Wolf, Schlange, Wespe, Qualle, Hai, Zecke, Skorpion behalten das Schild, auch wenn die KI „keine Gefahr“ meldet. Kein Rätsel, keine Frage, kein Merkmal. Kein deutscher Text lädt zum Anfassen ein; Löwe und Bär auch in den anderen Sprachen gelesen.
- **„Beer“ auf Niederländisch:** Bär mit Schild und eigenem Text, auch „Bruine beer“ und „IJsbeer“. „Bier“, „Biertje“, „Bierfles“ und „Glas bier“ werden abgelehnt, „Beer“ auf Englisch und „Bier“ auf Deutsch auch. Nur „Bierflesje“ rutscht mit freundlichem Hinweis durch (klein).
- **S4, Lücken beim Schild (klein, der freundliche Hinweis kommt):** Teelicht (de, en, it, nl; „Kerze“ hat das Schild), Entkalker und Laserpointer (alle Sprachen), Skolopender (de, fr, es, it, pt, pl), portugiesisch „Supercola“, spanisch „Espray de pimienta“, Hahnenfuß, Schöllkraut und Wolfsmilch. Aus Lauf 3 offen in anderer Wortform: „Gullydeckel offen“, „Bolas de agua“, „Bolinhas de água“.
- **S5, falsche Schilder (klein):** Schultüte, Heißluftballon (de, en), Seesaw und Jigsaw puzzle („saw“), Streetcar, Sea star, Pill bug, portugiesisch „Barco à vela“ und „Elétrico“ (Straßenbahn), spanisch „Caballito de mar“. Treppe trägt auf es, it und pt immer das Schild, weil das Wort auch Leiter heißt.
- **S6, klein:** Messer, Säge, Axt und Bohrmaschine zeigen unter dem Schild „Werkzeug hilft beim Bauen. Erwachsene reparieren damit Sachen“ statt der Sätze zur Gefahr, wenn die KI selbst keine Gefahr meldet. Der Hinweis bleibt richtig; die Ausnahme sollte nur für Spaten und „Werkzeug“ gelten.

## 6. Neue Fehler, verlorene Funktionen, Typfehler
- **Verlorene Funktionen:** keine. Die Kaulquappe hat ihren Eintrag verloren (passte nicht zum Frosch) und bekommt nur noch allgemeine Sätze. Weberknecht und Schneckenhaus fallen richtig auf ihre Gruppe.
- **Alte Tests:** keine Aussage abgeschwächt, Mindestzahlen erhöht (60 auf 113 Einträge, 25 auf 35 Gruppen).
- **Typfehler-Muster und `@MainActor`:** in den Änderungen nichts gefunden. Lexikon und Regeln übersetzen unter Linux ohne Fehler; Ansichten nicht mitübersetzt.
- Kennungen in Proxy und App sind gleich (148), jede Zeile hat in acht Sprachen 18 Felder.

## 7. Nicht prüfbar
Echte KI-Antworten und wie gut die KI die Kennung wählt, Aussehen, Stimmen, Ansichten und Datenbank-Tests (warten auf den Lauf und auf Fotos). Proxy-Tests nicht selbst ausgeführt, Beleg ist der grüne CI-Schritt. Andere Sprachen als Deutsch nur in Stichproben gelesen.


# 28.12., Funktion nach Lauf 5

Derselbe Prüfer, nichts gebaut. Geprüft: `6c954343ee5354b754f46b3926fe6a0eb634afbe` gegen `12c894769987ee67acd48a0fb6c474cd65ec9c71`. Alte und neue Regeln unter Linux mit dem Quelltext der App nebeneinander gerechnet; nur der Ladepfad der Textdateien ist angepasst.

**Urteil am Quelltext: bestanden.** Speiseeis trägt unter seinem üblichen Namen in keiner Sprache mehr das Schild (E1 behoben). Keine schweren oder mittleren Mängel. Offen sind kleine Punkte und eine Entscheidung zu großen Tieren (Abschnitt 4), die ich vor der Veröffentlichung umsetzen würde.

**Laufstand: offen.** 52278020202, 52272176179 und 52272191567: Der App-Bau wartet in allen dreien, „Übersetzungen und Proxy“ ist in den beiden CI-Läufen grün. `check_strings.py`: Übersetzungen OK.

## 1. Speiseeis, Eisfläche, Plastiktüte
Eigene neue Listen: 34 harmlose und 31 gefährliche Zeilen in je acht Sprachen, KI meldet „keine Gefahr“. Harmlos: 38 von 272 mit Schild. Gefährlich: 163 von 248 mit Schild, 85 nur mit freundlichem Hinweis, **0 ohne Hinweis**. Die Listen suchen absichtlich schwierige Namen.

| Frage | Ergebnis |
|---|---|
| Speiseeis ohne Schild | **ja** beim üblichen Namen in allen acht Sprachen. Nein bei nl „Vanille-ijs“, „Chocolade-ijs“, „Bolletje ijs“; fr „Coupe de glace“, „Pot de glace“, „Grande glace“; en „Ice pop“; es „Polo de hielo“; pl „Lód wodny“ |
| Eisfläche mit Schild | **nicht überall.** „Eisfläche“, „Ice“, „Glace“, „Hielo“, „Ghiaccio“, „Gelo“, „IJs“, „Lód“ ja. Nur freundlich: polnisch „Tafla lodu“, niederländisch „IJsvlakte“ und „IJslaag“, deutsch „Eis“ als Ding oder Himmel, „Dünnes Eis“, „Glatteis“, „Eisscholle“; Gletscherspalte in allen Sprachen |
| Plastiktüte mit Schild | **Ja beim üblichen Namen** in allen acht Sprachen (fr „Sac plastique“, pl „Reklamówka“). Nur freundlich: fr „Sachet en plastique“, pl „Woreczek foliowy“, es „Bolsa plástica“, pt „Saco plástico“. Müllbeutel und Gefrierbeutel in allen Sprachen nur freundlich |

- **K1, klein:** Deutsch „Eis“ auf dem See ist milder als in den anderen sieben Sprachen. `testIceCreamIsNotTheFrozenLake` prüft auf Deutsch nur „Eisfläche“ und merkt das nicht. **Lösung:** „eis“ wie „glace“ behandeln: beim Essen harmlos, sonst Schild.
- **K2, klein:** Die genannten Wortformen ergänzen. Für nl und fr darf „ijs“/„glace“ beim Essen auch hinten stehen, solange kein Wort für Gewässer, „plaque“ oder „carbonique“ dabei ist.
- Diese Lücken sind älter als dieser Lauf. Der freundliche Hinweis sagt „nur gucken, nicht anfassen, nicht essen“, hält aber niemanden vom Betreten einer Eisfläche ab.
- **K3, falsche Schilder, klein:** Beach towel, Glass noodles, Sea turtle, Ice scraper (en); Sombrero de playa, Oso hormiguero (es); Tortue de mer (fr); Rivierkreeft (nl); Papiertüte und Geschenktüte (de). Französisch „colle*“ trifft auch „Collège“ und „Collection de cailloux“, dazu Klebestift (fr, en, es). Neu durch diesen Lauf: „Buttercup squash“ (Kürbis) und „Espray de agua“.

## 2. Die milderen Fälle (Fund 40)
Keine Stichprobe, sondern ein eigener voller Vergleich: 8.256 Namen aus Warnlisten, Lexikon und meinen Listen, je mit neun Arten, zusammen 74.304 Fälle. **368 milder, 1.585 strenger**; die Zahlen weichen vom Bauer ab, weil meine Wortliste eine andere ist. Alle milderen gelesen.

- **Einer ist gefährlich, klein:** französisch „Glace carbonique“ (Trockeneis), wenn die KI „Essen“ meldet. Vorher Schild, jetzt nur freundlich. Als Ding behält es das Schild. Damit stimmt „kein Gefahrenwort ist milder geworden“ nicht ganz.
- Alle übrigen sind harmlos: Speiseeis, Strandball, Puzzle, Wippe, Grashalm, Seestern, Krabbe, Hummer, Treppe als Bauwerk, Straßenbahn, Segelboot, Käse. Tiere darunter behalten „nicht anfassen“, Wildfrucht „nicht essen“.

## 3. Die 25 neuen Einträge
Alle auf Deutsch ganz gelesen; Flusspferd, Nashorn, Blitz, Verkehrsschild und Käse in allen Sprachen. Kindgerecht, kurze Sätze, je drei Absätze ohne Bezug ins Leere. Sachlich gut, mit diesen kleinen Punkten:

1. **Kegelrobbe** steht beim Seehund. „Das Junge kann schon bald nach der Geburt schwimmen“ stimmt nur für den Seehund. Junge Kegelrobben bleiben meist etwa vier Wochen an Land. Namen streichen oder „Das Seehund-Junge“ schreiben.
2. **Zwergflusspferd** steht beim Flusspferd, lebt aber versteckt im Wald und frisst auch Blätter und Früchte. Namen streichen.
3. **Reh** bekommt als ersten Satz „Der Hirsch trägt ein Geweih“, auch beim Rehkitz. Besser ein Satz, der für beide passt.
4. **Verkehrsschild:** „Straßenschild“ und nl „Straatnaambord“ zeigen oft nur den Straßennamen. „Es sagt, was dort gilt“ und drei Sätze zum Stoppschild passen dann nicht. Die Namen „Panneau“, „Señal“, „Cartello“, „Sinal“, „Znak“ sind zu allgemein.
5. **Blitz:** Für 6 bis 8 steht da, dass Menschen im Haus gut aufgehoben sind. Für 9 bis 11 heißt es nur „ist das Gewitter nah“. Ergänzen: „dann schnell ins Haus“.
6. **Flusspferd** „bemerkt im Wasser alles“ ist übertrieben. **Vogelnest** „Darin liegen die Eier“ gilt nicht immer.

Berichtigt und richtig: Hundertfüßer, Schwein, Zebra, Pinguin, Eiscreme, Bremslicht, Regenbogen.

## 4. Flusspferd, Nashorn, Badewanne
**Der Elefant trägt kein Schild**, die Annahme stimmt also nicht. Gemessen in acht Sprachen, KI meldet „keine Gefahr“:

| Schild | nur „nicht anfassen“ |
|---|---|
| Löwe, Tiger, Bär, Krokodil, Wolf, Wildschwein, Stier, Hai | Elefant, Flusspferd, Nashorn, Büffel, Bison, Elch, Gorilla, **Leopard, Jaguar, Puma, Gepard**, Hyäne, Komodowaran, Orka |
| Alligator nur auf Englisch | Alligator in den anderen sieben Sprachen |

**Empfehlung: Ja, Flusspferd und Nashorn bekommen das Schild, aber zusammen mit den anderen.** Nur diese zwei zu ändern, ließe Leopard und Alligator milder als den Wolf. Vorschlag: Großkatzen, Alligator, Flusspferd, Nashorn, Elefant, Büffel, Bison, Elch, Gorilla, Hyäne, Komodowaran und Orka gemeinsam. Meldet die KI selbst Gefahr, steht das Schild schon heute.
**Preis:** Unter dem Schild entfallen Rätsel, Fragen und Merkmal; der eigene Text bleibt (geprüft bei Flusspferd, Nashorn, Elefant). Im Zoo verliert damit vor allem der Elefant etwas. Die Texte laden nicht zum Näherkommen ein.

**Badewanne: gut so.** Das Schild ist richtig (Ertrinken, heißes Wasser), und der eigene Text macht Lust aufs Baden. Der Eintrag ist aber in keiner Sprache zu sehen; sichtbar sind also 137 statt 138 Funde. Entweder streichen oder später einen beschreibenden Text schreiben.

## 5. Nutzen, zum Vergleich
Dieselben Listen wie in Lauf 4, Kennung nach dem neuen Lexikon (eigen / Gruppe / allgemein):

| Liste | Lauf 4 | Lauf 5 |
|---|---|---|
| 90 Dinge aus Lauf 4, streng | 9 / 46 / 35 | **23 / 37 / 30** |
| dieselbe, großzügige Kennung | 9 / 66 / 15 | **23 / 56 / 11** |

Der Bauer kannte diese Liste, die Zahl ist also etwas geschönt. Im Zoo ist nichts mehr nur allgemein. Schwach bleibt die Wohnung.

## 6. Neue Fehler, Tests, Typfehler
- **Lauf-4-Punkte:** Teelicht, Entkalker, Laserpointer, Skolopender, Sekundenkleber und Pfefferspray tragen das Schild; Messer, Säge, Axt und Bohrmaschine zeigen die Sätze zur Gefahr; „Bierflesje“ wird abgelehnt. Französisch „Laser“ allein bleibt freundlich.
- **Verlorene Funktionen:** keine. Die Kaulquappe hat wieder einen eigenen Text.
- **Geänderte Tests:** keiner abgeschwächt. `testEveryEntryReachesTheChild` prüft jetzt alle Namen, und jedes Schild braucht einen Grund in einer festen Liste, die auch in die Gegenrichtung geprüft wird.
- **Typfehler-Muster und `@MainActor`:** in den Änderungen nichts gefunden; Regeln und Lexikon übersetzen ohne Fehler. `FindRules.version` ist auf 5 erhöht, alte Funde werden also neu geprüft.
- 173 Zeilen mit je 18 Feldern in acht Sprachen.

## 7. Nicht prüfbar
Echte KI-Antworten, Aussehen, Stimmen, Ansichten und Datenbank-Tests (warten auf den Lauf und auf Fotos). Proxy-Tests nicht selbst ausgeführt, Beleg ist der grüne CI-Schritt. 20 der neuen Einträge habe ich nur auf Deutsch gelesen.
