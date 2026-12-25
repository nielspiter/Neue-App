import SwiftUI
import PhotoCore

/// Nachfragen zum Ergebnis mit demselben Foto, wie in einem Chat, aber mit einem Tipper und mit dem eigenen Schrank im Blick.
struct FollowUpSection: View {
    @Environment(\.theme) private var theme
    struct Exchange: Identifiable { let id = UUID(); let question: String; let answer: String }

    let isPiece: Bool
    let questionsLeft: Int
    /// Stellt die Frage; gibt Antwort oder Fehlertext zurück.
    let ask: (String) async -> Result<String, FollowUpError>
    @State private var exchanges: [Exchange] = []
    @State private var text = ""
    @State private var busy = false
    @State private var problem: String?

    struct FollowUpError: Error { let message: String }

    private var presets: [String] {
        isPiece
            ? [T("ask.piece.1"), T("ask.piece.2"), T("ask.piece.3")]
            : [T("ask.outfit.1"), T("ask.outfit.2"), T("ask.outfit.3")]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("ask.title"))
            ForEach(exchanges) { item in
                Card(padding: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(item.question, systemImage: "questionmark.bubble").font(theme.font(.subheadline, weight: .semibold))
                        Text(item.answer).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            if questionsLeft > 0 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(presets, id: \.self) { preset in
                            Button { send(preset) } label: { TagLabel(text: preset, systemImage: "sparkles") }
                                .buttonStyle(.plain)
                                .disabled(busy)
                        }
                    }
                }
                HStack(spacing: 8) {
                    TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                        .lineLimit(1...3)
                        .padding(10)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button { send(text) } label: {
                        if busy { ProgressView() } else { Image(systemName: "arrow.up.circle.fill").font(.title2) }
                    }
                    .foregroundStyle(theme.accent)
                    .disabled(busy || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel(T("ask.send"))
                }
                Text(T("ask.footer", questionsLeft)).font(theme.font(.caption)).foregroundStyle(.secondary)
            } else {
                Text(T("ask.none.left")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            if let problem {
                Label(problem, systemImage: "exclamationmark.triangle").font(theme.font(.footnote)).foregroundStyle(.orange)
            }
        }
    }

    private func send(_ raw: String) {
        let question = String(raw.trimmingCharacters(in: .whitespacesAndNewlines).prefix(280))
        guard !question.isEmpty, !busy else { return }
        busy = true
        problem = nil
        Task {
            let result = await ask(question)
            busy = false
            switch result {
            case .success(let answer):
                withAnimation(.spring) { exchanges.append(Exchange(question: question, answer: answer)) }
                text = ""
            case .failure(let error):
                problem = error.message
            }
        }
    }
}
