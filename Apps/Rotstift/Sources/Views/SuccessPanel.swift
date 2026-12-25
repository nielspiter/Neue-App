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
        result = task.correctAnswer
    }

    var spoken: String { sum.isEmpty ? result : sum + " = " + result }
}

/// Der Erfolgsmoment: eine große Fläche in Tinte mit Haken, einem Satz und der richtigen Rechnung.
/// `visible`: kommt beim Schaffen mit einer kleinen Bewegung dazu; der Platz ist vorher schon da, nichts springt.
struct SuccessPanel: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var sums: [SolvedSum] = []
    var visible = true

    var body: some View {
        let large = typeSize.isLarge
        VStack(alignment: .leading, spacing: sums.isEmpty ? 0 : (large ? 20 : 34)) {
            HStack(alignment: .center, spacing: 14) {
                Circle().fill(Color.onInk).frame(width: 54, height: 54)
                    .overlay { Image(systemName: "checkmark").font(.system(size: 24, weight: .semibold)).foregroundStyle(Color.ink) }
                    .scaleEffect(visible ? 1 : 0.4)
                Text(title).sized(22, .semibold).foregroundStyle(Color.onInk).wraps()
                    .accessibilityAddTraits(.isHeader)
            }
            if !sums.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(sums) { item in line(item) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(Color.ink, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .scaleEffect(visible ? 1 : 0.94)
        .opacity(visible ? 1 : 0)
        .padding(.horizontal, Raster.side)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(([title] + sums.map(\.spoken)).joined(separator: ", "))
    }

    @ViewBuilder private func line(_ item: SolvedSum) -> some View {
        if item.sum.isEmpty {
            Text(item.result).sized(26, .semibold).foregroundStyle(Color.onInk).wraps()
        } else {
            let size: CGFloat = sums.count == 1 ? 58 : 34
            let first = Text(item.sum + " = ").fontWeight(.light)
            let second = Text(item.result).fontWeight(.bold)
            (first + second)
                .sized(size)
                .monospacedDigit()
                .foregroundStyle(Color.onInk)
                .lineLimit(1)
                .minimumScaleFactor(0.35)
        }
    }
}
