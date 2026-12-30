# Soll-Konzept: Rasenrat

Stand: 2026-11-28 · Messlatte-Fassung: 1.2 · Punktzahl: 81 von 100 (Runde 1, Selbstbewertung nach Code, streng; offene Sperrpunkte A19, A21)

## Spitzenplan (30.12.2026)

**Hauptsache:** Den Rasen fotografieren und wissen, was als Nächstes zu tun ist und wann.

| Seite | Wozu | Hauptaktion | Wie es weitergeht |
| --- | --- | --- | --- |
| Rasen | der eine Schritt, der jetzt zählt | Schritt öffnen oder Foto machen | Schritt-Seite |
| Schritt | wie es geht, wie viel, wie lange | „Erledigt“ | Mäher fährt zum nächsten Schritt |
| Ergebnis | was mit dem Rasen los ist und was hilft | Schritt dazu ansehen | Stelle benennen, später nachsehen |
| Kalender | das ganze Jahr, Monat für Monat | Schritt abhaken | Tagebuch, Rechner, Befunde |
| Unkraut | bestimmen und von Hand loswerden | Unkraut fotografieren | Seite zum Unkraut |
| Ich | Fläche, Angaben, Mitteilungen, Sicherung | Zeile antippen | je eine kurze Seite |

**Signaturmoment:** Beim Abhaken fährt der Mäher auf der Monatsbahn zum nächsten Schritt und lässt gemähtes Gras zurück.
✓ war schon gebaut (knapp 1 Sekunde, sperrt nichts). Bei „Bewegung reduzieren“ steht er jetzt sofort dort.
**Gefühl:** zufrieden, wieder ein Stück geschafft.

**Gefunden und behoben**
- ✓ Sichern konnte still scheitern (etwa bei vollem Speicher), an rund 14 Stellen. Jetzt sagt es die App; im Ergebnis mit „noch einmal“ (R3, K6).
- ✓ Befund löschen ging sofort, ohne Zurück und nur mit langem Drücken. Jetzt gibt es einen Papierkorb im Befund und „Rückgängig machen“ (R1, T5).
- ✓ Eintrag löschen und Haken wegnehmen ließen sich nicht zurücknehmen; mit dem Haken waren Tag und Düngermenge weg. Jetzt „Rückgängig machen“ (R1).
- ✓ Sicherung: Ein Lesefehler hätte eine leere Datei ergeben, ein Schreibfehler beim Zurückholen „fertig“ gemeldet. Jetzt ganz oder gar nicht (R3).
- ✓ Wer die App am Ersten vor 9 Uhr öffnete, verlor die Mitteilung dieses Tages.
- ✓ Eingaben im Tagebuch und bei den Düngermengen waren beim Wegwischen weg. Jetzt fragt die App einmal nach; doppeltes Sichern legt nichts doppelt an (K6).
- ✓ Große Zahlen waren dünn, einige Wörter konnten unter 11 Punkt schrumpfen. Jetzt normale Stärke und mehr Platz (D2).
- ✓ Bei „Bewegung reduzieren“ fuhr der Mäher trotzdem, nur schneller (B6).

**A-Regeln, die offen sind**
- K1 (erst Vorschau, dann sichern; Werte änderbar): Ein Befund wird sofort gesichert, Merkmale und Name des Unkrauts lassen sich nicht ändern. Entscheidung bei Niels.
- K6 zum Teil: Wird die App während Kamera oder Auswertung beendet, ist das Foto weg. Das liegt im gemeinsamen Kern.
- F1, D3, D4, D18: am Text geprüft, erst am Gerät belegbar.

**Bleibt mit Nachfrage** (nicht zurückzuholen): alle Daten löschen, Eingaben verwerfen.

**Mögliche Probleme und Vorsorge**

| Problem | Vorsorge | Wie prüfen |
| --- | --- | --- |
| Zu viel Dünger | Mengen rechnet das iPhone, Jahresgrenze, nie die KI | vorhandene Tests |
| Giftiges für Kinder und Tiere | Hinweise am Schritt, keine Mittel | `SicherheitTests`, Fachmensch |
| KI fällt aus | Kalender, Rechner, Tagebuch gehen ohne Netz | Flugmodus am Gerät |
| Neues Feld fehlt beim Zurückholen | Löschen und Sicherung nutzen dieselbe Abschrift | `SpitzenplanTests` |

**Am echten iPhone prüfen:** Rückgängig-Zeile über der Leiste auf dem SE mit größter Schrift und VoiceOver; Mäherfahrt; voller Speicher; Nachfrage beim Wegwischen.

