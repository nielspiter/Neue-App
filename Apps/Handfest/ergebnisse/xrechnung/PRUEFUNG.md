# Prüfung der E-Rechnungen (XRechnung 3.0.2, Syntax CII) – 22.12.2026

Regelwerk: amtliche Prüfkonfiguration XRechnung der KoSIT (Fassung v2026-08-31): Schema CII D16B, Regeln EN 16931 (CEN 1.3.16),
Regeln XRechnung 3.0.2. Ausgeführt mit Saxon-HE 12.5 und xmllint; Herkunft und Prüfsummen: `qa/regelwerk/QUELLEN.md`.
Der Bauschritt nutzt das Regelwerk der KoSIT über Saxon. Am 30.12.2026 lief zusätzlich ihr Prüfprogramm selbst
(KoSIT Validator 1.6.3, `qa/amtlich-pruefen.sh`): alle 23 Beispiele und 17 zugelassenen Grenzfälle angenommen, 0 abgelehnt. Einziger
Hinweis: BR-DE-TMP-32 (Stufe „information“) bei `abschlag` und `storno-abschlag`, weil ein Abschlag vor der Arbeit kein Leistungsdatum hat.
Die Dateien entstehen mit dem echten Speicher der App (`Tests/EInvoiceCases.swift`: Umwandeln, Abschlag, Storno).

Nachprüfen: `bash Apps/Handfest/qa/e-rechnung-pruefen.sh` (Mac), unter Linux `SWIFTC=<swiftc>` davor.
Derselbe Befehl läuft als Bauschritt vor den Tests (`project.yml`, Ziel HandfestTests): Eine ungültige Datei macht den Lauf rot.

| Datei | Fall | Ergebnis |
|---|---|---|
| standard | 19 % und 7 %, Leistungsdatum, Zahlungsziel, IBAN | gültig |
| rabatt-teilzahlung | 3 % Rabatt, Teilzahlung | gültig |
| kleinunternehmer | § 19 UStG ohne USt-IdNr. | gültig |
| storno | Stornorechnung (381) zur Standardrechnung | gültig |
| kunden-email-ergaenzt | erst ohne E-Mail gesperrt, dann ergänzt | gültig |
| par13b | § 13b mit USt-IdNr. des Kunden | gültig |
| abschlag | Abschlag 30 % (875): 54,00 + 10,26 = 64,26 | gültig |
| schlussrechnung | 180,00 + 34,20 = 214,20; Abschlag 64,26; Rest 126,00 + 23,94 = 149,94 | gültig |
| schlussrechnung-zwei-abschlaege | 19 % und 7 %, 2,5 % Rabatt, zwei Abschläge, eine Zahlung; offen 396,72 | gültig |
| schlussrechnung-par13b | § 13b, Abschlag 90,00 von 180,00 | gültig |
| storno-schlussrechnung | hebt genau 149,94 auf | gültig |
| storno-par13b | § 13b | gültig |
| abzug-sonderzeichen | negative Position, Umlaute, Steuerzeichen, `<&>` | gültig |
| kopie-schlussrechnung | Schlussrechnung storniert und kopiert: zieht 64,26 weiter ab, offen 149,94 | gültig |
| abschlag-vor-kleinunternehmer | Abschlag mit 19 %, danach § 19: 180,00 − 64,26 = 115,74 | gültig |
| abschlag-vor-regelbesteuerung | Abschlag ohne Steuer 54,00, danach 19 %: offen 160,20 | gültig |
| kunde-oesterreich | Kunde mit Land AT und USt-IdNr. ATU… | gültig |

Dazu 22 Grenzfälle (`EInvoiceCases.edgeCases`): 13 sind gültig, 9 sperrt die Prüfliste der App, zum Beispiel eine USt-IdNr. mit
einem Land, das es nicht gibt, oder Felder nur aus unsichtbaren Zeichen.

Gegenproben, die durchfallen müssen (sonst wird der Lauf ebenfalls rot): falsche Summe (BR-CO-16), falsches Element (Schema),
ohne E-Mail des Kunden (PEPPOL-EN16931-R010), § 13b ohne USt-IdNr. des Kunden (BR-AE-02). Alle vier zu Recht abgelehnt.

Mehrere Abschläge: CII D16B erlaubt nur einen Verweis auf eine frühere Rechnung, darum steht jeder Abschlag mit Nummer, Datum,
Netto und Steuer zusätzlich als Textzeile in der Datei; die Summe steht in `TotalPrepaidAmount`.

Keine rechtliche Zusage: Die Dateien entsprechen den Prüfregeln; steuerliche Fragen klärt der Steuerberater.
