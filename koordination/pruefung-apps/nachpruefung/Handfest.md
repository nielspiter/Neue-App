# Handfest (Metriva): Vorprüfung nur Funktion (Teil B), 22.12.2026
Stand `2e342d331`, Zweig `claude/handfest-erechnung`. Keine neuen Bilder, darum keine Design-Noten.

**Urteil: noch nicht freigeben.** Die Abnahmen P1–P6 sind weitgehend erfüllt, einfache Rechnungen rechnen richtig. In drei Alltagswegen entsteht aber bei vollständig grüner Prüfliste ein falscher Betrag: Kopie nach Storno (P9), Abschlag noch im Entwurf (P10), Wechsel beim Kleinunternehmer (P11).

**Wie geprüft:** Rechnungs-Code der App (`Sources/Billing`, ohne PDF) auf Linux übersetzt, eigene Abläufe gerechnet. 51 eigene XML-Dateien mit dem beiliegenden Regelwerk (Schema, EN 16931, XRechnung 3.0.2) geprüft: 47 gültig, 4 ungültig. Das Skript des Bauers habe ich wiederholt: 13 von 13 gültig, 4 Gegenproben zu Recht abgelehnt. Simulator-Belege: Lauf 51003200242 auf `2380220b2`, 88 Tests, 0 Fehler. Lauf 51076176177 auf `2e342d331` war bei Abgabe noch nicht fertig. Oberfläche und PDF habe ich nur im Quelltext gelesen.

## Aufgaben P1–P6
| ID | Stand | Beleg und Lücke |
|---|---|---|
| P1 | teilweise | Tests je Fall grün (`testMissingCustomerEmail…`, `testReverseChargeNeedsCustomerVatID`). Weg über den Hauptknopf nur im Code (SendView.swift:304, 347). Andere Lücken der Prüfliste: P14 |
| P2 | teilweise | Abnahme im Simulator bestanden (`testCancelledPartialIsNotDeducted`, `testCancelledInvoiceAllowsANewOne`). Über „Als neue Rechnung kopieren“ entsteht der Betragsfehler trotzdem: P9 |
| P3 | bestanden | PDF-Text im Test: Nummer, Netto, Steuer je Abschlag (BlattTests.swift:25, 36; im Protokoll nur über „88 Tests, 0 Fehler“ belegt). Aussehen ungeprüft |
| P4 | teilweise | Speicher sperrt (`testSentInvoiceCannotBeChangedOrDeleted`). Menü und Felder nur im Code. Lücken: P10, P15, P16 |
| P5 | bestanden | `testNoReminderForCancelledInvoiceOrItsStorno`. Echte Mitteilung am Gerät ungeprüft |
| P6 | teilweise | Prüfung läuft auf Linux und lehnt Falsches ab. Im grünen Lauf war der Bauschritt enthalten, seine Ausgabe fehlt im Protokoll. Der Test, der den Beleg verlangt, lief noch nie grün |

Keine Tests abgeschaltet oder aufgeweicht (Vergleich mit `c159e3bc`). P7 und P8 liegen beim Inhaber.

## Neue Funde (alle nachgerechnet, wenn nicht anders vermerkt)
**P9 · schwer · Kopie vergisst den Abschlag, der Kunde zahlt doppelt.** BillingStore.swift:317-329 (`duplicate`)
- Ablauf 1: Angebot 214,20 → Abschlag 64,26 gesendet und bezahlt → Schlussrechnung 149,94 gesendet → Storno → „Als neue Rechnung kopieren“. Die Kopie heißt weiter „Schlussrechnung“ (Typ 877), zieht nichts ab und verlangt 214,20. Prüfliste grün, XML gültig.
- Ablauf 2: Abschlag gesendet → Storno → Kopie gesendet und bezahlt → Angebot umwandeln: volle 214,20 statt 149,94, weil die Kopie nicht mehr zum Angebot gehört.
- Der Sperrhinweis schickt den Nutzer genau dorthin („Ändern geht nur über Storno oder eine Kopie“).
- Abnahme: beide Abläufe als Test, offen je 149,94. Inhaber: nein

**P10 · schwer · Abschlag im Entwurf wird abgezogen und bleibt änderbar und löschbar.** BillingStore.swift:248-250, 193-194, 204-207; `isLocked` Billing.swift:238
- Ablauf 1: Abschlag anlegen, nicht senden → umwandeln → Schlussrechnung (149,94) senden → Abschlag löschen: erlaubt. 64,26 werden nie berechnet.
- Ablauf 2: Abschlag nach dem Umwandeln von 54 auf 90 netto ändern, beides senden: Der Kunde bekommt 107,10 berechnet, abgezogen werden 64,26.
- Der Hinweis auf offene Abschläge steht nur am Entwurf der Schlussrechnung und sperrt nichts.
- Abnahme: nur gesendete Abschläge abziehen, oder Senden sperren und Änderungen übernehmen; Test je Ablauf. Inhaber: nein

