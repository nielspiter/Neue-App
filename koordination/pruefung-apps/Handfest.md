# Handfest (Metriva) · claude/handfest-erechnung · c159e3bc
**Urteil:** Die XRechnung ist echt und in 6 geprüften Fällen gültig; in zwei alltäglichen Fällen entsteht trotz vollständig grüner Prüfliste eine ungültige Datei. ZUGFeRD gibt es nicht.

**Prüfung der E-Rechnung (21.12.2026, selbst gerechnet):** Schematron EN 16931 (CII) und XRechnung 3.0.2 von KoSIT (Paket 2.5.0) mit Saxon. Eingabe: die 4 Dateien aus `ergebnisse/xrechnung/` (App-Ausgabe aus dem Prüflauf) und von Hand abgewandelte Fassungen, die der Schreibweise in XRechnung.swift folgen. Keine XSD-Prüfung.
| Fall | Ergebnis |
|---|---|
| Standard 19/7 %, Rabatt + Teilzahlung, Kleinunternehmer, Storno | gültig, 0 Fehler |
| Schlussrechnung (Typ 877), § 13b mit USt-IdNr. des Kunden | gültig, 0 Fehler |
| **Kunde ohne E-Mail** | **ungültig**, PEPPOL-EN16931-R010 (fatal) |
| **§ 13b ohne USt-IdNr. des Kunden** | **ungültig**, BR-AE-02 u. a., 3 Fehler (fatal) |

Beides fragt die Prüfliste nicht ab (Billing.swift:301-321), XRechnung.swift:88-93 lässt die Felder still weg; SendView.swift:49 gibt dann „fertig“.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Rechnung/Angebot, Summen, Rabatt | K2 | geht | Billing.swift Totals, Tests |
| PDF mit Pflichtangaben | P1 | geht | DocumentPDF.swift |
| XRechnung | K6/P2 | halb | s. o. |
| ZUGFeRD | VORSTELLUNG „vorerst nicht“ | fehlt | PDF und XML sind zwei getrennte Dateien (SendView.swift:430) |
| Prüfliste „Pflichtangaben“ | K6 | halb | Lücken s. o. |
| Angebot → Rechnung | K3 | halb | nach Storno der Rechnung öffnet „Umwandeln“ wieder die stornierte: BillingStore.swift `finalInvoice(for:)` prüft `cancelledByNumber` nicht |
| Abschlag → Schlussrechnung | K9 | halb | `partialInvoices(for:)` zieht auch stornierte Abschläge ab → Kunde zahlt zu wenig; PDF nennt die Steuer der Abschläge nicht und schreibt „Bereits bezahlt“, auch wenn unbezahlt (DocumentPDF, sum.paid) |
| Storno | VORSTELLUNG | geht | BillingStore.cancel, Typ 381 |
| Nummern ohne Doppel | P3 | halb | Nummern ja; gesendete Rechnung lässt sich aber weiter löschen und ändern (DocumentEditorView.swift:103, keine Sperre) |
| Mail-Versand, „gesendet“ | VORSTELLUNG | geht | SendView.swift:138-143 |
| Zahlungserinnerung, Fälligkeits-Mitteilung | VORSTELLUNG | halb | InvoiceReminders.swift:14-20 mahnt auch stornierte Rechnungen |
| GiroCode | VORSTELLUNG | geht | GiroCode.swift, Test |
| CSV Steuerberater | VORSTELLUNG | geht | CSVExport.swift (kein DATEV) |
| Kunden, Kontakte, Artikel, Kleinunternehmer | K8 | geht | CustomersView, ContactPicker |
| Aus Foto | K7 | halb | Weg echt; KI „pausiert“ (OpenAI-Guthaben), Preise nie geprüft (FREIGABE.md) |

Zählung: geht 7 · halb 7 · Schein 0 · fehlt 1
Tests: rechnen gut; XRechnung im CI nur auf enthaltene Felder geprüft (BillingTests.swift:104), nicht gegen Regeln. Kein Test für Storno + Schlussrechnung, Kunde ohne Mail, § 13b.

## Aufgaben
- **Handfest-P1** Prüfliste für die E-Rechnung um Kunden-E-Mail und bei § 13b um USt-IdNr. des Kunden ergänzen, Hauptknopf führt zum Kunden. Billing.swift Checklist, SendView.fix, Texte. Abnahme: Test je Fall `readyForEInvoice == false`; nach Eintrag gültig im KoSIT-Regelwerk. Inhaber: nein
- **Handfest-P2** Stornierte Abschläge und Rechnungen ausschließen (`partialInvoices`, `finalInvoice`). Abnahme: Test Abschlag 30 % → Storno → Umwandeln ergibt `prepaidCents == 0`; stornierte Rechnung → neue Rechnung. Inhaber: nein
- **Handfest-P3** Schlussrechnung: Abschläge einzeln mit Nummer, Netto und Steuer im PDF abziehen, statt „Bereits bezahlt“ (§ 14 Abs. 5 UStG). Abnahme: PDF-Text enthält Nummer und Steuerbetrag je Abschlag. Inhaber: nein (Steuerberater ansehen lassen)
- **Handfest-P4** Gesendete Rechnungen sperren: kein Löschen/Ändern, nur Storno oder Kopie. Abnahme: Menü ohne „Löschen“, Felder gesperrt. Inhaber: nein
- **Handfest-P5** Mitteilungen für stornierte und Storno-Rechnungen auslassen (`cancelledByNumber`, `cancelsNumber`). Abnahme: Test in InvoiceRemindersTests. Inhaber: nein
- **Handfest-P6** Export-Test um die 4 neuen Fälle erweitern und automatisch gegen das Regelwerk prüfen. Abnahme: Lauf rot bei ungültiger Datei. Inhaber: nein
- **Handfest-P7** ZUGFeRD (PDF/A-3 mit eingebettetem XML) bauen oder in Texten weiter klar ausschließen. Abnahme: Prüfprogramm meldet gültiges ZUGFeRD. Inhaber: ja (Umfang)
- **Handfest-P8** „Aus Foto“ mit echten Fotos prüfen (auch Sicherungskasten). Inhaber: ja (Guthaben)
