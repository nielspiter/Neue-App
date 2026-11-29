# Soll-Konzept (Vorab-Fassung, Bauvorgabe): Fangbuch

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Fangbuch“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 24. Gruppe der Messlatte: B6.

**Was diese Datei ist:** die Vorgabe, nach der der App-Strang baut. Sobald der Code im Zweig liegt, wird sie nach
`Apps/Fangbuch/SOLL.md` übernommen und dort bewertet. Stand ist deshalb überall „offen (noch nicht bewertet)“.

**Datenlage:** gut belegt, auch mit deutschen Store-Seiten (Fishbuddy, Angel App, HookBook). Lücken: FishVerify
(das US-Vorbild „Erkennung plus Fangregeln“) und weitere Angel-Apps nur als Suchtreffer; Reddit fehlt. Die Regeln
der 16 Bundesländer selbst sind im Bericht nicht enthalten.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Fangbuch.md` (14 Apps, 17 Funktionen). Das Soll deckt 9 von 10
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Platzhirsch ALLE ANGELN (8.688 Bewertungen DE) ist eine Gemeinschaft; Statistik nur
  nach öffentlichem Teilen. Gute private Fangbücher: LogIT, AngelStratege (10 bis 18 € im Jahr). Foto-Erkenner
  fallen durch (Picture Fish DE geschrieben 2,2). Foto plus deutsche Schonmaße plus Fangbuch hat niemand.
- **Ins Soll aufnehmen:** Wetter und Luftdruck zum Fang automatisch; eigene Vereinsregel eintragbar (Vorbild
  Fangzeit); Köder und Montage als freie Felder; nie um Bewertung bitten, während jemand einträgt.
- **Preis:** höchstens rund 20 € im Jahr, dazu Einmal-Kauf (Entscheidung Niels).
- **Vorsprung laut Soll:** Ampel am Wasser (V1), Verwechslungshinweis (P3), Liste für den Verein (V4), privat (V2).
- **Weglassen:** Gemeinschaft, Karte fremder Stellen, Ranglisten, KI-Ratgeber, Knoten-Lexikon, Händler-Links.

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
| P1 | Schonmaß und Schonzeit je Bundesland aus einer festen, geprüften Tabelle in der App, mit Quelle und Datum der letzten Prüfung | Ergebnis-Foto: Maß, Schonzeit, Bundesland, Quelle, „Stand: …“; die Zahl kommt nachweislich aus der Tabelle, nicht aus der KI-Antwort (Test im Code) | offen (noch nicht bewertet) |
| P2 | Hinweis an jeder Regel: „Vereins- und Gewässerregeln können strenger sein. Bitte selbst prüfen.“ | Satz steht direkt an der Ampel, nicht nur im Profil | offen (noch nicht bewertet) |
| P3 | Art-Erkennung mit Verwechslungshinweis und der Möglichkeit, die Art selbst zu berichtigen | Testfotos Döbel/Aland und Rotauge/Rotfeder: Ergebnis nennt die ähnliche Art und das Unterscheidungsmerkmal; Art von Hand wählbar, Regel passt sich sofort an | offen (noch nicht bewertet) |
| P4 | Fangeintrag in wenigen Tipps, auch ohne Netz | Flugmodus: Eintrag von Hand mit Art, Länge, Datum, Gewässer speichern; Regel-Tabelle funktioniert ohne Netz; Foto-Erkennung wird nachgeholt | offen (noch nicht bewertet) |
| P5 | Jahresstatistik: Arten, Größen, Angeltage, Rekorde | Foto Statistik; Zahlen stimmen mit den Einträgen überein | offen (noch nicht bewertet) |
| P6 | Eigenes Gewässer frei anlegen (kein Wählen aus Vorgaben) | Rundgang: Gewässer mit eigenem Namen anlegen und wiederverwenden | offen (noch nicht bewertet) |
| P7 | Fangbuch führen ist ohne Abo möglich; erste Foto-Auswertung gratis, danach täglich eine frei | Rundgang ohne Kauf: Eintrag von Hand unbegrenzt, Foto bis zum Ergebnis | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Sofort-Ampel am Wasser: „maßig und keine Schonzeit“, „zurücksetzen“ oder „knapp, bitte nachmessen“, mit Grund | Ergebnis-Foto: eine klare Zeile oben, darunter Maß, Schonzeit, Stand; die Ampel rechnet das Gerät | offen (noch nicht bewertet) |
| V2 | Privat: kein Konto, keine Gemeinschaft, kein Tracking; Fangstellen verlassen das iPhone nicht | Kein Anmelde-Bildschirm; Store-Angabe „keine Daten erfasst“ soweit zutreffend; Ortsangaben des Fotos werden vor dem Senden entfernt (Test) | offen (noch nicht bewertet) |
| V3 | Ehrliche Länge: Messen mit Bezugsgegenstand, Ergebnis als Bereich; Länge von Hand eintragbar und dann maßgeblich | Ergebnis-Foto: „etwa 41 bis 46 cm“; ohne Bezugsgegenstand keine Länge, sondern die Bitte um Maßband | offen (noch nicht bewertet) |
| V4 | Export als Fangstatistik für Verein oder Fangkarte (PDF oder Tabelle), frei auch ohne Abo | Rundgang ohne Kauf: Jahresliste über den Teilen-Knopf | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Veraltete oder von der KI geratene Regeln; ein falsches Schonmaß kann ein Bußgeld kosten | Keine Regelzahl ohne Stand-Datum; für nicht geprüfte Bundesländer oder Arten steht „nicht geprüft, bitte bei der Behörde nachsehen“ statt einer Zahl | offen (noch nicht bewertet) |
| F2 | Grüne Ampel aus einer geschätzten Länge nahe am Schonmaß | Testfall: Bereich überschneidet das Schonmaß: Ampel zeigt „knapp, bitte nachmessen“, nie Grün | offen (noch nicht bewertet) |
| F3 | Grüne Ampel bei unsicherer Art | Erkennung „unsicher“ oder Verwechslungsart mit anderer Regel: keine grüne Ampel, sondern die strengere Regel und die Bitte, die Art zu bestätigen | offen (noch nicht bewertet) |
| F4 | Soziales Netz nachbauen | Kein Feed, keine Profile, kein Teilen von Fangstellen an andere Nutzer | offen (noch nicht bewertet) |
| F5 | Tracking und Standort-Weitergabe | Kein Werbe- oder Analyse-Dienst; Standort nur auf dem Gerät und abschaltbar | offen (noch nicht bewertet) |
| F6 | Jahresabbuchung, die wie ein Monatspreis aussieht; Wochenabo | Bezahlseite (siehe Abschnitt 7) | offen (noch nicht bewertet) |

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

Noch keine. Wird vergeben, sobald die App gebaut ist und geprüft werden kann.

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
