# Boerse (Belego) · claude/boerse-leitbild · e27ac76fb
**Urteil:** Ehrliche Beleg-App ohne Kurse und ohne Netz; Rechner solide, aber der Beleg-Leser ist nie an echten Bankbelegen geprüft und Kosten/Streuung sind nach dem Lesen leer.
Datenquelle: Kurse nur aus dem letzten Beleg oder von Hand, Datum sichtbar. Kein Netzaufruf, kein Schlüssel nötig. Keine Mitteilungen – bewusst nicht versprochen. Pfade ab `Apps/Boerse/Sources/`.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Laufende Kurse, Kursalarm | LEITBILD (Marktführer) | fehlt | SOLL 3/11 „bewusst nicht“; Texte sagen es offen |
| Abrechnung/Gutschrift lesen | SOLL 2 | halb | echte Texterkennung (DokumentLeser.swift:103-203); Tests nur mit selbst erfundenen Musterbelegen (BoerseTests.swift:22-49, 87-135) |
| Depotauszug lesen | SOLL 2, VORSTELLUNG | fehlt | Parser liest eine ISIN (DokumentLeser.swift:267); fehlende Art wird still „Kauf“ (ErfassenView.swift:303) |
| Prüfmaske | SOLL 3 | halb | Pflichtprüfung echt; nicht gelesenes Datum wird ungewarnt „heute“ (ErfassenView.swift:304,317-333), Art ebenso |
| Fremdwährung, Quellensteuer | SOLL 2 | fehlt | Parser liest keine Währung; USD-Beträge erscheinen als € (DokumentLeser.swift:274-288, L10n.swift:87) |
| Mehrere Belege auf einmal | SOLL 11.2 | halb | Einlesen geht; Verkauf vor Kauf erfasst → Bestand zu hoch (Rechner.swift:506); keine Dublettenprüfung |
| PDF/Beleg an die App teilen | SOLL 2, VORSTELLUNG | fehlt | keine Teilen-Erweiterung/Dokumenttypen in project.yml; Auswahl in der App geht |
| Handeingabe | SOLL 5 | geht | ErfassenView.swift:129-139,229-254 |
| Buchung löschen/korrigieren | SOLL 11, STORE | halb | Löschen lässt Stück und Einstand stehen (PositionView.swift:349-353); kein Bearbeiten; Position löschen lässt Buchungen stehen |
| Kosten im Jahr (Plus) | SOLL 2.1 | halb | TER nur von Hand (PositionView.swift:378); fehlt sie, zeigt die App 0,00 € ohne Warnung (Rechner.swift:130, AuswertungView.swift:120-143) |
| Verteilung Land/Branche/Anbieter (Plus) | SOLL 2.4 | halb | Verbuchung setzt keine dieser Angaben (Models.swift:215): 100 % „offen“, bis alles von Hand gepflegt ist |
| Freibetrag-Uhr (Plus) | SOLL 2.2 | halb | rechnet; „Gemeinsam veranlagt“ ändert nichts, weil 1.000 € Freistellung voreingestellt ist (DepotView.swift:18,252-253) |
| KESt / Verrechnungssteuer | SOLL 2.2 | geht | Rechner.swift:227-235, Tests |
| Ausschüttungen nach Monat | SOLL 2.3 | geht | AusschuettungenView.swift:123 |
| „Mögliche Zahlungen nach Vorjahr“, Kennzahlen | SOLL 11.4/11.7, STORE | fehlt | `erwartetProMonat`/`ausschuettungsKennzahlen` werden von keiner Ansicht benutzt; STORE.md verspricht es |
| Verkaufte Positionen | SOLL 11.1 | geht | VerkaufteView.swift, Tests |
| Beispieldepot | – | halb | landet ohne Kennzeichen im echten Depot, als „Beleg“ und „laut Ihren Unterlagen“ (DemoDaten.swift:57-73, DepotView.swift:112,164) |
| CSV-Export (Plus) | SOLL 3 | halb | rundet Stückzahlen auf 2 Stellen: 0,5873 → 0,59 (Rechner.swift:540,548-552); PDF-Export fehlt |
| App-Sperre | SOLL 11.6 | halb | Sperrschicht liegt unter dem Vollbild „Erfassen“ (RootView.swift:34-40): offener Beleg bleibt sichtbar (aus Aufbau geschlossen) |
| Beträge ausblenden, Wissen | SOLL 11.5, 2.5 | geht | L10n.swift:85-93, WissenView.swift:131 |

Tests: Rechner sehr gut; Reihenfolge, Löschen, Export-Genauigkeit und echte Belege ungeprüft.

## Aufgaben
- **Boerse-P1** Leser an echten Belegen prüfen. Änderung: 20 geschwärzte PDFs von mind. 8 Banken/Brokern als Testdaten, Parser nachziehen; eingebetteter PDF-Text und Bildtext vergleichen, besseren nehmen. Abnahme: ISIN, Stück, Kurs, Betrag, Datum in ≥ 18/20 richtig, Rest als „bitte prüfen“. Inhaber: **ja** (Belege)
- **Boerse-P2** Position immer aus Buchungen neu berechnen (nach Speichern, Löschen, Ändern; zeitlich sortiert); Buchung bearbeitbar; Dublette melden. Dateien Models.swift, PositionView.swift. Abnahme: Tests Verkauf vor Kauf, Löschen, doppelter Beleg. Inhaber: nein
- **Boerse-P3** Kosten/Streuung ehrlich: „TER fehlt bei x von y“ statt 0,00 €; Land aus ISIN nur für Aktien vorschlagen, TER direkt nach dem Beleg abfragen. Abnahme: ETF ohne TER zeigt keinen Nullbetrag. Inhaber: nein
- **Boerse-P4** Fremdwährung: Währung und Umrechnungskurs lesen, sonst Speichern erst nach Eingabe in €; Quellensteuer getrennt. Abnahme: Test USD-Dividende. Inhaber: nein
- **Boerse-P5** Datum und Art in `unsichereFelder`, wenn nicht gelesen; Depotauszug (mehrere ISIN) ablehnen oder je Zeile als Bestand erfassen. Abnahme: Beleg ohne Datum sperrt Speichern; Auszug mit 3 ISIN bucht keinen Kauf. Inhaber: nein
- **Boerse-P6** Gemeinsam veranlagt: Freistellung ab Werk 0 oder beim Umschalten 2.000 €. Abnahme: Schalter an → Grenze 2.000 €. Inhaber: nein
- **Boerse-P7** CSV mit voller Stückzahl/Kursgenauigkeit. Abnahme: Test 0,5873 bleibt 0,5873. Beispieldepot kennzeichnen und mit einem Tipp entfernen. Inhaber: nein
- **Boerse-P8** STORE.md/VORSTELLUNG.md: Vorjahresmuster, Teilen, Depotauszug streichen oder bauen; App-Sperre auch über Vollbild legen. Abnahme: jede Zusage hat Datei:Zeile; Hintergrund bei offenem Erfassen → gesperrt. Inhaber: nein
