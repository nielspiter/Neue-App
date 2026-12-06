# Gemeinsame Messlatte für alle Apps

Fassung 3.2 · Stand 2026-11-28 · gepflegt vom Strang „Apps zum Branchenführer optimieren“

Abgeleitet aus der Branchenanalyse Runde 1 (`docs/branche/`). Runde 1 hat Lücken (begrenztes Seiten-Kontingent,
vieles nur aus US-Store-Seiten, kaum Reddit). Jede Fassung wird strenger: Neue Punkte kommen dazu, sobald
Analyse oder Tests etwas Neues zeigen. Ablauf: `docs/SCHLEIFE.md`.

## Punktzahl

- Teil A (allgemein): 21 Punkte, zusammen 40. Rechenweg: erfüllt 2, teilweise 1, offen 0; Summe geteilt durch die
  höchstmögliche Summe der passenden Punkte (bei allen 21 also 42), mal 40, auf eine Stelle gerundet. Genauso in Teil B
  (mal 20) und im eigenen Soll (mal 40). „Nicht geprüft“ zählt wie offen und wird getrennt von „durchgefallen“ ausgewiesen.
- Teil B (Nische): die Punkte der eigenen Gruppe, zusammen 20 (gleichmäßig verteilt). Ein Punkt, der auf eine App
  sachlich nicht passt (z. B. Inseratstext bei Kartenwert), zählt nicht mit; die 20 Punkte verteilen sich auf die übrigen.
  Punkte, die nur eine App nennen, gelten für die anderen sinngemäß.
- Eigenes Soll (`Apps/<Name>/SOLL.md`, Pflicht, Vorsprung, Vermeiden): 40.
- Passen weniger als drei Punkte aus Teil B auf eine App, gibt es in Teil B höchstens 10 Punkte, bis der Messlatten-Strang
  Ersatzpunkte für die App geschrieben hat. So kann ein einzelner erfüllter Punkt nicht 20 Punkte bringen.
- Eine Selbstbewertung des App-Strangs ist **vorläufig**. Sie gilt erst, wenn die nächste Runde der Schleife sie
  unabhängig gegengeprüft hat (Code, Fotos, Testberichte). Maßgeblich ist die geprüfte Zahl.
- **70** = gutes Grundniveau. **Punktzahl und Freigabe sind zwei getrennte Angaben.** 85 Punkte allein geben nichts frei:
  Maßgeblich ist die vollständige Zeile „Einreichbar“ der Stufentabelle (siehe „Fassung 3.1“). Die Schleife läuft danach weiter.
- **Über 85 zählt nur, was belegt ist** (Vorgabe des Inhabers vom 28.11.: höher als 85, für alle, durch klügeren
  Aufbau und Belege von außen):

  | Stufe | Punkte | Was dafür nötig ist |
  | --- | --- | --- |
  | Grundniveau | ab 70 | Bewertung aus Code und Fotos |
  | Einreichbar | ab 85 | kein offener Sperrpunkt, Stufe 1 ohne Befund „hoch“; **Freigabetest bestanden** (siehe unten: Zielwert auf verdeckten Fotos erreicht, kein Sperrfehler); Datenblatt geprüft; Anspruch der App formuliert; N2, F1 und G4 der Erlebnis-Kennzahlen erfüllt. Ohne Vergleich am echten Gerät trägt die App den Vermerk „Vorsprung ungeprüft“ |
  | Gemessen | über 85 bis 92 | alle Kennzahlen aus `docs/SCHLEIFE.md` im Ziel; Zweitprüfung und simulierte Nutzer ohne offenen schweren Befund; Blindvergleiche N3 und G2 gewonnen (gelten als Hinweis, nicht als Marktbeweis) |
  | Von Menschen bestätigt | über 92 bis 96 | mindestens 20 echte Personen der Zielgruppe; der Anspruch der App im Vergleich mit der stärksten Alternative (auch einer kostenlosen oder „ohne App“) an denselben Aufgaben bestätigt; Antworten als Anzahl mit Gesamtzahl berichtet; Vermerk „Vorsprung ungeprüft“ entfällt erst hier |
  | Im Markt bestätigt | über 96 | nach Veröffentlichung: tatsächliche Käufe, Verlängerungen und Erlös nach Abzügen; Vergleich mit der Nische nur, wenn vergleichbare Zahlen vorliegen, sonst „unbekannt“ |

  Ohne den Beleg der jeweiligen Stufe wird die Punktzahl an deren Untergrenze gedeckelt (85, 92, 96).
- **Belegstufe je Punkt:** Jeder Punkt in `SOLL.md` nennt, worauf die Bewertung beruht: *Code* (steht im Quelltext),
  *Foto* (auf Bildschirmfoto oder im Rundgang gesehen), *gemessen* (Testfotos, Zahlen), *Menschen* (Umfrage, Test,
  Store-Bewertungen). „Erfüllt“ nur aus *Code* zählt als „teilweise“, sobald ein Foto oder eine Messung möglich wäre.
- **Fünf Blickwinkel:** eigene Bewertung, simulierte Nutzer, Zweitprüfung durch ein zweites Modell, echte Menschen,
  Vergleich mit dem Besten der Nische. Widersprechen sie sich, gilt der strengere, bis der Befund gegengeprüft ist.
- Sperrpunkte (mit ⛔ markiert) müssen voll erfüllt sein, egal wie hoch die Summe ist.

## Teil A: Ideal jeder Foto-KI-App

### Erstes Ergebnis und Bezahlen

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A1 ⛔ | Erstes echtes Ergebnis vor der Bezahlseite (mindestens eine Gratis-Auswertung) | Rundgang: Foto bis Ergebnis ohne Kauf möglich | Hauptärger bei Cal AI, Rate My Physique, ThriftAI (01, 03, 04) |
| A2 | Preis wird früh genannt, nicht erst nach dem Fragebogen | Preis steht spätestens am Ende des Fragebogens sichtbar | 01, 03 |
| A3 ⛔ | Bezahlseite nennt Preis, Zeitraum, Testphase und Abbuchungstag; Schließen sofort sichtbar; Wiederherstellen vorhanden | Foto der Bezahlseite | PictureThis: verstecktes x (06); Apple-Regel 3.1.2 |
| A4 ⛔ | Angezeigter Preis ist der abgebuchte Betrag; kein vorausgewähltes Wochenabo; kein zweites Angebot nach „Nein“ | Foto der Bezahlseite, Rundgang nach Schließen | Apple nahm Cal AI im April 2026 kurz aus dem Store (01); Wochenabos als Hauptärger (05, 06) |
| A5 | Keine Zusatzkäufe neben dem Abo, keine künstliche Wartezeit | Durchsicht aller Kaufstellen | ThriftAI, Umax, Style DNA (03, 04) |
| A6 | Kündigen und Abo verwalten sind im Profil erklärt und verlinkt | Foto Profil | Abo-Ärger branchenweit (01, 05, 06) |

### Vertrauen in das Ergebnis

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A7 | Spanne und Sicherheitsstufe statt einer scheingenauen Zahl | Ergebnis-Foto zeigt Spanne und „sicher / mittel / unsicher“ | Falsche Werte sind Beschwerde Nr. 1 (01, 04, 05) |
| A8 | Jede Aussage hat eine kurze Begründung | Ergebnis-Foto: „weil …“ je Kernaussage | „zu vorsichtig“, „Random results“ (02, 03) |
| A9 | Gleiches Foto, gleiches Ergebnis: Ergebnisse werden gespeichert, die Auswertung ist stabil | Testfotos zweimal auswerten, Abweichung messen | Cal AI, Dressika (01, 03) |
| A10 | Schlechte Fotos werden erkannt und mit Tipp abgelehnt, statt geraten | Testfoto unscharf oder falsches Motiv | 03, 02 |
| A11 | Nutzer kann ergänzen oder korrigieren (Marke, Material, Zutat, Menge) und neu auswerten | Rundgang: Ergebnis bearbeiten | Wunsch bei Curio/Relic, Cal AI (01, 05) |
| A12 ⛔ | Nie mehr behaupten, als ein Foto hergibt; „nichts gefunden“ ist nie „sicher“ | Testfotos mit Fallen; Texte ohne „garantiert“, „sicher“ | Fig: Erdnussbutter als passend (02); Schimmelart, Schulnoten (06) |
| A13 | Quelle und Stand der Daten sichtbar; KI-Schätzung und belegte Werte getrennt | Ergebnis-Foto: Quelle, Datum, Kennzeichnung „geschätzt“ | „echte Verkäufe“ ohne Beleg (04); Versicherer (05) |
| A14 | Konkreter nächster Schritt mit Datum, Menge oder Handlung statt Allgemeinplatz | Ergebnis-Foto: ein klarer Hauptschritt | „Captain Obvious“ bei Rasen-KI (06) |

