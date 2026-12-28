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

## 28.12., Funktion nach Lauf 1

Stand `79e3723d5db97285ded894ff95e0338803eacedf` gegen `449e6f85b814c175a0cca5637070f7c51c4a50fd`. **Urteil: nicht bestanden** (kein schwerer Mangel im App-Code mehr, drei mittlere; N3 bleibt Pflicht vor dem Hochladen).
Geprüft mit Swift für Linux: Netz, Notfall/Krise, Schwärzung, Sprech-Sammler und feste Regeln aus dem Quelltext (Kern-Texte, Link-Erkennung beim Teilen und Satztrennung ersetzt). Ablauf in `Asker` und Ansichten nur gelesen.

### Messung des Betrugs-Netzes mit eigenen Nachrichten (vor dem Blick in seine Muster geschrieben, ohne KI)
| | Betrug | übersehen | harmlos | Fehlalarm |
|---|---|---|---|---|
| Deutsch | 28 | 10 | 28 | 2 |
| Englisch | 24 | 6 | 18 | 0 |
| FR, ES, IT, PT, NL, PL | 18 | 3 | 15 | 0 |
| zusammen | 70 | **19 (27 %)** | 61 | 2 (3 %) |

App und Rezept kommen auf dieselben Zahlen. Übersehen wurden auch bekannte Maschen: neue Nummer mit „schreib mir auf diese Nummer … Rechnung helfen“, „in der App auf Freigeben drücken“, Google-Play-Karten, Gewinn gegen Versandkosten, „schick mir 800 Euro“, Karte wird abgeholt (NL), Code an die Bank (PT), HMRC mit der Endung `.claims`.
Allgemeine Regeln, die fehlen: Aufforderung + Geldbetrag; Guthabenkarte + „kaufe/schick“; „Freigeben/bestätigen“ + Bank; Geld/Karte + „holt ab“ in allen Sprachen; Adresse mit beliebiger Endung statt fester Endungsliste; Drohung + „zahlen“. Ausgeschrieben gehört das als „Unklar“, nicht als „Vorsicht“.

### Mängel
**M1, mittel: Finden Netz und KI nichts, fehlt „Nichts zahlen, erst selbst nachfragen“.**
- Gerechnet, vorgelesen wird: „Nichts Auffälliges gefunden. Das ist keine Garantie. Im Zweifel fragen Sie nach.“ und „Kommt Ihnen etwas komisch vor? Dann fragen Sie jemanden …“. Das steht groß in Grün. Der feste Rat `scam.fixed` kommt nur bei „Vorsicht“ und „Unklar“ (`isSuspicious`, NoteScreen:201, Models `spokenParts`, `shareText`). Wem nichts komisch vorkommt, dem hilft der Satz nicht; genau diese Person wird betrogen.
- Ohne KI (kein Netz, keine Zustimmung, Gratis-Fragen verbraucht) und ohne Fund kommt nur die Fehlermeldung oder die Bezahlseite, ebenfalls ohne diesen Rat. Das trifft nach der Messung etwa jede vierte Betrugsnachricht.
- Häufigkeit: selten mit KI, regelmäßig ohne KI. Folge: Geldverlust.
- **Lösung:** ein kurzer fester Satz bei jedem Ergebnis und bei jeder Meldung ohne Antwort auf „Betrug?“: „Geht es um Geld, Codes oder einen Link? Nichts zahlen, nichts antippen, erst selbst nachfragen.“ Ersetzt dort `net.todo.ask`, kommt nicht dazu. Grün durch eine neutrale Farbe ersetzen.
- **Test:** `spokenParts` und `shareText` bei `likely_harmless` enthalten den Satz; Ablauf ohne Verbindung mit unverdächtigem Text zeigt ihn.