**P11 · schwer · Kleinunternehmer umschalten lässt alte Steuersätze stehen.** BillingStore.swift:190-192 (nur beim Sichern, nur in eine Richtung), 409, 223; DocumentSums.swift:28
- Ausschalten: Alter Artikel (100 €) und neue Position (180 €) auf einer Rechnung ergeben Steuer nur auf 180 €. Die XML nennt daneben „Kleinunternehmer“. Ein altes Angebot wird zur Rechnung ohne Steuer. Beide Male Prüfliste grün.
- Einschalten: Ein altes Angebot zeigt netto 180,00 und Summe 214,20 ohne Steuerzeile. Bei einem Rechnungsentwurf, der § 19 schon in der Notiz nennt, sagt das Blatt 214,20 und die XML 180,00: zwei Beträge in einer Sendung.
- Abschlag mit 19 % vor dem Einschalten: Rest netto 126,00, „Noch zu zahlen“ 115,74, ohne Erklärung.
- Abnahme: Entwürfe, Angebote und Artikel in beide Richtungen angleichen, Prüfliste meldet unpassende Sätze; PDF- und XML-Betrag im Test gleich. Inhaber: nein (Übergang mit Abschlag dem Steuerberater zeigen)

**P12 · mittel · Kundenverzeichnis wird mit alten Daten überschrieben.** BillingStore.swift:379-387
- Neue Anschrift und E-Mail beim Kunden sichern → im alten Angebot nur die Notiz ändern → im Verzeichnis stehen wieder die alten Daten.
- Zwei Kunden gleichen Namens (Müller Kassel, Müller Berlin): Der zweite ersetzt den ersten.
- Abnahme: nur anlegen oder Leeres ergänzen, sonst nichts ändern. Inhaber: nein

**P13 · mittel, im Fall schwer · Zweiter Lesefehler löscht alles.** BillingStore.swift:113-120
- Gibt es schon eine Sicherung, wird bei einem zweiten Lesefehler keine neue angelegt und die Datei überschrieben. Nachgestellt: danach 0 Rechnungen, die Sicherung enthält nur den alten Stand von damals.
- Auch beim ersten Mal sagt die App nichts: Sie ist leer und beginnt wieder bei RE-2026-001. Schreibfehler verschluckt sie ebenso (Zeile 124).
- Abnahme: Sicherung je Ereignis, sichtbarer Hinweis, Test mit zwei Lesefehlern. Inhaber: nein

**P14 · mittel · Ungültige E-Rechnung trotz grüner Prüfliste.** Billing.swift:371-433, XRechnung.swift:122, 144
- USt-IdNr. mit Länderkürzel, das es nicht gibt (`XX12345678`): BR-CO-09.
- Positionstitel oder Ort nur aus unsichtbaren Steuerzeichen (eingefügter Text): BR-25 bzw. BR-DE-8. Selten.
- Rabatte je Steuersatz heben sich auf (+100 zu 19 %, −100 zu 7 %, 5 % Rabatt): BR-CO-11, die Rabattsumme 0,00 fehlt. Sehr selten.
- Abnahme: die Fälle im Prüfskript, entweder gesperrt oder gültig. Inhaber: nein

**P15 · mittel · Gesendete Rechnung wird jedes Mal neu erzeugt, nicht aufbewahrt.** SendView.swift:138-141
- Nach einer Teilzahlung enthält die XML derselben Rechnung andere Beträge (nachgerechnet). „Logo ändern“ oder „entfernen“ löscht die Datei, die alte Rechnungen noch nutzen (MoreView.swift:400, 420). Andere App-Sprache ändert die PDF-Texte. Logo und Sprache nur im Quelltext gesehen.
- Abnahme: gesendetes PDF und XML ablegen und genau diese erneut teilen. Inhaber: nein

**P16 · mittel · Bezahlter Entwurf ist nicht gesperrt.** Billing.swift:238, 318; DocumentEditorView.swift:546-550
- Rechnung gedruckt übergeben, nicht „gesendet“ markiert, Zahlung erfasst: Status „Bezahlt“, trotzdem änder- und löschbar. Löschen nimmt die Zahlung mit, die Nummer kann neu vergeben werden.
- Abnahme: Zahlung verlangt vorher „gesendet“ oder sperrt. Inhaber: nein

**Kleinere Beobachtungen:** Nur-PDF-Rechnung geht mit falscher IBAN-Prüfziffer raus, samt Zahlcode (Billing.swift:396). Teilzahlung geht bei Storno und Kopie nicht mit, ohne Hinweis. Nummer mit Leerzeichen am Ende gilt nicht als doppelt. Land des Kunden ist nicht einstellbar, von Hand angelegte Kunden sind immer „DE“. Drei Abschläge über zusammen 100 % ergeben −0,01 €. Datenschutzseite enthält noch Platzhalter für Name und E-Mail (Inhaber).

## Ohne Befund
- 1500 Zufallsfälle (4 Steuersätze, Rabatt, 0–4 Abschläge, Stornos dazwischen): Brutto minus Abschläge = offener Betrag = Rest je Steuersatz, 0 Abweichungen. 25 davon als XML geprüft, alle gültig.
- Abschläge und Schlussrechnung in wechselnder Reihenfolge storniert, § 13b gemischt mit 19 %, 0 % Photovoltaik, Überzahlung, krumme Mengen: stimmig und gültig.
- Datei der Fassung 18: `testDataOfTheOldVersionStillLoads` grün.
- Liste der Nachprüfer im Quelltext: Löschtext nennt die gespeicherten Daten, Zwischendateien werden gelöscht (Test), Erinnerung zeigt nie fälschlich „an“, keine verbotenen iOS-Felder, Fragebogen-Antworten wirken, Texte in 8 Sprachen vollständig (`check_strings.py`).
- **Nicht prüfbar ohne Bilder/Gerät:** Bezahlseite, „Mehr“ ganz unten, dunkel, große Schrift, lange Texte, kein Netz, verweigerte Erlaubnis, echter Mail-Versand, KI-Foto.

