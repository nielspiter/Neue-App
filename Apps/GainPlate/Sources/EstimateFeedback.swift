import Foundation
import SwiftUI
import PhotoCore

/// Rückmeldung zum Foto-Ergebnis (Entscheidung des Inhabers 2.12.2026, Fragebogen 3): unter jedem Ergebnis „Hat gepasst“
/// oder „Hat nicht gepasst“, ein Tipp. Gespeichert wird nur auf dem iPhone: Datum, angezeigte ca.-Zahl, ob eine Frage
/// offen war, und die Antwort. Kein Name des Gerichts, kein Foto. Nichts davon verlässt das iPhone von selbst; unter
/// Hilfe › „Rückmeldungen zu Fotos teilen“ kann der Nutzer eine Zusammenfassung selbst teilen (Weg A).
struct EstimateFeedbackEntry: Codable, Equatable {
    var date: Date
    var kcalShown: Double
    var fitted: Bool
    var question: String
}

enum EstimateFeedback {
    static let storageKey = "gain.feedback.entries"
    static let maxEntries = 300

    static func load(_ defaults: UserDefaults = .standard) -> [EstimateFeedbackEntry] {
        guard let data = defaults.data(forKey: storageKey) else { return [] }
        return (try? JSONDecoder().decode([EstimateFeedbackEntry].self, from: data)) ?? []
    }

    static func add(_ entry: EstimateFeedbackEntry, _ defaults: UserDefaults = .standard) {
        var all: [EstimateFeedbackEntry] = load(defaults)
        all.append(entry)
        if let data = try? JSONEncoder().encode(Array(all.suffix(maxEntries))) { defaults.set(data, forKey: storageKey) }
    }

    /// Kurze Zusammenfassung ohne Gerichte und Fotos, z. B. zum selbst Teilen: Anzahl, Anteil „gepasst“, nach Größe.
    static func summary(_ entries: [EstimateFeedbackEntry]) -> String {
        guard !entries.isEmpty else { return T("fb.summary.none") }
        func line(_ title: String, _ list: [EstimateFeedbackEntry]) -> String {
            let fitted: Int = list.filter(\.fitted).count
            return T("fb.summary.line", title, String(fitted), String(list.count))
        }
        let small = entries.filter { ApproxDisplay.isSmallShown($0.kcalShown) }
        let large = entries.filter { !ApproxDisplay.isSmallShown($0.kcalShown) }
        var lines: [String] = [T("fb.summary.title", AppName.display), line(T("fb.summary.all"), entries)]
        if !small.isEmpty { lines.append(line(T("fb.summary.small"), small)) }
        if !large.isEmpty { lines.append(line(T("fb.summary.large"), large)) }
        return lines.joined(separator: "\n")
    }
}

/// „Hat die Schätzung gepasst?“ mit zwei Tasten; nach dem Tipp ein Dank, kein zweites Mal je Ergebnis.
struct EstimateFeedbackRow: View {
    let kcalShown: Double
    let question: String
    @State private var answered: Bool?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let answered {
                Label(answered ? T("fb.thanks.good") : T("fb.thanks.bad"), systemImage: "checkmark.circle")
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("fb.question")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                HStack(spacing: 8) {
                    button(fitted: true)
                    button(fitted: false)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func button(fitted: Bool) -> some View {
        Button {
            Haptics.tick()
            EstimateFeedback.add(EstimateFeedbackEntry(date: .now, kcalShown: kcalShown, fitted: fitted, question: question))
            withAnimation(.snappy) { answered = fitted }
        } label: {
            Label(fitted ? T("fb.good") : T("fb.bad"), systemImage: fitted ? "hand.thumbsup" : "hand.thumbsdown")
                .font(GPText.caption.font.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 40)
                .gpChoice(false)
        }
        .buttonStyle(.plain)
    }
}