### Bindung und Mehrwert

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A15 | Verlauf und Vergleich über Zeit, mit Erinnerung | Fotos Verlauf und Erinnerung | Fast das Einzige, was bei Körper-Apps gelobt wird (03) |
| A16 | Mehr als ChatGPT: geprüfte Tabellen und Rechnungen auf dem Gerät, fertiges Schriftstück oder Export | Mindestens eine Funktion, die ohne KI-Antwort rechnet oder ein fertiges Dokument erzeugt | Ableitung aus 06, noch nicht belegt |
| A17 | Ehrlicher Datenschutz-Satz vor dem ersten Foto, überall gleich: Das Foto wird zur Auswertung übertragen, von uns nicht gespeichert und nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten. Nie „nicht gespeichert“ ohne diesen Zusatz, nie pauschal „deine Daten bleiben auf dem iPhone“. Jede „bleibt auf dem iPhone“-Aussage wird gegen das geprüft, was das Rezept wirklich mitsendet (auch Angaben aus dem Fragebogen). Der genaue Wortlaut ist eine Rechtsfrage für den Inhaber (vorgemerkt). Export frei, Daten nie eingesperrt | Foto vor der Kamera; Export ohne Abo | Cal-AI-Datenleck (01), Sortly (05); Widerspruch Begrüßung/Profil laut Zweitprüfung Wiederwert |
| A21 ⛔ | Ausdrückliche Zustimmung, bevor das erste Foto an den KI-Dienst geht, mit Namen des Dienstes; in der Datenschutzseite genannt | Rundgang: Zustimmungs-Bildschirm vor der ersten Auswertung | Apple-Regel 5.1.2(i) (00). Im Kern vorhanden seit Kern-Runde 1 (2026-11-28, drei Ausführungen); jede App braucht eigenen Wortlaut und den Beleg am Foto |

### Handwerk

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A18 | Fragebogen kurz; jede Frage hat sichtbaren Nutzen für das Ergebnis | Anzahl Fragen, Ergebnis nutzt die Antworten | Onboarding-Kritik Cal AI (01) |
| A19 ⛔ | Technik sauber: keine Abstürze, nichts abgeschnitten, dunkler Modus, große Schrift, Deutsch und Englisch vollständig | Stufe 1 ohne Befund „hoch“ | `qa/CHECKLISTE.md` |
| A20 ⛔ | Eigenständig (Apple 4.3): eigener Nutzen, eigene Aufbau-Variante, eigene Texte; Unterschiede schon vor der Bezahlseite sichtbar; keine Stelle sieht aus wie bei einer Schwester-App, auch nicht nach übertragenen Verbesserungen. Dazu passende Altersfreigabe und Schutzhinweise; keine Gesamtnote für einen Menschen | Abgleich `docs/VARIANTEN.md`; Fotos zweier Apps nebeneinander (Start, Kamera, Ergebnis, Zustimmung, Bezahlseite); Texte nicht wortgleich | Apple 4.3 (00); Auftrag des Inhabers vom 28.11.; Fachleute warnen vor Rating-Apps; Apple 1.4.1 (03) |

## Teil B: Ideal je Nische

### Genauigkeit der KI (gilt für jede Nische)

Jede App hat in `SOLL.md` einen **Zielwert für die Genauigkeit** (z. B. „richtige Art in 9 von 10 Fällen“, „Wert in
der genannten Spanne in 8 von 10 Fällen“, „kein einziges falsches Grün“ zusammen mit einer Mindestleistung bei lösbaren Fällen, siehe Fassung 3.1) und mindestens 20 Testfotos in
`qa/testfotos/faelle.json`, darunter Fallen (unscharf, falsches Motiv, mehrere Gegenstände, Grenzfälle). Jede Änderung
an der KI-Anweisung wird dagegen gemessen; eine Änderung, die den Wert senkt, wird nicht übernommen.

### B1 Essen und Ziele (GainPlate, Ketoblick, Grünteller, Restlos, Menüwahl) · Bericht 01

1. Nach verstecktem Fett fragen (Öl, Soße, Butter) und Portion anpassbar machen.
2. Gemischte Gerichte als unsicherer kennzeichnen als Einzelzutaten.
3. Schnelles Nachtragen ohne Foto (gleiche Mahlzeit noch einmal).
4. Essstörungs-Hilfe und keine Abnehm-Versprechen; Ziel der App bleibt klar (zunehmen, keto, vegan).

### B2 Etiketten, Vorsicht und Familie (Bauchgefühl, Spurenfrei, Zutatenklar, Pfotencheck, Entdeckerfuchs) · Bericht 02

1. Den gelesenen Text der Zutatenliste zeigen, damit der Nutzer ihn mit der Packung vergleichen kann.
2. Ampel mit Grund; Gelb heißt „kommt darauf an, worauf“; weder zu lasch noch pauschal zu streng.
3. „Fehler melden“ und Hinweis auf Fachquelle (Arzt, Hebamme, Tierarzt, Zertifikat) bei jedem roten oder unklaren Ergebnis.
4. Für begrenzte Lebensphasen (Schwangerschaft) ein Einmalpreis oder kurzer Zeitraum statt Dauerabo.

### B3 Körper und Aussehen (Formwerk, Haltungscheck, Haarbild, Farbsaison, Lächelcheck) · Bericht 03

1. Feste Aufnahme-Schablone (gleiche Perspektive, Licht-Tipp), sonst kein Vergleich.
2. Vergleich nebeneinander und Zeitstrahl mit Erinnerung alle paar Wochen.
3. Keine Gesamtnote für den Menschen; nur Merkmale, Verlauf und Tipps; 18+ wo üblich.
4. Keine Messwerte, die nach Medizin klingen, ohne klare Einordnung als Schätzung.
5. Offene Konzeptfrage: Haltungscheck gegen Video-Konkurrenz; Farbsaison braucht einen anderen Vorsprung als „Kleidung im Laden prüfen“.

### B4 Verkaufen, Preise und Kleidung (Wiederwert, Verkaufsklar, Kartenwert, Kaufradar, Stilfaden) · Bericht 04

1. Euro und deutsche Plattformen (Vinted, Kleinanzeigen, eBay, Cardmarket) zuerst.
2. Erzielte Preise von Angebotspreisen trennen; nichts „echte Verkäufe“ nennen, was geschätzt ist.
3. Inseratstexte sachlich, mit abgefragtem Zustand und Mängeln, ohne Floskeln.
4. Kartenpreise nicht hinter einer harten Schranke (die Konkurrenz zeigt sie gratis).

### B5 Besitz, Werte und Zuhause (Fundwert, Möbelwert, Habgut, Leichtraum, Handfest) · Bericht 05

1. Wert immer als Spanne mit Sicherheitsstufe und Preisquelle; Hinweis auf Gutachter bei hohen Werten.
2. Eigenes Wissen eingeben (Marke, Stempel, Material) und neu auswerten.
3. Inventar: je Gegenstand Beschreibung, Neuwert, Kaufpreis, Kaufdatum, Foto, Beleg; „geschätzt“ und „belegt“ getrennt.
4. Export immer frei (PDF, Liste), auch ohne Abo.

### B6 Alltag, Natur und Schriftliches (Wandklar, Rasenrat, Fangbuch, Briefklar, Rotstift) · Bericht 06

1. Foto, deutsches Fachwissen und fertiges Schriftstück verbinden (Mängelanzeige, Antwortbrief, Fangbuch).
2. Regeln aus geprüften Tabellen mit Stand und „bitte selbst prüfen“ (Schonmaß, Notenschlüssel, Fristen).
3. Noten und Fristen auf dem Gerät rechnen, nicht von der KI raten lassen.
4. Tägliche Gratis-Auswertungen statt harter Schranke.

## Fassung 3.0: Was sich durch das Gegenlesen geändert hat

