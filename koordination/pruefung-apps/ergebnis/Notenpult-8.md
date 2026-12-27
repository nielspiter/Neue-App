# Notenpult (NotaVolta) – Ergebnis Runde 8
Zweig `claude/instrument-leitbild`, Programmstand **01e8b58aa** (Start 0b2cc0a80), Fotosatz als eigener Commit darüber: **d4ab13880**. Kern, `scripts/` und Texte nicht geändert.
**Läufe (1 Runde):** CI 52113396583 grün, **200 Tests, 0 Fehler** (vorher 188). Fotos 52113560252 grün, ein Mac, 169 von 169 Bildern, keines leer gemeldet. Prüf-Zweig `claude/pruef-notenpult8`; er weicht nur in vier Bau- und Fotodateien ab. „Kern-Tests“ übersprungen (Kern unverändert).
**AUFLAGE (unverändert):** KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen, vorher etwa 20 echte Blätter.

| Punkt | Stand | Beleg |
|---|---|---|
| N1 Absturz beim Verbinden | behoben | Ursache: „Takte unbekannt“ wurde als leere Liste gespeichert und beim nächsten Verbinden ungeprüft gelesen. Jetzt wird nur geprüft gelesen, unbekannt bleibt unbekannt. `testSplitMarkedAndJoinedTwice`, `testMovedMarkedAndJoinedTwice`, `testMissingBarStaysUnknownAndNeverCrashes` |
| N1 Neuladen, Rückgängig | behoben | `testStoredEmptyListsStayReadable`, `testAnyOrderOfChangesKeepsTheBarsTogether`. Einen Rückgängig-Knopf hat die App nicht; geprüft ist Teilen und wieder Verbinden |
| N1 Überlappung | behoben für direktes Verbinden, siehe Offen K1 | kleinster Anfang bis größtes Ende; `testOverlappingSectionsKeepTheirBars` |
| N2 leere Fläche beim Rechnen | umgesetzt, Ansicht nicht im Bild | Bis das Blatt fertig ist, steht das Foto mit Satz und „Takte markieren“ da, bei „Ganz durchspielen“ zuerst ein Ladezeichen. Getestet ist die Auswahl, nicht die Ansicht; der Fotolauf rechnet das Blatt vorher fertig |
| N2 fehlende Bilddatei | behoben | Vorhandene Seiten behalten ihre Nummer; `testRemainingPagesAreShown`, `testNewPageTakesThePlaceOfTheMissingOne`, `testUnsavedPageTakesItsAreasAlong` |
| Gleichartig: Änderung, während das Blatt gerichtet wird | behoben | `testStraightenedAreasKnowTheirBars` |
| Gleichartig: Aufnahmen verschwundener Abschnitte | behoben | wandern zum Abschnitt mit ihren Takten; `testTakesFollowTheirBars` |

**Scheitern die Tests ohne die Änderung?** Nicht mit den neuen Tests am alten Stand gelaufen (kein Swift hier, kein zweiter Lauf dafür). Belegt ist es für N1 auf zwei anderen Wegen: Python-Nachbau der alten Regel bricht beim zweiten Verbinden ab, die Nachprüfung hat mit dem echten alten Quelltext denselben Absturz ausgelöst. Die N2-Tests rufen neue Funktionen auf und lassen sich am alten Stand gar nicht bauen.

**Fotos angesehen:** alle 169 in der Übersicht, einzeln groß 12, 31d, 31e, p22c. Ein Satz aus einem Stand, die Mischung aus Lauf 7 ist weg. Gegen den alten vollen Satz (87965d40f) weichen nur 20 Bilder mehr als 0,1 % ab: die sechs Bilder „Noten nicht erkannt“ (seit Lauf 7 gerades Blatt statt schiefem Foto), 12 um wenige Punkte verschoben, sonst Datum, Uhrzeit und Bewegung der Note. Die acht Bilder, die Lauf 7 neu gemacht hatte, sind unverändert.
**Aufgefallen:** 31d, p22c: die unterste Notenzeile ist am Rand der rollbaren Fläche angeschnitten, wie in Lauf 7.

**Offen (kleine Punkte aus der Nachprüfung Lauf 8, gleicher Programmstand, hier nicht bearbeitet)**
- K1 Umschließt ein Abschnitt den nächsten, kürzt das Sichern ihn vor dem Verbinden; Takte gehen verloren. Der Test oben geht nicht diesen Weg.
- K2 Hat nur der zweite Abschnitt einen Ausschnitt, geht der beim Verbinden verloren.
- K3 „Früher gegen heute“ kann nach dem Verbinden verschiedene Takte vergleichen (Folge der mitwandernden Aufnahmen).
- K4 Beim Aufräumen einer fehlenden Seite kann ihr Originalfoto liegen bleiben.

**Nur am iPhone prüfbar:** Dauer bis zum fertigen Blatt, Wechsel vom Foto zum Blatt, Drehen, Rollen mit den Fingern, Ton und Bluetooth, echte Notenfotos, VoiceOver.
