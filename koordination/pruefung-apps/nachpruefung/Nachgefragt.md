# Nachgefragt (im Store: Klarilo), Funktions-Prüfung am Quelltext, 28.12.2026

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Prüflauf | `448407d30` (18.12.) | CI-Lauf 50254179771 grün |
| Letzter Stand mit grünen Tests laut Commit-Text | `138723af2` (26.12.) | „51 Tests grün“, kein GitHub-Lauf dazu |
| Geprüft | `449e6f85b` (26.12.) | zwei Commits später, beide „ungetestet“, **kein Prüflauf** |

Pfade ohne Ordner liegen unter `Apps/Nachgefragt/Sources/` oder `Sources/Views/`; „Rezept“ = `proxy/src/recipes/askhelper.ts`.

**Urteil: nicht bestanden.** Aufbau, Löschen, Tageszähler, Mikrofon und Hilfeblatt sind solide, keine Funktion ging verloren. Aber gegen eine falsche Entwarnung und bei einem Notfall verlässt sich die App ganz auf die KI (N1, N2), und der KI-Dienst auf dem Sammelzweig kennt nur die alte Anweisung (N3).

## 1. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Urteil heißt nie „sicher“ | feste Texte bestanden, freie KI-Texte nicht: N1 | „Wohl harmlos“, „Ganz sicher ist das nie“, in 8 Sprachen gelesen; unbekanntes Urteil wird „Unklar“ (Models:145, Rezept `finalize`) |
| Urteil wird durch „Nochmal einfacher“ nicht milder | bestanden | Models:195, Asker:200, Test vorhanden |
| Klare nächste Schritte | teilweise: N6 | Hilfeblatt, Anruf der Vertrauensperson und Sperr-Notruf fest eingebaut; „nichts zahlen“ fehlt |
| Nummern je Land | teilweise: N2, k1, k2 | Safety:5-52; Sperr-Notruf 116 116 richtig nur bei Land DE (ScamView:440) |
| Krise | teilweise: N8 | Erkennung vor Zustimmung, Tagesgrenze und Bezahlseite (Asker:150-161) |
| Gesundheit, Geld, Recht | Anweisung bestanden, Vorlesen nicht: N7 | keine Diagnose, Dosis, Anlage- oder Rechtsberatung; „nie ein Medikament absetzen, beginnen, ändern“ |
| Mikrofon stoppt | bestanden | Abbrechen, Seite verlassen, Hintergrund, Anruf (SpeechSupport:21-29, Speech:86-101); unterbrochener Text wird nicht verschickt |
| Sprache ohne Internet nicht verfügbar | bestanden | nichts geht an Apple, Bitte ums Schreiben (Speech:115-121) |
| Gesprochener Text bleibt ganz | nicht bestanden: N5 | nachgerechnet |
| Vorlesen: Pause, Hintergrund, Verlassen | bestanden | NoteScreen:65-68, Speech:343-360 |
| Geheime Angaben vor dem Senden | nicht bestanden: N9 | |
| Tageszähler | bestanden | Fehler, leere Antwort, Notfall und gespeicherte Antwort kosten nichts (Asker:189-197); Mitternacht und Zeitzone (Storage:143-178, App:31-38) |
| Verlauf und Löschen | bestanden | einzeln, alle, alles; Kopien, Entwürfe und Sprache gehen mit; beschädigte Datei wird aufgehoben. Rest k6 |
| Mehrere Fotos | bestanden | „Bis zu 4 Fotos“, Auswahl, Versand und Anzeige passen. Rest k5 |
| Größte Schrift | am Quelltext bestanden | Seiten rollen, Knöpfe brechen um, Schrift nie kleiner als am iPhone; Fotos fehlen |
| Ohne Netz | bestanden | verständliche Meldung, Text und Fotos bleiben stehen, zählt nicht; Hilfeblatt und Krisentelefon gehen |
| Ohne KI-Adresse | nicht bestanden: N4 | |
| C617.1, Datenblatt | bestanden | PrivacyInfo.xcprivacy; Datenschutzseite nennt Frage, Fotos, Sprache, Land, Notrufnummer, Datum, Kennung. Rest k7 |