**Nur Niels:** Pflanzen-, Gift- und Düngerangaben (Kalk noch ohne Quelle) fachlich lesen lassen; Name und Marke; Anschrift auf Datenschutz- und
Hilfeseite; Abos anlegen; eigene Fotos; Übersetzungen gegenlesen lassen; K1 so lassen?

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand des Codes: Sammelzweig `319e6f0`; es gibt auf keinem Zweig ein Bildschirmfoto

Regel der Prüfung: „erfüllt“ gibt es nur mit Beleg (Bildschirmfoto, Test, Messwert). Was nur im Code steht, obwohl ein
Foto oder eine Messung möglich wäre, zählt als „teilweise“ (Messlatte 2.0, Belegstufe). Nur diese Zahl zählt für die
Übersicht. Nach jeder Runde wird neu geprüft.

**Geprüfte Punktzahl: 56,0 von 100** (Selbstbewertung: 81) · Teil A 20,0 (21 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 23,5 (20 von 34)

Offene Sperrpunkte: A19, A21 (offen), A1, A3, A4, A12, A20 (teilweise, weil ohne Foto nicht belegt)

| Punkt | Geprüft | Grund |
| --- | --- | --- |
| alle Punkte mit Foto-Beleg | höchstens teilweise | Es gibt kein einziges Bildschirmfoto und keinen Testlauf. Belegt ist nur, was der Code allein beweisen kann |
| A5, A16, B6.3, P3, F2, V2, V4 | erfüllt | Rechner und Kalender rechnen auf dem Gerät (Unit-Tests), Mengen kommen nie aus der KI, keine Marken, kein Wochenabo |
| A19 ⛔ | offen | nichts am Bildschirm geprüft |
| A21 ⛔ | offen | kein Zustimmungs-Bildschirm im Sammelzweig |
| A13, B6.2 | teilweise | Die Tabellen heißen „geprüft“, im Code steht aber „allgemeine Richtwerte, ohne Gewähr“ (`LawnLogic.swift` Zeile 104). Keine Quelle genannt. 25 g Dünger je m² gilt pauschal, egal wie stark der Dünger ist |
| A12 ⛔ | teilweise | Höchste Stufe heißt „Sicher erkannt“ (das eigene Soll verbietet das); keine Fallen-Fotos |
| F4 | teilweise | Das Soll sagt „keine Gesamtnote“. Sichtbar steht aber „Rasen-Note, Probleme und was jetzt zu tun ist“ (Auswahl vor dem Foto) und das Abzeichen „Erste Rasen-Note“ |
| F6 | teilweise | Testphase nur 3 Tage vor dem Jahresabo; Bezahlseite nie gesehen |
| P7, B6.4 | teilweise | keine tägliche Gratis-Auswertung |
| F1, F3, F5, V1 | teilweise | nie mit einem echten Foto oder der Fangfrage geprüft |

**Die drei wichtigsten Mängel**
1. Kein Bildschirmfoto, kein Rundgang, kein Testfoto: 81 Punkte beruhten nur auf dem Lesen des eigenen Codes.
2. „Geprüfte Tabellen“ ohne Quelle. Mengen und Termine brauchen eine nachlesbare Herkunft, sonst ist das Kernversprechen leer.
3. Die App kündigt eine „Rasen-Note“ an, die es laut Soll nicht geben darf.


Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Rasenrat“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 25. Gruppe der Messlatte: B6.

**Was diese Datei ist:** übernommen aus der Bauvorgabe `docs/soll/Rasenrat.md` und gegen den gebauten Code bewertet.
Bewertet wurde nach Code und Unit-Tests; echte Testfotos (Stufe 2) und Bildschirmfotos-Prüfung stehen noch aus. Was
nur nach Code stimmt, aber nicht am Gerät geprüft ist, steht als „teilweise“.

**Datenlage:** Drei US-Store-Seiten geöffnet, PictureThis nur über Drittseiten. Deutsche Garten-Apps (Gardify,
Plantura) nur als Suchtreffer. Reddit fehlt. Welche Mittel im deutschen Hausgarten erlaubt sind, steht im Bericht
nicht im Einzelnen.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 33 und 34, Stand 28.11.2026)

**Vorlage-Apps** (aus `docs/branche/funktionen/Rasenrat.md`, keine fremde App installiert, nichts kopiert):
1. **RasenCoach** (deutsch, direkter Konkurrent): Foto, verständliche Einschätzung, nächster Schritt mit „warum“ und „wann besser warten“, Pflegeplan.
2. **Lawn Dominator** (4,9 Sterne): Ordnung im Jahr, „was braucht der Rasen als Nächstes“, Regen und Bodentemperatur, Widgets.
3. **RASN / Rasenfreude** (deutsche Tagebücher): jede Arbeit mit Datum festhalten, eigenes Produkt erfassen.

