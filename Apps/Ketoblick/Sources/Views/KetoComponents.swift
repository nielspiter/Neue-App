import SwiftUI
import SwiftData
import PhotoCore

extension CarbLight {
    var color: Color {
        switch self {
        case .green: return Color(hex: 0x22A35A)
        case .yellow: return Color(hex: 0xF2B705)
        case .red: return Color(hex: 0xE5484D)
        }
    }

    var title: String { T("light.\(rawValue)") }
    var detail: String { T("light.\(rawValue).d") }

    var symbol: String {
        switch self {
        case .green: return "checkmark.circle.fill"
        case .yellow: return "exclamationmark.circle.fill"
        case .red: return "xmark.octagon.fill"
        }
    }
}

/// Liegende Ampel mit drei Lampen; die aktive leuchtet.
struct TrafficLight: View {
    let light: CarbLight
    var lampSize: CGFloat = 30

    var body: some View {
        HStack(spacing: lampSize * 0.35) {
            ForEach([CarbLight.red, .yellow, .green], id: \.self) { lamp in
                Circle()
                    .fill(lamp == light ? lamp.color : lamp.color.opacity(0.16))
                    .frame(width: lampSize, height: lampSize)
                    .shadow(color: lamp == light ? lamp.color.opacity(0.7) : .clear, radius: lampSize * 0.35)
                    .overlay(Circle().strokeBorder(.white.opacity(lamp == light ? 0.5 : 0), lineWidth: 2))
            }
        }
        .padding(.horizontal, lampSize * 0.4)
        .padding(.vertical, lampSize * 0.3)
        .background(Color.black.opacity(0.82), in: Capsule())
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: light)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("light.a11y", light.title))
    }
}

/// Balken für das Tagesbudget: jede Mahlzeit ein Abschnitt, gestrichelte Linie beim Budget.
struct CarbBudgetBar: View {
    @Environment(\.theme) private var theme
    /// Netto-Carbs der bisherigen Mahlzeiten.
    let parts: [Double]
    /// Optional: eine neue Mahlzeit, hervorgehoben.
    var highlight: Double? = nil
    let budget: Double

    private var total: Double { parts.reduce(0, +) + (highlight ?? 0) }
    /// Skala bis mindestens 1,5 × Budget, damit "drüber" sichtbar bleibt.
    private var scale: Double { max(budget * 1.5, total, 1) }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.14))
                HStack(spacing: 2) {
                    ForEach(Array(parts.enumerated()), id: \.offset) { index, value in
                        Rectangle()
                            .fill(theme.accent.opacity(0.55 + 0.45 * Double(index % 2)))
                            .frame(width: max(width * value / scale - 2, 0))
                    }
                    if let highlight {
                        Rectangle()
                            .fill(CarbLight.forDay(netCarbs: total, budget: budget).color)
                            .frame(width: max(width * highlight / scale - 2, 0))
                    }
                }
                .clipShape(Capsule())
                Rectangle()
                    .fill(Color.primary.opacity(0.7))
                    .frame(width: 2, height: 26)
                    .offset(x: width * budget / scale - 1)
            }
        }
        .frame(height: 18)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: total)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("bar.a11y", total.whole, budget.whole))
    }
}

/// Behutsamer Hinweis mit Hilfe-Adressen bei Essstörungen.
struct CareCard: View {
    @Environment(\.theme) private var theme
    let title: String
    let text: String
    var showsHelp = false
    @State private var showHelp = false

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(title, systemImage: "heart.text.square.fill")
                    .font(theme.heading(.headline))
                    .foregroundStyle(theme.accent)
                Text(text).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                if showsHelp {
                    Button(T("care.help")) { showHelp = true }
                        .buttonStyle(.secondary)
                }
            }
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack {
                HelpResourcesView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("common.done")) { showHelp = false }
                        }
                    }
            }
        }
    }
}

/// Alle Hinweise aus dem Plan (Medikamente, Schwangerschaft, Essstörung, niedriger BMI).
struct PlanCautions: View {
    let plan: KetoPlan

    var body: some View {
        VStack(spacing: 12) {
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

/// Netto-Carbs als kleines Etikett, gefärbt nach Anteil am Tagesbudget.
struct CarbBadge: View {
    let netCarbs: Double
    let budget: Double
    /// KI-Schätzung: mit „≈“ zeigen, nie als genaue Zahl.
    var isEstimate = false

    private var tint: Color {
        let share = budget > 0 ? netCarbs / budget : 0
        if share <= 0.35 { return CarbLight.green.color }
        if share <= 0.7 { return CarbLight.yellow.color }
        return CarbLight.red.color
    }

    var body: some View {
        Text(isEstimate ? T("unit.net.approx", netCarbs.whole) : T("unit.net", netCarbs.whole))
            .font(.subheadline.weight(.heavy).monospacedDigit())
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tint.opacity(0.18), in: Capsule())
            .foregroundStyle(tint == CarbLight.yellow.color ? Color.primary : tint)
    }
}

/// Eine Zeile im Tagebuch.
struct MealRow: View {
    @Environment(\.theme) private var theme
    let meal: KetoMeal
    let budget: Double

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let data = meal.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: meal.confidence == "manual" ? "square.and.pencil" : "fork.knife")
                        .font(.title3)
                        .foregroundStyle(theme.accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(theme.accent.opacity(0.12))
                }
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(meal.name).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2)
                HStack(spacing: 6) {
                    Text(meal.date.formatted(date: .omitted, time: .shortened))
                    if meal.carbsSaved > 0 {
                        Label(T("row.saved", meal.carbsSaved.whole), systemImage: "arrow.triangle.swap")
                            .labelStyle(.titleAndIcon)
                            .accessibilityLabel(T("row.saved.a11y", meal.carbsSaved.whole))
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
            Spacer(minLength: 8)
            CarbBadge(netCarbs: meal.netCarbs, budget: budget, isEstimate: meal.isEstimate)
                .accessibilityLabel(meal.isEstimate
                    ? T("row.range.a11y", meal.netRange.low.whole, meal.netRange.high.whole)
                    : T("unit.net", meal.netCarbs.whole))
        }
        .accessibilityElement(children: .combine)
    }
}

