# Gruenteller: nicht bestanden (0 schwer / 1 mittel / 1 klein)
Unterschied 6043e61d9 → 7b174f2d1.
- FM1 überwiegend erfüllt: Zutat aus der Tabelle ergänzen, Stufen rechnen sofort neu, unabhängig vom Mengen-Regler, ohne neue Auswertung. Jodsalz, angereicherter Drink und Leinöl setzen den vorhandenen Haken statt doppelt zu zählen. Ergänzte Algen machen Jod „unklar“. Tests prüfen die Wirkung.
- FM2 erfüllt: „Seit wann vegan“ und die Seite ohne Frage sind weg, alte Ziele laden weiter, Preis steht auf der letzten Frage.

## Mängel
1. **mittel**: „Zahlen zeigen“ widerspricht der Stufe bei ergänzten Zutaten.
   Beleg: `Sources/Views/PlateResultView.swift`, `numbersText` (ab Zeile 367) kennt nur die Haken (`PlateExtra.total(extras)`) und `b12Confirmed`, nicht `added`. Betrifft Calcium, Omega-3, Jod und B12.
   Ablauf A: Zutat ergänzen → Hefeflocken mit B12 (1,5 µg) → bei 4 µg Tagesziel Stufe „viel“ mit Grund „Hefeflocken“ → Zahlen zeigen → „keine Zahl: auf einem Foto nicht zu sehen“.
   Ablauf B: Haken „angereicherter Drink“ (240 mg Calcium) und Sojajoghurt (180 mg) ergänzen → Zahl nennt nur 240 mg, gezählt werden 420 mg. Kein Test deckt die Zahlenzeile ab.
2. **klein**: Update mitten im Fragebogen überspringt eine Frage. Gespeichert wird nur die Nummer (`Sources/Views/PlateQuestions.swift`, `indexKey`); „since“ stand in der Mitte (hinter Schwangerschaft).
   Ablauf: Frau ist bei „Ergänzungen“ (Nummer 5), Update, weiter bei „Gewohnheiten“ → Ergänzungen bleiben leer, die App meldet B12-Lücken trotz Tablette. Wer beim B12-Rhythmus war, bekommt „täglich“ statt „wöchentlich“. Alter, Gewicht und Schwangerschaft sind nicht betroffen.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht.


## Nachkontrolle der Korrektur (a9fd73ced): bestanden (0 schwer / 0 mittel / 0 klein)
- Mittel 1 behoben: „Zahlen zeigen“ zählt ergänzte Zutaten mit (`PlateMath.ownAmount`), für Calcium, Omega-3, Jod und B12. Hefeflocken nennen jetzt 1,5 µg, Drink und Joghurt zusammen die gezählte Menge; der Text sagt „angehakt oder ergänzt“.
- Klein 2 behoben: Alte Fragenummern werden umgerechnet, neue tragen ein Merkzeichen; keine Frage fällt aus (für Frau und Mann über alle alten Nummern getestet).
- Texte in 8 Sprachen richtig. Nur am Quelltext geprüft, nichts übersetzt oder ausgeführt.
