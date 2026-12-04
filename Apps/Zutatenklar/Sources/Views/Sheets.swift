import SwiftUI
import SwiftData
import PhotoCore

/// "Ich weiß mehr": eigene Angabe zur Herkunft (z. B. Antwort des Herstellers). Wird sofort neu abgeglichen (A11).
struct OverrideSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    let result: IngredientResult
    let current: Override?
    let onSave: (Override?) -> Void

    @State private var source: Source = .plant
    @State private var alcoholFree = true

    private static let choices: [Source] = [.plant, .syntheticOrMineral, .microbial, .dairy, .egg, .bee, .fish, .beef, .poultry, .otherMeat, .pork, .insect, .alcohol]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(result.displayName).font(theme.font(.headline, weight: .semibold))
                    if let entry = result.entry { Text(entry.why).font(theme.font(.footnote)).foregroundStyle(.secondary) }
                }
                Section {
                    Picker(T("override.source"), selection: $source) {
                        ForEach(Self.choices, id: \.self) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text(T("override.source"))
                } footer: {
                    Text(T("override.footer"))
                }
                if result.ingredient.alcohol || result.entry?.id == "aroma" {
                    Section {
                        Toggle(T("override.alcoholfree"), isOn: $alcoholFree)
                    }
                }
                if current != nil {
                    Section {
                        Button(T("override.remove"), role: .destructive) {
                            onSave(nil)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(T("result.knowmore"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(Override(source: source, alcoholFree: alcoholFree))
                        dismiss()
                    }
                }
            }
            .onAppear {
                source = current?.source ?? (result.ingredient.source == .unknown ? .plant : result.ingredient.source)
                alcoholFree = current?.alcoholFree ?? !result.ingredient.alcohol
            }
        }
        .presentationDetents([.large])
    }
}

/// Gelesenen Text berichtigen: eine Zutat pro Zeile. Neue Zeilen prüft die Tabelle, unbekannte gelten als fraglich.
struct EditTextSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    let reading: LabelReading
    let onSave: (LabelReading) -> Void

    @State private var text = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("edit.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                TextEditor(text: $text)
                    .font(theme.font(.body))
                    .padding(8)
                    .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 12))
                    .accessibilityLabel(T("edit.title"))
            }
            .padding(16)
            .navigationTitle(T("edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("edit.recheck")) {
                        onSave(TextEdit.apply(text, to: reading))
                        dismiss()
                    }
                }
            }
            .onAppear { text = reading.ingredients.map(\.printed).joined(separator: "\n") }
        }
    }
}

/// Reine Logik für die Text-Berichtigung (getestet).
enum TextEdit {
    static func apply(_ text: String, to reading: LabelReading) -> LabelReading {
        var known: [String: ReadIngredient] = [:]
        for item in reading.ingredients { known[Lexicon.fold(item.printed)] = item }
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        var copy = reading
        copy.ingredients = lines.map { known[Lexicon.fold($0)] ?? ReadIngredient.typed($0) }
        copy.rawText = lines.joined(separator: ", ")
        return copy
    }
}