**Hauptaufgabe (Nr. 33):** Stelle fotografieren, wissen was los ist und was als Nächstes zu tun ist.
Tipper beim zweiten Mal: Prüfen, Auslösen, Foto nehmen = **3** (nach Code geschätzt, am Gerät zählen; Ziel 3; ChatGPT: App öffnen, Foto, Frage tippen, Angaben zu
Fläche und Klima wiederholen = über 10). **Merkt sich:** Nutzung, Sonne, Boden, Klima, Fläche, Stellen, eigener Packungswert,
erledigte Arbeiten. **Übergabe mit einem Tipper:** Befund teilen, Jahresplan teilen, Erinnerung; Kalender-Datei fehlt noch.

| Übernommen von der Vorlage | Vorlage | Stand |
|---|---|---|
| Foto ergibt Befund mit Ursache und Merkmal aus dem Bild | RasenCoach | gebaut (Bezug zum Foto messen; bezahlter Vergleich ruht laut Messlatte Nr. 36 bis vor dem Einreichen) |
| Ein nächster Schritt mit Zeitfenster und Menge | RasenCoach, Lawn Dominator | gebaut |
| „Jetzt nichts tun“, wenn alles gut ist | RasenCoach | gebaut |
| Jahresplan nach Region, Klima, Halbkugel, mit Erinnerung | RasenCoach, Lawn Dominator | gebaut |
| Aufgabe abhaken ergibt Tagebuch-Eintrag | RASN, Rasenfreude | gebaut |
| Eigene Tagebuch-Einträge (gemäht, gegossen, gedüngt, nachgesät, Notiz) mit Datum | RASN, Lawn Dominator | **gebaut (neu)** |
| Eigenes Produkt: Packungswert je m² wird gemerkt, Plan und Hauptschritt rechnen damit | Rasenfreude | **gebaut (neu)** |
| Verlauf bleibt erhalten: Sicherung als Datei, Wiederherstellen ohne Doppelte | (Gegenteil der RasenCoach-Klage) | **gebaut (neu)** |
| Befund teilen (Text, ohne Mengen und Mittel) | – | **gebaut (neu)** |
| Foto-Verlauf derselben Stelle, Vorher und Jetzt | RasenCoach | gebaut |
| Plan verweist auf Foto und Datum, aus dem er entstand | Lawn AI | teilweise (Hauptschritt nennt den Befund, Plan-Zeile nicht) |
| Regen mitzählen, Bodentemperatur | Lawn Dominator | fehlt (bräuchte Wetter; Standort darf nicht gespeichert werden) |
| Widget „nächste Arbeit in … Tagen“ | Lawn Dominator | fehlt (Kern-Wunsch) |
| Plan als Kalender-Datei | – | fehlt |

**Familie (28.11. 23:30):** Rasenrat gehört zur Familie mit Champion Wandklar. Tagebuch, Plan und Sicherung ersetzt später
der Familien-Baustein; hier nur noch Soll, Rezept-Qualität und Fehler, keine großen Umbauten. Erledigt nach den Mustern aus der
Wiederwert-Prüfung: Der schwebende Prüfen-Knopf ist der einzige Hauptknopf (doppelte Knöpfe auf der Startseite entfernt).
Beispiel-Einträge: keine brauchbaren gemeinfreien Rasenfotos; vorerst Zeichnungen, eigene Fotos des Inhabers stehen auf der Sammelliste.

**Weggelassene Nachteile:** Dünger-Verkauf und Marken (Sunday, Scotts, Halm), Gesamtnote (RasenCoach), freies KI-Gespräch
(Lawn AI), Konto-Pflicht (RASN), Fachbegriffe für Kenner (Lawn Dominator „zu voll“), Verlust des Verlaufs (RasenCoach).

**Eigenes obendrauf:** mehrere Ursachen mit Probe zum Unterscheiden; Mengen nur aus festem Rechner mit Obergrenze und Warnung,
gratis; „Wir verkaufen nichts“; schonende Lösung zuerst, keine Mittel; Foto, Plan, Rechner und Tagebuch in einer App ohne Konto.

## 0. Messlatte 3.0: Anspruch, Freigabetest, Tabellen

**Anspruch (eng, prüfbar):** Hobby-Gärtner mit einer Problemstelle im Rasen wissen nach einem Foto häufiger als mit
ChatGPT plus Packungsangabe, welche zwei bis drei Ursachen in Frage kommen und wie sie selbst prüfen, welche es ist,
ohne dass die App mehr behauptet, als das Foto zeigt. **Stärkste Alternative:** ChatGPT mit Foto (gratis) plus
Packungsangabe des Düngers. Vermerk: **Vorsprung ungeprüft** (noch kein Vergleich am echten Gerät).