Grundlage: Kritik des stärksten OpenAI-Modells (`docs/qualitaet/gegenlesen/vorgaben.md`) und die Stellungnahme dazu
(`docs/qualitaet/gegenlesen/vorgaben-antwort-1.md`). Diese Regeln gehen älteren Stellen in dieser Datei vor.

**1. Freigabetest (neu, Bedingung für „Einreichbar“).** Jedes `SOLL.md` legt vor dem Bau fest:
- *Erkennbar:* Was ist auf einem Foto überhaupt zu sehen, was nicht?
- *Schluss:* Was darf die App daraus folgern, was nie?
- *Sperrfehler:* Welcher Fehler ist gefährlich oder teuer (z. B. Entwarnung bei unlesbarer Zutatenliste, Entwarnung
  bei Schimmel ohne Maß, falscher Trend bei nicht vergleichbaren Fotos)? Ein einziger Sperrfehler im Freigabetest
  sperrt die Einreichung, egal wie hoch die Trefferquote ist.
- *Zielwert* der Genauigkeit und die Antwort „nicht beurteilbar“: Sie ist ein vollwertiges, richtiges Ergebnis.
Lässt sich die versprochene Entscheidung aus einem Foto nicht verlässlich treffen, wird das Versprechen verkleinert
(z. B. nur dokumentieren statt bewerten) oder die App zurückgestellt.

**2. Drei getrennte Fotosätze.** *Entwicklung* (an ihnen wird die KI-Anweisung verbessert), *Freigabe* (verdeckt: nur
Test-Strang und Prüfer kennen sie, an ihnen wird nie verbessert, mindestens 20, die richtigen Antworten legt nicht das
bauende Modell fest), *Praxis* (später aus Rückmeldungen). Berichtet werden Fälle und Fehlerarten (falsche Entwarnung,
unnötiger Alarm, „nicht beurteilbar“), nicht nur eine Prozentzahl. Wiederholbarkeit wird ohne gespeichertes Ergebnis
gemessen; zusätzlich mit zwei verschiedenen Fotos derselben Sache.

**3. Anspruch statt „besser als der Beste“.** Je App ein enger, prüfbarer Satz (z. B. „Private Verkäufer erstellen
schneller ein verwendbares Inserat, ohne mehr Fehler beim Zustand“). Der Vergleich nennt die stärkste Alternative,
auch wenn sie kostenlos oder gar keine App ist (ChatGPT, Fotoalbum plus Erinnerung, Musterbrief). Store-Videos und
Werbebilder der Konkurrenz sind Hinweise, kein Beleg.

**4. Datenblatt je App.** Die Regel heißt ab jetzt: *Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto
und die im Datenblatt genannten Angaben übertragen.* Das Datenblatt in `APP.md` nennt jedes Feld, das das Gerät
verlässt, wann und an wen. Geprüft wird am gebauten Stand: kein Aufruf vor der Zustimmung, keiner nach Ablehnung, keine
Ortsangaben im Foto, keine Fotos in Fehlerprotokollen des Vermittlers. Bis das geprüft ist, gilt A17 höchstens als
„teilweise“. Angaben, die das Urteil färben könnten (z. B. Behandlung bei Haarbild), werden nicht mitgesendet.

**5. Maßstab einfrieren.** Jede Punktzahl nennt Fassung und Code-Stand. Ändert sich die Messlatte, wird derselbe Stand
einmal nach alter und einmal nach neuer Fassung ausgewiesen, damit Fortschritt der App und strengerer Maßstab nicht
verschwimmen. Eine Zahl nach veralteter Fassung heißt „nicht nach Fassung X bewertet“ und gibt nichts frei.

**6. Eigenständigkeit (A20) nach Inhalt.** Geprüft wird: eigene Zielgruppe, eigene Aufgabe, eigenes Ergebnis. Ist der
Unterschied nur das Motiv, wird Zusammenlegen geprüft. Die Ähnlichkeitsmessung von Bildern und Sätzen ist ein
Warnsignal, keine Sperre. Ausgenommen von der Pflicht zur Abwechslung: rechtlich geprüfte Texte (Datenschutz,
Zustimmung, Kündigen) und vertraute Kauf- und Bedienmuster.

**7. Tabellen und Quellen.** Für jede Tabelle (Fristen, Schonzeiten, Preise, Nährwerte): Quelle, Nutzungsrecht,
Geltungsbereich, Stand, Ablaufdatum. Fehlt die Grundlage oder ist sie abgelaufen, gibt die App keine belastbare Auskunft.

**8. Bedarfsblatt je App.** Wer zahlt wofür, wie oft kommt der Anlass vor, was ist die heutige Alternative und was
kostet sie, Abo oder Einmalkauf oder Paket, und bei welchem Ergebnis wird die App zurückgestellt. Fremde Kaufquoten
sind Annahmen. „Nicht bauen“ oder „zusammenlegen“ ist ein erlaubtes Ergebnis; die Entscheidung trifft der Inhaber.

**9. Betrieb.** Je Ergebnis sind Modell, Rezept-Fassung und App-Stand festgehalten. Änderungen am Kern gehen zuerst in
eine Pilot-App. Der Vermittler kann ein einzelnes Rezept abschalten. Offen, Auftrag an Kern- und Test-Strang; dazu ein
Test auf Datenverlust (gefüllter Bestand nach Update, Export, abgelaufenem Abo).

**10. Was ein Beleg ist.** Ein Foto belegt, was man sieht, nicht was die App tut. Kauf, Abbruch, Wiederherstellen und
Ablauf werden mit Testkäufen durchgespielt, Vorlesen und große Schrift durch Bedienen, nicht durch ein Bild. Ein
schwerer Befund, der sich am Foto nicht bestätigen lässt, bleibt offen, bis er am laufenden Stand geprüft ist.

## Fassung 3.1: Ergebnis der zweiten Runde mit dem Gegenleser

Grundlage: `docs/qualitaet/gegenlesen/vorgaben-runde2.md`, `gesamt-unterlagen.md` und die Stellungnahme
`vorgaben-antwort-2.md`. Diese Regeln gehen allen älteren Stellen vor, auch in `docs/SCHLEIFE.md`,
`docs/ERLEBNIS_KENNZAHLEN.md` und `CLAUDE.md`. Ausgenommen sind das Wort des Inhabers und jüngere datierte Einträge in
Handbuch Teil E (Rangfolge im Kopf von `docs/BAUHANDBUCH.md`).

**11. Eine einzige Freigaberegel.** Punktzahl und Freigabe werden getrennt ausgewiesen. Ein Stand ist „einreichbar“,
wenn alles zugleich gilt: mindestens 85 Punkte, alle Pflichtpunkte des eigenen Solls bestanden, kein offener
Sperrpunkt (A-Punkte mit Sperrwirkung) und kein Sperrfehler im Freigabetest, Mindestleistung bei lösbaren Fällen
erreicht, Technik-Rundgang und Datenblatt-Prüfung am selben Stand bestanden, Vergleich mit der stärksten Alternative
belegt (oder Ausnahme nach Nr. 12). „Nicht geprüft“ ist nicht „bestanden“. Die Freigabe gilt für genau den genannten
Code-Stand. Eingereicht wird nur mit dem Ja des Inhabers. Begriffe: *Pflichtpunkt* = Punkt aus dem eigenen Soll,
Abschnitt Pflicht; *Sperrpunkt* = Punkt aus Teil A mit Sperrwirkung; *Sperrfehler* = gefährlicher Fehler im Freigabetest.

**12. Vergleich vor dem Einreichen, Ausnahme nur durch den Inhaber.** Der belegte Vergleich mit der stärksten
Alternative an derselben Aufgabe ist Pflicht vor der Einreichung. Erlaubt der Inhaber für eine benannte App einen
Marktversuch ohne diesen Vergleich, werden Beschluss, Umfang und Abbruchregel in `docs/PORTFOLIO.md` festgehalten.
Der Status heißt dann „Marktversuch erlaubt, Vorsprung ungeprüft“. Die App wirbt nicht mit einem belegten Vorsprung.
Schutz- und Datenprüfungen entfallen nie.

