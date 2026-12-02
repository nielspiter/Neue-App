import SwiftUI
import PhotoCore

/// Feste Tageskarte oben auf „Heute“ (Navigationskarte Fassung 3, B1; ersetzt den Kopf zum Wischen, D-4):
/// gegessen mit Ring und Nährwerten, Spanne solange Schätzungen drin sind, Phase und Trainingstag-Vermerk.
/// Woche und Bilanz liegen auf der eigenen Seite „Meine Woche“, angekündigt mit einer Zeile unten in der Karte.
/// Ehrliche Zahlen: Schätzungen mit „≈“, nie eine Minuszahl. Schutzfall: nur „gegessen“, keine Restzahl (Protection).
struct TodayDayCard: View {
    @Environment(\.theme) private var theme

    /// Mahlzeiten des Tages.
    let dayMeals: [Meal]
    let plan: GainPlan?
    let day: Date
    /// Öffnet „Meine Woche“.
    let onOpenWeek: () -> Void
    /// Antwort der zentralen Schutzprüfung für die Tageskarte (F5, V3): zahlenarm und Schutzfall ohne Zahlen.
    var display: GateDisplay = .full
    /// Schutzfall: eigener ruhiger Satz statt des Hinweises auf die selbst gewählte zahlenarme Ansicht.
    var protection: Bool = false

    /// „Gegessen / Noch offen“: umgeschaltet in „Meine Woche“, gilt auch hier.
    @AppStorage("gain.today.showRemaining") private var showRemaining = false

