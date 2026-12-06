import SwiftUI
import SwiftData
import PhotoCore

/// Paket P14: schlankes Blatt „Training“ der neuen Oberfläche. Speichert über `EntryService.addExercise`.
/// kcal nur, wenn `ExerciseRules.showsKcal` es erlaubt (`showsKcal` kommt von dort).
struct NewTrainingSheet: View {
    let showsKcal: Bool
    /// D156: Eingabefeld wächst mit der Schrift.
    @ScaledMetric(relativeTo: .body) private var kcalFieldWidth: CGFloat = 90

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = 52
    private var ringSide: CGFloat { NewTypeScaling.ringSide(size: typeSize) }
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var kind: ExerciseKind = .walking
    @State private var minutes: Int = NewQuickSheetsLogic.defaultMinutes
    @State private var intensity: ExerciseIntensity = .moderate
    /// D52: eigener kcal-Wert statt Richtwert (nur wo kcal gezeigt werden).
    @State private var manualKcal: Int?
    /// D74 (Leitbild Nr. 53): nach dem Speichern kurze Bestätigung statt sofort zu schließen.
    @State private var savedKcal: Double?
    /// GP-0035: bisherige Arten für die Reihenfolge der großen Knöpfe (nur Stufe 2).
    @Query(sort: \ExerciseEntry.date, order: .reverse) private var pastExercises: [ExerciseEntry]
    private var stage2: Bool { Stage2Training.isActive() }

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var weightKg: Double { weights.first?.kg ?? planStore.plan?.startWeight ?? ExerciseMET.fallbackKg }
    private var shownKcal: Int? {
        NewQuickSheetsLogic.shownKcal(kind: kind, intensity: intensity, minutes: minutes, weightKg: weightKg,
                                      showsKcal: showsKcal)
    }

    var body: some View {
        if let savedKcal {
            savedView(savedKcal)
        } else {
            formView
        }
    }