---

# 28.12., Funktion nach Umbau
Frische Nachprüfung nur der Funktion, keine Design-Noten. Schwerpunkt Geld und Recht. Am App-Code wurde nichts geändert.

| Stand | Commit | Beleg |
|---|---|---|
| Geprüft | `f82096f29` (`claude/handfest-erechnung`) | **kein Prüflauf auf dem Mac** zu diesem Stand; Quelltext gelesen, Rechnungs-Code auf Linux übersetzt und gerechnet |
| Letzter grüner Lauf | `4a3b44a70` (22.12.) | CI 51110370034; seither alle Commits mit „[skip ci]“ |
| Letzter Stand mit gemeldeten grünen Tests | `1e4f388c6` (26.12.) | nur Angabe im Commit („195 Tests grün“), kein Lauf dazu. Die vier Commits danach heißen selbst „ungetestet“ |

**Urteil: nicht bestanden, kein schwerer Mangel.** Beträge, Steuer, Nummern, Storno und E-Rechnung stimmen. P1–P6 und P9–P16 sind im Quelltext und in den nachgestellten Abläufen behoben. Offen sind sechs mittlere Mängel: Beispiel auf dem eigenen Foto, fehlende Apple-Angabe, Skonto-Widerspruch, 0 Prozent im PDF, Leistungsdatum bei Abschlägen, altes Rechnungsdatum. Vor der Freigabe muss außerdem ein Mac-Lauf grün sein.

## 1. Rechnen und E-Rechnung
- **Eigene Zufallsfälle:** 1500 Aufträge mit zusammen 5144 Belegen (2180 Abschläge, 1153 Schlussrechnungen, 847 Rechnungen, 964 Stornos). Enthalten: 19, 7 und 0 %, § 19, § 13b, gemischte Sätze, Rabatt 0–50 %, bis zu drei Abschläge, Zahlungen, Kopien. Unabhängig in Python nachgerechnet: **0 Abweichungen auf den Cent** zwischen Nachrechnung, Summenblock des PDF (`DocumentSums`) und XML. Das fertige PDF selbst ließ sich auf Linux nicht erzeugen.
- **Regeln:** alle 5144 XML bestehen das Schema, EN 16931 und XRechnung 3.0.2 (beiliegendes KoSIT-Regelwerk, Fassung 2026-08-31).
- **Zweiter, fremder Prüfer:** Mustang 2.27.0 (Maven): 17 von 17 Stichproben gültig, eine absichtlich verfälschte Datei abgelehnt. Regeln aus factur-x 7.10 (PyPI): 55 Stichproben. Mit der XRechnung-Kennung beanstandet dieses Regelwerk nur die Kennung selbst, die es nicht kennt; mit der allgemeinen EN-16931-Kennung 0 Fehler.
- **Skript des Bauers wiederholt:** 17 Beispiele und 13 Grenzfälle gültig, 9 Grenzfälle von der Prüfliste gesperrt, 4 Gegenproben zu Recht abgelehnt.

## 2. Alte Aufgaben P1–P16
„Nachgestellt“ heißt: Ablauf mit dem App-Code auf Linux ausgeführt.

| ID | Stand | Beleg |
|---|---|---|
| P1 | bestanden (Quelltext) | Hauptknopf führt zur Lücke, dann zum Senden (`SendSituation`, `testMainButtonLeadsToTheGapThenSends`) |
| P2 | bestanden | nachgestellt; auch der Weg über die Kopie, siehe P9 |
| P3 | bestanden | Tests zum PDF-Text weiter vorhanden (BlattTests.swift:26, 37) |
| P4 | bestanden | nachgestellt: gestellte Rechnung und Storno nicht änderbar, nicht löschbar; Menü folgt `rights` (BillingStore.swift:338) |
| P5 | bestanden (Quelltext) | keine Erinnerung für Storno und stornierte Rechnung |
| P6 | bestanden | Skript selbst ausgeführt; im grünen Lauf 51110370034 enthalten |
| P7, P8 | offen, Inhaber | ZUGFeRD-Entscheidung, echtes KI-Foto |
| P9 | bestanden | nachgestellt: beide Abläufe ergeben 149,94 |
| P10 | bestanden | nachgestellt: Entwurf wird nicht abgezogen (214,20); nach der Schlussrechnung ist der Abschlag gesperrt |
| P11 | bestanden | nachgestellt in beide Richtungen (180,00 und 214,20), Artikel werden mit angeglichen |
| P12 | bestanden | nachgestellt: neue Anschrift bleibt, zwei gleiche Namen bleiben zwei Kunden |
| P13 | bestanden | nachgestellt: zweiter Lesefehler legt zweite Sicherung an; Hinweis im Quelltext. Rest siehe K4 |
| P14 | bestanden | Fälle im Skript: gesperrt oder gültig |
| P15 | bestanden | nachgestellt: XML nach Neustart, Zahlung und Firmenwechsel gleich; gesendete Datei wird nicht überschrieben |
| P16 | bestanden | nachgestellt: Zahlung am Entwurf nicht möglich; Entwurf mit alter Zahlung nicht löschbar |

