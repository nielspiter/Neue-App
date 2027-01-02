# Leitbild Ketoblick

**Leitidee: Das Tagesbudget ist eine Brotdose.** Jede Mahlzeit liegt als echtes Foto darin, ihre Fläche ist ihr Netto-Wert. Was zu viel ist, ragt
über den Rand; ein Tausch lässt die Mahlzeit schrumpfen, bis sie passt. In der Leere steht, was heute noch frei ist.

**Der eine Satz je Seite:** Einstieg: Wenig Kohlenhydrate brauchen wenig Platz. Heute: So viel passt noch. Ergebnis: Passt oder passt nicht, und
der eine Tausch dazu. Verlauf: An diesem Tag war es zu viel. Bezahlseite: Vorher wissen, ob es passt.

**Farbe:** Aubergine `#5B2350` (dunkel `#8C4A80`, Schrift-Akzent `#D9A0CF`) auf Weiß bzw. `#0E0D11`. Sonst nur Grau und die Farben des Essens.
Was noch frei ist („23 g frei“), steht immer in Aubergine, Gegessenes nie. Fach ohne Foto: die Bestandteile als benannte Felder in ruhigen Farben des Essens (`FoodFields`), einzelnes Essen und schmale Fächer ruhiges Grau (`Tone.tile`); Flieder `#CFC4D0` nur für Tage im Kalender. Alle Werte: `Sources/Design/Tone.swift`.

**Zeichen:** „≈“ oder Spanne = geschätzt, ohne Zeichen = genau. Farbige, benannte Felder oder graues Fach = kein Foto, auch nach einem Tausch.

**Regeln der Dose** (`BoxLayout`): Innenbreite = Budget, Fläche = Gramm netto, Reihenfolge nach Uhrzeit. Bei Überstand wird die Dose kleiner, nicht das Essen.

**Verlauf in der neuen Gestaltung** (`WeekBars`): je Tag eine flache, einfarbige Dose bis zur beschrifteten Linie mit der Tagesgrenze, der Rest dahinter
im selben Maßstab heller (`Tone.over`), der Betrag schlicht daneben. Bei Essstörung und niedrigem Gewicht ohne Linie, mit jedem Schutz-Hinweis ohne Absetzen und Betrag.

**Verboten**
- Ampelfarben, Punktzahlen, Ringe, Balken (außer den Tagesdosen im Verlauf), Prozente, Flammen, Verläufe hinter Text (außer der Beschriftung auf Fotos).
- Aussagen über den Körper („Ketose“), Lob und Tadel für Essen, Kalorien bei Hinweis auf eine Essstörung.
- „Passt“ behaupten, wenn es am oberen Ende der Schätzung nicht passt: dann „Passt wahrscheinlich“.
- Erfundene Bilder. Nach einem Tausch stehen statt des alten Fotos die Bestandteile als Farbfelder. Nur das
  mitgelieferte Beispiel zeigt ein echtes Foto des neuen Gerichts, benannt als Beispielfoto.
- Kartenstapel und Symbole ohne Aufgabe; mehr als ein Hauptknopf je Seite.
- Hinweise zu Medikamenten, Schwangerschaft und Essstörung verstecken: Sie stehen direkt unter der Dose.
