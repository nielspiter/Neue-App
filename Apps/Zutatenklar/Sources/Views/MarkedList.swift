import SwiftUI

/// Der Leuchtstift (Gestaltungsbericht D1): die gelesene Zutatenliste groß als Fließtext, Auffälliges mit leicht schrägem
/// Strich angestrichen. Die Striche entstehen nacheinander. Tippen auf eine Zutat klappt die Erklärung direkt unter ihrer Zeile auf.
struct MarkedList<Detail: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let results: [IngredientResult]
    /// Ende der Liste fehlt: Der Text läuft unscharf aus.
    let fades: Bool
    @Binding var selected: Int?
    @ViewBuilder let detail: (IngredientResult) -> Detail

    @State private var drawn = false

    var body: some View {
        let words = MarkedWord.split(results)
        let order = MarkedWord.strokeOrder(results)
        MarkedListLayout(lineHeight: ZKStyle.scaled(32), space: ZKStyle.scaled(5)) {
            ForEach(words) { word in
                wordButton(word, order: order[word.owner])
                    .layoutValue(key: MarkedSlot.self, value: MarkedSlot.Value(owner: word.owner, isDetail: false))
            }
            if fades {
                HStack(spacing: 6) {
                    Capsule().fill(ZKStyle.ink.opacity(0.35)).frame(width: 54, height: 9).blur(radius: 3)
                    Capsule().fill(ZKStyle.ink.opacity(0.18)).frame(width: 40, height: 9).blur(radius: 5)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("result.word.incomplete"))
            }
            if let selected, let item = results.first(where: { $0.index == selected }) {
                detail(item)
                    .transition(.opacity)
                    .layoutValue(key: MarkedSlot.self, value: MarkedSlot.Value(owner: selected, isDetail: true))
            }
        }
        .onAppear { drawn = true }
    }

    private func wordButton(_ word: MarkedWord, order: Int?) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
                selected = selected == word.owner ? nil : word.owner
            }
        } label: {
            HStack(spacing: 0) {
                Text(word.text)
                    .fontWeight(order == nil ? .regular : .semibold)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .underline(selected == word.owner, color: ZKStyle.mute)
                    .background {
                        if let order {
                            MarkerStroke(progress: drawn || reduceMotion ? 1 : 0)
                                .fill(word.verdict.stroke)
                                // Zwischen zwei Wörtern derselben Zutat läuft der Strich durch.
                                .padding(.leading, -3)
                                .padding(.trailing, word.isLast ? -3 : -ZKStyle.scaled(6))
                                .animation(reduceMotion ? nil : .easeOut(duration: 0.2).delay(0.2 * Double(order)), value: drawn)
                        }
                    }
                if !word.tail.isEmpty { Text(word.tail) }
            }
            .font(ZKStyle.text(20))
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: ZKStyle.scaled(32))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Für VoiceOver ist jede Zutat ein Element: Das erste Wort spricht für alle.
        .accessibilityHidden(!word.isFirst)
        .accessibilityLabel(word.spoken)
        .accessibilityHint(T("result.tap.hint"))
        .accessibilityAddTraits(selected == word.owner ? .isSelected : [])
    }
}

extension Verdict {
    /// Farbe des Leuchtstifts.
    var stroke: Color {
        switch self {
        case .fits: return .clear
        case .unclear: return ZKStyle.strokeUnclear
        case .conflicts: return ZKStyle.strokeConflicts
        }
    }
}

/// Ein Wort der gelesenen Liste mit der Zutat, zu der es gehört.
struct MarkedWord: Identifiable, Equatable {
    let id: Int
    let owner: Int
    let text: String
    /// Komma oder Schlusspunkt hinter der Zutat (nicht angestrichen).
    let tail: String
    let isFirst: Bool
    let isLast: Bool
    let verdict: Verdict
    let spoken: String

    static func split(_ results: [IngredientResult]) -> [MarkedWord] {
        var words: [MarkedWord] = []
        for (position, item) in results.enumerated() {
            let printed = item.ingredient.printed.isEmpty ? item.ingredient.name : item.ingredient.printed
            let parts = printed.split(whereSeparator: \.isWhitespace).map(String.init)
            for (n, part) in parts.enumerated() {
                let last = n == parts.count - 1
                words.append(MarkedWord(
                    id: words.count, owner: item.index, text: part,
                    tail: last ? (position == results.count - 1 ? "." : ",") : "",
                    isFirst: n == 0, isLast: last, verdict: item.worst,
                    spoken: "\(item.displayName): \(item.worst.word)"))
            }
        }
        return words
    }

    /// Der wievielte Strich eine auffällige Zutat ist (Schlüssel: `IngredientResult.index`).
    static func strokeOrder(_ results: [IngredientResult]) -> [Int: Int] {
        var order: [Int: Int] = [:]
        for item in results where item.worst != .fits { order[item.index] = order.count }
        return order
    }
}

/// Leicht schräger Strich wie mit dem Leuchtstift gezogen; `progress` lässt ihn von links nach rechts entstehen.
struct MarkerStroke: Shape {
    var progress: CGFloat
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard progress > 0 else { return Path() }
        let lean = rect.height * 0.14
        let right = rect.minX + rect.width * progress
        let top = rect.minY + rect.height * 0.12
        let bottom = rect.maxY - rect.height * 0.02
        var path = Path()
        path.addLines([
            CGPoint(x: rect.minX + lean, y: top + 1), CGPoint(x: right, y: top - 1),
            CGPoint(x: right - lean, y: bottom - 1), CGPoint(x: rect.minX, y: bottom + 1)
        ])
        path.closeSubpath()
        return path
    }
}

struct MarkedSlot: LayoutValueKey {
    struct Value: Equatable {
        var owner: Int
        var isDetail: Bool
    }
    static let defaultValue = Value(owner: -1, isDetail: false)
}

/// Fließtext aus einzelnen Wörtern. Die Erklärung (`isDetail`) steht in voller Breite unter der letzten Zeile ihrer Zutat.
struct MarkedListLayout: Layout {
    let lineHeight: CGFloat
    let space: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 350
        return CGSize(width: width, height: arrange(width: width, subviews: subviews).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = arrange(width: bounds.width, subviews: subviews).frames
        for (index, frame) in frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), anchor: .topLeading,
                                  proposal: ProposedViewSize(width: frame.width, height: frame.height))
        }
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> (frames: [CGRect], height: CGFloat) {
        var frames = [CGRect](repeating: .zero, count: subviews.count)
        var rows: [[Int]] = [[]]
        var x: CGFloat = 0
        var detail: (index: Int, owner: Int)?
        var lastRow: [Int: Int] = [:]
        for (index, view) in subviews.enumerated() {
            let slot = view[MarkedSlot.self]
            if slot.isDetail {
                detail = (index, slot.owner)
                continue
            }
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0, x + size.width > width {
                rows.append([])
                x = 0
            }
            frames[index] = CGRect(x: x, y: 0, width: min(size.width, width), height: max(size.height, lineHeight))
            x += size.width + space
            rows[rows.count - 1].append(index)
            lastRow[slot.owner] = rows.count - 1
        }
        var y: CGFloat = 0
        for (number, row) in rows.enumerated() {
            for index in row { frames[index].origin.y = y }
            y += row.map { frames[$0].height }.max() ?? 0
            if let detail, lastRow[detail.owner] == number {
                let size = subviews[detail.index].sizeThatFits(ProposedViewSize(width: width, height: nil))
                frames[detail.index] = CGRect(x: 0, y: y + 8, width: width, height: size.height)
                y += size.height + 20
            }
        }
        return (frames, y)
    }
}
