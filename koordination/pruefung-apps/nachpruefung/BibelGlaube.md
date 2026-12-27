# Nachprüfung BibelGlaube (Lucevia) · Zweig claude/bibel-leitbild

## Lauf 1 · 22.12.2026 · Code 8986c9de6 · Tests liefen noch nie (CI-Lauf 51106068727 wartet)
**Ergebnis: nicht bestanden → Lauf 2.** Zwei frische Prüfer (Funktion, Design blind).

| Note | vor dem Umbau | Lauf 1 |
|---|---|---|
| leicht/modern | 8 | 8 |
| menschlich statt KI | 8 | 7,5 |
| eigenständig | 8 | 7,5 |
| Klarheit | 8 | 8 |
| Handwerk | 7 | 7 |

# BibelGlaube (Lucevia) · Nachprüfung Funktion · Lauf 1
Zweig claude/bibel-leitbild, App-Code 8986c9de6. Kein App-Test ist bisher gelaufen: Logik ohne Bild höchstens „teilweise“.
Bibeltexte: alle 8 Dateien selbst gezählt und Wort für Wort mit den in LIZENZ.md genannten Quelldateien verglichen (neu geladen, alle 8 SHA-256 stimmen mit LIZENZ.md überein). Ausnahme: NL Haggai, dort ist die Quelldatei selbst defekt.

## Ergebnis
| ID | Urteil | Beleg |
| --- | --- | --- |
| P1 Vollständige Bibel | **durchgefallen** | Stimmt: 7 × 31.102, BSB 31.086 Verse, 1.189 Kapitel, keine leeren Verse, 116 Überschriften, keine Klammer-Marken, Ps 51 im Bild 17 (Zählung ab 3; 51,12 „Schaffe in mir“ nur in der Datei geprüft). Falsch: Wörter fehlen oder sind verklebt, Verse sind gegeneinander verschoben, gedruckte Nummern stimmen in NL und ES teils nicht (Einzelheiten A–C). |
| P2 Vorlesen | teilweise, Test steht aus | ReadAloud.swift, ReaderView `startAudio`/`heard`; Bild 16 zeigt Leiste und Vers 1. Ton, Pause, Kapitelwechsel, Anruf: am Gerät ungeprüft. Unterbrechung (Anruf) wird nirgends behandelt, der Zustand bliebe „playing“. |
| P3 Erinnerung ehrlich | teilweise, Test steht aus | Reminder.swift: abgelehnt → Schalter aus, Hinweis, Weg in die Einstellungen; feste Kennung = höchstens eine Mitteilung. Logik ohne Fund. Kein Bild vom abgelehnten Zustand (12 und 11 zeigen nur „aus“). |
| P4 Serie, Tageswechsel, Pläne | teilweise, Test steht aus | Tageswechsel (AppNav.refreshToday), Speichern und Verschieben im Quelltext richtig. Fehler: Serie reißt bei Reise nach Westen (D); letzter Tag eines Plans lässt sich nicht wieder öffnen (E). |
| P5 Suche und Stelle | teilweise | Bild 18: „3 Treffer“, 1. Korinther 13,13 vorn; in allen 8 Sprachen nachgerechnet, 1Kor 13,13 immer dabei. „Mal 3,20“ → Maleachi 4,2 nur im Quelltext verfolgt, Test steht aus. |
| P6 Datenschutz und Löschen | teilweise, Test steht aus | Bild 19: kein Foto-/KI-Satz. `AppReset` löscht alle 5 Datenarten und alle „bibel.“-Schlüssel, der Kern auch die Antworten aus dem Fragebogen. Kein Bild oder Test nach dem Löschen. Datenschutzseite: Verantwortlicher ist noch Platzhalter. |
| P7 Bezahlseite, Sprache, Bewertung | teilweise | Bilder 8 und sfr-8: Texte folgen der App-Sprache, aber „le 29. Dezember 2026“ auf der französischen Seite. „Gebetsliste 1“ nur in Recipe.swift, auf keinem Bild sichtbar. Bewertungsfrage erst ab 4 guten Momenten, ungetestet. |
| P8 Vergleichen | **durchgefallen** | Joh 3,16 stimmt (Bild 15, vier der acht Texte sichtbar). „Gleiche Stelle“ gilt aber in rund 80 Versen nicht (B). |
| D1 Bücherregal | bestanden | Bilder 3-heute, 11: Bücher verschieden dick, aktuelles herausgezogen mit Name. |
| D2 Unterer Rand | bestanden | Bilder 3-heute, 11, 12, sfr-3, snl-3: ein Knopf über der Leiste, nichts angeschnitten. |
| D3 Ich und Pläne | bestanden | Bilder 5 und 7: „Tag 41 lesen“ in der oberen Hälfte, „1 Eintrag“, sieben Kreise. |

## Belege zu den Bibeltexten
**A Fehlende, falsche oder verklebte Wörter.** Der Bau hat meist den alten eBible-Text behalten, obwohl die genannte Quelle es richtig hat.
- **DE**, Quelle jeweils richtig: Joh 8,12 „sondern **wir** das Licht des Lebens haben“ (ist Tagesvers) · Ps 1,1 „auf den Weg Sünder“ (Tag 1 des Psalmen-Plans) · Mk 1,13 „in der Wüste Tage“ (40 fehlt; Tag 1 des Markus-Plans) · Ri 11,25 „gerechtet **518heeft** oder“ · Jos 3,5 „morgen wir der HERR“ · Jos 13,30 „nämlich Städte“ (sechzig fehlt) · Spr 7,18 „laß und buhlen“ · 1. Mose 2,13 „um um“ · 2Sam 5,13 und 2Chr 9,6 „gekommmen“.
- **FR**: 175 Verse mit rund 190 verklebten Wörtern, fast alle in Evangelien und Offenbarung. Vaterunser Mt 6,13 „délivre-nous **dumalin**“, Mt 5,44 „etpriez“, Joh 20,17 „trouvermes … leurque“, Offb 3,5 „nomdu … etje“. Satzteile fehlen: 1Mo 2,5 · 1Mo 27,45 · Ps 106,46 · Jer 31,7 · Mt 19,18 („honore ton père et ta mère“) · 1Petr 1,15 · Offb 13,1. Doppelt: Apg 19,40/41 · Hebr 12,28/29.
- **NL**: Pred 5,20 endet nach „Want hij zal niet veel gedenken“ · Dan 6,10 ohne „(hij nu had in zijn opperzaal open vensters …)“ · Hiob 41,7 „huis“ statt „huid“.
- EN, ES, PT, IT, PL: kein Textverlust gegen die Quelle. BSB weicht an 4 Stellen von der genannten Datei ab. PT: Psalm 119 trägt „Aleph.“ als Überschrift.

**B Verschobene Verse** (derselbe Schlüssel zeigt einen anderen Vers; Vergleichen, Markierungen und Übersetzungswechsel treffen daneben):
- 1Kön 22,44–53 in ES, PT, NL · 1Chr 21,16–28 und Ri 14,19–20, 1Chr 1,30–32 in ES · **Joh 1,38–51 und Neh 8,1–18 in NL** · 2Kön 2,13–14 in PL.
- Beispiel Joh 1,46: EN „Can anything good come from Nazareth?“, NL „Filippus vond Nathanael“.
- Die Tests finden das nicht: Sie zählen nur Verse.

