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

    /// Wurde etwas gewählt, schließt Wischen das Blatt nicht mehr: Die Angabe ginge sonst still verloren.
    static func hasChanges(source: Source?, alcoholFree: Bool, current: Override?) -> Bool {
        source != current?.source || alcoholFree != (current?.alcoholFree ?? false)
    }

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
                    Section { Toggle(T("override.alcoholfree"), isOn: $alcoholFree).tint(ZKStyle.ink) }
                }
                Section {
                    ForEach(Self.choices, id: \.self) { choice in
                        Button { source = choice } label: {
                            HStack {
                                Text(choice.title).foregroundStyle(ZKStyle.ink)
                                Spacer(minLength: 8)
                                if source == choice {
                                    Image(systemName: "checkmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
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
        .tint(ZKStyle.ink)
        .presentationDetents([.large])
        .interactiveDismissDisabled(Self.hasChanges(source: source, alcoholFree: alcoholFree, current: current))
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
    @State private var loaded = false

    /// Getippte Berichtigungen gehen nicht durch Wegwischen verloren; „Abbrechen“ verwirft sie bewusst.
    static func hasChanges(text: String, name: String, brand: String, complete: Bool, reading: LabelReading,
                           oldName: String, oldBrand: String) -> Bool {
        complete || text != TextEdit.lines(of: reading) || name != oldName || brand != oldBrand
    }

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
                if !Rules.isComplete(reading) {
                    Section {
                        Toggle(T("edit.complete"), isOn: $complete).tint(ZKStyle.ink)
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
                        onSave(complete ? updated.confirmedComplete.ignoring(Rules.missing(in: updated)) : updated,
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
                loaded = true
            }
        }
        .tint(ZKStyle.ink)
        .interactiveDismissDisabled(loaded && Self.hasChanges(text: text, name: newName, brand: newBrand, complete: complete,
                                                              reading: reading, oldName: name, oldBrand: brand))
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
            guard let items = known[key], let first = items.first else { return reading.takenBackItem(line) ?? ReadIngredient.typed(line) }
            if items.count > 1 { known[key] = Array(items.dropFirst()) }
            return first
        }
        let language = Homonyms.language(of: reading)
        // Der gelesene Volltext bleibt: Er ist der Beleg für alles, was die Aufzählung ausgelassen hat (Nachprüfung M1).
        let oldKeys = Set(reading.ingredients.map(Rules.key)), newKeys = Set(copy.ingredients.map(Rules.key))
        var added = copy.ingredients.filter { !oldKeys.contains(Rules.key($0)) }
        var seen = Set<String>()
        var removed: [ReadIngredient] = []
        for item in reading.ingredients where !newKeys.contains(Rules.key(item)) && seen.insert(Rules.key(item)).inserted {
            if let index = added.firstIndex(where: { OverrideCarry.isSame(item, $0) }) {
                // Lesefehler berichtigt: Die alte Schreibweise im Volltext ist damit erklärt, sonst nichts.
                let new = added.remove(at: index)
                if let place = copy.ingredients.firstIndex(of: new) { copy.ingredients[place] = carried(from: item, to: new) }
                removed += dropped(from: item, in: new, language: language)
                copy.corrected = (copy.corrected ?? []) + [item.printed]
            } else if matters(item, language: language) {
                // Gestrichen: Das ist eine Entscheidung der Person und bleibt am Ergebnis sichtbar.
                removed.append(item)
            }
        }
        return copy.ignoring(removed.filter { !stillCounts($0, in: copy.ingredients, language: language) })
    }

    /// „E471“ allein gestrichen, aber in „Emulgator (E471)“ noch da: nichts zurückgenommen. Das gilt nur, wenn die verbliebene Zeile überall
    /// mindestens so streng beurteilt wird: „mikrobielles Lab“ ersetzt „Lab“ nicht (Rest r4).
    private static func stillCounts(_ item: ReadIngredient, in lines: [ReadIngredient], language: String) -> Bool {
        let key = " \(Rules.key(item)) "
        let old = Homonyms.localized(item, language: language)
        return lines.contains { line in
            guard " \(Rules.key(line)) ".contains(key) else { return false }
            let left = Homonyms.localized(line, language: language)
            return Diet.allCases.allSatisfy { diet in Strictness.allCases.allSatisfy { isAsStrict(left, as: old, diet: diet, strictness: $0) } }
        }
    }

    private static func isAsStrict(_ line: ReadIngredient, as old: ReadIngredient, diet: Diet, strictness: Strictness) -> Bool {
        let kept = Rules.evaluate(line, override: nil, diet: diet, strictness: strictness).verdict
        let gone = Rules.evaluate(old, override: nil, diet: diet, strictness: strictness).verdict
        return kept >= gone
    }

    /// War die Zeile irgendwo nicht „passt“ oder nicht schlicht? Dann verschwindet sie nie ohne Vermerk (Nachprüfung k3).
    private static func matters(_ item: ReadIngredient, language: String) -> Bool {
        let looked = Homonyms.localized(item, language: language)
        return !Lexicon.shared.isPlain(looked) || Diet.allCases.contains { Rules.evaluate(looked, override: nil, diet: $0, strictness: .strict).verdict != .fits }
    }

    /// Ein berichtigter Lesefehler behält, was die Packung sagt: Herkunft und Alkohol.
    private static func carried(from old: ReadIngredient, to new: ReadIngredient) -> ReadIngredient {
        var item = new
        item.alcohol = new.alcohol || old.alcohol
        if !new.sourceStated, old.sourceStated || !Lexicon.shared.entries(inText: old.printed).isEmpty {
            item.source = old.source
            item.sourceStated = old.sourceStated
        }
        return item
    }

    /// Was aus einer langen Zeile mit Klammer weggefallen ist: kein Lesefehler, sondern gestrichen.
    private static func dropped(from old: ReadIngredient, in new: ReadIngredient, language: String) -> [ReadIngredient] {
        let before = LabelText.items(old.printed).map(ReadIngredient.typed), after = LabelText.items(new.printed).map(ReadIngredient.typed)
        let kept = Set(after.map(Rules.key)), known = Set(before.map(Rules.key))
        var added = after.filter { !known.contains(Rules.key($0)) }
        return before.filter { !kept.contains(Rules.key($0)) }.flatMap { part -> [ReadIngredient] in
            guard let index = added.firstIndex(where: { OverrideCarry.isSame(part, $0) }) else { return matters(part, language: language) ? [part] : [] }
            // „Paprika Zwiebel Xyz“ → „Paprika Zwiebel“: Ein ganzes Wort weniger ist auch gestrichen, „Zuk ker“ → „Zucker“ nicht.
            let old = Rules.key(part).split(separator: " ").map(String.init), new = Rules.key(added.remove(at: index)).split(separator: " ").map(String.init)
            guard new.count < old.count, old.joined().count - new.joined().count > 1 else { return [] }
            return old.filter { word in !new.contains { OverrideCarry.distance(Array(word), Array($0)) * 4 <= max(word.count, $0.count) } }
                .map(ReadIngredient.typed).filter { matters($0, language: language) }
        }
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

    @Environment(\.dynamicTypeSize) private var typeSize

    private var message: String { MakerQuestion.text(productName: check.productName, brand: check.brand, results: results) }
    private var subject: String { MakerQuestion.subject(productName: check.productName) }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let items = MakerQuestion.items(results)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { dismiss() } label: { ZKRoundLabel(symbol: "xmark") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                Text(MakerQuestion.title(count: items.count))
                    .font(ZKStyle.head(34)).foregroundStyle(ZKStyle.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 20)
                letter(items).padding(.top, 18)
                if big { actions.padding(.top, 24) }
                Text(T("ask.where")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).padding(.top, 24)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ZKStyle.margin)
            .padding(.top, 16)
            .padding(.bottom, 28)
        }
        .background(ZKStyle.page.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big {
                actions.padding(.horizontal, ZKStyle.margin).padding(.top, 10).padding(.bottom, 10).background(ZKStyle.page).fadesAbove()
            }
        }
        .shotScreen("fragen-" + ShotScreen.product(check.productName), layer: .sheet)
    }

    /// Der Brief, wie er kopiert wird; nur hier ist die Zutat in jeder Frage angestrichen.
    private func letter(_ items: [MakerQuestion.Item]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("ask.greeting") + "\n" + MakerQuestion.intro(productName: check.productName, brand: check.brand))
                .foregroundStyle(ZKStyle.mute)
            ForEach(Array(items.enumerated()), id: \.offset) { number, item in
                HStack(alignment: .top, spacing: 12) {
                    // Feste Breite: „1“ ist schmaler als „2“, die Fragen beginnen trotzdem am selben Rand.
                    Text("\(number + 1)").fontWeight(.semibold).monospacedDigit().foregroundStyle(ZKStyle.ink)
                        .fixedSize()
                        .frame(width: ZKStyle.scaled(items.count > 9 ? 22 : 12), alignment: .leading)
                        .frame(minHeight: ZKStyle.scaled(26))
                    MarkedText(words: MarkedWord.sentence(item.text, mark: item.mark), size: 17, line: 26)
                }
                .accessibilityElement(children: .combine)
            }
            Text(T("ask.thanks")).foregroundStyle(ZKStyle.mute)
        }
        .font(ZKStyle.text(17))
        .lineSpacing(3)
    }

    private var actions: some View {
        VStack(alignment: .leading, spacing: 10) {
            if check.waitsForAnswer {
                HStack(alignment: .center, spacing: 12) {
                    Text(statusLine).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button(T("ask.undo"), action: undo).buttonStyle(ZKLinkButtonStyle())
                }
            } else {
                Text(T("ask.own")).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 10) {
                Button {
                    UIPasteboard.general.string = "\(subject)\n\n\(message)"
                    copied = true
                    markAsked()
                    Haptics.success()
                } label: {
                    Label(copied ? T("ask.copied") : T("ask.copy"), systemImage: copied ? "checkmark" : "doc.on.doc").labelStyle(.titleAndIcon)
                }
                .buttonStyle(ZKBlockButtonStyle())
                ShareLink(item: message, subject: Text(subject)) { ZKRoundLabel(symbol: "square.and.arrow.up", size: 56) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("ask.share"))
                    .simultaneousGesture(TapGesture().onEnded { markAsked() })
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
        context.sichernOderMelden()
        Achievements.evaluate(context: context, badges: badges)
        Task { @MainActor in
            guard !check.isGone else { return }
            _ = AnswerReminder.identifier(for: check)
            let reminderID = check.reminderID
            let planned = await AnswerReminder.schedule(for: check)
            // Inzwischen gelöscht? Dann auch die Erinnerung weg, ohne die Prüfung noch einmal zu lesen.
            guard !check.isGone else {
                AnswerReminder.cancel(reminderID: reminderID)
                return
            }
            // Inzwischen zurückgenommen? Dann auch die Erinnerung wieder weg.
            guard check.askedMakerAt != nil else {
                AnswerReminder.cancel(for: check)
                return
            }
            reminded = planned
            context.sichernOderMelden()
        }
    }

    /// Doch nicht abgeschickt (z. B. Teilen abgebrochen).
    private func undo() {
        AnswerReminder.cancel(for: check)
        check.askedMakerAt = nil
        copied = false
        reminded = nil
        context.sichernOderMelden()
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
        // Eine angefangene Frage bleibt stehen, bis jemand „Schließen“ tippt.
        .interactiveDismissDisabled(!question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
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
