# Astrologie (Aspekta): Vorprüfung Teil B (Funktion), 22.12.2026
Geprüft: `claude/astrologie-leitbild` **9f0fc4127** (neuester Commit), nur gelesen. Kein Design, keine neuen Bilder. Pfade ohne Angabe: `Apps/Astrologie/`.
**Beleg Simulator:** CI-Lauf 51003453651 gilt genau für 9f0fc4127: App-Bau grün, 48 Tests, 0 Fehler, keiner übersprungen (Protokoll gelesen). Kern-Tests liefen dort nicht. Foto-Lauf 51068239811 wartet noch.
**Selbst ausgeführt:** Rechen-Dateien der App unverändert auf Linux übersetzt (nur `TimeZone.gmt` ergänzt) und nachgerechnet; `check_strings.py` „Übersetzungen OK“, 8 Sprachen je 328 Texte, Platzhalter gleich. Aussagen zur Oberfläche unten stammen aus dem Quelltext.
**Urteil:** Die Himmelsrechnung ist sehr gut, kein Fund. Fehler stecken in dem, was die App daraus macht: Muster-Bericht, Tagesbegründung, gemerkter Standort.

## Himmelsrechnung: in Ordnung
Vergleich mit Swiss Ephemeris (6000 Zufallszeitpunkte 1920–2040, Breite ±89°) und zusätzlich NASA/JPL DE421 über Skyfield (2500 davon).
| Größe | größte Abweichung |
| --- | --- |
| Sonne, Mond / übrige Planeten / Pluto | 0,004° / 0,006° / 0,017° (beide Pakete gleich) |
| Falsches Zeichen | 4 von 66.000 (Uranus 2, Pluto 2, direkt auf der Zeichengrenze) |
| Rückläufigkeit (aus der App-Bahn abgeleitet) | 0 Fehler. Die App zeigt sie nirgends an; im Soll auch nicht verlangt |
| Aszendent, MC, auch über dem Polarkreis | 0,0015° |
| Häuser nach Placidus bis 66° | 0,0009°; darüber ganze Zeichen, mit Hinweis |
| Mondphase / Höhe und Richtung am Himmel | 0,003° / 0,017° |
| Auf-/Untergang, 900 Tage, Nord und Süd | bis 60° Breite 2 s, bis 80° 10 s, bis 89° 6 Min. (Sonne streift den Horizont). Alle 196 Tage ohne Ereignis richtig leer |
| Ortszeit am Geburtsort, 12.000 Fälle, 29 Zonen, 3 iPhone-Zonen | 81 Abweichungen, nur Teheran 59, Apia 12, Kairo 5, Lissabon 5; vermutlich verschiedene Stände der Zeitzonen-Daten auf dem Prüfrechner. Am iPhone gilt Apples Stand: **am Gerät ungeprüft** |
| Ohne Uhrzeit, mit Ort: Zeichenwechsel am Tag | 4000 Fälle, 0 falsche Zeichen (ohne Ort siehe N6) |

## Aufgaben P1–P8
| ID | Stand | Beleg und Lücke |
| --- | --- | --- |
| P1 | teilweise | Zufalls- und Muster-Test grün; eigene Probe 5 % Fehlalarm. Aussage trotzdem falsch, weil die Eingangsdaten gekappt sind (N1) |
| P2 | teilweise | `testDiaryEntryWithPhotoCanBeSavedChangedAndDeleted` grün. Bild der Liste fehlt |
| P3 | bestanden | `testCompanionUsesBirthTimeAndPlace` grün: 1 Uhr/23 Uhr, Aszendent, wieder gelesen. Der Vergleichs-Satz selbst: N7 |
| P4 | teilweise | `testRiseAndSetMatchSwissEphemeris`, `testMoonPhase…` grün. Standort veraltet (N3) |
| P5 | teilweise | Genauigkeit und Umschalter grün. Mond ohne Uhrzeit an zwei Stellen doch gezeigt (N6) |
| P6 | teilweise | Mitternacht-Test und Mitteilungstext grün, Tageskarte 1080×1350. Begründung schwach (N2). Eintreffen am Gerät ungeprüft |
| P7 | teilweise | Lösch-, Alters- und Ortstests grün. Sperre am Knopf nur im Quelltext, Datenschutztext falsch (N4) |
| P8 | teilweise | Test prüft nur Speichern der Antwort, nicht das Öffnen der Seite. Französisches Bild fehlt |