**C Gedruckte Nummern** (Hinweis in der App: „zeigt immer die Nummern der gewählten Ausgabe“):
- NL: rund 250 Verse tragen die englische statt der gedruckten Nummer: 2Mo 6, Hiob 38,39–41,34, Pred 5, Jes 9, Dan 6, Hos 2 und 12–14, Mi 5, 2Kor 13. Beispiel: Hiob 41,1 ist in der Quelle 40,20.
- ES: Hiob 39,27–40,5 trägt neunmal die Nummer 39,30.

**Markierungen aus der alten Fassung:** DE, EN und IT behalten ihren Vers. FR (1.314 Verse), PL (1.248), NL (920) und ES (129) zeigen danach auf einen anderen Vers; 101 Schlüssel in FR und je 6 in NL und PL gibt es nicht mehr (Eintrag mit leerem Text). PT hat einen neuen Text, nicht verglichen. Eine Umrechnung fehlt. Es betrifft nur Geräte, auf denen die alte Fassung schon lief.

**Lizenz:** Gemeinfrei-Angaben in App und LIZENZ.md passen zusammen. Nicht richtig: „Der Wortlaut ist nicht verändert“ und bei DE/FR/NL die Herkunft „open-bibles“ bzw. die genannte Quelldatei, weil dort überwiegend der alte eBible-Text steckt.

## Weitere Befunde
- **D Serie:** `ReadingDay.day` speichert Mitternacht als Zeitpunkt. Nachgerechnet: 5 Tage in Berlin bis 21.12., dann New York: am 22.12. zeigt die App 0, nach dem Lesen 1 statt 6.
- **E Plan:** Den letzten Tag versehentlich abgehakt → der Plan gilt als fertig, PlanDetailView findet ihn nicht mehr und bietet „Plan beginnen“. Der Test `testReopenDay` prüft nur das Datenmodell, nicht den Weg in der App.
- **Bilder:** spl-, spt-, ses-, sit-3-heute, 9-heute-dunkel und 4-lesen sind älter als 8986c9de6 (zeigen noch „Psalmy 37,5“, „Psalmen 37,5“; im dunklen Bild verdeckt die Leiste den Knopf). Sie belegen den jetzigen Stand nicht.
- check_strings.py: Ergebnis 0, keine fehlenden Texte. Im Testcode kein sicherer Fehler gefunden (von Hand gelesen, nicht kompiliert).

## Neue Aufgaben
| ID | Problem | Änderung | Abnahme | Inhaber |
| --- | --- | --- | --- | --- |
| BibelGlaube-P9 | Fehlende, falsche, verklebte Wörter (A) | `werkzeuge/bibel_vollstaendig/fertig.py`: für DE, FR, NL die in LIZENZ.md genannte Quelle als Haupttext nehmen, alten Text nur für Lücken der Quelle (NL Haggai). Dateien neu erzeugen, Ausnahmen einzeln in LIZENZ.md nennen | Wortvergleich Datei gegen Quelle: nur gelistete Ausnahmen; alle Stellen aus A richtig; neuer Test `testKnownFormerTypos` | nein |
| BibelGlaube-P10 | Verse verschoben (B) | `fertig.py`: die genannten Abschnitte je Ausgabe zuordnen (Verse teilen bzw. zusammenlegen), gedruckte Nummer nach `stellen.txt` | Joh 1,46, Neh 8,1, 1Kön 22,50, 1Chr 21,25, 2Kön 2,14 in allen 8 Texten derselbe Vers; als Test. Zusätzlich Längenvergleich je Kapitel ohne Versatz | nein |
| BibelGlaube-P11 | Falsche gedruckte Nummern NL und ES (C) | `stellen.txt` für NL aus den Nummern der Quelle erzeugen; ES Hiob 39 mit einer gedruckten Ausgabe abgleichen | NL Hiob 41,1 zeigt 40,20 und 2Mo 6,2 zeigt 6,1; in ES keine neun Verse mit gleicher Nummer | nein |
| BibelGlaube-P12 | Alte Markierungen landen auf falschem Vers | `Models.swift` und `RootView`: einmalige Umrechnung beim ersten Start; war FR, ES, NL oder PL eingestellt, Schlüssel über eine Tabelle alt → neu umsetzen. Lief die alte Fassung nirgends, genügt ein Vermerk in APP.md | Test: alte FR-Markierung Ps 51,12 liegt danach auf 51,10; kein Eintrag mit leerem Text | nein |
| BibelGlaube-P13 | Serie reißt bei Zeitzonenwechsel | `Models.swift` `ReadingDay`: Kalendertag als Text („2026-12-21“) speichern, alte Einträge umsetzen; `ReadingStats.streak` damit rechnen | Test Berlin → New York: nach dem Lesen am 22. Serie 6; New York → Berlin ebenso | nein |
| BibelGlaube-P14 | Fertiger Plan nicht wieder zu öffnen | `PlansView.swift` `PlanDetailView`: jüngsten fertigen Durchgang anzeigen, solange kein neuer läuft; Tag zurücknehmen erlauben; „Noch einmal beginnen“ als Knopf; Zeile unter „Abgeschlossen“ antippbar | Letzten Tag abhaken, zurücknehmen → Plan läuft mit allen Haken weiter (Test) | nein |
| BibelGlaube-P15 | Aussagen zu den Texten stimmen nicht | `about.footer` in 8 Sprachen und `Translation.source` in Bible.swift nach P9–P11 an die Wahrheit anpassen; LIZENZ.md ebenso | Text nennt die wirkliche Quelle und Art der Bearbeitung | nein |
| BibelGlaube-P16 | Belege fehlen oder sind alt | Ersten Testlauf auswerten; alle Bilder mit aktuellem Code neu; neue Bilder: Erinnerung abgelehnt, Zustand nach „Alle Daten löschen“, Bezahlseite mit Vergleichsliste | Testlauf grün, Bilder jünger als der letzte Code-Stand | nein |

Bekannt, nicht neu: französisches Datum auf der Bezahlseite (Kern), Name und Anschrift auf der Datenschutzseite (Inhaber: ja).

# BibelGlaube (Lucevia) – Design-Blindprüfung, neuer Prüfer 1
Gesehen: alle 57 App-Bilder und 7 Marktführer-Bilder einzeln, dazu nur DESIGN_STANDARD.md. Kontraste am JPEG gemessen (Näherung).

