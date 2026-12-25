import SwiftUI

/// Rahmen aller Blätter: Titel in eigener Zeile, Kreuz rechts, Inhalt zum Scrollen, ein Knopf unten.
struct SheetFrame<Content: View>: View {
    let title: String
    let button: String
    var disabled = false
    let onClose: () -> Void
    let onButton: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 8) {
                Text(title).sectionTitle().padding(.top, 10)
                Spacer(minLength: 0)
                CloseButton(action: onClose)
            }
            .padding(.leading, 24)
            .padding(.trailing, 10)
            .padding(.top, 14)
            ScrollView {
                VStack(alignment: .leading, spacing: 22) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            Button(button, action: onButton)
                .buttonStyle(InkButton())
                .disabled(disabled)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .accessibilityIdentifier("sheet.confirm")
        }
        .background(Ink.page.ignoresSafeArea())
    }
}

/// Eingabefeld mit Namen darüber und sichtbarem Rand.
struct InkField: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Color(red: 0.463, green: 0.482, blue: 0.525)), axis: .vertical)
                .font(.body)
                .foregroundStyle(Ink.text)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .frame(minHeight: 52)
                .background(Ink.sheet, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Ink.line, lineWidth: 1) }
                .accessibilityLabel(label)
        }
    }
}

/// Nachfragen oder etwas ergänzen. Dieselben Fotos werden mit den Angaben noch einmal ausgewertet.
struct AskSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onAsk: ([String: String]) -> Void
    @State private var question = ""
    @State private var fact = ""

    /// Schlüssel sind die Feldnamen in der Sprache der App, wie im gemeinsamen Korrektur-Blatt.
    static func additions(question: String, fact: String) -> [String: String] {
        var out: [String: String] = [:]
        let asked = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let known = fact.trimmingCharacters(in: .whitespacesAndNewlines)
        if !asked.isEmpty { out[T("ask.question")] = asked }
        if !known.isEmpty { out[T("ask.fact")] = known }
        return out
    }

    private var additions: [String: String] { Self.additions(question: question, fact: fact) }

    var body: some View {
        SheetFrame(title: T("ask.button"), button: T("ask.send"), disabled: additions.isEmpty, onClose: { dismiss() }, onButton: {
            let values = additions
            dismiss()
            onAsk(values)
        }) {
            InkField(label: T("ask.question"), placeholder: T("ask.question.p"), text: $question)
            InkField(label: T("ask.fact"), placeholder: T("ask.fact.p"), text: $fact)
            Text(T("ask.foot")).font(.subheadline).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
        }
        .presentationDetents([.large])
        .presentationBackground(Ink.page)
    }
}
