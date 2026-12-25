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
        PlainSection(title: T("ask.title")) {
            if asksLeft > 0 {
                Text(T("ask.body")).font(.post(.body)).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    Perforation()
                    ForEach(suggestions, id: \.self) { suggestion in
                        ActionRow(title: suggestion) { onAsk(suggestion) }
                        Perforation()
                    }
                }
                TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                    .font(.post(.body))
                    .lineLimit(1...4)
                    .focused($focused)
                    .frame(minHeight: 52)
                    .overlay(alignment: .bottom) { Perforation() }
                HStack(alignment: .firstTextBaseline) {
                    Button(T("ask.send")) {
                        focused = false
                        onAsk(question)
                    }
                    .buttonStyle(.textLink)
                    .disabled(question.isEmpty)
                    Spacer(minLength: 12)
                    Text(T("ask.left", asksLeft)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                }
            } else {
                Text(T("ask.none")).font(.post(.body)).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
