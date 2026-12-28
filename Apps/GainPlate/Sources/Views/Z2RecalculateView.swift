import SwiftUI
import SwiftData
import PhotoCore

/// GP-0302 „Ziel neu berechnen“ (Entscheidung Niels 9.12.): vorausgefülltes Formular, Vorschau mit Bedarf, Ziel-kcal und
/// Sollbereich (in Grenzen einstellbar), Speichern. Die Rechnung steht nur in `Z2Recalculate` / `GainPlan.make`.
/// Das Gewicht hier ist keine Wiegung. Aussehen nur über `SurfaceStyle.current`.
struct Z2RecalculateView: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    @State private var input: Z2Recalculate.Input?
    @State private var offsets: Z2TargetRange.Offsets = .init(lower: 0, upper: 0)
    @State private var ownOffsets = false
    @State private var saved = false
    /// N8: Vorschläge zu selbst gesetzten Zielen, die übernommen werden sollen; sonst bleibt das eigene Ziel.
    @State private var adopted: Set<NutritionGoalField> = []
    /// Ergebnis beim Speichern: Danach sind die Angaben „unverändert“, die Seite zeigt aber weiter das Übernommene.
    @State private var savedPreview: Z2Recalculate.Preview?
    /// GP-0315: zwei Schritte wie von Niels beschrieben: erst die Angaben, dann „Berechnen“ und das Ergebnis.
    @State private var showsResult = false
    private var style: SurfaceStyle { SurfaceStyle.current }
    /// GP-0346b: dieselbe Liste wie unter „Angaben“ (`PersonalDataUpdate.allowedBirthYears`).
    private var years: [Int] { Array(PersonalDataUpdate.allowedBirthYears().reversed()) }
    /// GP-0346b: gespeichertes Geburtsjahr war zu jung (normal unmöglich) und wurde ins Rad geholt; die Seite sagt es.
    @State private var ageClamped = false

    private var protection: Bool {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers).protection
    }
    private var oldRange: Z2TargetRange.Range? {
        // GP-0343 (H2): derselbe Bereich, den Heute bis jetzt gezeigt hat.
        Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first), protection: protection)
    }
    private var preview: Z2Recalculate.Preview? {
        if saved, let savedPreview { return savedPreview }
        guard let input, let plan = planStore.plan else { return nil }
        return Z2Recalculate.preview(input, plan: plan, answers: HealthAnswer.answers(), protection: protection,
                                     custom: ownOffsets ? offsets : Z2TargetRange.customOffsets(for: input.goal), adopt: adopted)
    }
    /// Gibt es etwas zu speichern? Bei unveränderten Angaben nur mit gewähltem Vorschlag oder eigenem Bereich.
    private func hasNews(_ preview: Z2Recalculate.Preview) -> Bool {
        !preview.unchanged || !adopted.isEmpty || ownOffsets || preview.plan?.kcalTarget != planStore.plan?.kcalTarget
    }
    private func hardLower(_ preview: Z2Recalculate.Preview) -> Double {
        guard let plan = preview.plan, let range = preview.range, let input else { return -Z2TargetRange.maxOffset }
        return Z2TargetRange.hardLowerOffset(goal: range.goal, needKcal: range.need,
                                             floorKcal: KcalFloor.kcal(plan: plan, currentKg: input.weightKg),
                                             protection: protection || plan.lowBMI || plan.edCaution)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                if let binding = Binding($input) {
                    if showsResult, let preview {
                        stepLine(T("gp315.step2"))
                        resultCard(preview)
                        TargetNoticeCard()
                        Button(T("gp302.save")) { save() }
                            .buttonStyle(SurfacePrimaryButtonStyle())
                            .disabled(preview.plan == nil || preview.loseBlocked || saved || !hasNews(preview))
                        if saved {
                            Label(T("gp302.saved"), systemImage: "checkmark.circle")
                                .font(.subheadline)
                                .foregroundColor(style.primaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Button(T("gp315.back")) { Z2Motion.change { showsResult = false; saved = false; savedPreview = nil; adopted = [] } }
                            .buttonStyle(SurfaceSecondaryButtonStyle())
                    } else {
                        stepLine(T("gp315.step1"))
                        formCard(binding)
                        if ageClamped {
                            Text(T("pd1.underAge"))
                                .font(.footnote)
                                .foregroundColor(style.secondaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if let preview, preview.rejection != nil { resultCard(preview) }
                        Button(T("gp315.calculate")) { Z2Motion.change { adopted = []; showsResult = true } }
                            .buttonStyle(SurfacePrimaryButtonStyle())
                            .disabled(preview?.plan == nil)
                    }
                }
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color.ignoresSafeArea())
        .navigationTitle(T("gp302.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard input == nil, let plan = planStore.plan else { return }
            var start: Z2Recalculate.Input = Z2Recalculate.current(plan: plan, answers: HealthAnswer.answers(),
                                                                   latestKg: Z2TargetRange.effectiveKg(plan: plan,
                                                                                                       latest: Z2TargetRange.weighing(weights.first)))
            // GP-0346b: Rad steht immer auf einem erlaubten Jahr; ein zu junges gespeichertes Jahr wird gemeldet.
            ageClamped = PersonalDataUpdate.isTooYoung(start.birthYear)
            start.birthYear = PersonalDataUpdate.clampedBirthYear(start.birthYear)
            input = start
        }
    }

    private func stepLine(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundColor(style.secondaryText.color)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Formular

    private func formCard(_ value: Binding<Z2Recalculate.Input>) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Picker(T("gp302.goal"), selection: value.goal) {
                // GP-0342: „Abnehmen“ nur, wenn es freigegeben ist (keine Wahl, die still etwas anderes speichert).
                if LoseRules.offered {
                    Text(T("gp300.goal.lose")).tag(Z2TargetRange.Goal.lose)
                }
                Text(T("gp300.goal.hold")).tag(Z2TargetRange.Goal.hold)
                Text(T("gp300.goal.gain")).tag(Z2TargetRange.Goal.gain)
            }
            .pickerStyle(.segmented)
            .onChange(of: value.wrappedValue.goal) { _, _ in ownOffsets = false }
            Picker(T("pd1.sex"), selection: value.sex) {
                Text(T("q.sex.male")).tag(GainPlan.Sex.male)
                Text(T("q.sex.female")).tag(GainPlan.Sex.female)
                Text(T("q.sex.other")).tag(GainPlan.Sex.other)
            }
            Picker(T("pd1.birthYear"), selection: value.birthYear) {
                ForEach(years, id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .onChange(of: value.wrappedValue.birthYear) { _, _ in ageClamped = false }
            Stepper(value: value.heightCm, in: PersonalDataUpdate.heightRange, step: 1) {
                row(T("pd1.height"), Units.lengthText(value.wrappedValue.heightCm))
            }
            Stepper(value: value.weightKg, in: Z2Recalculate.weightRange, step: 0.5) {
                row(T("gp302.weight"), Units.massText(value.wrappedValue.weightKg))
            }
            Picker(T("gp302.activity"), selection: value.activity) {
                Text(T("q.activity.low")).tag("low")
                Text(T("q.activity.medium")).tag("medium")
                Text(T("q.activity.high")).tag("high")
                Text(T("q.activity.veryHigh")).tag("veryHigh")
            }
            Text(T("gp302.footer"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundColor(style.primaryText.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func row(_ title: String, _ value: String) -> some View {
        // GP-0325: bei größter Schrift untereinander.
        Z2TwoPart(minGap: style.spacing.s) {
            Text(title)
        } trailing: {
            Text(value)
                .monospacedDigit()
                .foregroundColor(style.secondaryText.color)
        }
    }

    // MARK: Ergebnis

    @ViewBuilder
    private func resultCard(_ preview: Z2Recalculate.Preview) -> some View {
        if let rejection = preview.rejection {
            Text(rejectionText(rejection))
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
        } else if let plan = preview.plan, let range = preview.range {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                let shown = Z2TargetRange.Offsets(lower: range.low - range.need, upper: range.high - range.need)
                let badge: Z2Recalculate.Badge? = Z2Recalculate.badge(
                    offsets: ownOffsets ? offsets : shown,
                    suggestion: Z2TargetRange.goalLimited(Z2TargetRange.suggestion(for: range.goal, needKcal: range.need),
                                                          goal: range.goal),
                    hardLower: hardLower(preview),
                    upperWarning: ownOffsets && Z2TargetRange.needsUpperWarning(offsets, needKcal: range.need))
                HStack(alignment: .firstTextBaseline) {
                    Text(T("gp302.result")).font(.headline).foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: style.spacing.s)
                    // GP-0315: Kapsel „Empfohlen“ / „An der Grenze“ (Wort, nicht nur Farbe).
                    if let badge {
                        Text(T(badge.titleKey))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(style.primaryText.color)
                            .padding(.horizontal, style.spacing.s)
                            .padding(.vertical, style.spacing.xs)
                            .background(style.cardBorder.color, in: Capsule())
                    }
                }
                resultLine(T("gp302.bmr"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(preview.bmrKcal)))
                resultLine(T("gp300.goal.need"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(range.need)))
                resultLine(T("gp302.target"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(plan.kcalTarget)))
                resultLine(T("macro.protein"), "\(plan.proteinTarget.whole) g")
                resultLine(T("gp300.goal.range"),
                           Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high)))
                Z2RangeHandles(offsets: Binding(
                    get: { ownOffsets ? offsets : Z2TargetRange.Offsets(lower: range.low - range.need, upper: range.high - range.need) },
                    set: { offsets = $0 }
                ), hardLower: hardLower(preview)) { ownOffsets = true }
                // GP-0315: Hinweis an der harten Untergrenze gehört zum Ergebnis.
                if badge != .recommended, Z2Recalculate.atHardLower(ownOffsets ? offsets : shown, hardLower: hardLower(preview)) {
                    Label(T("gp301.goal.locked"), systemImage: "lock")
                        .font(.footnote)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let before = planStore.plan, let oldRange {
                    Text(Z2Units.sentence("gp302.before", Z2Balance.energy(before.kcalTarget),
                                          Z2Balance.energy(oldRange.low), Z2Balance.energy(oldRange.high)))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if preview.unchanged {
                    Text(T("gp412.unchanged"))
                        .font(.footnote)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(preview.questions) { question in
                    OwnTargetChoice(question: question, plan: plan, taken: adopted.contains(question.field)) { takes in
                        if takes { adopted.insert(question.field) } else { adopted.remove(question.field) }
                    }
                    .disabled(saved)
                }
                if !saved, let old = planStore.plan {
                    OwnCarbsLine(move: TargetPriority.carbsMove(from: old, to: plan), plan: old)
                        .font(.footnote)
                }
                DisclosureGroup(T("gp302.how")) {
                    Text(Z2Units.relabel(howText(preview, plan: plan)))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                if preview.loseBlocked {
                    Label(T("gp302.loseBlocked"), systemImage: "lock")
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if Z2TargetRange.lowNoteOn(),
                   Z2TargetRange.needsLowerNote(Z2TargetRange.Offsets(lower: range.low - range.need, upper: range.high - range.need),
                                                needKcal: range.need, bmrKcal: preview.bmrKcal) {
                    Label(T("gp305.lowNote"), systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if ownOffsets, Z2TargetRange.needsUpperWarning(offsets, needKcal: range.need) {
                    Label(T("gp301.goal.warning"), systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let notice = preview.notice {
                    Text(T(SafetyNotice.textKey(notice)))
                        .font(.footnote)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceCard()
        }
    }

    private func resultLine(_ title: String, _ value: String) -> some View {
        Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
            Text(title).foregroundColor(style.secondaryText.color)
        } trailing: {
            Text(value)
                .font(.system(.body, design: style.numberDesign).weight(.bold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
        }
        .accessibilityElement(children: .combine)
    }

    /// „So wird gerechnet“: Formel mit den eigenen Zahlen (Mifflin-St Jeor × Alltag), danach der Bereich.
    private func howText(_ preview: Z2Recalculate.Preview, plan: GainPlan) -> String {
        let kg: String = Units.massText(input?.weightKg ?? 0)
        let cm: String = Units.lengthText(plan.heightCm)
        let term: Int = Z2Recalculate.sexTerm(plan.sex)
        let sign: String = term < 0 ? "\u{2212} \(abs(term))" : "+ \(term)"
        let factor: String = plan.activityFactor.formatted(.number.precision(.fractionLength(2)))
        // GP-0348: Energie-Zahlen schon in der gewählten Einheit, darum `Z2Units.sentence` statt `T()`.
        return Z2Units.sentence("gp302.how.text", kg, cm, plan.age, sign, Z2Balance.energy(preview.bmrKcal), factor,
                                Z2Balance.energy(preview.needKcal))
    }

    /// GP-0347 (Text-Runde, Bündel A): die Gewichtsgrenzen kommen aus `Z2Recalculate.weightRange` und stehen in der
    /// gewählten Einheit (kg oder lb), nicht mehr fest „35 und 180 kg“ im Text.
    private func rejectionText(_ rejection: Z2Recalculate.Rejection) -> String {
        switch rejection {
        case .underAge: return T("pd1.underAge")
        case .heightOutOfRange: return T("pd1.heightRange")
        case .weightOutOfRange:
            return T("gp302.weightRange", Units.massText(Z2Recalculate.weightRange.lowerBound),
                     Units.massText(Z2Recalculate.weightRange.upperBound))
        }
    }

    // MARK: Speichern

    private func save() {
        guard let preview else { return }
        let before: Z2TargetRange.Range? = oldRange
        if Z2Recalculate.save(preview, planStore: planStore, oldRange: before) {
            // Eigene Abstände gelten für das Ziel, das wirklich gilt; ohne eigene Einstellung der Vorschlag.
            if let range = preview.range, ownOffsets {
                Z2TargetRange.saveCustom(Z2TargetRange.limited(offsets, hardLower: hardLower(preview)), for: range.goal)
            }
            savedPreview = preview
            Z2Motion.change { saved = true }
            // GP-0313: Ansage für VoiceOver.
            UIAccessibility.post(notification: .announcement, argument: T("gp313.saved.announce"))
        }
    }
}