/// Fertige Frage an den Hersteller (V1): kopieren oder teilen, dann als "gefragt" vormerken.
struct AskMakerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Bindable var check: Check
    let questions: [String]
    let results: [IngredientResult]

    @State private var copied = false

    private var body_: String { MakerQuestion.text(productName: check.productName, brand: check.brand, results: results) }
    private var subject: String { MakerQuestion.subject(productName: check.productName) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("ask.intro.hint")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(subject).font(theme.font(.headline, weight: .semibold))
                        Text(body_).font(theme.font(.body)).textSelection(.enabled)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardSurface()
                    Button {
                        UIPasteboard.general.string = "\(subject)\n\n\(body_)"
                        copied = true
                        markAsked()
                        Haptics.success()
                    } label: {
                        Label(copied ? T("ask.copied") : T("ask.copy"), systemImage: copied ? "checkmark" : "doc.on.doc")
                    }
                    .buttonStyle(.primary)
                    ShareLink(item: "\(subject)\n\n\(body_)", subject: Text(subject)) {
                        Label(T("ask.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.secondary)
                    .simultaneousGesture(TapGesture().onEnded { markAsked() })
                    Text(T("ask.where")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("ask.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }

    private func markAsked() {
        guard check.askedMakerAt == nil else { return }
        check.askedMakerAt = .now
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        AnswerReminder.schedule(for: check)
    }
}

/// "Fehler melden" (B2.3 / P7): selbst berichtigen oder einen Hinweis an Zutatenklar schicken, ohne Foto.
struct ReportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let check: Check
    let results: [IngredientResult]
    let onCorrect: () -> Void

    private var report: String {
        let lines = results.map { r in
            let verdicts = r.perDiet.sorted { $0.key.rawValue < $1.key.rawValue }
                .map { "\($0.key.rawValue)=\($0.value.verdict.word)" }.joined(separator: ", ")
            return "- \(r.ingredient.printed) [\(r.entry?.id ?? r.ingredient.source.rawValue)] \(verdicts)"
        }
        return ([T("report.text.head", check.displayName), ""] + lines + ["", T("report.text.tail", Lexicon.shared.version)])
            .joined(separator: "\n")
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button { dismiss(); onCorrect() } label: { Label(T("report.correct"), systemImage: "pencil") }
                } footer: { Text(T("report.correct.d")) }
                Section {
                    ShareLink(item: report, subject: Text(T("report.subject"))) {
                        Label(T("report.send"), systemImage: "paperplane")
                    }
                    if let support = core.config.legal.support {
                        Link(destination: support) { Label(T("report.support"), systemImage: "questionmark.circle") }
                    }
                } footer: { Text(T("report.send.d")) }
                Section {
                    Text(T("report.authority"))
                        .font(theme.font(.footnote))
                }
            }
            .navigationTitle(T("report.button"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}

/// Rückfrage zu einer Zutat (Messlatte Nr. 32): Vorschläge oder eigene Frage, Antwort ohne Foto.
/// Übertragen werden nur Frage und Zusammenfassung der Zutat, nie das Profil. Die Einstufung bleibt unverändert.
struct AskIngredientSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let result: IngredientResult
    let reading: LabelReading
    let onKnowMore: () -> Void

    @State private var question = ""
    @State private var asked = ""
    @State private var answer: IngredientAnswer?
    @State private var loading = false
    @State private var failed = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(result.displayName).font(theme.font(.headline, weight: .semibold))
                    ForEach(IngredientQuestion.suggestions(for: result.ingredient), id: \.self) { suggestion in
                        Button {
                            Task { await ask(suggestion) }
                        } label: {
                            Label(suggestion, systemImage: "questionmark.bubble")
                        }
                        .disabled(loading)
                    }
                } footer: {
                    Text(T("followup.privacy"))
                }
                Section {
                    TextField(T("followup.placeholder"), text: $question, axis: .vertical)
                        .lineLimit(1...4)
                        .submitLabel(.send)
                        .onSubmit { Task { await ask(question) } }
                    Button(T("followup.send")) { Task { await ask(question) } }
                        .disabled(loading || question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                if loading {
                    Section { HStack { ProgressView(); Text(T("followup.loading")).foregroundStyle(.secondary) } }
                }
                if failed {
                    Section { Text(T("followup.error")).foregroundStyle(.secondary) }
                }
                if let answer {
                    Section {
                        Text(asked).font(theme.font(.subheadline, weight: .semibold))
                        Text(answer.answer).font(theme.font(.body)).textSelection(.enabled)
                        if answer.needs == .maker {
                            Label(T("followup.needs.maker"), systemImage: "envelope").font(theme.font(.footnote))
                        } else if answer.needs == .photo {
                            Label(T("followup.needs.photo"), systemImage: "camera").font(theme.font(.footnote))
                        }
                        Button(T("result.knowmore")) {
                            dismiss()
                            onKnowMore()
                        }
                    } header: {
                        Text(T("followup.answer"))
                    } footer: {
                        Text(T("followup.footer"))
                    }
                }
            }
            .navigationTitle(T("followup.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
    }

    private func ask(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !loading else { return }
        loading = true
        failed = false
        defer { loading = false }
        do {
            let reply = try await core.analysis.followUp(
                IngredientAnswer.self, question: trimmed,
                previousResult: IngredientQuestion.summary(for: result.ingredient, reading: reading),
                recipeID: IngredientQuestion.recipeID
            )
            asked = trimmed
            answer = reply
            question = ""
        } catch {
            failed = true
        }
    }
}

/// Tagesgrenze erreicht: ruhig, ohne Kaufhinweis, mit den freien Wegen.
struct DailyCapSheet: View {
    @Environment(\.theme) private var theme
    let onLexicon: () -> Void
    let onShelf: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("cap.title", CheckGate.dailyCap)).font(theme.heading(.title3))
            Text(T("cap.body")).font(theme.font(.body)).foregroundStyle(.secondary)
            Button(action: onLexicon) { Label(T("cap.lexicon"), systemImage: "books.vertical").frame(maxWidth: .infinity) }
                .buttonStyle(.primary)
            Button(action: onShelf) { Label(T("cap.shelf"), systemImage: "square.grid.3x2").frame(maxWidth: .infinity) }
                .buttonStyle(.secondary)
        }
        .padding(24)
    }
}

/// Weg ohne KI (SOLL M2): Zutaten selbst eintippen oder einfügen. Abgleich nur auf dem iPhone, kein Senden, kein Abo nötig.
struct TypeIngredientsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    let onCheck: (LabelReading) -> Void

    // Entwurf bleibt erhalten, wenn das Blatt weggewischt oder die App verlassen wird (Leitfaden Nr. 8).
    @AppStorage("typed.draft.name") private var name = ""
    @AppStorage("typed.draft.text") private var text = ""
    @State private var sent = false

    private var reading: LabelReading { TypedCheck.reading(name: name, text: text) }

    var body: some View {
        NavigationStack {
            Form {
                Section { TextField(T("type.name.placeholder"), text: $name) } header: { Text(T("type.name")) }
                Section {
                    TextEditor(text: $text)
                        .frame(minHeight: 160)
                        .accessibilityLabel(T("type.list"))
                } header: { Text(T("type.list")) } footer: { Text(T("type.hint")) }
            }
            .navigationTitle(T("type.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("type.check")) {
                        // Doppeltipp legt genau einen Eintrag an (Leitfaden Nr. 6).
                        guard !sent else { return }
                        sent = true
                        onCheck(reading)
                        name = ""; text = ""
                        dismiss()
                    }
                    .disabled(!reading.isUsable || sent)
                }
            }
        }
    }
}

/// Reine Logik für den Weg ohne KI (getestet): Kommas, Semikolons und Zeilen trennen, Klammern bleiben zusammen.
enum TypedCheck {
    static func split(_ text: String) -> [String] {
        var parts: [String] = []
        var current = ""
        var depth = 0
        for ch in text {
            switch ch {
            case "(", "[": depth += 1; current.append(ch)
            case ")", "]": depth = max(0, depth - 1); current.append(ch)
            case ",", ";", "\n", "\r\n":
                if depth == 0 { parts.append(current); current = "" } else { current.append(ch) }
            default: current.append(ch)
            }
        }
        parts.append(current)
        return parts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "."))) }
            .filter { !$0.isEmpty }
    }

    static func reading(name: String, text: String) -> LabelReading {
        let items = split(text)
        return LabelReading(isIngredientList: !items.isEmpty, readable: .full,
                            product: ProductInfo(name: name.trimmingCharacters(in: .whitespaces), brand: "", labelLanguage: ""),
                            rawText: items.joined(separator: ", "), ingredients: items.map(ReadIngredient.typed),
                            seals: [], mayContain: [], photoTip: "").cleaned
    }
}