Die kleineren Punkte vom 22.12. sind ebenfalls behoben (falsche IBAN sperrt auch das PDF, Leerzeichen in der Nummer, Land wählbar, Abschläge über 100 %). Offen bleiben die Platzhalter für Name und E-Mail auf der Datenschutzseite (Inhaber).

## 3. Funktionen vorher und heute
| Funktion | Ergebnis |
|---|---|
| Rechnung, Angebot, Abschlag, Schlussrechnung, Storno, Kopie | vorhanden |
| Prüfliste, PDF, XRechnung, Zahlcode, CSV für den Steuerberater | vorhanden |
| Zahlungen, Überfälligkeit, Erinnerung | vorhanden; eigene Mahnstufen gab es nie |
| Kunden, Artikel, Aufmaß, Unterschrift, Fotos | vorhanden |
| KI-Vorschläge | zählen erst nach Übernahme, sperren vorher das Senden der Rechnung |
| Entfernt | nur toter Code einer früheren Reparatur-App (Angebotsprüfer, Reparaturplan) samt sieben Tests; zwei Tests des ersetzten Lineals |

**Verlorene Funktionen: keine gefunden.** **Tests:** 200 heute statt 120 beim letzten grünen Lauf. Kein Test zu Geld oder Recht wurde entfernt oder abgeschwächt. **Sprachen:** `check_strings.py` in Ordnung. **Datenblatt:** stimmt mit dem überein, was das Gerät verlässt (Fotos, Beschreibung, Gewerk, Sprache und Region, zufällige Gerätekennung). Rechnungs- und Kundendaten bleiben auf dem Gerät.

## 4. Neue Mängel
### N1, mittel: Ein Bau ohne KI-Adresse zeigt ein Beispiel als Ergebnis des eigenen Fotos
- **Häufigkeit:** jedes Foto in einem Bau ohne Adresse. `testflight.yml` setzt die Adresse; betroffen sind Test-Baue und ein Bau mit fehlender Einstellung.
- **Ablauf:** eigenes Foto aufnehmen → Beispiel-Positionen erscheinen mit einer kleinen Hinweiszeile → „Übernehmen“ schreibt sie in die echte Rechnung. Eine Gratis-Prüfung ist verbraucht.
- **Ursache:** HandfestApp.swift:10-13 übergibt das Beispiel immer; PhotoSuggestionView.swift:117 zeigt nur einen Hinweis und sperrt nichts; ScanFlow.swift:673 (Kern) zählt mit.
- **Lösung:** Beispiel nur für Bildschirmfotos übergeben, sonst „Auswertung noch nicht eingerichtet“ zeigen.
- **Test:** ohne Adresse und mit eigenem Foto: kein Ergebnis, keine neue Position, Gratis-Zähler unverändert.

### N2, mittel: Pflichtangabe C617.1 fehlt
- **Häufigkeit:** betrifft jede Einreichung; Apple kann den Upload beanstanden.
- **Ursache:** `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest aber Dateidaten (`AI/ResultCache.swift:41, 62, 65`) und hat keine eigene Angabe.
- **Lösung:** `NSPrivacyAccessedAPICategoryFileTimestamp` mit `C617.1` ergänzen.
- **Test:** Datei im Test lesen und beide Gründe verlangen.

### N3, mittel: Skonto widerspricht sich in der E-Rechnung
- **Häufigkeit:** Skonto ist im Handwerk üblich; trifft alle, die es in die Notiz schreiben.
- **Ablauf (nachgestellt):** Notiz „2 % Skonto bei Zahlung innerhalb von 10 Tagen.“ → in derselben XML steht zugleich „Zahlbar ohne Abzug bis 15.12.2026“. Die Prüfliste ist grün. Streit um den Abzug liegt nahe.
- **Ursache:** fester Text in XRechnung.swift:134 und 137; ein Skonto-Feld gibt es nicht. Die App verspricht es auch nirgends.
- **Lösung:** neutral „Zahlbar bis …“ schreiben. Besser: Feld für Skonto (Prozent, Tage), gleich in PDF und XML (dort als `#SKONTO#`-Zeile).
- **Test:** Notiz mit Skonto: XML enthält „ohne Abzug“ nicht; mit Feld: PDF und XML nennen dieselben Werte und bestehen die XRechnung-Regeln.

### N4, mittel: PDF nennt den Steuersatz 0 Prozent nicht
- **Häufigkeit:** jede Photovoltaik-Rechnung an Privatkunden, also Alltag bei Elektro und Dach.
- **Ablauf (nachgestellt):** Position mit 0 % → Spalte Steuer zeigt „–“, der Summenblock nur „Netto“, kein Hinweis, Prüfliste grün. Die XML nennt 0 % richtig. Bei einem Privatkunden gibt es aber nur das PDF.
- **Ursache:** LetterPDF.swift:248 behandelt 0 % wie steuerfrei; `DocumentSums` zeigt nur Sätze der Art „normal“. § 14 Abs. 4 Nr. 8 UStG verlangt den Steuersatz.
- **Lösung:** „0 %“ in der Spalte, Zeile „MwSt. 0 %: 0,00 €“ und Hinweis „§ 12 Abs. 3 UStG“.
- **Test:** PDF-Text mit 0 % allein und gemischt mit 19 % enthält „0 %“ in Position und Summe.

