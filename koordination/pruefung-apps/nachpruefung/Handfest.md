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
