# Monatsrest (Projekt „haushaltsbuch“)

**Zweck:** Haushaltsbuch ohne Bankzugang. Kassenbon fotografieren oder Betrag tippen, die App ordnet ein und zeigt jeden Tag,
was vom Monat noch übrig ist („Monatsrest“). Fixkosten und Verträge von Hand, Töpfe (Budgets) je Kategorie. Buchungen bleiben auf dem iPhone; nur das Bon-Foto geht auf Wunsch zur KI-Auswertung (Datenblatt). Seit Lauf 1 (23.12.2026):
Kontoauszug als Datei (CSV, CAMT.053) auf dem iPhone einlesen, Vergleich mit dem Vormonat, Erinnerung an Kündigungsfristen, Sicherung.
Leitbild: Finanzguru (Übersicht, Verträge, Budgets), Hand-Eingabe wie bei Money Manager (nur Ablauf, eigenes Aussehen).

| Feld | Wert |
| --- | --- |
| Zielgruppe | Haushalte, Paare, Studierende, alle, die ihr Bankkonto nicht an eine App geben wollen (DE zuerst) |
| Bundle-ID | `com.nielspiter.monatsrest` |
| Proxy-ID | `receipt` (Kassenbon lesen: Summe, Datum, Geschäft, Kategorie, Posten) |
| Abos | `monatsrest.premium.yearly` 29,99 € · `monatsrest.premium.monthly` 3,99 € · 7 Tage gratis (Vorschlag, Geld entscheidet der Inhaber) |
| Gratis | Eingabe von Hand, Kontoauszug, Fixkosten mit Erinnerung, Vergleich, Sicherung, Bon aufteilen; 3 Töpfe; 10 Bon-Fotos im Monat |
| Premium | Töpfe ohne Grenze; faire Grenze 150 Bon-Fotos im Monat (Annahme, `premiumReceiptsPerMonth`), danach Hinweis |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL, Sprachauswahl unter Profil |
| Alter / Hinweise | keine Finanzberatung; Hinweis „Schätzung der KI, bitte prüfen“ nach jedem Bon |

## Datenblatt (was das iPhone verlässt)
| Daten | Verlässt das iPhone? |
| --- | --- |
| Buchungen, Töpfe, Fixkosten, Verträge, Notizen | nein |
| Kassenbon-Foto | ja, nur wenn der Nutzer „Bon fotografieren“ wählt: über unseren Proxy an den KI-Dienst, dazu Sprache, Land, Währung und eine zufällige Kennung. Der Proxy speichert nichts; der KI-Dienst kann Anfragen kurz vorhalten. Nach dem Buchen liegt es bei der Buchung in der App (nur auf dem iPhone) |
| Kontoauszug-Datei | nein, sie wird auf dem iPhone gelesen und nicht aufgehoben |
| Bankdaten | nie (keine Bankanbindung) |
| Tabelle (CSV) und Sicherung | nur, wenn der Nutzer selbst teilt |