### N5, mittel: Abschlag vor der Arbeit trägt ein erfundenes Leistungsdatum
- **Häufigkeit:** jede Anzahlung vor Arbeitsbeginn.
- **Ablauf (nachgestellt):** Angebot → Abschlag 30 % → Leistungsdatum ist automatisch der Rechnungstag. PDF und XML behaupten damit eine Leistung, die noch nicht erbracht ist. Leeren lässt sich das Feld nicht, die Prüfliste ist grün.
- **Ursache:** BillingStore.swift:719 (`offer.serviceDate ?? date`); DocumentEditorView.swift:597 füllt ein leeres Feld wieder.
- **Lösung:** bei Abschlägen „Leistung voraussichtlich im …“ oder „Leistung noch nicht erbracht“ statt eines festen Tages. Wortlaut dem Steuerberater zeigen (UStAE 14.8).
- **Test:** neuer Abschlag trägt kein Leistungsdatum von heute, PDF und XML nennen dieselbe Angabe, XML bleibt gültig.

### N6, mittel: Alter Entwurf geht mit altem Datum hinaus und ist sofort überfällig
- **Häufigkeit:** immer, wenn ein Entwurf liegen bleibt; der Schaden wächst mit den Tagen.
- **Ablauf (nachgestellt):** Entwurf vom 1.12., gesendet am 28.12. → Rechnungsdatum 01.12., fällig 15.12., Zustand sofort „überfällig“. Die App bietet dann gleich „Kunden erinnern“ an. Das Ausstellungsdatum stimmt nicht. Von Hand lässt es sich ändern, die Seite „Senden“ zeigt es nur an und warnt nicht.
- **Ursache:** `markSent` (BillingStore.swift:546) übernimmt das alte Datum ohne Rückfrage; die Prüfliste kennt den Fall nicht.
- **Lösung:** vor dem Senden fragen: „Rechnungsdatum auf heute setzen?“, Fälligkeit wandert mit.
- **Test:** Entwurf 27 Tage alt: Rückfrage erscheint; nach „Ja“ Datum heute, Fälligkeit heute plus Zahlungsziel, nicht überfällig.

### Kleine Mängel
| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | Angebot mit schon gesendetem Abschlag lässt sich ohne Warnung löschen (nachgestellt). Danach kennt keine Schlussrechnung den Abschlag mehr. Selten, dann aber teuer | Löschen sperren oder deutlich warnen; Test: Angebot mit gesendetem Abschlag bleibt |
| K2 | CSV für den Steuerberater enthält Entwürfe mit vollem Betrag, nur die Statusspalte sagt es (nachgestellt) | Entwürfe weglassen; Test: CSV ohne Entwurf |
| K3 | Storno-XML sagt „Zahlbar ohne Abzug bis …“ und nennt die eigene IBAN | beim Storno weglassen; Test: kein „Zahlbar“ bei Typ 381, Regeln weiter bestanden |
| K4 | Nach beschädigter Datei darf eine früher vergebene Nummer von Hand wieder eingetragen werden, Prüfliste grün (nachgestellt). Die automatische Nummer macht richtig weiter | Prüfliste gegen alle je benutzten Nummern; Test: alte Nummer gesperrt |
| K5 | „Alle Daten löschen“ beginnt wieder bei 001, ohne das zu sagen. Es rät zum Sichern, bietet aber nur das Teilen einzelner Belege | letzte Nummer nennen, Sammel-Ausgabe aller PDF und XML; Test: Text nennt die Nummer |
| K6 | Eigene Nummernformate werden nicht fortgeführt, es kommt immer RE-JAHR-NNN | letztes Format weiterzählen; Test mit „2026/17“ |
| K7 | Nur ein Leistungstag, kein Zeitraum | Feld „bis“; Test: Zeitraum in PDF und XML |
| K8 | Sehr lange Texte im PDF: Eine Position höher als eine Seite oder ein Absatz über 300 Punkte läuft in die Fußzeile (LetterPDF.swift:84, 141). Nur gelesen | Absätze über Seiten teilen; Test: letzter Satz steht im PDF-Text und über der Fußzeile |
| K9 | Leeres Angebot ohne Firma, Kunde und Position gilt als sendbar (nachgestellt) | mindestens Firma und eine Position verlangen; Test dazu |
| K10 | Nach dem Wechsel zum Kleinunternehmer zeigt ein schon gesendetes Angebot neue Beträge mit altem Briefkopf (nachgestellt) | Firma beim Angleichen mitziehen; Test: beide passen zusammen |

## 5. Ohne Befund
- Nummern: in allen Zufallsfällen einmalig. Storno hat eine eigene Nummer; gestellte Nummern werden nie neu vergeben. Wird ein mittlerer Entwurf gelöscht, bleibt eine Lücke; verlangt ist nur „einmalig“.
- Überzahlung gilt als bezahlt, Teilzahlung ändert die gesendete Datei nicht.
- Löschtext weist auf die Aufbewahrungspflicht hin, Mitteilungen zeigen weder Namen noch Betrag.

