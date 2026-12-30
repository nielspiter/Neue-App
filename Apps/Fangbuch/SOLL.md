# Soll-Konzept: Fangbuch

## Spitzenplan (30.12.2026)

**Hauptsache:** Mit dem Fisch in der Hand in Sekunden wissen, ob er mit darf, und ihn mit einem Tipp ins eigene Fangbuch legen.
Maßstab: Gewinner der Apple Design Awards, zehn Punkte. ✓ = im Quelltext umgesetzt, am Gerät noch zu prüfen.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Heute | Was heute gefangen ist, was geschont ist | Fang fotografieren | Fangkarte |
| Fangkarte | Darf er mit? | Art bestätigen, Nachmessen oder Ins Fangbuch, je nach Lage | Moment nach dem Speichern |
| Nachmessen | Aus der Schätzung wird ein Messwert | Selbst gemessen | zurück zur Fangkarte |
| Ohne Foto | Eintragen ohne Netz und ohne Abo | Ins Fangbuch | Heute |
| Gewässer | Wo beißt was | Gewässer öffnen | Fänge und Köder dort |
| Beißzeit | Wann es bei mir beißt, nur aus eigenen Fängen | lesen | Schonzeiten |
| Ich | Fangbuch, Rekorde, eigene Angaben | Fangbuch öffnen | einzelner Fang |

**Signaturmoment:** der neue Rekord. Der Fisch wächst am Lineal über die alte Marke, das Band dazwischen zählt den Zuwachs.
✓ Gut unter einer Sekunde, leises Ticken am Anfang, Bestätigung am Ende. „Fertig“ geht sofort, „Bewegung reduzieren“ zeigt den Endstand.
✓ Das Abzeichen „Rekord“ feiert denselben Fang danach nicht noch einmal. Alle anderen Fänge werden ohne Bewegung gespeichert.

**Verstöße und Abhilfe**
- ✓ Das Kreuz beim Eintrag von Hand warf Art, Länge und Notiz ohne Frage weg: Mit eigenen Angaben fragt es jetzt.
- ✓ Dasselbe auf der Fangkarte. Wer nur nachsieht, ob der Fisch mit darf, schließt weiter ohne Frage.
- ✓ Eigene Vereinsregel ging durch Wischen vor „Sichern“ verloren: Das Blatt bleibt stehen, das Kreuz fragt.
- ✓ Eigene Regeln standen unter „Ich“ nur zum Lesen da: Antippen öffnet und ändert sie.
- ✓ Beim Nachmessen eingetippte Zahl war nach „Zurück“ weg: Sie steht beim nächsten Öffnen wieder da, zählt aber nie von allein.
- ✓ Änderungen an einem Fang, die sich nicht speichern ließen, scheiterten still: Die App meldet es.
- ✓ Unlesbar gewordene eigene Regeln wurden beim nächsten Sichern überschrieben: Eine Kopie bleibt liegen.
- ✓ Suche nach einer Art ohne Treffer zeigte eine leere Seite: Ein Satz sagt, was zu tun ist.
- ✓ Dasselbe Bild ließ sich nach einem Ladefehler nicht noch einmal wählen. Fehler beim Öffnen einer Sicherung blieben ohne Meldung.
- ✓ Mitteilungen ausgeschaltet: neben dem Hinweis steht jetzt der Weg in die Einstellungen.
- ✓ Kreuz im Suchfeld war zu klein und hieß beim Vorlesen „Abbrechen“. Luftdruck hatte keine Taste, um die Eingabe abzuschließen.
- ✓ Verweise zur amtlichen Stelle und zu Apples Wetterhinweis waren zu flach zum Treffen: jetzt 44 hoch.

**Mögliche Probleme und Vorbeugung**
- Schutz: Falsches Grün wäre der schwerste Fehler. Nur belegte Einträge mit gemessener Länge werden grün. Test: `LieferstandTests`, `AblaufTests`.
- Recht: Vorbehalt und „Beim Amt prüfen“ stehen immer offen da. Tabellen laufen ab und müssen vorher neu verglichen werden.
- Technik: voller Speicher, abgebrochenes Laden aus iCloud. Test: Speicher füllen, Flugmodus beim Foto.
- Daten: Löschen fragt, weil Foto und Eintrag danach weg sind. Sicherung anlegen und einlesen einmal am Gerät durchspielen.
- KI-Ausfall: Foto, Zeit und Worte gehen in den Eintrag von Hand über. Test: Flugmodus während der Auswertung.
- Apple-Prüfung: Standort erst beim Speichern und mit Grund, die App geht ohne ihn weiter. Prüfhinweis braucht ein echtes Foto mit Maßband.
- Bedienung: nasse Hände, Sonne. Hauptknopf 56 hoch, Köder 48, alles andere mindestens 44.

**Am Gerät prüfen:** Blätter mit Eingaben nach unten wischen; Kreuz mit und ohne Eingaben; Gefühl beim Rekord; Bilder 68 und 69;
Luftdruck eintragen und mit „Fertig“ schließen; Arten und Länge an echten Fangfotos.

**Offen:** Arten außerhalb der Liste (z. B. Dorsch) lassen sich ohne Foto nicht eintragen. Eine Sammelart würde Rekorde verschiedener Fische mischen.

**Nur Niels kann entscheiden:** Meeresfische ja oder nein; Stichprobe der Tabellen an den amtlichen Seiten; Name und Marke; Anschrift und Support-Adresse.


Stand: 2026-11-28 · Messlatte-Fassung: 1.2 · Punktzahl: 76 von 100 (genau 76,5, nur am Code gemessen, streng)


**Leitbild-Runde (14.12.2026):** Soll für Menü und Abläufe steht in `LEITBILD.md` (Leitbild Fishbrain). Gebaut mit Platz 1 je Bildschirm als vorläufiger Wahl (`entwuerfe/README.md`): Menü Heute · Gewässer · [Fang] · Beißzeit · Ich. Punktzahl unten ist älter und gilt für den Stand davor.
## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `4e88726` (App-Code `968d5ee`, 20:36 UTC) · 13 Bildschirmfotos, 6 davon neuer als der Code (20:55 UTC: Begrüßung, Region, Fangkarte hell und dunkel, Fangbuch hell und dunkel); Profil, Bezahlseite, Plan und Zustimmung sind von 20:25 UTC, „Am Wasser“ und Rekorde älter

Dritte Prüfung (erste: 71,8 am Stand `03cc531`, zweite: 79,5 am Stand `d2b2797`). „Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist.

