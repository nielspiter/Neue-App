import SwiftUI
import SwiftData
import PhotoCore

/// "Ich weiß mehr": eigene Angabe zur Herkunft (z. B. Antwort des Herstellers). Wird sofort neu abgeglichen (A11).
struct OverrideSheet: View {
    @Environment(\.dismiss) private var dismiss
    let result: IngredientResult
    let current: Override?
    let onSave: (Override?) -> Void

    /// Nichts vorausgewählt: Eine Angabe ohne Wissen würde aus „fraglich“ still eine Entwarnung machen.
    @State private var source: Source?
    @State private var alcoholFree = false

    static let choices: [Source] = [.plant, .syntheticOrMineral, .microbial, .dairy, .egg, .bee, .fish, .shellfish, .beef,
                                    .poultry, .pork, .otherMeat, .animalUnspecified, .insect, .alcohol]

    /// Nach Alkohol fragen, wenn er auf der Packung steht oder laut Tabelle vorkommen kann (z. B. Aroma).
    static func asksAboutAlcohol(_ result: IngredientResult, lexicon: Lexicon = .shared) -> Bool {
        result.ingredient.alcohol || lexicon.mentionsCarrierAlcohol(result.ingredient)
            || (result.entry.map { $0.isAmbiguous && $0.origins.contains(.alcohol) } ?? false)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(result.displayName).font(ZKStyle.text(17, weight: .semibold))
                    if let entry = result.entry { Text(entry.why).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute) }
                }
                if Self.asksAboutAlcohol(result) {
                    Section { Toggle(T("override.alcoholfree"), isOn: $alcoholFree).tint(ZKStyle.accent) }
                }
                Section {
                    ForEach(Self.choices, id: \.self) { choice in
                        Button { source = choice } label: {
                            HStack {
                                Text(choice.title).foregroundStyle(ZKStyle.ink)
                                Spacer(minLength: 8)
                                if source == choice {
                                    Image(systemName: "checkmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(ZKStyle.accentInk)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(source == choice ? .isSelected : [])
                    }
                } header: {
                    Text(T("override.source"))
                } footer: {
                    Text(T("override.footer"))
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
            .scrollContentBackground(.hidden)
            .background(ZKStyle.paper)
            .navigationTitle(T("result.knowmore"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        if let source { onSave(Override(source: source, alcoholFree: alcoholFree)) }
                        dismiss()
                    }
                    .disabled(source == nil)
                }
            }
            .onAppear {
                source = current?.source
                alcoholFree = current?.alcoholFree ?? false
            }
        }
        .tint(ZKStyle.accentInk)
        .presentationDetents([.large])
    }
}

/// Name, Marke und gelesenen Text berichtigen: eine Zutat pro Zeile. Neue Zeilen prüft die Tabelle, unbekannte gelten als fraglich.
struct EditTextSheet: View {
    @Environment(\.dismiss) private var dismiss
    let reading: LabelReading
    let name: String
    let brand: String
    let onSave: (LabelReading, String, String) -> Void

    @State private var text = ""
    @State private var newName = ""
    @State private var newBrand = ""
    @State private var complete = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("edit.name"), text: $newName)
                    TextField(T("edit.brand"), text: $newBrand)
                }
                Section {
                    TextEditor(text: $text)
                        .font(ZKStyle.text(17))
                        .frame(minHeight: 260)
                        .accessibilityLabel(T("edit.title"))
                } header: {
                    Text(T("edit.title"))
                } footer: {
                    Text(T("edit.hint"))
                }
                if reading.readable != .full {
                    Section {
                        Toggle(T("edit.complete"), isOn: $complete).tint(ZKStyle.accent)
                    } footer: {
                        Text(T("edit.complete.d"))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(ZKStyle.paper)
            .navigationTitle(T("edit.nav"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("edit.recheck")) {
                        let updated = TextEdit.apply(text, to: reading)
                        onSave(complete ? updated.confirmedComplete : updated,
                               newName.trimmingCharacters(in: .whitespacesAndNewlines),
                               newBrand.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                text = TextEdit.lines(of: reading)
                newName = name
                newBrand = brand
            }
        }
        .tint(ZKStyle.accentInk)
    }
}

/// Reine Logik für die Text-Berichtigung (getestet).
enum TextEdit {
    static func lines(of reading: LabelReading) -> String {
        reading.ingredients.map(\.printed).joined(separator: "\n")
    }

    static func apply(_ text: String, to reading: LabelReading) -> LabelReading {
        // Nur der Name wurde geändert: der gelesene Originaltext bleibt, wie er ist.
        guard text != lines(of: reading) else { return reading }
        // Steht dieselbe Zutat zweimal da, behält jede Zeile ihre eigenen Angaben (Reihenfolge wie gelesen).
        var known: [String: [ReadIngredient]] = [:]
        for item in reading.ingredients { known[Lexicon.fold(item.printed), default: []].append(item) }
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        var copy = reading
        copy.ingredients = lines.map { line in
            let key = Lexicon.fold(line)
            guard let items = known[key], let first = items.first else { return ReadIngredient.typed(line) }
            if items.count > 1 { known[key] = Array(items.dropFirst()) }
            return first
        }
        copy.rawText = lines.joined(separator: ", ")
        return copy
    }
}

/// Fertige Frage an den Hersteller (V1): kopieren oder teilen, dann als „gefragt“ vormerken.
struct AskMakerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Bindable var check: Check
    let results: [IngredientResult]

    @State private var copied = false
    /// `nil` = in diesem Blatt noch nichts geplant; sonst, ob die Erinnerung wirklich steht.
    @State private var reminded: Bool?

    private var message: String { MakerQuestion.text(productName: check.productName, brand: check.brand, results: results) }
    private var subject: String { MakerQuestion.subject(productName: check.productName) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("ask.intro.hint")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(subject).font(ZKStyle.text(17, weight: .semibold))
                        Text(message).font(ZKStyle.text(16)).textSelection(.enabled)
                    }
                    .foregroundStyle(ZKStyle.ink)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(ZKStyle.card, in: RoundedRectangle(cornerRadius: ZKStyle.corner, style: .continuous))
                    Button {
                        UIPasteboard.general.string = "\(subject)\n\n\(message)"
                        copied = true
                        markAsked()
                        Haptics.success()
                    } label: {
                        Label(copied ? T("ask.copied") : T("ask.copy"), systemImage: copied ? "checkmark" : "doc.on.doc")
                    }
                    .buttonStyle(ZKBlockButtonStyle())
                    ShareLink(item: message, subject: Text(subject)) {
                        Label(T("ask.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(ZKBlockButtonStyle(filled: false))
                    .simultaneousGesture(TapGesture().onEnded { markAsked() })
                    if check.waitsForAnswer {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(statusLine).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
                            Button(T("ask.undo"), action: undo).buttonStyle(ZKLinkButtonStyle())
                        }
                    }
                    Text(T("ask.where")).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                }
                .padding(20)
            }
            .background(ZKStyle.paper.ignoresSafeArea())
            .navigationTitle(T("ask.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }

    private var statusLine: String {
        switch reminded {
        case .some(true): return T("ask.marked") + " " + T("ask.reminder.on")
        case .some(false): return T("ask.marked") + " " + T("ask.reminder.off")
        case .none: return T("ask.marked")
        }
    }

    private func markAsked() {
        guard !check.waitsForAnswer else { return }
        check.askedMakerAt = .now
        check.makerAnswered = false
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        Task { @MainActor in
            let planned = await AnswerReminder.schedule(for: check)
            // Inzwischen zurückgenommen? Dann auch die Erinnerung wieder weg.
            guard check.askedMakerAt != nil else {
                AnswerReminder.cancel(for: check)
                return
            }
            reminded = planned
            try? context.save()
        }
    }

    /// Doch nicht abgeschickt (z. B. Teilen abgebrochen).
    private func undo() {
        AnswerReminder.cancel(for: check)
        check.askedMakerAt = nil
        copied = false
        reminded = nil
        try? context.save()
    }
}

/// „Fehler melden“ (B2.3 / P7): selbst berichtigen oder einen Hinweis schicken, ohne Foto und ohne Profil.
struct ReportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let check: Check
    let results: [IngredientResult]
    let onCorrect: () -> Void

    /// Der Hinweis nennt nur Zutat, Tabelleneintrag und Stufe. Keine Ernährungsweise: Sie kann die Religion verraten.
    static func report(name: String, results: [IngredientResult]) -> String {
        let lines = results.map { r in
            "- \(r.ingredient.printed) [\(r.entry?.id ?? r.ingredient.source.rawValue)]: \(r.worst.word)"
        }
        return ([T("report.text.head", name), ""] + lines + ["", T("report.text.tail", Lexicon.shared.version)])
            .joined(separator: "\n")
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button { onCorrect(); dismiss() } label: { Label(T("report.correct"), systemImage: "pencil") }
                } footer: { Text(T("report.correct.d")) }
                Section {
                    ShareLink(item: Self.report(name: check.displayName, results: results), subject: Text(T("report.subject"))) {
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
            .scrollContentBackground(.hidden)
            .background(ZKStyle.paper)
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
                            onKnowMore()
                            dismiss()
                        }
                    } header: {
                        Text(T("followup.answer"))
                    } footer: {
                        Text(T("followup.footer"))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(ZKStyle.paper)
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
