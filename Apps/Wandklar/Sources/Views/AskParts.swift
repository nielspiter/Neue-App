import SwiftUI
import PhotoCore

// MARK: - Rückfrage zum Ergebnis

/// Antwort auf die Rückfrage, oben im Ergebnis.
struct AnswerCard: View {
    @Environment(\.theme) private var theme
    let question: String
    let answer: String
    /// Die App rät vom Selbst-Entfernen ab: Das steht vor jeder Antwort der KI.
    var isBlocked = false

    var body: some View {
        Group {
            VStack(alignment: .leading, spacing: 10) {
                Text(question)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                if isBlocked {
                    Text(T("ask.blocked")).font(Style.heading(17)).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(answer)
                    .font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
        .softCard()
        .accessibilityElement(children: .combine)
    }
}

extension AskCard {
    /// Vorschläge zum Antippen. Die Frage nach dem Selbst-Entfernen steht nur dort, wo die App es erlaubt.
    static func suggestions(_ decision: RemovalDecision) -> [String] {
        (decision.allowsSelfRemoval ? [T("ask.suggest.1")] : []) + [T("ask.suggest.2"), T("ask.suggest.3")]
    }
}

/// „Frag nach“: eigene Frage oder ein Vorschlag; dieselben Fotos werden mit der Frage neu ausgewertet.
struct AskCard: View {
    @Environment(\.theme) private var theme
    let asksLeft: Int
    let suggestions: [String]
    let onAsk: (String) -> Void
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        ReportCard(title: T("ask.title")) {
            if asksLeft > 0 {
                Text(T("ask.body")).font(theme.font(.subheadline)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(suggestions, id: \.self) { suggestion in
                    Button { onAsk(suggestion) } label: {
                        LinkRow(title: suggestion, last: suggestion == suggestions.last)
                    }
                    .buttonStyle(.plain)
                }
                HStack(spacing: 8) {
                    TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                        .lineLimit(1...4)
                        .focused($focused)
                        .submitLabel(.send)
                        .onSubmit(send)
                        .padding(12)
                        .background(Style.soft, in: RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous))
                    Button(action: send) {
                        Image(systemName: "arrow.up.circle.fill").font(.largeTitle).foregroundStyle(Style.ink)
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel(T("ask.send"))
                }
                Text(T("ask.left", asksLeft)).font(theme.font(.caption)).foregroundStyle(Style.mute)
            } else {
                Text(T("ask.none")).font(theme.font(.subheadline)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func send() {
        let question = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }
        focused = false
        onAsk(question)
    }
}
