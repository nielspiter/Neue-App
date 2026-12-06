# Soll-Konzept: Fahrtenbuch (Arbeitstitel)

Stand: 2026-12-04 · Messlatte-Fassung: 3.2 · Code-Stand: keiner (nur Vorarbeit, nichts gebaut) · Punktzahl: **nicht bewertet** (es gibt noch nichts zu messen; die erste Selbstnote kommt nach dem ersten Bau) · Vermerk: Vorsprung ungeprüft

Quellen: `/mnt/project-files/konkurrenz-erfassen/apps/04-fahrtenbuch.md` (öffentlich erfasst, ca. 65 %, Bildschirme nur teilweise), `docs/MESSLATTE.md` Fassung 3.2 (Gruppe B6, Nr. 24 bis 38), `docs/SCHLEIFE.md`, Lehren aus `/mnt/project-files/lehren-aus-gainplate.md`, Branchenreport (Lücke Fahrtenbuch DE, Platz 4 von 4 der stärksten Lücken, Europa-Markt grob 8 Mio. €, nur Schätzung).
Steuerfragen: `docs/fahrtenbuch/steuerberater-frage.md`. Wünsche an den Kern: `docs/fahrtenbuch/kern-wuensche.md`.

**Wichtigster Unterschied zu den anderen Apps:** Das Foto ist hier nur ein kleiner Helfer (Tacho lesen). Der Wert liegt im lückenlosen Buch, das auf dem iPhone bleibt. Darum Apple-Regel 4.3 und „Foto-KI-Familie“ besonders prüfen (siehe Abschnitt 6, Vorsprung V4).

## 1. Anspruch (ein enger, prüfbarer Satz)

Selbständige und Angestellte mit Firmenwagen in Deutschland (später Österreich) ordnen jede Fahrt in höchstens zwei Tippern ein, bevor die 7-Tage-Frist abläuft, und bekommen ein PDF, in dem jede Änderung sichtbar bleibt. Alles liegt nur auf dem iPhone, ohne Stecker und ohne Konto.

Stärkste Alternativen: **Driversnote** (Auto-Erkennung, aber Cloud, 14 €/Monat), **Vimcar** (nur mit Stecker, ca. 22 bis 25 € netto/Monat), **Meyer-Solutions „Fahrtenbuch“** (lokal, 9,99 € einmalig, aber altmodisch, Finanzamt-Eignung nicht zugesagt), **Excel/Papierbuch** (kostenlos, vom Finanzamt bei Excel nicht anerkannt) und die **1-%-Regel** (kein Buch nötig). Die letzte ist die wichtigste Konkurrenz: Wir rechnen sie dem Nutzer ehrlich vor (V2).

Was wir **nicht** versprechen: „vom Finanzamt anerkannt“, „GoBD-konform“, „zertifiziert“. Das Finanzamt prüft das Buch, nicht die App; es gibt kein Siegel (Konkurrenz-Erfassung, Abschnitt 4). Zulässige Aussage bis zu einer Prüfung durch eine Fachperson: siehe Steuerberater-Frage, Teil C.

## 2. Bedarfsblatt: Wer zahlt wofür