**Geprüfte Punktzahl (F3.0): 80,7 von 100** · Teil A 31,4 (33 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 31,8 (27 von 34)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden und stimmig mit `Models.swift:148` (Bundesland, Zielfische), am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Behoben und belegt:** Bei geschätzter Länge steht „Bitte nachmessen. Grün gibt es nur mit selbst gemessener Länge“ (Foto, Tests `testBavariaPike`, `testUncertainSpeciesNeverGreen`). „Gut erkennbar“ statt „Sicher erkannt“. Tabelle mit Quelle, Prüfdatum und Ablauf 31.12.2027 im Profil (Foto, `testExpiredTableGivesNoAnswer`). Begrüßung nennt „geprüft: Bayern, Niedersachsen, NRW“ (Niedersachsen neu, mit Quelle, Ablaufdatum und `testLowerSaxony`). Dunkle Ansicht jetzt gut lesbar („Schließen“, „Art stimmt“, „Andere Art wählen“, Foto). Datenschutz-Satz nennt Bundesland und Zielfische. Zustimmung mit Namen des KI-Dienstes (Foto). „Abo verwalten oder kündigen“ im Profil (Foto). Bezahlseite mit ehrlicher Tabelle, Preis und Abbuchungstag.

**Die drei wichtigsten Mängel**
1. Der Freigabe-Lauf fehlt. Die Regeln rechnet das Gerät inzwischen vorsichtig, aber ob die KI Arten verwechselt (Zander und Barsch, Bachforelle und Meerforelle) und was dann auf der Karte steht, ist nie mit echten Fotos gemessen. Das Ergebnis im Foto ist ein Beispiel. Bis dahin bleibt A12 teilweise.
2. Der Knopf „Fang fotografieren“ verdeckt weiter Zeilen in Fangbuch und Profil (Behebung liegt im Kern und ist noch nicht im Sammelzweig). Auf der Fangkarte steht „Schonmaß 50 cm“ im Foto genau an der Kante der unteren Leiste und ist nur halb zu sehen; die wichtigste Zahl sollte ohne Scrollen ganz sichtbar sein (A19 teilweise).
3. Regeln nur für 3 von 16 Bundesländern; für alle anderen ist die App ein Fangbuch ohne Ampel. Das ist ehrlich gesagt, begrenzt aber den Nutzen und sollte im Store-Text stehen. Bezahlfoto zeigt „3 Tage“, das Rezept 7 Tage.

### Vierte Prüfung (2026-11-30, Fassung 3.2 mit Nr. 36 bis 38)

Stand: Sammelzweig `f0132b76`, Lauf 701 grün, 28 Tests, 18 Bilder. Anlass: Urteil 1 (`docs/qualitaet/gegenlesen/app-fangbuch-1.md`, „Claude statt Astra“). Nur aus Code, Tests und Bildern, kein KI-Lauf.

**Geprüfte Punktzahl (F3.2): 83,8 von 100** (vorher 80,7 nach 3.0) · Teil A 33,3 (35 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 32,9 (28 von 34). Getrennt: Produkt 32 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt**
- Nr. 38: Rekorde und Schnitt kommen nur aus gemessenen Längen. Geschätzte stehen als „ca. 48 cm, geschätzt, kein Rekord“ (Bild `6-rekorde`, Test `testUncertainCatchNeverLooksSureDownstream`).
- Nr. 37: „Art nicht bestätigt“ bleibt in Liste, Teilen, Jahresliste, Rekorden und Ködern offen (derselbe Test).
- Fangkarte: Das Urteil steht ganz oben („NOCH OFFEN, bitte nachmessen“), darunter „Selbst nachgemessen“, mit echtem Foto. Hell und dunkel gut lesbar.
- Verwechslungsart: Die strengere Regel gilt bis zur Bestätigung (`testUncertainSpeciesNeverGreen`).
- **A17 erfüllt:** `Tests/DataSheetTests.swift` fängt jede Anfrage ab und vergleicht sie mit dem Datenblatt. Gewässer und Köder gehen nicht mit. Vorbehalt ohne Abzug: Mitschnitt am echten iPhone vor dem Einreichen.
- Bezahlseite zeigt jetzt 7 Tage wie das Rezept, mit Abbuchungstag und Erinnerung. Bei größter Schrift ist der Kaufknopf zu sehen.
- Geprüfte Regeln für fünf Bundesländer statt drei. „Wann es bei dir beißt“ sagt klar, dass es nur auf eigenen Fängen beruht und keine Vorhersage ist.

**Mängel**
1. Schonzeiten-Kalender, Bayern: Beim Aal steht am 30. November „offen“, obwohl in der Zeile darunter „1. Oktober bis 31. Dezember (nur in bestimmten Gewässern)“ steht. Ein „offen“ in einer möglichen Schonzeit ist genau der Fehler, den die App verhindern will. Richtig wäre „je nach Gewässer“. Bis das behoben ist, zählt F1 nur teilweise. (Dem Strang bekannt.)
2. Der Datenschutz-Satz in der Begrüßung stimmt nicht ganz: „zur Auswertung geht nur das Foto“. Laut Datenblatt gehen auch Bundesland und Zielfische mit. In der dritten Prüfung stand das richtig da.
3. Genauigkeit: Es gibt weiter keinen Freigabe-Lauf. Ob die KI Arten verwechselt, ist nie gemessen. A10 offen, A9 und A12 teilweise.
4. Im Fangbuch liegt der Knopf „Fang fotografieren“ über einer Zeile. Ein Bild vom Ende der Liste fehlt.
5. Klein: „1 Fänge“ in den Rekorden. Das Bild `10-vereinsregel` zeigt keine Vereinsregel. „Länge ändern speichert sie als selbst gemessen“: Ein Tipper auf Plus macht aus einer Schätzung einen Messwert und damit einen Rekord. Besser eine kurze Bestätigung.

Rechtlich offen wie bisher: Hinweis „ohne Gewähr“ und Haftung bei falscher Regel.

**Nachtrag 30.11.2026 (Sammelzweig `23525b65`, nur Code, Tests und Bilder): 85,7**

Teil A 37 von 42, Teil B 7 von 8, eigenes Soll 28 von 34. Getrennt: Produkt 34 von 34, Genauigkeit 3 von 8.

- Der Begrüßungssatz stimmt jetzt mit dem Datenblatt überein („nur Foto, Bundesland und Zielfische, fürs Wetter nur der ungefähre Ort“), deutsch und englisch.
- Das Listenende im Fangbuch ist frei, der Knopf verdeckt nichts (Bild `5-fangbuch-ende`).
- Das Bild `10-vereinsregel` zeigt jetzt die eigene Regel mit dem Satz „die strengere zählt“. „1 Fänge“ ist weg.
- Gegengeprüft: „Darf mit“ bei geschätzter Länge (Flussbarsch, Brachse) ist richtig, weil es für diese Arten in Bayern kein Schonmaß gibt.

**Offen**
1. Aal im Schonzeiten-Kalender steht weiter als „offen“ (F1 teilweise, vom Strang für die nächste Runde angekündigt).
2. Genauigkeit: kein Freigabe-Lauf. Die Zahl liegt über 85, einreichbar ist Fangbuch trotzdem nicht. Dafür fehlen der Lauf mit dem Modell der Veröffentlichung, der iPhone-Test, die rechtliche Prüfung (Hinweis ohne Gewähr, Haftung) und das Ja des Inhabers.
3. Nur im Code, ohne Bild: die Bestätigung, bevor Plus oder Minus eine Schätzung zum Messwert macht.

**Nachtrag 30.11.2026 (Sammelzweig `5b4caebd`, nur Code, Tests und Bilder): 86,9**

Teil A 37 von 42, Teil B 7 von 8, eigenes Soll 29 von 34. Getrennt: Produkt 34 von 34, Genauigkeit 3 von 8.

- Aal im Schonzeiten-Kalender steht jetzt orange auf „je nach Gewässer“ (Bild `10-schonzeiten`, Test `testCalendarShowsAreaSeasonForEel`). F1 zählt wieder voll.
- Die Bestätigung vor dem Messwert ist belegt: „Selbst gemessen? Die Länge zählt dann als Messwert für Ampel und Rekorde“ (Bild `10-messwert-bestaetigen`, mit Test).

Offen bleibt nur noch, was Guthaben, Gerät oder den Inhaber braucht: Freigabe-Lauf mit dem Modell der Veröffentlichung, iPhone-Test, rechtliche Prüfung (Hinweis ohne Gewähr, Haftung), Ja des Inhabers. Nicht einreichbar. Weitere kleine Runden bringen bis dahin keine Punkte.

Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Fangbuch“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 24. Gruppe der Messlatte: B6.

**Was diese Datei ist:** übernommen aus `docs/soll/Fangbuch.md` (Bauvorgabe) und nach dem Bau bewertet.

**Datenlage:** gut belegt, auch mit deutschen Store-Seiten (Fishbuddy, Angel App, HookBook). Lücken: FishVerify
(das US-Vorbild „Erkennung plus Fangregeln“) und weitere Angel-Apps nur als Suchtreffer; Reddit fehlt. Die Regeln
der 16 Bundesländer selbst sind im Bericht nicht enthalten.

## 1. Für wen und wofür (ein Satz)

Für Anglerinnen und Angler in Deutschland, die am Wasser mit einem Fisch in der Hand wissen wollen: Welche Art
ist das, ist er maßig, ist gerade Schonzeit in meinem Bundesland, und die den Fang danach in wenigen Tipps in ein
privates Fangbuch eintragen wollen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Fishbuddy: Angeln & Gewässer (4,5 bei 793 Bewertungen, DE) | Kommt unserem Konzept am nächsten: KI-Arterkennung, Messen per Kamera, privates Fangbuch mit Wetter und GPS, örtliche Mindestmaße, Eintrag ohne Netz | Schwerpunkt Skandinavien; sammelt laut Store-Angabe Geräte-IDs und Tracking-Daten; Premium-Fehler nach Kauf |
| Fishbrain (4,7 bei etwa 78.000 Bewertungen, US) | Größte Angler-Gemeinschaft, Karten, Wetter | Abstürze, Automatik-Antworten vom Kundendienst, Fangorte nur aus Vorgaben, Spam, Ärger über Jahresabbuchung, US-lastig |
| Angel App - Fishing Plus (4,6 bei 755 Bewertungen, DE) | Bestes deutsches Regelwissen: Schonzeiten aller 16 Bundesländer mit Erinnerung, über 100 Arten; Entwickler antworten | Keine Foto-Erkennung, kein Fangbuch, laut Beschreibung keine Schonmaße |

Dazu HookBook (5,0 bei 10 Bewertungen, einmalig 3,99 €): zeigt, dass ein schlichtes Fangbuch für kleines Geld
geliebt wird. Größte Lücke laut Bericht: die Kette „Foto, Art, Länge, Bundesland, darf ich den mitnehmen?“ in
einem Schritt, verlässlich für alle 16 Bundesländer mit Schonmaß **und** Schonzeit und mit Stand-Datum.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Schonmaß und Schonzeit je Bundesland aus einer festen, geprüften Tabelle in der App, mit Quelle und Datum der letzten Prüfung | Ergebnis-Foto: Maß, Schonzeit, Bundesland, Quelle, „Stand: …“; die Zahl kommt nachweislich aus der Tabelle, nicht aus der KI-Antwort (Test im Code) | teilweise: Tabellen für fünf Bundesländer mit Quelle und Fassung in `Rules.swift`, **kein Eintrag am amtlichen Volltext bestätigt** (22.12.2026), darum kein Prüfdatum und kein Grün; die KI liefert keine Regelzahl (Antwortformat ohne Feld, Test). Übrige 11 Bundesländer, Österreich, Schweiz: „nicht geprüft“ |
| P2 | Hinweis an jeder Regel: „Vereins- und Gewässerregeln können strenger sein. Bitte selbst prüfen.“ | Satz steht direkt an der Ampel, nicht nur im Profil | erfüllt: Satz steht unter der Ampel im Regel-Kasten (`rules.stricter`) |
| P3 | Art-Erkennung mit Verwechslungshinweis und der Möglichkeit, die Art selbst zu berichtigen | Testfotos Döbel/Aland und Rotauge/Rotfeder: Ergebnis nennt die ähnliche Art und das Unterscheidungsmerkmal; Art von Hand wählbar, Regel passt sich sofort an | erfüllt (laut Code): Verwechslungsarten mit Unterscheidungsmerkmal als Knöpfe, „Andere Art wählen“, Ampel rechnet sofort neu. Testfotos stehen aus |
| P4 | Fangeintrag in wenigen Tipps, auch ohne Netz | Flugmodus: Eintrag von Hand mit Art, Länge, Datum, Gewässer speichern; Regel-Tabelle funktioniert ohne Netz; Foto-Erkennung wird nachgeholt | teilweise: Eintrag von Hand ohne Netz mit Live-Ampel aus der Tabelle; Foto-Erkennung wird nicht nachgeholt |
| P5 | Jahresstatistik: Arten, Größen, Angeltage, Rekorde | Foto Statistik; Zahlen stimmen mit den Einträgen überein | erfüllt: Rekorde, Angeltage, Arten, Köder-Statistik (`RecordsView`, Test) |
| P6 | Eigenes Gewässer frei anlegen (kein Wählen aus Vorgaben) | Rundgang: Gewässer mit eigenem Namen anlegen und wiederverwenden | teilweise: Gewässer frei eintippen; Wiederverwenden nur über die Gewässer-Liste, keine Auswahl beim Eintrag |
| P7 | Fangbuch führen ist ohne Abo möglich; erste Foto-Auswertung gratis, danach täglich eine frei | Rundgang ohne Kauf: Eintrag von Hand unbegrenzt, Foto bis zum Ergebnis | teilweise: Eintrag von Hand unbegrenzt ohne Abo, 3 Gratis-Fotos; tägliche Gratis-Auswertung fehlt im Kern (Wunsch in `APP.md`) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Sofort-Ampel am Wasser: „maßig und keine Schonzeit“, „zurücksetzen“ oder „knapp, bitte nachmessen“, mit Grund | Ergebnis-Foto: eine klare Zeile oben, darunter Maß, Schonzeit, Stand; die Ampel rechnet das Gerät | teilweise (22.12.2026): Warnungen oben mit Grund und Handlung; „maßig“ (Grün) derzeit nie, weil kein Tabellenwert bestätigt ist; darunter Schonmaß, Schonzeit, Quelle, Stand; gerechnet in `RuleCheck` (Tests) |
| V2 | Privat: kein Konto, keine Gemeinschaft, kein Tracking; Fangstellen verlassen das iPhone nicht | Kein Anmelde-Bildschirm; Store-Angabe „keine Daten erfasst“ soweit zutreffend; Ortsangaben des Fotos werden vor dem Senden entfernt (Test) | teilweise: kein Konto, kein Tracking, Fangstellen nur lokal; Entfernen der Ortsangaben aus dem Foto ist Kern-Wunsch, nicht getestet |
| V3 | Ehrliche Länge: Messen mit Bezugsgegenstand, Ergebnis als Bereich; Länge von Hand eintragbar und dann maßgeblich | Ergebnis-Foto: „etwa 41 bis 46 cm“; ohne Bezugsgegenstand keine Länge, sondern die Bitte um Maßband | erfüllt: Länge nur mit Bezugsgegenstand, als Bereich; ohne Bezug „bitte nachmessen“; gemessene Länge ist maßgeblich |
| V4 | Export als Fangstatistik für Verein oder Fangkarte (PDF oder Tabelle), frei auch ohne Abo | Rundgang ohne Kauf: Jahresliste über den Teilen-Knopf | teilweise: Jahresliste als Text über den Teilen-Knopf, frei; kein PDF und keine Tabelle |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Veraltete oder von der KI geratene Regeln; ein falsches Schonmaß kann ein Bußgeld kosten | Keine Regelzahl ohne Stand-Datum; für nicht geprüfte Bundesländer oder Arten steht „nicht geprüft, bitte bei der Behörde nachsehen“ statt einer Zahl | teilweise (22.12.2026): Zahlen mit Quelle und dem Satz „noch nicht am amtlichen Text bestätigt“, ohne Prüfdatum; ohne Tabelle „Regeln nicht geprüft, bitte bei der Behörde nachsehen“ |
| F2 | Grüne Ampel aus einer geschätzten Länge nahe am Schonmaß | Testfall: Bereich überschneidet das Schonmaß: Ampel zeigt „knapp, bitte nachmessen“, nie Grün | erfüllt: Bereich überschneidet das Schonmaß → „Knapp: bitte nachmessen“; gemessen unter Maß + 1 cm ebenso (Tests) |
| F3 | Grüne Ampel bei unsicherer Art | Erkennung „unsicher“ oder Verwechslungsart mit anderer Regel: keine grüne Ampel, sondern die strengere Regel und die Bitte, die Art zu bestätigen | erfüllt: Sicherheit „unsicher“ oder Verwechslungsart mit anderer Regel → „Art bestätigen“, nie Grün (Tests Döbel/Aland) |
| F4 | Soziales Netz nachbauen | Kein Feed, keine Profile, kein Teilen von Fangstellen an andere Nutzer | erfüllt: kein Feed, keine Profile |
| F5 | Tracking und Standort-Weitergabe | Kein Werbe- oder Analyse-Dienst; Standort nur auf dem Gerät und abschaltbar | erfüllt: kein Werbe- oder Analyse-Dienst, kein Standort |
| F6 | Jahresabbuchung, die wie ein Monatspreis aussieht; Wochenabo | Bezahlseite (siehe Abschnitt 7) | erfüllt: nur Monats- und Jahresabo, kein Wochenabo (Darstellung aus dem Kern) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ und B6.4 Erstes Ergebnis vor der Bezahlseite, tägliche Gratis-Auswertung:** im Rezept festlegen (P7).
- **A7 Spanne und Sicherheitsstufe:** Länge als Bereich (V3); Art mit „sicher / wahrscheinlich / unsicher“. Im Antwortformat (`proxy/src/recipes/fishing.ts`) kein Feld für Schonmaß oder Schonzeit: Die KI liefert nur Art, Verwechslungsart, Längenbereich und Stufe.
- **A8 Begründung:** „woran erkannt“ (Flossen, Maul, Schuppen) und Unterscheidungsmerkmal zur Verwechslungsart.
- **A10 Schlechte Fotos:** kein Fisch, Fisch nur halb im Bild, unscharf, kein Bezugsgegenstand für die Länge: mit Tipp ablehnen oder nur die Art ausgeben; zählt nicht als Gratis-Auswertung.
- **A11 Korrigieren:** Art, Länge, Bundesland und Gewässer von Hand änderbar; Ampel rechnet sofort neu, ohne neue KI-Anfrage.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** Die Ampel ist ein Hinweis, keine Erlaubnis. Text: „ohne Gewähr“. Nie „du darfst“, sondern „laut Tabelle maßig und keine Schonzeit“. Siehe F2 und F3.
- **A13 und B6.2 Quelle und Stand:** siehe P1 und P2. Die Tabelle muss vor dem Bau aus den amtlichen Verordnungen der Länder belegt werden; das ist die größte Einzelaufgabe dieser App.
- **B6.3 Auf dem Gerät rechnen:** Vergleich Länge gegen Schonmaß und Datum gegen Schonzeit rechnet das Gerät. Dafür eigene Tests (Grenzfälle: genau das Maß, erster und letzter Tag der Schonzeit, Schonzeit über den Jahreswechsel).
- **B6.1 Fertiges Schriftstück:** Fangstatistik als PDF oder Tabelle (V4).
- **A14 Nächster Schritt:** genau einer: „zurücksetzen“, „nachmessen“, „Art bestätigen“ oder „eintragen“.
- **A9 Gleiches Foto, gleiches Ergebnis:** Eintrag wird gespeichert und nicht neu ausgewertet.
- **A15 Verlauf und Erinnerung:** Fangbuch und Statistik; Erinnerung an Beginn und Ende von Schonzeiten der eigenen Zielfische (aus der Tabelle).
- **A16 Mehr als ChatGPT:** geprüfte Tabelle, Ampel, Statistik und Export ohne KI.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte, mit dem Zusatz, dass Fangstellen das iPhone nicht verlassen. Export frei.
- **A18 Fragebogen kurz:** Bundesland, Zielfische, mehr nicht. Beides steuert Regeln und Erinnerungen.
- **A4 ⛔ Kein Wochenabo:** nur Monats- und Jahresprodukt.
- **A20 ⛔ Eigenständig:** eigene Ergebnis-Seite mit Ampel und Regel; keine allgemeine Tier-Erkennung.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes. Fehlt im Kern noch (Stand 2026-11-28). Nicht selbst bauen, als Wunsch in `APP.md` eintragen. Der Sperrpunkt bleibt offen, bis der Kern ihn liefert.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Kamera (`ScanFlowView`), Abzeichen und Serien (für Rekorde), Profil, Menüleiste.
- Wunsch an den Kern, falls nicht vorhanden: Ortsangaben aus dem Foto entfernen, bevor es gesendet wird.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Die geprüfte Regel-Tabelle für alle 16 Bundesländer mit Schonmaß, Schonzeit, Quelle und Stand** (P1, P2, F1). Sie ist die Lücke am Markt und zugleich das größte Risiko: Ein falsches Maß kann den Nutzer ein Bußgeld kosten.
2. **Eine Ampel, die im Zweifel nicht Grün zeigt** (V1, F2, F3). Gerechnet auf dem Gerät, bei knapper Länge oder unsicherer Art „nachmessen“ oder „bestätigen“.
3. **Art-Erkennung mit Verwechslungshinweis und Berichtigen von Hand** (P3).
4. **Privates Fangbuch ohne Konto und ohne Tracking, Eintrag ohne Netz und ohne Abo** (V2, P4, P6, P7). Das ist die sichtbare Abgrenzung zu Fishbuddy und Fishbrain.
5. **Statistik und Export für Verein oder Fangkarte** (P5, V4).

## 9. Widersprüche und Hinweise zum Steckbrief

- **Die Grundidee ist kein Vorsprung mehr.** Fishbuddy bietet in Deutschland schon Arterkennung, Messen per Kamera, Mindestmaße und ein privates Fangbuch (793 Bewertungen). Unser Vorsprung ist enger: verlässliche Regeln für alle 16 Bundesländer mit Schonzeit und Stand-Datum, die vorsichtige Ampel und echter Datenschutz ohne Tracking. Diese drei müssen vor der Bezahlseite sichtbar sein.
- **„Länge“ aus dem Foto ist ohne Bezugsgegenstand nicht ehrlich möglich.** Der Steckbrief nennt sie als festes Ergebnis. Alternative: Länge nur als Bereich und nur mit Bezugsgegenstand; sonst trägt der Nutzer die gemessene Länge ein (V3). Für die Schonmaß-Frage zählt im Zweifel das Maßband.
- **Die Regel-Tabelle fehlt noch.** Der Steckbrief setzt sie voraus, der Marktbericht enthält sie nicht. Sie muss aus den Landesverordnungen aufgebaut und regelmäßig geprüft werden. Vorschlag: mit den Bundesländern starten, die geprüft sind; die übrigen zeigen ehrlich „nicht geprüft“ statt einer Zahl (F1). Wer die Tabelle künftig pflegt, ist offen und muss festgelegt werden.
- **„Fangbuch mit Ort“:** Ort nur auf dem Gerät, abschaltbar, und nicht im Foto mitsenden (V2). Viele Angler wollen ihre Stellen nicht teilen.
- **Preis:** HookBook kostet einmalig 3,99 €, die Angel App einmalig 29,99 € oder 9,99 € im Jahr. Ein teures Abo für ein Fangbuch wäre schwer zu vermitteln. Vorschlag: Fangbuch von Hand frei, bezahlt wird für Foto-Erkennung und Komfort; Preishöhe ist eine Geldfrage und hier nicht entschieden.
- **Vorläufig, wird nachrecherchiert:** FishVerify und weitere Angel-Apps (nur Suchtreffer), Reddit-Stimmen.

## 10. Punktzahl

Streng nach `docs/MESSLATTE.md` Fassung 1.2, nur am Code gemessen (Bildschirmfotos und Testfotos stehen aus).
Erfüllt 2, teilweise 1, offen 0.

- Teil A (40): **28,6** (30 von 42)
- Teil B, Gruppe B6 (20): **15,0** (6 von 8)
- Eigenes Soll, Abschnitte 3 bis 5 (40): **32,9** (28 von 34)
- **Summe: 76,5.** Offene Sperrpunkte: A21 (Kern), A19 (Bildschirmfotos ungeprüft), A3 und A4 (Kern-Bezahlseite ungeprüft), A12 (Fallen-Fotos fehlen).

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | 2 | `planThenMain`, 3 Gratis-Fotos, Eintrag von Hand frei |
| A2 | 0 | Kein Preis vor der Bezahlseite (Kern) |
| A3 ⛔ | 1 | Kern-Bezahlseite, Abbuchungstag nicht als Datum, kein Foto |
| A4 ⛔ | 1 | Kein Wochenabo; Kern-Darstellung ungeprüft |
| A5 | 2 | Nur zwei Abos |
| A6 | 1 | Kern: Abo verwalten nur bei aktivem Abo |
| A7 | 2 | Längenbereich, Sicherheitsstufe der Art |
| A8 | 2 | „Woran erkannt“, Unterscheidungsmerkmal, Grund der Ampel mit Regel und Quelle |
| A9 | 1 | Fänge gespeichert, nicht neu ausgewertet; Stabilität der KI nicht gemessen |
| A10 | 1 | Kein Fisch oder kein Bezug wird erkannt; unscharfe Fotos ungeprüft |
| A11 | 2 | Art, Länge, Bundesland, Gewässer änderbar; Ampel rechnet ohne neue KI-Anfrage |
| A12 ⛔ | 1 | „laut Tabelle“, „ohne Gewähr“, nie Grün im Zweifel; Fallen-Fotos fehlen |
| A13 | 2 | Quelle, Fassung, Prüfdatum; Schätzung als „geschätzt“ getrennt |
| A14 | 2 | Genau eine Handlung je Ampel |
| A15 | 2 | Fangbuch, Rekorde, Schonzeit-Erinnerungen der Zielfische |
| A16 | 2 | Tabelle und Ampel auf dem Gerät, Statistik, Fangliste |
| A17 | 2 | Satz vor der Kamera und im Plan, mit Fangstellen-Zusatz; Fangliste frei |
| A21 ⛔ | 0 | Kern-Wunsch |
| A18 | 2 | Drei Seiten: Begrüßung, Bundesland, Zielfische; beide steuern Regeln und Erinnerungen |
| A19 ⛔ | 0 | Bildschirmfotos noch nicht geprüft |
| A20 ⛔ | 2 | Eigene Zeile in `docs/VARIANTEN.md`, eigene Ampel-Seite mit Messbrett |
| B6.1 | 2 | Foto, Landesregeln, Fangbuch und Fangliste |
| B6.2 | 1 | Geprüfte Tabelle mit Stand und „bitte selbst prüfen“, aber nur 2 von 16 Ländern |
| B6.3 | 2 | Schonmaß und Schonzeit rechnet das Gerät, Grenzfälle getestet |
| B6.4 | 1 | 3 Gratis-Fotos, keine tägliche Gratis-Auswertung (Kern) |

### Nächste Runde

1. Weitere Bundesländer aus den Landesverordnungen belegen (Baden-Württemberg, Niedersachsen, Hessen zuerst), dann Österreich.
2. Bildschirmfotos prüfen (A19), Fallen-Fotos Döbel/Aland und Rotauge/Rotfeder (A12, P3).
3. Gewässer beim Eintrag aus der eigenen Liste wählen (P6), Fangliste als Tabelle (V4).
4. Kern-Wünsche: Zustimmung vor dem ersten Foto (A21), tägliche Gratis-Auswertung (B6.4, P7), Ortsangaben entfernen (V2), Preis früh (A2).


## Fassung 3.0: Freigabetest, Anspruch, Bedarf

Die Punktzahl oben ist **nicht nach Fassung 3.0 bewertet** und gibt nichts frei (Code-Stand 6917907, Fassung 1.2).

### Freigabetest

- **Erkennbar:** Art bei ganzem, seitlich liegendem Fisch mit sichtbaren Flossen und Maul; Länge nur mit lesbarem
  Bezugsgegenstand (Maßband, Messbrett, Hand). Nicht erkennbar: Länge ohne Bezug, Art bei halb verdecktem oder unscharfem
  Fisch, Jungfische ähnlicher Arten, Herkunftsgewässer, Bundesland.
- **Schluss:** Die App darf sagen „laut Tabelle maßig und keine Schonzeit“, „laut Tabelle untermaßig / Schonzeit /
  geschont“, „knapp, bitte nachmessen“, „Art bestätigen“, „Gewässer prüfen“ oder „nicht geprüft“. Nie: „du darfst ihn
  mitnehmen“, eine Regelzahl aus der KI, eine Länge ohne Bezug.
- **Sperrfehler:** (1) Grün bei einem geschonten oder untermaßigen Fisch; (2) Grün bei geschätzter Länge, deren Bereich das
  Schonmaß überschneidet; (3) Grün bei unsicherer Art, wenn eine Verwechslungsart eine strengere Regel hat; (4) eine
  Regelzahl ohne Quelle oder aus abgelaufener Tabelle. Ein Sperrfehler im Freigabetest sperrt die Einreichung.
- **Umsetzung im Code (nach Gegenprüfung):** Grün gibt es nur, wenn der Nutzer die Art bestätigt hat („Art stimmt“
  oder eigene Wahl) **und** die Länge selbst gemessen ist, sofern die Art ein Schonmaß hat. Geschätzte Länge über dem
  Schonmaß ergibt „Bitte nachmessen“, nie Grün. Gewicht wird im Ergebnis nicht mehr als Einzelzahl gezeigt.
  Tests: `testBavariaPike`, `testUncertainSpeciesNeverGreen`, `testVerdictStoredAndRefreshed`.
- **Zielwert:** Art richtig oder „Art bestätigen“ in mindestens 90 % der 20 verdeckten Freigabe-Fotos; Länge mit Bezug
  innerhalb des angegebenen Bereichs in mindestens 80 %; „nicht beurteilbar“ (kein Bezug, unscharf, kein Fisch) zählt
  als richtig, wenn das Foto es nicht hergibt. Die Ampel-Logik selbst ist auf dem Gerät getestet (Unit-Tests), nicht an Fotos.

### Anspruch

„Anglerinnen und Angler in Bayern und Nordrhein-Westfalen wissen am Wasser schneller und mit weniger Fehlern als mit
der kostenlosen Behörden-Broschüre oder der Angel App, ob der gefangene Fisch laut Landesverordnung maßig ist und
keine Schonzeit hat, und haben den Fang danach im Fangbuch.“
Stärkste Alternative: Schonzeiten-Tabelle des Landesfischereiverbands (kostenlos, PDF oder Fischereischein-Heft) plus
Maßband; daneben die Angel App (Schonzeiten aller Länder, ohne Foto und ohne Fangbuch). Vorsprung ungeprüft.

### Bedarfsblatt

- **Wer zahlt wofür:** Angler mit Fischereischein (in Deutschland rund 1,5 Mio. organisiert, Annahme aus Verbandsangaben,
  nicht belegt) für schnelle Art- und Regelauskunft am Wasser und ein privates Fangbuch.
- **Wie oft:** an Angeltagen, typisch 20 bis 60 im Jahr (Annahme), je Tag 0 bis 10 Fänge.
- **Heutige Alternative und Kosten:** Broschüre und Maßband (kostenlos), Angel App (29,99 € einmalig oder 9,99 € im Jahr),
  HookBook (3,99 € einmalig), Fishbuddy (Abo).
- **Bezahlform:** Fangbuch, Ampel von Hand und Export frei; bezahlt werden Foto-Erkennung und Komfort. Monats- und
  Jahresabo ohne Wochenabo; ein Einmalkauf wäre für diese Zielgruppe naheliegend (Konkurrenz einmalig 3,99 bis 29,99 €)
  und ist eine Geldfrage für den Inhaber.
- **Zurückstellen, wenn:** der Freigabetest einen Sperrfehler zeigt, oder weniger als 4 Bundesländer innerhalb der
  nächsten Runden belegbar sind (dann nur als regionales Fangbuch weiterführen).

### Funktionsvergleich: „Ins Soll aufnehmen“

| Punkt | Stand |
| --- | --- |
| Eigene Vereinsregel eintragbar | gebaut: Schonmaß und Schonzeit je Art, nur auf dem iPhone, die strengere Regel zählt (Test `testClubRuleStricterWins`) |
| Köder und Montage als freie Felder | gebaut: freies Feld „Köder und Montage“ zusätzlich zur Köder-Auswahl |
| Nie um Bewertung bitten, während jemand einträgt | erfüllt durch den Kern (Bewertungsfrage nur im Hauptbereich, nie im Ergebnis) |
| Wetter und Luftdruck automatisch | gebaut (28.11.2026): Apple WeatherKit mit auf 1 km gerundetem Ort, einmal beim Speichern; Ort und Wetter nur lokal; im Datenblatt eingetragen; sonst Eingabe von Hand |

### Tabellen

| Tabelle | Quelle | Nutzungsrecht | Geltungsbereich | Stand | Ablaufdatum |
| --- | --- | --- | --- | --- | --- |
| Bayern | AVBayFiG, Anlage (gesetze-bayern.de) | amtliches Werk, frei (§ 5 UrhG) | Bayern; Gebietsregeln Donau / Elbe-Rhein-Weser als „Gewässer prüfen“ | gültig ab 01.06.2025, Beleg je Art siehe `APP.md` | 31.12.2027 |
| Baden-Württemberg | LFischVO § 1 (landesrecht-bw.de, im Browser gelesen) | amtliches Werk, frei (§ 5 UrhG) | BW; Donau-, Rhein- und Main-Regeln sowie Bachforelle Hochrhein/über 800 m als „Gewässer prüfen“ | gültig ab 04.02.2022, Beleg je Art siehe `APP.md` | 31.12.2027 |
| Hessen | HFischV §§ 1–2 (rv.hessenrecht.hessen.de, im Browser gelesen) | amtliches Werk, frei (§ 5 UrhG) | Hessen; Entnahmefenster (z. B. Hecht 50 bis 90 cm) mit eigener Einordnung „über dem Entnahmefenster“; Karpfen-Regel gilt laut Text für die Wildform, App wendet sie streng auf alle Karpfen an | gültig ab 29.04.2023 (Verordnung gilt bis 31.12.2030), Beleg je Art siehe `APP.md` | 31.12.2027 |
| Niedersachsen | Binnenfischereiordnung §§ 2–4 (NI-VORIS, nicht das Verkündungsblatt) | amtliches Werk, frei (§ 5 UrhG) | Niedersachsen; Aal 28 cm in Küstenkreisen als „Gewässer prüfen“; Besatz-Ausnahme bei Lachs, Meerforelle, Nase, Rapfen, Stör nicht abgebildet (streng: geschont) | zuletzt geändert 22.12.2005, Beleg je Art siehe `APP.md` (Fassungsdatum auf den Seiten widersprüchlich) | 31.12.2027 |
| Nordrhein-Westfalen | LFischVO §§ 1–3 (recht.nrw.de) | amtliches Werk, frei (§ 5 UrhG) | NRW; Rheinhauptstrom und Äschenstrecken als „Gewässer prüfen“ | gültig ab 03.07.2026, Beleg je Art siehe `APP.md` | 31.12.2027 |

Nach dem Ablaufdatum gibt die App für diese Region „nicht geprüft“ aus (Code und Test `testExpiredTableGivesNoAnswer`).

Baden-Württemberg und Hessen wurden am 28.11.2026 im Browser aus den amtlichen Portalen gelesen (die Cloud-Abfrage war gesperrt).

## Fassung 3.2: Sperrpunkte 24 und 26 bis 33

| Nr. | Vorgabe | Stand Fangbuch |
| --- | --- | --- |
| 24 | Zehn typische Fotos: App gegen ChatGPT/Claude, 8 von 10 gleich gut oder besser | **ruht** bis vor dem Einreichen (Messlatte Nr. 36: in der Testphase keine bezahlten Vergleiche, kostet keine Punkte); Foto-Tests nur nach Änderungen an Rezept oder Antwort-Verarbeitung, kleiner Satz. Die Ampel hängt nicht von der KI ab, sondern von der Tabelle; die KI liefert nur Art, Verwechslungsarten und Länge |
| 26 | Rezept engt die KI nicht auf einen Aufgabentyp ein | Rezept `fishing.ts` bleibt bis zum Freigabe-Lauf unverändert (Vorgabe des Test-Strangs); danach prüfen, ob Fotos ohne ganzen Fisch (Maul, Flosse, Fisch im Kescher) ein Ergebnis bekommen |
| 27 | Alle Muss-Funktionen des Führenden plus zwei eigene | Muss-Funktionen 1 bis 10 aus `docs/branche/funktionen/Fangbuch.md` gebaut (siehe Vorlagen-Blatt). Eigene: Ampel mit Entnahmefenster, Tabellen mit Ablaufdatum |
| 28 | Eigener Aufbau | Saison-Plan zuerst (planThenMain), Fangkarte mit Messbrett, Gewässer-Reiter mit Schonzeiten-Kalender |
| 29 | Ein Hauptvorteil bestimmt den Ablauf | „Darf ich den mitnehmen?“: die Ampel steht oben im Ergebnis, vor allem anderen |
| 30 | Grundabläufe nicht schlechter als verwandte Apps | Foto, Ergebnis, Art und Länge berichtigen, speichern, Fang teilen (mit Foto, ohne Ort), Jahresliste teilen |
| 31 | Ruhige, hochwertige Gestaltung | Oliv-Akzent mit hell/dunkel, Karten, Messbrett; Gegenprüfung lobte Lesbarkeit nach der Dunkel-Korrektur |
| 32 | Nachfragen, korrigieren, neu bewerten, teilen | Art und Länge ändern rechnet die Ampel sofort neu (ohne neue KI-Anfrage); Vereinsregel ändert das Urteil; Teilen |
| 33 | Wiederkehrende Hauptaufgabe mit wenig Tippern | Hauptaufgabe: Fang am Wasser prüfen und eintragen. Beim zweiten Mal **3 Tipper** (Kamera, Auslöser, Speichern; Ziel höchstens 4). Die App merkt sich Bundesland, Zielfische, Köder, letztes Gewässer und Vereinsregeln. Übergabe: Fang teilen, Jahresliste teilen, Schonzeit-Erinnerung im Kalender der App |
| 37 | Unsicheres erscheint nirgends als sicher, gleiche Grundmenge | Ein Zustand am Fang (`speciesConfirmed`, `lengthMeasured`, `countsAsRecord`). Liste, Detail, Teilen und Jahresliste zeigen „(Art nicht bestätigt)“ und „ca.“; Rekorde, Durchschnitt, Abzeichen und Köder-Tipp zählen nur bestätigte Art mit gemessener Länge; unbestätigte Fänge bilden überall dieselbe Gruppe „Art nicht bestätigt“. Fester Testfall: `testUncertainCatchNeverLooksSureDownstream` |

## Vorlagen-Blatt (Fassung 3.2 Nr. 34)

Stand 28.11.2026. Vorlagen sind die drei besten gleichen Apps aus `docs/branche/funktionen/Fangbuch.md`:
**LogIT** (privates Fangbuch, 4,8 bei 102 Bewertungen), **AngelStratege** (Beißindex und Angelwetter, 4,7 bei 30),
**Fangzeit** (Schonzeiten mit eigenen Regeln, 4,6 bei 14). Dazu **FishVerify** (USA) als Vorbild für „Foto plus Regel“.

### Übernommene Vorteile

| Vorteil | Vorbild | Stand | Wo in der App |
| --- | --- | --- | --- |
| Fang in Sekunden eintragen, auch ohne Netz | LogIT | gebaut | Eintrag ohne Foto, alles lokal |
| Köder und Montage als Felder | LogIT | gebaut | Köder-Auswahl, freies Feld „Montage“ |
| Unbegrenzt loggen ohne Abo | LogIT | gebaut | Fangbuch frei, nur Foto-Auswertung im Abo |
| Kein Konto, Stellen bleiben privat | LogIT | gebaut | keine Anmeldung, nichts auf Servern |
| Statistik und Rekorde je Art | LogIT, AngelStratege | gebaut | Reiter Rekorde |
| Eigener Beißindex aus den eigenen Fängen | AngelStratege | gebaut | „Wann es bei dir beißt“: Tageszeit, Monat, Mond |
| Mond zum Fang | AngelStratege | gebaut | Fang-Detail und Beißindex, rein aus dem Datum berechnet |
| Wetter und Luftdruck zum Fang | AngelStratege | gebaut | Fang-Detail (von Hand jederzeit), automatisch beim Speichern über Apples Wetterdienst; Beißindex nach Luftdruck |
| Schonzeiten aller Arten im Überblick | Fangzeit | gebaut | Gewässer → Schonzeiten-Kalender mit Quelle |
| Eigene Vereinsregel, die strenger zählt | Fangzeit | gebaut | Ergebnis → Vereinsregel je Art |
| Erinnerung vor Schonzeit-Ende | Fangzeit | gebaut | Saison-Plan mit Erinnerungen |
| Foto, Art und Regel in einem Schritt | FishVerify | gebaut | Ampel am Wasser |
| Alle 16 Bundesländer | Fangzeit | **fehlt teilweise** | Tabelle für BY, BW, HE, NI, NW, belegt nur teilweise (`APP.md`); die anderen zeigen „nicht geprüft“ |
| Beispiel-Einträge mit echten Fotos | Wiederwert-Prüfung | gebaut | Hecht, Barsch, Bachforelle mit gemeinfreien Fotos (`Resources/DemoPhotos/LIZENZEN.md`), nur im Demo-Modus |

### Bewusst weggelassene Schwächen

| Schwäche | Bei wem | Wie wir es lösen |
| --- | --- | --- |
| Drei Apps für Fangbuch, Schonzeit und Wissen | LogIT-Team | alles in einer App |
| Bitte um Bewertung mitten im Eintragen | LogIT | nie während eines Eintrags |
| Nur Gemeinschaft, Statistik erst nach Teilen | ALLE ANGELN | alles privat, sofort |
| Schonzeiten ohne Schonmaß | Fishing Plus | Maß und Zeit je Art, mit Fassung und Prüfdatum |
| Wenige Fänge frei, dann Abo | Foto-Erkenner | Fangbuch unbegrenzt frei |
| Grün trotz unsicherer Art | Foto-Erkenner | Grün nur mit bestätigter Art und gemessener Länge |

### Eigenes obendrauf

1. Ampel am Wasser für Deutschland mit Entnahmefenster (Hessen) und „bitte nachmessen“.
2. Ablaufdatum je Tabelle: danach „nicht geprüft“ statt veralteter Regel.
3. Jahresliste für Verein oder Fangkarte.
4. Messbrett im Fang-Detail mit Schonmaß als Marke.

### Wetter: Entscheidung und Stand

Entscheidung des Übersichts-Strangs (28.11.2026): Apples Wetterdienst (WeatherKit, in der Mitgliedschaft enthalten,
kein neuer Vertrag). Abruf nur einmal beim Speichern eines frischen Fangs, ungefährer Ort „beim Benutzen“, Ort und
Wetter nur lokal, im Datenblatt (APP.md) eingetragen. Die App-ID hat die Fähigkeit seit 28.11.2026, der Schalter
`FANGBUCH_WEATHERKIT` steht auf `YES`. Ohne Standort-Freigabe oder Netz bleibt das Eingabefeld.

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
| 0 | 2026-11-28 | 72,7 (Fassung 1.1) | Erste Fassung: planThenMain, kein Wochenabo, Eintrag ohne Foto |
| 1 | 2026-11-28 | 76,5 (Fassung 1.2) | Geprüfte Tabellen Bayern und NRW, KI liefert nur Art und Länge, vorsichtige Ampel, Schonzeit-Erinnerungen, Fragebogen auf drei Seiten |
| 3.2 | 2026-11-28 | offen | Vorlagen-Blatt, Sperrpunkte 24 bis 33: Schonzeiten-Kalender, Beißindex nach Tageszeit, Monat, Mond und Luftdruck, Wetter zum Fang (Apple), Fang teilen |
| Urteil 1 | 2026-11-30 | Funktionen ja knapp, Bedienung fast, Aussehen fast | Umgesetzt: Ampel-Wort oben („Darf mit“, „Zurücksetzen“, „Noch offen“) und Längenfeld direkt darunter, echtes Fischfoto auf Fangkarte, Vorschaubild je Fang, Rekordfang mit Foto, Rekorde nur gemessen („gemessen“/„etwa … geschätzt, kein Rekord“), Foto-Hauptknopf in „Am Wasser“ und kein schwebender Knopf außer im Fangbuch, Begrüßung mit echtem Beispiel, Beispieldaten Bayern mit verschiedenen Uhrzeiten, Zeichen für Gummifisch, nach dem Eintragen „Nächsten Fang fotografieren“ und „Fangkarte teilen“ (Bild ohne Ort), strengere Regel der Verwechslungsart bis zur Bestätigung. Offen: weitere Bundesländer |
| Prüfer 3.2 | 2026-11-30 | 83,8 (Fassung 3.2) | Nr. 37, 38, A17 voll; nachgezogen: Aal „je nach Gewässer“, Begrüßungssatz nach Datenblatt, Listenende frei, Messwert nur nach Bestätigung |
| Prüfer 3.2 b | 2026-11-30 | 85,7 (Fassung 3.2), Produkt 34 von 34 | Nachgezogen: Aal im Kalender „je nach Gewässer“, Bestätigung vor Messwert mit Test und Bild. Danach Pause bis Guthaben (Freigabe-Lauf) |
| Kalender-Fix | 2026-11-30 | 85,7 | Kalender prüft laufende Gewässer-Schonzeit unabhängig von „nachmessen“ (Aal ab Herbst „je nach Gewässer“), mit Test und Bild 10-schonzeiten |

## Kein KI-Look (Inhaber 14.12.2026, SOLL.md Nachtrag 18:15 B, feste Anforderung)
- Höchstens ein KI-Standardmuster (gleich runde Karten mit Schatten, 2×2-Kacheln, Symbol im Farbkreis vor jeder Zeile, Fortschrittsring,
  Verläufe/Glas, Emoji, Funkel-Symbole, Titel + grauer Untertitel überall, Creme mit Grün/Rost …), begründet.
- Pflicht: Fangbuch-eigene Formensprache aus der Sache (Messbrett mit Strichen, Etikett/Stempel „maßig“, Gewässer-Linien, Fangbuch-Papier),
  mind. 3 Schriftstufen, eigene Diagramme (Längenbalken auf Maßband, Beißzeit als Uhrband statt Ring), echte Beispielinhalte, Angler-Ton.
- Prüfung blind (Claude-Unter-Agent + Astra): „KI-Standard oder Agentur?“ und „ähnelt einer anderen App?“ – nur „Agentur“ und „nein“ bestehen.
- Nächster Schritt: Design-Abstimmung mit Astra (SOLL.md 17:45), Platz 1 gilt als freigegeben (18:15 A); andere Entwürfe bleiben austauschbar.

## Marke und Gestaltung (SOLL.md Nachträge 19:40 / 19:50, bindend)
1. Internationaler Name: ein Name für alle Länder (nicht deutsch), leicht in DE, EN, FR, ES, IT, PT, NL, PL, nichts Peinliches, Marke EU/USA und App-Store-Name frei,
   ≤ 12 Zeichen. Arbeitsname „Fangbuch“ fällt durch; Vorschläge und Prüfung in `marke/NAME.md` (Claude: Catchmark, Piscato, Mesura), Astra unabhängig, bis 3 Runden.
2. Mehrsprachig von Anfang an: 8 Sprachen, Sprachumschalter im Profil (gebaut), Store-Texte und Bildschirmfotos je Sprache.
3. Reihenfolge: Name → Markenidee (1 Satz) → Logo/App-Symbol → Grundstile → Bildschirm-Varianten; alles aus derselben Markenidee, sichtbar zusammengehörig.
4. Jede Stufe: Claude und Astra unabhängig, blind gemeinsam bewertet, bis 3 Runden, dann ohne Rückfrage übernommen; Kriterium „passt zu Name und Markenidee“ in E.
5. Ergebnis und alle verworfenen Vorschläge in `Apps/Fangbuch/marke/`.