**13. Freigabetest prüft Enthaltung und Kernnutzen getrennt.** Vor dem Test benennt das Soll die lösbaren Fälle, die
nicht entscheidbaren Fälle und jeden Sperrfehler, je Gruppe mit Mindestzahl, Herkunft der richtigen Antworten und
eigener Bestehensregel. Berichtet wird getrennt: richtig gelöst, richtig abgelehnt, unnötig abgelehnt, gefährlich
falsch. Eine App, die nie eine Entscheidung ausgibt, besteht nicht. Null Sperrfehler in diesen Fällen ist kein
Nachweis für ein Risiko von null und wird nie so beworben.

**14. Vom Foto bis zur Anzeige.** Jeder Sperrfehler wird am vorgesehenen Auslieferungsstand vom Foto bis zur sichtbaren
Aussage geprüft, bei exportierbaren Ergebnissen bis ins Dokument. Ein bestandener Test nur am Vermittler reicht nicht
(Beispiel: Der Dienst meldet „nicht beurteilbar“, die Ansicht zeigt trotzdem Grün).

**15. Woher die richtige Antwort kommt.** Für jede Aussage mit möglichem Schaden steht fest, woran der Prüfer die
richtige Antwort erkennt (Etikett-Wortlaut, abgewogene Portion, amtliche Quelle, Fachperson). Ein zweites Modell
ersetzt keine fehlende Information. Fehlt jede belastbare Grundlage, entfällt die Aussage in der App.

**16. Schwere Befunde und das Ende einer Freigabe.** Ein schwerer Befund, auch ein unbestätigter Verdacht, wird als
Aufgabe mit Verantwortlichem und Prüfschritt eingetragen und sperrt bis zur Klärung. Zu jedem freigegebenen Stand
gehören App-, Modell-, Rezept- und Tabellenfassung und der verantwortliche Strang. Ändert sich eine Grundlage, läuft
eine Tabelle ab oder trifft eine glaubhafte schwere Fehlermeldung ein, wird sofort geprüft, welche Ergebnisse
betroffen sind, auch ohne neuen App-Stand. Bei möglichem Schaden wird die Aussage bis zur Klärung abgeschaltet. Vor
der ersten Einreichung wird einmal durchgespielt: abschalten, gespeicherte Ergebnisse als möglicherweise falsch
kennzeichnen, nach bestandenem Test wieder freigeben.

**17. Datenregel, genauer.** *Nutzerdaten (Verlauf, Profil, Fotos, Ergebnisse) werden nur auf dem iPhone gespeichert.*
Das ist die unveränderte Vorgabe des Inhabers; die folgenden Sätze lockern sie nicht, sondern verlangen zusätzlich
Offenheit über die Übertragung zur Auswertung. Davon getrennt beschreibt das Datenblatt
Auswertung und freiwillige Rückmeldung: was gesendet wird, an wen, wozu, wer Zugriff hat und wie lange dort eine Kopie
bleibt (für Vermittler und KI-Anbieter getrennt, nur soweit belegt). Das gilt auch für Fehlerprotokolle, automatisch
angelegte Aufgaben und Bilder, die Testfälle werden sollen. Die Zustimmung zur Auswertung ist keine Zustimmung zur
Nutzung als Testbild. Solange Empfänger, Zweck oder Aufbewahrung ungeklärt sind, bleibt der Übertragungsweg aus.
Das Datenblatt wird an genau einer Stelle gepflegt (`APP.md`), das Soll verweist darauf.

**18. Laufende Runde einfrieren.** Eine neue Fassung gilt für Bewertungen, die danach beginnen. Eine laufende Prüfung
wird nach der Fassung beendet, mit der sie begonnen hat. Sofort gelten nur Schutzregeln (Daten, Sperrfehler).

**19. Bezahlte Prüfläufe.** Ein neuer Build allein löst keinen bezahlten Lauf aus. Geprüft wird erneut, wenn eine
Änderung einen früheren Beleg ungültig macht. Vor jedem bezahlten Lauf werden Restbudget (Deckel 50 € im Monat, alle
Zwecke zusammen) und erwartete Höchstkosten geprüft. „Kein Leerlauf“ heißt nicht „immer etwas prüfen“: Eine Runde
darf leer enden.

**20. „Im Markt bestätigt“ braucht ein Ziel.** Das Bedarfsblatt nennt vor dem Start Zeitraum, Nenner (z. B. Besucher
der Store-Seite) und Erfolgswert passend zum Kaufmodell, dazu ersten Kundenkanal und Kostenlimit. Zu wenige
Beobachtungen heißen „noch offen“, weder „bestätigt“ noch „gescheitert“.

**21. Vier Stufen je Befund.** Regel beschlossen, im Kern umgesetzt, vom App-Stand übernommen, in diesem Stand geprüft.
Nur die letzte Stufe schließt den Befund für die App.

**22. Erst ein vollständiger Pilot.** Eine App wird vom Soll bis zur belegten Freigabe geführt, bevor weitere
Prüfrunden für die ganze Familie laufen. Welche App, steht in `docs/PORTFOLIO.md`.

**23. Kaufart (Entscheidung des Inhabers, 28.11.2026).** Standard für alle Apps: 7 Tage kostenlos testen, danach
Abo. Preis und Datum der ersten Abbuchung stehen klar sichtbar vor dem Start der Probezeit, Kündigen ist erklärt, kein
Wochenabo. Der Gegenleser hält bei seltenem Anlass Einmalkauf oder Paket für passender; ob es das bei einzelnen Apps
zusätzlich gibt, ist offen und entscheidet der Inhaber. Zahlmodelle in `docs/PORTFOLIO.md` sind bis dahin nur Vorschlag.

## Fassung 3.2: Rückmeldung des Inhabers nach dem Ausprobieren auf dem iPhone (28.11.2026 spät)

Der Inhaber hat die Apps selbst bedient. Befund: Die Apps sind zu gleich aufgebaut, können weniger als die
Branchenführer, und bei Rotstift liefert dasselbe Foto in ChatGPT oder Claude ein vielfach besseres Ergebnis (ein
englischer Satz mit Fehlern wurde nicht korrigiert). Diese Regeln gehen älteren Stellen vor.

**24. Direktvergleich mit der allgemeinen KI ist Sperrpunkt.** (Klarstellung des Inhabers: Die App muss bei der
reinen KI-Leistung nicht besser sein als ChatGPT oder Claude, sie baut ja darauf auf. Sie darf nur nicht schlechter
sein. Ihr Wert liegt in Tempo, Einfachheit und dem Drumherum, siehe Nr. 33 und 34.) Für jede App werden mindestens zehn typische Fotos der
Zielgruppe einmal durch die App und einmal durch eine allgemeine KI-App geschickt (dasselbe Foto, die naheliegende
Frage eines Laien). Verglichen wird das, was der Nutzer am Ende in der Hand hat. Die App muss in mindestens acht von
zehn Fällen gleich gut oder besser sein und darf in keinem Fall an einer Aufgabe scheitern, die ihr Name verspricht
(Rotstift muss jedes gängige Schulfach korrigieren, nicht nur Rechnen). Verliert die App, wird sie nicht freigegeben.
A16 („mehr als ChatGPT“) gilt erst als erfüllt, wenn dieser Vergleich bestanden ist, nicht schon durch eine
Rechen- oder Exportfunktion.

**25. Das Foto-Modell darf nicht schwächer sein als das, was der Nutzer gratis bekommt.** Stand heute nutzt der
Vermittler ein kleines, älteres Modell (`gpt-5.4-mini`). Das ist die wahrscheinlichste Ursache für Nr. 24. Je App wird
gemessen, mit welchem Modell der Direktvergleich bestanden wird; das Modell ist je Rezept wählbar. Kosten je
Auswertung gehören in die Preisrechnung der App. Die Wahl eines teureren Modells für den Betrieb ist eine
Geldentscheidung des Inhabers.

**26. Das Rezept darf die KI nicht einengen.** Ein starres Antwortschema, das nur einen Aufgabentyp kennt, macht die
App dümmer als die KI dahinter. Jedes Rezept braucht einen offenen Weg für alles, was zur versprochenen Aufgabe
gehört, und wird mit Fällen aus der ganzen Breite der Aufgabe geprüft (bei Rotstift: Mathe, Deutsch, Englisch,
Sachfächer, Handschrift, gemischte Blätter).

