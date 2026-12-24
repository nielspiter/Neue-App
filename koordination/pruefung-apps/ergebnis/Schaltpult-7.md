# Schaltpult (Zapuno) – Ergebnis 7
- Zweig `claude/fernbedienung-leitbild`. Kern (`Packages/`) nicht geändert.
- Programmstand: **3091107f7**. Danach nur Bildschirmfotos (Kopf des Zweigs ca8a942cd).
- **Bau und Tests:** Lauf 51457986318 grün, 134 Tests, 0 Fehler. Prüfstand a08088416 auf `claude/pruef-schaltpult7j`; anders als der App-Stand sind nur `scripts/aktive_apps.txt` und die Mac-Sorte in den zwei Ablaufdateien (Intel-Mac wegen Mac-Mangel).
- **Fotos:** 129 Bilder, alle angesehen. Voller Satz aus Lauf 51436453235 vom Stand davor (984476158; dessen Prüflauf 51436278974 war auch grün), 12 von den Korrekturen berührte neu aus Lauf 51458144803 vom letzten Stand (erster Anlauf: Mac verlor die Verbindung). Dazwischen geändert: Luft auf „Apps“, weiche Kante in „Ich“ und „Was Zapuno speichert“, „Google TV“ bricht nicht mehr um.
- Bild 22 (Blatt) ist aus `docs/screenshots` gelöscht. Kein gesehener Mangel ist offen.

T = Test, F = Foto, Q = nur am Quelltext. Pfade unter `Apps/Schaltpult/Sources/`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Q1 | umgesetzt | `ai.1`, Kamera-Satz, iOS-Kamera-Abfrage, `STORE.md` in 8 Sprachen, Netzseiten in de/en: überall Foto, Sprache, Land, zufällige Kennung. T `testVorDemFotoStehtAllesWasGesendetWird` (kein „nur/only“, alle vier Angaben genannt); F 30, 30a, 41 | `STORE.md` und Netzseiten nur gelesen, kein Test. Name, Anschrift, E-Mail bleiben Platzhalter |
| Q2 | umgesetzt | Gesperrter Druck zeigt und sagt „Einen Moment“, nicht mehr „gesendet“. T `testLangsameLeitungSendetNurEinmal` | VoiceOver nicht gehört, nur der übergebene Satz geprüft |
| Q3 | umgesetzt | Leitung bricht nach dem Senden ab: Umschalter warten 3 s (Roku, Sony, Samsung, Google TV). T `testAbrissNachDemSenden` gegen nachgebauten Roku | Sony, Samsung, Google TV nur Q. Ein Roku ohne jede Antwort (Zeitablauf) zählt auch als „vielleicht angekommen“ |
| Q4 | umgesetzt | Fragt nach „Aus“ auch weiter, wenn er ganz aus dem WLAN verschwindet und nach der Rückkehr in die App. T `testNachAusGanzWegUndWiederDa` | – |
| Q5 | umgesetzt | Abgelehnte Testtaste bleibt „nicht unterstützt“, der Knopf testet erneut. T `testPhilipsLehntDieTesttasteAb` | – |
| Q6 | umgesetzt, ein Rest | Alles genannt in „Was Zapuno speichert“ und auf der Datenschutzseite. „Alle Daten löschen“ nimmt jetzt auch Sprache, zufällige Kennung und Google-TV-Ausweis mit (`LocalData` in `MeView.swift`, `ATVIdentity.remove`). T `testAllesLoeschen` | Die Zahl der benutzten Gratis-Prüfungen bleibt absichtlich (Kern); das steht in der Rückfrage. Ob der Test-Simulator einen Schlüsselbund hatte, ist im Protokoll nicht zu sehen: Löschen von Kennung und Ausweis am Gerät prüfen |
| Q7 | umgesetzt | mit D3 | – |
| D1 | umgesetzt | „Ein“ (blau, Mitte und große Taste) nur beim Beispiel-Fernseher, denn nur den kann Zapuno sicher einschalten. LG und Philips: keine Taste, „Am Fernseher einschalten“. Umschalter unverändert „Ein / Aus“. Blatt 22 samt Text und Foto entfernt, Tests ersetzt. F 22a–22h, 50a, 50b, 70a, 82b, 82c, 93a, 93c | Auf iPhones unter 750 pt Höhe steht der Satz im gezeichneten Fernseher statt darunter: dort ist kein Platz |
| D2 | umgesetzt | Fernseher mittig 224 × 138, Name darunter. App-Name erst nach Annahme, sonst der Fehlersatz. T `testAppNameErstNachDemSenden`; F 03, 03a, 95, 95a, 68a, 86a | Das Gleiten (0,35 s) ist nicht gesehen, nur Anfang und Ende. App-Tasten 96 statt 80 pt hoch, damit keine Leerfläche über 80 pt bleibt. Größte Schrift: kleine Fassung (54) |
| D3 | umgesetzt | 85 zeigt alle drei Zeilen, 44 die ganze Anleitung; sonst 32 pt weiche Ausblendung ohne Linie. F 44, 53, 56, 60a, 68b, 68c, 85, 85a, 87 | – |
| D4 | umgesetzt | F 13, 43, 57, 68, 76, 86, 93b | Zwei Zeilen („Abspielen / Pause“): Reihe sitzt rund 8 pt höher |
| D5 | umgesetzt | „Google TV – z. B. viele Geräte von TCL und Xiaomi“. F 29, 60a, 68b | Hisense weggelassen: in Europa meist mit eigenem System (VIDAA). TCL und Xiaomi aus Wissen, nicht am Gerät belegt, darum „viele“ |
| D6 | umgesetzt | T `testNamenUndPunkte`; F 55, 58, 86b | Bei 320 pt und größter Schrift darf der Kaufname umbrechen, wenn er sonst mitten im Wort risse |

