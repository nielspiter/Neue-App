import SwiftUI
import SwiftData
import PhotoCore

// MARK: Hinweise zum Schutz

/// Behutsamer Hinweis, bei Bedarf mit Hilfe-Adressen bei Essstörungen.
struct CareCard: View {
    let title: String
    let text: String
    var showsHelp = false
    @State private var showHelp = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.body.weight(.semibold))
            Text(text).font(.subheadline)
            if showsHelp {
                Button(T("care.help")) { showHelp = true }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Tone.ink)
                    .frame(minHeight: 44)
            }
        }
        .foregroundStyle(Tone.text)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Tone.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .sheet(isPresented: $showHelp) { HelpSheet() }
    }
}

/// Hilfe-Adressen mit Fertig-Knopf.
struct HelpSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            HelpResourcesView()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
                }
        }
    }
}

/// Alle Hinweise aus dem Plan (Medikamente, SGLT2-Hemmer, Nieren, Schwangerschaft, Essstörung, niedriger BMI).
struct PlanCautions: View {
    let plan: KetoPlan
    @State private var showsMeds = UserDefaults.standard.bool(forKey: "shotMeds")

    private var insulinText: String {
        let text = T("care.insulin") + " " + T("care.dose")
        guard plan.allowsLimit else { return text }
        return text + " " + (plan.limit == nil ? T("care.insulin.diary", T("tab.profile")) : T("care.noPush"))
    }

    var body: some View {
        VStack(spacing: 10) {
            if plan.needsMedsAnswers {
                CareCard(title: T("care.ask.title"), text: T("care.ask") + (plan.insulinCaution ? "" : " " + T("care.dose")))
                Button(T("care.ask.go")) { showsMeds = true }
                    .buttonStyle(MainButtonStyle())
                    .sheet(isPresented: $showsMeds) { MedsSheet(plan: plan) }
            }
            if plan.sglt2Caution {
                CareCard(title: T("care.sglt2.title"), text: T("care.sglt2") + " " + T("care.diaryOnly"))
            }
            if plan.insulinCaution {
                CareCard(title: T("care.insulin.title"), text: insulinText)
            }
            if plan.otherDiabetesCaution {
                CareCard(title: T("care.diabetes.title"), text: T("care.diabetes"))
            }
            if plan.pressureCaution {
                CareCard(title: T("care.pressure.title"), text: T("care.pressure"))
            }
            if plan.kidneyCaution {
                CareCard(title: T("care.kidney.title"), text: T("care.kidney"))
            }
            if plan.pregnancyCaution {
                CareCard(title: T("care.pregnant.title"), text: T("care.pregnant"))
            }
            if plan.edCaution || plan.lowBMI {
                CareCard(title: T("care.ed.title"), text: plan.edCaution ? T("care.ed") : T("care.lowbmi"), showsHelp: true)
            }
        }
    }
}

/// Mit Insulin direkt bei den Werten, nicht erst im Kleingedruckten: Daraus keine Dosis berechnen.
struct DoseWarning: View {
    var body: some View {
        Text(T("care.dose"))
            .font(.body.weight(.semibold))
            .foregroundStyle(Tone.text)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Tone.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// Die drei Fragen zu Medikamenten: für alle, die früher nur die Sammelfrage beantwortet haben, und unter „Ich“ jederzeit zum Ändern.
struct MedsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    let plan: KetoPlan
    @State private var answers: [String: String]
    @State private var showsMissing = false

    init(plan: KetoPlan) {
        self.plan = plan
        _answers = State(initialValue: plan.medsAnswers(stored: OnboardingStore.load()))
    }

    var body: some View {
        NavigationStack {
            Form {
                ForEach(KetoPlan.medsQuestions, id: \.self) { id in
                    Section {
                        Text(T("q.\(id).title")).font(.body.weight(.semibold))
                        ForEach(KetoPlan.medsOptions(id), id: \.self) { value in row(id, value) }
                    } footer: {
                        Text(Recipe.medsNote(id))
                    }
                }
            }
            .navigationTitle(T("meds.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                // Nie grau: Fehlt eine Antwort, sagt das Blatt es.
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() } }
            }
            .alert(T("meds.missing"), isPresented: $showsMissing) { Button(T("common.done"), role: .cancel) {} }
        }
    }

