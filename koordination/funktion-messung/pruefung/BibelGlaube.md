# BibelGlaube – Gegenprüfung (22623613a → 711640e51)
**Bestanden** · schwer 0 / mittel 0 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1, FM2, FM3: bestanden. Update mitten im alten Fragebogen, Widget rechnet wie „Heute“, Mitternachtswechsel, Bild teilen ohne Foto-Zugriff.
- FM4: braucht Inhaber, offen.

## Klein
1. **„Passenden Plan finden“ verschwindet nach dem ersten Plan.** Nur in `firstPlan` erreichbar (Sources/Views/PlansView.swift:433, `isFirst`). Ablauf: Starterplan beginnen → die Fragen und der Vorschlag sind danach nirgends mehr zu öffnen.

Offen vor TestFlight (in APP.md vermerkt): App-Gruppe und Widget-Kennung fehlen in scripts/asc_faehigkeiten.json.