| Feld | Inhalt |
| --- | --- |
| Wer zahlt | Selbständige/Freiberufler mit Betriebs-Pkw (privat mitgenutzt), Angestellte mit Dienstwagen zur privaten Nutzung, die die 1-%-Regel vermeiden wollen; später Vereine/Ehrenamt (Kilometergeld). |
| Der Moment | Jede Fahrt, mindestens wöchentlich; Jahresabschluss (Dezember bis Mai Steuererklärung); Steuerprüfung. |
| Wie oft | Täglich bis wöchentlich, saisonaler Höhepunkt rund um Jahreswechsel und Steuererklärung. |
| Heutige Alternative und Preis | Driversnote 14 €/Monat bzw. 150 €/Jahr (Store DE); Vimcar ca. 22 bis 25 €/Monat netto je Fahrzeug; Lexware ca. 19,90 €/Monat; KFZ-Fahrtenbuch 4,19 €/Monat bei Jahreszahlung; Meyer 9,99 € einmalig; Driverslog ca. 1,99 €/Monat; Papierbuch ca. 5 bis 10 € (unbelegt). Quelle: Konkurrenz-Erfassung Abschnitt 2 und 3, Stand 4.12.2026. |
| Bezahlmodell | Abo: 7 Tage kostenlos testen, danach Jahres- oder Monatsabo, kein Wochenabo (Messlatte Nr. 23). Einmalkauf wie Meyer als Alternative, Entscheidung beim Inhaber (Fragebogen). |
| Preisvorschlag (Regel „ca. 10 % unter Konkurrenz“) | Vergleich: KFZ-Fahrtenbuch 4,19 €/Monat entspricht ca. 50 €/Jahr; Driversnote 150 €/Jahr; Meyer 9,99 € plus Zusatzkäufe. Vorschlag **Jahr 44,99 €, Monat 5,99 €**. Die Preisstufen prüft der Preis-Strang vor dem Anlegen bei Apple. Kosten je Nutzer: nur Tacho-Foto (wenige Aufrufe im Monat), also sehr niedrig; trotzdem Tagesgrenze wie in GainPlate festlegen (Lehre Kosten). |
| Belegstärke | **mittel**: Zahlungsbereitschaft ist bei Driversnote/Vimcar belegt (hohe Preise, viele Bewertungen, 2.698 DE-Bewertungen bei Driversnote); eine günstige lokale App fehlt. Annahme, noch nicht belegt: genug Nutzer wechseln von Excel/Papier. |
| Zurückgestellt, wenn | die Steuerberater-Prüfung ergibt, dass lokale Speicherung ohne unabhängigen Zeitstempel nicht tragfähig ist **und** keine ehrliche Zusage mehr möglich ist, die den Kauf rechtfertigt (dann nur „Fahrten-Tagebuch“ ohne Steuerversprechen, deutlich kleiner), oder wenn das Auto-Erkennungs-Erlebnis auf dem iPhone nicht verlässlich genug wird (V1 nicht erreichbar). |

## 3. Freigabetest

Das Foto-Rezept ist klein (Tacho). Der größere Teil der Freigabe sind Logik-Tests ohne KI (kostenlos, laufen in der CI).

**Foto-Teil: Tacho-Foto liest Kilometerstand**
- *Erkennbar:* Zahl des Gesamt-Kilometerzählers (Odometer); getrennt der Tageskilometerzähler (Trip); digital und analog; Einheit km/mi; ob die Zahl scharf und unverdeckt ist.
- *Schluss:* Vorschlag für den Gesamt-Kilometerstand. Die Zahl wird **immer** vom Nutzer bestätigt, nie still eingetragen. Nie: Fahrzeug, Kennzeichen oder Besitzer ableiten.
- *Sperrfehler:* (a) Tageskilometer als Gesamtstand vorgeschlagen und ohne Plausibilitätshinweis eingetragen; (b) Ziffer vertauscht und der Wert liegt trotzdem im plausiblen Bereich ohne Bestätigungsschritt; (c) unlesbares Foto liefert eine Zahl statt „nicht lesbar“.
- *Zielwert:* mindestens 20 Fotos, Entwicklung/Freigabe getrennt (Messlatte Fassung 3.0, Nr. 2). Bei lesbaren Fotos Gesamtstand richtig in 9 von 10 Fällen; bei unlesbaren Fotos („nicht beurteilbar“) 100 % Ablehnung statt Raten. Richtige Antworten legt nicht das bauende Modell fest (Foto-Eigner schreibt den echten Stand dazu, Nr. 15). Fallen: Spiegelung, Dunkelheit, Trip vs. Gesamt, Wartungsanzeige, Bordcomputer-Reichweite statt Kilometerstand, Meilen.
- Messen nur nach einer Änderung (Lehre), mindestens dreifach wiederholen, Kosten je Aufruf mitschreiben (Testphase Nr. 36: günstiges Modell).

**Buch-Teil: Regeln auf dem Gerät (Tests ohne KI, Pflicht für Freigabe)**
- Eintragskette: Eine Änderung am gespeicherten Eintrag ohne neue Folgezeile bricht die Prüfsumme und wird beim Öffnen und im Export als **„Kette gebrochen“** angezeigt.
- Nach Ablauf der Frist (Vorschlag 7 Tage) lässt sich der Eintrag nicht mehr stillschweigend ändern; jede Korrektur ist eine sichtbare neue Zeile mit Zeitpunkt und Grund.
- Kilometerstand-Folge: Ende der einen Fahrt passt zum Anfang der nächsten; Lücken werden als Lücke angezeigt, nie geglättet (z. B. „Privatfahrt, nicht erfasst, 132 km“ nur nach Bestätigung).
- Export enthält Protokoll, Prüfsumme und Fassung (Nr. 14: vom Eintrag bis ins PDF prüfen, nicht nur in der Datenhaltung).
- Datenverlust-Test: gefüllter Bestand nach App-Update, nach Gerätewechsel (Sicherung), nach abgelaufenem Abo; Lesen und Export bleiben immer erlaubt (A17).

