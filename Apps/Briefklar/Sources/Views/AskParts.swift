import SwiftUI
import PhotoCore

/// Gespeicherte Rückfragen mit Antwort, die neueste zuerst.
struct AnswersBlock: View {
    let questions: [AskedQuestion]

    var body: some View {
        ForEach(Array(questions.reversed().enumerated()), id: \.offset) { _, asked in
            PlainSection(title: asked.question) {
                Text(asked.answer).font(.post(.body)).textSelection(.enabled).readingDirection(of: asked.answer)
            }
        }
    }
}

/// „Frag nach“: Vorschläge als Zeilen mit Pfeil oder eine eigene Frage. Dieselben Fotos werden dazu neu ausgewertet.
struct AskBlock: View {
    let asksLeft: Int
    let suggestions: [String]
    let onAsk: (String) -> Void
    @State private var text = ""
    @FocusState private var focused: Bool

    private var question: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if asksLeft > 0 {
                Text(T("ask.body")).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    ForEach(suggestions, id: \.self) { suggestion in
                        PostRow(title: suggestion) { onAsk(suggestion) }
                    }
                    Rule()
                }
                TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                    .font(.post(.body))
                    .lineLimit(1...4)
                    .focused($focused)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 52)
                    .background(Palette.field, in: RoundedRectangle(cornerRadius: 14))
                Button(T("ask.send")) {
                    focused = false
                    onAsk(question)
                }
                .buttonStyle(.ink)
                .disabled(question.isEmpty)
                Text(T("ask.left", asksLeft)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
            } else {
                Text(T("ask.none")).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
