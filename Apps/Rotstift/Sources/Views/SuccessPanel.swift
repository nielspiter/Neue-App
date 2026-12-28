import SwiftUI

/// Eine geschaffte Rechnung: „7 · 8“ und „56“. Ohne Rechnung (Wörter, Sätze) steht nur die richtige Antwort da.
struct SolvedSum: Equatable, Identifiable {
    let id: Int
    let sum: String
    let result: String

    init(task: TaskResult, index: Int) {
        id = index
        let isSum = task.question.trimmingCharacters(in: .whitespacesAndNewlines).hasSuffix("=")
        sum = isSum ? task.question.withoutEquals : ""
        result = task.isSolutionDoubtful ? "?" : task.correctAnswer
    }

    var spoken: String { sum.isEmpty ? result : sum + " = " + result }
}

/// Ganz geschafft (alles besprochen und geübt): Haken und ein großer Satz, frei auf der Seite. Der Erfolg selbst steht darüber
/// in der eigenen Handschrift. `visible`: kommt mit einer kleinen Bewegung dazu; der Platz ist vorher schon da, nichts springt.
struct SuccessPanel: View {
    let title: String
    var visible = true

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            // Derselbe Haken wie überall, nur groß.
            Image(systemName: "checkmark").font(.system(size: 30, weight: .medium)).foregroundStyle(Color.ink)
                .scaleEffect(visible ? 1 : 0.4)
            Text(title).sized(27, .bold).foregroundStyle(Color.ink).wraps()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .opacity(visible ? 1 : 0)
        .padding(.horizontal, Raster.side)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Malaufgabe als Punktfeld: `rows` Reihen mit je `columns` Punkten. Liegt gleich daneben eine Quadratzahl, zeigt das Feld den
/// Schritt von dort: 7 · 8 ist 8 · 8 ohne eine Reihe, 8 · 7 ist 7 · 7 mit einer Reihe mehr. Alles andere hat kein Bild.
struct DotSum: Equatable {
    enum Step: Equatable { case none, less, more }
    let rows: Int
    let columns: Int
    let step: Step

    init?(_ question: String) {
        let compact = question.filter { !$0.isWhitespace }
        guard compact.hasSuffix("=") else { return nil }
        let parts = compact.dropLast().split(omittingEmptySubsequences: false) { "·×*x∙⋅".contains($0) }
        guard parts.count == 2, let first = Int(parts[0]), let second = Int(parts[1]),
              (2...10).contains(first), (2...10).contains(second) else { return nil }
        rows = first
        columns = second
        step = second - first == 1 ? .less : first - second == 1 ? .more : .none
    }

    /// Gezeichnete Reihen: Die weggefallene bleibt als leere Kreise stehen; Gelb heißt nur „offene Frage“.
    var drawnRows: Int { step == .less ? rows + 1 : rows }
}

private struct DotField: View {
    let sum: DotSum
    /// Ist die Reihe schon weggefallen oder dazugekommen?
    let changed: Bool
    private let dot: CGFloat = 22
    private let gap: CGFloat = 5
    /// Volle Breite, aber nie weiter auseinander als so: Sonst liest man keine Reihen mehr.
    private let widest: CGFloat = 46

    var body: some View {
        VStack(alignment: .leading, spacing: gap) {
            ForEach(0..<sum.drawnRows, id: \.self) { row in line(row) }
        }
        .frame(maxWidth: widest * CGFloat(sum.columns), alignment: .leading)
        // Platz für die Reihe, die nach unten rückt: Nichts darunter springt.
        .padding(.bottom, sum.step == .none ? 0 : 9)
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: changed)
        .accessibilityHidden(true)
    }

    private func line(_ row: Int) -> some View {
        let moves = sum.step != .none && row == sum.drawnRows - 1
        let gone = moves && sum.step == .less && changed
        let missing = moves && sum.step == .more && !changed
        return HStack(spacing: 0) {
            ForEach(0..<sum.columns, id: \.self) { column in
                if column > 0 { Spacer(minLength: 2) }
                ZStack {
                    Circle().fill(Color.ink).opacity(gone ? 0 : 1)
                    Circle().strokeBorder(Color.subtleText, lineWidth: 2).opacity(gone ? 1 : 0)
                }
                .frame(width: dot, height: dot)
            }
        }
        .offset(y: moves && changed ? 9 : 0)
        .opacity(missing ? 0 : 1)
    }
}

/// Der Weg zur Lösung: bei kleinen Malaufgaben das Punktfeld in voller Breite mit dem Satz darunter, sonst nur der Satz.
struct WayPicture: View {
    let question: String
    let text: String
    var changed = true

    var body: some View {
        if let sum = DotSum(question) {
            VStack(alignment: .leading, spacing: 14) {
                DotField(sum: sum, changed: changed)
                sentence
            }
        } else {
            sentence
        }
    }

    private var sentence: some View { Text(text.keepingSums).sized(17).wraps() }
}