    private func row(_ id: String, _ value: String) -> some View {
        let isOn = answers[id] == value
        return Button { answers[id] = value } label: {
            HStack {
                Text(T("q.meds.\(value)")).foregroundStyle(Tone.text)
                Spacer(minLength: 12)
                if isOn { Image(systemName: "checkmark").foregroundStyle(Tone.ink) }
            }
            .contentShape(Rectangle())
        }
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func save() {
        guard KetoPlan.medsQuestions.allSatisfy({ answers[$0] != nil }) else {
            showsMissing = true
            return
        }
        var stored = OnboardingStore.load()
        planStore.plan = plan.answering(answers, stored: stored)
        for (id, value) in answers { stored[id] = value }
        OnboardingStore.save(stored)
        dismiss()
    }
}

/// Statt der Richtwerte, wenn Angaben fehlen: was fehlt, wo es sich ergänzen lässt und der Rat bei Untergewicht.
struct BodyHint: View {
    let plan: KetoPlan

    private var text: String {
        [plan.showsBodyHint ? T("body.hint", T("tab.profile")) : nil, plan.showsLowWeightNote ? T("body.hint.bmi") : nil]
            .compactMap { $0 }.joined(separator: " ")
    }

    var body: some View {
        CareCard(title: T(plan.showsBodyHint ? "body.hint.title" : "body.low.title"), text: text, showsHelp: plan.showsLowWeightNote)
    }
}

/// Größe, Gewicht, Geschlecht und Aktivität: freiwillig, nur für Richtwerte und den Schutz bei Untergewicht. Bleibt auf dem iPhone.
struct BodySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    let plan: KetoPlan
    @State private var entry: BodyEntry
    @State private var showsInvalid = false

    init(plan: KetoPlan) {
        self.plan = plan
        _entry = State(initialValue: BodyEntry(plan: plan, stored: OnboardingStore.load()))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    field(T("body.height"), unit: "cm", text: $entry.height)
                    field(T("body.weight"), unit: "kg", text: $entry.weight)
                } footer: {
                    // Ohne Grenze oder mit Insulin gibt es auch mit Angaben keine Richtwerte: dann verspricht das Blatt keine.
                    Text(plan.allowsTargets ? T("body.footer") : T("body.hint.bmi") + " " + T("q.weight.sub"))
                }
                Section(T("body.sex")) {
                    ForEach(BodyEntry.sexes, id: \.self) { value in
                        row(T("q.sex.\(value)"), isOn: entry.sex == value) { entry.sex = value }
                    }
                }
                Section(T("q.activity.title")) {
                    ForEach(BodyEntry.activities, id: \.self) { value in
                        row(T("q.activity.\(value)"), detail: T("q.activity.\(value).sub"), isOn: entry.activity == value) { entry.activity = value }
                    }
                }
                Section {
                    Button(T("body.clear"), role: .destructive) { entry = BodyEntry() }
                }
            }
            .navigationTitle(T("body.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() } }
            }
            .alert(T("body.invalid"), isPresented: $showsInvalid) { Button(T("common.done"), role: .cancel) {} }
        }
    }

    private func field(_ title: String, unit: String, text: Binding<String>) -> some View {
        LabeledContent(title) {
            HStack(spacing: 4) {
                TextField("–", text: text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .accessibilityLabel(title)
                Text(unit)
            }
        }
    }

    private func row(_ title: String, detail: String? = nil, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).foregroundStyle(Tone.text)
                    if let detail { Text(detail).font(.footnote).foregroundStyle(Tone.mute) }
                }
                Spacer(minLength: 12)
                if isOn { Image(systemName: "checkmark").foregroundStyle(Tone.ink) }
            }
            .contentShape(Rectangle())
        }
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func save() {
        guard let body = entry.answers else {
            showsInvalid = true
            return
        }
        var stored = OnboardingStore.load()
        planStore.plan = plan.settingBody(body, stored: stored)
        for id in KetoPlan.bodyQuestions { stored[id] = body[id] }
        OnboardingStore.save(stored)
        dismiss()
    }
}

