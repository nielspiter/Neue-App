# Startbahn (Avinota): Ergebnis Runde 5

- Zweig `claude/flugtracker-leitbild` · Commit `124a471b1f992868bc3dc43e29dd14117b14deb5`
- Bau und Tests: Lauf 51281936159 (Endstand, mehrere Anläufe ohne Mac), grün, 50 Tests, 0 Fehler.
  **Eigener Fehler, behoben:** In den beiden Läufen davor (51253405516, 51265299362, je 43 Tests) fehlten sieben alte Tests. Meine Textersetzung hatte sie mitgelöscht; aufgefallen ist es erst beim Zählen für diesen Bericht. Alle sieben sind unverändert zurück und laufen. In Preiswacht und Boerse fehlt nichts (alle Funktionsnamen alt gegen neu verglichen).
- Fotos: 51253554810 (Teil 2, vorletzter Commit; Lauf rot, weil Teil 1 keinen Mac bekam) und 51265469152 (Commit 0e0871eb4, grün; danach nur Tests und Foto-Automatik geändert). `docs/screenshots/` auf `claude/pruef-startbahn`.
- Drei Mac-Runden statt einer: Nach den ersten Fotos blieb die Lücke in der oberen Kapsel, deshalb liegt „Teilen“ jetzt unter den Angaben. Die dritte war für die sieben Tests nötig.
- Nicht auf einem iPhone geprüft.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O4 Flugzeug vor der Schwelle | umgesetzt | `DelayLine`: ab 180 Minuten hinter der Schwelle; Test `testDelayPlaneCrossesTheThresholdWithTheClaim` (179, 180, 221 gegen die echte Rechnung); Foto 4-rechte | – |
| D1 Piste zählt | umgesetzt | ein Strich = eine Stunde, letzte Stunde fünf Minuten; Test `testRunwayCountsTheHours`; Fotos 2-fluege (12), 2-fluege-3-stunden (3), 2-fluege-letzte-stunde (9), dunkel | Abweichung: Die übrigen Striche teilen sich die ganze Breite, das Flugzeug rollt nur innerhalb der Stunde vor. Sonst lägen „Los“ und „Boarding“ übereinander. Übergänge auf keinem Foto |
| Bahn sonst | umgesetzt | Begrüßung, Bezahlseite, Detail ohne Bahn; Logbuch und Flug in der Luft haben eine durchgehende Linie. In „Rechte“ bleibt sie, dort ist ein Strich auch eine Stunde | „in der Luft“ auf keinem Foto |
| D2 Uhrzeiten | umgesetzt | „Los 04:20“, „Boarding 06:10“, „noch 3 h“; Tests `testRunwayMarks`, `testCountdown`; Foto 2-fluege-3-stunden | – |
| D3 Rechte | umgesetzt | „Fordern“ nur, wo die Rechnung einen Betrag ergibt und noch nicht gefordert ist; eine Fußzeile mit „Mehr“ für den vollen Hinweis; Foto 4-rechte | aufgeklappter Hinweis auf keinem Foto. Die ganze Zeile ist die Tippfläche |
| D4 Flugdetail | umgesetzt | Abriss mit Gate, Sitz, Terminal in voller Breite; „Löschen“ in „Ändern“, auch vom Rechte-Fall aus; Foto 2b-detail (erste Runde), 9-detail (zweite Runde) | Löschen im neuen Blatt hat keinen Test. „Teilen“ unter den Angaben ist gebaut, aber **auf keinem Foto**: 2b-detail zeigt in der zweiten Runde den Start |
| D5 Leerbild, Begrüßung | umgesetzt | Fotos 2c-leer, 1-begruessung, 9-leer | Statt „Fertig.“ allein: „Bordkarte scannen, Uhrzeiten ergänzen. Fertig.“, weil Uhrzeiten nicht auf der Bordkarte stehen. Statt „Geld zurückholen“: „Entschädigung prüfen“, denn das macht die App |
| D6 Schrift, Angebot | umgesetzt | Inhalt ab 13 pt; „entspricht 1,67 € im Monat“ gerechnet (Test `testMonthlyAmountIsCalculated`); Fotos 5, 7 | – |
| Vorbereitete Nachbesserung | eingebaut | „EW 9581“ bricht nicht mehr, Foto 9-rechte | – |

## Weißes Foto 6-ich (Lauf 51253554810), gemessen
```
Leeres Bildschirmfoto Startbahn-6-ich (-shotStage 2 -seedDemo YES -startTab me): App läuft, Ansicht bleibt leer
Leeres Foto Startbahn-6-ich: Rechenlast der App (Prozent, Laufzeit):  28.5   0:02.84
1236 Thread_32876   DispatchQueue_1: com.apple.main-thread  (serial)
… 1236 -[UIApplication _run] … 1236 _CFRunLoopRunSpecificWithOptions … 1236 __CFRunLoopRun … 1236 mach_msg2_trap
Sort by top of stack: mach_msg2_trap (in libsystem_kernel.dylib) 2472
Startbahn-6-ich: nach frischem Start gefüllt
```
Schluss: In allen 1236 Proben wartet der Hauptfaden in der Ereignisschleife. In diesem Moment lief keine Endlosschleife der Ansicht und kein wartender Schlüsselbund-Zugriff. Das passt zu einem Aussetzer der Anzeige im Simulator; bewiesen ist die Ursache damit nicht. Gemessen wurde rund 4 Sekunden nach dem Foto.

## Offen
- Foto 2b-detail im Endstand: Lauf 51287245888 wartet seit über einer Stunde auf einen Mac (mehrfach neu angestoßen) und ist beim Schreiben nicht fertig. Das Bild landet von selbst auf `claude/pruef-startbahn`. Die Foto-Automatik wartet dafür jetzt, bis die Beispielflüge da sind.
- Braucht Inhaber: P3, P7, N6. Nur am Gerät: Annullierung kurz vor dem Abflug, Bordkarte scannen, Abheben, VoiceOver.
