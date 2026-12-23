# Schaltpult (Zapuno) – Ergebnis 4: neue Oberfläche „Form und Farbe“ (B3)
- Zweig `claude/fernbedienung-leitbild`, letzter Commit `9252449da`. Kern (`Packages/`) nicht geändert.
- **Letzter Stand übersetzt und getestet:** CI-Lauf 51310373989 grün, 90 Tests, 0 Fehler (Prüfstand `e453955ba` = `9252449da`).
- Fotos: 79 Stück unter `docs/screenshots/Schaltpult-*.jpg` auf dem App-Zweig, aus drei Läufen: 51279930285 (Teil 2), 51291979781 (Teil 1), 51299124794 (nach den Korrekturen). Danach noch einmal nur 69a in Lauf 51317603242 (Bild auf `claude/pruef-schaltpult`).
- Es wurde mehr als ein Mac-Lauf: zwei Läufe scheiterten am Übersetzen (ein Name im Pult, zwei Zeilen in einem alten Test), einer an einem Test (drei Wörter um Haaresbreite zu breit für die Mitte des Pults, danach behoben). Mehrere Anläufe bekamen keinen Mac. Abgebrochen wurden nur eigene Läufe.

## Funktionsliste: vorher (Stand e8a805760) → nachher
Beleg „T“ = Test, „F“ = Foto, „Q“ = nur am Quelltext geprüft.

| Funktion vorher | Nachher | Beleg |
|---|---|---|
| Ein/Aus | Pult-Kopf und Tafel; Wort „Aus“ bei LG/Philips, sonst „Ein / Aus“ | T `testTastenSagenWasSieTun`, F 01, 02 |
| Hinweis, dass Einschalten nicht geht | Blatt nach „Aus“ bzw. bei ausgeschaltetem Gerät | T `testNachAus…`, `testScheitertAus…`, F 22 |
| Pfeile mit Festhalten (0,18 s), OK | Ring, ganze Viertel; Festhalten unverändert | Q, F 01 |
| Zurück, Home, Quelle | Ecktasten; „Home“ heißt „Start“; Roku: „HDMI 1“ statt „Quelle“, weil der Befehl genau das tut | T, F 01, 62 |
| Lautstärke: tippen, schieben, echter Wert | Ton-Säule; neu: Festhalten wiederholt | T `SchiebenTests`, `testLautstaerkeZeigtDenEchtenWert` |
| Stumm | Pille; „Ton an“ nur, wenn der Fernseher „stumm“ meldet | T `testTonAnNurWennGemeldet`, F 21 |
| Sender vor/zurück mit Festhalten | Sender-Säule und Tafel | F 01, 02 |
| Ziffern, Info, Menü, Farbtasten (nicht Roku) | „Ziffern“; dort bleiben Zurück und Start erreichbar | F 33, 71 |
| Tastatur öffnen, Text senden, „Gesendet“ erst nach Annahme | Seite Tastatur | T `testGesendetNurWennAngenommen`, F 13 |
| Hinweis Google TV / Sony, Philips ohne Text | dieselben Sätze | Q |
| Wischfläche (Wischen = Pfeil, Tippen = OK), Ton, Stumm, Zurück, Home | gleich, dazu Pfeile am Rand antippbar | F 13, 43 |
| Abspielen / Pause (hielt bei Google TV, Samsung, LG, Sony nie an) | Roku, Philips, Google TV: eine Taste, die umschaltet; Samsung, LG, Sony: zwei Tasten „Abspielen“ und „Pause“ | T `testAbspielenKannAnhalten`, F 13, 43 |
| Umriss spiegelt jede Taste 2 s | gleich; in Ruhe die drei Formen statt des Gerätenamens | T `UmrissTests`, F 01, 20, 35 |
| Gerät wechseln (Menü am Namen), Prüfen, Hinzufügen | Name öffnet Geräte: auswählen, hinzufügen; Prüfen über die Mitte (ohne Verbindung) und „Ich“ | F 04, 06, 14 |
| Tafel: Aus, Leiser/Lauter, Sender, 3 Lieblingssender, Schloss (2 s) | gleich; ein leeres Feld ist gesperrt unsichtbar, vorher sofort einrichtbar (Vorgabe) | F 02, 36, 37 |
| Lieblingssender ändern (Name, Nummer) | gleich, nach dem Entsperren | T `testLieblingssenderAltUndNeu` |
| Apps: Liste, Start, zuletzt geöffnete, Reihenfolge ändern, Google-TV-Hinweis | gleich; feste Reihenfolge, die zuletzt geöffnete ist an ihrem Platz markiert | T `testGeoeffneteAppBleibtAnIhremPlatz`, F 03 |
| Apps fehlt bei Sony, Philips | gleich | T `testAppsNurWoEsAppsGibt` |
| Suche im WLAN, erwartete Marke zuerst | Suchseite mit drei Zuständen, „Jetzt ist er an“ startet neu | T `SucheTests`, F 05, 25, 26 |
| Treffer verbinden; bekannter Fernseher mit neuer Adresse; Rückfrage „Ist das …?“ | gleich | T `NeueAdresseTests`, F 27, 38 |
| Zulassen/Akzeptieren, Abbrechen | eigene Seite; bei Misserfolg Seite mit Grund und „Noch einmal versuchen“ | T `NeuKoppelnTests`, F 09, 39 |
| Code Google TV, Vorab-Schlüssel Sony | eigene Seite; falsch: Felder leer, Satz darunter | F 10, 40 |
| Adresse eingeben | eigene Seite, Komma wird Punkt | T `testKommaWirdPunkt`, F 28 |
| Beispiel-Fernseher | auf „Nichts gefunden“ und bei den Treffern; nicht mehr schon während der Suche | T, F 26 |
| Umbenennen, Neu koppeln, Entfernen | „···“ am Gerät; Neu koppeln auch in der Mitte des Pults | F 04, 23 |
| Neue Adresse bei offener App (Rückkehr, gescheiterte Taste) | unverändert | T `WiederfindenTests` |
| Verbindung prüfen, 4 Punkte, nächster Schritt | gleich; ein Satz nur am gescheiterten Punkt; bei fehlender Kopplung ist der Knopf „Neu koppeln“ | T `testConnectionCheck…`, F 12, 32 |
| Einstell-Schritte je Marke (in der Prüfung und beim Typenschild) | beim Typenschild aufklappbar für Samsung, Roku, Sony, Philips; in der Prüfung entfallen (Vorgabe: nur ein Satz) | F 11 |
| Typenschild: Zustimmung, Kamera, Urteil, Gründe, neues Foto, Suche | gleich, neu gestaltet | F 11, 30, 31 |
| 3 Gratis-Prüfungen, dann Bezahlseite | jetzt immer dieselbe Bezahlseite (vorher dort die des Kerns) | Q |
| Kauf einmalig/jährlich, Wiederherstellen, Bedingungen, Datenschutz, Test-Freischaltung | gleich | T `testKaeufeHeissenWieVorher`, F 07, 42 |
| Ein Fernseher gratis, zweiter führt zur Bezahlseite | gleich | T |
| „Ich“: Sprache, Prüfen, Datenblatt, Kaufstand, Wiederherstellen, Kündigen, Zustimmung zurücknehmen, Datenschutz des Dienstes, Hilfe, Begrüßung, alles löschen, Rechtliches, Version (7× Tippen: Testzugang) | alles da; „Abo“ nur, wenn eines läuft (auch neben einem Einmalkauf) | T `testKaufzustand`, F 14 |
| „Ich“: Verweis auf die iPhone-Einstellungen für die Sprache | entfällt, die Sprachauswahl steht direkt darüber in der App | – |
| Begrüßung, Marke, Preis vor dem Start | zwei eigene Seiten, beide Preise mit Zeitraum | F 08, 29 |