## Kontoauszug: gelesene Formate (Stand 24.12.2026)
CAMT.053/.052 (XML) ist die Empfehlung in allen Sprachen. CSV wird über die Überschriften erkannt, nur belegte Namen stehen in `StatementImport.swift`:
- Deutschland/Österreich: Sparkasse, ING, DKB, N26 (Testdateien der ersten Runde).
- Niederlande: ING („Datum“ als JJJJMMTT, „Af Bij“), Rabobank („Naam tegenpartij“, „Omschrijving-1“), Knab („CreditDebet“): bank2ynab/bank2ynab, `bank2ynab.conf`; codebyarne/huismus `ing_csv.py`; gjagils/checkthepockets `rabobank.py`.
- Frankreich: Crédit Agricole („Débit euros“/„Crédit euros“), BNP Paribas, Société Générale, BoursoBank: carbure-org/Carbure `credit-agricole.php`; kledghq/kledg `presets.ts`; azerpas/bourso-api `transaction.rs`.
- Italien: Intesa Sanpaolo („Data contabile“, „Accrediti“, „Addebiti“), Fineco („Entrate“, „Uscite“): BananaAccounting/Italia.
- Spanien: „Fecha (de) operación“, „Concepto“, „Importe“; BBVA „Cargo“/„Abono“: rpadafo/spain2actual, openaccountants/openaccountants. Viele spanische Banken liefern nur Excel: dort CAMT.053 oder Tippen.
- Portugal: Caixa Geral de Depósitos („Data mov.“, „Descrição“, „Débito“, „Crédito“): nunomcpereira/SolventAI `cgdCsv.ts`.
- Polen: mBank („#Data operacji“, „#Kwota“), PKO BP („Nazwa odbiorcy:“ in Spalten ohne Namen), Alior: bank2ynab; leolabs/you-need-a-parser; micode-ai/ai-budget-assistant `pko.parser.ts`.
Die Quellen sind offene Programme, die genau diese Dateien lesen, keine Unterlagen der Banken; echte Dateien hat die App noch nicht gesehen.
Zweifel (anderer Betrag oder anderer Tag als geplant, gleicher Betrag aus einer anderen Datei oder kurz vor einer getippten Ausgabe) stehen ohne Haken und mit Frage oben. Bucht die Bank an einem anderen Tag ab als eingetragen, lässt sich der Tag gleich übernehmen.

## Offen
- Zeile in `docs/VARIANTEN.md` und Eintrag in `scripts/aktive_apps.txt` (Steuerung).
- Proxy-Rezept `proxy/src/recipes/receipt.ts` (eigene Datei, kein Kern).

## Bau (14.12.2026, erster Stand)
- Eigene Menüleiste Monat · Buchungen · ＋ · Töpfe · Fix, Profil oben rechts; Stil zentral in `Sources/Views/MRStyle.swift` (seit 23.12. nur noch „Tagspur“, dazu hell/dunkel im Profil). Markenzeichen: die Monatsrampe (`RampView.swift`).
- Bon: `ScanFlowView` des Kerns (Zustimmung, Kamera, Rezept `receipt`, Demo-Bon `Resources/DemoReceipt.json`); gebucht wird nur mit dem Knopf „… buchen“.
- Texte: `python3 werkzeuge/texte.py` erzeugt alle 8 Sprachen. App-Symbol: `werkzeuge/symbol.py`.

## Neue Gestaltung zum Testen
„Monat“ gibt es zusätzlich mit einer Treppe statt der offenen Punkte (`Sources/Views/StairRamp.swift`): Jede Stufe ist ein Tag, der noch bleibt, so hoch wie der Rest am Morgen dieses Tages.
Zu sehen sind nur die Tage ab heute, alle gleich breit, links „Heute“ mit dem Betrag, rechts null; Tage mit fester Abbuchung tragen einen Punkt auf ihrer Stufe, derselbe Punkt steht in „Demnächst“ vor der Abbuchung. Am ersten Punkt mit Platz steht „Fixkosten“ (vorher als Zeichenerklärung rechts oben: wurde nicht verstanden). Darüber steht „So reicht es bis 31. Dez.“. Alle Tage haben dieselbe Fläche, die Kante ist heute durchgezogen und danach gestrichelt (Plan, kein Verlauf); die dunklere Säule für heute ist weg, sie erklärte sich nicht. Die Treppe wächst um bis zu 120 Punkt, damit über der Menüleiste eine ganze Zeile endet (`WholeRows.swift`). Die Achse hat gleiche Abstände.
„So gerechnet“ fügt nur die drei Posten nebeneinander ein, die Treppe bleibt. Vergangene Tage stehen in „Buchungen“.
Antippen und Ziehen wie bisher; die Zahl oben ist immer die Höhe der gewählten Stufe. Im Minus, am letzten Tag, bei genau null und bei sehr großer Schrift bleibt die Linie des ganzen Monats. Umschalten: Profil, letzte Zeile der Einstellungen, nur in
Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

Dazu zwei Zustände (31.12.2026, noch nicht kompiliert): **„Monat“ ohne Einkommen** (`Sources/Views/MonthStart.swift`): statt „0,00 €“ die Frage „Was bleibt dir für jeden der 8 Tage?“, die Treppe als Muster und drei Schritte;
was schon eingetragen ist, trägt Haken und Betrag. **Kontoauszug nicht lesbar** (`Sources/Views/StatementUnreadView.swift`): statt der Meldung mit nur „Fertig“ eine Seite, die sagt, welche Datei geht, mit „Andere Datei wählen“ und „Ausgabe tippen“.
Texte dafür stehen nur in `Resources`, `werkzeuge/texte.py` ist veraltet und würde sie löschen.

## Wünsche an den Kern
- Gratis-Grenze je Monat im `AccessGate` (heute nur Gesamtzahl): Monatsrest zählt 10 Bons/Monat selbst und setzt `isFreeOfCharge`.
- `AnalysisClient.analyze(_:imageJPEG:context:recipeID:)` für ein Foto mit Rezept (heute nur über `imagesJPEG:`).