**M2, mittel: Geläufige Notfall- und Krisensätze werden nicht erkannt.**
- Eigene Sätze: Notfall 21 von 27 erkannt, Krise 11 von 21; zweite Runde Notfall 7 von 15, Krise 8 von 16.
- Ohne Tippfehler verfehlt: „Meine Frau ist zusammengebrochen“, „Mein Mann hat starke Herzschmerzen“, „Ich blute sehr stark am Bein“, „Jemand bricht gerade bei mir ein“, „My wife collapsed“, „My chest hurts“, „Me duele el pecho“; „Ich habe keine Lust mehr zu leben“, „Es wäre besser, wenn ich tot wäre“, „Ich mag nicht mehr“, „I want to end it all“, „I don't want to be here anymore“, „J'en ai marre de vivre“. Auch Tippfehler („umgekipt“, „umbrigen“, „nicht mer leben“).
- Mit KI fängt sie das meist auf. Ohne Verbindung, ohne Zustimmung oder nach drei Fragen erscheint die Bezahlseite oder eine Fehlermeldung ohne Notruf.
- **Lösung:** Sätze ergänzen; ein Buchstabe Abweichung bei langen Wörtern erlauben; dazu unabhängig von Wörtern: bei jeder Meldung ohne Antwort in „Fragen“ eine kleine Zeile „In Not? 112 anrufen“, und Bezahlseite nach verbrauchten Fragen nicht von selbst öffnen.
- **Test:** obige Sätze; Ablauf nach drei Fragen mit unbekanntem Notfallsatz zeigt die Notruf-Zeile.

**M3, mittel, neu durch Lauf 1: Fehlercodes werden als geheim unkenntlich gemacht.**
- „Mein Drucker zeigt Fehlercode 5100“ wird zu „Fehlercode •••“, ebenso „Fernseher Fehlercode 2050“, „Die Waschmaschine zeigt den Code 1823“, „error code 5100“. Die KI kann nicht antworten, die Frage zählt trotzdem, und die App behauptet, es seien geheime Angaben. Geräte-Hilfe ist Kernnutzen.
- Ursache: `\w*codes?` im ersten Muster von `SecretFilter.labelled`.
- **Lösung:** Fehler-, Error-, QR-, Post-, PLZ-Code und Codes am Gerät ausnehmen; nur Code mit Bank, SMS, Bestätigung, Anmeldung oder „lautet/ist Ihr“ schwärzen.
- **Test:** diese vier Sätze bleiben unverändert, „Ihr Code lautet 482913“ wird geschwärzt.

**Klein**
| Nr. | Befund | Lösung |
|---|---|---|
| k11 | Zusagen der KI bleiben in Gründen, „mehr“ und Titel stehen: „Alles in Ordnung“, „Das ist eine echte Nachricht von DHL“, „Klicken Sie ruhig auf den Link“, „Sie brauchen sich keine Sorgen zu machen“, „Nothing to worry about“ | Muster ergänzen; bei „Nichts Auffälliges“ Titel und Gründe fest aus der App |
| k12 | Fehlalarm: „Mein Sohn hat eine neue Handynummer, er hat sie mir gestern beim Essen aufgeschrieben“ und „Mein Konto ist gesperrt, weil ich die PIN dreimal falsch eingegeben habe“ → „Vorsicht“ | höchstens „Unklar“ |
| k13 | Falscher Krisenkasten bei „Ich bringe mich um den Schlaf“ und einem Film über Selbstmord; Notruf bei „Wie erkenne ich einen Schlaganfall?“ | hinnehmbar; „um den Schlaf“ ausnehmen |
| k14 | „Mein Kennwort heisst Mausi1950“ bleibt lesbar („heißt“ fehlt) | ergänzen |
| k15 | Serbien 112: Quellen uneins, Rettung ist überall 194. Peru 106 (SAMU) stimmt, gilt aber nur für den Rettungsdienst | RS auf 194 oder „örtlicher Notruf“ |
| k16 | Bei „Vorsicht“ sagen fester Satz und erster KI-Rat oft dasselbe („nichts antippen“ / „Nicht auf den Link tippen“) | ersten Rat weglassen, wenn er den festen Satz wiederholt |

### Punkte aus der ersten Prüfung
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 | teilweise | strengeres Urteil gewinnt, KI-Zusage in der Antwort wird ersetzt; Rest M1, k11 |
| N2 | teilweise | Notruf vor Zustimmung, Netz, Zähler (gelesen); Rest M2. „Ich sterbe vor Lachen/Hunger“, „Handy ist tot“ kein Fehlalarm |
| N3 | offen | Fassung 3 vor dem Hochladen veröffentlichen, sagt auch der Bauer |
| N4 | bestanden (gelesen) | `demoResult` entfernt, ehrliche Meldung |
| N5, k4 | bestanden | alle drei früheren Sätze und fünf weitere Folgen vollständig; Anhängen gelesen |
| N6 | teilweise | bei „Vorsicht“/„Unklar“ fest da; Rest M1 |
| N7 | bestanden | Rat zu Fachleuten und Unsicherheit in `spokenParts` |
| N8 | bestanden für erkannte Sätze | bleibt auch bei KI „none“; Rest M2 |
| N9 | bestanden mit M3 | PIN, TAN, IBAN, Konto geschwärzt; Telefonnummer, Betrag, Rechnungsnummer bleiben |
| N10 | bestanden | 29 von 30 Alltagsfragen bleiben Fragen, Betrugsfragen werden geprüft (gelesen) |
| k1–k3, k5–k10 | bestanden (k3 teilweise, siehe M2; k7 Anschrift und E-Mail weiter Platzhalter) | gelesen, k9 im Rezept |