/// Mahlzeit ohne Foto eintragen (z. B. Kaffee mit Sahne, Packung mit Nährwerttabelle).
struct ManualAddSheet: View {
    @Environment(\.theme) private var theme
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

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("manual.name"), text: $name)
                    // Vergessene Mahlzeiten der letzten zwei Wochen nachtragen.
                    DatePicker(T("manual.when"), selection: $date,
                               in: Calendar.current.date(byAdding: .day, value: -14, to: .now)!...Date.now)
                } footer: {
                    Text(T("manual.footer"))
                }
                Section(T("manual.values")) {
                    gramStepper(T("macro.netCarbs"), value: $netCarbs, range: 0...200)
                    gramStepper(T("macro.protein"), value: $protein, range: 0...200)
                    gramStepper(T("macro.fat"), value: $fat, range: 0...200)
                }
            }
            .navigationTitle(editing == nil ? T("manual.title") : T("manual.edit"))
            .onAppear {
                guard !loaded, let editing else { return }
                loaded = true
                name = editing.name
                netCarbs = editing.netCarbs.rounded()
                protein = editing.protein.rounded()
                fat = editing.fat.rounded()
                date = editing.date
            }
            .navigationBarTitleDisplayMode(.inline)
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

    private func gramStepper(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        Stepper(value: value, in: range, step: 1) {
            LabeledContent(title, value: "\(value.wrappedValue.whole) g")
        }
    }

    private func save() {
        let kcal = netCarbs * 4 + protein * 4 + fat * 9
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let editing {
            editing.name = trimmed
            editing.date = date
            if editing.netCarbs.rounded() != netCarbs || editing.protein.rounded() != protein || editing.fat.rounded() != fat {
                editing.netCarbs = netCarbs
                editing.protein = protein
                editing.fat = fat
                editing.kcal = kcal
                editing.confidence = "manual"
            }
        } else {
            context.insert(KetoMeal(date: date, name: trimmed,
                                    macros: KetoMacros(netCarbs: netCarbs, fiber: 0, protein: protein, fat: fat, kcal: kcal)))
        }
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, budget: planStore.budget)
        dismiss()
    }
}

/// Aufteilung der Energie auf Fett, Eiweiß und Kohlenhydrate als durchgehender Balken.
struct MacroSplitBar: View {
    let macros: KetoMacros

    var body: some View {
        let shares = macros.energyShares
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                HStack(spacing: 2) {
                    Rectangle().fill(Color(hex: 0xE0A33A)).frame(width: geo.size.width * shares.fat)
                    Rectangle().fill(Color(hex: 0x8A4B2A)).frame(width: geo.size.width * shares.protein)
                    Rectangle().fill(Color(hex: 0xE5484D)).frame(width: geo.size.width * shares.carbs)
                }
                .clipShape(Capsule())
            }
            .frame(height: 12)
            HStack(spacing: 14) {
                legend(T("macro.fat"), shares.fat, Color(hex: 0xE0A33A))
                legend(T("macro.protein"), shares.protein, Color(hex: 0x8A4B2A))
                legend(T("macro.carbsShort"), shares.carbs, Color(hex: 0xE5484D))
            }
            .font(.caption)
        }
        .accessibilityElement(children: .combine)
    }

    private func legend(_ title: String, _ share: Double, _ color: Color) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text("\(title) \(share.formatted(.percent.precision(.fractionLength(0))))")
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: Kohlenhydrate des Tages als Kästchen-Bild

/// Das Tagesbudget als Raster aus Kästchen: jedes Kästchen ein fester Gramm-Betrag.
/// Gefüllt in der Ampelfarbe, was über dem Budget liegt, rot daneben.
struct CarbBlocks: View {
    @Environment(\.theme) private var theme
    let used: Double
    let budget: Double

    /// 5 g je Kästchen, bei großem Budget 10 g, damit es höchstens ~20 Kästchen sind.
    var blockSize: Double { budget >= 60 ? 10 : 5 }
    private var budgetBlocks: Int { max(Int((budget / blockSize).rounded(.up)), 1) }
    private var usedBlocks: Int { Int((max(used, 0) / blockSize).rounded()) }
    /// Kästchen über dem Budget, höchstens eine Reihe mehr, damit es nicht ausufert.
    private var overBlocks: Int { min(max(usedBlocks - budgetBlocks, 0), 10) }
    private var light: CarbLight { CarbLight.forDay(netCarbs: used, budget: budget) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 10), spacing: 5) {
                ForEach(0..<(budgetBlocks + overBlocks), id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(color(for: index))
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            Text(T("blocks.caption", blockSize.whole))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("blocks.a11y", used.whole, budget.whole))
    }

    private func color(for index: Int) -> Color {
        if index >= budgetBlocks { return CarbLight.red.color }
        if index < usedBlocks { return light.color }
        return Color.secondary.opacity(0.15)
    }
}

// MARK: Mahlzeit in einem Satz beschreiben

/// Für Essen ohne Foto (schon gegessen, im Restaurant): ein Satz, die KI schätzt daraus.
struct DescribeMealSheet: View {
    @Environment(\.theme) private var theme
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
