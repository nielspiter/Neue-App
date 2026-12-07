import Foundation

/// GP-0149 (D302): Vorlesetexte der neuen Seiten (nur Stufe 2) als reine Funktionen, damit sie ohne Bildschirm prüfbar
/// sind. Zahlen werden ausgeschrieben („Kilokalorien“, „Gramm“), nie als „≈“ oder Kürzel gesprochen. Feste Werte
/// (eigene Speisen, Liste mit üblichen Portionen, Wiegungen) stehen ohne „ca.“; eine Schätzung mit „ca.“ gibt es auf
/// diesen Seiten nicht (das eine „ca.“ je Bildschirm bleibt dem Foto-Ergebnis).
enum Z2Spoken {
    /// Eine Idee auf „Heute“: Name, bei erlaubten Zahlen Kilokalorien und Eiweiß, sonst bei eigenen Ideen der Hinweis.
    static func idea(name: String, kcal: Int, protein: Int, isOwn: Bool, showsNumbers: Bool) -> String {
        if showsNumbers { return T("gp149.idea.a11y", name, "\(kcal)", "\(protein)") }
        return isOwn ? T("gp149.idea.own.a11y", name) : name
    }

    /// Zeitraum-Chip im Gewichtsverlauf: „Zeitraum Monat“ (die Auswahl sagt VoiceOver über das Merkmal „ausgewählt“).
    static func weightRange(_ title: String) -> String { T("gp149.weight.range.a11y", title) }

    /// Das Diagramm im Gewichtsverlauf in Worten: Zeitraum, Zahl der Wiegungen, erste und letzte Wiegung, bei erlaubtem
    /// Ziel auch das Ziel. Nie eine Wertung, nie eine Prognose.
    static func weightChart(model: Z2WeightHistory.Model, rangeTitle: String) -> String? {
        guard model.hasChart, let first = model.points.first, let last = model.points.last else { return nil }
        var text = T("gp149.weight.chart.a11y", rangeTitle, model.points.count, Units.massText(first.kg),
                     Units.massText(last.kg))
        if let goal = model.goalKg { text += " " + T("gp149.weight.chart.goal", Units.massText(goal)) }
        return text
    }
}