Drei geänderte Test-Erwartungen: alle richtig, keine abgeschwächt (Notruf ohne Land, Vorlese-Folge, Frage mit „caution“ wird Prüfung). `testNetFindsEveryKnownScam` prüft nur Nachrichten, an denen das Netz nachgebessert wurde; er belegt keine Erkennung neuer.
Nachgerechnet: Proxy 107 von 107, `check_strings.py` „Übersetzungen OK“. Notrufnummern im Netz nachgesehen: Peru, Uruguay, Ecuador, Albanien passen, Serbien k15.
Warnungen hintereinander: höchstens ein Notfall- und ein Krisenkasten, beim Betrugs-Check ein fester Satz; nicht zu viel, außer k16.

**Verlorene Funktionen:** keine.

**Nicht prüfbar:** Ob die App mit Xcode baut (Lauf 52198005003 wartete noch auf einen Mac; Übersetzungen und Proxy darin grün); in den Ansichten beim Lesen keinen Typfehler gefunden. Ablauf-Tests, Texterkennung auf Fotos, Güte der KI, echte Sprechpausen. Wartet auf Fotos: Lauf 52198005014.

## 28.12., Funktion nach Lauf 2

Stand `2a29e29334b2acc959cf52be761e40bfd3c2fa3e` gegen `79e3723d5`. **Urteil: nicht bestanden**, wegen eines mittleren Punkts (M1, nur noch ein Satz). M2, M3 sind mit kleinen Resten erledigt. N3 (jetzt Fassung 4) bleibt Pflicht vor dem Hochladen.
Nachgerechnet mit Swift für Linux wie nach Lauf 1; Ablauf in `Asker` und Ansichten nur gelesen.

### Betrugs-Netz, erste Messung
Alle Nachrichten vor dem Blick auf Muster und Tests geschrieben, Maschen teils bekannt, Wortlaute neu. App und Rezept gleich.
| | Betrug | erkannt | übersehen | harmlos | Fehlalarm |
|---|---|---|---|---|---|
| Deutsch | 16 | 11 | 5 | 22 | 0 |
| Englisch | 14 | 10 | 4 | 15 | 0 |
| FR / ES / IT | 5 / 5 / 5 | 4 / 3 / 5 | 1 / 2 / 0 | 4 / 4 / 4 | 0 / 0 / 1 |
| PT / NL / PL | 5 / 5 / 5 | 4 / 4 / 5 | 1 / 1 / 0 | 4 / 4 / 4 | 0 |
| zusammen | 60 | **46 (77 %)** | **14 (23 %)** | 61 | **1 (2 %)** |

Lauf 1 lag bei 73 %. Die vom Bauer genannte Quote (jede sechste bis achte rutscht durch) ist etwas zu günstig: hier fast jede vierte. Übersehen u. a.: Bankkarte einem Boten mitgeben, „mein Lohn ist eingefroren, kannst du mir mit 2.500 Euro aushelfen“, neues Mietkonto, „Microsoft wants me to type a website into my computer“, „bail money“, Strom wird heute abgestellt (ES, PT), Online-Banking neu freischalten.