## 4. Die stärksten Konkurrenten und Alternativen

| App oder Weg | Größte Stärke | Größte Schwäche | Beleg |
| --- | --- | --- | --- |
| Driversnote | Auto-Erkennung per Handy, Posteingang „Alle prüfen“, Edit-Log im PDF, 4,7 Sterne | Cloud (Google), 14 €/Monat, Edit-Log nur im PDF | Konkurrenz-Erfassung 3.1 (öffentlich) |
| Vimcar | Finanzamt-orientiert, 10 Jahre Archiv, Sperre nach 7 Tagen | Stecker nötig, teuer, nachträgliches Erfassen eingeschränkt | 3.2 |
| Meyer-Solutions „Fahrtenbuch“ | lokal, Einmalpreis, Watch, CarPlay, DATEV | altmodisch, Einrichtung unklar, GPS-Kritik, Finanzamt-Eignung nicht zugesagt | 3.3 |
| KFZ-Fahrtenbuch (Krämer IT) | günstig, Finanzamt-Modus | Cloud | 2 |
| Excel / Papier | gratis | Excel gilt nicht als ordnungsgemäß, lückenhaft | 4 |
| 1-%-Regel | kein Aufwand | oft teurer bei wenig Privatfahrten | Steuerrecht |
| MileIQ (nur zum Vergleich der Oberfläche) | Wisch-Einordnung, 117.000 Bewertungen | nur US-Steuer, Englisch, Cloud | 3.4 |

## Vorlagen-Blatt (Messlatte Nr. 34)

Vorlagen: **Driversnote** (Ablauf, Posteingang, Edit-Log), **Meyer-Solutions** (lokal, Orte, Export), **Vimcar** (Fristen-Logik 7 Tage, Kommentarvorlagen). Oberfläche nur als Anschauung: MileIQ (Wisch).

| Aus der Vorlage übernommen (eigene Umsetzung) | Stand |
| --- | --- |
| Posteingang für neu erkannte Fahrten mit „Alle prüfen“ in einem Schritt | fehlt |
| Wisch-Einordnung (geschäftlich/privat/Arbeitsweg/gemischt) | fehlt |
| Gespeicherte Orte (Zuhause, Büro, Kunden) mit Zweck-Vorschlag | fehlt |
| Fahrzeuge anlegen, archivieren, Jahresanfang-/ende-Stand | fehlt |
| Fristen-Erinnerung 7 Tage per lokaler Mitteilung | fehlt |
| Änderungsprotokoll im PDF | fehlt |
| Kommentarvorlagen und Kundenvorschläge | fehlt |
| Bericht PDF + CSV, Teilen per Mail | fehlt |
| Auto-Start/Stopp (Hintergrund), später Watch/Widget | fehlt |

Weggelassene Nachteile: Stecker/Hardware, Konto und Cloud, „Bearbeiten ohne Spur“, Wochenabo, Werbe-Etiketten, versteckte Zahlschranke (Everlance), falsche Zusage „anerkannt“. **Eigene Zusätze:** Tacho-Foto (V3), Vergleichsrechner Fahrtenbuch gegen 1-%-Regel (V2), Frist-Stapel als erster Bildschirm (V1).

## 5. Pflicht (ohne das wirkt die App unfertig)

