# JagdKarte · Durchsicht des Stands 2f57862a8 (21.12.2026, fremder Unter-Agent, für den Jagd-Karte-Chat)
Keine vollständige Nachprüfung: Quelltext und CI-Lauf 50927045073 (grün, 15 Tests), Bilder noch nicht gesehen (Foto-Lauf 50927059105).
**Bearbeiter bleibt der Jagd-Karte-Chat.** Der Chat „Alle Apps zu TestFlight (Konto 2)“ pusht nicht auf jagdkarte-leitbild.

Offene Lücken, in dieser Reihenfolge:
1. **Datenschutz:** Ohne Revier geht der gerundete eigene Standort an Apple Wetter. Der App-Text sagt „nur der Ort deines Reviers“; docs/jagdkarte/privacy.html nennt Apple Wetter nicht.
2. **P2 halb:** Außerhalb der Karte zählt weiter zuerst der eigene Standort (Abschuss vom Sofa landet zu Hause); Bearbeiten mit Sitz „keiner“ springt dorthin; die Ortswahl nimmt auch die Mitte einer Landkarte an.
3. **P1 halb:** SitView.swift setzt `date` nur einmal; bei offener App veralten Restzeit und „Heute“.
4. **P4 halb:** Wind heute von Hand gesetzt → keine Vorhersage für morgen.
5. **D1/D3/D4 halb:** heller Kartengrund #EEF3F1 fehlt; Namen überdecken sich nah herangezoomt; Hauptknopf heißt „Abschuss hier“ statt „Hier ansitzen“.
P3, P6, P7, D2, D5, D6 im Quelltext umgesetzt; P5 braucht den Inhaber.

Zum Übernehmen: Zweig `claude/z2-jagdkarte-zweitfassung` (Commit 34afb0d25) schließt diese Lücken laut Bauer, wurde aber **nie kompiliert**.
testflight.yml auf hebc7k fehlt weiter der Schritt „Berechtigungen ins Archiv eintragen“ (Apple Wetter).

## Lauf 4 (22.12.2026) – frischer Prüfer, blind benotet, Stand 308bb2d7d
Noten vorher (R3) 8/7/8/7/6 → Lauf 4 blind: **8/7/8/7/6**. Durchgefallen: P2 (Sitz im Formular änderte den Ort nicht), L2, D3, D13, D14, D16; Kern D7/D10. Neue Aufgaben D18–D23.
Umgesetzt in 6877e5213 (+308bb2d7d Datenschutz): P2, L2 (Kartenmitte nur bis ~5 km), D18 Windfahne-Markenzeichen, D19, D20, D21, D23, D13/D14 Abstände, D16; STORE.md Apple-Wetter-Text. Offen: CI, Fotos (inkl. Dunkelserie D22), Lauf 5 mit neuem Prüfer.
Bericht Lauf 4: siehe unten.

# Lauf 4, 22.12.2026, Stand 308bb2d7d
VentoMap (Apps/JagdKarte), Zweig claude/jagdkarte-leitbild. CI 50958651921 grün (8175744ff); 308bb2d7d ohne CI. Nur gelesen.
Bilder: hell = a75c131b9/63a1a89ce (aktuell). **9-*-dunkel = 439e2d007, vor D13–D17 → veraltet.** 8-bezahlseite (DE) = 20.12.

## (b) Noten (nur Bilder, Maßstab Cal AI/Flighty)
| Achse | Note | Begründung |
|---|---|---|
| leicht/modern | 8 | Kühlgrau #F2F2F7 + weiße Karten, SF Pro, ein schwarzer Hauptknopf (3-karte-sitz, 4-abschuss, 2-plan). Minus: schwerer 64-pt-+-Kreis in Schwarz, dazu Gelb-Kreis im Wind-Kopf und Gold-Symbol = drei Gewichte oben/unten (3-karte); 48 pt Leerstreifen Segment→Karte (5-strecke). |
| menschlich statt KI | 7 | Jägersprache echt: „Büchsenlicht bis 16:00“, „Gewicht (aufgebr.)“, „Überläufer“, „Besser bei W oder NW“ (3-karte-sitz, 4-abschuss, 5-strecke). Minus: Begrüßung = Häkchenliste + Verlaufssymbol Braun→Gold (1-begruessung, Baukasten); Plan = nackte 1–4-Liste über 150 pt Leere (2-plan). |
| eigenständig | 8 | Geruchsfahnen je Sitz + ✓/≋/✕ am Namen (3-karte) und Kompass mit Büchsenlicht-Bogen (6-ansitz) gibt es so weder bei onX Hunt (Wind als Flächen-Overlay, dunkel/orange) noch bei Jagdgefährte/Waidly (grüne Listen/Formulare). Minus: Marke selbst ist nur SF-„map“-Glyphe im Gold-Verlauf (1-begruessung, 8-bezahlseite); Wind-Kopf nutzt SF-„wind“ im gelben Kreis (3-karte) statt der eigenen Fahne. |
| Klarheit | 7 | Ein Satz „SW 3 · 2 Sitze passen heute · Stand 9:41“ (3-karte) und „Bester Sitz Dickungsrand ✓ passt“ (6-ansitz) sofort lesbar. Minus: „Kirrung Buche“ läuft in den Auswahlring von Bachsitz (3-karte-sitz); vier Farben auf der Karte (Grün/Rot/Gold/Gelb) ohne Legende; im Ansitz über dem Falz nur ein Sitz (6-ansitz). |
| Handwerk | 6 | Dunkelserie veraltet: „Stand / 9:41“-Waise (9-ansitz-dunkel), Kirrung/Kamera ohne Namen (9-karte-dunkel), Olivfläche im Revier-Bildchen (9-ich-dunkel); 2 Fußnoten + Trennung „dei-nes“ (7-ich); Fußzeile 3 Zeilen beginnend mit „·“ (5-strecke); 80 pt Lücke Kopf→„Welches Wild?“ und Pillen-„Abbrechen“ mit Schatten (4-abschuss); dritte Tarifzeile vom Fuß abgeschnitten (8-bezahlseite, L-fr-8; Baukasten). |

## D-Aufgaben
**JagdKarte-D18 Markenzeichen „Windfahne“** (3-karte, 6-ansitz) · Stört: gelber 48-pt-Kreis #FFC400 mit SF-„wind“ = Wetter-App-Standard, nicht die eigene Fahne. · Lösung: 44 pt Kreis #FFFFFF, Rand 1 pt #E5E5EA; darin Fahne 40°-Keil #1F6B4A 28 %/60 % in Geruchsrichtung + Mittelpunkt 6 pt #1C1C1E, dreht mit dem Wind; dieselbe Form 32 pt in den Sitzkacheln unten und als Bild auf 2-plan; Gelb nur noch am Büchsenlicht-Bogen. · Abnahme: neues 3-karte zeigt im Kopf dieselbe Fahnenform wie an den Sitzen, kein gelber Kreis.
**JagdKarte-D19 Kartennamen kollisionsfrei** (3-karte-sitz, 3-karte) · Stört: „Kirrung Buche“ endet im gestrichelten Ring von Bachsitz; Abstand Name→Pin < 4 pt. · Lösung: Namen von Nicht-Sitzen 11 pt unter dem Pin statt rechts; bei Überlappung mit Sitz-Pin/Auswahlring (Ring 56 pt) Name ausblenden; Mindestabstand 6 pt. · Abnahme: neues 3-karte-sitz, kein Text berührt Pin oder Ring.
**JagdKarte-D20 Eine Akzentfarbe** (3-karte, 4-plus, 6-ansitz) · Stört: Gelb #FFC400 (Kopf, Bogen), Gold #B8860B (Abschuss-Symbol), Ocker #C98200 (knapp) = drei Gelbtöne. · Lösung: Marke/Akzent #1F6B4A; Ampel nur Grün #1F6B4A, Ocker #C98200, Rot #C62828; Abschuss-Symbol #1C1C1E; #FFC400 nur am Büchsenlicht-Bogen; #B8860B entfällt. · Abnahme: auf 3-karte und 4-plus höchstens ein Gelbton (Ampel „knapp“).
**JagdKarte-D21 Ansitz: zweiter Sitz über dem Falz** (6-ansitz) · Stört: Karte 430 pt hoch, „Weitere Sitze“ erst nach Scrollen; Zeiger 4 pt schwarz, „S“ liegt im Sektor. · Lösung: Kompass 196 pt, Bogen 220 pt, Zeiger 2,5 pt #1C1C1E, Himmelsrichtungen 13 pt außerhalb des Sektors; Wind/Licht-Kachel 88 pt hoch. · Abnahme: erste Zeile „Weitere Sitze“ vollständig über der Menüleiste sichtbar.
**JagdKarte-D22 Dunkelserie neu und Olivfläche weg** (9-ansitz/-karte/-ich-dunkel) · Stört: Bilder vor D13–D17; Revier-Bildchen Fläche olivbraun. · Lösung: Fotolauf dunkel neu; Füllung dunkel #1E2B23, Rand #E5E5EA 2 pt, Grund #1C1C1E. · Abnahme: neue 9-* zeigen „3 Bft · von Hand · 9:41“ einzeilig, Kirrung/Kamera mit Namen, keine Braun-/Olivfläche.
**JagdKarte-D23 Plan ohne Leerfläche** (2-plan) · Stört: 150 pt Leere zwischen Schritt 4 und Datenschutzsatz; Schritte ohne Inhalt. · Lösung: Kartenbild 343×260 pt; je Schritt Unterzeile 15 pt #6C6C70 (z. B. „Ecken antippen“); Zeilenabstand 14 pt. · Abnahme: neues 2-plan ohne Leerfläche > 48 pt.

