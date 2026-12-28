import Foundation

/// Eine Korrektur des Nutzers an einem erkannten Teil (Art, Farbe, Name, Material oder „nicht im Bild“).
struct PieceEdit: Equatable, Identifiable {
    /// Stelle des Teils in der ursprünglichen Auswertung.
    let id: Int
    var name: String
    var category: GarmentCategory
    var colorName: String
    var colorHex: String
    var material: String
    /// Name des eigenen Teils, das es ist („Ist das dein …?“), leer = keines ausgewählt.
    var owned: String
    var removed = false

    init(index: Int, item: DetectedItem) {
        id = index
        name = item.name
        category = item.garmentCategory
        colorName = item.colorName
        colorHex = item.colorHex
        material = item.material
        owned = item.ownedMatch
    }

    func differs(from item: DetectedItem) -> Bool {
        removed || clean(name) != item.name || category != item.garmentCategory
            || colorHex.lowercased() != item.colorHex.lowercased() || clean(colorName) != item.colorName
            || clean(material) != item.material || owned != item.ownedMatch
    }

    fileprivate func clean(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
}

enum Corrections {
    /// Höchstens so oft je Ergebnis neu auswerten (zählt nicht als neue Auswertung).
    static let maxReruns = 2
    /// Höchstens so viele Nachfragen je Ergebnis (zählen nicht als neue Auswertung).
    static let maxQuestions = 3

    /// Korrekturen direkt übernehmen, ohne neue Auswertung.
    static func apply(_ edits: [PieceEdit], to analysis: OutfitAnalysis) -> OutfitAnalysis {
        var result = analysis
        var items: [DetectedItem] = []
        for (index, original) in analysis.items.enumerated() {
            guard let edit = edits.first(where: { $0.id == index }), edit.differs(from: original) else {
                items.append(original)
                continue
            }
            if edit.removed { continue }
            var item = original
            let name = edit.clean(edit.name)
            if !name.isEmpty && name != item.name {
                item.name = name
                item.ownedMatch = ""
            }
            // Selbst ausgewählt geht vor: Dann ist es dieses Teil aus dem Schrank, egal wie es hier heißt.
            if edit.owned != original.ownedMatch { item.ownedMatch = edit.owned }
            item.category = edit.category.rawValue
            item.colorName = edit.clean(edit.colorName).isEmpty ? item.colorName : edit.clean(edit.colorName)
            item.colorHex = edit.colorHex
            item.material = edit.clean(edit.material)
            item.confidence = "sure"
            items.append(item)
        }
        result.items = items
        return result
    }

    /// Kurzer Text für die KI (der Vermittler nimmt höchstens 300 Zeichen je Angabe).
    static func summary(_ edits: [PieceEdit], original: [DetectedItem], note: String, limit: Int = 290) -> String {
        var parts: [String] = []
        for (index, item) in original.enumerated() {
            guard let edit = edits.first(where: { $0.id == index }), edit.differs(from: item) else { continue }
            let label = "Piece \(index + 1) (\(short(item.name)))"
            if edit.removed {
                parts.append("\(label) is not in the photo")
            } else {
                var facts = [short(edit.clean(edit.name).isEmpty ? item.name : edit.clean(edit.name)), edit.category.rawValue,
                             short(edit.clean(edit.colorName).isEmpty ? item.colorName : edit.clean(edit.colorName))]
                let material = edit.clean(edit.material)
                if !material.isEmpty { facts.append(short(material)) }
                if !edit.owned.isEmpty, edit.owned != item.ownedMatch { facts.append("owned_match \(short(edit.owned))") }
                parts.append("\(label) is: " + facts.joined(separator: ", "))
            }
        }
        let extra = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !extra.isEmpty { parts.append("Note: " + extra.replacingOccurrences(of: "\n", with: " ")) }

        var out = ""
        for part in parts {
            let next = out.isEmpty ? part : out + "; " + part
            if next.count > limit {
                if out.isEmpty { out = String(part.prefix(limit)) }
                break
            }
            out = next
        }
        return out
    }

    /// Angaben für „Noch einmal prüfen“: alles vom ersten Mal samt eigenem Satz, dazu die Korrekturen. Die Notiz ist ein eigenes
    /// Feld, damit sie auch bei vielen berichtigten Teilen ankommt.
    static func rerunRequest(_ base: [String: String], analysis: OutfitAnalysis, edits: [PieceEdit], note: String) -> [String: String] {
        var request = withSentence(base, analysis)
        let changes = summary(edits, original: analysis.items, note: "")
        if !changes.isEmpty { request["corrections"] = changes }
        let extra = line(note)
        if !extra.isEmpty { request["note"] = extra }
        return request
    }

    /// Angaben für „Frag nach“: alles vom ersten Mal samt eigenem Satz, dazu die Frage und das gezeigte Ergebnis.
    static func questionRequest(_ base: [String: String], analysis: OutfitAnalysis, question: String) -> [String: String] {
        var request = withSentence(base, analysis)
        request["question"] = question
        request["previous"] = String((analysis.rating.verdict + ". " + analysis.rating.summary).prefix(290))
        return request
    }

    private static func withSentence(_ base: [String: String], _ analysis: OutfitAnalysis) -> [String: String] {
        var request = base
        let sentence = line(analysis.userSentence ?? "")
        if !sentence.isEmpty { request["description"] = sentence }
        return request
    }

    private static func line(_ text: String) -> String {
        String(text.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespacesAndNewlines).prefix(290))
    }

    private static func short(_ text: String) -> String {
        let clean = text.replacingOccurrences(of: ";", with: ",").trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.count > 40 ? String(clean.prefix(40)) : clean
    }
}