// MARK: Knöpfe unter der Dose

/// Die zwei Wege, etwas einzutragen. Bei großer Schrift untereinander.
struct AddButtons: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onScan: () -> Void
    let onNoPhoto: () -> Void

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 12) {
                scan(T("scan.food.short"))
                Button(T("add.noPhoto"), action: onNoPhoto).buttonStyle(SoftButtonStyle())
            }
        } else {
            HStack(spacing: 10) {
                scan(T("scan.food"))
                Button(T("add.noPhoto"), action: onNoPhoto)
                    .buttonStyle(SoftButtonStyle(fillsWidth: false))
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
    }

    private func scan(_ title: String) -> some View {
        Button(action: onScan) {
            HStack(spacing: 10) {
                Image(systemName: "camera")
                Text(title).lineLimit(1)
            }
        }
        .buttonStyle(MainButtonStyle())
        .accessibilityLabel(T("scan.food"))
    }
}

// MARK: Zeile einer Mahlzeit

/// Eine Mahlzeit als Zeile: Tippen bearbeitet, langes Drücken bietet Wiederholen und Löschen an.
struct MealRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    let meal: KetoMeal
    /// Herkunft der Werte unter dem Namen. Auf „Heute“ genügt die Uhrzeit; „≈“ am Wert zeigt die Schätzung.
    var showsSource = true
    /// Uhrzeit größer und dunkler (neue Gestaltung).
    var isClear = false
    let onEdit: () -> Void
    @State private var saveFailed = false

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 12) {
                if showsSource, !typeSize.isAccessibilitySize { compartment }
                ValueRow(meal.name, detail: detail(withSource: showsSource), isClear: isClear) {
                    Text(meal.netText)
                        .font(.body.monospacedDigit())
                        .foregroundStyle(Tone.text)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(T("meal.edit"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onEdit() }
        .accessibilityAction(named: Text(T("meal.repeat")), repeatMeal)
        .accessibilityAction(named: Text(T("common.delete")), delete)
        .contextMenu {
            Button(action: repeatMeal) { Label(T("meal.repeat"), systemImage: "arrow.counterclockwise") }
            Button(action: onEdit) { Label(T("meal.edit"), systemImage: "pencil") }
            Button(role: .destructive, action: delete) { Label(T("common.delete"), systemImage: "trash") }
        }
        .saveFailedAlert($saveFailed)
    }

    /// Im Tagebuch steht vor dem Namen das Fach aus der Dose; auf „Heute“ liegt es schon groß darüber.
    private var compartment: some View {
        let tile = meal.tile
        let size = CGSize(width: 44, height: 44)
        return Group {
            if let image = tile.image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                FoodFill(name: tile.name, size: size, showsNames: false)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }

    /// „12:30, vom Foto geschätzt“, nach einem Tausch zusätzlich die Ersparnis.
    private func detail(withSource: Bool) -> String {
        var parts = [meal.date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).gregorian)]
        if withSource { parts.append(source) }
        if meal.carbsSaved >= 0.5, planStore.showsRewards { parts.append(T("row.saved", meal.carbsSaved.whole)) }
        return parts.joined(separator: ", ")
    }

    private var source: String {
        switch meal.confidence {
        case "manual": return T("row.manual")
        case "label": return T("row.label")
        default: return meal.photo == nil ? T("row.described") : T("row.photo")
        }
    }

    private var spoken: String {
        let range = meal.netRange
        let value = meal.isEstimate ? T("row.range.a11y", range.low.whole, range.high.whole) : T("unit.net", meal.netCarbs.fine)
        return [meal.name, detail(withSource: true), value].joined(separator: ", ")
    }

    private func repeatMeal() {
        context.insert(meal.repeated())
        if finish() { Haptics.success() }
    }

    private func delete() {
        guard context.remove(meal) else {
            saveFailed = true
            return
        }
        Achievements.evaluate(context: context, badges: badges, planStore: planStore)
    }

    @discardableResult
    private func finish() -> Bool {
        guard context.commit() else {
            saveFailed = true
            return false
        }
        Achievements.evaluate(context: context, badges: badges, planStore: planStore)
        return true
    }
}

