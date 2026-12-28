import SwiftUI
import SwiftData

/// GP-0300 (Rückmeldung Niels 9.12., Teil 2): eigener Ziel-Bildschirm. Ziel (Abnehmen | Halten | Zunehmen), Tagesbedarf,
/// Sollbereich mit zwei Griffen, Vorschlag der App. Bei großer Abweichung nur ein Hinweis-Kasten; einstellen bleibt erlaubt,
/// die Untergrenze (`KcalFloor`) und der Schutzfall gelten trotzdem (Regeln in `Z2TargetRange`). Abnehmen bleibt
/// ausgegraut, solange es nicht freigegeben ist. Das Ziel selbst ändert sich über die bisherige Seite (Phase).
struct Z2GoalRangeView: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var offsets: Z2TargetRange.Offsets = .init(lower: 0, upper: 0)
    @State private var loaded = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var protection: Bool {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers).protection
    }
    private var goal: Z2TargetRange.Goal {
        let bmi: Double? = planStore.plan.map { GainPlan.bmi(weight: currentKg, heightCm: $0.heightCm) }
        return Z2TargetRange.effectiveGoal(Z2TargetRange.goal(of: planStore.plan), protection: protection, bmi: bmi)
    }
    /// Abnehmen gesperrt: nicht freigegeben, Schutzfall oder BMI unter 18,5 (GP-0301).
    private var loseLocked: Bool {
        let bmi: Double = planStore.plan.map { GainPlan.bmi(weight: currentKg, heightCm: $0.heightCm) } ?? 0
        return !LoseRules.offered || protection || bmi < Z2TargetRange.minBmiForLose
    }
    /// Tagesbedarf aus dem Plan (für Vorschläge in Prozent).
    private var needKcal: Double {
        guard let plan = planStore.plan else { return 0 }
        return GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg)
    }
    /// Vorschlag mit der Grenze des Ziels (GP-0342: Niels' Beispielsatz Halten −300 wird −200).
    private var suggestion: Z2TargetRange.Offsets {
        Z2TargetRange.goalLimited(Z2TargetRange.suggestion(for: goal, needKcal: needKcal), goal: goal)
    }
    /// GP-0343 (H2): das neuere von letzter Wiegung und Rechen-Gewicht („Ziel neu berechnen“), sonst das Startgewicht.
    private var currentKg: Double {
        Z2TargetRange.effectiveKg(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first))
    }
    private var range: Z2TargetRange.Range? {
        guard let plan = planStore.plan else { return nil }
        return Z2TargetRange.range(plan: plan, currentKg: currentKg, custom: offsets, protection: protection)
    }
    /// GP-0301: harte untere Grenze (Niels: zu wenig darf man nicht einstellen können).
    private var hardLower: Double {
        guard let plan = planStore.plan, let range else { return -Z2TargetRange.maxOffset }
        return Z2TargetRange.hardLowerOffset(goal: range.goal, needKcal: range.need,
                                             floorKcal: KcalFloor.kcal(plan: plan, currentKg: currentKg),
                                             protection: protection)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                // GP-0305: Erinnerung, wenn sich das Gewicht um mehr als 3 % geändert hat (Schalter, ab Werk aus).
                // GP-0343 (H2): nur eine Wiegung nach der letzten Neu-Berechnung zählt.
                if Z2TargetRange.reminderDue(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first)) {
                    note(T("gp305.reminder"), symbol: "arrow.clockwise")
                }
                HealthNote()
                OwnTargetQuestions()
                goalPicker
                if let range {
                    needCard(range)
                    rangeCard(range)
                    if Z2TargetRange.needsUpperWarning(offsets, needKcal: range.need) { warningBox }
                    // GP-0305: Hinweis nach unten vor der harten Grenze.
                    if Z2TargetRange.lowNoteOn(), Z2TargetRange.needsLowerNote(offsets, needKcal: range.need, bmrKcal: bmrKcal) {
                        note(T("gp305.lowNote"), symbol: "info.circle")
                    }
                    if range.raisedByFloor {
                        Text(T("gp300.range.floor"))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                // GP-0302: Ziel mit neuen Angaben neu berechnen (dieselbe Rechnung wie der Fragebogen).
                NavigationLink {
                    Z2RecalculateView()
                } label: {
                    Label(T("gp302.title"), systemImage: "arrow.clockwise")
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                NavigationLink {
                    SettingsDestination(page: .goalMode, anchor: nil)
                } label: {
                    Label(T("gp300.goal.change"), systemImage: "arrow.triangle.branch")
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
                NavigationLink {
                    NewProfileSubpage(title: T("np13.row.goals"), pages: [.goalEditor, .dailyTargets], showsLanguage: false)
                } label: {
                    Label(T("gp300.goal.more"), systemImage: "slider.horizontal.3")
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color.ignoresSafeArea())
        .navigationTitle(T("gp296.row.goals"))
        .onAppear {
            guard !loaded else { return }
            offsets = Z2TargetRange.limited(Z2TargetRange.customOffsets(for: goal) ?? suggestion, hardLower: hardLower)
            loaded = true
        }
    }

    // MARK: Ziel

    private var goalPicker: some View {
        HStack(spacing: style.spacing.xs) {
            ForEach(Z2TargetRange.Goal.allCases, id: \.self) { item in
                let locked: Bool = item == .lose && loseLocked
                VStack(spacing: style.spacing.xs) {
                    Text(goalTitle(item))
                        .font(.subheadline.weight(item == goal ? .bold : .regular))
                    if locked {
                        Label(T("gp300.goal.locked"), systemImage: "lock")
                            .font(.caption2)
                    }
                }
                .foregroundColor(item == goal ? style.primaryButtonText.color
                                 : (locked ? style.secondaryText.color : style.primaryText.color))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(item == goal ? style.primaryButtonFill.color : style.cardBorder.color,
                            in: RoundedRectangle(cornerRadius: style.buttonRadius / 2, style: .continuous))
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(item == goal ? .isSelected : [])
            }
        }
    }

    private func goalTitle(_ item: Z2TargetRange.Goal) -> String {
        switch item {
        case .lose: return T("gp300.goal.lose")
        case .hold: return T("gp300.goal.hold")
        case .gain: return T("gp300.goal.gain")
        }
    }

    // MARK: Bedarf und Bereich

    private func needCard(_ range: Z2TargetRange.Range) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("gp300.goal.need")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(range.need)))
                .font(.system(.title2, design: style.numberDesign).weight(.bold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
            Text(T("gp300.goal.need.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func rangeCard(_ range: Z2TargetRange.Range) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp300.goal.range")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high)))
                .font(.system(.title3, design: style.numberDesign).weight(.bold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
            Z2RangeHandles(offsets: $offsets, hardLower: hardLower) { Z2TargetRange.saveCustom(offsets, for: goal) }
            if hardLower > -Z2TargetRange.maxOffset {
                Label(T("gp301.goal.locked"), systemImage: "lock")
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(Z2Units.sentence("gp300.goal.offsets", signed(offsets.lower), signed(offsets.upper)))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
            HStack {
                Text(Z2Units.sentence("gp300.goal.suggestion", signed(suggestion.lower), signed(suggestion.upper)))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: style.spacing.s)
                if offsets != suggestion {
                    Button(T("gp300.goal.useSuggestion")) {
                        Z2Motion.change { offsets = Z2TargetRange.limited(suggestion, hardLower: hardLower) }
                        Z2TargetRange.saveCustom(nil, for: goal)
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .frame(minHeight: 44)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private var warningBox: some View {
        Label(T("gp301.goal.warning"), systemImage: "exclamationmark.triangle")
            .font(.subheadline)
            .foregroundColor(style.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(style.spacing.m)
            .background(style.cardBorder.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
            .accessibilityElement(children: .combine)
    }

    private var bmrKcal: Double {
        guard let plan = planStore.plan else { return 0 }
        return GainPlan.bmr(sex: plan.sex, weight: currentKg, heightCm: plan.heightCm, age: plan.age)
    }

    private func note(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.subheadline)
            .foregroundColor(style.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(style.spacing.m)
            .background(style.cardBorder.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
            .accessibilityElement(children: .combine)
    }

    private func signed(_ value: Double) -> String {
        let whole: Int = Int(value.rounded())
        let sign: String = whole > 0 ? "+" : (whole < 0 ? "\u{2212}" : "±")
        return sign + Z2Balance.energy(abs(value))
    }
}

/// Zwei Griffe auf einer Strecke von −1.000 bis +1.000 kcal zum Bedarf (Schritte von 50 kcal). Mit VoiceOver je Griff
/// ein eigenes einstellbares Element.
struct Z2RangeHandles: View {
    @Binding var offsets: Z2TargetRange.Offsets
    /// GP-0301: harte untere Grenze; darunter ist die Strecke gesperrt.
    var hardLower: Double = -Z2TargetRange.maxOffset
    var onChange: () -> Void
    @ScaledMetric(relativeTo: .body) private var knob: CGFloat = 28
    private var style: SurfaceStyle { SurfaceStyle.current }
    private let step: Double = 50
    private var span: Double { Z2TargetRange.maxOffset * 2 }

    var body: some View {
        GeometryReader { geo in
            let usable: CGFloat = max(geo.size.width - knob, 1)
            let x: (Double) -> CGFloat = { CGFloat(($0 + Z2TargetRange.maxOffset) / span) * usable }
            let value: (CGFloat) -> Double = { position in
                let raw: Double = Double(min(max(position - knob / 2, 0), usable) / usable) * span - Z2TargetRange.maxOffset
                return (raw / step).rounded() * step
            }
            ZStack(alignment: .leading) {
                Capsule().fill(style.cardBorder.color).frame(height: knob / 4).offset(x: knob / 2).frame(width: usable)
                // Gesperrter Teil unter der harten Grenze: gestreift, mit Schloss.
                if hardLower > -Z2TargetRange.maxOffset {
                    Rectangle()
                        .fill(style.secondaryText.color.opacity(0.35))
                        .frame(width: max(x(hardLower), 2), height: knob / 2)
                        .offset(x: knob / 2)
                        .overlay(alignment: .leading) {
                            Image(systemName: "lock.fill")
                                .font(.caption2)
                                .foregroundColor(style.primaryText.color)
                                .offset(x: knob / 2 + max(x(hardLower) / 2 - knob / 4, 0))
                        }
                        .accessibilityHidden(true)
                }
                Rectangle()
                    .fill(style.balanceGood.color.opacity(0.5))
                    .frame(width: max(x(offsets.upper) - x(offsets.lower), 2), height: knob / 4)
                    // GP-0326: Kante in voller Farbe, damit das Band auch gegen die Karte erkennbar ist (Fläche allein 1,98:1).
                    .overlay(Rectangle().strokeBorder(style.balanceGood.color, lineWidth: 1.5))
                    .offset(x: x(offsets.lower) + knob / 2)
                Rectangle()
                    .fill(style.primaryText.color)
                    .frame(width: 2, height: knob)
                    .offset(x: x(0) + knob / 2 - 1)
                handle(T("gp300.goal.lower"), value: offsets.lower)
                    .offset(x: x(offsets.lower))
                    .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.trackSpace)).onChanged { g in
                        set(lower: min(value(g.location.x), offsets.upper))
                    })
                    .accessibilityAdjustableAction { direction in
                        set(lower: min(offsets.lower + (direction == .increment ? step : -step), offsets.upper))
                    }
                handle(T("gp300.goal.upper"), value: offsets.upper)
                    .offset(x: x(offsets.upper))
                    .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.trackSpace)).onChanged { g in
                        set(upper: max(value(g.location.x), offsets.lower))
                    })
                    .accessibilityAdjustableAction { direction in
                        set(upper: max(offsets.upper + (direction == .increment ? step : -step), offsets.lower))
                    }
            }
            // GP-0313: Ziehen in den Maßen der ganzen Strecke messen (nicht des verschobenen Griffs).
            .coordinateSpace(name: Self.trackSpace)
            .frame(height: knob)
        }
        .frame(height: knob)
    }

    private static let trackSpace = "gpRangeTrack"

    private func handle(_ title: String, value: Double) -> some View {
        Circle()
            .fill(style.card.color)
            .overlay(Circle().strokeBorder(style.primaryButtonFill.color, lineWidth: 3))
            .frame(width: knob, height: knob)
            .contentShape(Circle().inset(by: -8))
            .accessibilityElement()
            .accessibilityLabel(title)
            // GP-0313: Einheit richtig umgerechnet (kJ), mit Vorzeichen.
            .accessibilityValue(Z2Units.sentence("gp313.handle.value", signedEnergy(value)))
    }

    private func signedEnergy(_ value: Double) -> String {
        let whole: Int = Int(value.rounded())
        let sign: String = whole > 0 ? "+" : (whole < 0 ? "\u{2212}" : "")
        return sign + Z2Balance.energy(abs(value))
    }

    private func set(lower: Double? = nil, upper: Double? = nil) {
        offsets = Z2TargetRange.limited(.init(lower: lower ?? offsets.lower, upper: upper ?? offsets.upper),
                                        hardLower: hardLower)
        onChange()
    }
}