## 6. Nicht prüfbar
- **Wartet auf Mac-Lauf:** Übersetzen der ganzen App und alle 200 Tests zu diesem Stand.
- **Wartet auf Fotos:** Aussehen des PDF, lange Texte und Sonderzeichen auf dem Blatt, Umbruch der Mengenspalte, neue Bezahlseite, große Schrift.
- **Wartet auf Gerät oder Inhaber:** Mail-Versand, Mitteilungen, Wiederherstellen aus dem iPhone-Backup, echtes KI-Foto, Angaben auf der Datenschutzseite.
- Die KoSIT-Ablagen auf GitHub sind von hier gesperrt; ersatzweise liefen das beiliegende Regelwerk und die beiden Prüfer oben.

---

# 28.12., Funktion nach Lauf 1 und 2
Nachprüfung von N1–N6, K1–K10 und dem neuen Skonto beim Zahlungseingang. Nur Funktion, keine Design-Noten, kein App-Code geändert.

| Stand | Commit | Beleg |
|---|---|---|
| Geprüft | `136255d8d` (`claude/handfest-erechnung`) | Quelltext der Änderungen gelesen, Rechnungs-Code auf Linux übersetzt, eigene Zufallsbelege |
| Verglichen mit | `f82096f29` | Abschnitt „28.12., Funktion nach Umbau“ |
| Mac | CI 52212204951 | beim Nachsehen noch im Bau; Übersetzungen und Proxy grün. **Bau und App-Tests noch ohne Ergebnis** |

**Urteil: fast bestanden, ein neuer mittlerer Mangel (M1).** N1–N6 und K1–K10 sind behoben, K6 mit einem kleinen Rest. Alle Beträge stimmen auf den Cent. Offen ist ein Knopf: Nach Ablauf der Skontofrist bucht „Als bezahlt markieren“ ohne Rückfrage den vollen Betrag, auch wenn der Kunde rechtzeitig mit Abzug gezahlt hat.

## 1. Rechnen
- **Eigene Zufallsbelege:** 3000 Aufträge, 7167 Belege (2979 Abschläge, 1753 Schlussrechnungen, 1247 Rechnungen, 1188 Stornos). Alle Steuerarten, gemischte Sätze, Rabatt, Skonto 1–10 %, bis zu vier Vorgänge je Rechnung: Teilzahlung, Skonto, Rest anerkennen oder offen lassen, Zahlung löschen. Tageszeiten 0:59, 12:59 und 23:59 Uhr. 1814 Belege endeten mit Skonto.
- **Ergebnis, in Python unabhängig nachgerechnet: 0 Abweichungen.** Geprüft: bezahlt + Skonto + offen = Rechnungsbetrag; Skonto je Steuersatz anteilig verteilt (weniger als 1 Cent neben dem genauen Anteil) mit richtiger Steuer; Summenblock, XML und CSV gleich; nach Löschen einer Zahlung kein übrig gebliebenes Skonto; bei Storno keins.
- **Regeln:** alle 7167 XML bestehen Schema, EN 16931 und XRechnung 3.0.2. Bei Belegen ohne Leistungstag kommt nur der Hinweis BR-DE-TMP-32, kein Fehler. Das Skript des Bauers wiederholt: 23 Beispiele und 17 Grenzfälle gültig, 13 gesperrt.
- **Skonto in der Schlussrechnung:** Ohne Basisbetrag gilt der Satz laut Bundes-Anleitung und Peppol-Regel DE-R-018 für den fälligen Betrag. So rechnet die App auch.

## 2. Schlussrechnung nach einem mit Skonto bezahlten Abschlag
Beispiel nachgestellt: Auftrag 11.900,00 €, Abschlag 3.570,00 €, davon 2 % Skonto = 71,40 €, bezahlt 3.498,60 €.

| Frage | Ergebnis |
|---|---|
| Restforderung | 8.330,00 €. **Richtig:** Der Kunde zahlt zusammen 11.828,60 €, also Auftrag minus Skonto. Zöge die App nur die 3.498,60 € ab, verlangte sie das Skonto zurück |
| Steuer des Handwerkers | 1.330,00 € aus der Schlussrechnung + 558,60 € aus dem Abschlag (570,00 − 11,40) = 1.888,60 €. **Richtig**, das sind genau 19 % vom gezahlten Netto |
| Voraussetzung | Die Minderung von 11,40 € muss gemeldet werden. Sie steht getrennt in Übersicht und CSV |
| Darstellung | Das Blatt sagt „abzüglich Abschlagsrechnung“ mit dem gestellten Betrag, nicht „erhalten“. Das stimmt. Den Wortlaut dem Steuerberater zeigen |

