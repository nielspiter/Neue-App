import SwiftUI
import PhotoCore

/// Nachfragen zum Ergebnis mit demselben Foto: ein Tipp genügt.
struct FollowUpSection: View {
    struct Exchange: Identifiable { let id = UUID(); let question: String; let answer: String }
    struct FollowUpError: Error { let message: String }

    let isPiece: Bool
    let questionsLeft: Int
    /// Stellt die Frage; gibt Antwort oder Fehlertext zurück.
    let ask: (String) async -> Result<String, FollowUpError>
    @State private var exchanges: [Exchange] = []
    @State private var text = ""
    @State private var busy = false
    @State private var problem: String?

    private var presets: [String] {
        isPiece ? [T("ask.piece.1"), T("ask.piece.2"), T("ask.piece.3")] : [T("ask.outfit.1"), T("ask.outfit.2"), T("ask.outfit.3")]
    }

    private var clean: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("ask.title")).padding(.bottom, 4)
            ForEach(exchanges) { item in
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.question).font(Face.strong).foregroundStyle(Tone.ink)
                    Text(item.answer).font(Face.body).foregroundStyle(Tone.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 12).overlay(alignment: .bottom) { Hairline() }
            }
            if questionsLeft > 0 {
                ForEach(presets.filter { preset in !exchanges.contains { $0.question == preset } }, id: \.self) { preset in
                    Button { send(preset) } label: { TapRow(title: preset) }.buttonStyle(.plain).disabled(busy)
                }
                HStack(alignment: .bottom, spacing: 8) {
                    TextField(T("ask.placeholder"), text: $text, axis: .vertical).lineLimit(1...4).font(Face.body)
                        .padding(.horizontal, 16).padding(.vertical, 12).frame(minHeight: 48)
                        .background(Tone.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    Button { send(text) } label: {
                        Group {
                            if busy { ProgressView().tint(Tone.ink) } else { Image(systemName: "arrow.up").font(.system(size: 17, weight: .semibold)) }
                        }
                        .foregroundStyle(clean.isEmpty ? Tone.muted : Tone.onInk)
                        .frame(width: 48, height: 48)
                        .background(clean.isEmpty || busy ? Tone.soft : Tone.ink, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(busy || clean.isEmpty)
                    .accessibilityLabel(T("ask.send"))
                }
                .padding(.top, 14)
            }
            Text(problem ?? (questionsLeft > 0 ? T("ask.footer", questionsLeft) : T("ask.none.left")))
                .font(Face.small).foregroundStyle(problem == nil ? Tone.muted : Tone.warn)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
        }
    }

    private func send(_ raw: String) {
        let question = String(raw.trimmingCharacters(in: .whitespacesAndNewlines).prefix(280))
        guard !question.isEmpty, !busy else { return }
        Keyboard.hide()
        busy = true
        problem = nil
        Task { @MainActor in
            let result = await ask(question)
            busy = false
            switch result {
            case .success(let answer):
                withAnimation(Moves.snappy) { exchanges.append(Exchange(question: question, answer: answer)) }
                text = ""
            case .failure(let error):
                problem = error.message
            }
        }
    }
}