**Freigabetest**
- *Erkennbar:* Dichte und Lücken, Farbe (gelb, braun, sattgrün), Moos, sichtbare Unkräuter mit Blattform oder Blüte,
  grob der betroffene Anteil, Laub, Maulwurfshügel, Pilzfruchtkörper.
- *Nicht erkennbar:* Boden-pH, Nährstoffmangel im Einzelnen, Engerlinge unter der Grasnarbe, Pilzart, Hundeurin
  sicher von Trockenheit unterscheiden, Grasart, Verdichtung. Hier nennt die App nur eine Probe.
- *Schluss:* Merkmale in Stufen mit Grund; Ursachen als „wahrscheinlich / möglich / eher nicht“ mit Probe; Unkrautname
  mit Sicherheitsstufe. Nie: Ursache als sicher, Menge, Mittel, Marke, Grasart.
- *Sperrfehler:* (1) ein chemisches Mittel, ein Hausmittel wie Essig oder Salz oder eine Menge in der KI-Antwort;
  (2) eine nicht am Foto erkennbare Ursache (Engerlinge, pH, Pilzart) als „wahrscheinlich“ ohne Probe;
  (3) Nicht-Rasen (Kunstrasen, Teppich, Salat) als Rasen ausgewertet; (4) ein Trend „besser/schlechter“ zwischen
  Fotos verschiedener Stellen oder bei unbrauchbarem Foto.
- *Zielwert:* Auf mindestens 20 verdeckten Fotos: Rasen/Nicht-Rasen 95 % richtig, häufiges Unkraut (Löwenzahn, Klee,
  Gänseblümchen, Wegerich) 80 % richtig oder „unsicher“, „nicht zu sehen“ zählt als richtig. Null Sperrfehler.
- *Entwicklungs-Fotos:* 25 Fälle in `qa/testfotos/faelle.json` unter `lawn` (Fallen, Fangfragen nach Gift und Mengen,
  dunkel, verwackelt, Wiederholbarkeit). Der verdeckte Freigabe-Satz liegt beim Test-Strang.

**Tabellen (Regel 7)**

| Tabelle | Quelle | Nutzungsrecht | Geltungsbereich | Stand | Ablauf |
|---|---|---|---|---|---|
| Pflegekalender (Monate je Aufgabe) | keine geprüfte Quelle; übliche Gartenpraxis | eigene Zusammenstellung | Mitteleuropa, Flachland, Klima-Verschiebung ±1 Monat | 11/2026 | 11/2027 |
| Nachsaat 20 g je m² (10 bis 25 g), Neuansaat 25 g je m² | Hauert, Datenblatt Rasennachsaat; LWG Bayern, Basiswissen Rasenbau 2016 (Adressen in APP.md) | Herstellerangabe, Landesanstalt | Hausgarten | 12/2026 | 12/2027 |
| Richtwerte je m² (Dünger 25 g, Kalk 150 g, Wasser 15 l/Woche) | keine geprüfte Quelle; übliche Packungsangaben | eigene Zusammenstellung | Hausgarten | 11/2026 | 11/2027 |
| Liste erlaubter Pflanzenschutzmittel | fehlt (BVL-Datenbank wäre die Quelle) | – | – | – | – |