## 3. Alte Mängel
| Nr. | Stand | Beleg |
|---|---|---|
| N1 | behoben (Quelltext) | Beispiel nur in der Entwicklerfassung für Bildschirmfotos; sonst Fehler „nicht eingerichtet“ vor dem Zählen (AnalysisClient.swift:111) |
| N2 | behoben | C617.1 steht in der Datei |
| N3 | behoben, nachgestellt | Feld: XML mit `#SKONTO#`-Zeile und gleichem Betrag im Satz. Nur Notiz: neutral „Zahlbar bis“ und Hinweis vor dem Senden |
| N4 | behoben, nachgestellt | „0 %“ in Spalte und Summe, Grund § 12 Abs. 3 UStG |
| N5 | behoben, nachgestellt | kein erfundenes Datum, XML sagt „noch nicht erbracht“ |
| N6 | behoben, nachgestellt | Entwurf vom 1.12. wird auf 28.12. gesetzt, fällig 11.01.; Rückfrage selbst nur gelesen |
| K1 | behoben, nachgestellt | nicht löschbar; nach Storno des Abschlags wieder löschbar |
| K2, K3 | behoben, nachgestellt | keine Entwürfe in der CSV; Storno-XML ohne „Zahlbar“ und ohne IBAN |
| K4 | behoben, nachgestellt | auch „2026/17“ aus beschädigter Datei bleibt gesperrt |
| K5 | behoben (Quelltext) | Löschtext nennt die Nummer; die ZIP-Datei selbst entsteht nur auf dem iPhone |
| K6 | behoben bis auf R1 | „2026/17“ → „2026/18“, im neuen Jahr „2027/1“ |
| K7 | behoben | Zeitraum in PDF-Angaben und XML; rückwärts gesperrt |
| K8 | behoben (Quelltext) | Texte laufen über Seiten; fertiges PDF ungesehen |
| K9, K10 | behoben, nachgestellt | leeres Angebot gesperrt; Angebot und Briefkopf passen zusammen |

## 4. Neue Mängel
### M1, mittel: Nach der Skontofrist bucht „Als bezahlt markieren“ still den vollen Betrag
- **Häufigkeit:** Alltag. Wer seine Kontoauszüge erst einige Tage später durchgeht, trifft genau diesen Fall.
- **Ablauf (Buchung nachgestellt, Knopf gelesen):** Rechnung 214,20 € vom 1.12., 2 % Skonto bis 11.12. Der Kunde überweist am 9.12. richtig 209,92 €. Am 14.12. tippt der Nutzer auf den Hauptknopf „Als bezahlt markieren“ → die App bucht 214,20 € und feiert „hat bezahlt“.
- **Folge:** 4,28 € Eingang, den es nie gab. „Eingegangen“, CSV und Steuer sind zu hoch, das Skonto fehlt. Aufmerksame Nutzer können es rückgängig machen.
- **Ursache:** DocumentEditorView.swift, `markPaid` und `PaymentsView`, sowie das Menü in InvoiceListView.swift fragen nur, solange `skontoOffer(on: .now)` etwas liefert. Der Bauer nennt das eine Entscheidung; `testAfterTheTermMarkPaidTakesTheFullAmount` hält es fest.
- **Lösung:** bei jeder Rechnung mit vereinbartem, noch nicht gewährtem Skonto fragen, auch nach der Frist: „Voller Betrag 214,20 €“, „Mit Skonto 209,92 €“, „Anderer Betrag oder Tag“.
- **Test:** Rechnung mit Skonto, drei Tage nach der Frist: Die Frage erscheint; „Mit Skonto“ ergibt bezahlt 209,92, Skonto 4,28, offen 0,00. Ohne vereinbartes Skonto weiter keine Frage.

### Kleine Mängel
| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| R1 | Eigenes Format „Nummer/Jahr“ zweistellig: Auf „26/26“ folgt „26/27“ statt „27/26“, weil die erste 26 als Jahr gilt (nachgestellt; `Numbering.next`). Die Nummer bleibt einmalig, sieht aber nach 2027 aus | Stelle des Jahres aus früheren Nummern ableiten; Test: „25/26“, „26/26“ → „27/26“ |
| R2 | Übersicht zählt Skonto und Eingang nach Zahltag, die CSV nach Rechnungsdatum. Beides steht nirgends. Rechnung vom 28.12.2026, bezahlt am 4.1.2027: Übersicht 2027, CSV 2026 (nachgestellt). Die Spalte „Bezahlt am“ hilft, eine Summe der CSV weicht aber ohne Erklärung ab | „nach Zahltag“ in die Übersicht, „nach Rechnungsdatum“ in den CSV-Text; Test: beide Texte in 8 Sprachen |

## 5. Frist und Tests
- **Frist:** Der letzte Tag gilt bis 23:59 Uhr, ab 0:01 Uhr des Folgetags nicht mehr. Feiertage und Wochenenden verschieben nichts. In Berlin, New York und Tokio gleich; nur bei Reisen bis Neuseeland verschiebt sich die Grenze um einen Tag, ohne Belang.
- **Geänderte Tests: nicht abgeschwächt.** Zwei CSV-Tests kennzeichnen ihre Rechnungen als gesendet, passend zu K2. Die übrigen Zahlen steigen nur (17 → 23 Beispiele, 22 → 30 Grenzfälle). Kein Test entfernt, 242 statt 200.
- **Sprachen:** `check_strings.py` in Ordnung. **Datenblatt:** um CSV ohne Entwürfe und ZIP ergänzt, stimmt. **Verlorene Funktionen:** keine.

## 6. Nicht prüfbar
- Bau und Tests der App bis zum Ende von Lauf 52212204951.
- **Wartet auf Fotos:** fertiges PDF mit langen Texten, Skonto-Feld, Zeitraum, Datumsfrage, Zahlungsfragen.
- **Wartet auf Gerät oder Inhaber:** ZIP-Datei, Mail, Mitteilungen, ZUGFeRD (P7), echtes KI-Foto (P8), Name und E-Mail auf der Datenschutzseite.

---

# 28.12., Funktion nach Lauf 3
Kurze Nachprüfung von M1, R1, R2, dem geänderten Test und neuen Fehlern. Nur Funktion, kein App-Code geändert.