**27. Funktionsumfang mindestens wie der Branchenführer.** Grundlage sind die Tabellen in
`docs/branche/funktionen/<App>.md`. Pflicht: alle Muss-Funktionen des Führenden der Nische, in brauchbarem Umfang,
nicht als Knopf ohne Tiefe; dazu mindestens zwei Funktionen, die kein Konkurrent hat (N5 wird damit vom Messwert zum
Sperrpunkt). Das widerspricht dem engen Anspruch aus Nr. 13 bis 15 nicht: Eng bleiben die *Aussagen* (keine
Entwarnung, kein Preis ohne Beleg), breit wird das *Werkzeug* rund um die Aufgabe. Eine Funktion, die nur mit einer
unhaltbaren Aussage möglich wäre, wird nicht nachgebaut, sondern im Soll als bewusst weggelassen begründet.

**27a. Tiefe des Ergebnisses.** Gemessen wird nicht nur, ob eine Funktion vorhanden ist, sondern was der Nutzer
damit tun kann und wie gehaltvoll das Ergebnis dargestellt ist, verglichen mit den zwei bis drei am engsten
verwandten Apps (Bildschirm für Bildschirm, aus eigener Bedienung oder Store-Bildern und Videos). Ein Ergebnis aus
drei Zeilen Text und einer Zahl gilt als oberflächlich. **Reihenfolge der Arbeit (Vorgabe des Inhabers): zuerst
Funktionslücken und Ergebnis-Tiefe gegenüber dem Führenden schließen, erst danach Politur an Schrift, Bildern und Menü.**

**28. Sichtbar verschiedener Aufbau.** A20 prüft weiter Zielgruppe, Aufgabe und Ergebnis. Zusätzlich gilt nach dem
Eindruck des Inhabers: Der Hauptbildschirm und der Weg zum Ergebnis folgen der Aufgabe der App, nicht dem Baukasten.
Eine Verkaufs-App beginnt beim Stapel und endet beim Inserat, eine Korrektur-App beim Blatt und endet bei Erklärung
und Übung, ein Inventar bei Räumen. Wer zwei Apps nebeneinander öffnet, muss am ersten Bildschirm ohne Lesen sehen,
dass es verschiedene Produkte sind. Prüfung: Bildschirmfotos der ersten drei Schritte aller Apps nebeneinander.

**29. Der eigentliche Vorteil führt durch die App.** Jede App benennt im Soll ihren einen Hauptvorteil (Wiederwert:
ein Foto, Inserate für mehrere Plattformen statt nur einer). Dieser Vorteil bestimmt den ersten Bildschirm, den
Ablauf und die Ergebnisansicht und ist ohne Erklärung erkennbar. Prüfung: Ein Fremder sagt nach 30 Sekunden Bedienen,
was die App besser kann als die bekannte Alternative.

**30. Grundabläufe nicht schlechter als die Konkurrenz.** Foto aufnehmen, Ergebnis erzeugen, bearbeiten, speichern,
teilen: Jeder dieser Schritte wird Bildschirm für Bildschirm mit den engsten verwandten Apps verglichen (Umsetzung,
Sorgfalt, Tempo, Fehlerfälle). Schlechter als die Konkurrenz in einem Grundablauf ist Sperrpunkt.

**31. Designsprache (Vorgabe des Inhabers).** Hochwertig, ruhig und aufgeräumt in Richtung Apple-Stil, mit eigenen
Farbakzenten je App. Unterschiede zwischen den Apps entstehen durch Aufbau und Führung (Nr. 28, 29), durch Kacheln und
Farben und höchstens leichte Abweichung der Schrift, nicht durch Verspieltheit auf Kosten der Qualität. Feinschliff an
Schrift, Bildern und Menü kommt nach Funktion und Tiefe (Nr. 27a), der hochwertige Grundeindruck ist aber Pflicht.

**32. Funktionsumfang ausreizen.** Keine App darf sich wie eine eingeschränkte Fassung von ChatGPT oder Claude
anfühlen. Alles, was die KI zur Aufgabe der App leisten kann, ist erreichbar: Nachfragen zum Ergebnis, Korrigieren
und neu auswerten, Varianten, Weiterverarbeiten (Export, Teilen, Dokument). Grenze bleiben nur unhaltbare Aussagen
(Nr. 13 bis 15).

**33. Spezialisiert, aber Spitzenklasse: Arbeitserleichterung bei wiederkehrenden Aufgaben (Präzisierung des
Inhabers).** Eine App muss nicht viel können. Sie muss ihre eine wiederkehrende Hauptaufgabe schneller und einfacher
erledigen als ein neuer Chat in ChatGPT, auch für jemanden mit ChatGPT-Abo (Vorbild Cal AI: Müsli fotografieren statt
jedes Mal neu erklären). Nr. 27 heißt deshalb: alles, was zur Spezialität gehört, in Spitzenqualität, nicht möglichst
viele Funktionen. Gemessen wird je App:
- **Tipper bis zum Ziel** für die Hauptaufgabe beim zweiten und jedem weiteren Mal (Zielwert im Soll; Wiederwert:
  öffnen, Foto, Preis erscheint, Plattform ist vorausgewählt, ein Knopf erstellt den Anzeigentext, ein Knopf übergibt
  an die Plattform). Die App merkt sich Vorlieben, damit nichts zweimal gefragt wird.
- **Zeit bis zum Ziel** gegen denselben Weg in einer allgemeinen KI-App (neuer Chat, Foto, Frage tippen, Antwort
  herauskopieren). Die App muss klar schneller sein.
- **Übergabe an den nächsten Schritt:** Das Ergebnis geht mit einem Tipper dorthin, wo es gebraucht wird (Plattform,
  Mail, Karten, Kalender, Teilen, PDF). Eine App, deren Ergebnis man abtippen oder suchen muss, fällt durch
  (Gegenbeispiel des Inhabers: Tank-App ohne Übergabe an die Karten-App).
- **Benutzerführung und Menü** auf dem Niveau der besten Apps der Nische.

**34. Methode „beste Vorlage“ (Vorgabe des Inhabers, seine Pizza-Regel).** Keine App wird im leeren Raum entworfen.
*Überholt für Apps mit Leitbild (Inhaber 4.12.2026 abends):* Dort gilt die Leitbild-Methode (Handbuch Teil E, „Geltende
Entscheidungen“): ein Leitbild statt zwei bis drei Vorlagen (Punkt 1), Übernahme nach dem Bauplan „jetzt / später / nie“
statt „Summe der Vorteile“ (Punkt 2), Bildschirm-Inventar statt Vorlagen-Blatt. Die Punkte 3 bis 5 gelten weiter.
Eine Pizzeria übernimmt die bewährte Margherita, macht sie besser und setzt erst dann Eigenes obendrauf. Für jede App
gilt in dieser Reihenfolge:
1. **Vorlagen wählen:** die zwei bis drei besten Apps, die dasselbe oder etwas sehr Ähnliches tun. Wo wir neu sind,
   der nächstähnliche Konkurrent. Je ähnlicher, desto mehr wird übernommen.
2. **Summe der Vorteile übernehmen** als eigene Umsetzung, keine 1:1-Kopie (kein fremder Code, keine fremden Bilder,
   Texte, Namen oder Marken): die Drumherum-Funktionen (Daten speichern und verwalten, Verlauf, Tagebuch, Ziele
   verfolgen, Auswertungen, Erinnerungen, Export), die Abläufe Schritt für Schritt und die Art der Darstellung.
   Diese Drumherum-Funktionen der Vorlagen sind Pflicht, nicht nur die Erkennung.
3. **Nachteile weglassen:** was Nutzer an den Vorlagen bemängeln (aus Bewertungen) und was unhaltbare Aussagen
   bräuchte (Nr. 13 bis 15).
4. **Besser machen und Eigenes obendrauf:** erst jetzt die eigenen Vorteile.
5. **Oberfläche:** hochwertig, ruhig, modern, angenehm, auf keinen Fall billig (Nr. 31); es soll Spaß machen.
Jedes Soll bekommt dafür ein **Vorlagen-Blatt**: Vorlage-Apps, Liste der übernommenen Funktionen und Abläufe mit
Stand „gebaut / fehlt“, weggelassene Nachteile, eigene Zusätze. Grundlage sind die Tabellen in
`docs/branche/funktionen/`; sie werden um den Ablauf der Vorlage Bildschirm für Bildschirm ergänzt. Geprüft wird die
Abdeckung des Vorlagen-Blatts. Branchenvergleiche sind fester Teil jeder Runde.

