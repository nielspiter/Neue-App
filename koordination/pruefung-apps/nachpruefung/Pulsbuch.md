# Pulsbuch (im Store: TensiNote): Nachprüfung der Funktion

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext der App gelesen; Mittelwerte, Zeiträume, Bericht-Zeilen, Eingabe, Warnhinweis, Reise und Zeitumstellung unter Linux mit dem Original-Code nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Prüflauf | `eba3cd460` (16.12.) | Lauf 49788247939 grün, 12 Tests im Quelltext |
| Letzter Prüflauf auf dem Zweig | 23.12. | Lauf 51368049361 „failure“: kein Mac frei, nichts gebaut |
| Letzter Stand mit grünen Tests laut Commit-Text | `0dd1b9917` | „87 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `2f975d312` (26.12., 08:10 UTC) | vier Commits später, alle „ungetestet“ (24 Dateien, rund 1.000 Zeilen neu); 90 Tests im Quelltext; **kein Prüflauf zu diesem Stand** |

Pfade ohne Ordner liegen unter `Apps/Pulsbuch/Sources/` oder `Sources/Views/`. „alt“ = `eba3cd460`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel. Rechnen, Bericht und Datenschutz auf dem Gerät halten stand. Offen sind drei mittlere Mängel (N1 bis N3), elf kleine, und der heutige Stand ist nie gebaut worden.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Eintragen: oben, unten, Puls, springt weiter; Arm, Haltung, Gewicht, Notiz | da; Puls jetzt freiwillig, eigene Tasten, 2. Messung mit Zähler | bestanden, EntryView:375-426 |
| Ändern, Löschen | da, mit Rückfrage und Meldung bei Fehlern | bestanden, EntryView:503-564, DaySheet:50 |
| Verlauf mit Zeitraum und Stichwort | da, dazu Tageszeit | bestanden, HistoryView:27-35 |
| Bericht, PDF, CSV gratis für jeden Zeitraum | da, PDF mit Diagramm, Name und Geburtsdatum freiwillig | bestanden, Report:6-36, ReportView:62-66 |
| Zielfrage mit „Häufig genannter Wert für Messungen zu Hause“ | Hinweis auf „zu Hause“ ist weg | **verloren, siehe N1** (alt `q.target.home`) |
| Zielbereich | zwei Obergrenzen statt Bereich | gewollt, APP.md |
| Abzeichen „Eine Woche“ | ersetzt durch den Wochenabschluss | nichts verloren, WeekDoneView |
| Erinnerungen, Sprache, Abo verwalten, Wiederherstellen, alles löschen | da | bestanden, MeView; Rest K4 |
| neu: Apple Health in beide Richtungen, mehrere Personen, Vergleich, Messwoche, Anleitung mit Quellen | da | bestanden; Reste N1, K5, K6 |

Nicht gebaut und im Store-Text nicht behauptet: Ablesen per Foto, kPa, Pfund, Widget, Einlesen einer Tabelle. SOLL Nr. 5 nennt „Einheiten (mmHg, kg/lb)“; gebaut sind mmHg und kg. kPa steht in keinem Papier der App.