## Ein/Aus: die Tabelle
**LG, Philips (können nur ausschalten)**

| Lage | gesendet | zu sehen danach |
|---|---|---|
| an oder unbekannt, Druck | erst Frage „bist du an?“, dann Aus | nach Annahme: grau, „Am Fernseher einschalten“, keine Taste |
| dasselbe, aber er meldet „aus“ | nichts | sofort derselbe Satz |
| Doppeldruck, langsame Leitung | nichts Zweites | „Einen Moment“, dann der Satz |
| beim Öffnen der App schon aus | nur die Frage | der Satz |
| aus, dann mit der Original-Fernbedienung ein, er gibt Auskunft | alle 10 s die Frage | volles Pult mit „Aus“, ohne Druck |
| dasselbe, er gibt **keine** Auskunft | alle 10 s die Frage | volles Pult nach der ersten Frage, spätestens nach 10 s |
| dasselbe, der Nutzer drückt vorher eine graue Taste | die Taste, dann die Frage | volles Pult sofort, außer er meldet „aus“ |
| verschwindet nach „Aus“ aus dem WLAN | alle 10 s die Frage | „Keine Verbindung“ mit „Prüfen“; volles Pult, sobald er wieder da ist |
| graue Taste scheitert | – | „Prüfen“ bzw. „Koppeln“, „Aus“ ist zurück |
| Taste davor scheitert oder „Aus“ scheitert | nichts bzw. Fehlersatz | „Aus“, nächster Druck sendet |
| Rückkehr aus dem Hintergrund | nur die Frage | je nach Antwort; keine Auskunft: volles Pult |

Grenze: Gibt er keine Auskunft und ist wirklich aus, wird das Pult nach 10 s trotzdem wieder farbig (wie bisher). Das ist der Preis dafür, dass niemand feststeckt.

**Samsung, Sony, Roku, Google TV (ein Befehl schaltet um):** immer „Ein / Aus“.

| Lage | gesendet |
|---|---|
| Druck, Zustand egal | Umschalten |
| noch unterwegs oder bis 3 s nach dem Senden | nichts, „Einen Moment“ |
| Leitung brach nach dem Senden ab, oder Abbruch durch Hintergrund | vielleicht angekommen, darum 3 s Pause |
| nie eine Verbindung | nichts, nächster Druck sendet sofort |

**Beispiel-Fernseher:** „Aus“ schaltet aus, blaues „Ein“ schaltet ein.

## Geänderte Tests
123 → 134, kein Name verschwunden. Geändert, weil Blatt 22 entfällt: `testAusWirktImmerWieder`, `testDoppeltipp`, `testGemeldetesAusBleibtBisErWiederAnIst`, `testKeinZweitesAusInBereitschaft`, `testDruck` (prüft jetzt den Satz und zusätzlich, dass „Ein“ nur steht, wo es geht). Der gesperrte Druck wird auf „Einen Moment“ geprüft.
Am Zustandsautomaten geändert ist nur eine Regel: Ein Druck auf die eben verschwundene Taste hebt „aus“ nicht mehr auf. Das tun Auskunft, andere Taste oder Rückkehr.

## Zu entscheiden oder zu wissen
- Die zufällige Kennung begrenzt im Vermittlungsserver die Abfragen je Gerät. Wer „Alle Daten löschen“ wählt, bekommt eine neue und damit ein neues Kontingent. Die Gratis-Zahl bleibt davon unberührt.
- In der Datenschutzerklärung fehlen weiter Rechtsgrundlage, Speicherdauer und Übermittlung in die USA (nichts erfunden).

## Nicht geprüft
Kein echter Fernseher, kein echtes iPhone, kein VoiceOver, kein Tastgefühl, keine Bewegung, kein echter Kauf. Neue Übersetzungen nicht von Muttersprachlern gelesen.
