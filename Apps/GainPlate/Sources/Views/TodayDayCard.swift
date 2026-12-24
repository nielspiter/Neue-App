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
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: GPSpace.row) {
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
            // Keine Großbuchstaben als Schmuck (Leitfaden, Verbotsliste): Abschnitt und Datum als Zusatz.
            Text(T("today.today"))
                .font(GPText.section.font)
            Text(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
        }
        .accessibilityElement(children: .combine)
    }

    /// Neutral (Grundsatz 6: auf „Heute“ ist nur der Foto-Knopf farbig).
    @ViewBuilder
    private var pills: some View {
        // Phase mit Woche seit Planstart; in Schutzfällen neutral „Dein Plan“ (Protection.phaseLabel).
        // Körperumbau: eigenes Wort, sonst wie bisher (im Schutzfall neutral, `RecompGoal.isActive`).
        if let phase = RecompGoal.phaseLabel(plan: plan, on: day) ?? Protection.phaseLabel(plan: plan, on: day) {
            GPTag(text: phase, systemImage: "calendar.badge.clock")
                .fixedSize()
        }
        if plan?.isTrainingDay(day) == true {
            GPTag(text: T("today.trainingDay"), systemImage: "dumbbell")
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
                .font(GPText.title.font)
                .fixedSize(horizontal: false, vertical: true)
            // Schutzfall und „zahlenarm“ sichtbar getrennt (Urteil Aufgaben-1): zahlenarm sagt, wo man es ändert.
            Text(protection ? T("prot4.today.calm.d") : T("astra1.today.fewNumbers"))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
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
        return VStack(alignment: .leading, spacing: GPSpace.row) {
            HStack(spacing: GPSpace.section) {
                ZStack {
                    // Feste Nährwert-Farben (GPNutrient): außen kcal, innen Eiweiß; nie Orange.
                    ProgressRing(progress: totals.kcal / max(targets.kcal, 1), lineWidth: 14,
                                 color: GPNutrient.kcal.color)
                    ProgressRing(progress: totals.protein / max(targets.protein, 1), lineWidth: 8,
                                 color: GPNutrient.protein.color)
                        .padding(22)
                    // Nur der freie Innenraum des Eiweiß-Rings (132 − 2 × (22 + 8) = 72 pt): nichts läuft über die Ringe.
                    ringCenter(totals: totals, estimates: estimates)
                        .frame(width: 66, height: 66)
                        .minimumScaleFactor(0.5)
                }
                .frame(width: 132, height: 132)

                VStack(alignment: .leading, spacing: 10) {
                    // Körperumbau: Eiweiß zuerst (Paket Körperumbau); sonst kcal zuerst wie bisher.
                    if proteinFirst {
                        macroRow(T("macro.protein"), value: totals.protein, target: targets.protein, unit: "g", nutrient: .protein,
                                 approx: proteinEstimates, approxStep: 5, span: proteinSpan, remainingStep: proteinEstimates ? 5 : 1)
                    }
                    macroRow(T("macro.kcal"), value: totals.kcal, target: targets.kcal, unit: "", nutrient: .kcal,
                             approx: estimates, approxStep: 50, span: kcalSpan, remainingStep: estimates ? 100 : 50)
                    if !proteinFirst {
                        macroRow(T("macro.protein"), value: totals.protein, target: targets.protein, unit: "g", nutrient: .protein,
                                 approx: proteinEstimates, approxStep: 5, span: proteinSpan, remainingStep: proteinEstimates ? 5 : 1)
                    }
                    if let carbs = targets.carbs, let fat = targets.fat {
                        // Kohlenhydrate und Fett der Schätzungen: mit „≈“ und auf 5 g gerundet.
                        macroRow(T("macro.carbs"), value: totals.carbs, target: carbs, unit: "g", nutrient: .carbs,
                                 approx: estimates, approxStep: 5, remainingStep: estimates ? 5 : 1)
                        macroRow(T("macro.fat"), value: totals.fat, target: fat, unit: "g", nutrient: .fat,
                                 approx: estimates, approxStep: 5, remainingStep: estimates ? 5 : 1)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            // Solange Schätzungen drin sind, ein ruhiger Circa-Hinweis statt einer Spanne (Entscheidung Niels 2.12.2026).
            if estimates || proteinEstimates {
                Label(T("one.today.note"), systemImage: "info.circle")
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Körperumbau (ohne Schutzfall): Eiweiß steht in der Tageskarte vor den kcal.
    private var proteinFirst: Bool { RecompGoal.isActive(plan) }

    /// Außerhalb des Aufbaus ist das Tagesziel ein Budget: „ausgeschöpft“ statt „erreicht“.
    private var budgetMode: Bool { (plan?.currentPhase ?? .gain) != .gain }

    @ViewBuilder
    private func ringCenter(totals: Nutrients, estimates: Bool) -> some View {
        if remainingMode {
            let span = dayMeals.kcalSpan
            let rest = RemainingValue.make(value: totals.kcal, target: targets.kcal, low: span.low, high: span.high,
                                           step: estimates ? 100 : 50)
            switch rest {
            case .open(let value):
                ringNumber(value, estimates: estimates, caption: T("dash.kcalOpen"))
            case .likely:
                // Halten, Definieren, Abnehmen: sachlich „ausgeschöpft“, kein Siegel, kein Lob, kein Vorwurf (Auflage 8).
                budgetMode ? doneCenter(icon: "equal.circle", text: T("all1.dash.likelyFull"))
                           : doneCenter(icon: "checkmark.seal", text: T("dash.likely"))
            case .reached:
                budgetMode ? doneCenter(icon: "equal.circle", text: T("all1.dash.full"))
                           : doneCenter(icon: "checkmark.seal.fill", text: T("dash.reached"))
            }
        } else {
            // Ring zeigt, was gegessen ist; Schätzungen mit „ca.“, gerundet. Das Ziel steht in der Zeile daneben.
            ringNumber(totals.kcal, estimates: estimates, caption: T("today.kcalEaten"))
                .accessibilityLabel(T("today.kcalOf", targets.kcal.whole))
        }
    }

    /// Zahl im Ring: „ca.“ klein darüber, die Zahl einzeilig, darunter ein kurzes Wort. Passt in den Innenraum.
    private func ringNumber(_ value: Double, estimates: Bool, caption: String) -> some View {
        let number: String = estimates ? ApproxDisplay.kcal(value).whole : value.whole
        return VStack(spacing: 0) {
            if estimates {
                Text(T("one.ca.word")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            Text(number)
                .font(GPText.title.font)
                .monospacedDigit()
                .lineLimit(1)
                .contentTransition(.numericText())
            Text(caption).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
    }

    private func doneCenter(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.title2.weight(.semibold)).foregroundStyle(Color.surfaceSecondary)
            Text(text).font(GPText.caption.font).multilineTextAlignment(.center)
        }
    }

    /// „ca. …“ vor einer Zahl, wenn Schätzungen darin sind.
    private func approxPrefix(_ text: String, approx: Bool) -> String {
        approx ? T("one.ca", text) : text
    }

    /// `approxStep`: Bei einer Schätzung auf so viele Einheiten gerundet (1 = nicht runden).
    /// `span`: Spanne der Schätzung; „erreicht“ erst, wenn auch das untere Ende reicht.
    private func macroRow(_ title: String, value: Double, target: Double, unit: String, nutrient: GPNutrient, approx: Bool = false,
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
                    macroTitle(title, nutrient: nutrient)
                    Spacer()
                    Text(detail).font(GPText.caption.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                }
                VStack(alignment: .leading, spacing: 0) {
                    macroTitle(title, nutrient: nutrient)
                    Text(detail).font(GPText.caption.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                }
            }
            GPNutrientBar(nutrient: nutrient, fraction: fraction)
        }
    }

    /// Name des Nährwerts mit seinem Farbpunkt (dieselbe Farbe wie Ring und Balken).
    private func macroTitle(_ title: String, nutrient: GPNutrient) -> some View {
        HStack(spacing: 6) {
            GPNutrientDot(nutrient: nutrient, size: 7)
            Text(title).font(GPText.caption.font)
        }
    }

    // MARK: Angekündigte Tiefe: Meine Woche

    /// Zeile mit Zweck statt eines versteckten Wischens (Kaskaden-Prinzip: Tiefe wird angekündigt).
    private var weekLink: some View {
        Button(action: onOpenWeek) {
            GPLinkRow(systemImage: "chart.bar.xaxis", title: T("casc3.week.title"), detail: T("casc3.week.purpose"))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
