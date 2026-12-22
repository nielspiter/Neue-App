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
