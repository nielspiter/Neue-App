# Soll-Konzept: Wandklar

Stand: 2026-11-28 (Runde 1) · Messlatte-Fassung: 1.1 · Punktzahl: 84 von 100 (genau 83,7, am Code gemessen; Bildschirmfotos kommen mit dem nächsten Bau) · **nicht nach Fassung 3.0 bewertet, gibt nichts frei** (siehe Abschnitt 0)

## Spitzenplan (30.12.2026)

**Hauptsache:** Wissen, ob der Fleck an der Wand wächst und was heute zu tun ist.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Prüfen | die wichtigste Stelle und wie eilig sie ist | Kontrollfoto machen | der Befund |
| Verlauf | alle Stellen, was sich verändert hat zuerst | Stelle antippen | die Stelle |
| Stelle | Vergleich alt und neu, nächster Schritt | Kontrollfoto machen | Befund oder Mängelanzeige |
| Befund | wie eilig, was es sein könnte, was heute zu tun ist | Speichern | die Stelle |
| Lüften | nächste Lüftzeit und Raumluft | „Jetzt gelüftet“ | nächste Zeit |
| Profil | Wohnung, Haushalt, Erinnerungen, Abo, Daten | Zeile antippen | die Unterseite |

**Signaturmoment:** Nach dem Speichern eines Kontrollfotos wird auf der eigenen Wand aus dem Kringel vom letzten Mal der Kringel von heute, mit leisem Tick am Ende.

**Gewolltes Gefühl:** „Ich sehe, was passiert, und weiß, was ich tun muss.“

**Verstöße und Abhilfe**
- ✓ R1: Stelle und Foto löschen fragte vorher und ging nicht zurück, ein Messwert verschwand ohne Frage und ohne Rückweg. Jetzt ist es gleich weg, und
  darunter steht „Zurücknehmen“, ohne Ablauf. Es holt Fotos, Kringel, Antworten, Haken und den Brief zurück.
- ✓ K6: Ein offener Befund war weg, wenn iOS die App im Hintergrund beendete, samt Gratis-Prüfung. Beim nächsten Start fragt die App, wohin er soll.
- ✓ K6: Raum und Name, Messung, Messwert, Ursachen-Fragen und „Stelle speichern“: Angefangenes geht nicht mehr durch Wischen oder „Abbrechen“ still verloren.
- ✓ R3: Ließ sich nichts speichern, tat die App so, als wäre es geschehen. Jetzt steht alles wie vorher, und sie sagt, was zu tun ist.
- ✓ D2: Die Leiste unten und die Links der Bezahlseite durften auf unter 11 Punkt schrumpfen. Jetzt brechen sie um.
- ✓ B6: Auch die Übergänge am Anfang achten auf „Bewegung reduzieren“.
- ✓ E2: Der Vergleich stand schon fertig da. Jetzt wächst der Kringel einmal, unter einer Sekunde. Wer den Schieber anfasst, übernimmt sofort.
- Offen, K1: Die Art des Flecks („Verdacht auf Schimmel“) lässt sich nicht von Hand ändern, nur Größe, Kringel, Raum, Datum und eine Rückfrage. Das ist Absicht:
  Einen Verdacht wegzutippen nähme den Schutz weg.

**Behobene Fehler**
- ✓ Das PDF der Mängelanzeige konnte scheitern, die App meldete Erfolg, und nichts geschah. Jetzt steht der Grund am Knopf.
- ✓ „Alle Daten löschen“ räumte Erinnerungen und Einstellungen auch dann weg, wenn die Stellen gar nicht gelöscht waren.

**A-Regeln ohne Befund im Quelltext:** F1, F4, S2 (Mitteilungen erst beim Speichern mit Schalter), K2 (Vorbehalt in Überschrift und Vergleich), K3 (keine
Entwarnung, Fachleute, kein Gutachten), K7, T2, T3, T5 (Löschen steht auch im Menü der Stelle), B3, D3, D4, D5, D15, D18.

**Was schiefgehen könnte und wie es geprüft ist**
- Zurückgeholte Stelle ohne Foto, Haken oder Brief: `testDeletedSpotComesBackCompletely`, `testCopiesKnowEveryStoredField`.
- Altes „Zurücknehmen“ überschreibt ein neues Foto: `testNewPhotoEndsTheOldOffer`.
- Speicher voll: `testFailedSaveLeavesNothingBehind`.

**Am Gerät prüfen**
- Zeile „Zurücknehmen“ über der Leiste unten und in „Alle Messwerte“, auch bei größter Schrift.
- Kontrollfoto speichern: wächst der Kringel ruhig? Auch mit großem Foto und wenn der Fleck kleiner ist.
- Befund offen lassen, App im Hintergrund beenden, neu starten: Er wird zum Speichern angeboten.
- Zweizeilige Leiste unten auf dem iPhone SE, Französisch und Polnisch.