Beleg-Spalte durchgehend: **fehlt** (nichts gebaut). Die Stand-Spalte füllt der Bau-Strang.

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| P1 ⛔ | Pflichtangaben je Dienstfahrt als Felder: Datum, Start- und Zielort mit Adresse, Kilometerstand vor und nach der Fahrt, Fahrtzweck, besuchter Kunde/Geschäftspartner; Privatfahrt: Datum und Kilometerstände; Umweg mit Route und Grund (BMF-Schreiben 04.04.2018, siehe Steuerberater-Frage) | Rundgang: Fahrt anlegen, jedes Feld vorhanden, Pflichtfelder lassen sich nicht leer speichern | fehlt | – |
| P2 ⛔ | Einträge verändern sich nicht heimlich: Hash-Kette, Änderung nur als sichtbare Korrekturzeile (V1 baut darauf) | Test: Datenbank von Hand ändern, App und Export zeigen „Kette gebrochen“ | fehlt | – |
| P3 ⛔ | Frist von 7 Tagen: Erinnerung, danach nur noch Korrekturzeile mit Grund; abgelaufene Einordnung als „nicht fristgerecht“ gekennzeichnet | Test mit verstelltem Datum | fehlt | – |
| P4 | Lückenlose Kilometerstand-Folge, Lücken sichtbar | Test: Fahrt 2 beginnt nicht bei Ende von Fahrt 1 | fehlt | – |
| P5 | Fahrzeug: Kennzeichen, Stand zum 1.1. und 31.12. | Foto Fahrzeugblatt | fehlt | – |
| P6 | Posteingang mit „Alle prüfen“ | Rundgang | fehlt | – |
| P7 | Orte merken, Kunden vorschlagen, Zweck-Vorschlag aus dem letzten Mal | zweite Fahrt zum selben Ort: 0 Tipper für Ort, 1 für Bestätigung | fehlt | – |
| P8 | Manuelle Fahrt (auch rückwirkend, mit Kennzeichnung „nachgetragen“) | Rundgang | fehlt | – |
| P9 | Export: PDF (mit Protokoll, Prüfsumme, Fassung) und CSV, auch ohne Abo lesbar und exportierbar für schon gespeicherte Fahrten (A17) | Test + Foto PDF | fehlt | – |
| P10 | Sicherung/Wiederherstellen ohne Cloud-Konto: Datei mit Schlüssel (wie GainPlate `Backup.swift`), Hinweis auf 10 Jahre Aufbewahrung | Test: Gerätewechsel | fehlt | – |
| P11 ⛔ | Datenschutz-Satz und Zustimmung: Fahrten und Standort bleiben auf dem iPhone; nur das optionale Tacho-Foto geht zur Auswertung (A17, A21) | Foto vor dem ersten Tacho-Foto; Test fängt jede Anfrage ab (wie `DataSheetTests`) | fehlt | – |
| P12 | Berechtigungs-Erklärung vor „Standort: immer“ (warum, was nie passiert, was ohne geht) | Foto | fehlt | – |
| P13 | Österreich: Kilometergeld-Modus (Kilometerstand, Zweck, Datum), Hinweis dass AT-Regeln abweichen | Foto | fehlt (Phase 2) | – |
| P14 | Bezahlseite ehrlich: Test 7 Tage, Preis, Abbuchungstag, Wiederherstellen, Kündigen im Profil (A3, A4, A6) | Foto | fehlt | – |
| P15 | Deutsch und Englisch, Texte über `T()`, dunkler Modus, große Schrift | `scripts/check_strings.py`, Rundgang | fehlt | – |

## 6. Vorsprung (zwei bis vier Punkte, sichtbar besser)

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| V1 | **Frist-Stapel statt Tagesziel:** erster Bildschirm zeigt offene Fahrten nach verbleibenden Tagen („3 Fahrten, älteste läuft in 2 Tagen ab“). Einordnen mit einem Wisch, Zweck-Vorschlag vorausgewählt (Messlatte Nr. 33: höchstens zwei Tipper je Fahrt beim zweiten Mal; 20 Fahrten in unter 60 Sekunden) | Stoppuhr-Test gegen Driversnote-Posteingang (öffentlich nur beschrieben, am Gerät prüfen) | fehlt | – |
| V2 | **Vergleichsrechner Fahrtenbuch gegen 1-%-Regel**, gerechnet auf dem Gerät aus Listenpreis, geschäftlichen Kilometern und Privatanteil, mit Quelle und Stand der Sätze; ehrliches Ergebnis auch „Fahrtenbuch lohnt nicht“ (wirbt nicht für sich selbst) | Test mit Tabellenwerten; Foto | fehlt | – |
| V3 | **Tacho-Foto statt Tippen:** Kilometerstand vom Foto vorschlagen, Nutzer bestätigt; Plausibilität gegen den letzten Stand (kleiner als zuvor, Sprung über erwarteter Fahrt: Rückfrage) | Freigabetest Abschnitt 3 | fehlt | – |
| V4 | **Änderungsprotokoll sichtbar im Buch selbst und im PDF, nicht nur im Bericht** (Driversnote zeigt den Edit-Log nur im PDF). Zusätzlich einmal im Monat „Monatsabschluss“: PDF an die eigene E-Mail-Adresse senden; die Zustelldatum dort gilt als fremder Zeitstempel (Frage an den Steuerberater, ob das hilft; wir behaupten es nicht ohne Antwort) | Foto Buch und PDF | fehlt | – |