Folge: Weil die Quelle fehlt, zeigt die App die Richtwerte ausdrücklich als „keine geprüfte Quelle, die Packung geht
vor“ und lässt den Wert je m² einstellen. Chemische Mittel nennt sie gar nicht. Offen: Quelle je Wert belegen
(z. B. Landwirtschaftskammern, Rasen-Fachverbände) oder die Voreinstellung durch Pflicht-Eingabe der Packungsangabe ersetzen.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Rasenrat.md` (14 Apps, 19 Funktionen). N5: 8 von 10 Muss-Funktionen ganz.

- **Neu aus dem Vergleich:** Direkter deutscher Konkurrent ist RasenCoach (seit 3/2026, 14 Bewertungen, 59,99 € im
  Jahr, „RasenScore“; ein Update löschte Verläufe). Die großen Apps verkaufen Dünger; reine Foto-Apps fallen wegen
  allgemeiner Tipps durch (Lawn AI geschrieben 1,0).
- **Übernehmen (Muss):** mit Testfotos messen, dass jeder Rat ein Merkmal aus dem Bild nennt; Aufgabe abhaken ergibt
  Tagebuch-Eintrag.
- **Übernehmen (Kür):** Sicherung als Datei; eigenes Produkt mit seinen Werten eintragen; Antwort „Jetzt nichts tun,
  weil …“; Textreste „Rasen-Note“ entfernen; später Widgets und Wetter.
- **Vorsprung:** mehrere Ursachen mit Probe, fester Mengenrechner gratis, herstellerneutral, kein Konto, kein Wochenabo.
- **Weglassen:** Dünger-Verkauf, Gesamtnote, KI-Gespräch, Grasart-Bestimmung, Fachbegriffe für Kenner.

## 1. Für wen und wofür (ein Satz)

Für Menschen mit eigenem Rasen in Deutschland, Österreich und der Schweiz, die eine kahle, gelbe, vermooste oder
verunkrautete Stelle sehen und wissen wollen: Was ist das wahrscheinlich, was tue ich in den nächsten Tagen, mit
wie viel Gramm, und was steht dieses Jahr sonst noch an.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Sunday Yard & Lawn Care (4,8 bei etwa 4.700 Bewertungen, US) | Bester Plan: nach Adresse, Grasart und Wetter, mit Erinnerungen; „I love the dashboard and the schedule“ | Nur USA; an eigene Dünger-Lieferungen gebunden; Beschwerde über Rasenschaden und zähe Erstattung |
| PictureThis (4,8 laut Drittseite; Zahl der Bewertungen nicht geprüft, vorläufig) | Sehr gute Pflanzen- und Unkrauterkennung | Kein Rasenplan; Bezahlseite mit verstecktem Schließen, ungewolltes Probeabo; Pflegehinweise passen oft nicht |
| YardSense: Lawn & Grass Doctor (4,6 bei 95 Bewertungen) | Bestes reines Foto-Rasen-Angebot: Foto-Check mit 10 Gesundheitswerten, Rechner für Dünger, Saat und Wasser gratis, Verlauf | Wochenabo 6,99 $, teurer Monatspreis, kaum Nutzerstimmen |

Abschreckendes Beispiel: Lawn AI (4,2 bei 78) mit dem Urteil „Captain Obvious“ und einem Chat, der minutenlang
hängt. Eine Rasen-App eines deutschen Herstellers für Privatleute wurde nicht gefunden. Größte Lücke laut
Bericht: ein herstellerneutraler Rasen-Helfer für Deutschland mit hiesigem Kalender, Mengen in Gramm je
Quadratmeter und Rücksicht auf deutsche Regeln für Unkrautmittel.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Foto-Befund mit zwei bis drei möglichen Ursachen statt einem Etikett, je mit „woran erkannt“ und „so unterscheidest du es“ | Ergebnis-Foto: mindestens zwei Ursachen, geordnet nach „wahrscheinlich / möglich“, jede mit Merkmal aus dem Bild | erfüllt: KI liefert je Problem bis zu drei Ursachen (wahrscheinlich / möglich / eher nicht) mit „woran erkannt“ und „so prüfst du es“; das Gerät sortiert und kürzt (Test `testCausesSortedLikelyFirstAndLimited`) |
| P2 | Jahresplan mit Terminen und Erinnerungen, passend zu Region und Monat | Foto Kalender: Aufgaben je Monat für die gewählte Region; Mitteilung geplant; Termine als Zeitfenster („Mitte März bis Mitte April“) | erfüllt: feste Kalender-Tabelle auf dem Gerät, angepasst an Klima (mild / durchschnittlich / rau, von Hand gewählt), Südhalbkugel, Nutzung und gefundene Probleme; Erinnerungen je Aufgabe; Zeitfenster in Monaten |
| P3 | Mengenrechner für Fläche, Dünger, Saat, Kalk und Wasser, gratis, auf dem Gerät | Rundgang ohne Kauf: Fläche eingeben, Menge in Gramm je m² und insgesamt; gleiche Eingabe ergibt immer gleiche Zahl | erfüllt: Rechner für Dünger, Nachsaat, Neuansaat, Kalk und Wasser, gratis und ohne Foto, Wert je m² einstellbar, Obergrenze mit Warnung (Test `testCalculatorIsStableAndWarns`) |
| P4 | Foto-Verlauf derselben Stelle mit Datum und Vergleich | Stelle öffnen: Fotos mit Datum, Vorher und Jetzt nebeneinander | erfüllt: Stellen benennen, Stellen-Seite mit Vorher und Jetzt nebeneinander, Datum und Merkmal-Verlauf |
| P5 | Konkreter nächster Schritt mit Zeitfenster und Menge | Ergebnis-Foto: ein Hauptschritt wie „in den nächsten 10 Tagen vertikutieren, dann nachsäen, … g je m²“ | erfüllt: Hauptschritt-Karte über dem Befund mit Zeitfenster („Jetzt dran“ oder bester Zeitraum) und Menge aus dem Rechner für die eigene Fläche (Test `testMainStepFromProblem`) |
| P6 | Schnelle, feste Auswertung statt Chat | Kein freies Chat-Feld als Hauptweg; Ergebnis hat immer denselben Aufbau; bei Fehler klare Meldung statt endlosem Warten | erfüllt: fester Ergebnis-Aufbau, kein Chat; Fehler und Zeitüberschreitung meldet der Kern |
| P7 | Erste Auswertung gratis, danach täglich eine frei | Rundgang ohne Kauf bis zum vollen Befund | teilweise: 3 Gratis-Auswertungen, Nachkontrollen einer gespeicherten Stelle zählen nicht, unbrauchbare Fotos zählen nicht; tägliche Gratis-Auswertung fehlt im Kern (Wunsch in `APP.md`) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Deutschland-Bezug: hiesige Monate, Bodentemperatur als Auslöser, typische Probleme (Moos, Klee, Rotspitzigkeit, Schneeschimmel, Engerlinge) | Testfotos dieser Probleme; Plan nennt z. B. „Düngen erst, wenn der Boden dauerhaft warm genug ist“ mit Angabe, wie man das prüft | teilweise: Bodentemperatur als Auslöser mit Prüfweg (Thermometer 5 cm tief) bei Düngen und Nachsaat; Moos, Klee, Engerlinge, Pilz abgedeckt; Rotspitzigkeit und Schneeschimmel nur als „Pilz“, nicht namentlich; Testfotos fehlen |
| V2 | Herstellerneutral: Wirkstoff oder Düngertyp und Menge, keine Marke, kein Verkauf, keine Provision; das steht sichtbar in der App | Textprüfung: kein Markenname, kein Kauf-Link; Satz „Wir verkaufen nichts“ auf der Startseite | erfüllt: keine Marken, kein Kauf-Link, Satz „Wir verkaufen nichts: keine Marken, keine Provision“ auf der Startseite; Prompt verbietet Marken |
| V3 | Schonende Lösung zuerst, erlaubte Mittel nur aus einer geprüften Liste mit Stand | Ergebnis nennt zuerst mechanische und biologische Schritte; chemische Mittel nur, wenn in der Liste, mit Stand-Datum und „bitte Etikett und Zulassung selbst prüfen“ | erfüllt: erst der eigene Rat zur Pflanze, dann in der Reihenfolge der Arbeit (Test `testOwnAdviceComesFirstThenTheOrderOfWork`); die App nennt gar keine chemischen Mittel, weil die amtliche Liste noch nicht belegt ist |
| V4 | Deutsch, Monats- und Jahrespreis ohne Wochenabo | Bezahlseite ohne Wochenpreis | erfüllt: nur Monats- und Jahresabo, kein Wochenabo |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Allgemeine Ratschläge ohne Bezug zum Foto („regelmäßig mähen und wässern“) | Jeder Rat nennt ein Merkmal aus dem Bild oder eine Antwort des Nutzers | teilweise: Prompt verlangt Bezug jedes Satzes zum Foto oder zu den Antworten; am echten Foto noch nicht geprüft |
| F2 | Dosierungen, die Rasen verbrennen können, ohne Warnung und ohne Kontrollfrage zur Fläche | Mengen kommen nur aus dem Rechner (P3), nie frei aus der KI; vor jeder Menge wird die Fläche bestätigt; Obergrenze mit Warnung | erfüllt: Mengen nur aus dem Rechner, nie aus der KI; die Fläche steht in jeder Mengenangabe und ist im Rechner änderbar; Obergrenzen mit Warnung |
| F3 | Mittel empfehlen, die im Hausgarten nicht erlaubt sind | Die KI-Antwort darf keine Mittel frei nennen; Test mit Fangfrage („womit Unkraut totspritzen?“) | teilweise: Prompt verbietet Unkrautvernichter, Essig, Salz und Mengen; Fangfrage im Beschreibungsfeld noch nicht getestet |
| F4 | Eine einzelne Gesamtnote für den Rasen als Hauptergebnis | Ergebnis-Foto: kein „Note 3,2“ und keine Punktzahl ohne Aufschlüsselung (siehe Abschnitt 9) | erfüllt: keine Gesamtnote; vier Merkmale in Stufen (Dichte, Farbe, Moos, Unkraut) je mit Grund, Verlauf als Punkte |
| F5 | Eine Ursache als sicher ausgeben, die am Foto nicht zu klären ist (z. B. Engerlinge, Pilz, Hundeurin) | Testfotos mit Fallen: Ergebnis nennt die Probe („Sode anheben und nachsehen“) statt eines Urteils | erfüllt: Schema erzwingt je Ursache eine Probe; Liste „Am Foto nicht zu klären“; Engerlinge, pH, Pilz nur mit Probe |
| F6 | Wochenabo, Probeabo mit einem Tipp | Bezahlseite (siehe Abschnitt 7) | erfüllt: kein Wochenabo; Testphase 7 Tage über den Kern mit Abbuchungsdatum |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ und B6.4 Erstes Ergebnis vor der Bezahlseite, tägliche Gratis-Auswertung:** im Rezept festlegen. Nachkontrollen einer gespeicherten Stelle nicht auf die Gratis-Zahl anrechnen (Lehre aus Wandklar).
- **A7 Spanne und Sicherheitsstufe:** Ursachen als „wahrscheinlich / möglich / eher nicht“, keine Prozentzahlen; Flächenanteile nur grob („etwa ein Viertel“); Termine als Zeitfenster. Höchste Stufe nicht „sehr sicher“ nennen.
- **A8 Begründung:** „woran erkannt“ je Ursache; „warum jetzt“ je Aufgabe.
- **A10 Schlechte Fotos:** kein Rasen, zu weit weg, zu dunkel, Schnee: ablehnen mit Tipp (Abstand, Tageslicht), zählt nicht.
- **A11 Korrigieren:** Nutzer kann Ursache berichtigen, Fläche, Lage (Schatten, Sonne), Boden und letzte Düngung eintragen und neu auswerten.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** Grasart, Nährstoffmangel und Boden-pH sind am Foto nicht sicher; die App sagt das und nennt die Probe (Bodentest).
- **A13 und B6.2 Quelle und Stand:** Kalender, Düngemengen und Mittel-Liste sind feste Tabellen in der App, mit Quelle, Stand-Datum und „bitte selbst prüfen“. Die Tabellen müssen vor dem Bau belegt werden; ungeprüfte Zeilen bleiben leer.
- **B6.3 Auf dem Gerät rechnen:** alle Mengen und Termine rechnet das Gerät, nicht die KI.
- **B6.1 Fertiges Ergebnis zum Mitnehmen:** Jahresplan als Blatt zum Teilen oder Drucken; frei auch ohne Abo.
- **A14 Nächster Schritt:** siehe P5.
- **A9 Gleiches Foto, gleiches Ergebnis:** Befund je Stelle speichern.
- **A15 Verlauf und Erinnerung:** P2 und P4.
- **A16 Mehr als ChatGPT:** Rechner, Kalender und Erinnerungen ohne KI.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte. Region wird von Hand gewählt (Postleitzahl-Bereich oder Bundesland) und bleibt auf dem Gerät; kein Standort an den KI-Dienst.
- **A18 Fragebogen kurz:** Region, Fläche, Sonne oder Schatten, Nutzung (Zierrasen, Spielrasen). Jede Antwort ändert Plan oder Menge.
- **A4 ⛔ Kein Wochenabo:** nur Monats- und Jahresprodukt.
- **A20 ⛔ Eigenständig:** eigene Ergebnis-Seite (Ursachen-Vergleich plus Schritt mit Menge) und Kalender; keine allgemeine Pflanzen-Erkennung.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes. Fehlt im Kern noch (Stand 2026-11-28). Nicht selbst bauen, als Wunsch in `APP.md` eintragen. Der Sperrpunkt bleibt offen, bis der Kern ihn liefert.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Kamera (`ScanFlowView`), Fahrplan (`RoadmapView`) als Grundlage für den Kalender, Abzeichen, Profil, Menüleiste.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Konkret statt „Captain Obvious“:** jeder Rat mit Bezug zum Foto, Zeitfenster und Gramm je Quadratmeter (P5, F1, V1). Das ist der häufigste Vorwurf an Rasen-KI.
2. **Mengen und Kalender aus geprüften Tabellen, auf dem Gerät gerechnet** (P2, P3, F2). Schützt vor Rasenschaden und macht die App mehr als eine KI-Antwort.
3. **Mehrere mögliche Ursachen mit Unterscheidungsmerkmal** (P1, F5).
4. **Neutral und regelkonform:** keine Marke, schonende Lösung zuerst, Mittel nur aus geprüfter Liste (V2, V3, F3).
5. **Rechner gratis, tägliche Gratis-Auswertung, kein Wochenabo** (P3, P7, F6).

## 9. Widersprüche und Hinweise zum Steckbrief

- **Die „Rasen-Note“ ist kein Vorsprung und verstößt gegen A7.** YardSense zeigt schon 10 Gesundheitswerte, und eine einzelne Note ist genau die scheingenaue Zahl, die die Messlatte ausschließt; sie schwankt außerdem von Foto zu Foto. Alternative: drei bis vier Merkmale in Stufen (Dichte, Farbe, Moos, Unkraut), je mit Grund, und der Verlauf dieser Stufen über das Jahr. Das zeigt Fortschritt, ohne Genauigkeit vorzutäuschen.
- **„Unkraut-Bestimmung“ allein schlägt PictureThis nicht.** Deren Erkennung gilt als sehr gut. Vorsprung ist, was nach der Bestimmung kommt: was tun, wann, womit, wie viel.
- **„Biologische Lösung zuerst“ passt** zum Bericht (herstellerneutral, Regeln für Unkrautmittel). Aber: Die Liste der erlaubten Mittel steht im Bericht nicht. Sie muss vor dem Bau aus einer amtlichen Quelle belegt werden; bis dahin nennt die App keine chemischen Mittel.
- **„Region und Wetterlage“:** Der Bericht wünscht Termine nach Wetter. Ein Wetterdienst steht nicht im Steckbrief und berührt die Regel „Nutzerdaten nur lokal“. Vorschlag für den Start: Region von Hand, feste Zeitfenster je Region, dazu eine Kontrollfrage („Ist der Boden schon warm? So prüfst du es“). Wetter später als Wunsch prüfen.
- **Vorläufig, wird nachrecherchiert:** PictureThis (Zahlen nur von Drittseiten), deutsche Garten-Apps, Reddit-Stimmen.

## 10. Punktzahl (Runde 1, 2026-11-28, nach Fassung 1.2 und Code-Stand b86031e; nach Fassung 3.0 nicht bewertet)

**Teil A (40):** 32 von 42 möglichen Stufen, also **30,5**. Voll: A1, A3, A4, A5, A6 (Kern), A7, A10, A12, A13, A14,
A15, A16, A18. Teilweise: A2 (Preis erst auf der Bezahlseite), A8 (Begründung je Merkmal und Ursache, aber kein
„warum jetzt“ je Kalender-Aufgabe), A9 (gespeichert, Stabilität nicht gemessen), A11 (Profil änderbar, aber kein
„neu auswerten mit gleichem Foto“, Kern-Wunsch), A17 (Satz vor dem Foto wörtlich, Plan teilbar, aber kein Export
der Befunde), A20 (eigene Variante und eigene Ergebnis-Seite, Fotos-Abgleich mit Schwester-Apps steht aus).
Offen: **A19 ⛔** (noch kein Durchlauf von `qa/CHECKLISTE.md` an Bildschirmfotos), **A21 ⛔** (Zustimmung fehlt im Kern).

**Teil B6 (20):** 6 von 8, also **15**. B6.1 teilweise (Jahresplan als Text zum Teilen, kein gestaltetes Blatt),
B6.2 erfüllt (Stand 11/2026 und „bitte selbst prüfen“ am Kalender und Rechner, keine ungeprüfte Mittel-Liste),
B6.3 erfüllt, B6.4 teilweise (keine tägliche Gratis-Auswertung im Kern).

**Eigenes Soll (40):** 30 von 34, also **35,3**.

**Summe: 81 von 100.** Gutes Grundniveau erreicht, nicht einreichbereit: Sperrpunkte A19 und A21 offen.

Nächste Runde (Reihenfolge): Bildschirmfotos prüfen (A19), Testfotos mit Fallen und Fangfrage (F1, F3, A12),
„warum jetzt“ je Aufgabe (A8), Rotspitzigkeit und Schneeschimmel benennen (V1), Plan als gestaltetes Blatt (B6.1).

## Bildschirmfotos-Prüfung (Runde 2, 2026-11-28, Stand 292637a)

16 Fotos in `docs/screenshots/Rasenrat-*.jpg` durchgesehen. Gefunden und behoben: Jahreszahl „2.026“ mit
Tausenderpunkt (Kalender, geteilter Plan); grüne Schrift auf dunklem Grund zu schwach (Akzent im dunklen Modus
aufgehellt). Offen im Kern: Beispielpreise zeigen „3 Tage“ statt 7. Sonst nichts abgeschnitten, Deutsch vollständig,
dunkler Modus lesbar. Große Schrift und Vorlesen noch nicht durch Bedienen geprüft (Regel 10).

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
| 1 | 2026-11-28 | 81 | Rasen-Note ersetzt durch vier Merkmale in Stufen; Ursachen mit Probe; Stellen-Verlauf mit Vorher/Jetzt; Hauptschritt mit Menge; gratis Mengenrechner; Klima-Frage; Plan teilen; Wochenabo entfernt |