## Neue Aufgaben
**N1 Muster-Bericht vergleicht mit falschen Tagen · hoch** · `Sources/Model/DailyText.swift:32`, `Sources/Model/Models.swift:121-123`, `Sources/Views/DiaryViews.swift:508`
a) Gespeichert werden je Tag nur die 6 stärksten von im Mittel 17 geltenden Transiten. Fehlt einer in der Liste, zählt der Tag als „sonst“, obwohl er galt. Beispiel mit der App-Demo-Person, 60 Tage ab 22.12.2026: „Neptun Quadrat Mars“ gilt an 60 von 60 Tagen, gespeichert an 41. Die App könnte schreiben „An 41 Tagen mit … lag deine Stimmung bei … (sonst …)“, dabei gibt es keinen Sonst-Tag. In 200 Tagebüchern zu 60 Tagen: 358 von 373 prüfbaren Einzel-Transiten sind in Wahrheit weniger als 3 Phasen; die Regel „eine lange Phase ist kein Muster“ wird so umgangen. `testOneLongPhaseIsNoPattern` merkt es nicht, weil er mit erfundenen Schlüsseln arbeitet.
b) Geburtszeit später berichtigen → alte Einträge behalten die Transite des alten Horoskops, „Transite an diesem Tag“ und Bericht mischen beides.
c) Wer täglich nachsieht, bekommt bei reinem Zufall in 90 Tagen mit 20–34 % mindestens einmal ein „Muster“ (je 300 Läufe); der Text nennt höchstens 5 von 100.
Abnahme: alle geltenden Transite je Tag, bei neuen Geburtsdaten neu gerechnet; Test: dauernd geltender Transit ergibt nie einen Fund. Inhaber nein.
**N2 „Weil heute“ stimmt oft nicht · hoch** · `Sources/Astro/Transits.swift:13-42`, `Sources/Model/DailyText.swift:32-38`, `Sources/Views/TodayView.swift:102`
Der Satz ist **einer von 12 festen**: Der Himmel wählt die Gruppe (gut, gemischt, schwer), der Kalendertag den Satz. Der genannte Grund ist nur der stärkste Einzel-Transit. Gemessen (200 Horoskope, je 90 Tage): an 8 % der Tage widerspricht der Grund dem Satz, z. B. „Etwas Neues anfangen fühlt sich heute weniger schwer an. Weil heute: Pluto Opposition Geburts-Merkur“. Derselbe Grund steht bei der Hälfte der Horoskope 44 Tage oder länger am Stück da, in 30 Tagen nur 2,3 verschiedene. Mond-Transite kommen an 1 % der Tage vor; die Store-Beschreibung (STORE.md:33) wirbt genau damit. In 30 Tagen nur 7 verschiedene Sätze; SOLL X3 verlangt unter 10 % Wiederholung, der Test nur mehr als 3 verschiedene.
Abnahme: Grund passt immer zur Gruppe; schnelle Transite vorrangig oder langsame ehrlich „seit …“; mehr Sätze; Test nach X3. Inhaber nein.
**N3 Alter Standort gilt für immer als „dein Standort“ · hoch** · `Sources/Model/SkyPlace.swift:26-28`, `Sources/Views/SkyScreen.swift:70-72`
In Wien Standort erlauben, nach New York fliegen, „Heute“ öffnen: Sonne auf 01:42, unter 10:03 (Wiener Himmel in New Yorker Zeit; richtig 07:16 und 16:32). „Himmel“ schreibt „Himmel an deinem Standort“, und der Knopf zum Aktualisieren ist dann ausgeblendet; nur die Kamera holt einen neuen. Gilt auch nach Entzug der Erlaubnis.
Abnahme: Zeitzone und Zeitpunkt mitmerken, bei Abweichung neu holen oder den Ort als „zuletzt“ kennzeichnen; Knopf immer da; Test mit Zonenwechsel. Inhaber nein.
**N4 Datenschutztext gegen Code · hoch vor Einreichung** · `docs/astrologie/privacy.html`, `Packages/PhotoCore/Sources/PhotoCore/Access/Keychain.swift:4-5,42-49`, `AI/AnalysisClient.swift:137-141`
„Das Löschen der App entfernt sie ebenfalls“ ist falsch: Gratis-Zähler und Geräte-Kennung liegen im Schlüsselbund und bleiben laut Code-Kommentar gerade nach Neuinstallation erhalten. Die Kennung bleibt auch nach „Alle Daten löschen“, das steht nirgends. Mitgeschickt wird außerdem das Land (an unseren Vermittler, für diese App nicht an OpenAI). Englische Fassung nennt Kennung und USA nicht. Name, Anschrift, E-Mail sind Platzhalter, auch auf der Hilfeseite.
Sonst stimmig: nur Foto ohne Ortsdaten, Anfrage mit `store: false`, Vermittler speichert nichts. Inhaber **ja** (nur Kontaktangaben).
**N5 Versprechen, die nicht stimmen · mittel, Prüfnotiz hoch** · `STORE.md:15`, Texte `paywall.sub`, `compare.empty`, `Sources/Views/ChartScreen.swift:217`
Prüfnotiz an Apple: „tap Try with example data“, diesen Knopf gibt es nicht. Bezahlseite: „Vergleiche bleiben gratis“, die Tabelle darunter sagt 2, und ab der dritten Person kommt die Bezahlseite; „Jede Person ist im Preis enthalten“ steht auch ohne Abo.
Abnahme: Texte in 8 Sprachen und Prüfnotiz passen zum Verhalten. Inhaber nein.
**N6 Ohne Geburtszeit wird der Mond doch gezeigt · mittel** · `Sources/Views/SkyScreen.swift:128,407`, `Sources/Views/ChartScreen.swift:292`, `Sources/Views/BirthWheel.swift:114`
Ohne Uhrzeit speichern, Kamera öffnen: Am Mond steht z. B. „bei deiner Geburt: 14° Krebs“, um bis zu etwa 7° geraten. Im Vergleich zeichnet das Rad Linien zum Mond der anderen Person, direkt darunter steht, Mond-Winkel seien weggelassen. Ohne Ort wird mit Weltzeit gerechnet: genanntes Mondzeichen bei Geburt in Sydney in 4 % falsch, New York 0,7 %, Wien 0,1 %.
Abnahme: überall nur `reliable`; ohne Ort Spanne über alle Zeitzonen. Inhaber nein.
**N7 Vergleich: gleiche Menschen gelten als „verschieden“ · mittel** · `Sources/Views/ChartScreen.swift:268-271`
Sich selbst oder einen Zwilling eintragen: alle Verbindungen „Verschmilzt“, Überschrift trotzdem „… gerade weil ihr verschieden seid“, weil Konjunktionen als nicht leicht zählen. Bei Geburt in derselben Woche in 90 % der Fälle so.
Abnahme: Konjunktionen eigener Fall; Test mit gleichen Daten. Inhaber nein.
**N8 Krisen-Hinweis lückenhaft · mittel** · `Sources/Views/DiaryViews.swift:103,210-211`
„Ich will sterben“, „want to die“, „quiero morir“, „chcę się zabić“ lösen nichts aus. Die Hilfe-Adresse ist einfacher Text und nicht antippbar.
Abnahme: Wortliste je Sprache mit Test, Adresse als Link. Inhaber nein.

