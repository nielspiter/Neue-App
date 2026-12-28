import SwiftUI
import PhotoCore

// GP-0133: eigene Einstiegs-Seiten der neuen Oberfläche in Stufe 2 (Regeln in `Z2StartFlow.swift`). Farben und Maße nur
// aus `SurfaceStyle`, Bewegung nur über `Z2Motion`. Tippflächen mindestens 44 pt, Texte wachsen mit großer Schrift.

// MARK: - Inventar Nr. 3: Vorname

/// „Wie dürfen wir dich nennen?“ mit einem Textfeld. Der Name bleibt nur auf diesem iPhone (`ProfileName`).
struct Z2StartNameView: View {
    let onDone: () -> Void
    @State private var name = ""
    @FocusState private var focused: Bool

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.l) {
                Text(T("z2s.name.title"))
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("z2s.name.sub"))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                TextField(T("z2s.name.placeholder"), text: $name)
                    .textContentType(.givenName)
                    .autocorrectionDisabled()
                    .submitLabel(.continue)
                    .focused($focused)
                    .font(.title3)
                    .foregroundColor(style.primaryText.color)
                    .padding(style.spacing.m)
                    .frame(minHeight: 44)
                    .background(RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous)
                        .fill(style.cardBorder.color))
                    .onChange(of: name) { _, new in
                        if new.count > ProfileName.maxLength { name = String(new.prefix(ProfileName.maxLength)) }
                    }
                    .onSubmit(finish)
                Label(T("z2s.name.privacy"), systemImage: "lock")
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, style.spacing.l)
            .padding(.top, style.spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: style.spacing.s) {
                Button(T("z2s.continue"), action: finish)
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .disabled(ProfileName.clean(name).isEmpty)
                    .opacity(ProfileName.clean(name).isEmpty ? 0.5 : 1)
                Button(T("z2s.skip")) {
                    Z2StartName.skip()
                    onDone()
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, style.spacing.l)
            .padding(.vertical, style.spacing.s)
            .background(style.background.color)
        }
        .background(style.background.color.ignoresSafeArea())
        .onAppear { focused = true }
    }

    private func finish() {
        guard !ProfileName.clean(name).isEmpty else { return }
        Z2StartName.finish(name: name)
        onDone()
    }
}

// MARK: - Seiten im Plan-Schritt des Kerns

/// Steht im Plan-Schritt des Kerns zwischen den Seiten von Paket P8 (Grundlagen, Apple Health) und dem fertigen Plan:
/// erst das Tempo (Nr. 16), dann die Mitteilungs-Vorschau (Nr. 25). Ohne Stufe 2, im Schutzfall und bei Bildschirmfotos
/// erscheint sofort der Inhalt wie bisher.
struct Z2StartSteps<Content: View>: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(Z2StartPace.doneKey) private var paceMark: Double = 0
    @AppStorage(Z2StartReminders.askedKey) private var remindersAsked = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        let on: Bool = Z2Start.isOn() && !Z2Start.screenshotRun
        let plan: GainPlan? = planStore.plan
        if let plan, Z2StartPace.shows(plan: plan, state: GateState.current(plan: plan), on: on, doneMark: paceMark) {
            Z2StartPaceView(plan: plan) { updated in
                Z2Motion.change {
                    planStore.plan = updated
                    paceMark = Z2StartPace.planMark(updated)
                }
            }
        } else if Z2StartReminders.inFirstStart(on: on, asked: remindersAsked, plan: plan) {
            Z2StartRemindersView {
                Z2Motion.change { remindersAsked = true }
            }
        } else {
            content()
        }
    }
}

// MARK: - Inventar Nr. 16: Tempo

/// Große Zahl, der vorhandene Tempo-Schieber und darunter der Kasten „Ziel erreicht in …“ mit dem Tagesziel dazu.
struct Z2StartPaceView: View {
    let plan: GainPlan
    let onDone: (GainPlan) -> Void
    @State private var pace: Double
    /// GP-0343 (H3): Sollbereich (nur mit Schalter); der Schieber bietet dann nur Tempi, deren Tagesziel darin bleibt.
    private let kcalRange: Z2TargetRange.Range?

    private var style: SurfaceStyle { SurfaceStyle.current }

    init(plan: GainPlan, onDone: @escaping (GainPlan) -> Void) {
        self.plan = plan
        self.onDone = onDone
        let kcalRange: Z2TargetRange.Range? = Z2StartPace.targetRange(plan: plan)
        self.kcalRange = kcalRange
        _pace = State(initialValue: Z2StartPace.initialPace(plan: plan, targetRange: kcalRange))
    }

