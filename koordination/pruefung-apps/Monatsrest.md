# Monatsrest (Quedo) · claude/haushaltsbuch-leitbild · b83bf1db
**Urteil:** Ehrliches Haushaltsbuch von Hand, die Rechnung stimmt; keinerlei Bank-Import, und App-Sperre, Kündigungsfristen und Bezahlseite halten nicht ganz, was sie sagen.

**Bank-Import?** Fehlt vollständig: keine Bankanbindung, kein Einlesen von CSV, CAMT/MT940 oder Kontoauszug als PDF/Foto (kein Datei-Import im Quelltext, `BudgetStore.swift` kann nur CSV schreiben). Bankanbindung ist bewusst ausgeschlossen (SOLL Kopf, VORSTELLUNG Nr. 1) und die App wirbt mit „ohne Bankzugang“. Ein Datei-Import wäre damit vereinbar.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Monatsrest, pro Tag noch | SOLL 1 | geht | Budget.swift MonthSummary, Tests |
| Ausgabe/Einnahme tippen, Rückgängig | SOLL 3 | geht | EntryPadView, RootView undoBar |
| Bon fotografieren | SOLL 3 | halb | Weg echt (RootView ScanFlowView, proxy receipt.ts); KI derzeit „pausiert“ (OpenAI-Guthaben), Lesequote nicht belegt |
| Bon nach Kategorien aufteilen | SOLL 7 Premium | halb | funktioniert, aber für alle gratis: ReceiptResultView.swift `split` ohne Abo-Prüfung, Bezahlseite sagt gratis „–“ (Recipe.swift PaywallBenefit paywall.b.items) |
| Buchungen: Suche, Filter, ändern, löschen | SOLL 2 | geht | BookingsView |
| Bon-Foto später ansehen | SOLL 2 | fehlt | Entry speichert nur Posten, kein Foto |
| Töpfe | SOLL 2 | geht | PotsView, 3 gratis |
| Monatsvergleich, Kategorien-Auswertung | SOLL 2 „Töpfe“ | fehlt | keine Ansicht; `spendingByCategory` nur für Töpfe |
| Fixkosten mit Rhythmus, als bezahlt buchen | SOLL 2 | halb | geht, aber Vertragsende wird ignoriert: Budget.swift `dues` kennt `contractEnd` nicht → Abzug läuft ewig weiter |
| Kündigungsfrist anzeigen | SOLL 2 | geht | FixedView NoticeCard |
| Erinnerung an Kündigungsfrist | SOLL 7, LEITBILD Nr. 20 „ja“ | fehlt | keine Mitteilung im ganzen App-Code |
| CSV-Export | SOLL 2 | halb | nur Buchungen; Töpfe, Fixkosten, Monatsbeginn fehlen; Beträge mit Punkt (in deutschem Excel oft als Text) |
| Sicherung zurückspielen / Import | SOLL 2 „Sicherung“ | fehlt | – |
| App-Sperre | VORSTELLUNG | halb | PrivacyLock.swift: Sperrbild liegt nur in der Hauptebene (MonatsrestApp.swift:22); offene Blätter und Vollbilder (Eingabe, Buchung ändern) bleiben darüber sichtbar; im App-Umschalter kein Sichtschutz |
| Beträge verbergen | VORSTELLUNG | geht | `Decimal.shown`, Test |
| Bank-Import | Marktführer | fehlt | s. o. |

Zählung: geht 6 · halb 5 · Schein 0 · fehlt 5
Tests: 18, rechnen gut (Gehaltstag, 31., Tausenderpunkt, Doppelbuchung). Nicht geprüft: Sperre, Vertragsende, Export, Abo-Grenzen.

## Aufgaben
- **Monatsrest-P1** App-Sperre lückenhaft: Sperrbild als eigenes Fenster über allem (auch Blätter), Abdeckung schon bei `.inactive`. PrivacyLock.swift. Abnahme: „Buchung ändern“ offen lassen, App wechseln, zurück → nur Sperrbild; App-Umschalter zeigt keine Beträge. Inhaber: nein
- **Monatsrest-P2** Kontoauszug-Import als Datei (CSV der großen Banken, danach CAMT.053), auf dem Gerät, mit Vorschau, Kategorie-Vorschlag und Doppel-Erkennung; „ohne Bankzugang“ bleibt wahr. Abnahme: Tests mit je einer Beispieldatei von 3 Banken; zweimal einlesen ergibt keine Doppel. Inhaber: ja (Umfang)
- **Monatsrest-P3** Vertragsende in `dues` beachten oder „verlängert sich“ fragen. Abnahme: Test Vertrag bis 31.3., im April keine Fälligkeit. Inhaber: nein
- **Monatsrest-P4** Erinnerung vor der Kündigungsfrist (Kern `DueReminders`), Erlaubnis im passenden Moment. Abnahme: Vertrag mit Frist anlegen → geplante Mitteilung vorhanden. Inhaber: nein
- **Monatsrest-P5** Bezahlseite und Code angleichen: Aufteilen entweder sperren oder als gratis ausweisen. Abnahme: ohne Abo verhält sich „Aufteilen“ wie die Tabelle. Inhaber: ja (was kostet)
- **Monatsrest-P6** Vollständige Sicherung (eine Datei mit allem) und Zurückspielen; CSV mit Komma-Beträgen. Abnahme: exportieren, alles löschen, einlesen → gleicher Monatsrest. Inhaber: nein
- **Monatsrest-P7** Monatsvergleich je Kategorie. Abnahme: zwei Monate Beispieldaten zeigen Unterschied. Inhaber: nein
- **Monatsrest-P8** Bon-Lesequote an 20 echten Bons messen. Inhaber: ja (Guthaben)