## 2. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Ablesen vom Messgerät | entfällt: Es gibt kein Foto-Ablesen (Entscheidung des Inhabers, 20.12.). Von Hand, gespeichert wird nur mit „Speichern“ | entscheidungen/blutdruck.md, EntryView:152 |
| Vertauschte oder unmögliche Werte | bestanden | alle 1.000.000 Paare 0 bis 999 geprüft, keine Abweichung von 50–300, 30–200, oben über unten; 84/132 gibt „Bitte prüfen“; `testPlausibility` |
| Springt nie zu früh weiter | bestanden | alle Werte 50–300 und 30–200 Ziffer für Ziffer getippt |
| Mittelwerte, Zeiträume, Tageszeiten | bestanden | 4.000 eigene Reihen über 7 und 30 Tage, morgens, tagsüber, abends, nachts: keine Abweichung |
| Zahl und Urteil widersprechen sich nicht | bestanden | dieselben Reihen: „135“ steht nur da, wenn das genaue Mittel nicht unter 135 liegt. Bewusst: 134,6 steht als 134 da |
| Grenzwerte mit Quelle | bestanden | 135/85 zu Hause, 140/90 in der Praxis, Quellen verlinkt (`guide.threshold`, Components:136-138); Rest K9 |
| Hausmessung gegen Praxis beim eigenen Ziel | **nicht bestanden, N1** | GoalQuestionView, TodayView:145 |
| Erste Messung | bestanden | „1 von 2 Messungen“, kein Mittel behauptet (TodayView:209-213) |
| Warnung ab 180 oder 110 | bestanden | jede einzelne Messung, nie das Mittel; ein Wert darunter nimmt den Hinweis erst nach 20 Minuten weg (nachgerechnet 1, 10, 19, 20, 30 Minuten). Inhalt (180/110, etwa 30 Minuten, 112) mit dem NVL-Patientenblatt abgeglichen (AWMF 2024-04, Hochdruckliga), nur über Suchauszüge. Reste K1, K2 |
| Notruf je Land | **nicht bestanden, N2** | `veryhigh.emergency` |
| Keine Diagnose, keine Medikamentenempfehlung | bestanden, alle 8 Sprachen | „vor der Einnahme messen“ ist Messanleitung; `disclaimer.long` |
| Arztbericht stimmt mit den Einträgen überein | bestanden | PDF, CSV und Bildschirm nutzen dieselben Messungen und dieselbe Rechnung (Report:8, 45-61; ReportView:27, 440); Anteil im Ziel in allen Reihen gleich; Rest K8 |
| Einheiten | mmHg überall, Apple Health wird in mmHg umgerechnet | HealthSync:139-145 |
| Apple Health nur wie versprochen | bestanden | beides ab Werk aus, nur Blutdruck und Puls, nur Hauptperson, eigene Einträge werden nicht zurückgelesen, Gelöschtes kommt nicht wieder; Reste K5, K6 |
| Erinnerungen | bestanden | feste Uhrzeit nach der Uhr des iPhones, läuft über Umstellung und Reise mit; abgelehnte Erlaubnis wird gesagt (MeView:290-299); neue Texte beim Sprachwechsel |
| Zeitumstellung | bestanden | 28.3. und 31.10.2027: sieben Tage, 14 Messungen, volle Woche |
| Reise | bestanden, Rest K7 | 7:30 dort bleibt 7:30 hier; der Warnhinweis rechnet mit echten Zeitpunkten (TodayView:101) |
| Daten nur auf dem Gerät | bestanden | kein Netzaufruf in der App außer Käufen und Verweisen; geteilte Dateien verschlüsselt und danach gelöscht (Report:297-311) |
| Vollständiges Löschen | bestanden, Rest K4 | MeView:470-488 |
| Gratis-Grenzen sperren keine Sicherheitsfunktion | bestanden | Warnung, Eintragen, PDF, CSV, Erinnerungen, Health ohne Abo-Prüfung; gesperrt sind nur Diagramm ab 90 Tagen, Vergleich, neue Personen; vorhandene Personen bleiben nach dem Abo nutzbar |
| Ohne Netz | bestanden | alles geht; die Bezahlseite sagt es und bietet „Noch einmal versuchen“ (Offer:214-224) |
| Ohne KI-Adresse | bestanden, ohne Wirkung | keine KI (`usesAI: false`, `freeScans: 0`, Recipe:62-91); Beispielwerte nur im Testbau (DemoData:11) |
| 8 Sprachen | bestanden | `check_strings.py`: „Übersetzungen OK“; je 321 Zeilen |
| Datenschutz-Datei | **nicht bestanden, N3** | `PrivacyInfo.xcprivacy` |

## 3. Mängel

### N1, mittel: „Im Ziel“ zu Hause, obwohl das Ziel aus der Praxis stammt
- **Ablauf:** Der Arzt nennt „unter 140/90“, die übliche Zahl für die Praxis. Die App bietet genau das an (GoalQuestionView, `presets`) und vergleicht damit jede Messung zu Hause. 138/88 zu Hause steht groß als „Im Ziel“ da (nachgerechnet), obwohl die eigene Anleitung ein Mittel ab 135/85 zu Hause als erhöht nennt.
- Weder Zielfrage noch Zielseite sagen in einer der 8 Sprachen, dass das Ziel für Messungen zu Hause gelten muss. Alt stand dort ein Hinweis; er ist beim Umbau verschwunden.
- **Häufigkeit:** jeder, der ein Praxisziel einträgt, dann täglich.
- **Lösung:** ein Satz an der Zielfrage und an der Zielseite: „Fragen Sie nach dem Ziel für Messungen zu Hause. Es liegt oft etwas niedriger als das für die Praxis.“ Keine Umrechnung durch die App.
- **Test:** Der Satz steht in 8 Sprachen und erscheint auf beiden Seiten.

