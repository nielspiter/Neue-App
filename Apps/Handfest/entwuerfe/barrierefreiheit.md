# Barrierefreiheit Metriva – Code-Prüfung (17.12.2026, ohne Gerät)

Geprüft: alle Ansichten unter `Apps/Handfest/Sources/Views`. Nur sichere Befunde. Nicht kompiliert (kein Mac), CI prüfen.

## Befunde und Änderungen (umgesetzt)

| # | Stelle | Problem | Änderung |
|---|--------|---------|----------|
| 1 | `MetrivaParts.swift` `BigAmount` (Z. 15) | Große Zahl (52/40 pt) mit fester Größe, wächst nicht mit der Textgröße | `@ScaledMetric(relativeTo: .largeTitle) scale`, Schrift `size * scale` (Kürzen per `minimumScaleFactor(0.5)` bleibt) |
| 2 | `JobTimelineView.swift` Z. 87/94 | „Auftrag“/„Noch offen“ in fester Größe 30 | `@ScaledMetric(relativeTo: .title) amountSize = 30` |
| 3 | `JobTimelineView.swift` Z. 142 | Datumsspalte fest 64 pt breit, schneidet Datum bei großer Schrift ab | `@ScaledMetric(relativeTo: .subheadline) dateWidth = 64` |
| 4 | `BusinessPlanView.swift` Z. 47 | Schrittnummer in festem 30×30-Kreis, Zahl wird bei großer Schrift abgeschnitten | `@ScaledMetric(relativeTo: .headline) badgeSize = 30` |
| 5 | `CustomersView.swift` Z. 21 | Leer-Symbol mit fester Größe 36, VoiceOver liest „person.2“ vor | `.font(.largeTitle)` (34 pt, wächst mit) und `.accessibilityHidden(true)` |
| 6 | `MetrivaParts.swift` `OutlinePillStyle` | Knopf „Erinnern“ nur ca. 35 pt hoch | Tippfläche um je 5 pt oben/unten erweitert (`padding` + `contentShape` + negatives `padding`), Aussehen und Abstände unverändert |
| 7 | `DocumentEditorView.swift` Z. 295 | Textknopf „Alle übernehmen“ nur ca. 20 pt hoch | Tippfläche im Label um je 12 pt erweitert, Zeilenhöhe unverändert |
| 8 | `SendView.swift` Prüfliste (Z. 183–193) | Erfüllt/fehlt nur über Symbol und Farbe (Haken grün / Ausrufezeichen rot); VoiceOver liest dieselbe Prüfpunkt-Bezeichnung in beiden Fällen | Symbol versteckt, Zeile liest „Erledigt: …“ bzw. „Fehlt: …“ (neuer Schlüssel `send.checkDone` in allen 8 Sprachen, vorhandener `send.missingItem`) |
| 9 | `SendView.swift` Z. 169, 214; `DocumentEditorView.swift` Z. 446 | Pfeil-Symbole (chevron) in Knöpfen werden als Symbolname mitgelesen | `.accessibilityHidden(true)` |
| 10 | `MetrivaParts.swift` `StatusDotLabel`; `MoreView.swift` Sprachwahl | Haken wird zusätzlich zum Wort bzw. zur Eigenschaft „ausgewählt“ vorgelesen | `.accessibilityHidden(true)` |

`python3 scripts/check_strings.py` → „Übersetzungen OK“.

## In Ordnung (geprüft, keine Änderung)

- Alle reinen Symbol-Knöpfe (Mehr-Menüs, „+“) haben bereits `accessibilityLabel`.
- Mengenleisten sind für VoiceOver versteckt; die Legende nennt die Beträge als Text. Zustände (Punkt + Wort, Schild) haben immer ein Wort.
- `MiniSheet` (Papier-Vorschau beim Senden) hat absichtlich feste Mini-Schriften; für VoiceOver ist es ein Element mit Titel und Nummer.

## Offen, nur am Gerät prüfbar

1. **Größte Textgröße** (Einstellungen > Bedienungshilfen > Anzeige & Textgröße, größte Stufe): Bildschirmfotos von Rechnungen (Start), Angebote, Rechnung bearbeiten (Summe), Senden, Auftrag im Verlauf, Plan nach dem Fragebogen. Achten auf: Betrag rechts in Listenzeilen neben langem Kundennamen, Legende unter der Mengenleiste (einzeilig, schrumpft auf 80 %), Zeile „Leistung / Zahlbar in“ (feste 36 pt Abstand), Kopfzeile „Positionen“ mit „Alle übernehmen“.
2. **VoiceOver-Reihenfolge und Bedienung**:
   - Überfällige Rechnung: die Zeile hat `onTapGesture` und die Eigenschaft „Taste“, ist aber nicht zu einem Element zusammengefasst. Prüfen, ob Name/Betrag einzeln als „Taste“ gelesen werden und das Öffnen per Doppeltipp klappt; ggf. Zeile zusammenfassen und „Erinnern“ als `accessibilityAction` anbieten.
   - Angebots-Karte oben auf „Angebote“: Tippen auf die Karte öffnet das Angebot nur per Finger; mit VoiceOver geht es über die Liste darunter. Prüfen, ob das reicht.
   - Zeitleiste im Auftrag: Doppeltipp auf Ereignisse mit Dokument öffnet es?
   - Unterschriftsfeld (PencilKit) mit VoiceOver: Hinweistext verständlich?
3. **Erweiterte Tippflächen** (Befund 6 und 7): am Gerät prüfen, dass Tippen knapp über/unter „Erinnern“ und „Alle übernehmen“ den Knopf trifft und nicht die Zeile.