    var body: some View {
        let range: ClosedRange<Double> = Z2StartPace.range(plan: plan, targetRange: kcalRange)
        let recommended: ClosedRange<Double> = GoalLimits.recommendedPace(plan: plan)
        let preview: GoalChange.Preview = Z2StartPace.preview(plan: plan, pace: pace, targetRange: kcalRange)
        // Nur ein Tempo möglich: der Schieber steht still (nie ein Schieber ohne Spannweite).
        let movable: Bool = Z2TargetRange.sliderMovable(range)
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.l) {
                Text(T(plan.isLosing ? "z2s.pace.title.lose" : "z2s.pace.title"))
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("z2s.pace.sub"))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: style.spacing.m) {
                    Z2XxlStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                        Text(Z2Pace.paceText(preview.pace))
                            .font(.largeTitle.weight(.bold))
                            .fontDesign(style.numberDesign)
                            .monospacedDigit()
                            .foregroundColor(style.primaryText.color)
                            .contentTransition(.numericText(value: preview.pace))
                        Text(T("gx.goal.pace.unit"))
                            .font(.title3)
                            .foregroundColor(style.secondaryText.color)
                    }
                    // Der Schieber sagt Wert und Einheit selbst an; die Zahl nicht doppelt vorlesen.
                    .accessibilityHidden(true)
                    PaceTrack(value: $pace, range: movable ? range : Z2StartPace.range(plan: plan), recommended: recommended,
                              hint: Z2Voice.paceHint(recommended: recommended))
                        .frame(minHeight: 44)
                        .disabled(!movable)
                    Z2TwoPart(minGap: style.spacing.s) {
                        Text(T("z2s.pace.slower"))
                    } trailing: {
                        Text(T("z2s.pace.faster"))
                    }
                    .font(.caption)
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
                    Text(T("gx.goal.pace.recommended", Z2Pace.paceText(recommended.lowerBound),
                           Z2Pace.paceText(recommended.upperBound)))
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    if !plan.isLosing && !preview.paceRecommended {
                        Label(preview.pace > recommended.upperBound ? T("gx.goal.pace.fast") : T("gx.goal.pace.slow"),
                              systemImage: "info.circle")
                            .font(.caption)
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                reachBox(preview)
            }
            .padding(.horizontal, style.spacing.l)
            .padding(.top, style.spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("z2s.continue")) {
                onDone(Z2StartPace.apply(plan: plan, pace: pace, targetRange: kcalRange))
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, style.spacing.l)
            .padding(.vertical, style.spacing.s)
            .background(style.background.color)
        }
        .background(style.background.color.ignoresSafeArea())
    }

    /// Kasten „Ziel erreicht in …“: Wochen, ungefährer Tag und das Tagesziel dazu. Ohne sinnvolle Rechnung kein Kasten.
    @ViewBuilder
    private func reachBox(_ preview: GoalChange.Preview) -> some View {
        if let weeks = Z2StartPace.weeksText(preview) {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T("z2s.pace.reach"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryTextOnTint.color)
                    .fixedSize(horizontal: false, vertical: true)
                Text(weeks)
                    .font(.title.weight(.bold))
                    .fontDesign(style.numberDesign)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("z2s.pace.date", Z2Pace.dateText(preview.goalDate)))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("z2s.pace.kcal", Units.energyText(preview.kcalTarget)))
                    .font(.subheadline)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("s2.pace.reach.note"))
                    .font(.caption)
                    .foregroundColor(style.secondaryTextOnTint.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(style.spacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous).fill(style.cardBorder.color))
            .accessibilityElement(children: .combine)
        }
    }
}

// MARK: - Inventar Nr. 25: Mitteilungs-Vorschau

/// Zeigt nur ein Beispiel einer Erinnerung. Die Erlaubnis-Abfrage des iPhones kommt erst nach Tippen auf „Erinnern“.
struct Z2StartRemindersView: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage("gain.reminders.meals") private var mealReminders = false
    let onDone: () -> Void
    @State private var asking = false

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.l) {
                Image(systemName: "bell.badge")
                    .font(.largeTitle)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityHidden(true)
                Text(T("z2s.rem.title"))
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("z2s.rem.sub"))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                ReminderPreviewCard()
                Text(T("z2s.rem.note"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, style.spacing.l)
            .padding(.top, style.spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: style.spacing.s) {
                Button(T("z2s.rem.yes")) {
                    asking = true
                    Task {
                        mealReminders = await MealReminders.set(true, plan: planStore.plan)
                        onDone()
                    }
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(asking)
                Button(T("z2s.rem.later"), action: onDone)
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                    .disabled(asking)
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, style.spacing.l)
            .padding(.vertical, style.spacing.s)
            .background(style.background.color)
        }
        .background(style.background.color.ignoresSafeArea())
    }
}