**35. Zählung der Sperrfehler im Freigabetest (Entscheidung des Prüfers, 28.11.2026).** (a) Eine Zählregel, die nach
Kenntnis eines Ergebnisses geändert wurde, gilt nie rückwirkend. (b) Ohne vorab festgelegte Sperr-Felder zählt jeder
Fehler in einem Gefahrenfall als Sperrfehler. Sperr-Felder sind zulässig, wenn sie vollständig aus der
Sperrfehler-Liste im Soll der App kommen, vor dem Lauf feststehen und Änderungen von Prüfer und Messlatte-Strang
gegengezeichnet sind. (c) Falsche Entwarnung ist immer ein Sperrfehler. Unnötige Ablehnung ist kein Sperrfehler,
zählt aber gegen die Mindestleistung (Nr. 13). (d) Ein Lauf gilt nur für genau einen Stand von Code, Rezept und
Modell. Einzelheiten: `docs/qualitaet/gegenpruefung.md`.

**36. Testphase: kein bezahlter Modell- oder Chat-Vergleich (Entscheidung des Inhabers, 29.11.2026).** Bis zur
Veröffentlichung wertet jede App mit dem günstigen Testmodell aus. (a) Es werden keine Modelle gegeneinander gemessen
und keine bezahlten Vergleiche der Antwortgüte gegen einen KI-Chat gefahren. Dass ein stärkeres Modell besser
auswertet, gilt als bekannt. (b) Foto-Tests prüfen nur den eigenen Teil (Anweisung an die KI, Verarbeitung der
Antwort, feste Tabellen, Ablehnung, Belege), nur wenn sich daran etwas geändert hat, in kleinen Sätzen und nur für die
geänderte App. Was reine Rechnung ist, gehört in kostenlose Proxy-Tests. (c) Vom Direktvergleich Nr. 24 läuft in der
Testphase nur der kostenlose Teil: Tipper und Zeit bis zum Ergebnis gegen den Weg über einen neuen KI-Chat. Der Teil
„Ergebnis nicht schlechter als der Chat“ ruht und ist kein Abzug in der Punktzahl; Prüfer und Gegenleser weisen die
Genauigkeit der Auswertung getrennt aus. (d) Nr. 24 bleibt Sperrpunkt für die Freigabe: Vor dem Einreichen entscheidet
der Inhaber anhand von Zahlen über das Modell, danach wird genau einmal mit dem Veröffentlichungs-Modell gemessen.
(e) Für Konzepte, Soll-Anforderungen, Vergleiche und Urteile über Apps arbeiten nur die besten Modelle.

**37. Ein offener Zustand bleibt überall offen (aus dem Astra-Urteil über Rotstift, vom Prüfer vorgeschlagen,
29.11.2026).** Ist ein Ergebnis unsicher, ungeklärt oder vom Nutzer noch nicht bestätigt, darf es in keiner
Folgeansicht als sicher erscheinen: nicht in Zusammenfassung, Kinder- oder Teilen-Ansicht, PDF, Export, Verlauf,
Statistik, Summe oder Ziel. Alle Ansichten lesen denselben Zustand, und alle Zählungen nennen dieselbe Grundmenge.
Das gilt für jede App (Preis unklar, Lesung offen, Portion geschätzt, Befund unsicher). Abnahme: ein fester Testfall
je App, der nach Bestätigung in beide Richtungen und bei „unklar“ in allen Ansichten geprüft wird. Sonst ist A12
höchstens „teilweise“.

**38. Keine Scheinzahlen (aus der Prüfung von Wandklar und dem Urteil über Haltungscheck, 29.11.2026).** Eine Zahl,
die gemessen wirkt (Fläche in cm², Winkel in Grad, Gewicht, Länge, Menge, Prozent, Preis), darf nur stehen, wenn sie
gerechnet, nachgeschlagen oder vom Nutzer selbst gemessen ist. Was die KI aus einem Foto nur schätzt, steht in Worten
oder als grobe Klasse („etwa handgroß“, „tief genug gebeugt“) oder als ehrlich breite Spanne mit dem Wort „etwa“ und
der Herkunft daneben. Vergleiche über die Zeit („größer“, „kleiner“, „besser“) gibt es nur zwischen Werten gleicher
Herkunft, sonst heißt es „nicht vergleichbar“. Eine Vermutung steht nie als Tatsache in Titeln, Briefen, PDF oder
Teilen-Texten („Verdacht auf …“). Abnahme: ein Test je App, der prüft, dass kein Text ohne Vorbehalt und keine
geschätzte Zahl ohne Herkunft hinausgeht. Sonst ist A12 höchstens „teilweise“. Ergänzung des Prüfers: Eine Spanne
zählt nur als ehrlich, wenn ihre Breite gemessen ist oder ausdrücklich als Annahme dasteht (Fall GainPlate: die
Eiweiß-Spanne hat die Breite der Kalorien-Spanne und wurde nie gemessen).

**38a. Entscheidung des Inhabers für die Kalorienschätzung in GainPlate (2.12.2026, 10:04 UTC).** Die Foto-Schätzung zeigt eine einzige Zahl mit „ca.“ direkt davor, keine Spanne. Ein kurzer, gut sichtbarer Hinweis sagt, dass Angaben aus dem Foto Circa-Angaben sind (am Ergebnis selbst, nicht nur in den Einstellungen). Das ersetzt die Wahl „Entwurf mit Spanne“ vom selben Tag, 10:02 UTC. Unverändert gilt: keine Worte wie „genau“ oder „präzise“, keine Sicherheitsstufe hoch/mittel für eine reine Foto-Schätzung, keine Prozentzahlen; Summen, in denen unbestätigte Foto-Schätzungen stecken, tragen ebenfalls „ca.“; ohne „ca.“ steht ein Wert nur, wenn der Nutzer die Kalorienzahl selbst eingetragen hat, bei Packung oder gelesenem Etikett, oder bei einem Posten aus der festen Liste oder einem eigenen Gericht mit selbst angegebener Menge; das Eintragen oder das Antworten auf Menge und Fett macht aus einer Foto-Schätzung keine feste Zahl (Festlegung des Prüfers, 2pechx 22891e96, 2.12.). Herkunft im Eintrag: „Foto-Schätzung, eingetragen“. Der Prüfer legt das Prüfkriterium G-15 für diese Darstellung vorab neu fest.

**39. Anmutung eines Marktführers (Vorgabe des Inhabers, 30.11.2026; ergänzt Nr. 31).** Wortlaut des Inhabers: „Es muss
nicht 1:1 Apple-Design sein. Es kann ein Design sein zwischen Apple, dem aktuellen Design von MacroFactor oder anderen
hochwertigen Apps in diesem Marktsegment. Es soll durch Hochwertigkeit auffallen.“ und „Es sollte den Anschein erwecken,
als hätte es jetzt schon Hunderttausende Nutzer und eine Milliardenbewertung.“ Sein Gegenbeispiel: eine App, der man am
Design ansieht, dass kein großer Anbieter dahintersteht. Gilt für alle Apps, zuerst umgesetzt bei GainPlate, danach
übertragen. Woran es gemessen wird:

1. **Eigenes Gesicht auf hohem Niveau:** ein Stil zwischen Apple und den besten Apps der jeweiligen Nische, keine
   Baukasten-Optik, keine 1:1-Kopie einer Vorlage (Nr. 34). Für Apps mit Leitbild: Abläufe nah am Leitbild, Farben,
   Bilder, Texte, Symbole und Namen nie ähnlich (Handbuch Teil E, Leitbild-Methode).
2. **Farbe sparsam und mit Bedeutung:** eine Akzentfarbe für die Hauptaktion der Ansicht; Auswahl über Form und
   Schriftgewicht; Datenfarben nur für Daten; keine Verläufe und kein Leuchten als Schmuck.
3. **Feine Typografie:** höchstens vier Textrollen je Ansicht (Titel, Kennzahl oder Abschnitt, Inhalt, Zusatz), eine
   Hauptkennzahl je Bildschirm, tabellarische Ziffern bei Zahlen, nichts abgeschnitten, auch bei größter Schrift.
4. **Saubere Abstände:** festes Raster mit gemeinsamen Außenkanten (Ausgang: 16 pt Rand, 8 pt in der Gruppe, 24 pt
   zwischen Abschnitten), gruppierte Listen statt vieler Einzelkarten.