## (a) Urteile
| ID | Urteil | Beleg |
|---|---|---|
| P1 Wind alt | bestanden | WindStore.swift:98-115 (Mitternacht/3 h/30 Min.); JagdKarteApp.swift:41-49 (Rückkehr + 10 Min.); „Stand 9:41“ in 3-karte |
| P2 erfundener Ort | **durchgefallen** | Forms.swift:200 (+304): ist `start` gesetzt (immer bei [+] auf der Karte oder mit Standort), ändert ein im Formular gewählter Sitz den Ort nicht – Abschuss bekommt facilityID=Sitz, Koordinate=Kartenmitte/Zuhause, revierID falsch (Forms.swift:239). Fußzeile „Ort und Zeit vom Sitz übernommen“ steht auch ohne Sitz (Forms.swift:140, strings_gen.py:202). Abnahme (Standort „Nie“, kein Revier) nur am Gerät |
| P3 Apple Wetter | nur am Gerät | Fehlertext WindStore.swift:143-146, MapScreen.swift:569-570; Berechtigung project.yml:32, Config/archiv_berechtigungen.txt, testflight.yml:88 – kein TestFlight-Build |
| P4 anderer Tag | bestanden | WindStore.swift:169-177; SitView.swift:29, 126 |
| P5 Jagdzeiten | braucht Inhaber | kein Versprechen in App/Store; tote Texte q.region.* quelle.json:1094-1100 |
| P6 Bundesland | bestanden | keine Frage mehr (Recipe.swift:147ff.); „Nach deutschem Recht; AT/CH eigene Regeln“ in 5-strecke, SitView.swift:93 |
| P7 Sicherung | bestanden | ProfileScreen.swift:147-213 (lastCheck, wind, revierID, created; version 2) |
| L1 Datenschutz | bestanden (Code), Rest braucht Inhaber | alle WeatherKit-Aufrufe nur mit Reviermitte: MapScreen.swift:193, 197, 539/563; JagdKarteApp.swift:48; LocationProvider sendet nichts; privacy.html:13, 25 stimmt. Aber STORE.md:10, 64, 112 „Wind-Vorhersage noch nicht eingebaut“ = veraltet; App-Store-Angabe „Standort (ungefähr)“ (APP.md:32) setzt Inhaber; Apple-Logo nur im WindPicker (MapScreen.swift:574), Karte/Ansitz zeigen „Apple Wetter“-Wind ohne Logo |
| L2 P2 halb | durchgefallen | Bearbeiten „keiner“ behoben (Forms.swift:195-198); Landkarten-Mitte im PlacePicker gesperrt (PlacePicker.swift:57, 0,05°); aber Hauptkarte übernimmt Mitte bis 0,5° ≈ 55 km Ausschnitt (MapScreen.swift:153); andere Tabs nehmen eigenen Standort (RootView.swift:95) |
| L3 P1 Ansitz-Uhr | bestanden | SitView.swift:70-81 (60-s-Takt + scenePhase) |
| L4 P4 Handwind | bestanden | WindStore.swift:124 holt Stundenwerte auch bei Handwind |
| L5 D1/D3/D4 | D1 braucht Inhaber, D3 durchgefallen, D4 bestanden (Abweichung) | siehe unten |
| D1 | bestanden (Bild), Beige-Ladebild braucht Inhaber | 3-karte: Batterie frei, Logo/„Rechtl. Informationen“ frei |
| D2 | bestanden | 3-karte: Fahnen nach NO bei SW, ✓/≋/✕ am Namen |
| D3 | durchgefallen | 3-karte-sitz: „Kirrung Buche“ im Ring von Bachsitz |
| D4 | bestanden (Abweichung „Abschuss hier“) | 3-karte-sitz: „Bachsitz · knapp“, ein Knopf + „…“ |
| D5 | bestanden | 6-ansitz: Kompass größtes Element, 9:41→16:00 = „6 Std., 19 Min.“ |
| D6 | bestanden | 4-abschuss weiße Chips mit Rand; 5-strecke ohne Balken |
| D7 | durchgefallen (Kern) | L-fr-8: „Aujourd'hui“ abgeschnitten, Links untereinander |
| D8 | bestanden („— kg“ bewusst) | 4-abschuss: „Bachsitz · heute 9:41“, Titel fett, nichts unter dem Knopf |
| D9 | bestanden | 2-plan: Kartenbild mit Fahnen, Liste ohne Kästen, Satz über Knopf |
| D10 | durchgefallen (Kern) | 1-begruessung: Verlaufssymbol, Häkchen, Balken ab x≈75 |
| D11 | bestanden | Frage entfernt (Recipe.swift:147ff.) |
| D12 | bestanden | 7-ich hell, keine Kastenköpfe, Zeilen mit Pfeil |
| D13 | durchgefallen | 4-abschuss: „Abbrechen“ als Pille mit Schatten; ~80 pt statt 16 pt bis „Welches Wild?“; Hilfstext 2 Zeilen |
| D14 | durchgefallen | 5-strecke: Lücke Segment→Karte ~48 pt statt 16; grauer Absatz 3 Zeilen unter statt 1 Zeile über der Karte |
| D15 | bestanden hell; Ring braucht Inhaber | 6-ansitz: „3 Bft · von Hand · 9:41“ einzeilig; gelber Ring bleibt (Widerspruch D5/D15); 9-ansitz-dunkel veraltet |
| D16 | durchgefallen | 7-ich: 2 Fußnoten, Trennung „dei-nes“, „Einrichtungen: 6“ unverändert; Füllung hell ok |
| D17 | bestanden hell | 4-plus ohne Kästchen, Abschuss gold; 3-karte Kirrung/Kamera beschriftet; 9-karte-dunkel (alt) ohne Namen |

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Nur gelesen: Es gibt hier keinen Swift-Übersetzer und kein Gerät.