/// Mahlzeiten untereinander mit feinen Linien dazwischen.
struct MealList: View {
    let meals: [KetoMeal]
    var showsSource = true
    let onEdit: (KetoMeal) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(meals) { meal in
                if meal.id != meals.first?.id { Hairline() }
                MealRow(meal: meal, showsSource: showsSource) { onEdit(meal) }
            }
        }
    }
}

// MARK: Ohne Foto

/// „Ohne Foto“: erst die Wahl, dann Beschreiben (die KI schätzt) oder selbst eintragen. Alles in einem Blatt.
struct NoPhotoSheet: View {
    enum Step { case choose, describe, manual }

    @Environment(\.dismiss) private var dismiss
    /// Der letzte Satz, wenn er geändert werden soll, und warum es nicht ging.
    let draft: String
    let problem: String?
    let canDescribe: Bool
    let onAnalyze: (String) -> Void
    @State private var step: Step

    init(step: Step = .choose, draft: String = "", problem: String? = nil, canDescribe: Bool = true, onAnalyze: @escaping (String) -> Void) {
        self.draft = draft
        self.problem = problem
        self.canDescribe = canDescribe
        self.onAnalyze = onAnalyze
        _step = State(initialValue: step)
    }

    var body: some View {
        switch step {
        case .choose: choose
        case .describe: DescribeMealSheet(text: draft, problem: problem, isAvailable: canDescribe, onAnalyze: onAnalyze)
        case .manual: ManualAddSheet()
        }
    }

    private var choose: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    option(T("describe.title"), T("add.describe.d")) { step = .describe }
                    Hairline()
                    option(T("manual.title"), T("add.manual.d")) { step = .manual }
                }
                .padding(.horizontal, Metric.margin)
            }
            .pageGround()
            .navigationTitle(T("add.noPhoto"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func option(_ title: String, _ detail: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ValueRow(title, detail: detail) { Chevron() }
                .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }
}

/// „Abbrechen“ fragt nur, wenn etwas Getipptes verloren ginge.
struct CancelDraftButton: View {
    let hasChanges: Bool
    @Binding var asking: Bool
    let close: () -> Void

    var body: some View {
        Button(T("common.cancel")) {
            if hasChanges { asking = true } else { close() }
        }
        .confirmationDialog(T("draft.title"), isPresented: $asking, titleVisibility: .visible) {
            Button(T("draft.discard"), role: .destructive, action: close)
            Button(T("draft.keep"), role: .cancel) {}
        }
    }
}

struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Tone.text)
            .accessibilityHidden(true)
    }
}

