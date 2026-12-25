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

/// Vier Stapel mit Zähler: was der Mensch schon entschieden hat.
struct PileCounter: View {
    @Environment(\.theme) private var theme
    let items: [PlanItem]

    var body: some View {
        let counts = Tally.counts(items)
        HStack(spacing: 8) {
            ForEach(Decision.allCases) { decision in
                VStack(spacing: 4) {
                    Image(systemName: decision.systemImage)
                        .font(.headline)
                        .foregroundStyle(DecisionColor.of(decision, theme: theme))
                    Text("\(counts[decision] ?? 0)")
                        .font(theme.font(.title3, weight: .bold)).monospacedDigit()
                    Text(decision.title).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(DecisionColor.of(decision, theme: theme).opacity(0.1), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityElement(children: .combine)
            }
        }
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

/// Ein Ding: Hilfsfrage, Vorschlag mit Grund, vier Stapel zum Wählen. Der Mensch entscheidet.
struct ItemDecisionRow: View {
    @Environment(\.theme) private var theme
    let item: PlanItem
    let onDecide: (Decision) -> Void
    var onToggleDone: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(item.name).font(theme.font(.subheadline, weight: .semibold))
                    .strikethrough(item.isDone && (item.decision ?? .keep) != .keep)
                if !item.sure {
                    Text(T("item.unsure")).font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.orange.opacity(0.15), in: Capsule())
                        .foregroundStyle(.orange)
                }
                Spacer(minLength: 4)
                if let onToggleDone, let decision = item.decision {
                    Button(action: { Haptics.tick(); onToggleDone() }) {
                        Image(systemName: item.isDone ? "checkmark.square.fill" : "square")
                            .font(.title3)
                            .foregroundStyle(item.isDone ? DecisionColor.of(decision, theme: theme) : .secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.isDone ? T("item.undo") : decision.doneLabel)
                }
            }
            if item.decision == nil && !item.question.isEmpty {
                Label(item.question, systemImage: "questionmark.bubble")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(theme.accent)
            }
            if !item.reason.isEmpty {
                Text(T("item.hint", item.suggestion.title, item.reason))
                    .font(.caption).foregroundStyle(.secondary)
            }
            if item.worthALook {
                Label(T("item.worth"), systemImage: "magnifyingglass")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DecisionColor.of(.sell, theme: theme))
            }
            HStack(spacing: 6) {
                ForEach(Decision.allCases) { decision in
                    let chosen = item.decision == decision
                    let tint = DecisionColor.of(decision, theme: theme)
                    Button {
                        Haptics.tick()
                        onDecide(decision)
                    } label: {
                        Label(decision.title, systemImage: decision.systemImage)
                            .labelStyle(.titleAndIcon)
                            .font(.caption.weight(.bold))
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(chosen ? AnyShapeStyle(tint) : AnyShapeStyle(tint.opacity(0.12)), in: RoundedRectangle(cornerRadius: 6))
                            .foregroundStyle(chosen ? AnyShapeStyle(Color.white) : AnyShapeStyle(tint))
                            .overlay {
                                if item.decision == nil && decision == item.suggestion {
                                    RoundedRectangle(cornerRadius: 6).strokeBorder(tint, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(decision.title)
                    .accessibilityAddTraits(chosen ? .isSelected : [])
                    .accessibilityHint(decision == item.suggestion ? T("item.suggested.a11y") : "")
                }
            }
        }
        .padding(.vertical, 6)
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

/// Zeitspanne einer Aufgabe, z. B. "10–15 Min.".
enum TimeText {
    static func range(_ task: PlanTask) -> String {
        task.minutesMin == task.minutesMax ? T("time.single", task.minutesMax) : T("time.range", task.minutesMin, task.minutesMax)
    }
}

/// Wächst mit jedem Ausmist-Tag: eine Treppe aus aufsummierten Minuten, ein Balken je aktivem Tag.
struct GrowingSteps: View {
    @Environment(\.theme) private var theme
    let sessions: [FocusSession]
    let letGo: Int

    private var days: [(day: Date, total: Int)] {
        let calendar = Calendar.current
        var perDay: [Date: Int] = [:]
        for session in sessions { perDay[calendar.startOfDay(for: session.date), default: 0] += session.minutes }
        var running = 0
        var out: [(day: Date, total: Int)] = []
        for day in perDay.keys.sorted() {
            running += perDay[day] ?? 0
            out.append((day, running))
        }
        return Array(out.suffix(21))
    }

    var body: some View {
        let points = days
        let top = max(points.last?.total ?? 1, 1)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("grow.title")).font(theme.font(.headline, weight: .bold))
                Spacer()
                Text(T("grow.letgo", letGo)).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
            }
            if points.isEmpty {
                Text(T("grow.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            } else {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(Array(points.enumerated()), id: \.offset) { index, point in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(index == points.count - 1 ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.35)))
                            .frame(maxWidth: 18)
                            .frame(height: max(6, 70 * CGFloat(point.total) / CGFloat(top)))
                    }
                    Spacer(minLength: 0)
                }
                .frame(height: 72, alignment: .bottom)
                Text(T("grow.sub", points.count, points.last?.total ?? 0)).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}
