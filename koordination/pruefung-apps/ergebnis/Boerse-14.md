# Boerse (Belego), Runde 14: Baubericht
Zweig `claude/boerse-leitbild`, Programmstand 688833bc2, Fotosatz e1b6e10e9 (154 Bilder). Kern unverändert. Funktion und Noten entscheidet die Nachprüfung.

## Befunde
- **J1 Umrechnung:** Der Leser merkt sich zu jedem umgerechneten Wert die gedruckten Beträge und den Kurs, mit dem gerechnet wurde. Die Rückfrage zeigt beides: „Umgerechnet: 30,00 USD ÷ 1,1348 = 26,44 €. Bitte 30,00 USD und den Kurs 1,1348 mit dem Beleg vergleichen.“ Unter dem Blatt steht „Beleg in USD. Umgerechnet in EUR mit dem Kurs 1,1348 vom Beleg.“ Steht der Betrag nirgends einzeln, heißt es „50 × 0,51 USD ÷ 1,1348 = 22,47 €“.
  Trägt jemand die Dollarzahl ein (Betrag, Summe, Kurs, Gebühr, Steuer, Quellensteuer), warnt die Seite: „Bruttobetrag: 25,50 ist der Betrag in USD. Bitte den Betrag in EUR eintragen.“ Auch ohne Umrechnungskurs. Die Warnung steht rot direkt über „Speichern“, auch ohne Rollen (bei größter Schrift am Ende der Seite). Es ist keine Sperre: „Speichern“ bleibt möglich.
  **H4 bleibt behoben:** Die Rechnung zeigt, wie die App gerechnet hat, behauptet aber nicht, dass der Beleg den Kurs so meint.
- **J2 Abzüge:** „Abwicklungskosten“ gilt als Gebühr. Gehen die gelesenen Abzüge nicht auf, sagt es schon die Rückfrage mit beiden Summen. Gibt es einen Vorschlag, steht kein zweiter, anderer Wert in der Zeile.
- **J3** „Keine Quellensteuer“ bestätigt auch eine Null, die schon dasteht.
- **J4 nachgestellt:** kaputte Steuerseite, „vor Steuern“ unlesbar, falsche Gebühr: Es kam „Mit Gebühren und Steuern ergibt das …“, obwohl die Steuer nicht mitzählte. Jetzt „Vor Steuern ergibt das …“.
- **Betrag neben dem Namen:** Neben dem Band ist der rechte Rand der Zeile 6 Punkte schmaler. Reserve 6,6 statt 0,6 Punkte, mehr als ohne Band (5,6). Was ohne Band daneben steht, bleibt es auch mit Band. Grenze: Ab rund 110.000 € stehen die Beträge auf dem 320er iPhone unter den Namen, dann aber mit und ohne Band gleich, ohne Springen.

## Tests
- Neu `RundeVierzehnTests.swift`, 9 Tests. J2, J3 und J4 scheitern nachweislich, wenn man die Änderung herausnimmt (4 Tests, lokal nachgebaut). Die Tests zu J1 und zur Zeile fragen neue Funktionen ab, die es vorher nicht gab.
- **2.882 öffentliche Musterbelege, alt gegen neu, je Euro und Franken:** in Euro nur 5 Belege anders, alle durch „Abwicklungskosten“: DKB Verkauf06, DAB Verkauf02 und 03 jetzt ohne Frage; Trade Republic ipo01 liest die Gebühr; Postbank Kauf01 fragt weiter. Kein Wert schlechter.
- Von den 595 Belegen mit Fremdwährung zeigt keiner mehr einen umgerechneten, offenen Wert ohne Herkunft. Alle 18 Belege mit unbewiesener Kursrichtung und gefüllten Beträgen (der Fall J1) nennen jetzt die Umrechnung.
- 3 neue Texte in 8 Sprachen, `check_strings.py` „Übersetzungen OK“; nicht von Muttersprachlern gegengelesen.

## Läufe
- CI 52132244868 **rot**: 1 von 230 Tests. Mein eigener neuer Test tippte „19,90“, der Simulator läuft englisch und liest dort 1.990. Test schreibt Beträge jetzt in der Schreibweise des Geräts, Erwartung unverändert; lokal in Deutsch, Englisch und Schweizer Französisch geprüft.
- CI 52137288139 selbst abgebrochen, stand nur in der Schlange (Warnung in den Fuß gesetzt).
- **CI 52151779747 grün, 230 Tests, 0 Fehler**, Programmstand 688833bc2. Kern-Tests übersprungen, Kern unverändert.
- **Fotolauf 52132447434 grün, 154 Bilder**, alle in Übersicht und rund 10 groß angesehen: kein sichtbarer Fehler. Neu ist `4c-pruefen-dollar-offen`; auf dem 320er iPhone stehen alle Beträge neben den Namen.
- **Fotosatz nicht ganz einheitlich:** `12-320-pruefen-unsicher` stammt aus dem Fotolauf von Runde 13 (52118204789), im neuen war es mitten im Öffnen aufgenommen. Die Fotos zeigen Stand 69b6a685e, also ohne die später in den Fuß gesetzte Warnung.

## Offen
- Die Warnung vor Beträgen in fremder Währung ist getestet, aber auf keinem Foto zu sehen.
- Nicht gebaut aus Design Runde 12: Marker auf den Endbetrag (P1-D2, Rest), schrittweises Band beim Lesen (P2-D3), größerer Hauptknopf bei größter Schrift (P2-D4), Marker in den Erträgen (P3-D2).
- Nicht geprüft: echtes iPhone, echte Kamerafotos, Bewegung (nur Standbilder).