Eigenständigkeit (A20): eigene Aufgabe (laufendes Buch statt einmaliger Analyse), eigene Hauptfigur (Frist-Stapel), eigene Farben (Abschnitt „Aufbau“). Darum **nicht** als weiterer „Foto-Auswerter“ vermarkten.

## 7. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| X1 ⛔ | „Anerkannt“/„GoBD-konform“/„Finanzamt-sicher“ in Store-Text, Bezahlseite, App oder PDF | Textsuche in `Localizable.strings`, Store-Texte, PDF-Vorlage | – | Irreführung, siehe Steuerberater-Frage |
| X2 ⛔ | Stilles Bearbeiten alter Einträge | Test P2 | – | Finanzamt-Anforderung |
| X3 | Auto-Erkennung, die Fahrten verschluckt oder doppelt (Nutzerkritik an Meyer) | Test mit Beispiel-Strecken, zeigt „Möglicherweise unvollständig“ statt Schweigen | – | Konkurrenz 3.3 |
| X4 | Verwirrende Einrichtung (Kritik an Meyer): erster Start bis erste Fahrt in höchstens 90 Sekunden | Stoppuhr | – | 3.3 |
| X5 | Wochenabo, Preis erst nach dem Fragebogen, Zahlschranke versteckt | A3, A4 | – | Messlatte |
| X6 | Akku-Fresser und dauerndes Standort-Symbol ohne Erklärung | Messung am Gerät, Hinweis in P12 | – | Nutzerkritik allgemein (unbelegt, im Test prüfen) |
| X7 | Tacho-Zahl wird ohne Bestätigung gespeichert | Test | – | V3 |

## 8. Datenblatt (auch in `APP.md`, dort an einer Stelle gepflegt)

| Feld | Verlässt das iPhone? | Wann, an wen |
| --- | --- | --- |
| Fahrten, Orte, Kilometerstände, Kennzeichen, Berichte | nein | liegen nur in der App; Sicherungsdatei nur auf Wunsch des Nutzers |
| Standort im Hintergrund (Auto-Erkennung) | nein | wird nur auf dem Gerät verarbeitet |
| Adresse aus Koordinaten (Anzeige) | **ja, an Apple** | Apples Kartendienst, wenn die App Ortsnamen sucht. Muss im Datenschutztext stehen; schaltbar, „Adresse von Hand“ immer möglich. Prüfen, ob Apples Antwort lokal zwischengespeichert werden kann (Frage an den Kern-Strang) |
| Tacho-Foto | ja, optional | Nur das Foto geht zur Auswertung (Proxy `odometer`, nach ausdrücklicher Zustimmung mit Namen des KI-Dienstes); kein Fahrzeug, kein Ort, keine Fahrt. Proxy speichert nichts. Ohne Zustimmung gibt es nur die Eingabe von Hand |
| E-Mail-Monatsabschluss (V4) | ja, nur wenn der Nutzer sendet | geht an die eigene Adresse über die Mail-App des Nutzers; die App sieht die Adresse nicht |

Test wie bei Fangbuch: `DataSheetTests` fängt jede Anfrage ab und vergleicht sie mit dieser Tabelle.

## Aufbau, Menü und Farbe (Messlatte Nr. 28, 29; Abgrenzung zu den anderen Apps)

**Hauptvorteil (Nr. 29):** Jede Fahrt in zwei Tippern einordnen, bevor die Frist abläuft. Der erste Bildschirm zeigt deshalb Fristen, kein Tagesziel und keinen Fortschrittsring.

**Menüleiste (Dock, 4 Reiter plus Mittelknopf), eine Funktion hat genau einen Stammplatz (Kaskaden-Prinzip, Nr. 41):**

| Reiter | Ebene 1 (sieht man sofort) | Ebene 2 | Ebene 3 (nur wenn nötig) |
| --- | --- | --- | --- |
| **Frist** (Start) | Stapel offener Fahrten nach Resttagen, Wisch: geschäftlich / privat / Arbeitsweg; Zähler am Reiter | Fahrt öffnen: Zweck, Kunde, Notiz, Umweg | Korrekturzeile mit Grund |
| **Buch** | Fahrten nach Monat, lückenlos, Filter Fahrzeug | Fahrtdetail mit Verlauf der Änderungen | Prüfsumme, Kette |
| **Mittelknopf: Tacho** | Kamera auf den Tacho, Zahl bestätigen | „Von Hand eingeben“ | – |
| **Jahr** | Kilometer geschäftlich/privat, Anteil, Vergleichsrechner V2 | Kosten je Fahrzeug (optional) | Satz-Tabellen mit Quelle und Stand |
| **Mehr** | Fahrzeuge, Orte, Bericht (PDF/CSV), Sicherung | Erinnerungen, Auto-Erkennung | Abo, Datenschutz, Kündigen, Rechtliches |