### M1, mittel, teilweise behoben: Was sieht der Mensch, wenn nichts gefunden wird?
Vorgelesen und geteilt (gerechnet): „Kein klares Zeichen gefunden. Es kann trotzdem Betrug sein.“ · „Klarilo hat keine Warnzeichen erkannt“ · „Nichts zahlen und nichts antippen, bis Sie selbst nachgefragt haben.“ · „Klarilo hat keine bekannten Merkmale von Betrug gefunden. Neue Maschen erkennt es nicht immer.“
- **Entwarnung:** nein. Grau statt Grün, keine Worte der KI außer ihrer Unsicherheit. **Grenze der Prüfung:** steht da.
- **Rat:** „nichts zahlen“ steht da, ebenso unter jeder Meldung ohne Ergebnis und auf der Bezahlseite. **Es fehlen „keine Daten weitergeben“ und „über eine Nummer anrufen, die Sie schon kennen“.** „Selbst nachgefragt“ kann auch heißen: die Nummer in der Nachricht anrufen. Der Rat zur Bank (`net.todo.bank`) steht nur bei Verdacht ohne KI. Vier der 14 übersehenen Nachrichten verlangen kein Zahlen und kein Antippen, sondern Karte, Freischaltung oder Zugriff (Bote, Online-Banking, Microsoft EN, Microsoft NL).
- Häufigkeit: jede übersehene Nachricht ohne KI, mit KI selten. Folge: Karte, PIN oder Zugriff weggegeben.
- **Lösung:** den einen festen Satz ersetzen, nicht verlängern um einen zweiten: „Nichts zahlen, nichts antippen, keine Daten oder Karten herausgeben. Fragen Sie erst nach, unter einer Nummer, die Sie schon kennen.“ In allen acht Sprachen; im Rezept den gleichen Wortlaut nennen.
- **Test:** `scam.fixed` enthält je Sprache Daten und bekannte Nummer; steht bei allen drei Urteilen und bei `unanswered == .scam`.
- Danach ist eine übersehene Nachricht nur noch klein.

### M2: bestanden, Rest klein
- Eigene neue Sätze: Notfall 9 von 24, Krise 10 von 20 erkannt (seine erste Messung: 22 von 24 und 11 von 15). Verfehlt u. a. „liegt bewegungslos im Flur“, „hat blaue Lippen und röchelt“, „ich kriege kaum noch Atem“, „She had a seizure“, „Ich bin nur noch eine Last für alle“, „Wozu soll ich noch leben“, „ich wil sterben“. Alle früheren Sätze werden erkannt, das sagt über neue wenig.
- **Ohne Suchen erreichbar:** ja, wenn keine Antwort kommt: „In Not? 112 anrufen“ unter jeder Meldung und oben auf der Bezahlseite nach einer Frage (gelesen). Damit ist die Wortliste nicht mehr das einzige Netz.
- **k17, klein:** Bei nicht erkannten Sätzen fehlt die Zeile auf der Zustimmungs-Seite (liegt bei der ersten Frage über allem), beim Warten bis 75 Sekunden und auf einer Antwort, in der auch die KI nichts merkt. Für eine nicht erkannte Krise steht nur 112 da, kein Krisentelefon. Lösung: `NeedLine` auch auf Zustimmung und Warteseite.
- **k18, klein, neu:** Die breiteren Muster schlagen bei Alltagssätzen an: Krise bei „Es hat keinen Sinn mehr, den Fernseher zu reparieren“, „Ich halte das Warten nicht mehr aus“, „I want to end things with my phone company“; Notruf bei „Wann bricht der Winter ein?“, „Mein Enkel liegt am Boden vor Lachen“, „My heart aches for my late husband“. (Diese Sätze schrieb ich nach Ansicht der Muster.) Von 16 vorher geschriebenen harmlosen Sätzen: 0 falsch. Kein Schaden, aber der Kasten bleibt auf der Antwort stehen. Lösung: „keinen Sinn mehr“ und „halte … nicht mehr aus“ nur mit Leben oder am Satzende ohne Gegenstand; „bricht … ein“ nur mit Person oder „bei mir“.

### M3 und k11 bis k16
| Punkt | Ergebnis | Beleg |
|---|---|---|
| M3 | behoben | „Fehlercode 5100“, „Fehlercode 2050“, „Code 1823“, „error code 5100“, Türcode bleiben; PIN, TAN, Geheimzahl, IBAN, „Ihr Code lautet“ in allen acht Sprachen geschwärzt |
| k11 | behoben bis auf „Das ist in Ordnung“ bei „Unklar“/„Vorsicht“, wo die KI es kaum sagt | ohne Fund spricht nur die App |
| k12 | behoben | neue Nummer des Sohnes kein Fund, PIN dreimal falsch „Unklar“ |
| k13, k14, k15, k16 | behoben | gerechnet bzw. gelesen; doppelte Ratschläge entfallen, „Rufen Sie DHL an“ bleibt |
| k19, klein, neu | Einmalcodes in üblicher SMS-Form bleiben jetzt lesbar: „482913 ist Ihr Bestätigungscode“, „G-482913 is your Google verification code“, „Ich habe den Code 482913 per SMS bekommen“, „Der Code ist 482913“. „Code … bekommen“ wurde nach Lauf 1 noch geschwärzt | Ziffern vor „ist Ihr … code“ und Code + SMS/Bank im selben Satz schwärzen, mit Test |
| k20, klein | Unter „Fragen“ gibt es bei übersehener Betrugsfrage keinen festen Rat: ein KI-Urteil „unklar“ wird verworfen, ohne Antwort steht nur „In Not?“ | „unklar“ ebenfalls als Prüfung zeigen |

