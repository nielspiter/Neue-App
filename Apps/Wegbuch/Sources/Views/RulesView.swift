import SwiftUI

/// Woher die Pflichtangaben stammen und wann sie zuletzt nachgelesen wurden (ANNAHMEN.md A1 bis A6). Geprüft ist nur Deutschland.
enum RuleSource {
    /// Tag der letzten Nachprüfung.
    static let checkedDay = DateComponents(year: 2026, month: 12, day: 24)

    static var checked: String {
        Calendar(identifier: .gregorian).date(from: checkedDay)?.dayYear ?? "2026-12-24"
    }

    /// Fundstellen; Eigennamen, deshalb in jeder Sprache gleich.
    static let sources: [String] = ["R 8.1 Abs. 9 Nr. 2 LStR", "BMF, 03.03.2022, IV C 5 – S 2334/21/10004 :001", "BFH, VI R 64/04",
                                    "BFH, VI B 37/23"]
}

/// „Mehr → Pflichtangaben“: was je Fahrt ins Buch gehört, mit Quelle und Stand, und für welche Länder die App nichts Geprüftes hat.
struct RulesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        WegPage(T("rules.title"), note: T("rules.stand", RuleSource.checked), lead: .back, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                part("rules.country", "rules.de.business")
                Text(T("rules.de.private")).weg(.body).foregroundStyle(W.fg).padding(.top, 10)
                Text(T("rules.de.time")).weg(.body).foregroundStyle(W.fg).padding(.top, 10)
                Text(T("rules.source")).wegSection().padding(.top, 24)
                ForEach(RuleSource.sources, id: \.self) { source in
                    Text(source).weg(.body).foregroundStyle(W.fg).padding(.top, 6)
                }
                part("rules.other.title", "rules.other").padding(.top, 24)
                Text(T("report.disclaimer")).wegNote().padding(.top, 24)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wegMargin()
            .padding(.top, 20)
            .padding(.bottom, 24)
        }
    }

    private func part(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T(title)).wegSection()
            Text(T(text)).weg(.body).foregroundStyle(W.fg)
        }
    }
}