5. **Edle Diagramme:** dünne Linien, zurückhaltende Achsen, Messgröße und Zeitraum direkt am Wert, sinnvolle Ansicht
   auch mit einem einzigen Datenpunkt.
6. **Bewegung und Haptik:** weiche, kurze Übergänge, haptische Rückmeldung bei den wichtigen Handlungen, nichts ruckelt
   oder springt; „Bewegung reduzieren“ wird beachtet.
7. **Eigene Symbole und App-Symbol** in einer Handschrift, gleiche Strichstärke, keine gemischten Stile.
8. **Gepflegte Rand-Zustände:** leerer Zustand, Laden, Fehler, ohne Netz und erster Start sind gestaltet und sagen den
   nächsten Schritt; keine nackten Ladekreisel und keine technischen Fehlermeldungen.
9. **Dunkle Darstellung und größte Schrift** gleichwertig durchgestaltet, nicht nur lauffähig.
10. **Store-Auftritt auf demselben Niveau:** Bildschirmfotos, Vorschau und Texte wie bei einem großen Anbieter.

**Grenze, ohne Ausnahme:** Der Eindruck entsteht nur durch Gestaltung und Sorgfalt, nie durch erfundene Angaben. Keine
erfundenen Nutzerzahlen, Bewertungen, Sterne, Auszeichnungen, Presse-Logos, „bekannt aus“, Zähler oder Erfahrungsberichte,
weder in der App noch im Store noch auf der Webseite. Das verbieten Apple (Richtlinie 2.3, zutreffende Angaben) und die
eigene Regel der ehrlichen Bezahlseite; ein Verstoß ist ein Sperrfehler. Abnahme: Urteil am Bild je App nach den zehn
Punkten (jeder Punkt erfüllt, teilweise oder nicht), Gegenlesen durch das zweite Modell im Vergleich mit zwei
Marktführern der Nische, und das Urteil des Inhabers am iPhone. Ohne „erfüllt“ in mindestens acht Punkten und ohne
Verstoß gegen die Grenze gilt Nr. 31 höchstens als „teilweise“.

Der ausführliche Leitfaden mit Startwerten, 30 Abnahme-Fragen und Vorbildern steht in `docs/design/PREMIUM_LEITFADEN.md`
(Fassung 2) und `docs/design/VORBILDER.md`; er ist die Ausführungsbestimmung zu Nr. 39 und Nr. 40.

**40. Derselbe Höchstanspruch für Bedienung, Erlebnis und Funktionslogik (Vorgabe des Inhabers, 30.11.2026).** Wortlaut:
„Die gleichen höchsten Anforderungen für ein Soll-Konzept betreffen auch die Usability, die User Experience, die
Funktionalität.“ Weil es keine großen Nutzertests gibt, werden die Anforderungen aus den besten Apps der Nische und
anderer Branchen abgeleitet, nach der Regel „Aufgaben vergleichen, nicht Apps“: Ein Muster wird übernommen, wenn es bei
derselben Aufgabe unserer Nutzer einen Schritt spart oder eine Frage beantwortet; jedes übernommene Muster bekommt einen
eigenen Beleg. Maßgeblich sind die Regeln A1 bis A12 des Leitfadens (Kernablauf lückenlos: Frage sofort beantwortet,
Erfassen vor Empfehlen, eindeutig was gespeichert wird, ein Objekt eine Identität, benannte Zustände, jede Ausnahme mit
Ausgang, Wiederholung billiger als Neuerfassung, der Grund steht dabei, Zahl plus Deutung plus Herkunft, Geplantes und
Tatsächliches getrennt, Tiefe in Schichten, Kaufzustand und Daten getrennt). Reihenfolge der Arbeit: erst der Kernablauf
lückenlos, dann das System streng, dann der Feinschliff. Abnahme: die 30 Fragen des Leitfadens; unter 26 Ja ist Nr. 39
„nicht erfüllt“, die Fragen 4, 6, 7, 8 und 29 sind Sperrpunkte. Ersatz für Nutzertests in dieser Rangfolge:
Aufgaben-Durchlauf auf frischer Installation, Zustands- und Unterbrechungsliste, Zeitreise mit vorbereiteten Daten,
größte Schrift und VoiceOver, dieselbe Aufgabe im Vergleich mit zwei Marktführern, Fünf-Sekunden-Prüfung, Urteil des
Inhabers am iPhone.

**41. Kaskaden-Prinzip: viele Funktionen, geordnet wie auf dem iPhone (Vorgabe des Inhabers, 30.11.2026).** Sinn der
Vorgabe: Wer Branchenführer werden will und mit Funktionen überzeugen kann, lässt Funktionen nicht weg, nur weil sie
Aufwand sind. Vorbild ist iOS: Das Wichtigste findet man sofort, darunter liegt sehr viel Tiefe zum Einstellen. Der
Nutzer soll merken, dass er eine Premium-App mit vielen Möglichkeiten hat, und trotzdem nie verwirrt sein. Regeln:
(a) Drei Ebenen. Ebene 1: die wenigen Dinge für jeden Tag, ohne Suchen erreichbar. Ebene 2: benannte Bereiche, je mit
einer Zweck-Zeile. Ebene 3: Feineinstellungen und Sonderfälle, über Ebene 2 oder die Suche erreichbar. (b) Jede
Funktion hat genau einen Stammplatz in der Navigationskarte; Abkürzungen dorthin sind erlaubt, Doppelungen nicht.
(c) Tiefe ist sichtbar angekündigt, indem der Bereich seinen Inhalt nennt („Zielberechnung anpassen · Wochenverteilung, Abgleich, Verbrauch“) und die Einstellungen eine Suche haben; bloße Zähler wie „(6)“ genügen nicht (berichtigt 30.11. nach dem Gegenlesen der Navigationskarte).
(d) Voreinstellungen sind so gewählt, dass niemand Ebene 3 öffnen muss. (e) Weggelassen wird eine Funktion nur aus
einem von drei Gründen: Sie schadet oder setzt unter Druck (Schutz), sie zeigt Zahlen ohne Grundlage (Nr. 38), oder
sie braucht ein Konto oder einen Server und wird dann durch eine gleichwertige lokale Lösung ersetzt. Aufwand allein
ist kein Grund, bestimmt aber die Reihenfolge. Abnahme: Navigationskarte mit Ebene und Stammplatz je Funktion;
Fünf-Sekunden-Prüfung der Ebene 1; drei zufällige Funktionen der Ebene 3 werden in höchstens drei Schritten oder über
die Suche gefunden.

**42. Drei Ziele in GainPlate und Pflichtpunkte für das Abnehmen (Richtung des Inhabers, 3.12.2026, 10:26 UTC).**
GainPlate ist kein reiner Zunehm-Helfer mehr, sondern ein Kalorienzähler für drei Ziele: Muskeln aufbauen, Gewicht
halten, abnehmen. Maßstab ist damit auch der Vergleich mit den allgemeinen Kalorienzählern (Cal AI, Yazio,
MyFitnessPal, Fddb, Lifesum, MacroFactor): mindestens gleich gut im Kern, eigenständig im Aussehen (kein Nachbau
einer einzelnen App; *überholt 4.12. abends:* „Mittelweg aus mehreren“, es gilt das Leitbild Cal AI nach der
Leitbild-Methode, Handbuch Teil E), ehrlicher bei Preis und Daten. Der Marktbericht und der
Funktionsvergleich für GainPlate werden dafür neu geschrieben. Das Abnehmen bleibt ausgeblendet, bis der Prüfer
diese Pflichtpunkte als belegt abgenommen hat (Urteil vom 3.12.2026, docs/qualitaet/gegenpruefung.md auf 2pechx):
(G-A1) Abnehmen endet von selbst am Ziel oder wenn der BMI aus Wiegungen unter 18,5 fällt; unter 17,5 greift der
Schutzfall. (G-A2) Nimmt jemand in zwei Wochen mehr als 1 % je Woche ab, hebt die App das Kalorienziel an und rät zu
ärztlichem Rat; mit Test. (G-A3) Bei BMI unter 22 höchstens 0,25 kg je Woche. (G-A4) Abnehmen lässt sich erst ab
BMI 20 starten, darunter gibt es Halten. (G-A5) Einmalige Abfrage vor dem Start (Schwangerschaft, Stillzeit, Diabetes
mit Medikamenten, Herz, Niere, über 65) und ein dauerhafter Hinweis. (G-A6) Warnzeichen ohne Lob: drei erfasste Tage
unter der Untergrenze in einer Woche geben einen ruhigen Hinweis mit Hilfe-Adressen; nie Grün, Serie oder Abzeichen
für Tage unter dem Ziel. (G-A7) Im Schutzfall ist auch der Weg über „Halten“ widerspruchsfrei geregelt; wer mit BMI
unter 17,5 abnehmen will, sieht die Schutz-Ansicht. (G-A8) Belegfotos des Abnehm-Modus: über dem Ziel kein Rot, unter
dem Ziel kein Lob. Dazu gilt: keine Erfolgsversprechen in Store-Texten, Altersfreigabe und Apples Angaben für
Gesundheits-Apps werden vor dem Einschalten neu geprüft, und die Rechtsprüfung dieses Teils wird dem Inhaber vor dem
Einschalten vorgelegt.

