# Gegenlesen: frage-navigationskarte-4

Stand: 2026-11-30 18:37 UTC · Modell: gpt-6.2-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/frage-navigationskarte-4-auftrag.md docs/qualitaet/gegenlesen/frage-navigationskarte-3.md docs/qualitaet/gegenlesen/eingabe/navigationskarte-fassung4.md · geschätzte Kosten: 0.64 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Auflagen 1 bis 11

**Beleggrenze:** Sicher sind die zitierten Textbefunde, nicht der Code- oder Gerätestand. „Erfüllt“ bewertet die **Bauanweisung**; die tatsächliche Abnahme steht unter Auflage 11. Einstufungen und Prioritäten sind mein Urteil. Keine Gedächtnisbehauptungen oder geschätzten Testresultate.

| Nr. | Urteil | Fundstelle in Fassung 4; was fehlt |
|---:|---|---|
| 1 | **Teilweise** | C0–C4, E7. „Genau ein Editor“ ist nicht prüfbar für Nr. 18 (`H` **und** `FS`), 76 (`PL-LM` **und** `PL-GER`) oder 145 („Muster je Fortschritt-Seite“). Funktionen, Sammelanforderungen und Prüfungen brauchen verschiedene Zeilentypen. |
| 2 | **Teilweise** | V3/V4, F5, E5. Ausgaben, kombinierte Zustände und verbindliche Standards fehlen; siehe 5. |
| 3 | **Teilweise** | V1, C0 `EI-POR`/`EI-TEL`, Nr. 60, G-25. Entwurfsänderung vor Buchung und Verschieben eines gespeicherten Eintrags sind vermischt. Rückgängig für einen ganzen Teller und für eine erledigte Planposition ist nicht bestimmt. |
| 4 | **Teilweise** | V2, `TB-STAND`, `TB-SUM`, E-44. Die vier Dinge sind getrennt; ihre Konfliktfälle nicht: Was passiert bei „nichts gegessen“ trotz Einträgen, beim Nachtragen nach einer ersetzenden Tagessumme und beim Storno eines geplanten Verzehrs? |
| 5 | **Teilweise** | B1, E-07, D-26. Situative Idee und zugeschaltete Ideenkarte können gleichzeitig erscheinen. D-26 erlaubt dagegen „höchstens eine Idee als Schritt“. Entfernung der Ist-Altwege D-24/25/29 ist beauftragt, nicht belegt. |
| 6 | **Teilweise** | B4, C0 `FS-WIEG`/`FS-ABG-GR`, E-46. Zuständigkeiten sind klar. Für eine Wiegung außerhalb der Prüfwoche fehlt der zugesagte Nachweis; siehe 2c. |
| 7 | **Teilweise** | B5, `PL-TRAIN`, `PL-ZB#Woche`, `PL-ZUST`, G-39. Sperre und Pause steuern den Plan-Kopf; was sie bei direktem Aufruf von `PL-TZ`, `PL-ZIEL` oder „Übernehmen“ im Abgleich verhindern, ist nicht verbindlich festgelegt. |
| 8 | **Erfüllt** | `PL-EIG`, `PL-LM`, `PL-GER`, `EI#Meine`, Nr. 68/71/77/81. Auswahl, Pflege und Wiederverwendung derselben Editoren sind im Soll bestimmt. |
| 9 | **Erfüllt** | A9, `S-START`, `AD-SICH-EIN`, `AD-ABO`. Import, Vorschau, Fehler ohne Datenänderung und Trennung vom Kauf sind im Soll bestimmt. Gerätebeleg fehlt, nicht die Route. |
| 10 | **Teilweise** | V5, E4. „Datei teilen“ ist Suchbeispiel, Nr. 76 steht auf „fehlt“. Nr. 150 ist „teilweise“, gerade die gesuchte Tagesliste fehlt. Verfügbarkeit **am Bedienelement**, nicht am Status der Sammelzeile prüfen. |
| 11 | **Teilweise** | G-27/30/35/36/45, E, F. Prüfpläne statt Ergebnisse; `SOLL.md`-Korrektur nur beauftragt. Nr. 131 heißt „gebaut“, obwohl der geforderte Ausgang „Gilt ab …“ fehlt. F10 führt 184 weiterhin unter „Kürzel-Blatt“ statt Scrollverhalten. |

## 2. Freigabepunkt: fünf Aufgaben