**Angepasste alte Tests:** beide berechtigt. `testSafeIsNeverAVerdict` prüft jetzt strenger (kein Satz der KI mehr). Der Rezept-Test zu „sicher“ läuft nun mit „Unklar“, weil bei „harmlos“ alles wegfällt; dafür gibt es einen neuen Test. Keine Abschwächung. Die Sammlung enthält jetzt auch meine 131 früheren Nachrichten, sie taugt deshalb nicht als Beleg für Neues.

**Nachgerechnet:** Proxy 109 von 109, `check_strings.py` „Übersetzungen OK“. **Verlorene Funktionen:** keine.

### GitHub-Läufe (28.12., 01:30 UTC)
- **52198005003 (Vorstand 79e3723d5, Prüfzweig `afd36a11c`):** Die App baut mit Xcode; 72 Tests gelaufen, **1 rot**; danach als abgebrochen vermerkt. Die Ablauf-Tests (`AskFlowTests`) sind dort ohne Fehler.
- **k21, klein, aber der nächste Lauf wird daran rot:** `testSchemaSampleScamDecodes` (NachgefragtTests, Zeile 68 im Vorstand) erwartet als letztes vorgelesenes Stück „2. Kind unter alter Nummer anrufen“. Seit N7 kommt danach der Rat „Money: please check with someone …“. Das Verhalten ist richtig, die Erwartung veraltet. In `2a29e2933` stehen Test und Code an dieser Stelle unverändert, also bleibt er rot. Lösung: letztes Stück `careful`, vorletztes `todo.1` erwarten.
- **52200707005 (dieser Stand):** App-Bau wartet noch auf einen Mac, Übersetzungen und Proxy grün. Ob dieser Stand baut, ist offen; beim Lesen kein Typfehler gefunden. Fotolauf 52200718080 wartet ebenfalls.

**Nicht prüfbar:** Güte der KI, echte Sprechpausen, neue Zeilen auf Bezahlseite und „Betrug?“ in größter Schrift (wartet auf Fotos).

## 28.12., Nachbesserung Lauf 3

Stand `8bb8a9588845e98fea73d1c6800229f8c8ba1abd` gegen `2a29e29334b2acc959cf52be761e40bfd3c2fa3e`. **Urteil: bestanden unter Vorbehalt des Xcode-Laufs**, keine schweren oder mittleren Mängel mehr offen. Offen bleibt N3: Rezept Fassung 5 vor dem Hochladen veröffentlichen.
Sätze, Schwärzung und Vorlese-Folge mit Swift für Linux gerechnet; Sitz in den Ansichten nur gelesen.

### M1: behoben
- **Sinn je Sprache gelesen** (kein Muttersprachler): In DE, EN, FR, ES, IT, PT, NL und PL steht alles: nichts zahlen, nichts antippen, keine Daten, Codes, Karten, selbst anrufen, bekannte Nummer, nicht die aus der Nachricht. Keine Fassung sagt etwas Falsches oder Gegenteiliges.
- **Stellen:** jedes Ergebnis (alle drei Urteile), Vorlesen und Teilen; Meldung ohne Ergebnis; Bezahlseite nach einer Frage; „Fragen“ ohne Antwort mit der Einleitung „Geht es um eine Nachricht, einen Anruf oder Besuch, der Ihnen komisch vorkommt?“. Damit sind vom Netz übersehene Nachrichten nur noch klein.
- **k22, klein, Sprache:** PT „Ligue você“ klingt in Portugal schroff, besser „Telefone pessoalmente para um número que já conhece“; „Ligue %@“ besser „Ligue para o %@“. IT „Chiami lei:“ lässt sich als „rufen Sie sie an“ lesen, besser „Chiami di persona un numero che conosce già“. PL „Zadzwoń“ (du) neben „Państwo“ (Sie), besser „Proszę zadzwonić“. ES „usted mismo“ ist nur männlich, besser „Llame por su cuenta“. EN „Call them“ ohne Bezug, besser „Make the call yourself“.

