import SwiftUI

/// Ein Schritt im Fahrplan (wie bei der Paketverfolgung).
public struct RoadmapStep: Identifiable {
    public enum Status { case done, current, upcoming }

    public let id: String
    public let title: String
    public let detail: String
    public let state: Status
    public let actionTitle: String?
    public let action: (() -> Void)?
    /// Optional: zweiter, zurückhaltender Knopf beim aktuellen Schritt (z. B. "Rückgängig").
    public let secondaryTitle: String?
    public let secondaryAction: (() -> Void)?
    /// Optional: eigenes Symbol (SF Symbol) statt Nummer bzw. Punkt, solange der Schritt nicht erledigt ist.
    public let systemImage: String?

    public init(
        id: String, title: String, detail: String, state: Status,
        actionTitle: String? = nil, action: (() -> Void)? = nil,
        secondaryTitle: String? = nil, secondaryAction: (() -> Void)? = nil,
        systemImage: String? = nil
    ) {
        self.systemImage = systemImage
        self.id = id
        self.title = title
        self.detail = detail
        self.state = state
        self.actionTitle = actionTitle
        self.action = action
        self.secondaryTitle = secondaryTitle
        self.secondaryAction = secondaryAction
    }
}

/// Fahrplan: erledigte Schritte mit Haken, aktueller Schritt hervorgehoben mit Knopf, nächste Schritte grau.
/// Darstellung je nach `theme.layout.roadmap` oder ausdrücklich über `style`.
public struct RoadmapView: View {
    @Environment(\.theme) private var theme
    let steps: [RoadmapStep]
    let style: LayoutVariants.Roadmap?

    public init(steps: [RoadmapStep], style: LayoutVariants.Roadmap? = nil) {
        self.steps = steps
        self.style = style
    }

    private var progress: Double {
        guard !steps.isEmpty else { return 0 }
        return Double(steps.filter { $0.state == .done }.count) / Double(steps.count)
    }

    public var body: some View {
        switch style ?? theme.layout.roadmap {
        case .timeline: timeline
        case .cards: cards
        case .stepper: stepper
        }
    }

    // MARK: Nummerierte Karten