| Aufgabe | Editor, Wirkung, Rückweg | Eindeutig? |
|---|---|---|
| **a) Packung zu Mittag** | `TB` Mittag-„+“ → `EI#Strichcode` → `EI-POR`. Ein bestätigter Eintrag mit Herkunft Strichcode in diesem Mittag. Standard „mit Überblick“: Blatt bleibt offen; **„Fertig“ → derselbe Tagebuchplatz**, neuer Eintrag markiert. | **Ja** für E2a. „Ansehen“ ist ein freiwilliger Abzweig, nicht der automatische Rücksprung. Unbekannter Code: `EI-ETI` → `PL-LM` → Portion mit erhaltenem Tag und Platz. |
| **b) Halber Teller, abends berichtigen** | Ab Heute: `FO-ERG` bucht die Hälfte **der servierten Menge** einmal → Heute mit Leiste. Abends `TB-EIN`: denselben Eintrag ändern, Bild und Ursprungsschätzung behalten → gewählter Tagebuchtag. | **Editor, Wirkung und Ziel ja; Zeitpunkt des Rücksprungs offen.** E2b: „nach Speichern zurück zum Tag“; C0 `TB-EIN`: „‚Zum Tag‘ / zurück“. Automatisch schließen oder nach Speichern im Detail bleiben? G-25 ist zusätzlich ein Umsetzungsrisiko, kein zweiter Soll-Editor. |
| **c) Vorgestern wiegen und im Abgleich nachweisen** | `FS-WIEG` mit Datum vorgestern → speichern, Trend und Abgleich neu rechnen. **Im Prüfzeitraum:** „Im Wochen-Abgleich ansehen“ → `FS-ABG-GR`, Wiegung markiert mit Berücksichtigungsgrund → zurück zu `FS-ABG`. | **Nur bedingt.** E2c verspricht „die Wiegung steht in der Grundlage“; C0 `FS-WIEG` sagt „(wenn im Prüfzeitraum), sonst zurück“. „Vorgestern“ garantiert den Zeitraum nicht. Entweder Testwoche vorgeben oder die zuständige Prüfwoche bzw. den Ausschlussgrund erreichbar machen. |
| **d) Restaurant am Samstag** | `PL-FEST` oder künftiger Tagebuchplatz → `PL-PLAN` mit Samstag, Abend, einmalig, nur Name. **Eine Planposition, keine Verzehrbuchung** → zurück zur öffnenden Seite. Am Samstag öffnet der Name ohne Werte erst `EI`; erst bestätigtes Essen erledigt die Position. „Entfällt“ bucht nichts. | **Ja für das Einplanen.** Für den Folgeweg muss die Planpositions-ID durch `EI` hindurch erhalten bleiben: V1 verlangt dies, C0 `EI` führt sie nicht im Kontext. |
| **e) Sicherung auf neues iPhone** | `S-START` → `AD-SICH-EIN` → Datei, entsperren, Vorschau, bestätigen → **Heute mit eingelesenem Datenbestand**. Im laufenden Bestand ausdrücklich ersetzen oder abbrechen; Fehler ändert nichts. | **Ja im Soll.** Kein Fragebogen und keine Kaufwiederherstellung als Umweg. G-30: zweites iPhone ungeprüft. |

## 3. Neue Widersprüche und unnötige Vertragslast

- **Vor und nach dem Buchen:** Nr. 60 verknüpft den Kopf „Für: …“ **vor dem Buchen** mit `TB-EIN`, Kontext „Eintrag“, Ausgang „derselbe Eintrag verschoben“. Da existiert noch kein Eintrag. Gemeinsame Datums-/Platzwahl ist richtig; vor dem Speichern ändert sie nur den Entwurf.
- **Planen kann in sich selbst zurückführen:** C0 `EI` erlaubt „für Planung auswählen“, `EI-POR` gibt dann an `PL-PLAN` zurück. V1 schickt einen künftigen Tag pauschal zu `PL-PLAN` „statt Eintragen“. Den Modus bis zur Portion durchreichen: Im Auswahlmodus darf ein Samstagsgericht gewählt, aber nie gebucht werden.
- **Bestätigung und Rettungswege:** V1 schreibt „sonst `EI-POR`“, nennt für Schnellwert aber „im Reiter selbst“ und für den Teller `EI-TEL`. D-2 begrenzt den Rettungsweg auf „Zustand F“, V1 verlangt ihn auch bei verweigerter Kamera, Ablehnung und Kontingentende. Die gemeinsame Regel ist **Bestätigung vor Buchung**, nicht ein identischer Bildschirm.
- **Kein Platzhalter, aber sichtbare Zeile:** B5 führt „Profilname“ als Zeile; Nr. 34 ist „Entscheidung offen“, A3 verbietet den Platzhalter. C0-Registrierung darf nicht automatisch Sichtbarkeit in Baum, Suche oder App-Karte bedeuten.
- **Zu schwer zu bauen ist die Mehrfachpflege, nicht die Zahl der Funktionen.** C soll B erzeugen, verweist für `H` und `PL` aber auf B1/B5 zurück. C4 verspricht für jeden externen Auslöser eine C0-ID, nennt jedoch „Uhr-Seiten“ und eine reine Siri-Antwort. **Einmal** je Übergang festhalten: Auslöser + Modus + Kontext → Schreibwirkung → automatisches Ziel; freiwillige Weiter-Taste separat. B und E daraus ableiten. Anzeigen, Regeln und Tests brauchen keinen erfundenen Editor.

## 4. Die drei bewussten Abweichungen

