# Ketoblick – Gegenprüfung (e6d8f043c → 8102bcd53)
**Nicht bestanden** · schwer 0 / mittel 1 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (Körperangaben freiwillig): Kette stimmt. Alle Schutzfragen bleiben, alte Pläne laden, kein Defizit und keine Richtwerte ohne Angaben. Mängel unten.
- FM2 (Seite „Bereit“ entfällt): bestanden. Der ersetzte Test prüft die neue letzte Seite, nicht abgeschwächt.
- FM3 (Portion „Doppelt“): bestanden. Urteil und gespeicherte Werte folgen.

## Mittel
1. **Ärztliche Warnung fällt für die Ziele energy, bloodSugar und explore weg.** Diese Ziele fragen Größe und Gewicht nicht mehr, also ist `allowsLess` falsch (KetoPlan.swift:103, `!hasCaution && knowsBMI`). Dadurch fehlen im Plan „Deine ersten Tage“ (Views/KetoPlanView.swift:26, Text `plan.first.1`, de Zeile 121) und unter „Etappen“ der Tipp (Views/JourneyView.swift:30, `tip.start`, de Zeile 383). Beide enthalten „viel trinken“ und „Bei Übelkeit, Erbrechen oder schnellem Atmen hol ärztliche Hilfe“.
   Ablauf: Ziel „Mehr Energie“, alle Schutzfragen „Nein“ → Plan mit Keto-Grenze, aber ohne diese Warnung; der Haftungshinweis (de Zeile 125) enthält sie auch nicht. Vorher stand sie da. Der Kommentar in KetoPlanView.swift:25 begründet nur, warum „Müdigkeit und Kopfweh sind häufig“ wegfällt, nicht die Warnung.
   Abhilfe: den Satz mit Trinken und ärztlicher Hilfe von der Beschwichtigung trennen und immer zeigen, wenn es eine Grenze gibt.

## Klein
1. **Schwangerschafts-„Ja“ wird in einem seltenen Fall verworfen** (KetoPlan.swift:161). Ablauf: alter Fragebogen, „Männlich“ schon gespeichert, Update vor dem Ende; die Frage geht jetzt an alle (Recipe.swift:166-171), die Person antwortet „Ja“ → `pregnant` = false, normale Tagesgrenze statt nur Tagebuch. Bei neuem Ausfüllen tritt es nicht auf (Antworten werden gelöscht). Betrifft eine Schutzregel, darum trotz Seltenheit beheben.
