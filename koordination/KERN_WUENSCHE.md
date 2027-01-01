# Wünsche an den gemeinsamen Kern (Packages/PhotoCore)

Gesammelt aus Tests und Vergleichen. Umsetzen in einem gemeinsamen Kern-Schritt, nie einzeln in App-Zweigen. Stand 30.12.2026.

1. **Erledigt 30.12. (in allen 48 App-Zweigen, Kern-Tests 178 grün, App-Tests je App laufen).** **Kalender:** `inTextLanguage` (`TextLanguage.swift`), `ReportPDF.swift` und die Zeile „Premium bis“ (`settings.passUntil`) zeigen auf Geräten mit Region Saudi-Arabien islamische Daten. Gregorianisch rechnen, Zeitzone und Wochenbeginn vom Gerät. (Belegt bei VentoMap, TensiNote, Lucevia.)
2. **Erledigt 30.12. (wie 1).** **Fragebogen, größte Schrift, iPhone SE:** Der Preissatz unter den Antworten (`OnboardingFlow.footer`) ist fest und verdrängt bei Bedienungshilfen-Größe die ganze Seite; Antworten sind nicht zu sehen. In diesen Größen ans Ende des Rollbereichs setzen; Pfeil im Zurück-Knopf auf den Kreis begrenzen. (Belegt bei TensiNote.)
3. **Fehlerseite der Auswertung** (`FailureView` in `ScanFlow.swift`): „Neues Foto“ und „Von Hand eintragen“ ruhiger als die Haupttaste.
4. `help.emergency`: neutrale Formulierung ohne Ländernummer im falschen Land.
5. Fortschrittsbalken im Fragebogen, Geräteprüfung (App Attest) für den Vermittlungsserver, Schalter für den Zeitpunkt der Bezahlseite.
6. **Anschriftenblock** als gemeinsamer Baustein (Briefklar, Metriva, Restitu).

Lehre für Tests: Die Rechner bei GitHub stehen auf Region USA (12-Stunden-Uhr). Tests dürfen keine 24-Stunden-Uhr voraussetzen (Weckzeit-Rad bei Tintono, 30.12.: nur der Test war falsch, nicht der Wecker).

Die Punkte 1 und 2 liegen als Änderung an `OnboardingFlow.swift`, `TextLanguage.swift` und `ReportPDF.swift` auf `claude/pruef2-<app>` (Muster: `claude/pruef2-pulsbuch`). Der Sammelzweig hat sie noch nicht.

## 31.12.2026 (aus der Speicher-Prüfung und Runde 12 bis 16)
- `CoreSettingsView`: „Alle Daten löschen" setzt den Einstieg auch dann zurück, wenn das Löschen in der App scheiterte. Gewünscht: Rückgabewert der App abwarten und bei Fehler bleiben (betrifft Briefklar, Wiederwert, Zeilenweise, Habgut, Haarbild).
- `ScanFlow`: „Noch dieses Foto machen" sollte das erste Foto behalten (Fundwert: heutige Seite verliert es).
- `ScanFlow.onFailure`: den eigenen „Erneut versuchen"-Weg nach außen geben (Fangbuch startet dafür den Ablauf neu).

## 1.1.2027 (aus der Fehlersuche)
- Gemeinsamer Empfänger für Erinnerungen bei offener App (heute baut ihn jede App selbst).
- „Alle Daten löschen“: bei Fehlschlag den Fragebogen nicht zurücksetzen (gilt weiter).
- Gemeinsamer CSV-Baustein (Trennzeichen nach Region, Formelschutz) und gemeinsame Meldung, wenn Teilen oder Sichern scheitert.

- **Löschen fehlgeschlagen (1.1.2027):** `CoreSettingsView` (Zeile 75–78) ruft nach `onDeleteAllData()` immer `resetOnboarding()` auf, auch wenn das Löschen in der App gescheitert ist. Dann erscheint der Einstieg, obwohl die Daten noch da sind, und die Meldung geht verloren. Wunsch: `onDeleteAllData` gibt zurück, ob es gelungen ist. Betrifft u. a. Ketoblick, Blattkunde, Bauchgefuehl; selten (nur wenn das Speichern scheitert).