## Vorgabe und Mängel
| Punkt | Stand | Beleg |
|---|---|---|
| Pult, Ziffern, Tafel, Apps, Suche, Geräte, Koppeln, Typenschild, Prüfen, Tastatur, Begrüßung, Ich, Bezahlseite nach B3 | umgesetzt | Fotos 01–43 neben B3, B3-rest gehalten |
| Apps: feste Reihenfolge, zuletzt geöffnete ruhig markiert, nichts doppelt | umgesetzt | F 03, 54, 95; T |
| S1 falscher Satz ohne Fernseher | umgesetzt | eigener Fehler `.noTV`; T `testOhneFernseher`. Ohne Fernseher steht statt des Pults die Suche |
| S2 langsamer Samsung | umgesetzt | erst „Keine Antwort in der Zeit“, beim zweiten Schweigen „koppeln“; T `testSamsungSchweigtErstNurLangsam`; am Gerät offen |
| S3 Abbruch während der 45 s | umgesetzt | Schlüssel bleibt liegen, wird erst bei Erfolg ersetzt; T `testNeuKoppelnUebergehtDenSchluessel` |
| Adresse mit Komma | umgesetzt | T `testKommaWirdPunkt`; F 28 zeigt die Tastatur mit Komma |
| Play/Pause | umgesetzt | Philips „PlayPause“ und Google TV 85 aus öffentlichen Tastenlisten, nicht am Gerät geprüft |
| Alte Daten und Käufe bleiben | umgesetzt | T `AlteDatenTests` (Liste, Auswahl, App-Reihenfolge, letzte App, Lieblingssender, Kauf-Kennungen, Einstieg) |
| Weiß nur, was gesendet wurde | umgesetzt | Ruhezeichen statt Programm, „Ton an“ und Zahl nur nach Meldung, „verbunden“ (VoiceOver) nur nach Antwort |
| Tippflächen ≥ 44 pt, nichts überlappt | umgesetzt | T `MasseTests` für 9 Größen je mit normaler und größter Schrift; gilt für Pult und Tafel, die übrigen Seiten nur am Quelltext |
| Größte Schrift | umgesetzt | F 50–62, 69a, 69b. Auf den rollenden Seiten wächst der Text höchstens 2,2-fach, Titel bis 44 (Vorgabe: „voll“), sonst brächen Wörter mitten durch |
| Lange Wörter pl, fr, nl | umgesetzt | T `testTastenwoerterPassen` (8 Sprachen); F 61, 62, 70–80. Passt ein Wort nicht neben sein Zeichen (nl „Toetsenbord“), steht es darunter; lange „Encender / Apagar“ zweizeilig |
| Kleines iPhone | teilweise | Maße 375 × 667 als Ausschnitt fotografiert (F 63–69b), kein echtes kleines Gerät und kein eigener Simulator |
| iPad | teilweise | Regel „393 breit, mittig“ gebaut und gerechnet; die App läuft dort als iPhone-App, kein Foto |
| Dunkel | umgesetzt | F 90–98 |
| Haptik, VoiceOver, „Bewegung reduzieren“, Unterscheiden ohne Farbe | umgesetzt, nicht erlebt | nur Zuordnung der Tastgefühle getestet; Rest am Quelltext |
| Bewegungen (Pfeil gleitet, Bild fällt zusammen, Scheibe wandert) | umgesetzt, nicht erlebt | auf Fotos nicht zu sehen; „Scheibe rückt vor dem Öffnen des Pults in die Mitte“ nur beim Fund, nicht als eigene Bewegung |
| Preise aus dem Shop mit Zeitraum | umgesetzt | F 07, 42, 53, 73, 97; auf Fotos Beispielpreise |
| Kündigen erreichbar | umgesetzt | erscheint nur mit laufendem Jahresabo, auch neben einem Einmalkauf; Zustand nicht fotografiert |
| Texte in 8 Sprachen | umgesetzt | `check_strings.py` ohne Fehler; Übersetzungen nicht von Muttersprachlern gelesen |
| Symbol hell, dunkel, einfarbig | umgesetzt | eingebaut und übersetzt; auf dem Startbildschirm nicht angesehen. Das alte liegt in `Apps/Schaltpult/store/altes-symbol/` |
| Altes Aussehen entfernt | umgesetzt | Leiste, grüne Farben, alte Bausteine und Texte gelöscht; alte Fotos ersetzt |
| KI-Hinweis „kurze ganze Sätze“ und Beispieltexte | umgesetzt | `proxy/…/schaltpult.ts` (94 Tests ok), wirkt erst nach Veröffentlichung des Vermittlers; ein bestehender Vermittler antwortet bis dahin wie bisher |