### N2, mittel, sobald die App außerhalb Europas angeboten wird: fester Notruf 112
- **Ablauf:** Der Hinweis nennt in sieben Sprachen nur 112, nur Englisch sagt „112 or your local emergency number“. Die Nummer hängt an der Sprache, nicht am Land. In Brasilien, Mexiko, Kanada oder den USA ist 112 nicht die offizielle Nummer. Auf welche Länder der Verkauf beschränkt wird, steht nirgends.
- **Häufigkeit:** selten, dann aber im Notfall.
- **Lösung:** Nummer nach dem Land des iPhones aus einer kleinen geprüften Liste, sonst „112 oder die örtliche Notrufnummer“. Mindestens diesen Zusatz in allen Sprachen. Sonst Verkauf auf Länder mit 112 beschränken und das festhalten.
- **Test:** je Land die erwartete Nummer, unbekanntes Land mit Zusatz, unabhängig von der Sprache.

### N3, mittel: Grund für Datei-Zeitstempel fehlt in Apples Datenschutz-Datei
- `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der mitgebaute Kern liest Datei-Zeitstempel (`ResultCache.swift:40-65`), der Kern hat keine eigene Datei. Folge: Beanstandung beim Hochladen möglich.
- **Lösung:** `NSPrivacyAccessedAPICategoryFileTimestamp` mit `C617.1` ergänzen. **Test:** Eintrag vorhanden.

### Klein

| Nr. | Mangel, Ablauf | Lösung und Test |
|---|---|---|
| K1 | **Der Warnhinweis verschwindet beim Tippen des Pulses.** 184/100 eingetragen, Hinweis steht da; nach der ersten Ziffer des Pulses („7“) ist er weg, mit der zweiten wieder da, die Seite springt (EntryView:197-209: ein halber Puls gilt als „noch nicht fertig“). Bei jedem sehr hohen Wert mit Puls. Nach dem Speichern steht er auf „Heute“ | Hinweis nur von oben und unten abhängig machen. Test: 184/100 mit Puls „7“ zeigt ihn |
| K2 | **Der Hinweis auf „Heute“ kann verdeckt werden.** Nach dem vierten gespeicherten Wert fragt die App 1,2 Sekunden später nach einer Bewertung, auch nach 190/115 (EntryView:543, Kern CoreServices:100-112). Ebenso legt sich „Sieben Tage geschafft“ darüber (RootView:104-113). Beides selten, der Hinweis stand schon beim Eintragen | bei sehr hohem Wert weder Bewertung noch Wochenabschluss. Test: beides bleibt aus, solange `veryHigh` etwas liefert |
| K3 | Über dem Hinweis kann „Im Ziel“ stehen: 182/84, 110/70, 110/70 ergibt ein Mittel im Ziel (nachgerechnet). Sehr selten | Urteil ausblenden, solange der Hinweis steht. Test mit dieser Reihe |
| K4 | „Alle Daten löschen“ verspricht auch die Einstellungen; die gewählte Sprache und der Zähler für die Bewertungsfrage bleiben (MeView:470-488) | Sprache zurücksetzen oder im Text ausnehmen. Test: nach dem Löschen ist kein Schlüssel der App übrig |
| K5 | Zwei gleiche Messungen kurz nacheinander: Ist die erste schon aus Apple Health übernommen und kommt die zweite erst beim nächsten Öffnen, fehlt sie für immer (nachgerechnet, HealthSync:34-37) | den Vergleich nach Werten nur gegen von Hand Eingetragenes. Test: bekannte Messung mit Health-Kennung sperrt die zweite nicht |
| K6 | Mit Apple Health liest die App bei jedem Öffnen das ganze Jahr und sucht zu jeder Messung einzeln den Puls, auch zu längst übernommenen (HealthSync:131-149). Bei vier Messungen am Tag bis zu etwa 1.460 Abfragen, bevor ein neuer Wert erscheint. Dauer nicht gemessen | erst Bekanntes aussortieren, dann den Puls holen. Am Gerät messen |
| K7 | Flug nach Westen: mittags in Berlin 12:30 gemessen, danach in New York 9:30. „Heute“ zeigt weiter die Messung aus Berlin (nachgerechnet, Insights:235-240). Bei Reisen rund um eine Zeitumstellung kann eine Uhrzeit um eine Stunde danebenliegen (Models:43-46; nachgerechnet 8:00 in Tokio am 28.3. steht als 9:00) | neueste nach echtem Zeitpunkt bestimmen; Verschiebung am Zielzeitpunkt ausrechnen. Test mit beiden Fällen |
| K8 | Bericht: 249 von 250 im Ziel steht als „100 %“ (Report:56) | unter 100 abrunden. Test mit 249 von 250 |
| K9 | Die Anleitung nennt auf Englisch 135/85 als „high“ und stützt sich nur auf deutsche und europäische Leitlinien; in den USA gilt eine niedrigere Schwelle (130/80). Nur bei Verkauf dort | „European guidelines“ schreiben |
| K10 | Schwangerschaft: Der Satz „gleich ärztliche Hilfe“ erscheint erst ab 180/110; für Schwangere gelten schon niedrigere Werte als dringend | in die Anleitung aufnehmen, fachlich gegenlesen |
| K11 | Papiere veraltet: Der Store-Text spricht von „Zielbereich“, die App kennt zwei Obergrenzen; SOLL Nr. 5 nennt Pfund | Texte angleichen |

Vor dem Einreichen offen und schon bekannt: Name, Anschrift und E-Mail fehlen auf `docs/pulsbuch/privacy.html` und `support.html`; Markenprüfung.

## 4. Tests

- **Abgeschwächt oder entfernt:** nichts im Rechnen. Seit den 87 grünen Tests sind vier entfallen (Pfeil am Strich, Maßstab des Verlaufs, Wochenkreis, Wachsen der Striche), jeweils mit der entfernten Zeichnung; dafür kamen sieben neue. Frühere Tests zu Heute-Zeile und Zielantwort sind durch `testTodayCaption` und `testGoalChoice` ersetzt.
- „Wenige Tests“ stimmt nicht mehr: 90 statt 12.
- **Ungetestete Rechen- und Speicherteile:**
  1. Speichern, Ändern und Löschen einer Messung (EntryView `save`, `remove`), auch der Fehlerfall und „Zeit selbst gestellt“
  2. „Alle Daten löschen“ und „Person entfernen“ samt ihren Messungen (MeView:385-388, 470-488); getestet ist nur das Zurücksetzen der Personenliste
  3. Apple Health: Schreiben, Ersetzen, Entfernen, Puls-Zuordnung, Merken gelöschter Kennungen, Abbruch beim Ausschalten; getestet ist nur die Auswahl `toImport`
  4. Einplanen und Abbestellen der Erinnerungen (`ReminderScheduler`); getestet ist nur der Plan
  5. Zeitumstellung: kein einziger Test; Reise nur ein Fall (New York nach Berlin), nicht für „Heute“, Woche, Bericht
  6. Wann der Warnhinweis beim Eintragen erscheint (`isVeryHigh`, `isTyping`) und dass er auf „Heute“ sichtbar bleibt; getestet ist nur die Regel dahinter
  7. Export aller Personen aus der Datenbank (MeView:444-453); getestet ist nur der Tabellentext
  8. Öffnen von Daten einer älteren Fassung (neue Felder `utcOffset`, `healthID`, `exportID`)

## 5. Nicht prüfbar

- Ob der heutige Stand überhaupt baut und seine 90 Tests besteht: kein Prüflauf, kein Mac.
- Apple Health, Mitteilungen, Käufe, Teilen und das fertige PDF am Gerät.
- **Wartet auf Fotos:** Eintragen mit 184/100 (Hinweis ganz zu sehen, auch auf kleinem iPhone und bei größter Schrift), „Heute“ mit Hinweis, Zielfrage, PDF über 7 und 90 Tage, Apple-Health-Seite.


# 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Stand `0bb9491260d632f891fd30d1fdaa338841c45f81` gegen `2f975d312`. Quelltext und alle Änderungen gelesen, Rechenteile unter Linux mit dem Original-Code und eigenen Zufallsreihen nachgerechnet. Pfade wie oben. GitHub-Lauf 52193125384: Der Bau der App lief bei Abschluss dieser Prüfung noch, es gibt also noch kein Ergebnis von Xcode.

**Urteil: noch nicht bestanden, wegen eines Satzes (N4, mittel).** N1 bis N3 sind behoben, K1 bis K9 und K11 ebenso. K10 ist umgesetzt, aber mit einem falschen Satz. Dazu sechs kleine Punkte. Keine Funktion verloren, kein Übersetzungsfehler beim Lesen gefunden.

## 1. Frühere Mängel, Versuch der Widerlegung

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 „Im Ziel“ gegen die eigene Anleitung | **behoben** | alle Ziele 100–180 / 60–110 mit Mitteln in Zehnteln (661.752 Fälle): nie „Im Ziel“ ab 135/85, nie eine gezeigte 135 oder 85 im Ziel. Genau 135/85 als Ziel wird verglichen; ein Wert darüber (130/90) reicht, dann kein Vergleich. Heute, Verlauf, Tagesblatt, Bericht, Vergleich, Wochenabschluss, Eintragen, Personen und Bezahlseite nutzen `homeTarget`, das PDF dieselbe Regel (Report:10). Mitteilungen nennen weder Werte noch Ziel |
| Versteht man, warum nicht verglichen wird? | bestanden, Rest R1 | Zielfrage, Zielseite, Einstellungen, Plan, Heute (TodayView:152), PDF (Report:20) |
| Praxisziel unter 135/85 (z. B. 130/80) | bestanden | wird verglichen, widerspricht der Anleitung nicht; Zielfrage und Zielseite sagen „für zu Hause“ |
| N2 Notruf je Land | **behoben, keine falsche Nummer** | EU (27 Länder) 112, CH 144, GB 999, US/CA/MX 911, BR 192, AU 000, NZ 111 stimmen mit den gefundenen Quellen überein, siehe Abschnitt 4. Land fehlt oder ist unbekannt („001“, „419“, nur „de“): „örtlicher Notruf“. Abweichendes Land bei gleicher Sprache (`en_US@rg=dezzzz`) ergibt richtig 112. Rest R2 |
| N3 Datenschutz-Datei | **behoben** | C617.1 steht in `PrivacyInfo.xcprivacy`, Test vorhanden |
| Warnhinweis (K1 bis K3) | bestanden | 37.500 Zufallsschritte mit zwei Personen (hohe und normale Werte, Schließen, Löschen, Neustart): keine Abweichung. Mehrere hohe Werte: der neueste steht da, Schließen gilt für alle dieser Person. Nach dem Schließen öffnet ein neuer hoher Wert ihn wieder. Kein „Im Ziel“ auf Heute, solange er offen ist |
| Alles löschen (K4) | bestanden | ReadingStore:68-86 |
| Apple Health (K5, K6) | bestanden, Rest R3 | 4.000 Zufallsreihen (gleiche Messungen, von Hand und aus Health, mehrfaches Einlesen, Löschen, Ändern): nichts verloren, nichts doppelt, nichts kommt wieder. Puls nur noch zu neuen Messungen |
| Reise, Zeitumstellung (K7) | bestanden | 315.360 Zeitpunkte, 36 Zonenpaare: 16 Abweichungen, alle bei Uhrzeiten, die es hier wegen der Umstellung nicht gibt |
| Prozent, Leitlinien-Satz, Papiere (K8, K9, K11) | bestanden | `Insights.percent`, `guide.threshold`, STORE.md |
| Ältere Daten | am Quelltext bestanden | Am Modell der Datenbank ist nichts geändert, gespeicherte Ziele bleiben lesbar. Der Test dazu lief unter Linux nicht |

## 2. Neuer Mangel

### N4, mittel: Der Satz zur Schwangerschaft nennt Praxisgrenzen für Messungen zu Hause und nennt sie „niedriger“
- **Stelle:** `guide.pregnancy`, alle 8 Sprachen, direkt unter `guide.threshold` (Components:153-156).
- **Ablauf:** Die Anleitung sagt zuerst: zu Hause gilt ein Mittel ab 135/85 als erhöht. Der nächste Satz: „In der Schwangerschaft gelten niedrigere Grenzen: … ab 140/90 … Arztpraxis“. 140/90 ist höher als 135/85. Wer schwanger ist und zu Hause 137/87 misst, liest daraus, dass alles in Ordnung ist.
- **Quelle:** Suchauszüge zur angegebenen Leitlinie (AWMF 015-018) nennen auch in der Schwangerschaft 135/85 für Messungen zu Hause und 140/90 für die Praxis. Ein britisches Klinikblatt nennt als Ziel zu Hause unter 135/85. Es gibt Studien, die für beide Orte dieselben Grenzen annehmen. Falsch ist „niedriger“ in jedem Fall. 160/110 als Grenze für die Klinik ist durch Auszüge belegt.
- **Häufigkeit:** Schwangere mit Blutdruckfrage messen oft täglich zu Hause; betroffen ist, wer die Anleitung liest. Es ist derselbe Fehler wie N1, Praxis und Zuhause vertauscht.
- **Lösung:** „In der Schwangerschaft gelten eigene Grenzen. Rufen Sie bei Werten ab 135/85 mmHg zu Hause Ihre Arztpraxis an, ab 160/110 mmHg holen Sie sofort ärztliche Hilfe. Hat Ihre Praxis Ihnen andere Grenzen genannt, gelten diese.“ Vor dem Verkauf fachlich gegenlesen.
- **Test:** Der Satz enthält in 8 Sprachen 135/85 und 160/110, nicht 140/90.
- Keine Diagnose, sonst vorsichtig formuliert.

## 3. Klein

| Nr. | Mangel | Lösung und Test |
|---|---|---|
| R1 | Verlauf, Tagesblatt und Bericht auf dem Bildschirm sagen bei einem Ziel über 135/85 nicht, warum der Vergleich fehlt; Heute und PDF tun es | `goal.practice.today` auch dort. Test: Text da, wenn `practiceTarget` gesetzt ist |
| R2 | Die Nummer folgt der Ländereinstellung, nicht dem Aufenthaltsort. Ein Schweizer iPhone nennt in Deutschland 144, ein deutsches in den USA 112. Der frühere englische Zusatz „oder die örtliche Notrufnummer“ ist weg. Selten: sehr hoher Wert mit Warnzeichen auf Reisen | anhängen „im Ausland: örtlicher Notruf“. Test: Zusatz in 8 Sprachen |
| R3 | Legen zwei Apps dieselbe Messung in Apple Health ab, wird nur eine übernommen. Löscht man sie, kommt beim nächsten Öffnen die Kopie (nachgerechnet); erst das zweite Löschen hält. Rundet eine App die Zeit auf Minuten, stehen beide da (nachgerechnet) | beim Löschen auch Kennungen gleicher Werte im selben Augenblick merken. Test: Original und Kopie, löschen, neu einlesen: nichts |
| R4 | Wer vom Arzt ausdrücklich ein höheres Ziel für zu Hause hat, bekommt keinen Vergleich und den Rat, danach zu fragen. Die britische Leitlinie nennt ab 80 Jahren unter 145/85 zu Hause (NICE NG136). Der Text sagt immerhin „meist“ | im Text ergänzen: „Hat Ihr Arzt es so für zu Hause genannt, gilt es.“ Vor dem Verkauf in GB entscheiden |
| R5 | Nach 182/84, 110/70, 110/70 und geschlossenem Hinweis steht auf Heute kein Urteil, die Wochenzeile zählt den Morgen aber als „Im Ziel“ (nachgerechnet: 1 von 1). Der Verlauf ebenso, auch bei offenem Hinweis. Sehr selten | Tageszeit mit sehr hohem Wert nicht als „im Ziel“ zählen. Test mit dieser Reihe |
| R6 | Unter „Mein Ziel“ steht bei einem Ziel über 135/85 und nur einer Person eine leere Textzeile (MeView:181) | nur zeigen, wenn Text da ist |

## 4. Tests und Belege

- Kein alter Test geändert, entfernt oder abgeschwächt; neu ist nur `SicherheitTests.swift`. `testGoalTextsNameHomeInEveryLanguage` prüft beim Schwangerschaftssatz nur 160/110 und hätte N4 nicht gefunden.
- Die unter Linux lauffähigen neuen Tests selbst wiederholt (Berlin, New York, Tokio; Datenbank nachgebaut): je 649 Prüfungen, 0 Fehler.
- `testNoVerdictWhileResting` prüft nur die Regel, nicht die Anzeige. Feier und Bewertungsfrage in der Ansicht sind weiter ohne Test.
- 8 Sprachen: `check_strings.py` „Übersetzungen OK“. Neue Texte in allen Sprachen gelesen, gleicher Sinn, N4 überall gleich.
- Quellen Notruf: EU-Kommission (112 in allen Mitgliedsländern), TCS und Kantone (144; 112 geht in der Schweiz zur Polizei), British Heart Foundation (999), MedlinePlus und Heart and Stroke Canada (911), Regierung von Mexiko und spanische Botschaft (911), Gesundheitsministerium Brasilien (192), Better Health Victoria (000), für Neuseeland nur ein Zeitungsartikel (111). Alles Suchauszüge.

## 5. Nicht prüfbar

- Amtliche Seiten (AWMF, ch.ch) sind hier gesperrt; N4 beruht auf Auszügen.
- Apple Health, Mitteilungen, Käufe, Teilen und das fertige PDF am Gerät.
- **Wartet auf Fotos** (Lauf 52193124024): Zielfrage mit 140/90, Heute mit sehr hohem Wert, Eintragen mit sehr hohem Wert.


# 28.12., Nachbesserung Lauf 1

Derselbe Nachprüfer. Stand `59774df27b89f0e77b7f50e3be76493272933fdb` gegen `0bb949126`, nur die Änderungen.

**Urteil: noch nicht bestanden, wegen N5 (mittel, neu).** N4 und R1 bis R4, R6 sind behoben, R5 bis auf einen Rest. Lauf 52195166486: Übersetzungen und Proxy grün, der Bau der App lief nach gut 20 Minuten noch, also weiter kein Ergebnis von Xcode. Der frühere Lauf 52193125384 wurde abgebrochen, ohne Ergebnis.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N4 Schwangerschaft | **behoben** | alle 8 Sprachen gelesen: eigene Grenzen, 135/85 zu Hause, 160/110 sofort Hilfe, die eigene Praxis geht vor; 140/90 ist weg. Fachlich gegenlesen bleibt offen |
| R1 Begründung | behoben | Verlauf, Tagesblatt, Bericht zeigen denselben Satz wie Heute |
| R2 Notruf auf Reisen | behoben | „Notruf Schweiz: 144. Im Ausland: örtlicher Notruf.“ in 8 Sprachen, ohne Nummer keine Zeile |
| R3 Kopie nach dem Löschen | behoben | Kopie kommt nicht wieder. Eine echte neue Messung verschwindet nur bei gleichen Werten und weniger als 1 Sekunde Abstand; ab 1 Sekunde kommt sie (nachgerechnet 0 / 0,9 / 1 / 30 / 60 s). Zwei echte Messungen liegen weiter auseinander. Einzige Ausnahme: Eine App speichert nur Minuten und beide Messungen fallen in dieselbe Minute; im Alltag nicht zu erwarten. 4.000 Zufallsreihen erneut ohne Abweichung |
| R4 höheres Ziel für zu Hause | gebaut, **führt zu N5** | alte Ziele gelten als nicht bestätigt, geänderte Zahlen nehmen die Bestätigung zurück |
| R5 sehr hoher Wert zählt nicht als „Im Ziel“ | behoben, Rest R7 | Heute, Wochenzeile, Verlauf, Bericht, PDF zählen gleich |
| R6 leere Zeile | behoben | `MeView.goalNote` |

## N5, mittel: Mit dem Schalter steht „Im Ziel“ auch bei klar zu hohen Werten
- **Ablauf:** Ziel auf 180/110 stellen, „Meine Praxis hat dieses Ziel für zu Hause genannt“ einschalten. 178/108 zu Hause steht als „Im Ziel“ da (nachgerechnet), auch im Verlauf, im Bericht und im PDF. Zwei mmHg höher meldet dieselbe App „Sehr hoher Wert“. Eine Obergrenze gibt es nicht (Insights `isForHome`, TargetEditor 100–180 / 60–110).
- **Der Hinweistext reicht nicht:** Er nennt keine Obergrenze und verschwindet, sobald der Schalter an ist (`PracticeGoalConfirm`). Danach sagt keine Stelle beim Ziel mehr, dass zu Hause ab 135/85 als erhöht gilt.
- **Häufigkeit:** So hohe Ziele sind selten, die Folge ist aber eine falsche Entwarnung, täglich wiederholt. Ein Praxisziel von 140/90 oder 150/90 versehentlich zu bestätigen, ist gut möglich.
- **Obergrenze mit Quelle:** 145/85. Das ist das höchste Ziel, das ich in einer Leitlinie für Messungen zu Hause gefunden habe (NICE NG136, ab 80 Jahren, zu Hause unter 145/85, Praxis unter 150/90). Die europäische Leitlinie ESH 2023 nennt ab 80 Jahren oben 140 bis 150, aber für die Praxis. Alles Suchauszüge.
- **Lösung:** Schalter nur bis 145/85 anbieten. Darüber bleibt das Ziel gespeichert, wird nie verglichen, auch nicht mit schon gespeicherter Bestätigung; Text: „Ziele über 145/85 vergleicht TensiNote nicht.“ Bei bestätigtem Ziel bleibt klein stehen: „Zu Hause gilt ein Mittel ab 135/85 als erhöht.“
- **Test:** alle einstellbaren Ziele mit Bestätigung: verglichen wird höchstens bis 145/85, nie „Im Ziel“ ab 145 oben oder ab 85 unten; der Satz zu 135/85 steht auch bei eingeschaltetem Schalter da.

## R7, klein: Bild und Zählung können sich sichtbar widersprechen
- 182/84, 110/70, 110/70: Heute zeigt „Im Ziel: morgens 0 von 1“, der Punkt in der Woche darüber liegt aber unter der Linie und ist nicht rot (Tracks:66-71 nimmt nur das Mittel). Dasselbe im Bericht und im PDF, wo dabeisteht „Unter der Linie heißt im Ziel“. Im Verlauf steht ein roter Punkt vor 134/75 (Mittel), die Erklärung lautet „Nicht im Ziel: oben ab 135 oder unten ab 85“. Heute sagt nicht, warum das Urteil fehlt.
- Das Wochenmittel widerspricht nicht: Es urteilt über die ganze Woche, nicht über eine Tageszeit.
- Sehr selten: Neben 180 müssen die anderen Messungen derselben Tageszeit im Mittel unter 90 (eine) oder unter 113 (zwei) liegen.
- **Lösung:** ein kurzer Satz, wo es vorkommt: „Eine Messung war sehr hoch, deshalb nicht im Ziel.“ Test mit dieser Reihe.

**Tests:** Ein Test geändert (Schwangerschaft), zu Recht und strenger. Neu sind vier. Unter Linux wiederholt (drei Zeitzonen, je 676 Prüfungen, 0 Fehler), ohne die drei Zeilen, die Ansichten brauchen. `testHigherTargetCountsOnlyWhenConfirmed` prüft keine Obergrenze. `check_strings.py`: „Übersetzungen OK“. Beim Lesen kein Übersetzungsfehler gefunden.


# 28.12., Nachbesserung 2

Derselbe Nachprüfer. Stand `fe37a0d05ad96d3d926e0137c2a59b8976912122` gegen `59774df27`, nur N5 und R7.

**Urteil: N5 und R7 behoben, keine neuen Mängel gefunden. Endgültig bestanden erst, wenn Lauf 52198062563 grün ist.** Der App-Bau dort war um 00:59 UTC noch nicht gestartet (wartet auf einen Mac); Übersetzungen und Proxy sind grün. Der Lauf gehört zu `61e412a0c`, das ist dieser Stand plus drei Dateien für die Läufe, gleicher App-Code.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N5 Obergrenze | **behoben** | alle 11.763 Kombinationen (jedes einstellbare Ziel, Bestätigung fehlt / nein / ja, einmal gespeichert und wieder geladen): verglichen wird ohne Bestätigung bis 135/85, mit Bestätigung bis 145/85, sonst nie. 22,5 Millionen Paare aus Ziel und Messwert: nie „Im Ziel“ ab der jeweiligen Grenze. Eine alte Bestätigung für 180/110 bleibt wirkungslos |
| Alle Stellen über `compared` | ja | gelesen: Heute, Verlauf, Tagesblatt, Bericht mit Vergleich, Woche geschafft, Eintragen, Personenkarte, Kaufseite, PDF. Das eingetragene Ziel wird sonst nur angezeigt oder bearbeitet |
| Satz zu 135/85 | behoben | steht auch bei eingeschaltetem Schalter da |
| Text bei 140/90 | verständlich | „Ziele über 145 oben oder 85 unten vergleicht TensiNote nicht“: 140 passt, 90 nicht, „oder“ macht das klar. Der Text sagt auch, dass das Ziel gespeichert bleibt und man nach dem Ziel für zu Hause fragen soll. Der Schalter erscheint dann nicht |
| R7 Satz bei Widerspruch | behoben | 60.000 Zufallsreihen: Der Satz kommt genau dann, wenn eine Tageszeit im Mittel unter dem Ziel liegt, aber wegen eines sehr hohen Wertes nicht zählt (12.006-mal), sonst nie. Eingebaut in Heute, Verlauf, Tagesblatt, Bericht, Woche geschafft, PDF |

**Nur Geschmack, kein Mangel:** Bei 140/90 nennt Heute nur 135/85, die Zielseite auch 145/85. Bei „Woche geschafft“ wird der Satz nicht mit eingeblendet, sondern steht von Anfang an da.

**Tests:** keiner abgeschwächt, der PDF-Test ist strenger. Unter Linux wiederholt (drei Zeitzonen, je 30.519 Prüfungen, 0 Fehler), ohne die Zeilen, die Ansichten brauchen. `check_strings.py`: „Übersetzungen OK“, neue Texte in 8 Sprachen gelesen.

**Nicht geprüft:** Anzeige der neuen Sätze auf dem Gerät und im fertigen PDF; dafür gibt es von diesem Stand noch keine Fotos. Der Stand davor (`59774df27`) wurde im Fotolauf 52195165363 fehlerfrei gebaut, das sagt über die neuen Änderungen nichts. Die Quelle für 145/85 (NICE NG136) bleibt ein Suchauszug.