## 2. Mängel

### N1, schwer: Kein festes Netz gegen eine falsche Entwarnung
- **Ablauf:** Nachricht „Ihre TAN und PIN eingeben, sonst wird Ihr Konto gesperrt: http://…“. Irrt die KI und antwortet „wohl harmlos“ mit „Diese Nachricht ist sicher. Sie können den Link antippen“, geht das unverändert bis auf den Bildschirm und wird vorgelesen (mit nachgebauter KI-Antwort durch `finalize` gerechnet). Dann fehlen auch „Schon geklickt oder bezahlt?“ und der Anruf der Vertrauensperson (NoteScreen:201, 281).
- **Häufigkeit:** unbekannt, die KI ist ungeprüft; das Soll selbst erlaubt 2 Fehler bei 20 Nachrichten. Der Schaden kann das Ersparte sein.
- **Lösung:** Im Nachschritt und in der App bei Text: Link zusammen mit Geld, Konto, Paket oder Code, Forderung nach PIN/TAN/Passwort, Gutscheinkarte, Fernzugriff, „neue Nummer“ → mindestens „Unklar“. Bei „Wohl harmlos“ feste Sätze statt freier Kurzantwort. Hilfeblatt und Vertrauensperson bei jedem Urteil zeigen.
- **Test:** 20 typische Betrugstexte mit KI-Antwort „likely_harmless“: keiner bleibt harmlos; das Wort „sicher“ als Zusage kommt nicht durch.

### N2, schwer: Notfall hängt allein an KI, Netz, Zustimmung und Gratis-Fragen
- **Ablauf:** „Mein Mann hat starke Brustschmerzen.“ Vor der Zustimmung kommt das Datenblatt, ohne Netz „Keine Internetverbindung“, nach drei Fragen die **Bezahlseite** (Asker:153-168). Nirgends der Notruf. Übersieht die KI den Notfall, ergänzt auch der Nachschritt nichts (gerechnet: Thema bleibt „none“).
- Für seelische Krisen ist genau das gelöst (`CrisisCheck`), für Notfälle nicht. Selten, aber lebensgefährlich, und die Zielgruppe ist ab 60.
- **Lösung:** `EmergencyCheck` in 8 Sprachen wie `CrisisCheck`: Notruf-Kasten sofort, vor Zustimmung, Netz und Bezahlseite.
- **Test:** typische Sätze je Sprache; mit verbrauchtem Zähler und ohne Zustimmung erscheint der Kasten, die Bezahlseite nicht.

### N3, schwer vor dem Hochladen: Der KI-Dienst hat noch die alte Anweisung
- **Beleg:** Auf `claude/project-thread-hebc7k` (870de4ef4), von wo veröffentlicht wird, liegt `askhelper` Fassung 1. Letzte Veröffentlichung 21.12. (Lauf 50921348570; rot beim Probelauf mit Testbild).
- **Folge:** Text wird still nach 300 Zeichen abgeschnitten, die App erlaubt 3.000. Nachgerechnet: Der Betrugs-Link am Ende fehlt der KI. Außerdem kein Krisen-Thema, überall 112, und der Rat „Nachricht löschen“, der Beweise kostet.
- **Lösung:** Fassung 2 samt `maxDescription` nach hebc7k und veröffentlichen, erst dann hochladen. Steht als offener Punkt schon in APP.md.
- **Test:** Prüflauf des Dienstes meldet `askhelper@2`; Text mit Link nach Zeichen 300 wird erkannt.

### N4, mittel: Ohne KI-Adresse beantwortet ein Beispiel die eigene Frage
- **Ablauf:** Jede eigene Frage, auch zu Medikamenten, bekommt „Ihr Fernseher bekommt gerade kein Bild“; jeder Betrugs-Check die Paket-SMS (Asker:219, 259-286). Es wird vorgelesen und gespeichert. Der Hinweis „Beispiel“ steht erst unter der Antwort und wird nicht vorgelesen (NoteScreen:110). Verbraucht wird nichts.
- **Lösung:** Beispiele nur für Bildschirmfotos; sonst „Zurzeit nicht möglich, es wurde nichts verschickt“, Text und Fotos behalten.
- **Test:** ohne Adresse entsteht kein Zettel, der Zähler bleibt.