/// Mahlzeit ohne Foto eintragen (z. B. Kaffee mit Sahne, Packung mit Nährwerttabelle) oder einen Eintrag bearbeiten.
struct ManualAddSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges

    /// Gesetzt = vorhandenen Eintrag bearbeiten statt neu anlegen.
    var editing: KetoMeal? = nil

    @State private var name = ""
    @State private var net = ""
    @State private var protein = ""
    @State private var fat = ""
    /// Texte beim Öffnen: Nur was der Nutzer ändert, wird geändert.
    @State private var original = (net: "", protein: "", fat: "")
    @State private var date = Date.now
    @State private var loaded = false
    @State private var saveFailed = false
    /// Stand beim Öffnen.
    @State private var opened: ManualDraft?
    @State private var askDiscard = false
    /// Ein zweiter Tipp während des Schließens darf nichts doppelt eintragen.
    @State private var isKept = false

    // Vom Etikett: gedruckte Werte, daraus rechnet die App netto für die gegessene Menge.
    @State private var usesLabel = false
    @State private var label = LabelEntry(region: AppLanguage.region)

    private var draft: ManualDraft {
        ManualDraft(name: name, net: net, protein: protein, fat: fat, date: date, usesLabel: usesLabel, label: label)
    }
    private var hasChanges: Bool { opened.map { $0 != draft } ?? false }

    private var finalNet: Double? { usesLabel ? label.net : GramText.parse(net) }
    /// Eiweiß und Fett stehen auf derselben Spalte des Etiketts wie die Kohlenhydrate.
    private var factor: Double { usesLabel ? label.factor ?? 1 : 1 }
    private var canSave: Bool { problem == nil }
    /// Was zum Speichern noch fehlt, als Schlüssel für den Text; `nil` = es kann gespeichert werden.
    private var problem: String? {
        func isEmpty(_ text: String) -> Bool { text.trimmingCharacters(in: .whitespaces).isEmpty }
        if isEmpty(name) { return "name" }
        if usesLabel, let problem = label.problem { return problem.rawValue }
        if !usesLabel, isEmpty(net) { return "carbs" }
        if finalNet == nil || [protein, fat].contains(where: { !isEmpty($0) && GramText.parse($0) == nil }) { return "number" }
        return nil
    }

    var body: some View {
        NavigationStack {
            Form {
                // Steht oben beim Knopf, damit „Speichern“ nie ohne Erklärung grau ist.
                if let problem { Section { Text(T("manual.missing.\(problem)")).font(.footnote) } }
                Section {
                    TextField(T("manual.name"), text: $name, axis: .vertical)
                    // Vergessene Mahlzeiten der letzten zwei Wochen nachtragen.
                    DatePicker(T("manual.when"), selection: $date, in: earliest...Date.now)
                } footer: {
                    Text(T("manual.footer"))
                }
                carbSection
                Section(valuesTitle) {
                    gramField(T("macro.protein"), text: $protein)
                    gramField(T("macro.fat"), text: $fat)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(editing == nil ? T("manual.title") : T("manual.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: load)
            .saveFailedAlert($saveFailed)
            .interactiveDismissDisabled(hasChanges)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CancelDraftButton(hasChanges: hasChanges, asking: $askDiscard) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }.disabled(!canSave)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var valuesTitle: String {
        guard usesLabel else { return T("manual.values") }
        return label.basis == .per100 ? T("manual.values.per100") : T("manual.values.perPortion")
    }

    private var earliest: Date {
        let start = TextLanguage.calendar.date(byAdding: .day, value: -14, to: .now) ?? .distantPast
        // Ein älterer Eintrag behält beim Bearbeiten seinen Tag.
        return min(start, editing?.date ?? start)
    }

    private var carbSection: some View {
        Section {
            if !usesLabel { gramField(T("macro.netCarbs"), text: $net) }
            Toggle(T("manual.label"), isOn: $usesLabel)
            if usesLabel {
                Picker(T("manual.label.kind"), selection: $label.kind) {
                    Text(T("manual.label.eu")).tag(LabelCarbs.Kind.available)
                    Text(T("manual.label.us")).tag(LabelCarbs.Kind.total)
                }
                Picker(T("manual.label.basis"), selection: $label.basis) {
                    Text(T("manual.label.per100")).tag(LabelEntry.Basis.per100)
                    Text(T("manual.label.perPortion")).tag(LabelEntry.Basis.perPortion)
                }
                if label.basis == .per100 {
                    gramField(T("manual.label.eaten"), text: $label.grams)
                } else {
                    gramField(T("manual.label.portions"), text: $label.portions, unit: "×")
                }
                gramField(T("manual.label.carbs"), text: $label.carbs)
                gramField(T("macro.fiber"), text: $label.fiber)
                gramField(T("manual.label.polyols"), text: $label.sugarAlcohols)
                if (GramText.parse(label.sugarAlcohols) ?? 0) > 0 {
                    Picker(T("manual.label.polyol.kind"), selection: $label.sugarAlcohol) {
                        Text(T("manual.label.polyol.erythritol")).tag(LabelEntry.SugarAlcohol.erythritol)
                        Text(T("manual.label.polyol.other")).tag(LabelEntry.SugarAlcohol.other)
                    }
                }
                LabeledContent(T("macro.netCarbs"), value: label.net.map { T("unit.g", $0.fine) } ?? "–")
                if let values = label.values, values.isReduced {
                    Text(values.steps(name: nil)).font(.footnote).foregroundStyle(.secondary)
                }
            }
            if planStore.showsDoseWarning { Text(T("care.dose")).font(.subheadline.weight(.semibold)) }
        } footer: {
            if usesLabel { Text(label.problem == .conflict ? T("manual.missing.conflict") + " " + labelNote : labelNote) }
        }
    }

    private var labelNote: String {
        let kind = label.kind == .available ? T("manual.label.eu.d") : T("manual.label.us.d")
        return kind + " " + T("result.polyol.d")
    }

    private func gramField(_ title: String, text: Binding<String>, unit: String = "g") -> some View {
        LabeledContent(title) {
            HStack(spacing: 4) {
                TextField("0", text: text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .accessibilityLabel(title)
                Text(unit)
            }
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let editing {
            name = editing.name
            date = editing.date
            original = (GramText.text((editing.netCarbs * 10).rounded() / 10), GramText.text(editing.protein.rounded()),
                        GramText.text(editing.fat.rounded()))
            net = original.net
            protein = original.protein
            fat = original.fat
        } else if ScreenshotSupport.showsManual {
            name = T("demo.choc")
            usesLabel = true
            label.kind = .available
            label.basis = .per100
            label.grams = "50"
            label.carbs = "52"
            label.sugarAlcohols = ScreenshotSupport.showsManualConflict ? "60" : "46"
        }
        opened = draft
    }

    private func save() {
        guard !isKept, let value = finalNet else { return }
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        func other(_ text: String) -> Double { (GramText.parse(text) ?? 0) * factor }
        let fiber = usesLabel ? label.values?.fiber : nil
        if let editing {
            editing.name = trimmed
            editing.move(to: date)
            editing.change(net: usesLabel || net != original.net ? value : nil,
                           protein: protein != original.protein ? other(protein) : nil,
                           fat: fat != original.fat ? other(fat) : nil, fiber: fiber)
        } else {
            let eatenProtein = other(protein)
            let eatenFat = other(fat)
            let macros = KetoMacros(netCarbs: value, fiber: fiber ?? 0, protein: eatenProtein, fat: eatenFat,
                                    kcal: value * 4 + eatenProtein * 4 + eatenFat * 9)
            context.insert(KetoMeal(date: date, name: trimmed, macros: macros))
        }
        guard context.commit() else {
            saveFailed = true
            return
        }
        isKept = true
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, planStore: planStore)
        dismiss()
    }
}

/// Für Essen ohne Foto (schon gegessen, im Restaurant): ein Satz, die KI schätzt daraus.
struct DescribeMealSheet: View {
    @Environment(\.dismiss) private var dismiss
    let problem: String?
    let isAvailable: Bool
    let onAnalyze: (String) -> Void
    @State private var text: String
    @FocusState private var focused: Bool
    @State private var askDiscard = false

    init(text: String = "", problem: String? = nil, isAvailable: Bool = true, onAnalyze: @escaping (String) -> Void) {
        self.problem = problem
        self.isAvailable = isAvailable
        self.onAnalyze = onAnalyze
        _text = State(initialValue: text)
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                if !isAvailable {
                    Section { Text(T("off.body")) } header: { Text(T("off.title")) }
                } else if let problem {
                    Section { Text(problem) }
                }
                Section {
                    TextField(T("describe.placeholder"), text: $text, axis: .vertical)
                        .lineLimit(2...5)
                        .focused($focused)
                } footer: {
                    Text(T("describe.footer"))
                }
            }
            .navigationTitle(T("describe.title"))
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(!trimmed.isEmpty)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CancelDraftButton(hasChanges: !trimmed.isEmpty, asking: $askDiscard) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("describe.go")) { onAnalyze(trimmed) }
                        .disabled(trimmed.count < 3 || !isAvailable)
                }
            }
            .onAppear { focused = isAvailable }
        }
        .presentationDetents([.medium, .large])
    }
}