| Stand | Commit | Beleg |
|---|---|---|
| Vor dem Umbau | `9f6860edf` (24.12., 23:28) | letzter Stand vor dem ersten Umbau-Commit `9775116ef` (25.12., 00:34); 45 Tests |
| Letzter formal nachgeprüfter Stand | `308bb2d7d` (Lauf 4, 22.12.) | Bericht oben |
| Letzter Stand mit grünen Tests laut Commit-Text | `3ca540c1c` (25.12., 22:47) | 111 Tests im Quelltext |
| Heute | `4edc61eba` (26.12., 08:05) | acht Commits seitdem, alle selbst mit „ungetestet“ beschriftet; 122 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/JagdKarte/Sources/` oder `Apps/JagdKarte/Sources/Views/`. „alt“ = `9f6860edf`.

**Urteil: noch nicht bestanden.** Keine Hauptfunktion ist verloren und kein schwerer Fehler gefunden. Offen sind vier mittlere Mängel (N1 bis N4) und das Ergebnis des laufenden Mac-Laufs 52113123772. Bis er grün ist, gilt der heutige Stand als ungetestet.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Menü Karte, Strecke, Plus, Ansitz, Ich | da, eigene Leiste | bestanden, RootView:137-202 |
| Plus: Abschuss, Sichtung, Einrichtung, Revier; Grenze 1 Revier und 8 Einrichtungen | da | bestanden, RootView:100-134, Recipe `freeReviere`/`freeFacilities` |
| Langer Druck auf die Karte | da | bestanden, MapScreen:159-166, 322-330 |
| Revier zeichnen (Tippen, Fadenkreuz, Rückgängig), Namen geben, Grenze neu zeichnen | da | bestanden, MapScreen:318-321, 666-687, 958-1060 |
| Revier wechseln (Karte und Ansitz) | da | bestanden, MapScreen:666, SitView:123 |
| Revier umbenennen, löschen | da | bestanden, ProfileScreen:156-169 |
| **Reviergröße in Hektar und Zahl der Einrichtungen unter „Ich“** | **weg** | **nicht bestanden, N2** |
| Kartenart, Ebenen | da, als Blatt mit Bildern | bestanden, LayersSheet |
| Kirrung, Kamera und Co. auf der Karte | verändert: in der Übersicht anfangs aus | bestanden mit Rest N8, MapScreen:54, 109-112 |
| Abschüsse und Sichtungen auf Wunsch oder nah | da; Sichtungen ohne Platz erst beim Hineinzoomen | bestanden, MapScreen:269-286 |
| Standort, Kompass, Maßstab | da | bestanden, MapScreen:303, 590, 754 |
| Wind von Hand mit Stärke, Wind aus Apple Wetter, Uhrzeit des Windes | da | bestanden, MapScreen:1152-1314, WindStore:86-138 |
| Büchsenlicht im Kartenkopf | da, jetzt unten mit Band und Stundenwahl | bestanden, MapScreen:849-897 |
| Reihe aller Sitze unten auf der Karte | verändert: nur die beste Wahl; alle Sitze auf der Karte und im Reiter „Ansitz“ | bestanden, SitView:202 |
| Sitz: Urteil, Grund, Verschieben, Bearbeiten, Eintragen | da, als eigene Seite; dazu besserer Sitz | bestanden, SeatScreen:358-389, 566-577 |
| Ringe 100 bis 300 m | da, aber anfangs aus und im Menü „…“ | bestanden, SeatScreen:30, 569; Ladentext siehe N6 |
| Letzter Abschuss **und** letzte Sichtung am Sitz | verändert: nur der jüngste Eintrag, und nicht, wenn ein besserer Sitz gezeigt wird | bestanden mit Rest N6, SeatScreen:411-418, 455 |
| Ansitz: Tag wählen, Uhr läuft mit, Sitze nach Eignung, Sonne, Nachtzeit, Mond | da | bestanden, SitView:86-97, 135-155, 344-376 |
| Strecke je Sitz (Premium) | da | bestanden, SitView:380-423 |
| Strecke: Jahr, Wildart, Revier filtern; Aufschlüsselung; Teilen als Text; Tabelle (Premium) | da | bestanden, LogView:145, 168-172, 240-253, 435-450 |
| Jagdart in der Streckenzeile | weg aus der Zeile, steht noch im geöffneten Eintrag | klein, N10 (LogView:352, 414; alt LogView:225) |
| Abschuss, Sichtung, Einrichtung eintragen, ändern, löschen, Foto | da | bestanden, Forms:241, 679-711, 803, 953, 958-1148 |
| Sichern, Einlesen, alles löschen, Käufe wiederherstellen, Abo verwalten, Sprache, Hilfe, Datenschutz | da | bestanden, ProfileScreen:394, 441-513 |
| „So rechnet die App“ mit Gesetz und Hinweis auf Österreich und Schweiz | da, zwei Wege | bestanden, SitView:427, ProfileScreen:522-528, Text `about.night` in 8 Sprachen |

Neu seit dem Umbau: Ansitz beginnen und beenden, Liste der Ansitze, Stundenwahl, Vorschlag eines besseren Sitzes, Auswertung „Wind bei deinen Erfolgen“, Aussehen „Nachts dunkel“, Hinweis ohne Netz.

## 2. Neue Mängel

### N1, mittel, Verdacht: Absturz beim Löschen einer Einrichtung möglich
- **Ablauf:** Karte, Sitz antippen, „…“, Einrichtung bearbeiten, Einrichtung löschen, bestätigen.
- **Ursache:** Das Formular schließt und löscht nach 0,5 Sekunden (Forms:1008-1010, 22-29). Die Sitzseite darunter bleibt offen und hält denselben Sitz (SeatScreen:10, MapScreen:216-222). Sie wird erst nach dem Löschen weich ausgeblendet und kann dabei noch den gelöschten Sitz lesen. Davor warnt der Code selbst (Forms:20-21). Das Löschen setzt `focus.seatID` nirgends zurück. Alt war es eine kleine Karte ohne Übergang.
- **Lösung:** beim Bestätigen zuerst `focus.seatID = nil`, dann schließen und löschen.
- **Test:** Bedienungstest: Sitz öffnen, bearbeiten, löschen; die Karte steht da, die App lebt, der Sitz ist weg. Sicher nur am Simulator oder Gerät zu klären.

### N2, mittel: Reviergröße nicht mehr zu finden
- **Ablauf:** Revier zeichnen, Namen geben, später die Größe nachsehen. Sie steht nirgends.
- **Ursache:** Hektar kommen nur noch in der Namensfrage nach dem ersten Zeichnen vor (MapScreen:180). `Revier.hectares` (Models:25) wird nicht mehr benutzt. Nach „Grenze neu zeichnen“ kommt keine Namensfrage, also nie eine Zahl. Alt: ProfileScreen:91 mit Größe und Zahl der Einrichtungen. „So rechnet die App“ erklärt die Hektar weiter.
- **Lösung:** Hektar und Zahl der Einrichtungen unter „Ich“ zum Reviernamen setzen, nach dem Neuzeichnen die neue Größe zeigen.
- **Test:** Zeile zum Revier als Funktion; enthält bei einer bekannten Fläche die Hektarzahl, nach geänderter Grenze die neue.

### N3, mittel, Fund für alle Apps: Datenschutz-Datei unvollständig
- **Beleg:** `Resources/PrivacyInfo.xcprivacy` nennt nur Einstellungen (CA92.1). Der Kern liest Änderungszeiten von Dateien (`PhotoCore/AI/ResultCache.swift`:41, 62, 65) und hat keine eigene Datenschutz-Datei. Auch `core.resetOnboarding()` ruft diesen Teil auf. Nur 1 von 29 Apps auf diesem Zweig nennt den Grund.
- **Folge:** Apple kann das Hochladen beanstanden.
- **Lösung:** Dateizeitstempel mit Grund C617.1 ergänzen.
- **Test:** `scripts/`-Prüfung oder App-Test: Die Datei nennt beide Gründe.

### N4, mittel: Länge der Geruchsfahne ist eine Annahme, steht aber nirgends als solche
- **Beleg:** 330, 450 oder 570 m je nach Windstärke sind feste Werte, im Code steht „Ein Bild, keine Messung“ (Game:288-292). Auf der Sitzseite wird die Fahne maßstäblich neben Ringen von 100 bis 300 m gezeichnet (SeatScreen, `map.length(meters:)`), beim laufenden Ansitz ohne Rose. In der Übersicht ist die Fahne der Empfehlung seit dem 26.12. bis 1,7-mal so lang (Support, `PlumeRoom.leading`). „So rechnet die App“ sagt nichts zu Fahne und „knapp“ (ProfileScreen:522-527).
- **Folge:** Wer die Ringe nutzt, liest die Fahne als gemessene Reichweite.
- **Lösung:** Absatz „Geruch und Wind“ in 8 Sprachen: Die Fahne zeigt die Richtung; ihre Länge ist ein Bild, keine Messung; „knapp“ heißt eine Windrichtung daneben; Gelände und Wirbel kennt die App nicht.
- **Test:** `about.scent` ist in allen Sprachen vorhanden und die Seite zeigt ihn.

### Kleine Mängel

| Nr. | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| N5 | Datenschutzseite (`docs/jagdkarte/privacy.html`): „Stand 14. Dezember“ ist älter als der Inhalt; Ansitze mit Beginn und Ende fehlen; der Weg „Ich, Sichern“ heißt heute „Ich, Daten sichern und löschen, Sichern“; „nur auf deinem iPhone“ ohne Satz zur iCloud-Sicherung des iPhones | Text nachziehen | Textprüfung auf „Ansitz“ und Menünamen |
| N6 | Ladentext (`STORE.md`:60, 63, 78, 430, 431, gleich in den anderen Sprachen): „gelb“ ist heute orange, gelb heißt nur Büchsenlicht; Ringe sind anfangs aus; „letzte Erlegung und Sichtung“ zeigt heute nur den jüngsten Eintrag; Bild 2 nennt „Abschuss hier“; Sprache steht unter „Aussehen und Sprache“; „Wind setzt du von Hand“ und „Später: Wind-Vorhersage“ passen nicht zum eingebauten Apple Wetter; „Ansitz beginnen“ fehlt | Text nach dem Bild der App neu schreiben | Durchsicht je Sprache |
| N7 | „Ich“ ohne Erfolge: Text verspricht „bei diesem Sitz ein Punkt“ (`me.wins.empty`, 8 Sprachen), gezeigt wird eine Zahl am Windkranz (ProfileScreen, `SeatWins`) | Satz ändern | keiner nötig, Durchsicht |
| N8 | Hochsitz in Kirrung ändern oder Sicherung mit Kirrungen einlesen: Das Zeichen fehlt in der Übersicht, weil nur beim Neuanlegen eingeschaltet wird (Forms:1144). Sind Sitze und Weitere aus, hilft auch Hineinzoomen nicht (MapScreen:110), sind nur Weitere aus, schon | beim Ändern und Einlesen ebenso einschalten | Sicherung mit Kirrung einlesen, Schalter ist an |
| N9 | Ansitz, anderen Tag wählen, Sitz antippen: Die Sitzseite zeigt den Wind von heute, ohne Hinweis auf den Tag (SitView:203-206, MapScreen:217) | gewählten Tag mitgeben oder Tag nennen | Tag morgen wählen, Sitz öffnen |
| N10 | Streckenzeile ohne Jagdart (LogView:352, 414) | Jagdart ergänzen, wenn sie nicht „Ansitz“ ist | Zeile für Drückjagd enthält das Wort |
| N11 | Ein laufender Ansitz fehlt in der Sicherung (ProfileScreen:441 `sittings.finished`), der Hinweis nennt nur die Fotos | Satz ergänzen oder mitsichern | Sichern bei laufendem Ansitz |
| N12 | Ein Sitz außerhalb der Grenze zählt auf der Karte und im Ansitz zum Revier (Models:76-79), fehlt aber samt Erfolgen unter „Ich“ (ProfileScreen:111) | dort auch `belongs(to:)` nutzen | Sitz ohne Revier erscheint im Kranz |
| N13 | Text `wind.now` wird nirgends benutzt | entfernen | Skript-Abgleich |

Schon vor dem Umbau so, weiter klein: Einträge lassen sich bis Mitternacht in die Zukunft datieren (Forms:32); Wischen löscht einen Eintrag der Strecke ohne Rückfrage (LogView:418, der volle Wisch ist gesperrt).

## 3. Übersetzungsfehler und Tests

- **Quelltext seit `3ca540c1c` durchgesehen (Karte, Sitz, Ansitz, Ich, Zeichnungen):** kein wahrscheinlicher Übersetzungsfehler gefunden. Lesen ersetzt keinen Mac-Lauf.
- **Tests zum Code:** Ein Namensabgleich fand keinen aufgerufenen Typ-Namen ohne Gegenstück. Geänderte Werte (`quietShare` 0,5) sind im Test nachgezogen. Kein Test passt erkennbar nicht mehr.
- **Texte:** `scripts/check_strings.py`: „Übersetzungen OK“. 466 Texte in jeder der 8 Sprachen, gleiche Platzhalter, kein fester Textschlüssel ohne Text.
- **Mac-Lauf 52113123772** (`claude/pruef-jagdkarte`, App-Code gleich `4edc61eba`): beim Schreiben noch nicht fertig. „Übersetzungen und Proxy“ grün, App-Bau und App-Tests offen, Kern-Tests übersprungen.
- **Nicht durch Tests abgedeckt:** N1, N2, N8, N9, N11, N12.

## 4. Offene Punkte der letzten Nachprüfung

| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 alter Wind, P4 anderer Tag, L3, L4 | bestanden | WindStore:104-138, 206-219; SitView:35-39, 86-97 |
| P2 Sitz bestimmt den Ort | bestanden im Code | Forms:739-749, 919-927 |
| L2 Kartenmitte nur nah | bestanden | MapScreen:311, PlacePicker:83 (0,05 Grad) |
| L1 nur Reviermitte an Apple, Apple-Hinweis am Wert | bestanden | MapScreen:144-146, 804; SitView:214, 256; SeatScreen:239 |
| L1 Ladentext zu Apple Wetter | teilweise | Regel und Beschreibung stimmen, Liste „Später“ ist veraltet (N6) |
| P3 Apple Wetter am echten Gerät | nicht prüfbar | Berechtigung steht in project.yml:32 und Config/archiv_berechtigungen.txt |
| P5 Jagdzeiten | siehe Abschnitt 6 | |
| P6 Hinweis Österreich und Schweiz | bestanden | App `about.night`; Ladentext in allen 8 Sprachen |
| P7 Sicherung mit allen Feldern | bestanden, Rest N11 | Backup, `testBackupKeepsSittings` |
| D3, D19 überdeckte Namen | im Code gelöst | `NameLayout`, `testExtraNamesOnlyWhereFree`; Bild nicht geprüft |
| D7, D10 Kern | entfallen für diese App | eigene Bezahlseite und eigene Begrüßung (Recipe) |
| Tote Texte `q.region.*` | bestanden, entfernt | nicht mehr in den 466 Texten |

## 5. Funde für alle Apps

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Zahlen mit Komma und Punkt | bestanden | Models:163-181, `testWeightInput` |
| Alles löschen | bestanden | Backup:132-142, WindStore:178, SittingLog:127, ProfileScreen:497-511, `testWipeRemovesEntriesAndSettings`. Die Erinnerung ans Testende bleibt, was zum weiterlaufenden Abo passt |
| Datenschutz-Datei | nicht bestanden | N3 |
| Datenschutzseite | nicht bestanden, klein | N5; Name und Anschrift fehlen noch (Inhaber) |
| Ladentexte | nicht bestanden, klein | N6 |
| Erfundene Angaben | bestanden | Beispielpreise nur im Foto-Modus (PremiumView:98-104), Beispielrevier als „Beispiel“ beschriftet, keine Nutzerzahlen oder Sterne |
| Annahmen als Tatsache | nicht bestanden | N4. Büchsenlicht ist im Ansitz als „Richtwert“ beschriftet (SitView:320, 431) |
| Bezahlseite, Gratis-Test, Erinnerung | bestanden | Erinnerung zwei Tage vor Ende und nur zugesagt, wenn erlaubt (PremiumView `reminderText`, Kern `Reminders.trialReminderDay`) |

## 6. Jagdzeiten: was die App heute zeigt und verspricht

- Sie zeigt keine Jagd- oder Schonzeiten und sagt das offen: „Jagd- und Schonzeiten zeigt die App nicht“ (`about.seasons`, 8 Sprachen; auch auf der Hilfeseite).
- Der Ladentext verspricht sie nicht (`STORE.md`, Regeln). Ein Test wacht darüber (`testSeasonsAreNotClaimed`).
- Aus dem Recht gezeigt werden nur Beginn der Nachtzeit (§ 19) und Jagdjahr (§ 11 Bundesjagdgesetz), mit Hinweis auf abweichende Länder.
- Die Erlaubnis des Inhabers vom 27.12., amtliche Gesetzesseiten zu lesen, ist vermerkt; Einbau später. Dann müssen `about.seasons`, Hilfeseite, Ladentext und der Test zusammen geändert werden.

## 7. Nicht prüfbar

Bau und Tests des heutigen Stands (Lauf offen), N1 am Gerät, Apple Wetter mit echtem Zugang, Kauf und Wiederherstellen, Erinnerung ans Testende, Verhalten ohne Netz, Fotos des heutigen Stands (nicht angesehen).

# 27.12., Funktion nach N1–N13

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten.

| Was | Beleg |
|---|---|
| Geprüfter Stand | `2fc114ca0` (`claude/jagdkarte-leitbild`), verglichen mit `4edc61eba` (38 Dateien, zwei Commits) |
| Prüflauf | CI 52148304331 auf `94074192c` (`claude/pruef-jagdkarte1`), grün. Protokoll selbst gelesen: „Executed 131 tests, with 0 failures“ |
| Gleicher Stand? | Ja. `Apps/JagdKarte` hat in beiden Commits dieselbe Kennung (`9f4e9a2bf`), `Packages` ebenso (`2df5b042c`). Anders sind nur zwei Ablaufdateien und `scripts/aktive_apps.txt` |
| Tests | 122 → 131. Im Quelltext stehen 131, also liefen alle. Das Protokoll zeigt nur die letzten 120 Zeilen, einzeln lesbar sind darum nur 52 Tests |
| Abgeschwächt oder entfernt? | Nein. Zwei Zeilen geändert, beide strenger: kein Eintrag später am selben Tag; alle Absätze von „So rechnet die App“ statt einer festen Liste |
| Kern-Tests | in diesem Lauf übersprungen; der Kern ist seit `4edc61eba` unverändert |
| Eigene Rechnung | `SeatOutlook`, `SittingLog`, `Astro`, `WindDir`/`WindFit` und `WindStore` (ohne den Abruf bei Apple) unter Linux übersetzt und mit eigenen Fällen gerechnet |

Pfade ohne Ordner liegen unter `Apps/JagdKarte/Sources/` oder `Apps/JagdKarte/Sources/Views/`.

**Urteil: noch nicht bestanden, nur wegen M1 (mittel).** N1 bis N13 sind im Code behoben, N1 muss noch am Gerät bestätigt werden. Kein schwerer Fehler, keine verlorene Funktion. M1 gab es schon in `4edc61eba`, es fehlte in der letzten Nachprüfung.

## 1. N1 bis N13

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Löschen einer Einrichtung | bestanden im Code, Gerät offen | Erst schließt das Sitzblatt, dann das Formular, nach 0,5 Sekunden wird gelöscht (Forms:1021-1026, PlacePicker:36-39). Beide Stellen, die das Formular öffnen, geben `MapFocus` mit (MapScreen:188, RootView:327). `testDeletingFacilityClosesItsSeatFirst` |
| N2 Reviergröße | bestanden | Zeile unter dem Reviernamen (Models:27-34, ProfileScreen `ground`), Meldung nach dem Neuzeichnen (MapScreen:233-237, 1055). `testGroundNamesItsSize` |
| N3 Datenschutz-Datei | bestanden | CA92.1 und C617.1 stehen in `Resources/PrivacyInfo.xcprivacy`; der Test liest sie aus der gebauten App. `testPrivacyFileNamesBothReasons` |
| N4 Länge der Geruchsfahne | bestanden | Absatz `about.scent` in 8 Sprachen, an erster Stelle (ProfileScreen `topics`), auch auf der Hilfeseite. „Knapp“ stimmt mit der Rechnung überein (Game `WindFit.rate`). `testScentLengthIsExplained` |
| N5 Datenschutzseite | bestanden | Stand 27.12., Ansitze, Menüweg und iCloud-Sicherung in Deutsch und Englisch. Name und Anschrift fehlen weiter (Inhaber) |
| N6 Ladentext | bestanden | Orange, Ringe auf Wunsch, jüngster Eintrag, Apple Wetter und „Ansitz beginnen“ in allen 8 Sprachen; „Später“ ohne Wind-Vorhersage (`STORE.md`) |
| N7 Satz ohne Erfolge | bestanden | `me.wins.empty` nennt die Zahl der Tage am Kranz, 8 Sprachen |
| N8 Kirrung und Co. sichtbar | bestanden | `OthersLayer.reveal` beim Anlegen, Umwandeln und Einlesen (Models:159-166, Forms:1138, 1150, Backup:121); aus der Nähe auch bei ausgeschalteten Sitzen (MapScreen:111-115). `testOtherFacilitiesBecomeVisible` |
| N9 anderer Tag | bestanden | Der Tag geht mit (SitView `plan`, MapFocus `open`), die Zeile nennt Tag und Stunde, der Handwert von heute erscheint nie, kein „Ansitz beginnen“ an einem anderen Tag, der bessere Sitz behält den Tag. `testSeatShowsTheChosenDay` |
| N10 Jagdart in der Strecke | bestanden | LogView `detail`. `testLogRowNamesTheHunt` |
| N11 laufender Ansitz in der Sicherung | bestanden, Rest M3 | SittingLog `all`, `merge`; zweimal einlesen ergibt keinen doppelten. `testBackupKeepsTheRunningSitting` |
| N12 Sitz außerhalb der Grenze | bestanden | ProfileScreen `seats(of:)` mit `belongs(to:)`. `testSeatOutsideTheBoundaryCounts` |
| N13 toter Text | bestanden | `wind.now` ist weg. 471 Texte je Sprache, gleiche Schlüssel und Platzhalter; `scripts/check_strings.py`: „Übersetzungen OK“ |

Dazu behoben: Einträge in der Zukunft (Forms `entryDates`) und Löschen durch Wischen ohne Rückfrage (LogView `asksDelete`).

## 2. Neue Mängel

### M1, mittel: Alter Wind steht auf der Sitzseite als „Wind jetzt“, auch gegen die eigene Vorhersage
- **Ablauf A, ohne Netz:** Apple Wetter an, um 14:05 geladen: jetzt SW, ab 16 Uhr NO. Danach kein Netz. Um 16:50 rechnet die App weiter mit SW als „jetzt“, obwohl ihre geladene Vorhersage für diese Stunde NO sagt. Ein Sitz für SW „passt“ und kann als beste Wahl dastehen, die Fahne zeigt in die falsche Richtung. Das dauert bis zu 3 Stunden nach dem letzten Laden. Nachgerechnet: `16:50 jetzt sw, 17:00 ne`.
- **Ablauf B, von Hand:** Wind um 6:00 gewählt. Um 18:00 steht auf der Sitzseite „Wind SW“ und am Kranz „Wind jetzt“, ohne Uhrzeit. Beim laufenden Ansitz ebenso.
- **Ursache:** `WindTimeline.make` nimmt immer den letzten Istwert als „jetzt“ (SeatOutlook, Zeile `let first = …`), die Stundenwerte zählen erst ab der nächsten vollen Stunde. Die Sitzseite fragt das Alter nirgends ab (SeatScreen `ringNotes`, `notes`, `windLine`). Nur die Karte nennt die Uhrzeit (MapScreen:746-754, 590), der Reiter „Ansitz“ im Fuß (SitView:437-441).
- **Folge:** Gerade beim Ansitz ohne Netz liest man einen Stunden alten Wind als jetzigen. Ein neuer Abschuss übernimmt ihn auch als Wind des Eintrags (Forms `entryWind`), das verfälscht „Wind bei deinen Erfolgen“.
- **Lösung:** (1) Ist der Apple-Istwert älter als eine Stunde (`isOld`) und gibt es einen Stundenwert für die laufende Stunde, gilt dieser, mit „Vorhersage“ beschriftet. (2) Ist der Wert alt, steht auf der Sitzseite „Wind um 14:05“ statt „Wind jetzt“, auch beim laufenden Ansitz und beim Vorlesen.
- **Test:** `applyForecast(.sw, at: 14:05)`, Stundenwerte bis 15 Uhr SW, ab 16 Uhr NO, `timeline(now: 16:50)`: erste Richtung NO. Handwert von 6:00 um 18:00: Die Beschriftung enthält „6:00“ und nicht „jetzt“.

### Kleine Mängel

| Nr. | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| M2 | Vorhersage für andere Tage ohne Alter: Die App bleibt offen im Speicher, drei Tage kein Netz. „Mi., 16 Uhr, Wind O 2 Bft“ stammt dann von vor drei Tagen, nichts sagt es (WindStore `revalidate` wirft nur vergangene Tage weg; `hourlyFetched` wird nirgends gezeigt; SitView `windSource`). Nach einem Neustart sind die Werte weg, darum klein. Schon vorher so | Ist der Abruf älter als etwa 12 Stunden, „Stand“ mit Tag und Uhrzeit nennen | Stundenwerte mit altem Abruf: Die Zeile nennt den Stand |
| M3 | Neu durch N11: Sicherung mit laufendem Ansitz einlesen, während hier ein anderer läuft. Der aus der Sicherung wird still weggelassen (SittingLog `merge`, `guard running == nil`). Ist sonst nichts neu, meldet die App „Alles aus dieser Sicherung ist schon da“, was nicht stimmt (ProfileScreen `importBackup`) | Satz ergänzen: „Ein laufender Ansitz wurde nicht übernommen, weil hier schon einer läuft“ | Rückgabe unterscheidet „weggelassen“ von „schon da“; Text in 8 Sprachen |

## 3. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Windrichtung nicht vertauscht | bestanden | Wind = Herkunft, Fahne genau gegenüber (Game `scentDegrees`), 0 Grad zeigt nach oben und im Uhrzeigersinn (WindArt:11-15); Apple liefert ebenfalls die Herkunft |
| Annahmen benannt | bestanden | N4; Büchsenlicht als „Richtwert“; Nachtzeit mit Hinweis auf abweichende Länder |
| Alte oder fehlende Wetterdaten | **nicht bestanden** | M1, M2. Fehlender Wind ist richtig: „unbekannt“, nie ein erfundener Wert |
| Gewählter Tag und gewählte Stunde | bestanden | Heute je Stunde; an anderen Tagen der Wert zum letzten Licht, mit Tag und Stunde beschriftet |
| Zeitumstellung | bestanden | 25.10.2026: letztes Licht 17:45, Wind von 17 Uhr; 28.03.2027: 20:21, alle Stunden da, 2 Uhr fehlt richtig. `testSunAcrossDaylightSaving` |
| Kein Eindruck von Sicherheit | bestanden | Kein Text sagt etwas zu Schuss, Kugelfang oder Sicherheit; „passt“ meint nur den Wind |
| Laufender Ansitz nach App-Ende | bestanden | wird sofort gespeichert und wieder gelesen (SittingLog `save`, `init`); nach 16 Stunden fragt die App nach dem Ende |
| Jagdzeiten | bestanden | Die App zeigt keine und sagt es in 8 Sprachen (`about.seasons`), darum keine falsche Freigabe. Jagdjahr wechselt am 1. April, § 11 und § 19 mit Link zum Gesetz |
| Revier, Sitze, Einrichtungen | bestanden im Code | anlegen, ändern, verschieben, löschen; Einträge bleiben beim Löschen erhalten und das steht dabei |
| Ohne Netz, Standort verweigert | bestanden im Code, bis auf M1 | Einträge gehen ohne Netz (NetState); ohne Erlaubnis Hinweis mit Weg in die Einstellungen, kein erfundener Ort (MapScreen `locate`, Forms `startCoord`) |
| Was das Gerät verlässt | bestanden | Nur die auf etwa 1 km gerundete Reviermitte an Apple Wetter, nur wenn eingeschaltet (WindStore `refresh`, MapScreen:148-152); Kartenausschnitte lädt Apple. Beides steht im Datenblatt (`APP.md`) und auf der Datenschutzseite |

## 4. Wartet auf Fotos (Lauf 52167496856, noch kein Mac)

- „Ich“: Größe und Zahl der Einrichtungen unter dem Reviernamen, auch in größter Schrift (18-ich).
- Sitzseite für morgen: Tag, Stunde, Knopf „Heute zeigen“, Wetterquelle (43-sitz-morgen, neu).
- Neuer Absatz „Geruch und Wind“ und die Überschrift „Ohne Netz“ in „So rechnet die App“.
- Streckenzeile mit Jagdart auf schmalen iPhones.

## 5. Nicht prüfbar

N1 am Gerät (Löschen aus der Sitzseite), Apple Wetter mit echtem Zugang, echtes Verhalten ohne Netz, Standortfrage, Meldung nach dem Neuzeichnen und Rückfrage nach dem Wischen als Bedienung, Kauf und Wiederherstellen.

# 27.12., Funktion nach M1–M3

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten.

| Was | Beleg |
|---|---|
| Geprüfter Stand | `1321dbb3b` (`claude/jagdkarte-leitbild`), verglichen mit `2fc114ca0` (32 Dateien, ein Commit) |
| Prüflauf | **Keiner zu diesem Stand.** Der jüngste CI-Lauf (52148304331, grün) gehört zu `94074192c`, also vor M1–M3. Der Fotolauf 52167496856 zeigt ebenfalls den alten Stand |
| Tests | 131 → 140 im Quelltext, neun neue, noch nie auf einem Mac gelaufen |
| Abgeschwächt oder entfernt? | Nein. Geänderte Zeilen lesen nur `.added` aus dem neuen Rückgabewert, die erwarteten Zahlen sind gleich |
| Eigene Rechnung | `WindStore` (ohne den Abruf bei Apple), `SeatOutlook`, `SittingLog`, `Astro`, `NoSeat`, `NetText`, `LightBand.title` und `Backup.Report` unter Linux übersetzt. 4.000 zufällige Zeitfolgen mit 240.000 Prüfpunkten: 0 Abweichungen. Gegenprobe mit absichtlich eingebautem alten Fehler: schlägt an |
| Nachgebaut statt übersetzt | der Abruf bei Apple und die Zeile `caption` der Karte; die Ansichten selbst nur gelesen |

Pfade ohne Ordner liegen unter `Apps/JagdKarte/Sources/` oder `Apps/JagdKarte/Sources/Views/`.

**Urteil: noch nicht bestanden, wegen O1 und O2 (beide mittel).** Die Rechenregel für M1 stimmt, M2 und M3 sind im Code behoben. O1 lässt den alten Wind aber auf einem alltäglichen Weg kurz wieder als „Wind jetzt“ erscheinen (am Gerät zu bestätigen), O2 ist eine Nebenwirkung von M1. Kein schwerer Fehler. Auch danach gilt das Urteil erst mit grünem Prüflauf.

## 1. M1 bis M3

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 Ablauf A, ohne Netz | Regel bestanden, Karte und Sitzseite offen wegen O1 | WindStore `current(at:)`: 14:05 geladen, um 16:40 „Wind NO 2 Bft, Vorhersage, Stand 14:05“. `testOldWindGivesWayToTheForecast` |
| M1 Ablauf B, von Hand | Regel bestanden, Karte und Sitzseite offen wegen O1 | Ab einer Stunde Alter steht die Uhrzeit an Zeiger, Fahne, Windzeile, Lichtband, Fußzeile, bester Wahl und „passt kein Sitz“ (SeatOutlook `pointer`, `tip`, `source`, `lead`, `atPresent`). `testOldHandWindNamesItsTime` |
| M2 Alter der Vorhersage | bestanden | Nach 12 Stunden steht „Stand“ mit Tag und Uhrzeit dabei, auch an anderen Tagen (WindStore `staleLoad`). `testForecastForOtherDaysNamesItsAge` |
| M3 laufender Ansitz in der Sicherung | bestanden | Die Meldung nennt Sitz, Beginn und den Weg. Nachgerechnet: nicht übernommen, nach dem Beenden übernommen, danach „schon da“ (SittingLog `merge`, Backup `Report.text`). `testRunningSittingIsNeverDroppedSilently`, `testMergeCountsEverything` |

M1 je Stelle:

| Stelle | Ergebnis |
|---|---|
| Reiter „Ansitz“ mit Sitzliste | bestanden, setzt die Uhr beim Erscheinen sofort (SitView:81-92) |
| Karte, Sitzseite, laufender Ansitz | Wert und Beschriftung richtig, sobald die Uhr der Karte stimmt; sonst O1 |
| Windwahl | bestanden bis auf O4 |
| Neuer Abschuss | nie ein alter Wind als jetziger; dafür O2 |
| Sicherung | enthält Wind nur je Abschuss, denselben wie im Formular |
| Mitteilungen | nennen keinen Wind; es gibt nur die Erinnerung zum Testende |

## 2. Neue Mängel

### O1, mittel, am Gerät zu bestätigen: Nach einem Reiterwechsel rechnen Karte und Sitzseite bis zu 30 Sekunden mit der alten Uhrzeit
- **Ablauf:** Karte um 14:50 zuletzt offen, dann Reiter „Ansitz“ oder „Strecke“. Um 16:40 ohne Netz auf „Ansitz“ einen Sitz antippen. Die Liste sagt „Wind NO, Vorhersage, Stand 14:05“, beste Wahl B. Die Sitzseite sagt „Wind jetzt“ SW, die Karte beste Wahl A. Nach höchstens 30 Sekunden springt es um. Beides nachgerechnet.
- **Von Hand:** Wind um 6:00 gewählt, danach anderer Reiter. Um 16:40 zeigt die Karte zuerst „Wind jetzt, von Hand“ ohne Uhrzeit.
- **Ursache:** `now` der Karte wird nur in einer Schleife gesetzt, die erst 30 Sekunden wartet und dann stellt (MapScreen:154-160). Beim Reiterwechsel bricht iOS diese Schleife ab und beginnt sie beim Zurückkommen neu. Die Sitzseite bekommt ihre Werte aus der Karte (MapScreen:226). Der Reiter „Ansitz“ stellt die Uhr zuerst und wartet danach.
- **Häufigkeit:** im Alltag oft, weil der Weg von „Ansitz“ zum Sitz immer über die Karte führt; sichtbar falsch, wenn seitdem eine volle Stunde oder mehr als eine Stunde vergangen ist. Gab es schon vorher, fehlte in der letzten Nachprüfung.
- **Lösung:** In der Schleife zuerst stellen, dann warten, dazu beim Zurückkehren in die App, wie in SitView:81-92. Besser eine gemeinsame Uhr für Karte und „Ansitz“. Auch die gewählte Stunde (`hour`) dabei prüfen.
- **Test:** Bedientest: Karte, Reiter „Ansitz“, Uhr zwei Stunden weiter, Sitz öffnen. Erwartet: sofort derselbe Wind wie in der Liste.

### O2, mittel, neu durch M1: Handwind fehlt still im Abschuss, sobald er älter als 3 Stunden ist
- **Ablauf:** Um 18:00 Wind von Hand gewählt und angesessen, Abschuss um 21:05. Die Karte zeigt „Wind SW, Stand 18:00“, der Eintrag bekommt keinen Wind. Das Formular sagt nichts dazu. Um 21:00 wäre er noch dabei gewesen. Nachgerechnet.
- **Folge:** Der Wind lässt sich im Formular weder wählen noch später nachtragen (Forms:564-567, 786). Der Abschuss zählt für immer unter „Ohne Windangabe“ und fehlt in „Wind bei deinen Erfolgen“. Bis `2fc114ca0` wurde der Handwind des Tages übernommen.
- **Häufigkeit:** oft bei langem Ansitz, denn Apple Wetter ist ab Werk aus und der Wind kommt dann nur von Hand.
- **Lösung:** Den Wind im Formular zeigen und wählbar machen, auch beim Bearbeiten. Ist der Handwert zu alt, steht dort „Wind von 18:00 übernehmen?“ statt nichts.
- **Test:** Handwind 18:00, Eintrag 21:05: Das Formular bietet den Wind mit Uhrzeit an; nach der Wahl steht er im Eintrag und in der Sicherung.

### Kleine Mängel

| Nr. | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| O3 | Mit Netz kann der Wind kurz hin und her springen: gemessen 14:55 SW, ab 15:26 die Vorhersage W, bis neu geladen ist. Beides liegt bei 30 Minuten, nachgesehen wird aber nur alle 10 Minuten (WindStore `refreshAfter`, JagdKarteApp:48-53). Höchstens etwa 10 Minuten, richtig beschriftet | Messwert erst nach etwa 45 Minuten durch die Vorhersage ersetzen, nach 30 weiter neu fragen | gemessen 14:55, um 15:32 gilt noch der Messwert |
| O4 | Die Windwahl zeigt einen abgelaufenen Wind weiter als gewählt, ohne Uhrzeit, während die Karte „unbekannt“ sagt: Handwind von gestern um 0:05, höchstens 10 Minuten lang (MapScreen:1185, `?? wind.direction`) | Rückfall auf `wind.direction` streichen | Handwind 22:00, um 0:05 ist nichts gewählt |
| O5 | Liegt der Stand an einem anderen Tag, passt der Satz in fünf Sprachen nicht: „previsión de las 20 dic, 14:05“, ebenso FR, IT, PL, PT (`net.off.forecast`, `wind.asOf`, `wind.forecast.asOf`). Selten, verständlich | eigener Text für einen Stand mit Tag | Texte mit Tag in 8 Sprachen ansehen |

## 3. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Überall derselbe Wert | bis auf O1 und O4 | Karte, Sitzseite, „Ansitz“, Windwahl, Bezahlseite und Abschuss fragen `current(at:)` |
| Über Mitternacht | bestanden | gemessen 23:40: um 0:20 noch jetzt, um 1:00 „Stand 20. Dez., 23:40“, nach 3 Stunden unbekannt; mit Vorhersage deren Stunde. Handwind von gestern gilt nie |
| Zeitumstellung | bestanden | beide Nächte in den Zeitfolgen, dazu `testCurrentWindAcrossDaylightSaving` |
| App bleibt im Speicher | bis auf O1 | nach 9 Tagen ohne Netz „unbekannt“ |
| Neustart ohne Netz | bestanden | Stundenwerte sind weg, der letzte Messwert steht mit Uhrzeit da, nach 3 Stunden unbekannt |
| Ohne jede Vorhersage | bestanden | kein erfundener Wert, nichts über später |
| Nützliche Anzeige verloren? | ja, O2 | sonst nichts; neu bleibt der Tagesplan ohne Netz auch nach 3 Stunden stehen |
| Sprachen | bestanden bis auf O5 | 480 Texte je Sprache, gleiche Schlüssel und Platzhalter; `scripts/check_strings.py`: „Übersetzungen OK“ |
| Datenschutz | bestanden | CA92.1 und C617.1 in `Resources/PrivacyInfo.xcprivacy`; es verlässt nichts Neues das Gerät, `APP.md` nennt weiter die auf etwa 1 km gerundete Reviermitte |

## 4. Wartet auf Fotos (noch kein Lauf zu diesem Stand)

- 45-sitz-handwind-alt, 46-sitz-vorhersage-ohne-netz, 47-karte-vorhersage-ohne-netz (neu in `screenshots.txt`).
- „Wind um 14:05“ und „Vorhersage“ am Kranz und an der Fahne des laufenden Ansitzes: Passt der längere Text, auch mit Tag davor und in größter Schrift?
- Windzeile der Sitzseite auf schmalen iPhones, die lange Meldung nach dem Einlesen.

## 5. Nicht prüfbar

Bau und Tests dieses Stands, O1 am Gerät, Apple Wetter mit echtem Zugang, echtes Verhalten ohne Netz, dazu weiter N1 am Gerät.


# 27.12., Funktion nach O1–O5

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten.

| Was | Beleg |
|---|---|
| Geprüfter Stand | `642ec01d0` (`claude/jagdkarte-leitbild`), verglichen mit `1321dbb3b` (32 Dateien, ein Commit) |
| Prüflauf | **Keiner auf GitHub.** Lauf 52178353910 (`85b7268ab`, App gleich) wurde abgebrochen, der Fotolauf 52184211437 wartet. Die 147 grünen Tests auf dem Mac sind eine Angabe des Hauptstrangs, das Protokoll lag nicht vor |
| Tests | 140 → 147, sieben neue. Keine alte Testzeile geändert oder entfernt |
| Eigene Rechnung | Windregeln, Uhr, Reiterwechsel, Angebot und Texte unter Linux übersetzt: 31 Tests der App laufen durch. Dazu 20.000 zufällige Einträge und 20.000 zufällige Bedienschritte. Fünf absichtlich eingebaute Fehler: Die Tests schlagen jedes Mal an |
| Nur gelesen | die Ansichten selbst, die Rückkehr in die App |

Pfade ohne Ordner liegen unter `Apps/JagdKarte/Sources/` oder `Apps/JagdKarte/Sources/Views/`.

**Urteil: noch nicht bestanden, wegen P1 (mittel).** O1 bis O5 sind im Code behoben, M1 bis M3 gelten weiter. P1 ist neu durch O2. Kein schwerer Fehler. Auch danach gilt das Urteil erst mit grünem Prüflauf.

## 1. O1 bis O5, M1 bis M3

| Punkt | Ergebnis | Beleg |
|---|---|---|
| O1 Reiterwechsel, Sitz öffnen | bestanden im Code | Karte, Sitzseite, „Ansitz“ und Windwahl lesen eine Uhr; sie wird gestellt, bevor die neue Seite gezeichnet wird (PlacePicker:14-24, MapScreen:88, SitView:31). 20.000 Schritte: 0 Abweichungen. `testSeatAndListShareOneClock` |
| O1 Rückkehr in die App | bestanden im Code, kein Test | RootView:81-88, dazu alle 30 Sekunden |
| O1 Mitternacht | bestanden im Code | Ein im Ansitz vorab gewählter Tag wird zu heute (SitView:83, MapScreen:132) |
| O1 gewählte Stunde | bestanden | Eine vergangene Stunde gilt nie weiter (AppClock `upcoming`). `testClockAgesHandWindAndChosenHour` |
| O2 nie still weg | bestanden | „ohne Windangabe“ steht da, Wind unter „Ort, Zeit, Wind“ wählbar; 18:00 Handwind, 21:05 Abschuss: „Wind SW 3 Bft von 18:00 übernehmen?“ (Forms:534-538, 577-593) |
| O2 nie still alt übernommen | bestanden | Zufallsrechnung: kein Wert über 3 Stunden, ab einer Stunde immer mit Uhrzeit. Das Angebot selbst: P1 |
| O2 Bearbeiten | bestanden | Der gespeicherte Wind bleibt, auch bei geänderter Zeit; der Wind von jetzt kommt nie von selbst hinein (Forms:748, 801; EntryWind `automatic`). `testEntryWindCanBeChosen` |
| O3 Springen mit Netz | bestanden | 45 Minuten (WindStore `measuredFor`). `testMeasuredWindDoesNotFlicker` |
| O4 Windwahl nach Mitternacht | bestanden | WindStore `choice`, MapScreen:1179-1181. `testPickerForgetsYesterday` |
| O5 Stand mit Tag | bestanden | eigene Texte in 8 Sprachen gelesen, SeatOutlook `loaded`. `testStampWithDayHasItsOwnText` |
| M1, M2 | gelten weiter | ihre Tests laufen in der eigenen Rechnung durch |
| M3 | gilt weiter | Sicherung und Ansitz-Liste unverändert |

## 2. Neue Mängel

### P1, mittel, neu durch O2: Zu einem Abschuss von einem anderen Tag bietet das Formular den heutigen Apple-Wind an
- **Ablauf:** Apple Wetter ist an, heute 16:40 geladen. Man öffnet einen Abschuss vom 3. Oktober ohne Wind oder trägt einen von gestern nach. Unter Ort und Zeit steht der Knopf „Wind SW 3 Bft von 16:40 übernehmen?“. Nachgerechnet für gestern 7:00 und den 3. Oktober 18:00.
- **Folge:** Der Tag fehlt, darum liest es sich wie der Wind jenes Tages. Nach dem Tipp steht „3. Okt., 18:00 … Wind SW 3 Bft, Stand 16:40“, und der falsche Wind zählt unter „Wind bei deinen Erfolgen“.
- **Ursache:** Für Apple-Werte prüft `isValid` nur, ob sie zu alt sind, nicht, ob der Eintrag lange davor liegt (WindStore `isValid`, `offer`). Handwind ist richtig: nur vom selben Tag.
- **Häufigkeit:** bei eingeschaltetem Apple Wetter bei jedem Nachtragen von früheren Tagen und jedem Bearbeiten eines alten Eintrags ohne Wind. Ab Werk ist Apple Wetter aus, und es braucht einen Tipp.
- **Lösung:** Nur anbieten, wenn der Wind vom selben Tag wie der Abschuss stammt oder höchstens einige Stunden neben ihm liegt.
- **Test:** Apple-Wind 20.12., 16:40; Abschuss 19.12., 7:00 und 3.10., 18:00, neu und beim Bearbeiten: kein Angebot. Abschuss 20.12., 21:05 mit Handwind von 18:00: weiter ein Angebot.

### Kleiner Mangel

| Nr. | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| P2 | Nachtansitz: Handwind um 22:00 gewählt, Abschuss um 0:20. Es steht „ohne Windangabe“, ein Angebot fehlt, obwohl der Wind erst gut zwei Stunden alt ist; vor Mitternacht wäre er von selbst eingetragen. Ebenso ein Abschuss von 23:50, der um 0:20 eingetragen wird, sobald der Handwind weggeräumt ist (WindStore `isValid`, `revalidate`). Klein, weil sichtbar und von Hand wählbar | Handwind für das Angebot einige Stunden über Mitternacht behalten | Handwind 22:00, Eintrag 0:20: Angebot mit 22:00 |

## 3. Weiteres

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Verlorene Funktionen | keine | |
| Sprachen | bestanden | 487 Texte je Sprache, gleiche Schlüssel und Platzhalter; `scripts/check_strings.py`: „Übersetzungen OK“ |
| Datenschutz | bestanden | CA92.1 und C617.1 vorhanden; es verlässt nichts Neues das Gerät, `APP.md` nachgezogen |

## 4. Wartet auf Fotos

- 48-abschuss-wind-angebot (neu), 43 und 45 bis 47.
- Zeile unter dem Ort mit „ohne Windangabe“ oder Wind samt Stand, und der Knopf „… übernehmen?“, auf schmalen iPhones, in langen Sprachen und größter Schrift.

## 5. Nicht prüfbar

O1 als Bedienung am Gerät, Rückkehr in die App, Apple Wetter mit echtem Zugang, echtes Verhalten ohne Netz, N1 am Gerät, das Protokoll des Mac-Laufs.


# 28.12., Funktion nach P1 und P2

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten.

| Was | Beleg |
|---|---|
| Geprüfter Stand | `81b695bc3` (`claude/jagdkarte-leitbild`), verglichen mit `642ec01d0` (21 Dateien, ein Commit) |
| Prüflauf | **Keiner auf GitHub.** 153 Tests ohne Fehler auf dem Mac sind eine Angabe des Hauptstrangs, das Protokoll lag nicht vor |
| Tests | 147 → 153, sechs neue. Zwei alte Zeilen in `testOldHandWindIsOffered` rufen den Angebotstext jetzt mit der Zeit des Abschusses auf, die Erwartung ist dieselbe. Nichts abgeschwächt oder entfernt |
| Eigene Rechnung | Windregeln, Formular-Wind und Texte unter Linux übersetzt: 37 Tests der App laufen durch. Dazu 30.000 zufällige Fälle (Apple und Hand, mit und ohne Vorhersage, Neustart, Aufräumen, beide Umstellungsnächte): 0 Abweichungen. Acht absichtlich eingebaute Fehler: Die Tests schlagen jedes Mal an |
| Nur gelesen | `Forms.swift` und die übrigen Ansichten |

Pfade ohne Ordner liegen unter `Apps/JagdKarte/Sources/` oder `Apps/JagdKarte/Sources/Views/`.

**Urteil: Funktion bestanden.** P1 und P2 sind behoben. Kein schwerer und kein mittlerer Mangel, drei kleine. Endgültig erst mit grünem Prüflauf auf GitHub.

## 1. P1, P2 und die Stundenregel

| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 Wind von heute zu früherem Tag | bestanden | Gestern und 3. Oktober: „ohne Windangabe“, kein Angebot, neu und beim Bearbeiten, Apple und Hand (WindStore `fitting`, `offer`). `testWindOfTodayIsNotOfferedForEarlierDays` |
| P2 über Mitternacht | bestanden | Handwind 22:00, Abschuss 0:20: steht mit „Stand 20. Dez., 22:00“ da; ab 3 Stunden als Angebot mit Tag, ab 6 Stunden nichts. `testNightWindSurvivesMidnightForTheEntry` |
| Höchstens 6 Stunden, bis 3 von selbst | bestanden | beide Richtungen, beide Quellen; Zufallsrechnung ohne Verstoß. `testOfferLimitIsTheSameBothWays` |
| Zeitumstellung | bestanden | es zählen echte Stunden. `testEntryWindAcrossDaylightSaving` |
| Neustart | bestanden | Der letzte Wert liegt mit Uhrzeit auf dem Gerät, höchstens 24 Stunden (WindStore `latestKey`, `revalidate`) |
| Nachtragen | bestanden | Abschuss 17:10, Eintrag am nächsten Morgen: Angebot des Windes von 16:40, nichts von selbst |
| Bearbeiten | bestanden bis auf Q1 | gespeicherter Wind bleibt, nichts kommt von selbst hinein |
| Datum im Formular geändert | bestanden | Übernommener Wind fällt über 6 Stunden weg, selbst gewählter bleibt (Forms:565, EntryWind `moved`; Anschluss nur gelesen). `testTakenOfferLeavesWithTheDate` |
| Gemerkter Wind nie „jetzt“ | bestanden | `latest` ist privat und wird nur in `fitting` und `offer` gelesen. Karte, Sitzseite, „Ansitz“, Windwahl und Bezahlseite fragen weiter `current` oder `choice` |
| Vergessen | bestanden | Apple aus, Revier weg, alles gelöscht, Richtung abgewählt. `testLatestWindIsForgotten` |

## 2. Kleine Mängel

Alle drei gab es im Kern schon vor diesem Lauf. Sie halten nichts auf.

| Nr. | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| Q1 | Abschuss von 16:30 ohne Wind um 17:00 bearbeiten: kein Angebot, obwohl Wind von 16:40 da ist. Um 20:00 erscheint es. `offer` schweigt, sobald ein neuer Eintrag den Wind von selbst bekäme, beim Bearbeiten kommt er aber nie von selbst (WindStore `offer`, Forms:582). Selten, von Hand wählbar | Beim Bearbeiten jeden passenden Wind anbieten | Bearbeiten, Wind 16:40, Abschuss 16:30, jetzt 17:00: Angebot |
| Q2 | Es wird nur der letzte Wert gemerkt. Handwind SW um 22:00, Abschuss 22:10, Apple lädt um 0:10 N, Eintrag um 0:20: Es steht N „Stand 21. Dez., 0:10“ da, nicht der Handwind. Ebenso, wenn man den Wind zwischen Schuss und Eintrag neu stellt. Klein, weil der Stand dabeisteht und die Stundenregel eingehalten ist | Die Werte der letzten 24 Stunden merken und den nächstgelegenen nehmen | genau dieser Ablauf: SW von 22:00 |
| Q3 | Eine angebotene Vorhersage-Stunde heißt „Wind … von 17:00 übernehmen?“ und danach „Stand 17:00“, ohne das Wort Vorhersage (WindStore `offer`, EntryWind `source`) | Vorhersage auch im Angebot benennen | Angebot aus Stundenwert: Text und Stand nennen „Vorhersage“ |

## 3. Weiteres

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Verlorene Funktionen | keine | Angebote über 6 Stunden entfallen mit Absicht |
| Sprachen | bestanden | 488 Texte je Sprache, neuer Text in allen acht gelesen; `scripts/check_strings.py`: „Übersetzungen OK“ |
| Datenschutz | bestanden | CA92.1 und C617.1 vorhanden; der gemerkte Wind bleibt auf dem Gerät, `APP.md` nennt ihn |

## 4. Wartet auf Fotos

- 48-abschuss-wind-angebot, 43 und 45 bis 47.
- Kein Bild bestellt: Angebot und Zeile unter dem Ort mit Tag („vom 20. Dez., 22:00“), auf schmalen iPhones, in langen Sprachen und größter Schrift.

## 5. Nicht prüfbar

Bedienung des Formulars am Gerät, Apple Wetter mit echtem Zugang, echtes Verhalten ohne Netz, N1 am Gerät, das Protokoll des Mac-Laufs.