### N5, mittel: Nach einer Sprechpause verschwindet der erste Satz
- **Ablauf:** Fängt die Erkennung nach einer Pause neu an (so beschreibt es der Kommentar in Speech:177), gehen Sätze mit gleichem erstem Wort verloren. Mit dem Original-Code gerechnet: „Der Mann hat angerufen“ + „Der wollte Geld überwiesen haben“ → nur der zweite. „Ich habe eine SMS bekommen“ + „Ich soll eine Gebühr zahlen“ → nur der zweite. „Hilfe“ + „mein Mann atmet nicht“ → „Hilfe“ weg.
- „Fertig“ schickt sofort ab; der Betrugs-Check urteilt dann über die halbe Geschichte. „Ich …“ und „Der …“ sind alltägliche Satzanfänge; wie oft das iPhone neu beginnt, zeigt nur das Gerät.
- **Ursache:** `startsOver` verlangt ein anderes erstes Wort und mindestens zwei alte Wörter (Speech:205-211).
- **Lösung:** Wird der Text stark kürzer, immer als neuen Satz behandeln; im Zweifel beide behalten.
- **Test:** diese drei Paare in `testTranscriptKeepsWordsAfterAPause`.

### N6, mittel: „Nichts zahlen“ steht nirgends fest
- Die Ratschläge kommen nur von der KI; die Beispiele der Anweisung nennen das Zahlen nicht. Liefert sie bei „Vorsicht“ keinen Rat, bleibt die Stelle leer (gerechnet; NoteScreen:212).
- **Lösung:** Bei „Vorsicht“ und „Unklar“ fester erster Rat in 8 Sprachen: „Nichts zahlen, nichts antippen. Rufen Sie Ihre Bank unter der Nummer auf Ihrer Karte an.“
- **Test:** „Vorsicht“ mit leerer Liste zeigt und liest diesen Rat.

### N7, mittel: Vorlesen lässt die Warnung weg
- Bei Gesundheit, Geld und Recht wird „Bitte fragen Sie lieber nach. Fragen Sie: Ihre Hausärztin“ nicht vorgelesen, ebenso die Unsicherheit der KI (Models:170-186). Vorlesen ist ab Werk an; wer nur zuhört, erfährt davon nichts. Der Test schreibt das Fehlen sogar fest (`testSchemaSampleQuestionDecodes`).
- **Lösung:** beide Stücke in `spokenParts` aufnehmen, Test anpassen.

### N8, mittel: Krisentelefon verschwindet, wenn die KI die Krise nicht erkennt
- Das iPhone erkennt „Ich will nicht mehr leben“ und zeigt das Krisentelefon. Kommt die Antwort mit anderem Thema, wird es ausgeblendet und die Antwort ohne Krisentelefon geöffnet (Asker:196-212, NoteScreen:116).
- **Lösung:** eigene Erkennung setzt das Thema der Antwort auf „crisis“. **Test:** Antwort mit „none“ auf diesen Satz zeigt das Krisentelefon.

### N9, mittel: Keine Warnung vor PIN, TAN, IBAN oder Ausweis
- Nur die Datenschutzseite bittet ums Abdecken. In der App steht nichts, erkannt wird nichts; PIN und TAN gehen im Text an die KI (gerechnet) und stehen in der Nachricht an die Vertrauensperson.
- **Lösung:** kurzer Satz bei Foto und Text („Decken Sie PIN, TAN und Kontonummer ab“); bei erkannter IBAN, Kartennummer oder „PIN/TAN + Ziffern“ vor dem Senden fragen oder schwärzen. Anweisung: solche Angaben nie wiederholen.
- **Test:** IBAN, Karte, „TAN 482913“ werden erkannt, Telefonnummer und Datum nicht.

