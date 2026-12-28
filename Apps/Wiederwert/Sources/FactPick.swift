import Foundation

/// Paket WW-0004 (Bauplan WW-3): Marke, Größe und Zustand als Auswahlzeilen im Inserat-Formular. Nur hinter dem
/// Schalter `NewSurface.isOn`. Hier steht ohne Oberfläche, was eine Zeile zeigt und was eine Wahl bewirkt; die Ansicht
/// `FactPickRows` zeigt es nur an. Ist der Schalter aus, bleibt `FactsCheckSection` wie bisher.
///
/// Belegregel bleibt Pflicht: Eine Zeile zeigt einen Wert nur, wenn er im Foto belegt oder vom Verkäufer bestätigt ist.
/// Sonst steht „bitte wählen“, nie ein erfundener Wert. Bestätigungen liegen in derselben Menge `confirmed` wie bisher
/// ("brand", "size", "condition"); „ohne Marke“ und „ohne Größe“ als eigene Kennungen ("brand.none", "size.none").
enum FactPick {
    enum Field: String, CaseIterable, Hashable {
        case brand, size, condition
    }

    /// WW-0146 (Messlatte A8): kurze Begründung je Zeile, „weil …“: Fundstelle im Foto (Marke, Größe) oder beim Zustand,
    /// dass keine Mängel zu sehen sind. `nil` = nichts behauptet (Zeile zeigt „bitte wählen“) oder keine Fundstelle.
    static func because(_ field: Field, analysis: ResaleAnalysis, value: String?) -> String? {
        // WW-0149: „Ohne Marke/Größe“ ist die eigene Wahl des Verkäufers: keine Fundstelle daneben.
        guard let value, value != noneTitle(field) else { return nil }
        switch field {
        case .brand, .size:
            let raw = field == .brand ? analysis.evidence?.brand : analysis.evidence?.size
            let spot = (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            return spot.isEmpty ? nil : T("factpick.because", spot)
        case .condition:
            let flaws = analysis.condition.flaws.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            // WW-0149: nur bei guten Stufen; „getragen“ oder „stark getragen“ ohne Mängel-Liste bekommt keinen Satz,
            // der der Stufe widerspricht.
            return flaws.isEmpty && goodGrades.contains(analysis.condition.grade) ? T("factpick.because.noFlaws") : nil
        }
    }

    /// Kennungen, die als Auswahlzeile erscheinen und darum nicht noch einmal als Abhak-Zeile.
    static let fieldIDs: Set<String> = Set(Field.allCases.map(\.rawValue))

    /// Zustand als feste Liste der Plattform-Stufen, von neu bis stark getragen (dieselben Stufen wie `Condition.grade`).
    static let grades = ["new_with_tags", "very_good", "good", "fair", "poor"]
    /// WW-0149: Stufen, zu denen „keine Mängel zu sehen“ passt.
    /// WW-0156: ohne „neu mit Etikett“ (dort begründet das Etikett, nicht das Fehlen von Mängeln).
    static let goodGrades: Set<String> = ["very_good", "good"]

    /// Kennung für die bewusste Wahl „ohne Marke“ / „ohne Größe“. Zustand hat keine.
    static func noneID(_ field: Field) -> String { field.rawValue + ".none" }

    struct Row: Identifiable, Equatable {
        let field: Field
        var id: String { field.rawValue }
        let label: String
        /// Wert rechts; `nil` = noch nichts Belegtes oder Bestätigtes („bitte wählen“).
        let value: String?
        /// Vom Verkäufer bestätigt (Haken).
        let isConfirmed: Bool

        /// Was rechts in der Zeile steht.
        var shownValue: String { value ?? T("pick.choose") }
    }

    /// Eine Wahl im Auswahlmenü einer Zeile.
    enum Option: Hashable {
        /// Wert der Auswertung übernehmen (bestätigen).
        case confirm(String)
        /// Bestätigung zurücknehmen.
        case unconfirm
        /// Bewusst ohne Marke bzw. ohne Größe.
        case withoutValue
        /// Eine Zustandsstufe aus `grades`.
        case grade(String)
        /// Ändern oder ergänzen (Blatt „Ergänzen und neu auswerten“).
        case change
    }

    private static func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Name einer Zustandsstufe (wie `Condition.title`, aber ohne Ersatzstufe: Unbekanntes bleibt leer).
    static func gradeTitle(_ grade: String) -> String {
        switch grade {
        case "new_with_tags": return T("condition.new_with_tags")
        case "very_good": return T("condition.very_good")
        case "good": return T("condition.good")
        case "fair": return T("condition.fair")
        case "poor": return T("condition.poor")
        default: return ""
        }
    }

    /// „Ohne Marke“ / „Ohne Größe“.
    static func noneTitle(_ field: Field) -> String {
        field == .size ? T("pick.size.none") : T("pick.brand.none")
    }

    /// Die drei Zeilen in fester Reihenfolge: Marke, Größe, Zustand.
    static func rows(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> [Row] {
        let backing = Selling.backing(analysis, confirmed: confirmed)
        func row(_ field: Field, label: String, value: String, backed: Bool) -> Row {
            if confirmed.contains(noneID(field)) {
                return Row(field: field, label: label, value: noneTitle(field), isConfirmed: true)
            }
            guard backed, !trimmed(value).isEmpty else {
                return Row(field: field, label: label, value: nil, isConfirmed: false)
            }
            return Row(field: field, label: label, value: trimmed(value), isConfirmed: confirmed.contains(field.rawValue))
        }
        let grade = analysis.condition.grade
        let condition = grades.contains(grade)
            ? Row(field: .condition, label: T("check.condition"), value: gradeTitle(grade),
                  isConfirmed: confirmed.contains(Field.condition.rawValue))
            : Row(field: .condition, label: T("check.condition"), value: nil, isConfirmed: false)
        return [
            row(.brand, label: T("check.brand"), value: analysis.item.brand, backed: backing.brand),
            row(.size, label: T("check.size"), value: analysis.item.size, backed: backing.size),
            condition
        ]
    }

    /// Was beim Antippen einer Zeile zur Wahl steht.
    /// - Parameter canCorrect: Neue Auswertung mit geänderten Angaben möglich (sonst kein „Ändern oder ergänzen“).
    static func options(_ field: Field, analysis: ResaleAnalysis, confirmed: Set<String>, canCorrect: Bool) -> [Option] {
        if field == .condition {
            return grades.map { Option.grade($0) }
        }
        let value = trimmed(field == .brand ? analysis.item.brand : analysis.item.size)
        var list: [Option] = []
        if confirmed.contains(field.rawValue) {
            list.append(.unconfirm)
        } else if !value.isEmpty {
            list.append(.confirm(value))
        }
        // „Ohne …“ nur, wenn das Foto den Wert nicht belegt: Eine belegte Angabe ändert man, statt sie wegzulassen.
        let backedByPhoto = field == .brand ? Selling.backing(analysis).brand : Selling.backing(analysis).size
        if !backedByPhoto, !confirmed.contains(noneID(field)) {
            list.append(.withoutValue)
        }
        if canCorrect { list.append(.change) }
        return list
    }

    /// Beschriftung einer Wahl im Menü.
    static func title(_ option: Option, field: Field) -> String {
        switch option {
        case .confirm(let value): return T("pick.confirm", value)
        case .unconfirm: return T("pick.unconfirm")
        case .withoutValue: return noneTitle(field)
        case .grade(let grade): return gradeTitle(grade)
        case .change: return T("pick.change")
        }
    }

    /// Neue Bestätigungen nach einer Wahl. `.change` ändert nichts (das Blatt zum Ergänzen öffnet die Ansicht).
    static func applying(_ option: Option, field: Field, to confirmed: Set<String>) -> Set<String> {
        var result = confirmed
        switch option {
        case .confirm:
            result.insert(field.rawValue)
            result.remove(noneID(field))
        case .unconfirm:
            result.remove(field.rawValue)
        case .withoutValue:
            result.remove(field.rawValue)
            result.insert(noneID(field))
        case .grade:
            // Wer eine Stufe wählt, bestätigt den Zustand (mit den Mängeln, die darunter stehen).
            result.insert(Field.condition.rawValue)
        case .change:
            break
        }
        return result
    }

    /// Auswertung mit der vom Verkäufer gewählten Zustandsstufe. `nil` oder unbekannte Stufe: unverändert. Der Preis bleibt, wie er
    /// geschätzt wurde; `pricedGrade` merkt sich, für welche Stufe (Hinweis und neue Schätzung: `Revaluation`).
    static func withCondition(_ analysis: ResaleAnalysis, grade: String?) -> ResaleAnalysis {
        guard let grade, grades.contains(grade), grade != analysis.condition.grade else { return analysis }
        var copy = analysis
        let priced = analysis.pricedGrade ?? analysis.condition.grade
        copy.condition.grade = grade
        copy.pricedGrade = priced == grade ? nil : priced
        return copy
    }
}
