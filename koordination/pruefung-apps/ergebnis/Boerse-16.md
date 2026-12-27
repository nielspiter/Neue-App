# Boerse (Belego), Runde 16: Baubericht
Zweig `claude/boerse-leitbild`, Programmstand d7b265002. Kern, Texte und Bildschirmaufbau unverändert, der Fotolauf von Runde 15 bleibt verwendbar. Funktion und Noten entscheidet die Nachprüfung.

## Befunde
- **M1, Ursache:** In „Ausgeführt : 29 St.  Kurswert : 751,68 EUR“ nahm der Leser die Zahl hinter „St.“. Mit Land Schweiz fiel das nicht auf, weil ohne Umrechnungskurs niemand mehr nach der Stückzahl fragte.
  **Leser:** Die Zahl vor „St.“ zählt. „Summe St. N“ zählt vor den Teilausführungen. Ziffern aus ISIN und WKN sind nie eine Stückzahl.
  **Rückfrage:** Fehlt der Umrechnungskurs und passt Stück × Kurs in der gedruckten Währung nicht (mehr als 10 % daneben), oder ist die Zahl ein Nennwert in Geld, wird die Stückzahl gefragt. Steht dieselbe Zahl als Geldbetrag auf dem Beleg, schlägt die App sie nicht vor.
- **Abweichung von der Testvorgabe zu M1:** Beim Beleg „20 St., Kurs 25,00 EUR, Kurswert 500,00 EUR“ mit Franken bleibt die Stückzahl nicht leer, sondern es steht 20 da, ohne Frage. Sie ist richtig gelesen und geht in Euro auf. Den leeren Fall ohne Vorschlag prüft ein eigener Beleg, dessen Stückzahl der Leser nicht findet.
- **M2:** „EURUSD 1,0850“ wird wie „EUR/USD“ gelesen. Ein Kurs ohne Paar neben einer dritten Währung wird weiter nicht verwendet, die App sagt jetzt aber „nicht sicher gelesen“ statt „fehlt“.
- **K1-Rest:** Bei „EUR/CHF 0,9400 EUR/USD 1,0850“ bekommt jedes Paar seinen Kurs. Ist die Zuordnung nicht eindeutig, fragt die App.
- **K2-Rest:** Der Betrag der Zeile „Summe St. …“ zählt zu den fremden Beträgen; wer 42.720,00 GBP als Euro einträgt, wird gewarnt.

## Tests
- Neu `RundeSechzehnTests.swift`, 8 Tests. 7 scheitern gegen ba90dc176, der achte ist die Gegenprobe (bewiesene Stückzahl bleibt ohne Frage).
- **Nicht alle 20 Musterbelege stehen als Test im Repo**, weil es fremde Belege sind: Die Tests haben 7 erfundene Belege in den dort vorkommenden Schreibweisen und 2 Anleihen, je mit Euro und Franken. Die echten 20 sind lokal nachgerechnet.
- **2.882 Musterbelege, alt gegen neu:** Deutschland und Österreich je 55 anders, Schweiz 66.
- **Kauf und Verkauf, verglichen mit den Stückzahlen aus den Testdaten von Portfolio Performance (977 Belege):**

| | Deutschland vorher | nachher | Schweiz vorher | nachher |
|---|---|---|---|---|
| richtig, ohne Frage | 564 | 595 | 593 | 621 |
| falsch, ohne Frage | 16 | 13 | 46 | 9 |
| falsch vorgeschlagen | 46 | 13 | 15 | 15 |

- **Vier Belege werden mit Land Schweiz jetzt gefragt, obwohl die Stückzahl stimmt:** DZ Bank Kauf05, Targobank Kauf01 und Kauf02, Easybank Steuerkorrektur01. Dort passen Stück, Kurs und Betrag der anonymisierten Vorlage selbst nicht zusammen. Die richtige Zahl steht als Vorschlag da. In Deutschland wird kein richtiger Beleg schlechter.
- Lokal 62 Tests: 8 Fehlermeldungen in 3 älteren Tests, dieselben wie vor der Änderung, weil dort die Texte der App fehlen. Tests mit Oberfläche laufen lokal nicht.
- `check_strings.py`: „Übersetzungen OK“.

## Läufe
- Commit steht für den Mac bereit. Danach ein GitHub-Lauf; **noch keiner gestartet**.

## Offen
- 13 (Deutschland) und 9 (Schweiz) Belege mit falscher Zahl ohne Frage gab es schon vorher: Kontoauszüge, Sammelbelege, Anleihen. In Deutschland steht bei vier ING-Anleihen der Nennwert als Stückzahl; Portfolio Performance teilt ihn durch 100.
- flatex-DEGIRO Verkauf01: Der Leser errechnet als Umrechnungskurs 1,0 statt 1,045. Die Warnung vor dem Dollarbetrag bleibt dort aus. Schon vor dieser Runde so, der Eurobetrag wird richtig gelesen.
- Nicht geprüft: echtes iPhone, echte Kamerafotos.