## Noten
- **Leicht/modern: 8,0** – `3-heute`, `4-lesen`: weiß, viel Luft, eine Akzentfarbe, feine Linien; deutlich leichter als der Marktführer. Dagegen: `12-einstellungen-sprache` mit schwerem blauem Block, `5-plaene` mit drei Lagen (Karte, Karte, Leiste) übereinander.
- **Menschlich statt KI: 7,5** – Datumskopf, Lesezeichen in der Menüleiste und Bücherregal wirken entworfen. `1-fragebogen` (Buchsymbol + drei Haken), `6-entdecken` und `7-ich` (Symbol + Zeile + Pfeil) sind Baukasten.
- **Eigenständig: 7,5** – das Regal aus 66 Buchrücken (`3-heute`, `11-tag-geschafft`) ist ein echtes Markenzeichen, aber nur dort. Einstieg, Pläne, Ich und Bezahlseite könnten zu jeder App gehören.
- **Klarheit: 8,0** – `3-heute`: „4. Mose 14 lesen“ ist sofort klar. `5-plaene` nicht: drei Lese-Aufforderungen, zweimal „Heute lesen“, fünf Haken neben „2 Tage offen“.
- **Handwerk: 7,0** – Lesetext und Sprachen sitzen sauber. Aber: Knopf im Dunkelmodus angeschnitten (`9-heute-dunkel`), blauer Kasten unten eckig (`12`, `19`), deutsches Datum im französischen Text (`sfr-8`), Platzhalter nur ca. 2:1, leere Hälften (`6`, `7`).

**Schnitt 7,6.** Besser als der Marktführer in Leichtigkeit und beim Fortschrittsbild, noch nicht auf Höhe von Cal AI/Flighty.