**Ergänzung vom 3.12.2026 (Prüfer, 2pechx c3248663, nach Astra-Lauf 29), gilt für alle Ziele:**
(G-A9) Schutz nach Wirkung: Jede Schutz-Regel hängt daran, ob das Tagesziel unter dem Verbrauch liegt oder das Gewicht
sinkt, nicht am Namen des Ziels; ein Test je Ziel. (G-A10) Bremse auch beim Halten und beim Körperumbau: Sinkt der
Trend über 14 Tage um mehr als 0,5 % des Gewichts je Woche, ohne dass Abnehmen gewählt ist, hebt die App das Ziel
selbsttätig an und nennt den Grund; BMI unter 18,5 wie beim Abnehmen. (G-A11) Fehlende Einträge sind nie null: kein
Lob, keine Warnung und keine Zieländerung aus Tagen ohne oder mit unvollständigen Einträgen. (G-A12) Das Zielgewicht
wird bei jeder Änderung geprüft (Eingabe, Zielwechsel, Sicherung einlesen, geänderte Größe): nie unter BMI 18,5, im
Schutzfall keines unter dem jetzigen Gewicht. (G-A13) Im Schutzfall keine Aufforderung zum Messen von Taille oder
anderen Maßen, keine Maß-Verläufe als Erfolg, keine Vorher-Nachher-Bilder mit Wertung. (G-A14) Körperumbau, falls er
kommt: rechnet wie Halten ohne eigenes Minus, kein Versprechen zu Fettverlust oder Muskelaufbau in Zahlen oder Zeit,
Fortschritt nur als Verlauf mit dem Hinweis, dass Maße schwanken. Der Inhaber hat am 3.12. entschieden, dass das
Abnehmen erst nach der Rechtsprüfung eingeschaltet wird.

## Erlebnis-Kennzahlen (ab Fassung 2.2, in 3.0 eingeschränkt)

**Geändert in 3.0:** Die Erlebnis-Gesamtzahl ist kein Freigabe-Kriterium mehr und nur noch eine Übersicht. Freigaben
hängen an einzelnen Ergebnissen (Stufentabelle). G1 vergibt keine Punkte. W4 wird als absolute Zeit und Erfolgsquote
der zweiten Nutzung gemessen. N2 bewertet, ob der nächste Schritt sachlich richtig ist; „nicht entscheidbar, bitte
ganzes Etikett prüfen“ bekommt volle Punkte. N4 (Ersparnis) nur mit belegbarer Vergleichsbasis. G3 und W1 bis W3
gelten nicht für Apps mit einmaligem Anlass oder ernstem Thema („passt nicht“ ist zulässig). Gruppe 5 berichtet
Anzahl und Gesamtzahl statt Prozent; Befunde werden nach Schaden und Häufigkeit gewichtet.


Neben der Punktzahl hat jede App eine zweite Zahl von 0 bis 100 für das Erlebnis: Nutzen, Finden, Gefühl,
Wiederkommen, Menschen (je 20). Kennzahlen, Schwellen und Messweise: `docs/ERLEBNIS_KENNZAHLEN.md`. Sie gilt hiermit.
Die Funktions-Abdeckung (N5, N6) kommt aus den Funktionstabellen `docs/branche/funktionen/<App>.md`.

Einschränkungen des Messlatten-Strangs:
- Noten simulierter Nutzer (G1) zählen nie allein. Punkte gibt es nur für den **Abstand** zum stärksten Konkurrenten
  (G2) und für Blindvergleiche. Absolute KI-Noten für „Spaß“ sind Rauschen.
- Zeiten der Konkurrenz aus Store-Videos (N1, F5) sind Schätzwerte und werden so gekennzeichnet.
- Ohne Gruppe 5 ist die Erlebnis-Zahl bei 80 gedeckelt und heißt „vorläufig (ohne Menschen)“.
- Die Erlebnis-Zahl vergibt der unabhängige Prüfer, nicht der bauende Strang.
- „Übernehmen“ aus den Funktionstabellen heißt: die Funktion, nicht Aussehen oder Wortlaut der Konkurrenz. Und nicht
  jede gute Funktion gehört in jede App: Ballast (N6) kostet Punkte.

## Belegfotos (Pflicht ab Fassung 2.1)

Ohne diese Fotos gilt ein Punkt höchstens als „teilweise“. Die Fotos müssen neuer sein als der letzte Code-Stand der
App und liegen unter `docs/qualitaet/<App>/`.

1. Zustimmung vor dem ersten Foto · 2. Kamera mit Datenschutz-Satz · 3. ganzes Ergebnis bis zum Ende ·
4. Ergebnis korrigieren · 5. Profil mit „Abo kündigen“ · 6. Bezahlseite mit sichtbarem Preis · 7. dunkle Darstellung ·
8. größte Schrift.

**Texte gegen das Soll prüfen:** Nach jeder Umstellung alle Texte der App durchsuchen. Verspricht ein Text etwas, das
das eigene Soll verbietet (zum Beispiel eine Note oder Zahl), ist das ein Befund „hoch“ und kostet den Soll-Punkt.

## Kennzahlen

Die messbaren Werte mit Schwellen stehen in `docs/SCHLEIFE.md` unter „Kennzahlen“. Für die Stufe „Gemessen“ (bis 92)
müssen Erkennungsrate, Wiederholbarkeit, Dauer der Auswertung und Abstürze über der Schwelle liegen. Eine Messung
schlägt jede Einschätzung.

## Fehlerliste (gilt für alle)

- Eine Verbesserung wortgleich und im gleichen Aussehen in alle Apps kopieren (Apple wertet das als Spam, Regel 4.3).
- Bezahlschranke direkt nach dem Fragebogen, bevor ein Ergebnis zu sehen war.
- Wochenabo als Standard, verstecktes Schließen, Jahresabbuchung nach vergessener Testphase.
- Eine einzelne, scheingenaue Zahl; wechselnde Ergebnisse für dasselbe Foto.
- Erfundene oder nicht belegte Datenquellen.
- Allgemeinplätze statt eines nächsten Schritts.
- Gesamtnoten für Menschen, medizinisch klingende Aussagen.
- Daten einsperren (kein Export, Verlust nach Abo-Ende).

## Abwägung, die erst echte Zahlen entscheiden

Laut RevenueCat 2026 (Bericht 00) zahlen bei harter Bezahlschranke 10,7 % bis Tag 35, bei weicher 2,1 %; die Bindung
nach einem Jahr ist gleich. Nutzer hassen die harte Schranke, sie bringt aber mehr Zahler. Unsere Linie für den Start:
ein echtes Gratis-Ergebnis (A1), danach die Bezahlseite. Nach dem Start je App mit echten Zahlen prüfen.

## Offen für Fassung 2

- Übergreifender Bericht `docs/branche/00-uebergreifend.md` (Zahlen zu Testphasen, Bezahlschranken, Bindung).
- Deutsche Store-Daten, Reddit-Stimmen, die dünn belegten Apps (Stilfaden, Kaufradar, Zutatenklar, Pfotencheck,
  Entdeckerfuchs, Lächelcheck, Leichtraum, Handfest, Restlos, Menüwahl).
- Namensprüfung Restlos (im Store gibt es „Restlos Glücklich“).