    /// D74: Ring mit Symbol der Trainingsart, Richtwert nur wo kcal gezeigt werden (Schutzregeln), dann „Fertig“.
    private func savedView(_ kcal: Double) -> some View {
        VStack(spacing: style.spacing.l) {
            Spacer()
            ZStack {
                Circle()
                    .stroke(style.kcalAccent.color, lineWidth: 10)
                    .frame(width: ringSide, height: ringSide)
                Image(systemName: kind.symbol)
                    .font(.system(size: symbolSize))
                    .foregroundColor(style.primaryText.color)
            }
            .accessibilityHidden(true)
            Text(T("ns.training.saved"))
                .font(.title2.weight(.bold))
                .foregroundColor(style.primaryText.color)
            Text(T("ns.training.savedLine", kind.title, minutes))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
            if showsKcal {
                Text(T("np14.training.kcal", Int(kcal.rounded())))
                    .font(.headline)
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            }
            Spacer()
            Button(T("ns.training.done")) { dismiss() }
                .buttonStyle(SurfacePrimaryButtonStyle())
        }
        .padding(style.spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(style.background.color)
        .presentationDetents([.large])
    }

    private var formView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("np14.training.title"))
                    .font(.title2.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                if stage2 { bigKindButtons }
                kindPicker
                durationCard
                intensityCard
                if stage2 {
                    resultLine
                } else if let shownKcal {
                    Text(T("np14.training.kcal", shownKcal))
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundColor(style.secondaryText.color)
                }
                if let shownKcal {
                    Z2TwoPart(minGap: style.spacing.s) {
                        Text(T("ns.training.manual"))
                            .foregroundColor(style.primaryText.color)
                    } trailing: {
                        HStack {
                            TextField(String(shownKcal), value: $manualKcal, format: .number)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: kcalFieldWidth)
                            Text("kcal").foregroundColor(style.secondaryText.color)
                        }
                    }
                    .surfaceCard()
                    if let manualKcal, manualKcal > NewQuickSheetsLogic.maxManualKcal {
                        Text(T("ns.training.manualCap", NewQuickSheetsLogic.maxManualKcal))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                    }
                }
                Button(T("np14.save")) { save() }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                Button(T("np14.cancel")) { dismiss() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color)
        .presentationDetents([.large])
    }

    private var history: [String] { pastExercises.map(\.kind) }

    /// GP-0035: Ergebnis in einer Zeile; folgt dem eigenen Wert, falls einer eingetippt ist.
    @ViewBuilder private var resultLine: some View {
        let kcal = shownKcal.map { Int(NewQuickSheetsLogic.savedKcal(estimate: Double($0), manual: manualKcal)) }
        if let line = Stage2Training.resultLine(kcal: kcal) {
            Text(line)
                .font(.headline)
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// GP-0035: die häufigsten Arten als große Knöpfe oben.
    private var bigKindButtons: some View {
        HStack(spacing: style.spacing.s) {
            ForEach(Stage2Training.bigKinds(history: history)) { k in
                Button {
                    kind = k
                } label: {
                    VStack(spacing: style.spacing.xs) {
                        Image(systemName: k.symbol).font(.title)
                        Text(k.title).font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(kind == k ? style.primaryButtonText.color : style.primaryText.color)
                    .frame(maxWidth: .infinity, minHeight: max(style.buttonHeight, CGFloat(Stage2Training.minButtonHeight)))
                    .padding(.vertical, style.spacing.s)
                    .background(kind == k ? style.primaryButtonFill.color : style.card.color,
                                in: RoundedRectangle(cornerRadius: style.cardRadius))
                }
                .buttonStyle(.plain)
                // DA-0027: Symbol und Name als ein Vorlesetext „Gehen“, nicht zusätzlich der Symbolname.
                .accessibilityLabel(k.title)
                .accessibilityAddTraits(kind == k ? .isSelected : [])
            }
        }
    }

    private var durationChoiceRow: some View {
        HStack(spacing: style.spacing.s) {
            ForEach(Stage2Training.durationChoices, id: \.self) { m in
                Button {
                    minutes = m
                } label: {
                    Text(String(m))
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .accessibilityLabel(T("p4.ex.minutesValue", m))
                        .foregroundColor(minutes == m ? style.primaryButtonText.color : style.primaryText.color)
                        .frame(maxWidth: .infinity, minHeight: CGFloat(Stage2Training.minButtonHeight))
                        .background(minutes == m ? style.primaryButtonFill.color : style.card.color,
                                    in: RoundedRectangle(cornerRadius: style.cardRadius))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(minutes == m ? .isSelected : [])
            }
        }
    }

    private var kindPicker: some View {
        let kinds = stage2 ? Stage2Training.otherKinds(history: history) : NewQuickSheetsLogic.trainingKinds
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            if stage2 {
                Text(T("s2.training.otherKinds"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            kindScroll(kinds)
        }
    }

    private func kindScroll(_ kinds: [ExerciseKind]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: style.spacing.s) {
                ForEach(kinds) { k in
                    Button {
                        kind = k
                    } label: {
                        VStack(spacing: style.spacing.xs) {
                            Image(systemName: k.symbol).font(.title2)
                            Text(k.title).font(.caption)
                        }
                        .foregroundColor(kind == k ? style.primaryButtonText.color : style.primaryText.color)
                        .frame(minWidth: 76, minHeight: style.buttonHeight)
                        .padding(.horizontal, style.spacing.s)
                        .background(kind == k ? style.primaryButtonFill.color : style.card.color,
                                    in: RoundedRectangle(cornerRadius: style.cardRadius))
                    }
                    .buttonStyle(.plain)
                    // DA-0027: nur Stufe 2 sagt zusätzlich „ausgewählt“ (Stufe 1 bleibt unverändert).
                    .accessibilityAddTraits(stage2 && kind == k ? .isSelected : [])
                }
            }
        }
    }

    private var durationCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("np14.training.duration"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
            Text(T("p4.ex.minutesValue", minutes))
                .font(.system(size: 40, weight: .bold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
            Stepper(value: $minutes,
                    in: NewQuickSheetsLogic.minMinutes...NewQuickSheetsLogic.maxMinutes,
                    step: NewQuickSheetsLogic.minutesStep) {
                Text(T("np14.training.duration"))
            }
            .labelsHidden()
            if stage2 { durationChoiceRow }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private var intensityCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("p4.ex.intensity"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
            Picker(T("p4.ex.intensity"), selection: $intensity) {
                ForEach(ExerciseIntensity.allCases) { i in
                    Text(i.title).tag(i)
                }
            }
            .pickerStyle(.segmented)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func save() {
        let estimate = NewQuickSheetsLogic.storedKcal(kind: kind, intensity: intensity, minutes: minutes, weightKg: weightKg)
        let value = NewQuickSheetsLogic.savedKcal(estimate: estimate, manual: showsKcal ? manualKcal : nil)
        EntryService(context: context).addExercise(date: .now, kind: kind, minutes: Double(minutes),
                                                   intensity: intensity, kcal: value)
        Haptics.success()
        Z2Motion.change { savedKcal = value }
    }
}

/// Paket P14: schlankes Blatt „Gewicht“ der neuen Oberfläche. Speichert über `EntryService.saveWeight`.
/// Wird nur geöffnet, wenn `Protection.offersWeightQuickAction` das Wiegen anbietet (Filter in `NewEntryChoice.visible`).
struct NewWeightSheet: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = 52
    private var ringSide: CGFloat { NewTypeScaling.ringSide(size: typeSize) }
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges

    @State private var display: Double
    @State private var date: Date = .now
    /// D76: nach dem Speichern kurze Bestätigung im Stil von D74.
    @State private var saved = false
    private let unit: Units.Mass

    init(initial: Double) {
        let u = Units.mass
        unit = u
        _display = State(initialValue: NewQuickSheetsLogic.clampedDisplay(
            Units.displayMass(NewQuickSheetsLogic.initialKg(initial), u), u))
    }

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        if saved {
            savedView
        } else {
            formView
        }
    }

    /// D76: Blatt öffnet sich nur, wenn das Wiegen angeboten wird (Schutzregeln); die Zahl ist die eben eingegebene.
    private var savedView: some View {
        VStack(spacing: style.spacing.l) {
            Spacer()
            ZStack {
                Circle()
                    .stroke(style.kcalAccent.color, lineWidth: 10)
                    .frame(width: ringSide, height: ringSide)
                Image(systemName: "scalemass")
                    .font(.system(size: symbolSize))
                    .foregroundColor(style.primaryText.color)
            }
            .accessibilityHidden(true)
            Text(T("ns.weight.saved"))
                .font(.title2.weight(.bold))
                .foregroundColor(style.primaryText.color)
            Text(Units.number(display, decimals: 1, signed: false) + " " + Units.symbol(unit))
                .font(.headline)
                .monospacedDigit()
                .foregroundColor(style.secondaryText.color)
            Spacer()
            Button(T("ns.training.done")) { dismiss() }
                .buttonStyle(SurfacePrimaryButtonStyle())
        }
        .padding(style.spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(style.background.color)
        .presentationDetents([.large])
    }

    private var formView: some View {
        ScrollView {
            VStack(spacing: style.spacing.m) {
                Text(T("np14.weight.title"))
                    .font(.title2.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                VStack(spacing: style.spacing.s) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Units.number(display, decimals: 1, signed: false))
                            .font(.system(size: 60, weight: .bold))
                            .monospacedDigit()
                            .foregroundColor(style.primaryText.color)
                        Text(Units.symbol(unit))
                            .font(.title2.weight(.semibold))
                            .foregroundColor(style.secondaryText.color)
                    }
                    HStack(spacing: style.spacing.m) {
                        step("minus", -0.1)
                        Slider(value: $display, in: NewQuickSheetsLogic.displayRange(unit), step: 0.1)
                        step("plus", 0.1)
                    }
                }
                .frame(maxWidth: .infinity)
                .surfaceCard()
                DatePicker(T("weight.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                    .surfaceCard()
                Button(T("np14.save")) { save() }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                Button(T("np14.cancel")) { dismiss() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color)
        .presentationDetents([.large])
    }

    private func step(_ symbol: String, _ delta: Double) -> some View {
        Button {
            Haptics.tick()
            display = NewQuickSheetsLogic.clampedDisplay(display + delta, unit)
        } label: {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .frame(width: 46, height: 46)
                .background(style.secondaryButtonFill.color, in: Circle())
                .foregroundColor(style.secondaryButtonText.color)
        }
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(Text(T(delta < 0 ? "np14.weight.less" : "np14.weight.more")))
    }

    private func save() {
        let kg = NewQuickSheetsLogic.kgToStore(display: display, unit)
        EntryService(context: context).saveWeight(existing: nil, date: NewQuickSheetsLogic.clampedDate(date), kg: kg)
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        Z2Motion.change { saved = true }
    }
}
