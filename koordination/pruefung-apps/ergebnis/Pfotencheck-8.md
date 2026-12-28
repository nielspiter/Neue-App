# Pfotencheck, Lauf 8 (28.12.2026)

**Stand:** c21b649981c0b4fabdf7baf5d8fd526ab80a6deb, Zweig claude/pruefung-pfotencheck, [skip ci], kein Lauf gestartet. 106 Tests unter Linux, 0 Fehler. Nur `CalmNote.swift`, Tests und APP.md geändert.

**P1:** Grundsatz umgedreht (`CalmNote.isShedding`). Fallen ist nur ruhig, wenn Fell, Kralle, Zahn, Feder, Kruste oder Zecke selbst fällt und sonst nur bekannte Füllwörter im Satzstück stehen. „um“, „hin“, „er“, „se cae“ (außer „se le cae“) und Wörter hinter seit, nach, bei, auf schließen das aus, in 8 Sprachen.
**Test:** `testFallingAfterATickOrWhileGroomingIsNeverCalm`, Sätze vor der Änderung geschrieben: 77 Sätze, mit Routine-Anlass 231, vorher 168 grün, jetzt 0. 29 Sätze zu echtem Ausfallen bleiben grün.
**Notfall-Listen:** 13.087 Mischungen 0 grün, 207 ältere Sturz-Sätze 0 grün. **Harmlose:** 82 von 104, 16 von 80, 24 von 40, 638 von 798 grün, keine verloren.
**40 neue Sätze danach:** 2 grün, „tombe la tique hier“ und „cae mucho la garrapata ayer“. Dort fällt wörtlich die Zecke; so gelassen.

**Offen:** Mac-Test. Meerwasser, „comió sal“ und „licked de-icer“ (klein, neutral) nicht angefasst, wie verlangt.