| Stand | Commit | Beleg |
|---|---|---|
| Geprüft | `399f05237` (`claude/handfest-erechnung`) gegen `136255d8d` | Änderungen gelesen, Rechnungs-Code auf Linux übersetzt, eigene Zufallsfolgen |
| Mac | CI 52215147244 (Prüfzweig `claude/pruef-handfest3`) | **offen**, beim Nachsehen in der Warteschlange. Der Lauf davor (52212204951) wurde beim Bau abgebrochen, ohne Ergebnis |

**Urteil: Funktion bestanden.** M1 und R2 sind behoben, R1 bis auf einen kleinen Rest. Kein schwerer, kein mittlerer Mangel offen, zwei kleine. Vor der Freigabe muss der Mac-Lauf grün sein.

## 1. Nachgeprüft
| Nr. | Stand | Beleg |
|---|---|---|
| M1 | behoben | Alle Wege zum Bezahlen gelesen (Hauptknopf, Menü, Liste, Zahlungsblatt): Bei vereinbartem Skonto kommt immer erst die Auswahl „Voller Betrag“, „Mit Skonto“ oder „Anderer Betrag“ mit Zahltag. Nichts ist vorausgewählt, „Sichern“ ist bis zur Wahl gesperrt. Ein stehen gebliebener Rest wird nicht mehr als Geld gebucht |
| R1 | behoben, Rest siehe R3 | „24/26“ läuft über „26/26“ zu „27/26“ und im neuen Jahr zu „1/27“. Bei „26/26“ ohne Vorgänger fragt die App einmal; die Antwort gilt auch nach Neustart, Storno und Jahreswechsel |
| R2 | behoben | „nach Zahltag“ in der Übersicht, „Rechnungsdatum“ in der CSV, dazu ein Satz zur Abweichung. Texte in allen 8 Sprachen vorhanden, `check_strings.py` in Ordnung |

## 2. Rechnen
- **Zahlungen:** 3000 Aufträge, 7276 Belege, 1394 davon mit Skonto. Gemischt: Auswahl im Blatt, in und nach der Frist, Teilzahlung, kleiner Rest anerkannt oder offen, Zahltag geändert (auch ins nächste Jahr), Zahlung gelöscht, Storno. In Python nachgerechnet: **0 Abweichungen.** Rest, Umsatz und Umsatzsteuer stimmen, je Steuersatz und in der CSV.
- **Jahre:** Eingang 2026 plus 2027 ergibt immer alle Zahlungen, das Skonto beider Jahre immer den ganzen gewährten Abzug.
- **Zahltag ändern** ändert weder Beträge noch die gestellte Rechnung.
- **Nummern:** 18 eigene Formate, je 140 weitere Rechnungen über zwei Jahreswechsel, alle Antworten durchgespielt: **keine doppelte Nummer**, nie mehr als eine Frage.

## 3. Geänderter Test
`testAfterTheTermMarkPaidTakesTheFullAmount` heißt jetzt `testAfterTheTermTheAppStillAsks`. Die neue Erwartung ist richtig, denn die alte schrieb den Mangel M1 fest. Der volle Betrag nach der Frist bleibt mitgeprüft, neu sind Skonto nach der Frist und „ohne Vereinbarung keine Frage“. **Nicht abgeschwächt**, kein Test entfernt, fünf neue. Welche Knöpfe das Blatt öffnen, prüft kein Test.

## 4. Kleine Mängel
| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| R3, klein | Eigenes Format ohne einzelne Jahreszahl: Auf „A-12-25“ folgt richtig „A-12-26“, dann aber „A-13-26“ statt „A-12-27“. Ebenso „2612-26“ → „2613-26“ (nachgestellt). **Eingestuft als klein:** seltenes Format, tritt nur auf, wenn der Zähler die Jahreszahl erreicht. Die Nummer bleibt einmalig, ist sichtbar und änderbar | Hatte die frühere Nummer im selben Format an dieser Stelle kein Jahr, ist es auch jetzt keins (`Numbering.yearGroups`). Test: nach „A-12-25“, „A-12-26“ folgt „A-12-27“; „24/26“ bleibt wie heute |
| R4, klein | Steht Skonto nur frei in der Notiz, fragt die App beim Bezahlen nicht und bucht den vollen Betrag (nachgestellt). Vor dem Senden weist sie auf das Feld hin, darum nur klein. Betrifft auch Rechnungen aus der Zeit vor dem Feld | Bei Skonto in der Notiz statt der Ein-Tipp-Buchung das Zahlungsblatt öffnen. Test: Notiz mit Skonto, „Als bezahlt markieren“ bucht nicht sofort |

## 5. Gelesen, nicht übersetzt
Zahlungsblatt, Nummernfrage und Datumsfelder: keinen Typ- oder Schreibfehler gefunden, die Schreibweise hat der Swift-Übersetzer auf Linux bestätigt. Ob die Ansichten auf dem Mac bauen, zeigt erst der Lauf. **Wartet auf Fotos:** Auswahl im Zahlungsblatt, Datumsfeld neben langer Notiz, längere Zeilen der Übersicht bei großer Schrift. Alles Übrige aus dem vorigen Abschnitt bleibt offen (Gerät, Mail, ZIP, P7, P8, Datenschutzseite).
