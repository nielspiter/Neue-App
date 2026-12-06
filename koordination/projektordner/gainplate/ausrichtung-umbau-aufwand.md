# GainPlate: Was „auch Abnehmen und Halten“ im Code kosten würde

Stand 3.12.2026, Zweig rszyxa (Kopf 16208444). Bestandsaufnahme aus dem Code, keine Entscheidung.

## Schon zielneutral (trägt jede Ausrichtung)
- Tagebuch, Foto-Schätzung, Strichcode, Suche, eigene Lebensmittel und Gerichte, Teller, Planen, Verlauf, Gewicht,
  Maße, Körperfett, Export, Bericht fürs Arztgespräch, Erinnerungen, Gesundheit-App, Uhr.
- Ziel-Phasen gibt es schon als Einstellung: `GoalPhase` = zunehmen / halten / definieren (`GoalModes.swift`).
  Der Wochen-Abgleich misst gegen ein Tempo je Phase (`checkedPacePerWeek`); Halten = 0 kg/Woche, Definieren = kleines Minus.
- Untergrenze fürs Kalorienziel (`KcalFloor`) gilt schon für alle Phasen.

## Was für „Abnehmen“ als Einstellung fehlt (geschätzt 2–3 Arbeitstage)
1. Fragebogen: eine vierte Wahl „Abnehmen“ (heute muskel / zunehmen / beides) und Zielgewicht darf unter dem Startgewicht
   liegen (`GainPlan.make` erzwingt heute Ziel > Gewicht, Deckel BMI 27).
2. Neue Phase `lose` neben `define`: unbefristet, Abstand gedeckelt, mit Untergrenze BMI 18,5 für das Zielgewicht.
3. Schutz: Abnehmen nie im Schutzfall (niedriger BMI, Essstörungs-Hinweis) – gleiche Sperre wie Definieren.
4. Texte: rund 37 deutsche Texte sagen ausdrücklich „zunehmen“ (z. B. Maße, Fotos, Phasen-Seite, Zunehm-Shake).
   Die meisten lassen sich je Phase umschalten, ohne neue Seiten.
5. Name/Store-Auftritt: „GainPlate“ und Store-Texte sind aufs Zunehmen ausgerichtet (Name ohnehin offen).

## Was ich bis zur Entscheidung tue
- Vorrang: Tagebuch, Foto, Strichcode, Verlauf, Design, Stabilität.
- Keine neuen Texte, die nur „zunehmen“ sagen, wo ein zielneutrales Wort reicht.
- Wochenansicht mit Balken: bleibt bis zur Entscheidung unverändert, eine eigenständigere Darstellung kann danach
  ohne Umbau folgen.
