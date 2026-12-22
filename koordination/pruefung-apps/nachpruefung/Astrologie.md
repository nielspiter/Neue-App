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
