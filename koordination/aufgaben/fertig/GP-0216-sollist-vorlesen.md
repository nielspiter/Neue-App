# GP-0216 GainPlate: Karte „Soll und Ist“ mit eigenem VoiceOver-Satz

| Feld | Inhalt |
| --- | --- |
| Ziel | Prüfung Barrierefreiheit 8.12., Rand-Befund: VoiceOver las „Die gestrichelte Linie zeigt den restlichen Weg“; `gp182.a11y` ungenutzt. |
| Umsetzung | `Z2PlanCourse.spokenSummary` (Abstand, Ziel mit Monat, Phase seit), Karte mit Label/Hinweis/Wert; Texte `gp216.*` DE+EN. Test `Z2Gp0216PlanCourseSpokenTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0216-sollist-vorlesen` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/445, CI grün (Lauf 48052898898), zusammengeführt 11:58 UTC |
