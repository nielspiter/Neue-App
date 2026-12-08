import SwiftUI
import SwiftData
import PhotoCore

/// Paket P14: schlankes Blatt „Training“ der neuen Oberfläche. Speichert über `EntryService.addExercise`.
/// kcal nur, wenn `ExerciseRules.showsKcal` es erlaubt (`showsKcal` kommt von dort).
struct NewTrainingSheet: View {
    /// GP-0214: große Anzeigezahl wächst mit der eingestellten Schriftgröße (vorher feste 40 pt).
    @ScaledMetric(relativeTo: .largeTitle) private var gp214Big40: CGFloat = 40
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
    /// GP-0131 (Nr. 51, nur Stufe 2): Weg „Dauer und Stärke“ oder „Kalorien selbst eintragen“.
    @State private var mode: Z2TrainingModes.Mode = .timed
    /// GP-0131 (Nr. 52, nur Stufe 2): Minuten als Zahlfeld neben der Schnellwahl.
    @State private var minutesField: Int?
    @FocusState private var minutesFocused: Bool
    /// GP-0131 (Nr. 53, nur Stufe 2): der eben gesicherte Eintrag; der Stift ändert seine kcal.
    @State private var savedEntry: ExerciseEntry?
    @State private var savedIsOwn = false
    @State private var editingKcal = false
    @State private var editKcal: Int?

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
            if showsKcal && stage2 {
                savedKcalEditor(kcal)
            } else if showsKcal {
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
                if stage2 && Z2TrainingModes.modes(showsKcal: showsKcal).count > 1 { modePicker }
                if stage2 { bigKindButtons }
                kindPicker
                durationCard
                if stage2 && mode == .manual {
                    manualKcalCard
                } else if stage2 {
                    intensitySlider
                } else {
                    intensityCard
                }
                if stage2 {
                    if mode == .timed { resultLine }
                } else if let shownKcal {
                    Text(T("np14.training.kcal", shownKcal))
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundColor(style.secondaryText.color)
                }
                if !stage2, let shownKcal {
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
                    .disabled(stage2 && !Z2TrainingModes.canSave(mode: mode, manual: manualKcal))
                Button(T("np14.cancel")) { dismiss() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color)
        .presentationDetents([.large])
    }

    // MARK: GP-0131 (Stufe 2): Weg wählen, Schieber, Zahlfelder, Stift im Ergebnis

    /// Nr. 51: zwei Karten „Dauer und Stärke“ / „Kalorien selbst eintragen“ (nur, wo kcal gezeigt werden).
    private var modePicker: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("gp131.training.mode"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
            Z2XxlStack(alignment: .top, spacing: style.spacing.s) {
                ForEach(Z2TrainingModes.modes(showsKcal: showsKcal)) { m in
                    Button {
                        Haptics.tick()
                        mode = m
                    } label: {
                        VStack(alignment: .leading, spacing: style.spacing.xs) {
                            Image(systemName: m.symbol).font(.title3)
                                .accessibilityHidden(true)
                            Text(T(m.titleKey)).font(.subheadline.weight(.semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T(m.detailKey)).font(.caption)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .foregroundColor(mode == m ? style.primaryButtonText.color : style.primaryText.color)
                        .frame(maxWidth: .infinity, minHeight: Z2TrainingModes.minTap, alignment: .leading)
                        .padding(style.spacing.s)
                        .background(mode == m ? style.primaryButtonFill.color : style.card.color,
                                    in: RoundedRectangle(cornerRadius: style.cardRadius))
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T(m.titleKey))
                    .accessibilityHint(T(m.detailKey))
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAddTraits(mode == m ? .isSelected : [])
                }
            }
        }
    }

    /// Nr. 52: Stärke als Schieber mit drei Stufen und einem Beispielsatz.
    private var intensitySlider: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2TwoPart(minGap: style.spacing.s) {
                Text(T("p4.ex.intensity"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            } trailing: {
                Text(intensity.title)
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
            }
            Slider(value: Binding(get: { Z2TrainingModes.slider(intensity) },
                                  set: { value in
                                      let next = Z2TrainingModes.intensity(slider: value)
                                      if next != intensity { Haptics.tick() }
                                      intensity = next
                                  }),
                   in: 0...Double(Z2TrainingModes.intensities.count - 1), step: 1) {
                Text(T("p4.ex.intensity"))
            } minimumValueLabel: {
                Text(ExerciseIntensity.light.title).font(.caption)
            } maximumValueLabel: {
                Text(ExerciseIntensity.vigorous.title).font(.caption)
            }
            .tint(style.kcalAccent.color)
            .frame(minHeight: Z2TrainingModes.minTap)
            .accessibilityValue(intensity.title)
            .accessibilityHint(T("gp131.training.intensity.a11y"))
            Text(T(Z2TrainingModes.exampleKey(intensity)))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// Nr. 51 „Manuell“: die verbrannten kcal als eigene Zahl (Pflichtfeld in diesem Weg).
    private var manualKcalCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2TwoPart(minGap: style.spacing.s) {
                Text(T("gp131.training.manual.field"))
                    .foregroundColor(style.primaryText.color)
            } trailing: {
                HStack {
                    TextField("0", value: $manualKcal, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: kcalFieldWidth)
                        .frame(minHeight: Z2TrainingModes.minTap)
                        .accessibilityLabel(T("gp131.training.manual.field"))
                    Text("kcal").foregroundColor(style.secondaryText.color)
                }
            }
            if Z2TrainingModes.manualKcal(manualKcal) == nil {
                Text(T("gp131.training.manual.missing"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            } else if let manualKcal, manualKcal > NewQuickSheetsLogic.maxManualKcal {
                Text(T("ns.training.manualCap", NewQuickSheetsLogic.maxManualKcal))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// Nr. 52: Minuten als Zahlfeld (Stufe 2), gerundet und begrenzt wie der Schritt-Knopf.
    private var minutesFieldRow: some View {
        Z2TwoPart(minGap: style.spacing.s) {
            Text(T("gp131.training.minutes.field"))
                .foregroundColor(style.primaryText.color)
        } trailing: {
            TextField(String(minutes), value: $minutesField, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: kcalFieldWidth)
                .frame(minHeight: Z2TrainingModes.minTap)
                .focused($minutesFocused)
                .accessibilityLabel(T("gp131.training.minutes.field"))
        }
        .onChange(of: minutesFocused) { _, focused in
            if !focused { applyMinutesField() }
        }
        .onSubmit(applyMinutesField)
    }

    private func applyMinutesField() {
        if let value = Z2TrainingModes.minutes(field: minutesField) { minutes = value }
        minutesField = nil
    }

    /// Nr. 53: kcal im Ergebnis mit Stift; ändert den eben gesicherten Eintrag.
    @ViewBuilder private func savedKcalEditor(_ kcal: Double) -> some View {
        if editingKcal {
            VStack(spacing: style.spacing.s) {
                HStack {
                    TextField(String(Int(kcal.rounded())), value: $editKcal, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .font(.title2.weight(.bold).monospacedDigit())
                        .frame(width: kcalFieldWidth * 1.5)
                        .frame(minHeight: Z2TrainingModes.minTap)
                        .accessibilityLabel(T("gp131.training.edit"))
                    Text("kcal").foregroundColor(style.secondaryText.color)
                }
                .surfaceCard()
                Button(T("gp131.training.edit.save")) { applyEditedKcal(current: kcal) }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
        } else {
            Button {
                editKcal = Int(kcal.rounded())
                editingKcal = true
            } label: {
                HStack(spacing: style.spacing.s) {
                    Text(savedIsOwn ? T("gp131.training.result", Int(kcal.rounded()))
                                    : T("np14.training.kcal", Int(kcal.rounded())))
                        .font(.headline)
                        .monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                    Image(systemName: "pencil")
                        .foregroundColor(style.kcalAccent.color)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: Z2TrainingModes.minTap)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("gp131.training.edit.a11y"))
        }
    }

    private func applyEditedKcal(current: Double) {
        if let value = Z2TrainingModes.editedKcal(editKcal, current: current), let entry = savedEntry {
            entry.kcal = value
            EntryService(context: context).save()
            Haptics.success()
            savedIsOwn = true
            Z2Motion.change { savedKcal = value }
        }
        editingKcal = false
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
                .font(.system(size: gp214Big40, weight: .bold))
                .z2NumberLine(minScale: 0.6)
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
            Stepper(value: $minutes,
                    in: NewQuickSheetsLogic.minMinutes...NewQuickSheetsLogic.maxMinutes,
                    step: NewQuickSheetsLogic.minutesStep) {
                Text(T("np14.training.duration"))
            }
            .labelsHidden()
            if stage2 {
                durationChoiceRow
                minutesFieldRow
            }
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
        if stage2 {
            // GP-0131: Minutenfeld übernehmen, dann Richtwert oder eigene Zahl; den Eintrag für den Stift behalten.
            applyMinutesField()
            let current = NewQuickSheetsLogic.storedKcal(kind: kind, intensity: intensity, minutes: minutes, weightKg: weightKg)
            let manualMode = showsKcal && mode == .manual
            let value = Z2TrainingModes.savedKcal(mode: manualMode ? .manual : .timed, estimate: current, manual: manualKcal)
            let entry = ExerciseEntry(date: .now, kind: kind, minutes: Double(minutes), intensity: intensity, kcal: value)
            EntryService(context: context).addAndSave(entry)
            savedEntry = entry
            savedIsOwn = manualMode
            Haptics.success()
            Z2Motion.change { savedKcal = value }
            return
        }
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
    /// GP-0214: große Anzeigezahl wächst mit der eingestellten Schriftgröße (vorher feste 60 pt).
    @ScaledMetric(relativeTo: .largeTitle) private var gp214Big60: CGFloat = 60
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
                            .font(.system(size: gp214Big60, weight: .bold))
                            .z2NumberLine(minScale: 0.6)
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