    private var targets: DayTargets { DayTargets.make(plan: plan, on: day) }
    private var allowsRemaining: Bool { Protection.showsRemainingToggle(plan: plan) }
    /// Schutzfall: immer „gegessen“, auch wenn vorher „Noch offen“ gewählt war.
    private var remainingMode: Bool { allowsRemaining && showRemaining }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                headerRow
                if display.showsNumbers {
                    dayContent
                } else {
                    calmContent
                }
                Divider()
                weekLink
            }
        }
    }

    // MARK: Kopfzeile

    private var headerRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) {
                dayLabel
                Spacer(minLength: 6)
                pills
            }
            VStack(alignment: .leading, spacing: 6) {
                dayLabel
                HStack(spacing: 6) { pills }
            }
            VStack(alignment: .leading, spacing: 6) {
                dayLabel
                VStack(alignment: .leading, spacing: 6) { pills }
            }
        }
    }

    private var dayLabel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("today.today").uppercased())
                .font(.system(.footnote, weight: .heavy))
                .tracking(0.8)
                .foregroundStyle(.secondary)
            Text(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    /// Neutral (Grundsatz 6: auf „Heute“ ist nur der Foto-Knopf farbig).
    @ViewBuilder
    private var pills: some View {
        // Phase mit Woche seit Planstart; in Schutzfällen neutral „Dein Plan“ (Protection.phaseLabel).
        if let phase = Protection.phaseLabel(plan: plan, on: day) {
            InfoPill(phase, systemImage: "calendar.badge.clock", tint: .secondary)
                .fixedSize()
        }
        if plan?.isTrainingDay(day) == true {
            InfoPill(T("today.trainingDay"), systemImage: "dumbbell.fill", tint: .secondary)
                .fixedSize()
        }
    }

    // MARK: Ohne Zahlen (zahlenarm, Schutzfall)

    /// „3 Mahlzeiten eingetragen“ statt Ring und Balken: keine Kalorien, keine Nährstoffe, kein Rest (V3).
    private var calmContent: some View {
        let count: Int = dayMeals.count
        let title: String = count == 0 ? T("prot4.today.none") : (count == 1 ? T("prot4.today.one") : T("prot4.today.meals", count))
        return VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(theme.font(.title3, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            // Schutzfall und „zahlenarm“ sichtbar getrennt (Urteil Aufgaben-1): zahlenarm sagt, wo man es ändert.
            Text(protection ? T("prot4.today.calm.d") : T("astra1.today.fewNumbers"))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Inhalt des Tages

    private var dayContent: some View {
        let totals = dayMeals.totals
        let estimates = dayMeals.hasEstimates
        let proteinEstimates = dayMeals.hasProteinEstimates
        let kcalSpan: (low: Double, high: Double)? = estimates ? dayMeals.kcalSpan : nil
        let proteinSpan: (low: Double, high: Double)? = proteinEstimates ? dayMeals.proteinSpan : nil
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 20) {
                ZStack {
                    ProgressRing(progress: totals.kcal / max(targets.kcal, 1), lineWidth: 15)
                    ProgressRing(progress: totals.protein / max(targets.protein, 1), lineWidth: 8,
                                 color: theme.accentSecondary.opacity(0.9))
                        .padding(22)
                    ringCenter(totals: totals, estimates: estimates)
                        .padding(.horizontal, 20)
                        .minimumScaleFactor(0.6)
                }
                .frame(width: 132, height: 132)

                VStack(alignment: .leading, spacing: 10) {
                    macroRow(T("macro.kcal"), value: totals.kcal, target: targets.kcal, unit: "", color: theme.accent,
                             approx: estimates, approxStep: 50, span: kcalSpan, remainingStep: estimates ? 100 : 50)
                    macroRow(T("macro.protein"), value: totals.protein, target: targets.protein, unit: "g", color: theme.accentSecondary,
                             approx: proteinEstimates, approxStep: 5, span: proteinSpan, remainingStep: proteinEstimates ? 5 : 1)
                    if let carbs = targets.carbs, let fat = targets.fat {
                        // Kohlenhydrate und Fett der Schätzungen: mit „≈“ und auf 5 g gerundet.
                        macroRow(T("macro.carbs"), value: totals.carbs, target: carbs, unit: "g", color: .blue.opacity(0.7),
                                 approx: estimates, approxStep: 5, remainingStep: estimates ? 5 : 1)
                        macroRow(T("macro.fat"), value: totals.fat, target: fat, unit: "g", color: .purple.opacity(0.7),
                                 approx: estimates, approxStep: 5, remainingStep: estimates ? 5 : 1)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            // Solange Schätzungen drin sind, ein ruhiger Circa-Hinweis statt einer Spanne (Entscheidung Niels 2.12.2026).
            if estimates || proteinEstimates {
                Label(T("one.today.note"), systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private func ringCenter(totals: Nutrients, estimates: Bool) -> some View {
        if remainingMode {
            let span = dayMeals.kcalSpan
            let rest = RemainingValue.make(value: totals.kcal, target: targets.kcal, low: span.low, high: span.high,
                                           step: estimates ? 100 : 50)
            switch rest {
            case .open(let value):
                VStack(spacing: 0) {
                    Text(estimates ? ApproxDisplay.kcalNumber(value) : value.whole)
                        .font(theme.font(.title2, weight: .bold))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    Text(T("dash.kcalOpen")).font(.caption).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            case .likely:
                doneCenter(icon: "checkmark.seal", text: T("dash.likely"))
            case .reached:
                doneCenter(icon: "checkmark.seal.fill", text: T("dash.reached"))
            }
        } else {
            VStack(spacing: 0) {
                // Ring zeigt, was gegessen ist; Schätzungen mit „ca.“, gerundet.
                Text(estimates ? ApproxDisplay.kcalNumber(totals.kcal) : totals.kcal.whole)
                    .font(theme.font(.title2, weight: .bold))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text(T("today.kcalOf", targets.kcal.whole)).font(.caption).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func doneCenter(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.title2.weight(.semibold)).foregroundStyle(.secondary)
            Text(text).font(.caption.weight(.semibold)).multilineTextAlignment(.center)
        }
    }

    /// „ca. …“ vor einer Zahl, wenn Schätzungen darin sind.
    private func approxPrefix(_ text: String, approx: Bool) -> String {
        approx ? T("one.ca", text) : text
    }

    /// `approxStep`: Bei einer Schätzung auf so viele Einheiten gerundet (1 = nicht runden).
    /// `span`: Spanne der Schätzung; „erreicht“ erst, wenn auch das untere Ende reicht.
    private func macroRow(_ title: String, value: Double, target: Double, unit: String, color: Color, approx: Bool = false,
                          approxStep: Double = 1, span: (low: Double, high: Double)? = nil, remainingStep: Double = 1) -> some View {
        let shown = approx && approxStep > 1 ? (value / approxStep).rounded() * approxStep : value
        let detail: String
        if remainingMode {
            let rest = RemainingValue.make(value: value, target: target, low: span?.low, high: span?.high, step: remainingStep)
            switch rest {
            case .open(let open): detail = T("dash.row.open", approxPrefix(open.whole + unit, approx: approx))
            case .likely: detail = T("dash.likely")
            case .reached: detail = T("dash.reached")
            }
        } else {
            detail = approxPrefix("\(shown.whole)/\(target.whole)\(unit)", approx: approx)
        }
        let fraction = min(max(value / max(target, 1), 0), 1)
        return VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(title).font(.caption.weight(.semibold))
                    Spacer()
                    Text(detail).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(.caption.weight(.semibold))
                    Text(detail).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            ProgressView(value: fraction).tint(color)
        }
    }

    // MARK: Angekündigte Tiefe: Meine Woche

    /// Zeile mit Zweck statt eines versteckten Wischens (Kaskaden-Prinzip: Tiefe wird angekündigt).
    private var weekLink: some View {
        Button(action: onOpenWeek) {
            HStack(spacing: 12) {
                Image(systemName: "chart.bar.xaxis")
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 26)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("casc3.week.title")).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                    Text(T("casc3.week.purpose")).font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
