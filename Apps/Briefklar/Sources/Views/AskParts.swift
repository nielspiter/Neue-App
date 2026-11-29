import SwiftUI
import PhotoCore

// MARK: - Rückfrage zum Ergebnis

/// Antwort auf die Rückfrage, oben im Ergebnis.
struct AnswerCard: View {
    @Environment(\.theme) private var theme
    let question: String
    let answer: String

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(question, systemImage: "questionmark.bubble.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accentSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(answer)
                    .font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
        .accessibilityElement(children: .combine)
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
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("ask.title"), systemImage: "bubble.left.and.text.bubble.right")
                    .font(theme.font(.headline, weight: .semibold))
                if asksLeft > 0 {
                    Text(T("ask.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(suggestions, id: \.self) { suggestion in
                        Button { onAsk(suggestion) } label: {
                            Label(suggestion, systemImage: "arrow.turn.down.right")
                                .font(theme.font(.subheadline))
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.accentSecondary)
                    }
                    HStack(spacing: 8) {
                        TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                            .lineLimit(1...4)
                            .focused($focused)
                            .submitLabel(.send)
                            .onSubmit(send)
                            .textFieldStyle(.roundedBorder)
                        Button(action: send) {
                            Image(systemName: "arrow.up.circle.fill").font(.title2)
                        }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel(T("ask.send"))
                    }
                    Text(T("ask.left", asksLeft)).font(theme.font(.caption)).foregroundStyle(.secondary)
                } else {
                    Text(T("ask.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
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