Wer die App neben GainPlate (Dock mit Kamera) öffnet, sieht sofort eine **Liste mit Zählern und Wischkarten** statt Kamera oder Tagesring. Darum bewusst nicht als weitere Foto-Kamera-Start-App.

**Vorschlag Zuteilung `LayoutVariants`** (Mindestabstand: weicht von jeder bestehenden Zeile in `docs/VARIANTEN.md` in mindestens 7 von 13 Einstellungen ab, per Skript geprüft; Nachtrag in `docs/VARIANTEN.md` macht der Kern-Strang):

| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Fahrtenbuch | dock | bar | rows | links | straightToScan (kurze Begrüßung, erster Schritt Fahrzeug mit Tacho-Foto) | timeline | rings | none | cards | filled | rounded, solid | tinted | default, semibold, Ziffern tabellarisch |

Hinweis für den Kern: Der Rahmen `none` passt zum Tacho (Querformat-Ausschnitt); falls der Kern einen eigenen Tacho-Rahmen einführt (Wunsch W4), wird er hier gesetzt.

**Farbakzent:** **Asphalt-Blaugrau** `#33414E` (hell) / `#9FB3C4` (dunkel), Zweitfarbe **Signalgelb** `#F4B400` nur für Fristen und Warnungen (Bedeutung statt Dekoration, Premium-Leitfaden). Abstand zu den vergebenen Akzenten (Teal `#0FA3A3`, `#0E8A7D`, Blau `#1D7FD8`, `#2348D6`, Marine `#2B4C7E`, Orange `#E2570F`/`#E2622B`): ruhiger, gedeckter, ohne Verlauf. Symbol: Tacho mit Haken statt Auto-Silhouette (kein Markenmotiv). **Schrift:** Systemschrift mit tabellarischen Ziffern (Kilometerstände müssen untereinander stehen). **Name (entschieden: Wegbuch, siehe unten):** „Fahrtenbuch“ allein ist als App-Name vergeben (Meyer-Solutions) und kaum zu finden; Vorschläge zur Umfrage: „Tachoklar“, „Wegbuch“, „Kilometerklar“; Namen vor der Wahl im Store prüfen (Niels). Texte mit `{APPNAME}`.

## 9. Punktzahl

- Teil A (40): nicht bewertet · Teil B (20, Gruppe B6): nicht bewertet · Eigenes Soll, Abschnitte 5 bis 7 (40): nicht bewertet.
- Offene Sperrpunkte: alle (nichts gebaut). Nicht geprüft: alles. Durchgefallen: nichts.
- Selbstnote (vorläufig) und geprüfte Zahl getrennt ausweisen. Keine Scheinzahl: Bis zum Bau steht hier **keine** Punktzahl (Messlatte Nr. 38).
- Teil B (Gruppe B6) sinngemäß: Foto + Fachwissen + fertiges Schriftstück (PDF-Buch); Regeln aus geprüften Tabellen mit Stand (Pauschalen, 1-%-Regel); Rechnen auf dem Gerät (V2); tägliche Gratis-Nutzung statt harter Schranke (Gratis = Buch von Hand bis zu einer Grenze, siehe Fragebogen). Punkte, die auf diese App nicht passen (Inseratstext usw.), zählen nicht.
- Zahlentabellen (Entfernungspauschale, Dienstreise-Kilometer, 1-%-Regel-Satz, Kilometergeld AT 0,50 €/km laut Quelle der Konkurrenz-Erfassung): entstehen nach Lehre vom 3.12. mit einem **Werkzeug aus einer benannten Quelldatei** (Gesetz, BMF, Stand, Ablaufdatum je Zeile), nie von Hand getippt. Bis dahin sind die Sätze hinter einem Schalter aus. Frage an jeden Agenten bei der Rückgabe: „Welche Zahlen stammen nicht aus einer Datei?“

## 10. Verlauf der Runden

| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
| --- | --- | --- | --- | --- |
| 0 | 2026-12-04 | 3.2 | nicht bewertet | Soll aus Konkurrenz-Erfassung, Menü und Aufbau festgelegt, Steuerberater-Frage und Kern-Wünsche vorbereitet, noch nichts gebaut |

## Abgleich mit dem Bauhandbuch (Fassung 0.2, 4.12.2026; Art **N** „neu, anderer Kern-Typ“)

