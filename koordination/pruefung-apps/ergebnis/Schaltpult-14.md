# Schaltpult (Zapuno) – Ergebnis 14
- Zweig `claude/fernbedienung-leitbild`, Kopf **d2dbd706a**. App-Programm **e0b6a8a84** (Vorgänger-Chat), danach nur Tests (**ca524f3bb**) und Fotos. Kern und Proxy nicht geändert.
- **Runde 1** (`pruef-schaltpult14`, 6623454f2, Stand e0b6a8a84): Tests 52029872463 rot (226 Tests, 1 Fehler), Fotos 52030027087 rot.
- **Runde 2** (`pruef-schaltpult15`, e9f004533, Stand ca524f3bb): Tests 52100202373 grün (**226 Tests, 0 Fehler, 1 übersprungen**; welcher, zeigt das gekürzte Protokoll nicht), Fotos 52104230709 grün (ein Mac, voller Satz, 208 Bilder). Intel-Macs. Kern-Tests liefen nicht mit.
- Angesehen: alle 64 geänderten oder neuen Bilder, 23 davon neben der alten Fassung.

## Warum Runde 1 rot war
- **Test, nicht App.** `testUnlesbaresSchildKostetNichts` verlangte eine neue Anfrage an den Dienst für dasselbe Foto, das `testFotoWirdAusgewertetUndGezaehlt` kurz vorher schon ausgewertet hatte. Der Kern merkt sich Ergebnisse je Foto 14 Tage (`ResultCache.swift`, `AnalysisClient.swift:120-126`) und fragt dann mit Absicht nicht noch einmal. Hergeleitet aus Quelltext und Testfolge; dazu passt, dass der Test mit eigenem Foto durchläuft.
- Der Test hätte auch sonst nichts bewiesen: Ein gemerktes Ergebnis kostet nie etwas.
- **Änderung:** Jeder dieser Tests bekommt ein eigenes Foto (Kennung in der Ecke). Alle bisherigen Prüfungen bleiben, dazu neu: genau eine Anfrage. So fällt auf, wenn die Antwort gar nicht als Ergebnis ankam.
- **Fotos:** GitHub verlor beim Bauen nach 47 Minuten die Verbindung zum Mac („lost communication“). Ein Protokoll dazu gibt es nicht; ein Hinweis auf die App findet sich nicht.

T = Test, F = Foto, Q = am Quelltext gegengelesen.

| Punkt | Stand | Beleg |
|---|---|---|
| **X1** Sender davor | umgesetzt, nicht an echten Geräten | Ist der alte Sender nicht bekannt, wird der genannte weder gezeigt noch gemerkt. Nennt der Fernseher nur einen Namen, zählt er erst nach der vierten Antwort; 6 s später wird einmal still nachgesehen. Q `Store.swift` `follow`, T `testUnbekannterAlterSender`, `testLangsamNachDerAltenFernbedienung` |
| **X2** Unlesbares Schild | umgesetzt, **KI ungeprüft** | „Nicht erkannt“ statt „Wahrscheinlich“, mit „Dieser Versuch zählt nicht als Analyse.“ Gezählt wird nur, wenn ein Fernseher erkannt und Marke oder Modell sicher genug gelesen ist. Q `Guide.swift` `isRead`, T `testUnlesbaresSchildKostetNichts`, `testUrteilNurWennGelesen`, F 30n |
| **320 pt, größte Schrift: Suche** | umgesetzt | „Einstellungen öffnen“ ganz lesbar, Hauptknopf einzeilig, „Typenschild fotografieren“ sichtbar. F 85c, 85f |
| **Geräte** | umgesetzt | Zwei Geräte, „Fernseher hinzufügen“ und „Ich“ ohne Rollen; Name größer als die Angaben. F 55, 55a, T `testZweiGeraeteUndHinzufuegenOhneRollen` |
| **Bezahlseite** | umgesetzt | „Ein Fernseher bleibt gratis.“ oben, beide Vorteile ganz, Preis im Knopf, „Wiederherstellen“ sichtbar. F 53, 87, 87a, T `testPreiseBedingungenUndBeideVorteile` |
| **Tastatur** | umgesetzt | Titel einzeilig, Luft unter der letzten Reihe. F 57, 86c, 86e |
| **Pult auf 320 × 568** | umgesetzt | Untere Reihe etwas höher, Luft bis zum Rand. F 81, 81a, 81c, 82b, 82j |
| **Beispiel** | umgesetzt | Das Modell ist der größte Text, „Beispiel“ klein und blau darüber. F 11, 31, 55b |
| **Plus und Minus** | umgesetzt | Stehen aus und ohne Verbindung auf derselben Achse wie im Betrieb. F 06, 22c, T `testPlusUndMinusSpringenNicht` |

## Offen
- **F 03 (Apps) ist als Bild unbrauchbar:** Der große Fernseher ist fast unsichtbar. Vermutlich mitten im Einblenden aufgenommen (langsamer Mac): `AppsView` ist seit Runde 13 unverändert, und 03a, 86a und 95 aus demselben Lauf gleichen den alten Bildern. Bewiesen ist das nicht. Vor einer blinden Benotung 03 neu aufnehmen (Auswahl `03-`) oder weglassen.
- **Rest von X1:** Wurde mit der alten Fernbedienung umgeschaltet und braucht der Fernseher länger als etwa 1,8 s, kann kurz der falsche Sendername stehen. Die stille Nachfrage berichtigt nur das Gemerkte, nicht die Anzeige.
- 320 × 568, größte Schrift: Der Kaufknopf endet knapp über dem unteren Rand (F 87, 87a), wie schon in Runde 13.
- „Dieser Versuch zählt nicht als Analyse.“ ist ein Satz des Kerns; „Foto“ wäre verständlicher. Nicht geändert.

## Nicht umgesetzt aus den Design-Aufgaben Runde 13
Dunkler Fernseher heller bei geöffneter App (P1 D4), Punkt mit Spur beim Pfeil (P2 D6), Apps als kleine Fernseher (P3 D1), Zeichen erscheinen beim Code im Fernseher (P1 D6, zweiter Teil), „Groß“ statt „Große Tasten“ (P1 D3). Eine Begründung des Vorgänger-Chats liegt mir nicht vor.

## Nicht geprüft
Echte Fernseher, echte iOS-Erlaubnis, echte KI-Auswertung, VoiceOver, Wischgesten, echter Kauf. Übersetzungen nicht von Muttersprachlern gelesen. Neue Noten gibt es nicht.
