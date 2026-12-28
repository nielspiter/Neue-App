# Autolupe (Rondaro), Bau-Lauf 7 · 28.12.2026

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `630850c68582e1b9ca86035d2752d2c70a4fdb99` (vorher `8c595814c8618fd600d3b285dd12e27d77b0dc36`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-autolupe7`, Commit `008eaaf1fd8266ac1e8c427848e9b6cc5ff6f93b`, **Bau und Tests: Lauf 52280686383**, Ergebnis offen. Keine Fotos gestartet.
- Läufe 52268690462 und 52268689831 (Stand Lauf 6) nicht angefasst; der App-Bau war dort um 10:41 UTC noch eingereiht. **Die Oberfläche aus Lauf 1 bis 7 ist noch nirgends übersetzt**, nur auf Schreibfehler geprüft.
- **Linux (nur Logik und Texte):** vollständiger Lauf mit 141 Tests, 0 Fehler. Tests mit Oberfläche oder Kern liefen dort nicht.
- **Proxy:** 109 von 109 Tests auf einer Kopie, Typprüfung ohne Meldung. Kein echter KI-Aufruf.
- `check_strings.py`: Übersetzungen OK. `store/pruefen.py`: Alles in Ordnung.
- **Gegenprobe:** 13 Änderungen einzeln zurückgebaut, jede ließ ihren Test scheitern (J1 bis J5, J7).

## Je Punkt
| Nr. | Änderung | Test (`Tests/PruefungTests.swift`) |
|---|---|---|
| J1, J4 | Neue Datei `LampWords`: Verglichen werden ganze Wörter. Ein Wort nennt Tür, Gurt oder Tank, **jedes** andere muss auf der Füllwortliste stehen. Ein fremdes Wort („Seitenairbag Tür“, „Rauch aus Motorhaube“) oder ein Störungswort hebt die Entwarnung auf. Tür und Gurt rot = Hinweis, Tank rot = klären; keine Frage, keine Sperre. | `testDoorBeltAndFuelNamesNeitherAskNorLock`, `testForeignWordEndsTheAllClear` |
| J2 | Jede gelbe Motorleuchte: „Vor dem Kauf den Fehlerspeicher auslesen lassen. Blinkt sie: nicht weiterfahren.“ (auch im PDF). Dazu die Frage „Blinkt sie?“. Ja = Stopp und bleibt nach weiteren Fotos; Nein entwarnt nicht. „blinkt“ und Zündaussetzer im Namen = Stopp in jeder Farbe, mit eigenem Text ohne das Wort „rot“. | `testBlinkingEngineLampStops`, `testEngineLampAsksWhetherItBlinks` |
| J3 | `LampAdvice`: fester Satz und passender Knopf je Gruppe, acht Sprachen. Die Gruppe ändert nie die Stufe. „Rot … gelb …“ steht nur noch, wenn die Farbe unbekannt ist. | `testYellowLampsGetTheSentenceOfTheirGroup` |
| J5 | Leeres Elektroauto in Gelb: „laden“. „Batterie schwach“ und „Low battery“ allein bleiben Stopp (Starterbatterie möglich). „Remote battery low“ = Schlüsselbatterie. KI-Anweisung **Fassung 9** ordnet „nur laden“ unter `refill` ein. | `testLowDriveBatteryMeansCharging`, Proxy-Test |
| J6 | Zwei Tests mit ehrlichem Namen, siehe unten. | `testKindNeverSoftens…` |
| J7 | Sitzheizung, Lenkradheizung, Winterreifen, Geschwindigkeitswarnung in acht Sprachen, dazu „Ice possible“. | `testComfortLampsAreNoDefect` |

## Messung der Namen
- **Namen des Prüfers** (69 aus Tür, Gurt, Tank; darin die 26): beim ersten Versuch 68 richtig. Es fehlte „Portão traseiro aberto“.
- **84 eigene neue Namen** in acht Sprachen, vor den Wortlisten aufgeschrieben: beim ersten Versuch 83 richtig. Es fehlte „Porta traseira esquerda aberta“. Beide Lücken ergänzt, jetzt alle richtig.
- **Einschränkung:** Namen und Wortlisten stammen vom selben Verfasser und kurz nacheinander. Die Quote bei fremden Namen wird niedriger sein.
- **Gegenliste:** 22 eigene und 7 Namen des Prüfers mit fremdem Wort: nie „kein Mangel“, schon beim ersten Versuch.
- **100 Gefahren-Namen des Prüfers** (Lauf 6): nie „kein Mangel“ in fünf Farben; in Rot immer Stopp oder Frage, außer Airbag (`testExaminersDangersAreNeverHarmless`).

## Nutzen in Gelb
- Tabelle des Prüfers: 238 Felder gleich, 31 strenger, keines milder. „Klären“ weiter 100 von 269, in Gelb 47 von 86.
- Allgemeiner Satz nur noch bei **4 von 47** gelben Feldern (vorher 31): Anhängerkupplung nicht verriegelt, Wegfahrsperre, Abstandswarnung, Notbremsassistent.

## Sätze und Quellen
**Wichtig:** Die Seiten selbst waren hier nicht abrufbar (Netz-Freigabe). Gelesen habe ich nur Suchergebnisse mit Auszügen. Kein Satz ist fachlich geprüft.

| Gruppe | Satz (de) | Quelle |
|---|---|---|
| Motor | Vor dem Kauf den Fehlerspeicher auslesen lassen. Blinkt sie: nicht weiterfahren. | [Netzwelt](https://www.netzwelt.de/news/258720-gelbe-motorkontrollleuchte-symbol-bedeutet-gerade-oefter-angeht.html), [Autobild](https://www.autobild.de/artikel/was-tun-wenn-die-motorkontrollleuchte-blinkt--28459081.html), [Kfz-Betrieb](https://kfz-dietrich.com/blog/notfall-motorwarnleuchte-bedeutung-was-tun/). Milder: [OBDeleven](https://obdeleven.com/de/motorkontrollleuchte-blinkt) (langsam zur Werkstatt). Ich nehme die strengere. Der ADAC-Auszug verweist auf die Betriebsanleitung. |
| Airbag, Gurtstraffer | Airbag oder Gurtstraffer können bei einem Unfall ausfallen. Vor dem Kauf reparieren lassen. | [bussgeldkatalog.org](https://www.bussgeldkatalog.org/airbag-kontrollleuchte/): Fehler im Rückhaltesystem, keine Plakette. Dass er ausfallen **kann**, ist daraus gefolgert. |
| ABS, ESP | ABS oder ESP regelt vielleicht nicht. Vorsichtig bremsen und vor dem Kauf prüfen lassen. | [Netzwelt](https://www.netzwelt.de/news/257214-schleuderndes-auto-tacho-gelbe-esp-leuchte-wirklich-bedeutet-sofort-reagieren-muesst.html). „Bremsen geht“ steht bewusst nicht da: keine Quelle belegte es allgemein. |
| ESP aus | Oft nur mit der Taste abgeschaltet. Taste drücken. Bleibt sie an, prüfen lassen. | Netzwelt wie oben, [Kia-Handbuch](https://ownersmanual.kia.com/full_webhelp/QV1/2027/de_DE/topics/t00395.html) |
| Reifendruck | Reifendruck prüfen und Anzeige zurücksetzen. Kommt sie wieder, ist ein Reifen undicht oder ein Sensor defekt. | [ADAC](https://www.adac.de/rund-ums-fahrzeug/ausstattung-technik-zubehoer/reifen/sicherheit/reifendruck-kontrollsystem/), [auto motor und sport](https://www.auto-motor-und-sport.de/tech-zukunft/reifendruck-kontrollsysteme-rdks-teure-technik-mit-tuecken/) |
| Bremsbelag | Die Bremsbeläge sind fällig. Vor der Probefahrt prüfen lassen und den Preis vor dem Kauf klären. | [Volkswagen](https://www.volkswagen.at/modelle/technologie/kontrollleuchten/warn-und-kontrollleuchten-verbrennerfahrzeuge/bremsbelagverschleissanzeige) (anhalten, sobald sicher möglich); darum strenger als der Vorschlag |
| Partikelfilter, Abgas, Vorglühen | Das kann teuer werden. Vor dem Kauf in der Werkstatt prüfen lassen. | [Autobild](https://www.autobild.de/artikel/partikelfilter-15056031.html): Austausch 1.000 bis 3.000 €. **Für Vorglühen keine Quelle gefunden.** |
| Lenkung, Getriebe, Fahrwerk, Hochvolt, Zahnriemen | Vor der Probefahrt in der Werkstatt prüfen lassen. | [mobile.de](https://www.mobile.de/magazin/artikel/warnleuchten-im-auto-bedeutung-uebersicht-38404), [TCS](https://www.tcs.ch/mam/Digital-Media/PDF/Booklets/Kontrollleuchten.pdf), Zahnriemen: [ADAC](https://www.adac.de/rund-ums-fahrzeug/ausstattung-technik-zubehoer/zahnriemenwechsel/). **Für Fahrwerk und Hochvolt keine eigene Quelle**, aus Vorsicht gleich. |
| Licht | Lampe ersetzen lassen. Eine Birne kostet wenig, ein LED-Scheinwerfer kann teuer werden. | [ADAC](https://www.adac.de/rund-ums-fahrzeug/ausstattung-technik-zubehoer/licht-und-beleuchtung/led-leuchten/). „Kleiner Posten“ stimmt bei LED nicht. |
| Laden (J5) | Elektroauto: laden, dann muss sie ausgehen. Bleibt sie an, Batterie prüfen lassen. | [Netzwelt](https://www.netzwelt.de/news/257684-schildkroete-display-warnsymbol-kennen-viele-e-auto-fahrer-so-reagiert-richtig.html), [ADAC](https://www.adac.de/rund-ums-fahrzeug/elektromobilitaet/e-auto-warnungen-bei-leerer-batterie/) |

## Laufzeit und Umfang (J6)
- **Linux, alles** (`testKindNeverSoftensAllNamesAllColorsAllKinds`): alle Listen, fünf Farben, alle Kennungen, auch mit Störungswort. 121 Sekunden auf der stark belasteten Maschine.
- **Mac, Ausschnitt** (`testKindNeverSoftensExaminerDangerUsualAndForeignNamesRedOrNoColorOnly`): Tabelle des Prüfers, alle Gefahren-Namen, übliche und fremde Namen, alle Kennungen, aber nur Rot und ohne Farbe und ohne angehängtes Störungswort. Unter Linux gemessen: 33 Sekunden. Auf dem Mac nicht gemessen.
- Suchmuster werden jetzt zwischengespeichert, statt bei jedem Vergleich neu gebaut.

## Entscheidungen
- Die Frage „Blinkt sie?“ sperrt die Probefahrt nicht; die Gefahr steht schon im Satz an der Leuchte. Ein neues Foto stellt sie neu.
- „ESP aus“ und „Laden“ haben eigene Sätze, es sind also zehn statt acht.
- „Geht bei laufendem Motor aus“ bleibt als Knopf nur bei Motor, Airbag, ABS/ESP und beim allgemeinen Satz; sonst „Ist geklärt“.
- Eine Flüssigkeit ohne nähere Angabe („Fluid reservoir low“) zählt nicht als Tank: Es könnte die Bremse sein.

## Geänderte Tests
- `testEverydayLampsGetAFittingText`: Schildkröte gelb erwartet jetzt den Satz zum Laden statt „rot … gelb …“ (J3).
- `testKindNeverSoftensAndFaultNeverCalms` in die zwei Tests oben geteilt. Auf dem Mac jetzt alle Kennungen und mehr Namen, dafür ohne Gelb, Grün, Weiß und Störungswort; unter Linux mehr Namen als vorher.

## Offen
- Ergebnis von Bau und Tests; Fotos dieses Stands gibt es nicht.
- Leeres E-Auto **ohne sichere Farbe** bleibt Stopp, wenn „Batterie“ im Namen steht; nennt die KI die Kennung `battery`, kommt die Handbuch-Frage.
- **Vor dem Hochladen Pflicht (R8):** jetzt Fassung 9 auf den Sammelzweig bringen, veröffentlichen, mit `ki-dienst-pruefen.yml` prüfen.
- Neue Texte in acht Sprachen nicht gegengelesen, Sicherheitshinweise fachlich nicht geprüft.
- Wie zuverlässig die KI Farbe, Name und Kennung liest, ist nicht gemessen.

---

# Nachtrag 28.12.2026: K1 bis K6

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `4110bdc545828d7b63ca98887da9e4b23f9d7f4d` (vorher `630850c68582e1b9ca86035d2752d2c70a4fdb99`). Mit `[skip ci]`, **kein neuer GitHub-Lauf**; die drei wartenden Läufe sind nicht angefasst und enthalten diesen Nachtrag nicht. Oberfläche weiter nirgends übersetzt; am Code der Ansichten wurde hier nichts geändert.

**Linux (nur Logik und Texte):** vollständiger Lauf mit 146 Tests, 0 Fehler. `check_strings.py` und `store/pruefen.py` ohne Fehler. KI-Anweisung unverändert (Fassung 9).

| Nr. | Änderung | Test |
|---|---|---|
| K1 | Eine Verneinung (acht Sprachen) schließt den Rat „laden“ immer aus. Derselbe Fehler steckte in „Nicht tanken“ und „Do not open hood“ (dort: „kein Mangel“); mit behoben. „Hochvoltbatterie nicht laden“ ist jetzt Stopp. „Akku nicht laden“ bleibt klären, mit dem allgemeinen Satz. | `testNegationNeverBecomesAdvice` |
| K2 | Fernlichtassistent, Leuchtweite, Kurvenlicht: „Das kann teuer werden. Vor dem Kauf in der Werkstatt prüfen lassen.“ Vorglühlampe gehört zum Vorglühen und ist in Rot jetzt Handbuch-Frage wie die Vorglühanlage. | `testLightControlsAndGlowPlugAreNoBulb` |
| K3 | Vorangestellt: „Ist ein Reifen platt: nicht fahren.“ | `testTyreAndGlowSentencesNameTheDanger` |
| K4 | Eigener Satz: „Geht sie nicht aus oder blinkt sie, liegt meist ein Defekt vor. Vor dem Kauf in der Werkstatt den Fehlerspeicher auslesen lassen.“ Quelle: [ADAC](https://www.adac.de/verkehr/tanken-kraftstoff-antrieb/benzin-und-diesel/diesel-vorgluehen), vom Prüfer genannt, von mir nicht selbst gelesen. | beide Tests oben |
| K5 | Die vier Namen des Prüfers, „Ladezustand“ und „High voltage battery“ = laden, nur in Gelb. „Battery voltage low“ und „Batteria scarica“ bleiben Stopp. | `testMoreNamesForALowDriveBattery` |
| K6 | Alle elf genannten Wörter, dazu „Sedile riscaldato“ und „Podgrzewanie fotela“. „Gas“ allein entwarnt nicht (könnte die Gasanlage sein), nur „Gas low“. | `testMissingDoorBeltAndTankWords` |

**Gegenprobe:** 9 Änderungen (K1, K2, K4, K5, K6) einzeln zurückgebaut, jede ließ ihren Test scheitern. K3 ist nur Text; der alte Satz enthält das Geprüfte nicht.

**Alt gegen neu (Fund 40):** 7.071 Namen (1.071 feste, 6.000 zufällig aus den Wortlisten mit und ohne Gefahrenwort) mal 5 Farben mal 20 (ohne und mit jeder Kennung) = 707.100 Fälle.
- **Milder: 111 Namen**, alle durchgesehen. Sie gehören zu Tür, Haube, Gurt, Kraftstoff und Sitzheizung (K6) oder leerem E-Auto in Gelb (K5). Kein Name mit Bremse, Öl, Kühlmittel, Rauch, Feuer, Leck, Lenkung oder Airbag darunter.
- **Strenger: 78 Namen**, durch Verneinung (K1) und Vorglühlampe (K2).
- Tabelle des Prüfers unverändert: 238 gleich, 31 strenger, 0 milder.

**Offen:** Der Stopp-Text sagt „Rote Warnleuchte“ auch bei Gelb (Nebenbemerkung zu K5); nicht im Auftrag, nicht geändert. Neue Texte nicht gegengelesen.