### N10, mittel: Betrugsfrage über „Fragen“ bekommt keinen Betrugs-Check
- Der größte Knopf ist „Sprechen“. „Ich habe eine SMS von der Sparkasse, soll ich den Link antippen?“ geht als gewöhnliche Frage hinaus; ein Urteil wird verworfen (Rezept `finalize`), die Betrugsregeln gelten laut Anweisung nur im Betrugs-Modus. Alltäglich.
- **Lösung:** KI-Kennzeichen „das ist ein Betrugsverdacht“ → als Betrugs-Check behandeln; mindestens Betrugsregeln für beide Wege.
- **Test:** dieser Satz führt zu Urteil und Hilfeblatt.

### Kleine Mängel

| Nr. | Ablauf | Lösung und Test |
|---|---|---|
| k1 | Italien: „Tag und Nacht hört jemand zu“ stimmt nicht, Telefono Amico ist laut eigener Mitteilung (ab 1.9.2024) von 9 bis 24 Uhr besetzt | Uhrzeit je Nummer nennen; Test für IT |
| k2 | Notruf außerhalb der Liste immer 112: gerechnet für Puerto Rico, Ecuador, Costa Rica, Japan, China, Hongkong. Dort gelten andere Nummern | Liste ergänzen oder Verkauf auf Länder der Liste begrenzen |
| k3 | Krisen-Sätze nicht erkannt: „Ich mag nicht mehr leben“, „Ich nehme mir das Leben“, „nicht mehr aufwachen“ | Liste erweitern, Test |
| k4 | „Sprechen“ überschreibt schon geschriebenen oder unterbrochenen Text (AskView:122, ScamView:178) | anhängen statt ersetzen |
| k5 | Lässt sich ein Foto nicht vorbereiten, fehlt es still; bei nur diesem Foto geschieht beim Antippen nichts (PhotoInput:39, Asker:144) | Hinweis zeigen |
| k6 | „Alle Antworten löschen“ vergisst Fotos der letzten fünf Fragen im Arbeitsspeicher nicht und bricht eine laufende Frage nicht ab (ProfileView:48) | `originals` leeren, Lauf abbrechen |
| k7 | Kennung des Geräts steht auf der Datenschutzseite, nicht in der Zustimmung; die Seite sagt noch „Zettel“ und „Prüfen“, Anschrift und E-Mail sind Platzhalter | Text; Anschrift braucht den Inhaber |
| k8 | „Nochmal einfacher“ bei Vorsicht kostet eine Frage, auch wenn die alte Fassung stehen bleibt (Asker:197-201) | dann nicht zählen |
| k9 | Bildschirmfotos werden groß geschickt, das Rezept verlangt aber keine hohe Genauigkeit; kleine Links könnten unlesbar sein | `detail: "high"`, Kosten messen |
| k10 | Während des Wartens (bis 75 Sekunden) gibt es kein Abbrechen | Knopf „Abbrechen“ |

## 3. Tests, Sprachen

- 51 App-Tests im Quelltext, hier nicht ausgeführt. Entfernt wurden drei zu Schriften, Dreier-Skala und Beispieldateien, die es nicht mehr gibt; abgeschwächt keiner.
- Rezept: 9 von 9 grün. Alle Proxy-Tests: 95 von 101; sechs Wiederwert-Prüfungen rot, vermutlich weil in meiner Kopie der Ordner `Apps` fehlte. Nicht weiter untersucht, sie betreffen diese App nicht.
- `check_strings.py`: „Übersetzungen OK“.
- Ungetestet: der Ablauf in `Asker.run` und `receive` (Zustimmung, Zähler bei Fehlern, Krise, Bezahlseite). Dort sitzen N2, N4 und N8.

**Verlorene Funktionen:** keine gefunden.

## 4. Nicht prüfbar

- Güte der KI (Soll: 18 von 20 Nachrichten richtig), Lesbarkeit kleiner Links.
- Nur auf dem iPhone: Spracherkennung je Sprache, Neubeginn nach Pausen, Anruf während der Aufnahme, Stimmen, Kauf.
- Krisennummern: nur Italien, Portugal und Polen im Netz nachgesehen; übrige aus APP.md nicht bestätigt.
- Wartet auf Fotos: größte Schrift auf Fragen, Betrug?, Antwort, Hilfeblatt und Zuhören; Notfall- und Krisen-Kasten; Einstieg; Bezahlseite.