| Abweichung | Urteil |
|---|---|
| **Abzeichen normal an, im Schutzfall aus** | **Bedingt tragfähig.** Ruhige, abschaltbare Sammlung statt Leistungsdruck. „Aus“ muss auch Sammlung, Suche, Direktlink und Meldungen betreffen; gespeicherte Abzeichen müssen dafür nicht gelöscht werden. V3 verbietet ausdrücklich nur Meldungen und Serien, Inhaberfrage 5 behandelt die Vorgabe noch als offen. |
| **Mittelknopf → heute** | **Tragfähig als Vorbelegung, nicht als unveränderliches Buchungsdatum.** Auch aus einem früheren Tagebuchtag zunächst sichtbar „Heute · Platz“; bewusste Änderung gilt. Nr. 46 schlägt bei Mediathek dagegen „Tag und Platz aus der Aufnahmezeit“ vor. Für den Mittelknopf festlegen: Aufnahmezeit darf einen anderen Tag anbieten, nicht still setzen. |
| **„Meine Woche“ = Essverlauf im Wochenmodus** | **Tragfähig.** Nr. 19/148, `FS-ESS`, D-32: „Diese Woche“ öffnet dieselbe Ansicht mit Zeitraum, kein zweites Wochenmodul. Vergleich mit **Essensziel** bleibt vom optionalen Vergleich mit **geschätztem Verbrauch** in `FS-VB` getrennt. |

## 5. Schutzmatrix V3 und Voreinstellungen V4

| Lücke | Nötige Festlegung |
|---|---|
| **Fehlende Ausgaben** | Für `FS-ESS` einschließlich Wochenkachel, `TB-EIN`/Portion/Teller, Kalender, Zielregler und Zielverlauf, App-Karte sowie Widget-Vorschauen fehlt eine konkrete Schutzdarstellung. Bei Export, Arztbericht und Importvorschau trennen: **Was bleibt gespeichert, was wird angezeigt, was wird ausdrücklich geteilt?** Vorschau allein bestimmt den Inhalt nicht. |
| **Fehlende Zustände** | E5 testet vier Einzelzustände. Zusätzlich prüfen: wenig Appetit **und** zahlenarm; Schutzwechsel bei offenem Ergebnis oder Export; Einlesen alter Einstellungen vor der ersten Anzeige; bewusstes Schutzende. Verträgliche Speisen können bevorzugt **und** Zahlen verborgen werden – die Modi sind keine bloße Rangfolge. |
| **Falscher oder unklarer Vorrang** | B1 „der erste zutreffende“ macht im Schutzfall Hilfe immer zum Sieger; V3 erlaubt „Schritt 1 … oder 2“. Einen Vertrag wählen, etwa **Heute Hilfe, fällige Mahlzeit weiter im Tagebuch**. Schutz muss auch Auslösen verhindern, etwa Zielübernahme oder Reaktivierung der Bilanz. E1 darf im Schutzfall nicht zugleich Ergebniszahl und Gewichtstrend als Prüferfolg verlangen. |
| **Unverbindliche Standards** | Essen-/Wiegeerinnerungen stehen nur als „Vorschlag: aus“. Standard auch für Abgleich-/Abzeichenmeldungen und sensible Ausgaben auf Startwidget, Uhr/Zifferblatt und per Sprache festlegen. Früher eingeschaltete Schrittverrechnung darf nicht allein deshalb im Schutzfall wirksam bleiben, weil V3 nur Ziele und Aufforderungen untersagt. Offene Funktionen wie Serien oder Schrittverrechnung erhalten bis zur Entscheidung keinen sichtbaren Einschalter. |

## 6. Urteil

**Nein zu G-44 als widerspruchsfreier Bauanweisung.** Nicht wegen fehlender iPhone-Tests allein: Schon auf Papier ergeben 2b und 2c keinen durchgehend gleichen Übergang. Den Umbau weiterführen, aber folgende Punkte nach Wirkung schließen:

1. **Hoch – Schutz:** Vorrang, gesperrte Aktionen, Ausgabekanäle und verbindliche Standards vor UI-Freigabe entscheiden.
2. **Hoch – Datenwirkung:** Entwurf, Planposition und gespeicherten Eintrag unterscheiden; Bestätigung, Ersetzen und Rückgängig je Vorgang festlegen.
3. **Hoch für den Freigabepunkt – Rückwege und Nachweis:** Bei b automatisches Ziel festlegen; bei c Prüfzeitraum und Außenfall bestimmen. Danach die fünf Wege tatsächlich unabhängig gegenlesen lassen.
4. **Mittel – Ableitbarkeit:** Routen von Anzeigen, Sammelanforderungen und Prüfungen trennen; nur tatsächlich verfügbare Aktionen in Baum und Suche ausgeben.
5. **Mittel für G-44, separat abnahmerelevant – Belege:** Soll, Code und Gerätetest je ID getrennt führen. Insbesondere historische Portion, Foto mit Resten und Wiederherstellung auf zweitem iPhone nicht als bestanden zählen.