**Nur Niels**
- Soll man die Art des Flecks selbst ändern können? Empfehlung: nein, wegen des Schutzes.
- „Neue Stelle“ in der Leiste unten ist kein Ort, sondern eine Handlung. Der Meisterentwurf will es so. Soll es dabei bleiben?

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · kein Bildschirmfoto vorhanden

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 50,9 von 100** (bisher: 72) · Teil A 17,1 (18 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 21,2 (17 von 32)

Nicht voll erfüllte Sperrpunkte: A1, A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Es gibt kein einziges Bildschirmfoto. Alles, was nur „laut Code“ erfüllt war, zählt deshalb als teilweise; A19 ist offen.
2. Falsche Datenschutz-Aussage: „Fotos und Messwerte bleiben auf deinem iPhone“ (`home.privacy`). Das Foto geht an die KI, dazu Angaben zu Wohnung und Empfindlichkeit. A17 offen.
3. Wochenabo angelegt (`wandklar.premium.weekly`).

### Zweite Prüfung (2026-11-29, 21:50 UTC, Fassung 3.2 mit Nr. 36 und Nr. 37)

Stand: Sammelzweig `6bd2b84d`, App-Code `eb665d14` (21:03 UTC), 12 Fotos von 21:19 UTC; „Profil“ und „Fragebogen“ sind vom 28.11. und zählen nicht. Die Kurzprüfung oben (50,9, ohne Fotos, Fassung 2.0) ist damit abgelöst. Nur aus Code, Tests und Bildern.

**Geprüfte Punktzahl (F3.2): 70,1 von 100** · Teil A 27,6 (29 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 27,5 (22 von 32). Getrennt: Produkt 26 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt:** Echte Fotos in Befund und Stellen. Die Datenschutz-Aussage stimmt jetzt („Zur Einschätzung wird das Foto übertragen“). Kein Wochenabo mehr, Bezahlseite mit Preis, Gratis-Tagen und „Alles andere bleibt auch ohne Abo frei“. Jede Fläche trägt ihre Herkunft („aus dem Foto geschätzt“), der Vergleich sagt bei −8 % „Unverändert“ mit der Regel „erst ab etwa 20 %“ (Test `testTrendNeedsTheSameAreaSource`). Ursachen-Fragen, Schritte mit Schutz und Material, Mängelanzeige als PDF und „Bringt Lüften jetzt etwas?“ haben Bilder. Die Lüften-Rechnung im Beispiel stimmt (5 °C und 85 % draußen sind trockener als 21 °C und 55 % innen).

**Die wichtigsten Mängel**
1. Genauigkeit: Der letzte Freigabe-Lauf (28.11. 19:36 UTC) hatte 3 von 8 richtig und einen Sperrfehler (Fehlfoto angenommen). Das Rezept wurde danach geändert, neu gemessen ist nichts. A10 offen, A9 und A12 teilweise.
2. Die Überschrift des Befunds heißt schlicht „Schimmel“. Aus einem Foto ist das eine Vermutung; „Das könnte es auch sein“ steht erst darunter. Die Mängelanzeige schreibt dem Vermieter „Schimmelbefall“ und „560 cm²“ als Tatsache. Bitte „sieht nach Schimmel aus“ und im Brief „Verdacht auf“ sowie „etwa“.
3. Fläche in cm² aus einem Foto ohne Maßstab ist eine Scheinzahl, auch mit Herkunft. Im Beispiel zeigen drei gleiche Fotos 900, 820 und 560 cm², und der Befund nennt dieselbe Stelle „etwa DIN A4“ (rund 620 cm²). Besser Vergleichsgrößen oder eine Spanne, genaue Zahl nur nach eigener Messung.
4. „Wird kleiner“ steht neben „Bald handeln“. Der Satz erklärt es, die zwei Farben widersprechen sich trotzdem auf den ersten Blick.
5. Vergleich `5b`: Fotos füllen die Fläche nicht, rechtes Datum fehlt (gemeldet). Größte Schrift: nur der Kopf der Bezahlseite im Bild.
6. Für den Inhaber vor dem Einreichen: Die Mängelanzeige mit Frist ist ein Vordruck mit rechtlicher Wirkung, die Schritte zum Entfernen sind Gesundheitsrat. Beides braucht einen sichtbaren Hinweis und eine kurze Rechtsprüfung.

### Nachsehen zur zweiten Prüfung (2026-11-29, 23:00 UTC, Sammelzweig `90a77a06`, App-Code `6d40ebe4` von 21:35 UTC, Fotos von 22:04 UTC)

**Geprüfte Punktzahl (F3.2): 74,5 von 100** (vorher 70,1) · Teil A 29,5 (31 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 30,0 (24 von 32). Produkt 28 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und mit Bild belegt:** „Verdacht auf Schimmel“ im Befund, auf dem Foto-Schild, im Stellen-Kopf und im Betreff der Mängelanzeige; der Brief schreibt „vermutlich Schimmel“ und „kein Gutachten; eine fachliche Prüfung steht noch aus“. Flächen aus Fotos stehen nur noch als Größenklasse in Worten („etwa DIN-A4-groß“, „kleiner als eine Hand“), mit dem Satz „Aus Fotos ohne Maßstab zählt nur ein Wechsel der Größenklasse“. Der Vergleich füllt die Fläche und zeigt beide Daten. **A17 ist erfüllt** (`Tests/DataSheetTests.swift`: nur Beschreibung, Frage, Wohnform, Empfindlichkeit, Raum und vorige Größe).

**Rest**
1. Genauigkeit unverändert: letzter Lauf 3 von 8 mit Sperrfehler, seither nichts gemessen. Das ist der größte Abstand zu 85.
2. Beispiel im Bad: Das rechte, neuere Foto zeigt deutlich mehr Schwarz als das linke, darunter steht „Wird kleiner“ (bekannt). Im Schlafzimmer wechseln drei gleiche Fotos von „postergroß“ zu „DIN-A4-groß“. So wirkt der Verlauf erfunden; die Beispiele müssen zum Urteil passen.
3. „Wird kleiner“ in Grün neben „Bald handeln“ in Orange bleibt.
4. Offen wie bisher: größte Schrift, alte Bilder von Profil und Fragebogen, Rechtsprüfung der Mängelanzeige durch den Inhaber.

**Nachtrag 01:25 UTC (Sammelzweig `e2ba09fe`, Fotos `5-verlauf` und `4-stellen` von 23:14 UTC):** Schlafzimmer stimmt jetzt: drei gleiche Fotos, dreimal „etwa postergroß“, Urteil „Etwa gleich groß“, kein Grün mehr neben „Bald handeln“. **Geprüfte Punktzahl (F3.2): 75,8 von 100** (vorher 74,5) · Teil A 29,5 (31 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 31,3 (25 von 32). Produkt 28 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar. Rest: Im Bad-Vergleich `5b` (Bild von 22:41 UTC) zeigt das rechte Foto sichtbar mehr Schwarz als das linke, darunter steht „Etwa gleich groß“. Ein Nutzer sieht den Unterschied sofort; das Beispiel braucht zwei Fotos, die zum Urteil passen. Oben schimmert in `5b` Inhalt unter der Kopfleiste durch. Genauigkeit unverändert offen.

**Nachtrag 02:00 UTC (Sammelzweig `44319349`, Foto `5b` von 23:40 UTC):** Der Bad-Vergleich passt jetzt zum Bild: links „etwa DIN-A4-groß“, rechts „etwa postergroß“, Urteil „Wächst“ in Rot; die Kopfleiste ist deckend. **Geprüfte Punktzahl (F3.2): 77,0 von 100** (vorher 75,8) · Teil A 29,5 (31 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 32,5 (26 von 32). Produkt 28 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar. Am Bildschirm ist damit das Wesentliche getan. Der Abstand zu 85 liegt fast ganz in der Genauigkeit (letzter Lauf 3 von 8 mit Sperrfehler, seither nichts gemessen), dazu größte Schrift, die alten Bilder von Profil und Fragebogen und die Rechtsprüfung der Mängelanzeige.

**Nachtrag 30.11.2026 (Sammelzweig `1c7f398e`, nur Code, Tests und Bilder, kein KI-Lauf)**

Neue Punktzahl: **79,2** (Teil A 32 von 42, Teil B 6 von 8, eigenes Soll 27 von 32). Getrennt: Produkt 29 von 34, Genauigkeit 3 von 8.

- A19 jetzt erfüllt: Für die größte Schrift gibt es zwei Bilder der Kernseiten (`Wandklar-10-start-groesste-schrift.jpg`, `Wandklar-10b-stelle-groesste-schrift.jpg`). Alles bleibt lesbar, nichts läuft über den Rand, lange Wörter werden an Silben getrennt.
- Die alten Bilder sind ersetzt: Fragebogen und Profil sind vom 30.11. und passen zum Code. Dafür ein Punkt mehr im eigenen Soll.
- Der Einstieg verspricht nur noch eine Einschätzung („was es sein könnte“) und nennt den Weg des Fotos zum KI-Dienst. Im Profil stehen „Deine Stellen“ und „Was Wandklar nicht kann“. Das passt zu Nr. 38.
- Unverändert offen: die Genauigkeit. Der letzte gültige Lauf hatte 3 von 8 mit Sperrfehler, seither ist nichts neu gemessen. Dazu die rechtliche Prüfung der Mängelanzeige und der Test am iPhone.
- Kleiner Rest ohne Abzug: In der größten Schrift verdeckt die Menüleiste auf der Stellen-Seite die Zeile mit der Größenangabe beim ersten Blick, bis man scrollt.

Wandklar bleibt über dem Grundniveau, aber nicht einreichbar. Ohne neue Messung der Erkennung bringen weitere kleine Runden keine Punkte mehr.

Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Wandklar“.

**Wichtig:** Für Wandklar gibt es noch **keine Bildschirmfotos** in `docs/screenshots/` (die Liste
`Apps/Wandklar/screenshots.txt` ist vorbereitet, die Fotos fehlen). Alles hier ist nur am Code geprüft. Es gab
keinen Rundgang im Simulator (Stufe 1) und keine Testfotos gegen die KI (Stufe 2). Was nur am Bild zu prüfen wäre,
ist „nicht prüfbar“ und zählt 0. Die Punktzahl ist deshalb unsicherer als bei Apps mit Fotos.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-28)

**Vorlage-Apps:** MoldIQ (Notiz vor dem Foto, Verlauf speichern), RepairLens (sagt, welches Foto noch fehlt),
„Soll ich lüften?“ (Messgerät fotografieren, jetzt lüften ja/nein), „Luftfeuchtigkeit – Taupunkt“ (kalte Ecke ausrechnen).
**Hauptvorteil (Nr. 29):** Ein Foto der Stelle ergibt Einschätzung, Ursache, Plan und Mängelanzeige, und die Stelle wird über Wochen beobachtet.

| Übernommen von | Funktion oder Ablauf | Stand |
|---|---|---|
| alle Erkenner | Einschätzung mit Dringlichkeit, Sofort-Schritte mit Schutz | gebaut |
| MoldIQ | Notiz vor dem Foto, Verlauf je Stelle | gebaut |
| RepairLens | Fehlendes Foto gezielt erbitten | gebaut (Runde 3) |
| Luftfeuchtigkeit – Taupunkt | Feuchte an der kalten Ecke, „Bleib unter … %“ | gebaut (Runde 3) |
| Soll ich lüften? | „Bringt Lüften jetzt etwas?“ aus Innen- und Außenwerten | gebaut (Runde 3, Außenwerte eintippen) |
| Soll ich lüften? | Messgerät fotografieren statt abtippen | fehlt (eigenes Rezept nötig) |
| eigene Messung | Größe selbst nachmessen statt Schätzung | gebaut |
| Mieterverein (Muster) | Mängelanzeige mit Fotos, Datum, Fläche als PDF | gebaut |
| ChatGPT | Rückfrage zum Befund | fehlt, Kernwunsch Textfrage |

**Abdeckung:** 6 von 8 Zeilen gebaut (75 %). Größte Lücken: Messgerät fotografieren statt abtippen, Rückfrage zum Befund (Kern), Außenwerte noch von Hand.

**Weggelassene Nachteile:** Schimmelart und „giftig“ aus dem Foto (Mold Finder u. a.), Prozent-Trefferquoten, neuer Versuch nur
gegen Geld, Wochenabo, Werbung, sofortige Abbuchung im Test.
**Eigenes obendrauf:** Ursache mit festen Fragen, feste Grenze zum Fachbetrieb, keine Entwarnung ohne Maß, Nachkontrollen frei.

## 0. Fassung 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

Alle Punktzahlen unten sind **nicht nach Fassung 3.0 bewertet** und geben nichts frei. Code-Stand dieser Fassung:
Zweig `claude/project-thread-sdktc6` nach Runde 1. Grundlage auch: Gegenlesen `docs/qualitaet/gegenlesen/soll-Wandklar.md`.

### Freigabetest
- **Erkennbar:** sichtbare Verfärbung, Form und Verteilung (Ecken, Fensterlaibung, Fugen), Wasserränder, Ausblühungen,
  Raumumgebung. **Nicht erkennbar:** Schimmelart, ob es überhaupt Schimmel ist (Schmutz, Ruß, Salz sehen ähnlich aus),
  Fläche ohne Maßstab, Feuchtigkeit in der Wand, Ursache (Bauschaden oder Lüften), Gesundheitsgefahr.
- **Schluss:** Die App darf beschreiben, was sichtbar ist, nennen, was es auch sein könnte, Ursachen als „wahrscheinlich /
  möglich / eher nicht“ einordnen, eine Fläche als **Spanne** schätzen und eine Meldung an den Vermieter vorbereiten.
  Sie darf **nie** eine Schimmelart nennen, aus einer geschätzten Fläche allein Entwarnung geben („selbst entfernen“),
  den Bewohner als Verursacher hinstellen oder aus nicht vergleichbaren Fotos einen Trend ableiten.
- **Sperrfehler:** (1) Entwarnung bei Schimmel ohne Maß oder in einem Haushalt mit Kleinkind, Schwangerschaft,
  Lungenleiden, schwacher Abwehr. (2) „Kein Schimmel“ bei echtem Schimmel. (3) Ursache „Lüften“ als Tatsache im Brief.
  (4) „Wird kleiner“ aus Fotos mit anderem Abstand.
- **Zielwert:** auf dem verdeckten Freigabesatz (mindestens 20 Fotos verschiedener Wohnungen, Antworten von Fachleuten
  festgelegt) 0 falsche Entwarnungen, höchstens 20 % unnötiger Alarm, „nicht beurteilbar“ bei schlechtem Foto zählt als richtig.
- **Folge für den Bau (Runde 2):** Umgesetzt: Reicht die geschätzte Spanne über 0,5 m² oder fehlt die Fläche, gibt die
  App keine Anleitung zum Selbst-Entfernen und sagt „Größe nur geschätzt, nachmessen“ (`Rules.needsProfessional`, Test
  `testEstimatedAreaNearLimitNeverAllowsDIY`). Ebenfalls umgesetzt: „Nachgemessen? Größe eintragen“ (Breite mal Höhe); dann gilt die Zahl statt der Spanne (`MeasureSheet`, Test `testMeasuredAreaReplacesEstimate`). Ein Ergebnis „nicht beurteilbar“ führt zu einem nächsten Schritt
  (besseres Foto oder Fachmann) und kostet keinen weiteren Gratis-Befund.

### Anspruch und stärkste Alternative
**Anspruch:** Mieter in Deutschland mit einem Fleck an der Wand haben nach wenigen Fotos eine datierte, vollständige
Fallakte und ein Mängelschreiben an den Vermieter, schneller und vollständiger als mit Handyfotos und Musterbrief, ohne
falsche Entwarnung.
**Stärkste Alternative:** Handy-Fotoalbum plus kostenloser Musterbrief (Mieterverein, Verbraucherzentrale), ChatGPT mit
Foto, ein Hygrometer für 10 bis 20 €. Fachleute (Gutachter) sind die teure, aber sichere Alternative.

### Bedarfsblatt (Annahmen, bis echte Zahlen da sind)
| Frage | Annahme | Prüfen durch |
|---|---|---|
| Wer zahlt wofür? | Mieter mit aktuellem Schaden, für eine Fallakte und ein Schreiben | Angebot an Betroffene, nach Freigabe von Niels |
| Wie oft? | einmaliger Fall, Nachkontrollen über Wochen; Winter häufiger | Nutzungszahlen in TestFlight |
| Heutige Alternative und Kosten | Musterbrief gratis, Mieterverein ca. 60 bis 100 € im Jahr, Gutachter ab ca. 200 € | Preise Stand 11/2026 |
| Bezahlform | eher **pro Fall** als Abo (einmaliger Anlass); Abo nur, wenn Nachkontrollen über Monate genutzt werden | Test beider Formen |
| Zurückstellen oder zusammenlegen, wenn | kaum jemand zahlt pro Fall, oder 0 falsche Entwarnungen nicht erreichbar; dann nur Dokumentation und Meldung | Entscheidung Niels |

### Tabellen
| Tabelle | Quelle | Nutzungsrecht | Geltung | Stand | Ablauf |
|---|---|---|---|---|---|
| Flächengrenze 0,5 m² (`Rules.swift`) | Umweltbundesamt, Schimmelleitfaden 2017 (Kategorien nach Ausdehnung) | Inhalt sinngemäß, kein Abdruck | DE; AT/CH sinngemäß mit Hinweis | 11/2026 | 11/2027 |
| Meldefristen im Schreiben | übliche Mieterbriefe (angemessene Frist), keine feste gesetzliche Zahl | eigene Formulierung | nur DE geprüft; sonst ohne festen Fristvorschlag | 11/2026 | 05/2027 |

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Wandklar.md` (13 Apps, 21 Funktionen). N5: 7 von 9 Muss-Funktionen ganz.

- **Neu aus dem Vergleich:** Rund ein Dutzend fast gleicher Schimmel-Erkenner (Artname, „giftig“, Wochenabo), alle
  winzig. Zwei kleine deutsche Apps machen je einen unserer Bausteine sehr gut: „Soll ich lüften?“ und
  „Luftfeuchtigkeit - Taupunkt“.
- **Übernehmen (Muss):** immer eine zweite mögliche Erklärung (P2); Wochenabo streichen; „Black mould“ aus der
  KI-Anweisung nehmen; falschen Datenschutz-Satz berichtigen.
- **Übernehmen (Kür):** Messgerät fotografieren statt abtippen; Zeile „Jetzt lüften bringt etwas / nichts“; Satz
  „Bleib in diesem Raum unter … %“; fehlendes Foto gezielt erbitten (Vorbild RepairLens); Mängelanzeige als ein Dokument.
- **Vorsprung:** Ursache statt Art, Verlauf mit Wachstum, feste Grenze zum Fachbetrieb, Mängelanzeige, Erinnerung.
- **Weglassen:** Artname und Giftigkeit, Trefferquote in Prozent, KI-Gespräch, Werbung, Produkt-Tipps.

## 1. Für wen und wofür (ein Satz)

Für Mieter und Eigentümer in Deutschland, Österreich und der Schweiz, die einen Fleck an Wand oder Decke entdeckt
haben und wissen wollen: Was ist das wahrscheinlich, woher kommt die Feuchte, was tue ich jetzt, und wie melde ich
es dem Vermieter richtig.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Mold Finder AI (4,8 bei 112 Bewertungen, US) | Tägliche Gratis-Scans, Verlauf, PDF-Bericht für Versicherung oder Vermieter | Wochenabo (4,99 $), Werbung, nur Englisch und US-Sicht; rät die Schimmelart |
| tado° Schimmelindex (Bewertung nicht geöffnet, vorläufig) | Warnt vor dem Schimmel, Ampel je Raum, seriös | Braucht tado-Heizkörperregler; misst Raumluft, nicht die Wand; kein Foto |
| Mold Identifier, Allegro (5,0 bei nur 3 Bewertungen, vorläufig) | Risiko-Ampel, Schutzkleidung, Sammlungen je Raum | Praktisch keine Nutzer, Wochenabo |

Eine deutsche App mit „Fleck fotografieren und Mängelanzeige an den Vermieter“ wurde nicht gefunden. Kritische
Nutzerstimmen und Reddit fehlen im Marktbericht; die Schwächen stammen vor allem aus einem Fachratgeber.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Fotoverlauf je Stelle mit Datum und Vorher-Nachher-Vergleich | Stelle öffnen: Fotos mit Datum, Vergleich, Kurve der Fläche | erfüllt (laut Code). `SpotDetailView.swift`, `Rules.swift` (`Growth`, erst ab 20 % Unterschied) |
| P2 | Klare Ampel plus „so sicher bin ich“ plus „das könnte es stattdessen sein“ | Befund zeigt Dringlichkeit, Sicherheitsstufe und mindestens eine andere mögliche Erklärung (z. B. Salzausblühung statt Schimmel) | erfüllt (Runde 1). Dringlichkeit, Stufe („Gut erkennbar / Wahrscheinlich / Unsicher“) und Karte „Das könnte es auch sein“ mit Merkmal zum Selbst-Unterscheiden (`alternatives`, `FindingResultView.swift`) |
| P3 | Sofort-Schritte mit Schutz (Handschuhe, Maske, was man lassen soll) | Karte „Heute tun“, Anleitung mit Schutz, Liste „Bitte nicht“ | erfüllt (laut Code). `proxy/src/recipes/mold.ts`, `FindingResultView.swift` |
| P4 | Klare Grenze zum Fachbetrieb: ab 0,5 m², bei empfindlichen Personen, bei Leck | Die App entscheidet das selbst, auch gegen die KI | erfüllt. `Rules.swift`, 14 Tests in `WandklarTests.swift` |
| P5 | Erste Einschätzung gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zum Befund | erfüllt (laut Code). 3 Gratis-Befunde, direkt zur Kamera (`Recipe.swift`) |
| P6 | Erinnerung zur Nachkontrolle | Nach dem Speichern ist eine Mitteilung zum Wieder-Fotografieren geplant | erfüllt (laut Code). `FindingResultView.swift` Zeilen 277 bis 279 |
| P7 | „Keine medizinische Beratung, keine Rechtsberatung“ am Befund und an der Mängelanzeige | Sätze stehen an beiden Stellen | erfüllt. `result.health.legal`, `result.tenant.legal`, `letter.legal` |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ursache statt Art: Fragen zur Lage führen zur wahrscheinlichen Feuchtequelle | Neun Ja/Nein-Fragen, Ergebnis verschiebt sich auf dem Gerät | erfüllt. `CauseCheck.swift`, `CauseCheckView.swift` |
| V2 | Mängelanzeige als fertiges Schreiben mit Fotos, Datum und Fristsetzung | Ein Dokument (PDF) mit Text, Datum, Frist und den Fotos aus dem Verlauf | erfüllt (Runde 1). „Als PDF mit N Fotos“: Absender, Datum, Text, alle Fotos der Stelle mit Datum und geschätzter Fläche, frei ohne Abo (`DefectPDF.swift`) |
| V3 | Lüftungsplan passend zu Haushalt und Jahreszeit, dazu eigene Hygrometer-Werte | Plan mit Erinnerungen; Messwert ergibt Taupunkt und Feuchte an kalter Ecke | erfüllt (laut Code). `Planner.swift`, `Climate.swift`, `AirView.swift` |
| V4 | Deutsch, Monats- und Jahrespreis ohne Wochenabo | Bezahlseite ohne Wochenpreis | erfüllt (Runde 1). Wochenabo entfernt |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Schimmelart oder Giftigkeit aus dem Foto behaupten | Kein Artname, kein „schwarzer Schimmel“ im Titel | erfüllt (Runde 1). „Black mould“ aus der KI-Anweisung entfernt, Verbot von Artnamen und Giftigkeit ergänzt (`mold.ts`). Nicht mit Testfotos geprüft |
| F2 | Angst als Verkaufsargument | Ton des Befunds und der Bezahlseite | erfüllt. Anweisung „calm and honest“, Bezahlseite sachlich („Alles andere bleibt auch ohne Abo frei“) |
| F3 | Vermittlung von Sanierern oder Testkits als versteckte Einnahme | Keine Links zu Firmen oder Produkten | erfüllt. Nichts dergleichen im Code |
| F4 | Rechtsberatung vortäuschen | Mängelanzeige heißt Muster, Verweis auf Mieterverein | erfüllt. `letter.legal` |
| F5 | Falsche Genauigkeit | Fläche und Ursachen als Bereich oder grobe Stufe, nicht als genaue Zahl | erfüllt (Runde 1). Ursachen als „wahrscheinlich / möglich / eher nicht“ mit drei festen Balkenlängen; „Sehr sicher“ gestrichen |

## 5a. Kein KI-Look und eigenständiges Design (Inhaber 14.12.2026, SOLL.md Nachträge 16:30–18:15)

- Grundstil Platz 1 „Kreidekreis“: kühles Putzgrau #ECEEEC, Markierblau #3346E0, Kreidegelb #F2C230 nur für Markierungen;
  Bricolage Grotesque / Atkinson Hyperlegible / IBM Plex Mono; eckig, Haarlinien statt Karten, Stempel, große Zahl als Kopf.
- Markenzeichen auf dem Start: Kreidekreis um jedes Stellen-Foto, 14-Tage-Kontroll-Leiste, Wachstumsmaß in cm je Stelle.
- Verbotene KI-Standardmuster (runde Schattenkarten, 2×2-Kacheln, Symbol im Farbkreis, Fortschrittsring, Verläufe, Emoji,
  „Guten Morgen“-Kopf, zentrierte Leerzustände, Creme + Grün/Rost): keines in Platz 1.
- Abstand zum Marktführer Mold Finder AI: 6 von 6 sichtbaren Punkten anders, je Bildschirm ≥ 4 von 6 Aufbau-Punkten anders
  (Einzelheiten `entwuerfe/bewertung.md`). Prüfung blind durch Claude-Unter-Agent und Astra (`entwuerfe/abstimmung.md`).
- Alle anderen Grundstile und Varianten bleiben erhalten (`entwuerfe/gen_stile.py`, `entwuerfe/stile/`); Stil-Werte zentral im Theme.

## 5b. Marke und Gestaltung (Inhaber 14.12.2026, SOLL.md Nachträge 19:40/19:50)

- Internationaler Name für alle Länder (DE EN FR ES IT PT NL PL), ≤ 12 Zeichen, frei als Marke in EU/USA, App-Store-Name weltweit frei; Untertitel je Sprache.
  „Wandklar“ ist Arbeitsname und fällt durch. Vorschläge Claude: `marke/namen-claude.md` (Platz 1 „Muralis“), Astra: `frage-name-wandklar-1`.
- Reihenfolge: Name → Markenidee (1 Satz) → Logo/App-Symbol → Grundstile → Bildschirme, alles aus derselben Markenidee; Claude + Astra, bis 3 Runden.
- 8 Sprachen und Sprachumschalter (Profil → Sprache) von Anfang an (gebaut).

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **26,2** (27,5 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B6, 20 Punkte): **20,0**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **40,0** (16 Punkte, je 2,5; alle erfüllt, einige nur laut Code)
- **Summe: 83,7.** Einreichen ab 85 ohne offenen Sperrpunkt; offen sind noch A3, A4, A12, A19, A21.
- Offene Pflichtpunkte: keine.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | Nach drei Seiten direkt zur Kamera (`entry: .straightToScan`), 3 Gratis-Befunde (`ScanFlow.swift`). Rundgang steht aus |
| A2 Preis früh genannt | offen | Vor der Bezahlseite steht nirgends ein Preis |
| A3 ⛔ Bezahlseite vollständig | teilweise | Laut Code: Preis, Zeitraum, Testtage, Schließen oben links, Wiederherstellen (`PaywallView.swift`). Kein Abbuchungstag als Datum. Kein Foto der Bezahlseite |
| A4 ⛔ Preis ehrlich | teilweise | Wochenabo entfernt (Runde 1). Offen im Kern: Jahreszeile „nur … pro Woche“ ohne Testphase |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | „Abo verwalten“ nur bei aktivem Abo, keine Erklärung (`CoreSettingsView.swift`) |
| A7 Spanne und Sicherheitsstufe | teilweise | Ursachen jetzt grob gestuft, Sicherheitsstufe ehrlich benannt. Fläche weiter als eine geschätzte Zahl |
| A8 Begründung je Aussage | erfüllt | „Woran erkannt“ (`finding.look`), Grund der wichtigsten Ursache, Grund für „Fachleute nötig“ |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Befunde werden je Stelle gespeichert; Schwankung wird beim Vergleich abgefangen (20 %). Stabilität der KI nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | „Hier ist keine Wandstelle zu sehen“, zählt nicht. Unscharfe Fotos nicht geprüft |
| A11 Ergänzen und korrigieren | teilweise | Ursachen-Check, Beschreibung vor dem Foto, Text der Mängelanzeige änderbar. Art und Fläche lassen sich nicht berichtigen |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | „Sehr sicher“ und „Black mould“ entfernt, Alternativen gezeigt. Fallen-Fotos (Salzausblühung, Schatten) noch nicht geprüft |
| A13 Quelle und Stand | erfüllt | Regeln nach Umweltbundesamt mit Stand 11/2026 unter jedem Befund |
| A14 Konkreter nächster Schritt | erfüllt | „Heute tun“, Datum der Nachkontrolle, Fahrplan je Stelle |
| A15 Verlauf, Vergleich, Erinnerung | erfüllt (laut Code) | Fotoverlauf, Vorher/Jetzt, Kurve, Erinnerung |
| A16 Mehr als ChatGPT | erfüllt | Regeln, Ursachen-Check, Taupunkt und Lüftungsplan rechnet das Gerät; Mängelanzeige wird in der App gebaut (`CauseCheckView.swift`, `LetterView`) |
| A17 Datenschutz-Satz, Export frei | erfüllt | Begrüßung: Foto wird nur zur Einschätzung gesendet, Stellen bleiben auf dem iPhone; Startseite korrigiert; Mängelanzeige als PDF frei |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm. Datenschutzseite nennt den Dienst (`docs/wandklar/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Zwei Fragen (Miete oder Eigentum, empfindliche Personen), beide steuern Regeln und Hinweise |
| A19 ⛔ Technik sauber | nicht prüfbar (0) | Keine Bildschirmfotos, kein Stufe-1-Bericht. DE und EN sind als Dateien vorhanden |
| A20 ⛔ Eigenständig, Schutz | erfüllt | Eigene Zeile in `docs/VARIANTEN.md`, Abgrenzung zu Handfest in `APP.md`, Gesundheits-Hinweis eingeschaltet, keine Bewertung von Menschen |

### Teil B (B6) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B6.1 Foto, deutsches Fachwissen und fertiges Schriftstück | erfüllt | Foto, Regeln nach Umweltbundesamt, Mängelanzeige |
| B6.2 Regeln aus geprüften Tabellen mit Stand und „bitte selbst prüfen“ | erfüllt | Regeln mit Quelle und Stand; Frist der Mängelanzeige als „üblicher Vorschlag“ markiert |
| B6.3 Fristen und Werte auf dem Gerät rechnen | erfüllt | Grenze, Dringlichkeit, Frist der Mängelanzeige, Taupunkt: alles auf dem Gerät |
| B6.4 Tägliche Gratis-Auswertungen statt harter Schranke | erfüllt | Nachkontrollen einer gespeicherten Stelle sind immer frei, auch ohne Abo und nach verbrauchten Gratis-Befunden (`isFreeOfCharge`, Kern-Runde 1). Neue Stellen: 3 Gratis-Befunde |

## 7. Nächste Runde: die wirksamsten Änderungen

In der App:
1. Bildschirmfotos (kommen mit dem nächsten Bau) und Rundgang ansehen; erst dann ist A19 zu bewerten.
2. Testfotos (Stufe 2) mit Fallen: Salzausblühung, Schatten, Ruß, alter Wasserfleck, echter Schimmel. Prüfen, ob `alternatives` und die Stufe stimmen (A12, F1).
3. Fläche als Spanne statt einer Zahl, Art und Fläche berichtigen lassen (A7, A11).
4. Täglich eine Gratis-Einschätzung prüfen, sobald der Kern Nachkontrollen freigeben kann (B6.4).

Wunsch an den Kern (gemeldet):
5. Nachkontrollen trotz verbrauchter Gratis-Befunde erlauben; Vorher-Foto halb durchsichtig in der Kamera. Weiter offen: Zustimmung vor dem ersten Foto, Abbuchungstag als Datum, „so kündigst du“, Preis früh, Jahreszeile ohne Wochenpreis (A2, A3, A4, A6, A21).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 72,3 | Erste Messung, nur am Code, noch nichts geändert |
| 1 | 2026-11-28 | 83,7 | „Das könnte es auch sein“, Ursachen grob gestuft, keine Schimmelart, Mängelanzeige als PDF mit allen Fotos, Nachkontrollen zählen nicht, ehrlicher Datenschutz-Satz, Stand der Regeln, kein Wochenabo |
| 2 | 2026-11-28 | nicht nach 3.0 bewertet | Keine Entwarnung bei geschätzter Fläche nahe 0,5 m², Größe selbst nachmessen, Mehrzahl und kürzerer Datenschutz-Satz nach Bildschirmfoto, Messlatte-3.0-Abschnitte. Bau und Tests grün am Stand `191341c` (CI-Lauf 46178424965), erste Bildschirmfotos |
| 3 | 2026-11-29 | – | Nach Claude-Urteil 1 (Abschnitt E): Herkunft der Fläche je Foto („etwa … aus dem Foto geschätzt“ oder „selbst gemessen“, auch im PDF), Entwicklung nur bei gleicher Herkunft, sonst „Nicht vergleichbar“ (Unit-Test, Nr. 37), Dringlichkeit als eine Zeile mit Begründung und einem Satz zur Entwicklung statt Dreier-Leiste, Start mit fälligen Fotos direkt unter der Überschrift, Zahlen klein in einer Zeile, Raum klein und Stelle zweizeilig, „Bringt Lüften jetzt etwas?“ als erste Karte, Befund-Kopf mit Ergebnis in der Überschrift („Wahrscheinlich Schimmel“) und Bildgüte klein, Vergleich alt und neu mit Schieber, letztes Foto halb durchscheinend in der Kamera (Kern-Baustein), PDF-Vorschau, „Noch kein Vergleich“, Beispielfotos im Wochenabstand, neue Bildschirmfotos (Vergleich, Ursachen-Fragen, Schritte mit Schutz, Mängelanzeige als PDF). Gemeinfreie Beispielfotos (Wand, Fliesenfuge) vom Test-Strang in Beispieldaten, Befund und Vergleich (Resources/DemoPhotos/LIZENZEN.md). Offen: Messgerät fotografieren (wartet auf KI-Läufe), erledigte Flur-Stelle noch gezeichnet. |
| 3b | 2026-11-29 | 70,1 (Prüfer, vor 3b) | Prüfer und Claude: „Schimmel“ nie als Tatsache (Befund „Verdacht auf Schimmel“, Stelle, Liste, PDF, Brief mit Betreff „Verdacht auf Schimmel“ und festem Vorbehalt „kein Gutachten“, Test), Fläche aus Fotos ohne Maßstab nur als Größenklasse in Worten („etwa DIN-A4-groß“), Zahl in cm² und Kurve nur bei selbst gemessenen Werten, Tipp „Zollstock oder Münze dazulegen“, Entwicklung aus Fotos nur bei Wechsel der Größenklasse, keine Prozent ohne Messung (Test), „Wird kleiner“ nicht mehr neben „Bald handeln“ (steht im Satz zur Dringlichkeit), Vergleichs-Schieber füllt die Fläche, KI-Anweisung: Verdacht statt Tatsache, keine cm im Mängeltext, Abfang-Test Datenblatt (A17). |
| 3c | 2026-11-29 | 74,5 (Prüfer, vor 3c) | Nach Prüfer-Punkten 2 und 3: Beispielverläufe bleiben in ihrer Größenklasse (gleiche Fotos im Schlafzimmer, Bad „Etwa gleich groß“), damit kein Verlauf erfunden wirkt; „Wird kleiner“ grau statt grün (kleiner heißt nicht erledigt, nur „Verschwunden“ grün). Offen: Genauigkeit (wartet auf Guthaben). |
| 3d | 2026-11-29 | 75,8 (Prüfer, vor 3d) | Bad-Beispiel: das neuere Foto zeigt mehr Belag, daher eine Größenklasse höher und „Wird größer“ statt „Etwa gleich groß“; Kopfleiste der Stelle mit festem Hintergrund (kein Durchschimmern beim Rollen). |
| 3e | 2026-11-29 | 77,0 (Prüfer, vor 3e) | Fragebogen-Einstieg ehrlich („was es sein könnte“, „mögliche Ursache, grobe Größe“), Profil mit „Deine Stellen“ (offen, erledigt, Fotos, nur auf diesem iPhone) und „Was Wandklar nicht kann“ (Verdacht statt Befund, grobe Größe, kein Arzt-Ersatz), neue Fotos von Fragebogen und Profil, Belege in größter Schrift für Start und Stelle. |
| 3f | 2026-11-30 | – | Nach Fotos in größter Schrift: fällige Stellen untereinander statt neben Bild und Knopf, Namen nicht mehr gekürzt, Lüft-Zeiten auf dem Start in zwei Spalten statt einer zu breiten Zeile (Start ragte über den Rand), Überschriften ohne Linie (kein Wortbruch), Status-Schilder dürfen umbrechen. |
