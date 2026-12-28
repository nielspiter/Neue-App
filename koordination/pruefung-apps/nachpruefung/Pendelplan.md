# Nachprüfung Pendelplan (Alternio) · Zweig claude/eltern-leitbild

## 28.12.2026 · Funktion nach Umbau

Nachprüfer: frischer Unter-Agent, hat nichts gebaut. Geprüft wurde nur die Funktion, keine Design-Noten.

| Stand | Commit | Beleg |
|---|---|---|
| vor dem Umbau | 2e50dc8d8 | CI-Lauf 50327500825 (18.12.) grün |
| geprüft | 1131d7494 | **kein Prüflauf zu diesem Stand** (alles seit 24.12. mit [skip ci]) |

Pfade ohne Zusatz: `Apps/Pendelplan/Sources`, Kern: `Packages/PhotoCore/Sources/PhotoCore`.
Nachgerechnet mit den echten Dateien Plan, CivilDay, Holidays, Expenses und CalendarExport unter Linux-Swift, die Muster zusätzlich unabhängig in Python. Ansichten, PDF und Mitteilungen sind nur am Quelltext geprüft.

**Urteil: nicht bestanden.** Kein schwerer Mangel, fünf mittlere. Die Rechnung selbst (Plan, Nächte, Ferien, Saldo) ist richtig.

### 1. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Sechs Vorlagen, ganze Jahre 2027 und 2028 | bestanden | 14 Jahresläufe (Wochenende einmal bis So, einmal bis Mo), jede Nacht wie die Gegenrechnung, 0 Abweichungen. Beginn Fr 1.1.2027, ich zuerst: 7/7, 2-2-3, 2-2-5-5 und 3-4-4-3 je 183:182; jedes 2. Wochenende bis So 312:53, bis Mo 286:79 |
| Jahreswechsel, Schaltjahr | bestanden | Muster läuft durch, 2028 hat 366 Nächte, Monate ergeben zusammen das Jahr |
| Zeitumstellung | bestanden | gerechnet wird auf Kalendertagen (Model/CivilDay.swift); Test `testDaylightSavingKeepsLocalTime` |
| Ferien vor Wochenrhythmus, Tausch vor Ferien | bestanden | Model/Plan.swift, `caretaker(on:)`; alle 16 Länder Tag für Tag nachgerechnet, keine Überschneidung der hinterlegten Ferien |
| Gesetzliche Feiertage je Bundesland | bestanden | aus Fachwissen verglichen, nicht gegen eine amtliche Liste; nur örtliche Feiertage fehlen bewusst |
| Schulferien | bestanden, teilweise belegt | Bayern, Berlin, NRW: Herbst und Weihnachten 2027, Ostern 2028, Sommer 2027 und 2028 stimmen mit dem Suchauszug der KMK-Ferienkalender überein (`FER2027_28.pdf` auf kmk.org). Die Seite selbst war gesperrt, die übrigen 13 Länder sind nicht amtlich verglichen |
| Andere Länder | bestanden | nur Deutschland hinterlegt, die App sagt das; eigene Ferien eintragbar |
| Saldo, Löschen, Ändern | bestanden | 63.000 Fälle: beide Anteile ergeben immer den Betrag; 1 Cent Widerspruch in der Anzeige, siehe K1 |
| Elternbrief und Kassenbon | bestanden | Unsicheres wird einzeln gefragt, vor dem Knopf wird nichts gespeichert (Views/DocumentReviewView.swift); Ausnahme K2 |
| Kalenderdatei | bestanden | alle Übergaben mit Tag und Uhrzeit wie in der App (14 Jahresläufe) |
| PDF und Text | **nicht bestanden** | N4 |
| Keine Rechtsberatung als Tatsache | bestanden | Bericht neutral; Prüfsumme „zeigt nicht, ob die Einträge stimmen“ |
| Schutz der Kinderdaten | **nicht bestanden** | N5; sonst gut: Dateischutz, App-Sperre, Mitteilung ohne Namen, Übertragung wie im Datenblatt |
| Gratis-Grenzen | bestanden | Plan, Heute, Kinder, Tausch und Kalenderdatei gratis; Bezahlseite vor der Kamera |
| Ohne Netz | bestanden | alles außer Foto läuft auf dem iPhone; Fehlerseite mit „Nochmal“, nur ein Ergebnis zählt |
| Bau ohne KI-Adresse | **nicht bestanden** | N2 |
| 8 Sprachen | bestanden | `scripts/check_strings.py`: OK |
| C617.1 | **nicht bestanden** | N1 |
| Tests abgeschwächt | nein | 34 auf 94 Testnamen. Entfallen sind Prüfungen zu entfernten Anzeigen; angepasste Werte (erster Plantag ist keine Übergabe) sind fachlich richtig |
| „2 abgeschaltete Teile“ laut Liste | vermutlich Fehlalarm | nur gewöhnliche Voreinstellungen gefunden, z. B. `HolidaySplit.enabled = false` (Schalter „Ferien teilen“) |