    private var cards: some View {
        VStack(spacing: 10) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        switch step.state {
                        case .done:
                            Image(systemName: "checkmark")
                                .font(.subheadline.weight(.heavy))
                                .foregroundStyle(theme.onAccent)
                        case .current, .upcoming:
                            if let symbol = step.systemImage {
                                Image(systemName: symbol)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(step.state == .current ? theme.onAccent : .secondary)
                            } else {
                                Text("\(index + 1)")
                                    .font(theme.font(.subheadline, weight: .bold))
                                    .foregroundStyle(step.state == .current ? theme.onAccent : .secondary)
                            }
                        }
                    }
                    .frame(width: 34, height: 34)
                    .background(
                        step.state == .upcoming ? AnyShapeStyle(Color.secondary.opacity(0.14)) : theme.actionFill,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .opacity(step.state == .done ? 0.55 : 1)
                    stepTexts(step)
                    Spacer(minLength: 0)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardSurface(selected: step.state == .current)
                .opacity(step.state == .upcoming ? 0.75 : 1)
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Punkte-Leiste mit großem aktuellen Schritt

    private var stepper: some View {
        let currentIndex = steps.firstIndex { $0.state == .current }
        return Card {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                        marker(step)
                            .scaleEffect(step.state == .current ? 1 : 0.8)
                        if index < steps.count - 1 {
                            Rectangle()
                                .fill(step.state == .done ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.25)))
                                .frame(height: 3)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .accessibilityHidden(true)
                if let currentIndex {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L("roadmap.stepOf", currentIndex + 1, steps.count))
                            .font(theme.font(.caption, weight: .semibold), premium: .note)
                            .foregroundStyle(theme.system == .premium ? AnyShapeStyle(.secondary) : AnyShapeStyle(theme.accent))
                        stepTexts(steps[currentIndex])
                    }
                    if currentIndex + 1 < steps.count {
                        Text(L("roadmap.then", steps[currentIndex + 1].title))
                            .font(theme.font(.footnote), premium: .note)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Label(L("roadmap.allDone"), systemImage: "checkmark.seal.fill")
                        .font(theme.font(.headline, weight: .bold), premium: .bodyStrong)
                        .foregroundStyle(theme.system == .premium ? AnyShapeStyle(.primary) : AnyShapeStyle(theme.accent))
                }
            }
        }
    }

    private func stepTexts(_ step: RoadmapStep) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(step.title)
                .font(theme.font(step.state == .current ? .headline : .subheadline, weight: step.state == .current ? .bold : .semibold),
                      premium: step.state == .current ? .bodyStrong : .body)
                .foregroundStyle(step.state == .upcoming ? .secondary : .primary)
                .strikethrough(step.state == .done && (style ?? theme.layout.roadmap) == .cards, color: .secondary)
            Text(step.detail)
                .font(theme.font(.footnote), premium: .note)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if step.state == .current {
                stepActions(step)
                    .padding(.top, 4)
            }
        }
    }

    // MARK: Senkrechte Linie (Paketverfolgung)

    private var timeline: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(L("roadmap.progress", Int(progress * 100)))
                        .font(theme.font(.subheadline, weight: .semibold), premium: .note)
                        .foregroundStyle(theme.system == .premium ? AnyShapeStyle(.secondary) : AnyShapeStyle(theme.accent))
                    Spacer()
                }
                ProgressView(value: progress).tint(theme.accent)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                        row(step, isLast: index == steps.count - 1)
                    }
                }
            }
        }
    }

    private func row(_ step: RoadmapStep, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                marker(step)
                if !isLast {
                    Rectangle()
                        .fill(step.state == .done ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.25)))
                        .frame(width: 3)
                        .frame(minHeight: 26)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(step.title)
                    .font(theme.font(step.state == .current ? .headline : .subheadline, weight: step.state == .current ? .bold : .semibold),
                      premium: step.state == .current ? .bodyStrong : .body)
                    .foregroundStyle(step.state == .upcoming ? .secondary : .primary)
                Text(step.detail)
                    .font(theme.font(.footnote), premium: .note)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if step.state == .current {
                    stepActions(step)
                        .padding(.top, 4)
                }
            }
            .padding(.bottom, isLast ? 0 : 14)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    /// Knöpfe des aktuellen Schritts: Hauptaktion gefüllt, zweite Aktion schlicht daneben.
    @ViewBuilder
    private func stepActions(_ step: RoadmapStep) -> some View {
        if step.action != nil || step.secondaryAction != nil {
            HStack(spacing: 10) {
                if let actionTitle = step.actionTitle, let action = step.action {
                    Button(actionTitle, action: action)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.capsule)
                        .tint(theme.accent)
                }
                if let secondaryTitle = step.secondaryTitle, let secondaryAction = step.secondaryAction {
                    Button(secondaryTitle, action: secondaryAction)
                        .font(theme.font(.subheadline, weight: .medium))
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .tint(theme.accent)
                }
            }
        }
    }

    @ViewBuilder
    private func marker(_ step: RoadmapStep) -> some View {
        switch step.state {
        case .done:
            Image(systemName: "checkmark")
                .font(.caption.weight(.heavy))
                .foregroundStyle(theme.onAccent)
                .frame(width: 26, height: 26)
                .background(theme.accent, in: Circle())
        case .current:
            Circle()
                .fill(theme.system == .premium ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.gradient))
                .frame(width: 26, height: 26)
                .overlay {
                    if let symbol = step.systemImage {
                        Image(systemName: symbol).font(.caption2.weight(.bold)).foregroundStyle(theme.onAccent)
                    } else {
                        Circle().fill(.white).frame(width: 9, height: 9)
                    }
                }
                .accentGlow(theme, opacity: 0.5, radius: 6)
        case .upcoming:
            Circle()
                .strokeBorder(Color.secondary.opacity(0.4), lineWidth: step.systemImage == nil ? 3 : 2)
                .frame(width: 26, height: 26)
                .overlay {
                    if let symbol = step.systemImage {
                        Image(systemName: symbol).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                    }
                }
        }
    }
}
