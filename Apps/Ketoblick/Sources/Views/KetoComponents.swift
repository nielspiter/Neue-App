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

/// Alle Hinweise aus dem Plan (Medikamente, Schwangerschaft, Essstörung, niedriger BMI).
struct PlanCautions: View {
    let plan: KetoPlan

    var body: some View {
        VStack(spacing: 10) {
            if plan.medsCaution {
                CareCard(title: T("care.meds.title"), text: T("care.meds"))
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
    let onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 12) {
                if showsSource, !typeSize.isAccessibilitySize { compartment }
                ValueRow(meal.name, detail: detail(withSource: showsSource)) {
                    Text(meal.isEstimate ? T("unit.g.approx", meal.netCarbs.whole) : T("unit.g", meal.netCarbs.whole))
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
    }

    /// Im Tagebuch steht vor dem Namen das Fach aus der Dose; auf „Heute“ liegt es schon groß darüber.
    private var compartment: some View {
        let tile = meal.tile
        let size = CGSize(width: 44, height: 44)
        return Group {
            if let image = tile.image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                FoodFill(parts: tile.food, size: size, showsNames: false)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }

    /// „12:30, vom Foto geschätzt“, nach einem Tausch zusätzlich die Ersparnis.
    private func detail(withSource: Bool) -> String {
        var parts = [meal.date.formatted(date: .omitted, time: .shortened)]
        if withSource { parts.append(source) }
        if meal.carbsSaved >= 0.5 { parts.append(T("row.saved", meal.carbsSaved.whole)) }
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
        let value = meal.isEstimate ? T("row.range.a11y", range.low.whole, range.high.whole) : T("unit.net", meal.netCarbs.whole)
        return [meal.name, detail(withSource: true), value].joined(separator: ", ")
    }

    private func repeatMeal() {
        context.insert(meal.repeated())
        finish()
        Haptics.success()
    }

    private func delete() {
        context.delete(meal)
        finish()
    }

    private func finish() {
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, budget: planStore.budget)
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
    private enum Step { case choose, describe, manual }

    @Environment(\.dismiss) private var dismiss
    let onAnalyze: (String) -> Void
    @State private var step = Step.choose

    var body: some View {
        switch step {
        case .choose: choose
        case .describe: DescribeMealSheet(onAnalyze: onAnalyze)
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
    @State private var netCarbs: Double = 5
    @State private var protein: Double = 0
    @State private var fat: Double = 0
    @State private var date = Date.now
    @State private var loaded = false

    // Vom Etikett: Kohlenhydrate und Ballaststoffe einer Portion, daraus rechnet die App netto.
    @State private var usesLabel = false
    @State private var labelKind = LabelCarbs.Kind.usual(region: AppLanguage.region)
    @State private var labelCarbs: Double = 0
    @State private var labelFiber: Double = 0

    private var labelNet: Double { LabelCarbs.net(carbs: labelCarbs, fiber: labelFiber, kind: labelKind) }
    private var finalNet: Double { usesLabel ? labelNet : netCarbs }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("manual.name"), text: $name, axis: .vertical)
                    // Vergessene Mahlzeiten der letzten zwei Wochen nachtragen.
                    DatePicker(T("manual.when"), selection: $date, in: earliest...Date.now)
                } footer: {
                    Text(T("manual.footer"))
                }
                carbSection
                Section(T("manual.values")) {
                    gramStepper(T("macro.protein"), value: $protein)
                    gramStepper(T("macro.fat"), value: $fat)
                }
            }
            .navigationTitle(editing == nil ? T("manual.title") : T("manual.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: load)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var earliest: Date { Calendar.current.date(byAdding: .day, value: -14, to: .now) ?? .distantPast }

    private var carbSection: some View {
        Section {
            if !usesLabel {
                gramStepper(T("macro.netCarbs"), value: $netCarbs)
            }
            Toggle(T("manual.label"), isOn: $usesLabel)
            if usesLabel {
                Picker(T("manual.label.kind"), selection: $labelKind) {
                    Text(T("manual.label.eu")).tag(LabelCarbs.Kind.available)
                    Text(T("manual.label.us")).tag(LabelCarbs.Kind.total)
                }
                gramStepper(T("manual.label.carbs"), value: $labelCarbs)
                gramStepper(T("macro.fiber"), value: $labelFiber)
                LabeledContent(T("macro.netCarbs"), value: T("unit.g", labelNet.whole))
            }
        } footer: {
            if usesLabel { Text(labelKind == .available ? T("manual.label.eu.d") : T("manual.label.us.d")) }
        }
    }

    private func gramStepper(_ title: String, value: Binding<Double>) -> some View {
        Stepper(value: value, in: 0...200, step: 1) {
            LabeledContent(title, value: T("unit.g", value.wrappedValue.whole))
        }
    }

    private func load() {
        guard !loaded, let editing else { return }
        loaded = true
        name = editing.name
        netCarbs = editing.netCarbs.rounded()
        protein = editing.protein.rounded()
        fat = editing.fat.rounded()
        date = editing.date
    }

    private func save() {
        let net = finalNet
        let kcal = net * 4 + protein * 4 + fat * 9
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let editing {
            editing.name = trimmed
            editing.date = date
            if editing.netCarbs.rounded() != net || editing.protein.rounded() != protein || editing.fat.rounded() != fat {
                editing.netCarbs = net
                editing.protein = protein
                editing.fat = fat
                editing.kcal = kcal
                editing.confidence = "manual"
                if usesLabel { editing.fiber = labelFiber }
            }
        } else {
            let macros = KetoMacros(netCarbs: net, fiber: usesLabel ? labelFiber : 0, protein: protein, fat: fat, kcal: kcal)
            context.insert(KetoMeal(date: date, name: trimmed, macros: macros))
        }
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, budget: planStore.budget)
        dismiss()
    }
}

/// Für Essen ohne Foto (schon gegessen, im Restaurant): ein Satz, die KI schätzt daraus.
struct DescribeMealSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onAnalyze: (String) -> Void
    @State private var text = ""
    @FocusState private var focused: Bool

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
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
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("describe.go")) { onAnalyze(trimmed) }
                        .disabled(trimmed.count < 3)
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.medium, .large])
    }
}