## Aufgaben (nach Wirkung)
**BibelGlaube-D4 – Pläne: eine Aufgabe statt drei** (`5-plaene`, `9-plaene-dunkel`, alle `s*-5-plaene`)
- Stört: „Tag 41 lesen“, „Lesen“ und „Weiterlesen“ konkurrieren; „Heute lesen“ steht doppelt; der zweite Plan ist unten angeschnitten; fünf Haken widersprechen „2 Tage offen“.
- Lösung: Leiste „Weiterlesen“ auf Pläne weglassen. Rückstand-Karte (165 pt) wird eine 44-pt-Zeile unter den Tageskreisen: „2 Tage im Rückstand“ + Textknopf „Aufholen“ (öffnet Verschieben/Nachlesen). Zweite Überschrift heißt „Weitere Pläne“, deren Knopf nur Umriss (1 pt #2C3A9E auf Weiß).
- Abnahme: genau ein gefüllter blauer Knopf im Bild; „Heute lesen“ einmal; „Johannes 13“ samt Fortschrittsbalken vollständig über der Menüleiste.

**BibelGlaube-D5 – Markenzeichen: das Bücherregal durch die ganze App** (`1-fragebogen`, `2-erster-plan`, `13-plan-ganz`, `7-ich`, `8-bezahlseite`)
- Stört: das Beste der App fehlt beim ersten Eindruck, beim Kauf und im eigenen Bereich; dort steht ein Standard-Buchsymbol oder nichts.
- Lösung: `1-fragebogen`: Buchsymbol raus, Regal über volle Breite, 140 pt hoch, Rücken füllen sich einmal von links (0,8 s; bei „Bewegung reduzieren“ sofort fertig). `2`: Regal 96 pt, Psalmen angehoben. `13`: Regal 72 pt statt des 4-pt-Balkens. `7`: Regal 120 pt unter dem Titel mit „x von 66 Büchern begonnen“, Tipp öffnet das Buch. `8`: Regal 64 pt statt Symbol.
- Abnahme: Regal auf allen fünf Bildern in gleicher Zeichnung; auf `1` und `8` kein Buchsymbol mehr; auf `7` keine leere untere Bildhälfte.

**BibelGlaube-D6 – Heute: Hauptknopf immer ganz sichtbar** (`9-heute-dunkel`, `21-heute-grosse-schrift`)
- Stört: bei dreizeiligem Vers schneidet die Menüleiste „4. Mose 14 lesen“ halb ab; bei großer Schrift ist kein Knopf zu sehen. Das helle Bild passt nur knapp.
- Lösung: Knopf (52 pt) fest 12 pt über der Menüleiste, Inhalt scrollt dahinter mit weichem Verlauf. Abstand Vers→Trennlinie 20 statt 36 pt; Zeile „40 Tage gelesen · 4. Mose 14–16“ entfällt (steht in der Liste).
- Abnahme: Knopf auf hell, dunkel und großer Schrift vollständig, mindestens 12 pt Abstand zur Leiste.

**BibelGlaube-D7 – Einstellungen: blauen Klotz und Formfehler weg** (`12-einstellungen-sprache`, `19-einstellungen-abo`)
- Stört: großer Block oben rund, unten eckig; die Zeilen darunter hängen ohne Karte; die Gruppe „Einstellungen“ hat dagegen eine Karte; Funkel-Symbol wirkt nach KI.
- Lösung: eine Karte #F5F7FA, Radius 20, drei Zeilen je 52 pt: „Lucevia Plus“ (kleines Lesezeichen #2C3A9E, rechts „Ansehen“), „Käufe wiederherstellen“, „Abo verwalten“. Sprache/Übersetzung zuerst, Abo als letzte Gruppe.
- Abnahme: keine vollflächig blaue Zeile, alle Ecken gleich rund, Text aller Zeilen an derselben linken Kante.

**BibelGlaube-D8 – Bezahlseite: Nutzen zeigen, Rechtliches bündeln** (`8-bezahlseite`, `9-bezahlseite-dunkel`, `sfr-8-…`)
- Stört: nirgends steht konkret, was Plus bringt; Testzeit und Abbuchung stehen mehrfach; drei Links untereinander kosten ca. 150 pt; „29. Dezember“ mitten im französischen Text, dort auch „tu“ und „vous“ gemischt; Zeile „Si vous autorisez…“ angeschnitten.
- Lösung: drei Zeilen Nutzen (15 pt, je 28 pt hoch, konkrete Plus-Funktionen). Kalenderzeile bleibt, im Kleingedruckten entfällt die Wiederholung. Links in einer Zeile, 12 pt #6B7280, mit „·“, Tippfläche 44 pt. Datum in der App-Sprache („29 décembre“), durchgehend „tu“.
- Abnahme: Nutzen, beide Preise und Knopf ohne Anschnitt auf einem Bild; Links in einer Zeile; kein deutsches Wort auf `sfr-8`.

**BibelGlaube-D9 – Entdecken und Ich: Inhalt statt leerer Listen, lesbare Hinweise** (`6-entdecken`, `7-ich`, `10-stelle-waehlen`, `3-heute`)
- Stört: sechsmal „6 Verse“ sagt nichts, darunter rund 290 pt leer; Suchfeld klebt auf `7` an „Psalmen“; Platzhalter ca. 2:1, leere Auswahlkreise ca. 1,3:1 – kaum sichtbar.
- Lösung: je Thema Zeile 72 pt: Name 17 pt halbfett, darunter der Anfang eines Verses in der Leseschrift 15 pt #6B7280, „6 Verse“ entfällt. Platzhalter #6B7280, Kreise 1,5 pt #8A93A3, Abstand Suchfeld→Liste 20 pt.
- Abnahme: Themenliste reicht bis kurz über die Leiste, jede Zeile mit eigenem Verstext; Platzhalter mindestens 4,5:1, Kreise mindestens 3:1.

---

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts daran gebaut. Nur Funktion, keine Noten für das Aussehen. Pfade ohne Zusatz liegen unter `Apps/BibelGlaube/`.

| Was | Stand |
|---|---|
| Zweig / Commit | `claude/bibel-leitbild`, c74104fb8 (Spitze am 27.12.) |
| GitHub-Lauf zu diesem Stand | **keiner**. Letzter App-Bau 51119329800 (22.12., b8c3ec0e1) wurde abgebrochen |
| Letzter grüner Teststand | 960894998 (26.12., „91 Tests grün“ steht nur im Commit-Text); danach drei Commits, dort selbst „ungetestet“ genannt |
| Eigene Prüfung | Alle acht Bibeltexte aus den Quellen nachgerechnet (`tools/bibel/pruefen.py` und eigene Prüfung); `Bible`, `Plans`, `DailyVerse`, `PlanEnrollment`, `DayKey` unverändert unter Linux übersetzt und ausgeführt; Oberfläche nur am Quelltext gelesen |

**Urteil: Am Quelltext und in der Rechnung bestanden, mit Mängeln. Kein schwerer Mangel, 2 mittlere, 8 kleine. Freigabe erst nach einem grünen Mac-Lauf zu diesem Stand.**

## 1. Funktionen

| Funktion | Ergebnis | Beleg |
|---|---|---|
| Bibeltexte vollständig | bestanden | 7 Texte mit je 31.102 Versen, BSB 31.086; je 66 Bücher, 1.189 Kapitel, 116 Psalm-Überschriften; kein Vers leer oder doppelt; alle SHA-256 gleich dem Ergebnis aus den Quellen |
| BSB: 16 fehlende Verse | bestanden, gewollt | Stehen in dieser Ausgabe nicht (z. B. Joh 5,4); die App sagt es (`verse.missing`, `Bible.swift:495`) |
| Verse richtig zugeordnet | bestanden | Joh 1,46, Neh 8,1, 1Kön 22,50, 1Chr 21,25, 2Kön 2,14 in allen 8 Texten derselbe Inhalt; Längenvergleich gegen die BSB in Fenstern von 8 Versen: kein Versatz-Verdacht (Hinweis, kein Vollbeweis) |
| Gedruckte Nummern je Ausgabe | bestanden | Hin und zurück für jeden Vers aller 8 Texte: 0 Fehler, keine Lücken außer den 16 BSB-Versen. Ps 51,10 zeigt DE/FR/NL/PL 51,12; Mal 4,2 zeigt DE 3,20; Hiob 41,1 zeigt NL 40,20 |
| Rechte und Angabe | bestanden | Alle acht laut `LIZENZ.md` gemeinfrei; Angabe je Text in „Über die Texte“ (`ProfileView.swift:807-831`). Rechtslage nicht selbst geprüft |
| Markierung, Notiz, Lesezeichen beim Wechsel der Übersetzung | bestanden | Gemeinsamer Schlüssel für alle Texte (`ReaderView.swift:815-866`) |
| Mehrere Pläne | bestanden | `PlansView.swift:94-121`; „Heute“ nimmt zuerst einen fälligen (`Models.swift`, `forToday`) |
| Alle 11 Pläne | bestanden | Ausgeführt: kein leerer Tag, kein Kapitel doppelt; Jahresplan 1.189 Kapitel in Reihenfolge |
| Verpasste Tage | bestanden | Ausgeführt über Silvester: Start 28.12., am 3.1. vier Tage offen; nach „Plan ab heute fortsetzen“ 0 offen, erledigte Tage und einzelne Kapitel erhalten |
| Jahreswechsel, Schaltjahr, Zeitumstellung | bestanden | 38.325 Fälle (7 Zeitzonen, 5 Starttage, darunter 29.2.2028, drei Uhrzeiten): 0 Fehler |
| Zeitzone, Tageswechsel | bestanden | Kalendertag als Text (`DayKey`); neuer Tag bei offener App (`RootView.swift:62-70`) |
| Pause eines Plans | gibt es nicht, nirgends versprochen | „Plan ab heute fortsetzen“ leistet dasselbe. „Plan beenden“ löscht den Fortschritt und sagt das vorher |
| Suche | bestanden | Wortlaut zuerst, ehrliche Trefferzahl (`Bible.swift:216-242`) |
| Stelle eintippen | **nicht bestanden** | Mangel M1 |
| Vorlesen | bestanden am Quelltext | Pause, Anruf, Kopfhörer, fehlende Stimme, nächstes Kapitel (`ReadAloud.swift`); Klang nur am iPhone prüfbar |
| Erinnerungen | bestanden am Quelltext | Abgelehnte Mitteilungen werden gesagt (`Reminder.swift`); vor dem Testende zwei Tage vorher |
| Gratis-Grenzen, Kauf | bestanden am Quelltext | 1 Plan, 5 Notizen, 1 Gebet (`Models.swift:383-390`), vor dem Tippen gekennzeichnet; nach Abo-Ende bleibt Vorhandenes nutzbar; Preis, erste Abbuchung, Wiederherstellen vorhanden |
| KI | keine vorhanden | Keine erzeugten Antworten, keine erfundenen Verse; Tages- und Themenverse sind feste Stellen und in allen 8 Texten da |
| Krisenhilfe | nicht nötig | Die App berät nicht. Empfehlung ohne Mangel: beim Plan „Trost … für schwere Zeiten“ eine ruhige Zeile mit Telefonseelsorge |
| Was das Gerät verlässt | bestanden | Kein eigener Netzwerkcode; Käufe über Apple; Datenschutzseite sagt dasselbe |

**Beim Umbau verloren:** keine Hauptfunktion. Weggefallen oder verlegt: Gebetsliste auf „Heute“ (jetzt unter „Ich“), Plan-Gruppen nach Länge und Thema (jetzt kurze zuerst, mit Empfehlung), Knopf „Versäumtes lesen“ (jetzt Tag antippen), Vergleichsliste der Bezahlseite, Bücherregal, Farbe Gelb (jetzt Türkis).

## 2. Mängel

### Mittel

**M1 – Übliche Abkürzungen werden nicht erkannt oder öffnen das falsche Buch** (im Alltag öfter; schon vor dem Umbau so)
- Ablauf, mit dem echten Code ausgeführt: Deutsch „Ez 3,1“ öffnet **Esra** statt Hesekiel; „Klgl 3,22“, „Dtn 6,4“, „Phlm 1“ finden nichts. Portugiesisch „Jn 2,1“ (Jona) öffnet **Johannes**, „Jd 1,3“ (Judas) öffnet **Richter**, „Jo 3,16“ und „Sl 23,1“ finden nichts. „Mc 4,3“ und „Lc 15,1“ finden in FR, IT, ES und PT nichts; polnisch „J 3,16“ und „Łk 15,1“ nichts.
- Die App druckt diese Kürzel selbst auf ihre Buchreiter (`BookPicture.swift:46`). Von je 66 eigenen Kürzeln versteht sie nicht richtig: DE 3, EN 3, FR 21, ES 11, IT 32, PT 37, NL 2, PL 29 (nachgebaut in Python, Stichproben im echten Code gleich).
- Ursache: `RefParser.book(for:)` (`Bible.swift`, Ende) kennt `shortName` nicht; die feste Liste `abbreviations` geht der gewählten Sprache vor.
- Lösung: `shortName` der gewählten Sprache als genauen Treffer **vor** `abbreviations` prüfen. Für Deutsch zusätzlich „Ez“, „Dtn“, „Ijob“ u. a. nach den Loccumer Richtlinien.
- Test: für alle 8 Sprachen und 66 Bücher muss `RefParser.book(for: buch.shortName)` dasselbe Buch liefern; dazu „Ez 3,1“ → Hesekiel 3.

**M2 – Pflichtangabe C617.1 fehlt** (Nutzer merken nichts; Apple kann das Hochladen ablehnen)
- `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der mitgelieferte Kern liest aber Datei-Zeitstempel (`PhotoCore/AI/ResultCache.swift:40-65`) und hat keine eigene Angabe.
- Lösung: Zeitstempel-Gruppe mit C617.1 ergänzen, wie in GainPlate und Boerse. Test: Datei auf beide Angaben prüfen.

### Klein

| Nr. | Mangel | Häufigkeit | Lösung und Test |
|---|---|---|---|
| K1 | Hilfeseite (`docs/bibelglaube/support.html`, `support-en.html`) erklärt „Aufholen“, „Plan verschieben“, „Nachlesen“, „Ganzer Plan“; diese Knöpfe gibt es nicht mehr | wer Hilfe sucht | Text auf „Plan ab heute fortsetzen“ und „Alle Tage“ ändern |
| K2 | Datenschutz- und Hilfeseite: Name, Anschrift und E-Mail sind noch Platzhalter | vor dem Einreichen nötig | Angaben des Inhabers, erst zur Veröffentlichung |
| K3 | Notiz-Blatt: Das Kreuz verwirft geänderten Text ohne Rückfrage (`ReaderView.swift`, `NoteEditor`) | selten, aber eigener Text weg | Bei `isChanged` fragen: „Sichern“ oder „Verwerfen“ |
| K4 | Mehrere Verse gewählt, dann „Notiz“: Sie hängt nur am ersten Vers, ohne Hinweis (`openNote`) | gelegentlich | Stelle des ersten Verses vorher nennen oder „Notiz“ nur bei einem Vers |
| K5 | Haken im Plan zurücknehmen löscht das Kapitel auch dann aus „gelesen“, wenn es früher unabhängig vom Plan gelesen wurde (`ReadingLog.unread`) | selten | Nur löschen, was dieser Haken angelegt hat; Test: erst frei lesen, dann abhaken und zurücknehmen |
| K6 | Nochmals gelesenes Kapitel behält das alte Datum, „zuletzt gelesen“ unter „Ich“ bleibt stehen (`ReadingLog.read`) | gelegentlich | `readAt` erneuern; Test mit zwei Tagen |
| K7 | Vorlesen ab einem angesprungenen Vers zählt am Ende das ganze Kapitel als gelesen (`ReaderView.swift:437-458`) | selten | Nur zählen, wenn ab Vers 1 gehört wurde |
| K8 | „Alle Tage“: Tipp auf einen halb gelesenen Tag öffnet das erste statt das erste offene Kapitel (`PlansView.swift`, `open`) | bei großen Plänen | Erstes offenes Kapitel öffnen |

## 3. Übersetzung und Tests

- 8 Sprachen: bestanden, `scripts/check_strings.py` meldet „Übersetzungen OK“.
- Tests: 17 (4f3172a84), 65 (053db13bf), jetzt 92. Entfernt: fünf Tests zu Bücherregal und Plan-Gruppen, die es nicht mehr gibt. Beim Vergleich 053db13bf → c74104fb8 keine Abschwächung eines bleibenden Tests gefunden; Speicher-Tests decken Neustart, Zeitzone, Umrechnung und fertigen Plan ab.
- Lücke: kein Test tippt die eigenen Kürzel ein (M1).

## 4. Offene Punkte aus Lauf 1

| Punkt | Stand |
|---|---|
| P9 fehlende Wörter | erledigt: Joh 8,12, Ps 1,1, Mk 1,13, Ri 11,25, Jos 3,5 (DE), Mt 6,13, 5,44, Joh 20,17, Offb 3,5 (FR) vollständig gelesen |
| P10 verschobene Verse | erledigt, alle fünf Stellen in 8 Texten |
| P11 Nummern NL und ES | erledigt: NL Hiob 41,1 zeigt 40,20; ES ohne doppelte Nummern |
| P12 Umrechnung alter Markierungen | Code und Tests vorhanden, in dieser Prüfung nicht ausgeführt |
| P13 Zeitzone, P14 fertiger Plan | erledigt am Quelltext, Tests vorhanden |
| P15 Aussagen zu den Texten | erledigt, Angaben und Prüfsummen passen zu den Quellen |
| P16 Belege | **offen**: kein grüner GitHub-Lauf, keine Bilder zu diesem Stand |

## 5. Für alle Apps

- C617.1 fehlt womöglich auch in anderen Apps: Jede App mit PhotoCore enthält `ResultCache` und braucht die Angabe.
- Hilfeseiten unter `docs/` nach jedem Umbau gegen die Knöpfe der App lesen; sie veralten unbemerkt.

## 6. Nicht prüfbar

- **Mac:** Bau und 92 Tests zum Stand c74104fb8, besonders die drei ungetesteten Commits (BookPicture, DiscoverView, Leaves, PlansView, WelcomeView).
- **Wartet auf Fotos:** alle Seiten nach dem 26.12., dazu Erinnerung abgelehnt, Zustand nach „Alle Daten löschen“, Bezahlseite, große Schrift.
- **iPhone:** Vorlesen mit echter Stimme, Eintreffen der Mitteilungen, Kauf und Wiederherstellen (App-Eintrag bei Apple fehlt noch).
- **Netz:** ob Datenschutz- und Hilfeseite online erreichbar sind (Adresse hier gesperrt).

# 27.12., Funktion nach Lauf 1

Frischer Prüfer, nichts daran gebaut. Nur Funktion, keine Noten für das Aussehen. Pfade ohne Zusatz liegen unter `Apps/BibelGlaube/`.

| Was | Stand |
|---|---|
| Zweig / Commit | `claude/bibel-leitbild`, b2b30c86c; verglichen mit c74104fb8 |
| GitHub-Lauf zu diesem Stand | **rot**: CI 52178479275 (Prüfzweig e754f7e25, App-Code gleich), fertig am 27.12. um 22:49 UTC: 105 Tests, **1 Fehler** (`StorageTests.testUpgradeKeepsEverything`). Der Baubericht nennt ihn noch „offen“ |
| Mac des Inhabers | laut Hauptstrang 105 Tests, 0 Fehler; das Protokoll liegt mir nicht vor |
| Eigene Prüfung | `Bible`, `BookAbbreviations`, `Plans`, `Models`, `ReadAloud`, `NoteDraft` unter Linux übersetzt (Speicher nachgebaut, ohne Oberfläche und Stimme): vier M1-Tests, drei ältere Tests zur Stellen-Eingabe und acht Tests zu K3 bis K8 grün. Dazu eigene Kürzelliste und Zufallsprobe, siehe unten |

**Urteil: M1, M2, K1 und K3 bis K8 bestanden, keiner ließ sich widerlegen. Kein schwerer Mangel, 2 mittlere, 5 kleine. Keine Freigabe, solange der GitHub-Lauf rot ist.**

## 1. Punkte aus der letzten Prüfung

| Nr. | Ergebnis | Beleg |
|---|---|---|
| M1 Abkürzungen | bestanden, Reste V1, V3, V4 | Eigene Liste, unabhängig von der im Code: übliche Kürzel und Namen aller 66 Bücher in 8 Sprachen, je mit Punkt, ohne Leerzeichen, Ziffer oder römischer Zahl davor, groß, klein, ohne Akzente. 68.296 Eingaben: 65.840 richtig, 256 mit Auswahl, 60 öffnen das übliche von zwei möglichen Büchern (de „1 Ko“ = Korinther, pt „Jo“ = Johannes), 2.092 „nicht gefunden“ (V4), 48 ein anderes Buch (3 seltene Kürzel, V3). „Ez 3,1“, „Klgl 3,22“, „Dtn 6,4“, pt „Jn 2,1“, „Jd 1,3“, pl „J 3,16“, „Łk 15,1“ stimmen jetzt |
| M1 Mehrdeutiges | bestanden | it „Gn 2“ bietet Jona und Genesis, „Gn 40“ öffnet Genesis; de „Jo 3,16“ bietet vier Stellen. Stellenwahl `PickerViews.swift:261-271`, Suche `PickerViews.swift:384-387` |
| M2 C617.1 | bestanden | `Resources/PrivacyInfo.xcprivacy:18`, Datei gelesen und zerlegt; `testPrivacyManifestNamesBothReasons` |
| K1 Hilfeseiten | bestanden | DE und EN nennen „Plan ab heute fortsetzen“ und „Alle Tage“; Blatt links öffnet den Tag wieder (`PlansView.swift`, `dayRow`) |
| K2 Anschrift, E-Mail | weiter offen | wartet auf den Inhaber |
| K3 Notiz-Blatt | bestanden, Rest V5 | Kreuz fragt, Herunterwischen gesperrt, Entwurf beim Wechsel in den Hintergrund gesichert (`ReaderView.swift:1008-1027`). Neuer Tag oder Rückkehr in die App schließt das Blatt nicht (`RootView.swift:62-70`) |
| K4 Notiz bei mehreren Versen | bestanden | `ReaderView.swift`, `noteVerse`; `testNoteNeedsOneVerse` |
| K5 Haken zurück | bestanden | Zufallsprobe mit dem echten Code: 24.000 Schritte (drei Pläne gleichzeitig; frei lesen, Tag oder Kapitel abhaken, zurücknehmen, Plan beenden): 0 Kapitel falsch gelesen oder ungelesen, 0 falsche Daten |
| K6 Datum erneuern | bestanden | `Models.swift`, `ReadingLog.read`; `testReadingAgainRenewsDate` |
| K7 Gehört | bestanden, Rest V6 | Mitte begonnen oder Vers übersprungen zählt nicht; Zurückspringen und Tempo schaden nicht (`ReadAloud.swift`, `advance`) |
| K8 „Alle Tage“ | bestanden | `PlanEnrollment.entry`; `testDayOpensAtFirstOpenChapter` |

**Notizen beim Wechsel der Übersetzung:** Notiz und Entwurf hängen am gemeinsamen Vers-Schlüssel, nicht an der Ausgabe; nichts geht verloren.
**Alte Daten:** zwei neue Felder in `ReadChapter`, beide mit Vorgabe; ein Übergang von einem echten alten Speicher ist nicht getestet.
**Verlorene Funktionen:** keine.

## 2. Mängel

### Mittel

**V1 – Versbereiche und Einzelverse in Büchern mit einem Kapitel werden abgelehnt** (im Alltag häufig: Predigttexte sind fast immer Bereiche; schon vor Lauf 1 so)
- Ablauf, mit dem echten Code ausgeführt, in allen 8 Sprachen gleich: „Joh 3,16-18“, „Mt 5,3-12“, „1 Kor 13,4-7“, „Joh 3,16f“ finden nichts. Ebenso „Jud 5“, „Phlm 6“, „2 Joh 9“, „Obd 3“ (dort ist die Zahl der Vers).
- Die App meldet dann „Diese Stelle gibt es nicht“ (`picker.notFound`). Das ist falsch, die Stelle gibt es. Beim Kopieren mehrerer Verse schreibt sie selbst „Johannes 3,16–17, 19“ und versteht das getippt nicht.
- Ursache: Muster in `RefParser.hits` (`Bible.swift`) erlaubt nach dem Vers nichts mehr; `place` kennt keine Bücher mit nur einem Kapitel.
- Lösung: Alles nach dem ersten Vers („-18“, „–18“, „f“, „ff“, „, 19“) annehmen und zum ersten Vers springen. Bei Büchern mit einem Kapitel eine Zahl über 1 als Vers lesen.
- Test: die genannten Eingaben in 8 Sprachen; „Jud 5“ → Judas 1,5; „Joh 3,99-100“ weiter „nicht gefunden“.

**V2 – Test zur Umrechnung alter Notizen ist auf GitHub rot** (Nutzer merken nichts, sperrt aber die Freigabe)
- `testUpgradeKeepsEverything` (`BibelGlaubeTests.swift:1231`): Zwei alte Notizen fallen auf einen Vers. Erwartet „Überschrift, Gnade“, gekommen „Gnade, Überschrift“. **Beide Texte sind da**, nur die Reihenfolge ist vertauscht.
- Test und Umrechnung sind in Lauf 1 nicht geändert worden. Der letzte grüne GitHub-Lauf (51057065269, 22.12.) ist älter als dieser Test. **Ursache nicht gefunden:** Sortiert wird nach `updated` (`Models.swift`, `renumberMarks`), das müsste eindeutig sein. Möglich ist ein Unterschied der iOS-Fassungen (GitHub-Rechner macos-26, Mac des Inhabers mit Xcode 27.2) oder ein Zufallsfehler.
- Betroffen wären nur Notizen aus der Fassung vor Dezember 2026.
- Lösung: `updated` beider Einträge vor und nach dem Speichern im Test ausgeben. Dann so sortieren, dass die Reihenfolge fest ist, etwa nach alter Stelle (Kapitel, Vers). Den Test nicht einfach lockern. Abnahme: GitHub-Lauf grün.

### Klein

| Nr. | Mangel | Häufigkeit | Lösung und Test |
|---|---|---|---|
| V3 | Kennt die eigene Sprache ein Kürzel nicht, nimmt die App ohne Rückfrage das Buch einer anderen Sprache: es „Hc 2“ (Hechos) öffnet Habakuk, nl „Js 40“ (Jesaja) sucht in Josua; fr „Sg 3“ (Weisheit) öffnet das Hohelied, „1 M 2“ (1. Makkabäer) öffnet Genesis | selten | „Hc“ und „Js“ in die Tabellen; Treffer, die nur aus einer anderen Sprache kommen, als Auswahl zeigen statt springen (`RefParser.books`, Schritte 3 und 4). Test mit diesen vier |
| V4 | Gängige Schreibweisen ohne Treffer: nl „1 Korinthiërs“ (alte Schreibweise, passend zur mitgelieferten Statenvertaling), en „1st Corinthians“, „First Samuel“, fr „1ère Corinthiens“, „Actes des Apôtres“, es „Hechos de los Apóstoles“, it „Atti degli Apostoli“, pt „Atos dos Apóstolos“, „Cânticos“, de „Sprueche“, „Roemer 8“, „1. Koenige 3“ | gelegentlich, Meldung „nicht gefunden“ | Als weitere Namen eintragen; Ordnungszahlen (1st, First, 1ère, 2e) auf die Ziffer kürzen; ae, oe, ue annehmen |
| V5 | Entwurf nur halb geschützt: (a) Der Gedanke auf „Tag geschafft“ wird auch als Notiz gespeichert, hat aber keinen Entwurf; beendet iOS die App, ist er weg (`DayDoneView`, `thought`). (b) Ein geretteter Entwurf im Leser meldet sich nicht; man sieht ihn nur, wenn man genau diesen Vers wieder öffnet. (c) Gesichert wird erst bei `.background`; ob das beim Wegwischen der App immer kommt, ist nur am iPhone prüfbar | selten | `NoteDraft` auch dort nutzen, schon bei `.inactive` sichern, beim nächsten Start einmal „Angefangene Notiz zu Joh 3,16 fortsetzen?“. Test: Entwurf je Eingabefeld, neu laden |
| V6 | Neu durch K7: Steht das Vorlesen auf Pause und man liest selbst bis zum Ende, zählt das Kapitel nicht von allein (`noteReadIfDone` verlangt `.idle`, `ReaderView.swift:427`). Der Knopf am Kapitelende geht weiter | gelegentlich | Nur bei `.playing` sperren. Test: Pause, Ende gesehen, 15 Sekunden → gelesen |
| V7 | Angefangenes Gebet: Zurück ohne „Plus“-Knopf verwirft den Text ohne Frage (`DiscoverView.swift`, `PrayersPage`); schon vor Lauf 1 so | selten | Entwurf behalten wie bei Notizen |

## 3. Übersetzung, Tests, Daten

- 8 Sprachen: bestanden, `scripts/check_strings.py` meldet „Übersetzungen OK“; drei neue Texte in allen Sprachen vorhanden.
- Tests: 92 → 105. Der Vergleich zeigt nur Zugänge, kein Test entfernt oder abgeschwächt. Alle 13 neuen Tests liefen auf GitHub ohne Fehler.
- Lücken: kein Test tippt einen Versbereich ein; die Rückfrage am Kreuz ist nur am Quelltext geprüft.
- Was das Gerät verlässt: unverändert nichts. Der Entwurf liegt nur auf dem iPhone, „Alle Daten löschen“ entfernt ihn (`testNoteIsNotLostSilently`).

## 4. Nicht prüfbar

- **Mac:** warum V2 dort grün und auf GitHub rot ist.
- **Wartet auf Fotos:** voller Satz (Lauf 52183204055 stand in der Warteschlange). Ohne eigenes Foto: Auswahl bei mehrdeutiger Stelle, Rückfrage bei geänderter Notiz, blasse „Notiz“ bei mehreren Versen.
- **iPhone:** Vorlesen mit echter Stimme, Mitteilungen, Kauf und Wiederherstellen, Entwurf beim Wegwischen der App.
- **Sprachen:** Kürzel in FR, ES, IT, PT, NL und PL nach Fachwissen, kein Muttersprachler hat sie gelesen.

# 28.12., Funktion nach Lauf 2 (Stand 49dd036dd, vorher b2b30c86c)

**Urteil: bestanden.** Kein schwerer und kein mittlerer Mangel, sechs kleine. V1 und V3 bis V7 sind behoben. V2 ist am Quelltext gelöst; ob der GitHub-Test damit grün wird, zeigt erst der Lauf dort.

- Kein GitHub-Lauf zu diesem Stand (abgefragt), nach Vorgabe erst nach bestandener Funktion. Mac laut Hauptstrang: 113 Tests ohne Fehler, `testUpgradeKeepsEverything` je 40-mal auf altem und neuem Stand grün.
- Eigene Probe unter Linux mit den echten Dateien. Speicher und Ablauf der Bildschirme sind dabei nachgebaut, die Oberfläche selbst lief nicht.

## 1. Punkte aus Lauf 1

| Nr. | Ergebnis | Beleg |
|---|---|---|
| V1 Bereiche, Ein-Kapitel-Bücher | bestanden | Eigene Liste der Kürzel aller 66 Bücher in 8 Sprachen, je mit neun Schreibweisen („1,2-3“, „1:2–3“, „1,2f“, „1,2ff.“, „1, 2 - 3“, „1,2.4“, „1,2a“, „1:2-2,1“, „1,2“), bei Obadja, Philemon, 2. und 3. Johannes und Judas zusätzlich „5“, „5-7“, „5f“: 15.942 Eingaben. 15.372 gehen direkt zum richtigen Vers, 381 fragen mit der richtigen Stelle zur Wahl nach, 180 sind nicht verstanden (seltene Formen, W1), 9 bieten nur ein anderes Buch an (de „Ag“, unüblich). **Keine öffnet ungefragt ein falsches Buch.** „1. Mose 1,1-2,4a“, „Röm 8,31b-39“, „Mal 3,20-22“, „Jud 24-25“ stimmen |
| V1 Meldung | bestanden | „Joh 3,0“, „Ps 119,177“, „Jud 26“, „Psalm 151“: „gibt es nicht“. „Sirach 5“, „Joh 3,16 bis 18“: „nicht verstanden“, mit Beispiel (`Bible.swift`, `failure`; `PickerViews.swift`, `goToTyped`) |
| V2 Reihenfolge | am Quelltext bestanden, GitHub offen | siehe Abschnitt 2 |
| V3 Fremde Kürzel | bestanden | es „Hc 2“ → Apostelgeschichte, nl „Js 40“ → Jesaja; fr „Sg 3“ und „1 M 2“ fragen nach |
| V4 Lange Namen | bestanden, Rest W1 | alle genannten Beispiele gehen |
| V5 Entwürfe | bestanden | siehe Abschnitt 3 |
| V6 Pause | bestanden, Rest W3 | `ReaderView.swift`, `isRead`; gesperrt nur bei `.playing` |
| V7 Gebet | bestanden | `DiscoverView.swift`, `PrayersPage`: Zurück behält den Text, der „Plus“-Knopf leert ihn |

## 2. V2: Ist die Reihenfolge eindeutig?

- **Ja.** Sortiert wird nach Zeitpunkt, alter Stelle, Anlagedatum (`Models.swift`, `renumberMarks`). Zwei Notizen, die zusammenfallen, haben verschiedene alte Stellen; bei gleichem Zeitpunkt entscheidet also immer die Stelle. Nachgerechnet: 3 Zeitlagen in je 6 Einfüge-Reihenfolgen, je Zeitlage immer dasselbe Ergebnis, kein Text verloren.
- **Ursache auf GitHub weiter unbekannt.** Der alte Test setzt den Zeitpunkt der „Überschrift“ auf 1970, den anderen auf jetzt. Mit diesen Werten kam auch die alte Sortierung zum richtigen Ergebnis. Die Zeitpunkte müssen dort also schon falsch im Speicher gestanden haben.
  - Waren sie **gleich** (Vorgabewert statt des gesetzten Werts), ist der Test jetzt grün.
  - Waren sie **vertauscht**, bleibt er rot. Dann nennt die Fehlermeldung jetzt die gespeicherten Werte.
- Andere Ursachen: Ungenaues Speichern scheidet aus (Abstand 56 Jahre). Eine Umwandlung der Datenbank gibt es im Test nicht, der Speicher ist neu.
- **Nutzer:** Die App legt den Eintrag erst an und setzt dann den Zeitpunkt (`NoteEditor.save`, `mark(for:)`), der alte Test macht es umgekehrt. Den Weg der App prüft jetzt `testUpgradeJoinsNotesInFixedOrder`. Schlimmstenfalls stehen zwei alte Texte in anderer Folge, verloren geht nichts.
- Bleibt der alte Test auf GitHub rot, ist das nach diesem Befund ein Fehler im Aufbau des Tests: Zeitpunkt dort erst nach dem Einfügen setzen, erwartetes Ergebnis nicht ändern.

## 3. V5 und V7: Entwürfe

Zufallsprobe mit dem echten `NoteDraft`-Code, 40.000 Schritte: tippen, sichern, verwerfen, Notiz löschen, Gedanke auf „Tag geschafft“, 7.948-mal App beendet, 3.853-mal fortgesetzt, auch mehrfach hintereinander.

- **Nichts verloren:** Nach jedem Beenden fragte der Start zum richtigen Vers und zeigte genau den letzten Text.
- **Nichts ungefragt überschrieben:** Die gesicherte Notiz ändert sich nur über „Sichern“; ein Gedanke kommt darunter.
- **Gelöschtes kommt nicht wieder:** Nach Sichern, Verwerfen und Löschen blieb kein Entwurf übrig.
- Verdrängt etwas die Nachfrage beim Start, bleibt der Entwurf gespeichert und kommt beim nächsten Start. „Alle Daten löschen“ entfernt ihn (Schlüssel beginnt mit `bibel.`).

## 4. Mängel

Schwer: keine. Mittel: keine. Klein:

| Nr. | Mangel | Häufigkeit | Lösung und Test |
|---|---|---|---|
| W1 | Nicht verstanden werden „Joh 3 16“ (nur Leerzeichen), „Joh 3,16/17“, „3,16 und 17“, „3,16 bis 18“, „John 3 verse 16“, „Lk 2,1–20 (21)“, „1. Buch Mose 1“, „Johannesevangelium 3“, es „Primer Samuel“, „Tercer Juan“, „1era Corintios“, pl „1 List do Koryntian 13“. Die Meldung ist richtig und nennt ein Beispiel | gelegentlich | Leerzeichen zwischen zwei Zahlen wie Komma lesen; „/“, „und“, „bis“ je Sprache sowie die Namen ergänzen. Test mit dieser Liste |
| W2 | Verse, die eine Ausgabe nicht enthält: en „Matthew 17:21“ und „Acts 8:37-38“ melden „Passage not found“, obwohl die App dafür „Not included in this translation“ kennt und Apg 8,38 da ist. Schon vorher so | selten | In diesem Fall `verse.missing` zeigen, bei Bereichen zum nächsten vorhandenen Vers. Test mit beiden |
| W3 | Rest aus V6: Ist das Kapitelende beim Vorlesen schon im Bild und drückt man danach Pause, prüft die App nicht neu (`noteReadIfDone` läuft nur beim Erscheinen des Endes und nach 15 Sekunden). Der Knopf am Ende geht. Der Test prüft nur die Bedingung, nicht den Auslöser | selten | Auch beim Wechsel auf Pause prüfen, aber nur, wenn man danach selbst rollt, sonst zählt halb Gehörtes |
| W4 | „Tag geschafft“ räumt beim Schließen nicht noch einmal auf, das Notizblatt schon (`onDisappear`). Übernimmt die Tastatur nach „Sichern“ noch eine Wortkorrektur, könnte der Gedanke als Entwurf übrig bleiben; der nächste Start böte ihn doppelt an. Nicht nachgestellt, nur am iPhone zu klären | wohl sehr selten, nur mit Nachfrage | `DayDoneView`: beim Verschwinden `keepThought(nil)` |
| W5 | Nachfrage beim Start hat kein „Später“: Wer schnell lesen will, muss fortsetzen oder verwerfen. „Verwerfen“ löscht ohne zweite Frage | selten | Dritter Knopf „Später“, Entwurf bleibt |
| W6 | fr „Sg 3“ (Weisheit) und „1 M 2“ (Makkabäer) bieten Hohelied und Genesis zur Wahl an, ohne zu sagen, dass die Bücher fehlen | selten | Hinweis „nicht enthalten“ |

Weiter offen: K2 (Name, Anschrift, E-Mail auf den Hilfeseiten), wartet auf den Inhaber.

## 5. Tests, Sprachen, Daten

- Tests 105 → 113, keiner entfernt oder abgeschwächt. Einziger geänderter alter Test: `testUpgradeKeepsEverything` nennt im Fehlerfall zusätzlich die Zeitpunkte, die Erwartung ist gleich.
- 8 Sprachen: `check_strings.py` meldet „Übersetzungen OK“, die drei neuen Texte stehen in allen acht.
- C617.1 vorhanden (`Resources/PrivacyInfo.xcprivacy:18`). Das Gerät verlässt weiter nichts, auch Entwürfe nicht. Der Kern ist nicht geändert.
- Verlorene Funktionen: keine. Neu ist eine Rückfrage bei Kürzeln aus anderen Sprachen (de „Jn“, „1Cor“).

## 6. Nicht prüfbar

- **GitHub:** ob V2 dort grün wird.
- **iPhone:** Nachfrage und Notizblatt nach echtem Beenden, auch durch Wegwischen; Wortkorrektur (W4); echte Stimme, Mitteilungen, Kauf.
- **Wartet auf Fotos:** Lauf 52183204055 steht noch in der Warteschlange und zeigt den Stand aus Lauf 1. Ohne Foto: Nachfrage beim Start, „nicht verstanden“, Auswahl bei fremdem Kürzel.
- **Sprachen:** neue Texte und Kürzel in FR, ES, IT, PT, NL, PL hat kein Muttersprachler gelesen.