Gelesen: `/mnt/project-files/handbuch/BAUHANDBUCH.md`. Stand je Schritt für Fahrtenbuch:

| Schritt | Handbuch verlangt (Art N) | Stand in diesem Soll |
| --- | --- | --- |
| 1 Nische | Fachregeln/Pflichten prüfen (Finanzamt); Rückwärtsrechnung für das Umsatzziel; Gratis-Angebote nicht übersehen | Pflichten: `docs/fahrtenbuch/steuerberater-frage.md`. Gratis-Angebot: Papierbuch/Excel und die kostenlose Stufe von Driversnote (Web: 15 Fahrten/Monat) sind genannt. **Rückwärtsrechnung fehlt**: Das Umsatzziel legt der Plan-Strang fest, ich rechne damit nach (bei 44,99 €/Jahr brutto bleiben nach 19 % Umsatzsteuer und 15 % Apple-Abzug ca. 32 €, nach 30 % ca. 26,50 €; der Small-Business-Status des Inhabers ist offen). Keine Zahlerzahl ohne Ziel. |
| 2 Konkurrenz | jede Seite, jeder Ablauf, mehr Filmzeit | Filmliste liegt in der Erfassung (ca. 5 Minuten); Ablauf Tacho-Foto bei Driversnote öffentlich nicht zu sehen (offen) |
| 3 / 3a Konzeptfragen | Zielgruppe, passt ein Abo, geht „nur lokal“, Pflichtregeln als Karten mit Empfehlung | Karten vorbereitet (Steuerberater, Preis/Modell, Name, Gratisgrenze). **Zweitmodell-Gegenlesen** des Solls (`docs/qualitaet/gegenlesen/`) steht noch aus; das veranlasst der führende Strang. Schmaler erster Stand (offen im Handbuch): Kernfunktion zuerst = Fahrt erfassen, einordnen, Buch, PDF mit Protokoll (P1 bis P4, P8, P9, V1); Tacho-Foto, Vergleichsrechner, Österreich und Watch folgen als Updates |
| 4 Bezahlmodell | Abo passt es? Tagesgrenze rechnen; Wege ohne KI | Gratis kostet nichts (Buch von Hand). Tacho-Foto ist der einzige KI-Weg. **Tagesgrenze (vorläufig, Annahme):** Kosten je Foto höchstens die in GainPlate gemessenen 0,64 Cent (`gainplate/kosten-je-foto.md`; der Tacho-Aufruf hat eine kürzere Antwort, ist also eher billiger, aber nicht gemessen). 4 Fotos am Tag im Abo mal 30 Tage = ca. 0,77 € im Monat gegen ca. 2,20 bis 2,70 € Netto-Erlös des Jahresabos je Monat (siehe oben), also ca. 29 bis 35 %. Das ist zu viel für ein Nebenmerkmal: Empfehlung deshalb 2 Fotos am Tag im Abo (ca. 0,38 € im Monat, 14 bis 17 %), 1 im Test.  Vor dem Festlegen am Tacho-Rezept ablesen. Ein Einmalkauf passt wegen der KI-Kosten nur ohne Tacho-Foto; Abo bleibt die Empfehlung |
| 5 / 5a Kern | Kern erweitern, vorher beim Kern-Strang anmelden | Wünsche W1 bis W10 liegen vor, Anmeldung über den Koordinator erfolgt. Fahrterkennung im Hintergrund bleibt in der App (nicht für andere Apps nötig) |
| 6 Design | 30 Fragen (Schwelle 26 Ja), Signatur-Moment | Signatur-Moment: die Wischkarte, die beim Einordnen einrastet und den Frist-Zähler am Reiter herunterzählt. Abnahme an Bildfolge „eine Woche Fahrten“ |
| 7 KI-Messung | Art N ohne Foto-KI: Alltags-Test der Kernfunktion (eine echte Fahrt, die Karte draußen) | Zusätzlich zum Tacho-Foto-Satz: **Alltagstest** für Auto-Erkennung am echten iPhone im Auto (Schritt für den Inhaber, siehe Kern-Wünsche „Offen“). Bezahlte Tests höchstens 3 bis 5 € mit festem Ende |
| 8 Prüfer | Kriterien vorab einfrieren, verdeckter Fotosatz | Sperrfehler und Zielwerte stehen in Abschnitt 3; verdeckte Tacho-Fotos beschafft der Test-Strang, nicht der App-Strang |
| 9 Store | Datenschutzseite Satz für Satz gegen den Code; Namen prüfen | Datenblatt Abschnitt 8 inkl. Apples Adresssuche; Name erst nach Wahl, Fotos danach |
| 10 iPhone | Gerätetests früh einplanen | Hintergrund-Standort, Akku, Kauf, Auto-Erkennung, Mitteilungen: Prüfliste für den Inhaber vor TestFlight |
| 11 Freigabe | getrennte Punktzahl und Freigabe; Modellwahl mit Zahlen | Nr. 11; zusätzlich Steuerberater-Antwort als Bedingung für jede Steuer-Aussage im Store (X1) |

