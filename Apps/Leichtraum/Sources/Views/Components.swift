import SwiftUI
import PhotoCore

/// Foto eines Raums; ohne Foto eine ruhige Zeichnung mit dem passenden Symbol.
struct SpacePhoto: View {
    @Environment(\.theme) private var theme
    let data: Data?
    let kind: String
    var tidy = false

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [theme.accent.opacity(tidy ? 0.18 : 0.32), theme.accentSecondary.opacity(tidy ? 0.12 : 0.3)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: tidy ? "sparkles" : AppRecipe.spaceSymbol(kind))
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Die vier Kisten als ein geteilter Balken mit Legende.
struct FourBoxesBar: View {
    @Environment(\.theme) private var theme
    let items: [PlanItem]

    private var total: Int { max(items.count, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            GeometryReader { geo in
                HStack(spacing: 3) {
                    ForEach(Decision.allCases) { decision in
                        let count = items.filter { $0.decision == decision }.count
                        if count > 0 {
                            Rectangle()
                                .fill(color(decision))
                                .frame(width: max(8, (geo.size.width - 9) * CGFloat(count) / CGFloat(total)))
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            .frame(height: 16)
            HStack(spacing: 0) {
                ForEach(Decision.allCases) { decision in
                    VStack(spacing: 2) {
                        Text("\(items.filter { $0.decision == decision }.count)")
                            .font(theme.font(.title3, weight: .bold)).monospacedDigit()
                        Label(decision.title, systemImage: decision.systemImage)
                            .font(.caption2.weight(.semibold))
                            .labelStyle(.titleAndIcon)
                            .foregroundStyle(color(decision))
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    func color(_ decision: Decision) -> Color { DecisionColor.of(decision, theme: theme) }
}

enum DecisionColor {
    static func of(_ decision: Decision, theme: Theme) -> Color {
        switch decision {
        case .keep: return theme.accent
        case .sell: return theme.accentSecondary
        case .donate: return Color(hex: 0x4E9F86)
        case .trash: return Color(hex: 0x8A8F98)
        }
    }
}

/// Ordnungsgrad als zehn Kästchen ("Leichtigkeit"), statt einer Tacho-Anzeige.
struct TidyMeter: View {
    @Environment(\.theme) private var theme
    let score: Int
    var compact = false

    var body: some View {
        HStack(spacing: compact ? 3 : 5) {
            ForEach(0..<10, id: \.self) { index in
                RoundedRectangle(cornerRadius: compact ? 2 : 4, style: .continuous)
                    .fill(index < Int((Double(score) / 10).rounded()) ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.18)))
                    .frame(height: compact ? 6 : 14)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("meter.a11y", score))
    }
}

/// Vorher/Nachher mit Schieberegler zum Vergleichen.
struct BeforeAfterSlider: View {
    @Environment(\.theme) private var theme
    let before: Data?
    let after: Data?
    let kind: String
    @State private var split: CGFloat = 0.5

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                SpacePhoto(data: after, kind: kind, tidy: true)
                    .frame(width: geo.size.width, height: geo.size.height)
                SpacePhoto(data: before, kind: kind)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .mask(alignment: .leading) { Rectangle().frame(width: geo.size.width * split) }
                Rectangle().fill(.white).frame(width: 3)
                    .shadow(radius: 2)
                    .offset(x: geo.size.width * split - 1.5)
                Image(systemName: "arrow.left.and.right.circle.fill")
                    .font(.system(size: 32))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(theme.accent, .white)
                    .offset(x: geo.size.width * split - 16)
            }
            .overlay(alignment: .topLeading) { tag(T("compare.before")) }
            .overlay(alignment: .topTrailing) { tag(T("compare.after")) }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                split = min(1, max(0, value.location.x / max(geo.size.width, 1)))
            })
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement()
        .accessibilityLabel(T("compare.a11y"))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: split = min(1, split + 0.1)
            case .decrement: split = max(0, split - 0.1)
            @unknown default: break
            }
        }
    }

    private func tag(_ text: String) -> some View {
        Text(text).font(.caption.weight(.bold))
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(.ultraThinMaterial, in: Capsule())
            .padding(10)
    }
}

/// Eine Zeile je Gegenstand mit Kiste und Haken.
struct ItemRow: View {
    @Environment(\.theme) private var theme
    let item: PlanItem
    let currency: String
    var onToggle: (() -> Void)?
    var onChange: ((Decision) -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let onToggle {
                Button(action: { Haptics.tick(); onToggle() }) {
                    Image(systemName: item.isDone ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundStyle(item.isDone ? DecisionColor.of(item.decision, theme: theme) : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.isDone ? T("item.undo") : item.decision.doneLabel)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(item.name).font(theme.font(.subheadline, weight: .semibold))
                    .strikethrough(item.isDone && item.decision != .keep)
                if !item.reason.isEmpty {
                    Text(item.reason).font(.caption).foregroundStyle(.secondary)
                }
                if item.decision == .sell && item.valueHigh > 0 {
                    Text(T("item.value", Money.range(PriceEstimate(low: item.valueLow, typical: (item.valueLow + item.valueHigh) / 2, high: item.valueHigh, currency: currency))))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DecisionColor.of(.sell, theme: theme))
                    if item.valueHigh >= 150 {
                        Text(T("item.expert")).font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
            Spacer(minLength: 4)
            Menu {
                ForEach(Decision.allCases) { decision in
                    Button { onChange?(decision) } label: { Label(decision.title, systemImage: decision.systemImage) }
                }
            } label: {
                Label(item.decision.title, systemImage: item.decision.systemImage)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(DecisionColor.of(item.decision, theme: theme).opacity(0.15), in: RoundedRectangle(cornerRadius: 6))
                    .foregroundStyle(DecisionColor.of(item.decision, theme: theme))
            }
            .disabled(onChange == nil)
            .accessibilityLabel(T("item.change.a11y", item.decision.title))
        }
        .padding(.vertical, 4)
    }
}

/// Kleine Zahl mit Beschriftung, in einer Reihe nebeneinander.
struct LightStat: View {
    @Environment(\.theme) private var theme
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(theme.font(.title2, weight: .bold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(.caption).foregroundStyle(.secondary).lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