Verlorene Funktionen gegenüber 2e50dc8d8: keine gefunden. Weggefallen sind nur Anzeigen (Rechenweg-Zeile des Saldos, Zählkarte unter „Ich“).

### 2. Mängel

**N1 (mittel) · Datenschutz-Angabe unvollständig.** `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest Dateidaten (AI/ResultCache.swift:40 und 62–65).
Häufigkeit: betrifft jede Einreichung. Lösung: FileTimestamp mit C617.1 ergänzen. Test: Datei lesen und beide Gründe verlangen.

**N2 (mittel) · Ohne KI-Adresse erscheint ein Beispiel zum eigenen Foto.**
Ablauf: Plus-Nutzer fotografiert einen Brief, es erscheinen fremde Termine (`DemoDocument.json`) neben dem eigenen Bild. Dazu steht „Das Foto wurde … übertragen“ (`review.privacy`), was dann falsch ist. Ein Schild „Beispiel“ steht da und gespeichert wird nichts.
Ursache: AI/AnalysisClient.swift, `isDemo` und `analyzeDetailed`. Häufigkeit: nur in einem Bau ohne Adresse, dann bei jedem Foto.
Lösung: „Zurzeit nicht möglich, es wurde nichts verschickt“, Eingabe von Hand anbieten. Test: ohne Adresse kein Ergebnis und kein Übertragungssatz.

**N3 (mittel) · „Plan ändern“ kann die Vergangenheit überschreiben.**
Ablauf: Plan 7/7 seit 1.1., im Juli auf 2-2-5-5 wechseln, Datum unbeachtet lassen, speichern. Das alte Beginndatum ist vorausgefüllt (Views/PlanWizard.swift, `init(plan:)`), gleicher Beginn gilt als Berichtigung (Model/Plan.swift, `PastPlan.archive`), der alte Plan ist weg. Nachgerechnet: 52 Nächte von Januar bis Juni wechseln den Elternteil, der März springt von 17:14 auf 16:15.
Der Hinweis `wizard.start.old` erscheint nur, wenn man das Datum schon verschoben hat. Die Hilfeseite erklärt es, die App an dieser Stelle nicht.
Häufigkeit: bei jedem Rhythmuswechsel möglich. Bericht und Anteile ändern sich ohne Warnung.
Lösung: bei geändertem Rhythmus und altem Datum fragen „Ab heute“ oder „Von Anfang an berichtigen“. Test: Rhythmus ändern, Datum lassen, dann muss die Frage kommen und „Ab heute“ den alten Plan behalten.
Dazu klein: „Bis zum X gilt dein bisheriger Plan“ nennt den ersten Tag des neuen Plans; der alte endet am Vortag.

**N4 (mittel) · Private Notizen gehen mit dem Bericht hinaus.**
Ablauf: Am Übergabetag eine Notiz schreiben; darunter steht „Nur für deine Übersicht“ (`note.footer`). Der Bericht nimmt Ausgang und Freitext mit (Export/CareReport.swift, `handoverLines`), Notizen zum Tausch ebenso (`agreementLines`). Die Bereiche sind ab Werk an, und die Vorschau zeigt die Übergaben ohne Notizen (Views/ReportScreen.swift, `handoverPreview`).
Häufigkeit: bei jedem Bericht mit Notizen im Zeitraum; Empfänger ist oft der andere Elternteil oder eine Behörde.
Lösung: eigener Schalter „Notizen mitgeben“, ab Werk aus, und Notizen in der Vorschau; Satz unter dem Feld anpassen. Test: Bericht ohne Schalter enthält keinen Notiztext.

**N5 (mittel) · Gelesene Briefe landen in der Geräte-Sicherung.**
Die Datenschutzseite sagt „nicht in iCloud, nicht in der Geräte-Sicherung“, auch für Termine und Ausgaben. Das Ergebnis jeder Foto-Auswertung (Termine, Händler, Betrag, Kindername vom Beleg) liegt aber zusätzlich in `PhotoCoreResults` (AI/ResultCache.swift, `store`), ohne Ausschluss von der Sicherung und ohne den strengen Dateischutz der App-Daten. Nach 14 Tagen wird es nicht mehr benutzt, aber nicht gelöscht (erst ab 80 Einträgen oder mit „Alle Daten löschen“).
Häufigkeit: jede Foto-Auswertung. Lösung (Kern): Ordner ausschließen, vollen Dateischutz setzen, Abgelaufenes löschen. Test: Ordner trägt den Ausschluss, ein 15 Tage alter Eintrag ist weg. Betrifft vermutlich alle Foto-Apps mit diesem Kern.

### 3. Kleine Mängel
- **K1 (häufig):** 1 Cent Widerspruch. 9,99 € von mir bezahlt, 50 %: Eingabe zeigt für den anderen 4,99 €, der Saldo 5,00 € (Views/ExpensesScreen.swift, `expense.split.amounts`; Model/Expenses.swift, `balanceCents`). Bei 50 % jeder ungerade Betrag. Lösung: Eingabe rechnet wie der Saldo. Test: 999 Cent, beide Stellen gleich.
- **K2:** Beleg ohne lesbares Datum bekommt still das heutige (Model/DocumentScan.swift, `proposedExpense`). Lösung: Hinweis „Datum prüfen“.
- **K3:** Fremde Währung: die Warnung steht nur auf der Karte, in der Eingabe ist der Betrag als eigene Währung vorausgefüllt.
- **K4:** Ferienteilung, Bundesland und eigene Ferien wirken auch rückwirkend. Beispiel NRW, 7/7, Januar bis August 2027: 124:119 wird 117:126, ohne Hinweis. Lösung: „gilt ab“ oder Hinweis.
- **K5:** Tausch über mehrere Nächte, von denen eine schon beim anderen liegt: zurück kommen trotzdem gleich viele. Beispiel 30.12. bis 2.1.: 3 Nächte wechseln, 4 kommen zurück. Lösung: nur wirklich wechselnde Nächte zählen.
- **K6:** Nach Planänderung oder Tausch bleiben alte Übergaben im Kalender des Empfängers. Lösung: beim Teilen darauf hinweisen.
- **K7:** „Offen: …“ im Bericht zählt nur Ausgaben des Zeitraums und weicht damit vom Saldo der App ab; das steht nicht dabei.
- **K8:** Mehrtägige Ereignisse („schulfrei bis 5.2.“) stehen nur am ersten Tag.
- **K9:** Die App sagt nicht deutlich, dass ein Handywechsel ohne eigene Sicherungsdatei alles verliert.
- **K10:** Der Store-Text nennt noch „Zeitband“ zum Schieben und das Nest als Vorlage; heute ist es eine Häuserreihe, das Nest ein Zusatz.

### 4. Nicht prüfbar
- Übersetzbarkeit und die 94 Tests am Stand 1131d7494: kein Prüflauf vorhanden, keiner gestartet.
- Echte Lesequalität von Briefen und Belegen, Mitteilungen auf dem Sperrbildschirm, Aussehen des PDF.
- KMK-Dateien für 13 Länder (kmk.org im Netz gesperrt).
- Datenschutz- und Hilfeseite haben noch Platzhalter für Name, Anschrift und E-Mail (Sache des Inhabers).
- Wartet auf Fotos: Oberfläche nach dem Umbau.