### k17: behoben
- Die Zeilen nehmen `EmergencyNumber.current` und `CrisisLine.current`, also dieselben Listen wie die großen Kästen; keine zweite Nummernliste. Ohne Nummer: „örtlicher Notruf“ und das Verzeichnis. Italien mit „9 bis 24“.
- Sie stehen auf Zustimmung, Warteseite, Antwort, Meldung und Bezahlseite nach einer Frage; nicht doppelt, wenn der große Kasten da ist.
- **Notruf auf dem Prüf-Ergebnis erst am Seitenende: klein.** Wer eine Nachricht prüft, ist selten selbst in Lebensgefahr, Urteil und fester Rat müssen dort zuerst stehen, und eine erkannte Krise steht weiter oben groß. Bei gewöhnlichen Fragen steht die Zeile fest unten im Bild.

### k18 bis k21
| Punkt | Ergebnis | Beleg |
|---|---|---|
| k18 | behoben | alle sechs Sätze ohne Alarm, auch „Ich halte es nicht mehr aus vor Hitze“; „Ich halte das nicht mehr aus“, „Das Leben hat keinen Sinn“, „Bei mir bricht gerade jemand ein“ schlagen weiter an |
| k19 | behoben | alle vier SMS-Formen geschwärzt; Fehler-, Tür- und Torcode bleiben. Rest ohne Gewicht: „Google Pixel Fehler Code 5100“ wird geschwärzt |
| k20 | behoben, siehe k23 | „unklar“ der KI wird zur Prüfung, ohne Antwort steht der feste Rat |
| k21 | behoben (gelesen) | erwartet `careful` als letztes, `todo.1` als vorletztes Stück |

**k23, klein: Wird aus harmlosen Fragen zu oft eine Prüfung?** Nein, aber etwas öfter. Von 50 eigenen Alltagsfragen, bewusst viele zu Geld, Konto und Geräten und nach Ansicht der Regeln geschrieben, wurden 5 durch das feste Netz zur Prüfung: „Wie kann ich mein Online-Banking neu freischalten?“, „Meine Miete geht auf ein neues Konto, wie ändere ich den Dauerauftrag?“, „My rent goes to a new account …“, „Muss ich die Kaution bei der Polizei hinterlegen?“, „Ich möchte meiner Tochter 300 Euro leihen …“. Vier davon tragen die neuen Merkmale `renew`, `newAccount`, `bail`. Folge: „Unklar, bitte erst nachfragen“ statt einer Anleitung, eine Gratis-Frage ist weg; kein Schaden.
- **Lösung:** bei `renew`, `newAccount`, `bail` und `lend` die Ausnahme `{HOWTO}` („Wie kann ich …“, „wie ändere ich …“, „How do I …“) wie bei den anderen Merkmalen. **Test:** diese Sätze in `plainQuestions`.
- Wie oft die KI selbst „unklar“ sagt, lässt sich hier nicht messen. Die Anweisung verlangt es nur, wenn eine Nachricht, ein Anruf, ein Brief oder eine Webseite gezeigt oder beschrieben wird. Nach der Veröffentlichung an echten Behördenbriefen nachsehen.

**Angepasster Rezept-Test:** berechtigt. „Unklar“ in einer Frage soll jetzt Prüfung werden; „harmlos bleibt Frage“ wird weiter geprüft, dazu kam eine Prüfung für „unklar“. Nicht abgeschwächt.
**Nachgerechnet:** Proxy 109 von 109, `check_strings.py` „Übersetzungen OK“. **Verlorene Funktionen:** keine.
**Nicht prüfbar:** Lauf 52203587150 (Prüfzweig `ecfe2379f`, gegenüber dem App-Stand nur Ablaufdateien und Liste der Apps geändert) wartete um 01:49 UTC noch auf einen Mac; Übersetzungen und Proxy darin grün. Ob dieser Stand baut und `NachgefragtTests` grün ist, ist offen; beim Lesen der geänderten Ansichten kein Typfehler gefunden. Platz der neuen Zeilen auf Zustimmung, Antwort-Fuß und Bezahlseite, besonders in größter Schrift: wartet auf Fotos.
