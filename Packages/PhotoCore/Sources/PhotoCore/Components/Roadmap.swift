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

    public init(id: String, title: String, detail: String, state: Status, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.id = id
        self.title = title
        self.detail = detail
        self.state = state
        self.actionTitle = actionTitle
        self.action = action
    }
}

/// Fahrplan: erledigte Schritte mit Haken, aktueller Schritt hervorgehoben mit Knopf, nächste Schritte grau.
public struct RoadmapView: View {
    @Environment(\.theme) private var theme
    let steps: [RoadmapStep]

    public init(steps: [RoadmapStep]) { self.steps = steps }

    private var progress: Double {
        guard !steps.isEmpty else { return 0 }
        return Double(steps.filter { $0.state == .done }.count) / Double(steps.count)
    }

    public var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(L("roadmap.progress", Int(progress * 100)))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(theme.accent)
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
                marker(step.state)
                if !isLast {
                    Rectangle()
                        .fill(step.state == .done ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.25)))
                        .frame(width: 3)
                        .frame(minHeight: 26)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(step.title)
                    .font(theme.font(step.state == .current ? .headline : .subheadline, weight: step.state == .current ? .bold : .semibold))
                    .foregroundStyle(step.state == .upcoming ? .secondary : .primary)
                Text(step.detail)
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if step.state == .current, let actionTitle = step.actionTitle, let action = step.action {
                    Button(actionTitle, action: action)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.capsule)
                        .tint(theme.accent)
                        .padding(.top, 4)
                }
            }
            .padding(.bottom, isLast ? 0 : 14)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func marker(_ state: RoadmapStep.Status) -> some View {
        switch state {
        case .done:
            Image(systemName: "checkmark")
                .font(.caption.weight(.heavy))
                .foregroundStyle(theme.onAccent)
                .frame(width: 26, height: 26)
                .background(theme.accent, in: Circle())
        case .current:
            Circle()
                .fill(theme.gradient)
                .frame(width: 26, height: 26)
                .overlay(Circle().fill(.white).frame(width: 9, height: 9))
                .shadow(color: theme.accent.opacity(0.5), radius: 6)
        case .upcoming:
            Circle()
                .strokeBorder(Color.secondary.opacity(0.4), lineWidth: 3)
                .frame(width: 26, height: 26)
        }
    }
}