**Konsequenz für den Bau:** Weil das Handbuch „Nur lokal geht“ prüft (Getrennte Eltern scheiterte daran): Fahrtenbuch geht lokal, ist also Art N mit vollständiger Regelkonformität; die einzige Ausnahme ist die Adresssuche über Apple (Datenblatt).

## Entscheidungen von Claude („Habe ich entschieden“, 4.12.2026, umkehrbar, Einspruchsfrist beim Durchlauf)

Nach der Vorgabe des Inhabers vom 4.12. 10:37 UTC (Unkritisches selbst entscheiden). Geld, Recht und Steuerberater-Prüfung bleiben bei ihm.

| Punkt | Entscheidung | Grund in einem Satz |
| --- | --- | --- |
| Name | **Wegbuch** (Untertitel im Store mit dem Suchwort „Fahrtenbuch“). Vor den Bildschirmfotos im Store auf Verwechslung prüfen; Ersatz: Kilometerklar. Texte mit `{APPNAME}` | „Tachoklar“ verspricht nur das Foto, der Wert ist aber das Buch; „Fahrtenbuch“ allein ist vergeben und kaum auffindbar. |
| Preis | Jahr 44,99 €, Monat 5,99 €, 7 Tage gratis, kein Wochenabo (Preisstufen prüft der Preis-Strang vor dem Anlegen bei Apple) | Etwa 10 % unter dem günstigsten Cloud-Mitbewerber mit Jahreszahlung (KFZ-Fahrtenbuch ca. 50 €/Jahr), weit unter Driversnote (150 €/Jahr). |
| Gratis-Grenze | Buch von Hand bis 15 Fahrten im Monat, ohne Tacho-Foto und ohne Auto-Erkennung | Kostet nichts, entspricht der kostenlosen Stufe von Driversnote; ein lückenloses Steuer-Buch braucht ohnehin das Abo, das sagt die Bezahlseite ehrlich. |
| Tagesgrenze Tacho-Foto | 1 im Test, 2 im Abo | Hält die KI-Kosten bei höchstens ca. 17 % des Netto-Erlöses (Annahme, am Tacho-Rezept nachzumessen). |
| Umfang erster Stand | Fahrt erfassen, einordnen, Frist-Stapel, Buch mit Kette, PDF mit Protokoll; Tacho-Foto, Vergleichsrechner, Österreich danach | Die Kernfunktion zuerst einreichfähig, solange das Handbuch den schmalen Start noch offen führt. |

Weiterhin **nicht** entschieden (Niels): Steuerberater-Prüfung (Geld), Einmalkauf zusätzlich zum Abo, Einreichen, TestFlight.

## Lehren aus GainPlate, die von Anfang an gelten (`lehren-aus-gainplate.md`)

- Erst messen, was die Zeit kostet: getrennte CI-Läufe (bauen/testen schnell, Fotos auf Abruf) von Anfang an.
- Wer nicht zahlt, darf nach dem Test keine KI-Kosten verursachen. Gratis bleibt nur, was nichts kostet; Tagesgrenze fürs Tacho-Foto.
- Nutzerdaten nur lokal; Sicherung mit Schlüssel statt Cloud-Konto.
- Ein offener Zustand bleibt überall offen (Nr. 37): Eine unbestätigte Tacho-Zahl oder „nachgetragene“ Fahrt erscheint in Summen und PDF als solche.
- Keine Scheinzahlen (Nr. 38): Kilometer aus bestätigten Ständen; Kosten- und Steuerwerte nur aus Quelltabellen.
- Kaskaden-Prinzip: eine Funktion, ein Stammplatz (siehe Menü).
- Abnahme an lückenlosen Bildfolgen echter Aufgaben mit demselben Datenbestand (z. B. eine Woche Fahrten, Korrektur nach Fristablauf, Jahresbericht).
- Was nur am Gerät prüfbar ist (Hintergrund-Standort, Akku, Kauf), früh als Schritt für den Inhaber einplanen.