## Kleiner
- Mitteilungen: „jedes Öffnen verlängert das“ gilt nur bei Neustart der App oder im sichtbaren Profil (`RootView.swift:57`, `ProfileScreen.swift:46`); bleibt die App 30 Tage im Hintergrund, enden sie still.
- Geburtsdaten erneut öffnen und sichern verschiebt die Zeit um 1 Stunde, wenn sie in die Sommerzeit-Lücke der iPhone-Zone fällt (`Models.swift:75`; 1–3 von 12.000). Mit buddhistischem Kalender am iPhone wird aus 1992 das Jahr 1449 (`Models.swift:74`, nachgestellt).
- Einzelnen Eintrag löschen („endgültig“): KI-Stichworte bleiben im Zwischenspeicher, bis „Alle Daten löschen“ ihn leert (`ResultCache.swift`).

## Ohne Fund
Keine Aussagen zu Gesundheit, Geld oder Tod als Tatsache; Hinweis „Unterhaltung, keine Wissenschaft“ auf Heute und Profil (einzelne Sätze wie „Du findest leichter die richtigen Worte“ klingen aber als Vorhersage). Alte Daten: gespeicherte Felder seit b8e3e6740 (TestFlight) unverändert, also lesbar; Update selbst am Gerät ungeprüft. „Alle Daten löschen“ entfernt App-Daten, Zwischenspeicher und Zustimmung. Erinnerungs-Schalter zeigt „an“ nur, wenn geplant. Preise nur von Apple, Beispielpreise nur in Debug-Bauten, „gratis testen“ nur bei Anspruch. Keine verbotenen Apple-Felder. Tests nicht abgeschaltet.
**Nicht prüfbar:** Kamera, Kompass, Standort, KI-Fotoerkennung, dunkel, große Schrift, Bezahlseite im Bild.

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Himmelsrechnung, Geburtsdaten, Tagessatz, Vergleich, Muster-Bericht, Standort, Mitteilungen und Hilfe-Wörter unverändert unter Linux übersetzt und mit eigenen Fällen nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf bei GitHub | `9f0fc4127` (22.12.) | Lauf 51003453651, 48 Tests |
| N1 bis N8 bearbeitet | `461ab4efb` (22.12.) | Lauf 51124399965 rot: Es fand sich kein Mac, gebaut wurde nichts |
| Letzte grüne Tests laut Commit-Text | `b08e3c800` (25.12.) | „92 Tests gruen“, dazu kein Lauf bei GitHub |
| Heute | `a94e38392` (26.12.) | sechs Commits später, vier davon ausdrücklich „ungetestet“, kein Prüflauf; 101 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Astrologie/Sources/`.

**Urteil: fast bestanden, noch nicht frei.** Die Rechnung ist sehr gut, auch bei alten Zeitzonen und auf der Südhalbkugel. N1 bis N8 sind bis auf Reste behoben, keine Hauptfunktion ist verloren. Offen: ein mittlerer Mangel (M1), acht kleine, und ein Prüflauf zum heutigen Stand.

## 1. Eigene Rechnung

Vergleich mit dem Python-Paket ephem 4.2.1; Aszendent mit eigener Suche nach dem aufgehenden Punkt; Zeitzonen mit tzdata 2026.

| Prüfung | Ergebnis |
|---|---|
| Sonne bis Pluto, 3000 Zeitpunkte 1901–2050 | bestanden: Sonne 0,001°, Mond 0,003°, übrige höchstens 0,006°, Pluto 0,016°; kein falsches Zeichen |
| Aszendent bis 89° Nord und Süd; Häuser nach Placidus bis 66° | bestanden: 0,002° und 0,001°; ab 66° ganze Zeichen mit Hinweis (ChartScreen:118-122) |
| 28 feste Geburten: Berlin Juli 1945 (+3), Juni 1947 (+3), 1946, 1948, 1949; Bonn vor und nach dem 6.4.1980; Wien, Zürich 1980, London 1970, Istanbul, Moskau, Sydney, Buenos Aires, Auckland, Tromsø, Reykjavík | alle Zeitversätze, Zeichen und Aszendenten richtig; erneut geöffnet steht dieselbe Uhrzeit da |
| 8000 zufällige Ortszeiten 1930–2007, 16 Zonen | 0 Abweichungen. Am iPhone gilt Apples Zeitzonen-Stand, dort ungeprüft |
| Zeichenwechsel am selben Tag (Berlin 19./20.4.1980) | 23 Uhr Widder, 1 Uhr Stier: richtig |
| Ohne Uhrzeit, 4000 Tage | nie Aszendent, Häuser oder Mondgrad. Mond an 1807 Tagen offen („Krebs oder Löwe“), immer richtig. Viermal nennt die App bei Venus, Uranus oder Pluto genau an der Grenze ein Zeichen zu viel, also vorsichtig |
| Auf- und Untergang, Wien, Tromsø (Sonne geht nicht auf), Sydney | bestanden, höchstens 2 Sekunden Abstand (Tromsø ohne Gegenrechnung) |
| Winkel und Orben, 24 Horoskope je 60 Tage | 24.116 Winkel, 0 falsch; bei Sonne bis Pluto fehlt keiner |
| Rückläufig | wird nirgends gezeigt und nirgends versprochen; die Bahn stimmt |

## 2. Alte Aufgaben N1 bis N8

| ID | Stand | Beleg |
|---|---|---|
| N1 Muster-Bericht | **bestanden** | Alle Winkel je Tag neu gerechnet, mit den heutigen Geburtsdaten (DailyText:204-216, Models:185). Geprüft nur nach 14, 28, 56 … Tagen. Eigene Probe bis Tag 56: Zufallsfund in 2 von 200 Tagebüchern, bei zusammenhängender Stimmung 6 von 200; ein deutliches Muster in 60 von 60 erkannt. `testPermanentTransitIsNeverReported` |
| N2 „Weil heute“ | **bestanden** | Satz und Grund kommen aus demselben Winkel (DailyText:46-54). 1440 Tage: 0 Widersprüche, kein Tag ohne Grund. In 30 Tagen im Mittel 97 % verschiedene Sätze, schlechtester Monat 87 % |
| N3 Alter Standort | **bestanden**, Rest K1 | Wien, dann New Yorker Zeit: gilt als „letzter Standort“ mit Wiener Uhrzeit (SkyPlace:34-50); Knopf immer da; Entzug der Erlaubnis löscht den Ort |
| N4 Datenschutztext | **bestanden**, Kontakt offen | Kennung, Land, Schlüsselbund und USA stehen deutsch und englisch da. Name, Anschrift, E-Mail sind weiter Platzhalter. Inhaber **ja** |
| N5 Versprechen | **bestanden**, Rest K2 | „Zwei Personen sind gratis“ in 8 Sprachen, Bezahlseite nennt 3 Fotos und 2 Freunde |
| N6 Mond ohne Uhrzeit | **bestanden** | Kamera, Rad und Vergleich nehmen nur gesicherte Stellungen (TransitText:42-45, BirthWheel:61,88,199). Ohne Ort zählt der Tag auf der ganzen Erde |
| N7 Gleiche Menschen | **bestanden** | 300 von 300 mit sich selbst und 298 von 300 aus derselben Woche: „viel gemeinsam“. Fremde Paare verteilen sich auf alle vier Sätze |
| N8 Krisen-Hinweis | **bestanden**, Rest K3 | Alle vier alten Beispiele lösen aus, Adresse ist antippbar (DiaryViews:172) |

Auch die alten kleinen Punkte sind behoben: Mitteilungen planen bei jedem Öffnen neu (RootView:65), Uhrzeit ohne Verschiebung, Löschen eines Eintrags leert die Stichworte.

## 3. Übrige Funktionen

| Punkt | Ergebnis |
|---|---|
| Versprechen zu Gesundheit, Geld, Schicksal | bestanden: Tagessätze und Tipps in allen 8 Sprachen nach Stichwörtern durchsucht, die deutschen ganz gelesen; nur Anregungen. „Unterhaltung, keine Wissenschaft“ auf Heute und Profil, im Vergleich „So deutet es die Astrologie“ |
| Fremde Personen, Geburtsdaten | nur auf dem iPhone; an die KI geht nur das Foto (Recipe:119) |
| Löschen | Person, Eintrag und „Alle Daten“ da; auch Standort, Mitteilungen, Zwischenspeicher, Kennung (AppRules:85-98) |
| Erinnerungen | 30 Tage voraus, Text gleich wie auf „Heute“; Schalter nur an, wenn wirklich geplant |
| Verloren durch den Umbau | nichts. Der Bogen mit Auf- und Untergang steht als Text unter „Himmel“, der Stimmungs-Streifen ist jetzt die Mondscheibe |
| Tests | nicht abgeschwächt. Entfernte Zeilen gehören zu ersetzten Teilen und haben gleichwertige oder strengere Nachfolger |
| 8 Sprachen | je 590 Texte, `check_strings.py` „Übersetzungen OK“ |

## 4. Mängel

### M1, mittel: Ohne KI-Adresse gilt ein Beispiel als Ergebnis des eigenen Fotos
- **Ablauf:** Bau ohne Adresse, eigenes Foto aufnehmen. Nach 2,6 Sekunden steht darunter „Im Bild erkannt: Nudeln, Abendessen, Käse“ und „Ein gedeckter Tisch: Du hast dir heute Zeit zum Essen genommen“. Dazu „Das Foto ging dafür an einen KI-Dienst“, obwohl nichts gesendet wurde. Beim Sichern landet das Beispiel im Tagebuch, und eine der drei Gratis-Auswertungen ist verbraucht.
- **Ort:** AspektaApp:24-25 lädt `DemoDiary.json` in jedem Bau; Kern AI/AnalysisClient:110-116 und Capture/ScanFlow:678; RootView:89 gibt `isDemo` nicht weiter.
- **Häufigkeit:** nur in einem Bau ohne Adresse, dort aber bei jedem Foto. `testflight.yml` sucht die Adresse vorher.
- **Lösung:** Beispiel nur bei automatischen Bildschirmfotos übergeben. Sonst kommt die vorhandene Meldung des Kerns, der Tag bleibt ohne Foto eintragbar, der Zähler unverändert.
- **Test:** ohne Adresse und ohne Foto-Schalter: `analysis.isDemo` ist falsch, die Auswertung meldet `notConfigured`, `freeScansLeft` bleibt 3.

### Kleine Mängel

| ID | Mangel | Lösung und Test |
|---|---|---|
| K1 | Kopf von „Himmel“ nennt auch einen alten Standort „Dein Standort“ (SkyScreen:132); erst weiter unten steht „letzter Standort vom …“. Bleibt so, wenn der Standort nur einmal erlaubt wurde (SkyScreen:357-366). Falscher Himmel nur nach einer Reise | Kopf: „Letzter Standort“. Test: Kopfzeile bei gesetztem `lastSeen` |
| K2 | Prüfnotiz an Apple (STORE.md:13) nennt einen Link „See the calculation“. Bei normaler Schrift gibt es ihn nicht sichtbar, man tippt auf die Zeile mit dem Winkel (TodayView:115-128). Vor dem Einreichen ändern | Notiz anpassen; Test wie bei N5 |
| K3 | Hilfe-Wörter: „Am liebsten wäre ich tot“ und „ich bring mich noch um“ lösen nichts aus (DiaryViews:354-375) | „wäre ich tot“, „bring mich noch um“ ergänzen, je Sprache Umstellungen prüfen; `testSupportCheck` |
| K4 | `Resources/PrivacyInfo.xcprivacy` ohne **C617.1**; der Kern liest Dateizeiten (ResultCache:40-41,62-65). Vor dem Hochladen Pflicht | ergänzen, Test auf die Datei im Paket |
| K5 | Am 16. Geburtstag bleibt der Knopf bis 12 Uhr gesperrt: Der Geburtstag zählt ab Mittag (Models:90-93, AppRules:11). Um 8 Uhr nachgerechnet: gesperrt | Tagesanfang vergleichen; Test mit 8 Uhr |
| K6 | Doppelte oder fehlende Stunde bei der Zeitumstellung: Die App nimmt still die erste (28.9.1980, 2:30) oder rückt auf 3:30 (6.4.1980). Für Westdeutschland Sommer 1945 gilt Berliner Zeit mit +3 statt +2, der Aszendent liegt dann eine Stunde daneben | gerechneten Zeitversatz unter dem Ort nennen; Test mit beiden Tagen |
| K7 | Sicherung: Der Export enthält nur das Tagebuch, ohne Fotos, Personen und Geburtsdaten, und lässt sich nicht einlesen. „Nur auf deinem iPhone“ (privacy.html) verschweigt die iCloud-Sicherung des iPhones, in der die Daten liegen können | ein Satz dazu im Profil und in privacy.html |
| K8 | Eine Person zum Vergleich lässt sich nicht ändern, nur löschen und neu eintippen (ChartScreen:412) | „Ändern“ mit demselben Formular; Test: Horoskop danach neu |

## 5. Nicht prüfbar
- **Wartet auf Prüflauf und Fotos:** Bau und 101 Tests zum heutigen Stand, alle Bildschirme, dunkel, große Schrift.
- **Braucht ein iPhone:** Kamera, Kompass, Standort „einmal erlauben“, Ortssuche und Zeitzonen von Apple, Eintreffen der Mitteilungen, KI-Auswertung, Kauf, Update eines alten Tagebuchs (neues Feld `zoneID`).

# 28.12., Funktion nach Lauf 1

Geprüft: `69f0278f4ca4ce0fdaa586819e4cff96ace74b23` gegen `a94e3839237ef00db7c1dd743a01cc67f3463c54`, am Quelltext und mit Swift unter Linux. Ich habe nichts gebaut oder geändert.

**Urteil: Funktion am Quelltext bestanden. Kein schwerer, kein mittlerer Mangel, sechs kleine.** Der Nachweis durch Bau und Tests fehlt noch: Lauf 52205550402 war beim Nachsehen nicht fertig (siehe unten).

## 1. Die alten Punkte
| Punkt | Ergebnis | Beleg |
| --- | --- | --- |
| M1 Beispiel als Ergebnis | **behoben** | Beispiel nur mit `-shotScan` (Recipe:115). Ohne Adresse wirft der Kern `notConfigured`; `recordSuccessfulScan` (ScanFlow:678) wird nicht erreicht. Meldung in 8 Sprachen: nichts verschickt, ohne Foto eintragen. Diesen Weg gibt es (RootView:75). |
| K1 Letzter Standort | behoben | SkyScreen:132 nimmt `place.title` (SkyPlace:47) |
| K2 Prüfnotiz | behoben | Zeile unter der Zeichnung, „Look deeper“ und „How it's calculated“ gibt es in der App (TodayView:115, 220; ProofView:85) |
| K3 Hilfe | verbessert, Rest k1 | Abschnitt 2 |
| K4 `C617.1` | behoben | PrivacyInfo.xcprivacy |
| K5 16. Geburtstag | behoben | nachgerechnet: Vortag 23:01 nein, Geburtstag 0:01 ja; 29. Februar richtig |
| K6 Zeitumstellung | behoben, Rest k3 | 17.472 Uhrzeiten um alle Umstellungen in 6 Zeitzonen: normal, doppelt, fehlend jedes Mal richtig erkannt |
| K7 Sicherung, Export | erklärt, Rest k2 | Profil, Datenschutz- und Hilfeseite |
| K8 Person ändern | behoben | ChartScreen:436-449; Formular vorbelegt, bei Fehler bleibt das Alte |

Himmelsrechnung, Tagestexte, Kern, Proxy und Skripte: unverändert (Dateivergleich leer). Alte Tests: keiner geändert, `NachbesserungTests` ist dazugekommen. `check_strings.py`: „Übersetzungen OK“. Verlorene Funktionen: keine.

## 2. K3: Hilfe bei Krisen
- **Wortliste:** Von meinen 31 ernsten Sätzen (viele absichtlich umschrieben) erkennt sie 10, 21 nicht, zum Beispiel „Ich halte das nicht mehr aus“, „Es wäre besser, wenn es mich nicht gäbe“, „I dont wanna be alive“, „I cut myself again“, „Je n'en peux plus de vivre“, „ik wil niet meer“. Die 110 von 110 des Bauers gelten nur für seine eigenen Sätze; das schreibt er selbst.
- **Fehlalarme:** 1 von 20 gewöhnlichen Tagebuchsätzen („Das neue Projekt macht keinen Sinn mehr“). Von 30 absichtlich kniffligen Sätzen 9, etwa „Ich wäre fast tot umgefallen vor Schreck“, „Ohne mich lief die Feier besser als gedacht“. Nicht übertrieben: Es erscheint nur ein ruhiger Hinweis.
- **Leise Zeile:** Sie steht bei jedem Eintrag und jeder Änderung direkt unter dem Textfeld, ohne Bedingung (DiaryViews:77), dazu im Profil. Sie rollt mit dem Inhalt. Auf kleinen iPhones mit Foto oder offener Tastatur kann sie verdeckt sein; das zeigen erst Fotos oder ein Gerät.
- **Weg zur Nummer:** Zeile antippen, Hinweis öffnet sich, dort findahelpline.com antippen. Die App selbst zeigt keine Nummer. Laut Suchergebnis leitet die Seite von selbst ins eigene Land weiter; öffnen konnte ich sie hier nicht (Adresse gesperrt). Ohne Netz gibt es keine Nummer.

## 3. K6: Sommer 1945
In der App steht nur „Zeitzone: Europe/Berlin, damals UTC+3“. Die Erklärung steht allein auf der Hilfeseite, und die ist noch nicht veröffentlicht. Der Rat dort stimmt (12:00 Uhr bei UTC+2 ist 13:00 Uhr bei UTC+3, also eine Stunde später eingeben) und ist verständlich, hat aber zwei Lücken: Er gilt nur vom 24. Mai bis 24. September 1945, und ab 23 Uhr muss auch das Datum einen Tag weiter.

## 4. Kleine Mängel
| Nr. | Was, wie oft, Folge | Lösung und Test |
| --- | --- | --- |
| k1 | Hilfe führt nur zu einer Internetseite, nicht zu einer Nummer; ohne Netz zu nichts. Selten, aber dann wichtig. Wiegt mehr als die anderen, weil die Liste viele Sätze verpasst (DiaryViews:168-192) | Krisen-Nummer des eingestellten Landes zum Antippen, sonst das Verzeichnis; „Nachgefragt“ hat schon eine Nummernliste je Land (`Sources/Safety.swift`), vor dem Übernehmen nachsehen. Test: Deutschland zeigt seine Nummer, unbekanntes Land das Verzeichnis |
| k2 | „Nur so kommen sie auf ein neues iPhone“ stimmt nicht: Die direkte Übertragung von iPhone zu iPhone nimmt App-Daten auch ohne Sicherung mit. Kein Schaden (`data.backup`, 8 Sprachen; support.html) | „Mit der Sicherung oder der direkten Übertragung …“. Test: Text nennt beide Wege |
| k3 | Sommer 1945: kein Hinweis in der App, Zeitraum und Tageswechsel fehlen auf der Hilfeseite. Sehr selten | Bei Berliner Zeit und UTC+3 im Jahr 1945 eine Zeile unter dem Ort; Zeitraum nennen. Test: 15.7.1945 mit Zeile, 15.7.1946 ohne |
| k4 | Geläufige Sätze ergänzen: „wenn es mich nicht gäbe“, „mich vermissen, wenn ich weg“, „dont wanna be alive“, „cut myself“, „plus de vivre“, „aguento mais viver“ | Test mit diesen Sätzen |
| k5 | „keinen Sinn mehr“ allein löst aus, auch bei Vertrag, Projekt, Diät | nur mit „Leben“ oder „alles“. Test: Projekt nein, „Mein Leben hat keinen Sinn mehr“ ja |
| k6 | Ein gesicherter Eintrag zeigt Hilfe nur bei Worttreffer, die leise Zeile fehlt dort (DiaryViews:727) | `HelpOffer` auch dort. Test: Eintrag ohne Treffer hat die Zeile |

## 5. Ansichten und Läufe
- Geänderte Ansichten auf Typen, Reihenfolge der Angaben und Texte gelesen: kein Fehler gefunden. `BirthClock`, `AgeRule` und `SupportCheck` übersetzen unter Linux ohne Fehler; die Oberfläche lässt sich hier nicht übersetzen.
- Lauf 52205550402, Stand 28.12., 02:16 UTC: Übersetzungen und Proxy grün. „App bauen (Astrologie)“ war nicht fertig, der Lauf stand auf „queued“. **Ob die App baut und `NachbesserungTests` durchläuft, ist offen.** Der Lauf baut `6b4eaa5b8`; an der App selbst fehlt dort nichts, nur zwei Zeilen der Hilfeseite sind älter.
- **Wartet auf Fotos:** `11-profil-hilfe`, `10-vergleich-aendern`, Eintragen mit Foto und Tastatur auf kleinem iPhone, zwei Zeilen unter dem Ort bei großer Schrift.
- **Braucht iPhone oder echte KI:** wie im vorigen Abschnitt. Name, Anschrift und E-Mail auf den Seiten trägt der Inhaber ein.