## Eigene Entscheidungen
- Kleine Fehlersätze gekürzt („Kennt diese Taste nicht.“), damit sie in zwei Zeilen unter den Fernseher passen; lange kommen als Blatt.
- Lehnt Samsung oder Sony ab, heißt die Mitte „Koppeln“ (dort betrifft es immer die ganze Verbindung), bei LG steht nur kurz der Satz.
- Geänderte Tests: „zuletzt geöffnete zuerst“ prüft jetzt das Gegenteil (neue Vorgabe); die Prüfung eines gelöschten Merkmals („Marke bestätigt Tasten“) entfiel. Sonst nur umbenannte Aufrufe.

## Leeres Bildschirmfoto (Lauf 51291979781, Teil 1), Messzeilen wörtlich
```
##[warning]Leeres Bildschirmfoto Schaltpult-05-suche (-shotStage 2): App läuft, Ansicht bleibt leer
Leeres Foto Schaltpult-05-suche: Rechenlast der App (Prozent, Laufzeit):   3.6   0:01.90
806 Thread_24918   DispatchQueue_1: com.apple.main-thread  (serial)
 … 806 __CFRunLoopServiceMachPort → mach_msg2_trap  (in libsystem_kernel.dylib) + 8
Schaltpult-05-suche: nach frischem Start gefüllt
```
Die App rechnete nicht, sie wartete; nach dem Neustart war das Bild da. In den übrigen Foto-Läufen trat es nicht auf. Ursache nicht geklärt.

## Nicht gebaut, getestet oder angesehen
- Kein echter Fernseher (alle Marken), kein echtes iPhone, kein VoiceOver, kein echter Kauf.
- Kamera und Wartebild (aus dem Kern, jetzt mit blauem Akzent) sind nicht fotografiert.
- Nach den letzten Korrekturen nicht neu fotografiert: 77 (Bezahlseite fr, fehlt deshalb) und die Bilder 29, 33–41, 51, 59–65, 71–79, 90–98, deren Seiten sich nicht sichtbar geändert haben; 69a im App-Zweig ist noch die Fassung ohne das Wort „Ton“.
- Vergrößerte Anzeige auf dem iPhone SE (320 pt breit): nicht gerechnet, dort kann es eng werden.
- Hilfszweig `claude/pruef-schaltpult-b` (nur zum Ansehen der Fotos) ließ sich nicht löschen (403); er kann weg.
