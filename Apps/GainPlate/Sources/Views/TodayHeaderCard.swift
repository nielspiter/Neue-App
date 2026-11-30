import SwiftUI
import PhotoCore

/// Kopf von „Heute“ zum Wischen (Vorbild MacroFactor-Übersicht, eigene Umsetzung): „Heute“ mit Ring und Nährwerten,
/// „Woche“ als sieben Balken je Nährwert, „Bilanz“ als Schnitt gegen Ziel. Ehrliche Zahlen: Schätzungen mit „≈“,
/// nie eine Minuszahl, ein Tag ohne Eintrag bleibt leer. Schutzfall: nur „gegessen“, keine Bilanz (Protection).
struct TodayHeaderCard: View {
    @Environment(\.theme) private var theme

    /// Alle Mahlzeiten (für Woche und Bilanz).
    let meals: [Meal]
    let plan: GainPlan?
    /// Gezeigter Tag.
    let day: Date
    let pages: [TodayLayout.Page]

    @State private var page: TodayLayout.Page
    @AppStorage("gain.today.showRemaining") private var showRemaining = false
    @State private var balanceDays = 7
    /// Höhe der Seiten; wächst mit der Schriftgröße.
    @ScaledMetric(relativeTo: .body) private var pageHeight: CGFloat = 282

    init(meals: [Meal], plan: GainPlan?, day: Date, pages: [TodayLayout.Page]) {
        self.meals = meals
        self.plan = plan
        self.day = day
        self.pages = pages
        // Nur für Bildschirmfotos (`-todayPage 1`): gleich die zweite Seite.
        let start = ScreenshotSupport.todayPage.flatMap { pages.indices.contains($0) ? pages[$0] : nil }
        _page = State(initialValue: start ?? pages.first ?? .today)
    }

    private var dayMeals: [Meal] { meals.on(day) }
    private var targets: DayTargets { DayTargets.make(plan: plan, on: day) }
    private var allowsRemaining: Bool { Protection.showsRemainingToggle(plan: plan) }
    /// Schutzfall: immer „gegessen“, auch wenn vorher „Noch offen“ gewählt war.
    private var remainingMode: Bool { allowsRemaining && showRemaining }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(page.title.uppercased())
                        .font(.system(.footnote, weight: .heavy))
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if page == .week, let selected = weekBars.days.first(where: \.isSelected), selected.hasEstimates {
                        Text(T("dash.week.approxNote")).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                TabView(selection: $page) {
                    ForEach(pages) { item in
                        fitted { content(for: item) }
                            .tag(item)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: pageHeight)
                if pages.count > 1 { dots }
            }
        }
        .onChange(of: pages) { _, newPages in
            if !newPages.contains(page), let first = newPages.first { page = first }
        }
    }

    /// Passt der Inhalt nicht (sehr große Schrift), lässt er sich innerhalb der Seite verschieben statt abgeschnitten zu werden.
    private func fitted<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let built = content()
        return ViewThatFits(in: .vertical) {
            built
            ScrollView(.vertical, showsIndicators: false) { built }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private func content(for page: TodayLayout.Page) -> some View {
        switch page {
        case .today: todayPage
        case .week: weekPage
        case .balance: balancePage
        }
    }

    /// Eigene Punkte statt der weißen Punkte des Systems: auf heller Karte sonst unsichtbar.
    private var dots: some View {
        HStack(spacing: 7) {
            ForEach(pages) { item in
                Circle()
                    .fill(item == page ? Color.primary : Color.secondary.opacity(0.3))
                    .frame(width: 7, height: 7)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel(T("dash.pageOf", (pages.firstIndex(of: page) ?? 0) + 1, pages.count))
    }

    // MARK: Seite 1: Heute

    private var todayPage: some View {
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
                             approx: estimates, span: kcalSpan, remainingStep: estimates ? 100 : 50)
                    macroRow(T("macro.protein"), value: totals.protein, target: targets.protein, unit: "g", color: theme.accentSecondary,
                             approx: proteinEstimates, span: proteinSpan, remainingStep: proteinEstimates ? 5 : 1)
                    if let carbs = targets.carbs, let fat = targets.fat {
                        // Kohlenhydrate und Fett der Schätzungen: mit „≈“ und auf 5 g gerundet (Prüfung 30.11.).
                        macroRow(T("macro.carbs"), value: totals.carbs, target: carbs, unit: "g", color: .blue.opacity(0.7),
                                 approx: estimates, approxStep: 5, remainingStep: estimates ? 5 : 1)
                        macroRow(T("macro.fat"), value: totals.fat, target: fat, unit: "g", color: .purple.opacity(0.7),
                                 approx: estimates, approxStep: 5, remainingStep: estimates ? 5 : 1)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            // Solange Schätzungen drin sind, sagt der Tag, wie weit er danebenliegen kann (gleiche Zahl wie im Tagebuch).
            if estimates {
                let span = dayMeals.kcalSpan
                Label(T("today.span", span.low.whole, span.high.whole), systemImage: "plusminus.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if dayMeals.hasProteinEstimates {
                let protein = dayMeals.proteinSpan
                Label(T("today.proteinSpan", protein.low.whole, protein.high.whole), systemImage: "plusminus.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if allowsRemaining {
                Picker(T("dash.mode"), selection: $showRemaining) {
                    Text(T("dash.eaten")).tag(false)
                    Text(T("dash.remaining")).tag(true)
                }
                .pickerStyle(.segmented)
            }
        }
    }

    @ViewBuilder
    private func ringCenter(totals: Nutrients, estimates: Bool) -> some View {
        if remainingMode {
            let span = dayMeals.kcalSpan
            switch RemainingValue.make(value: totals.kcal, target: targets.kcal, low: span.low, high: span.high,
                                       step: estimates ? 100 : 50) {
            case .open(let rest):
                VStack(spacing: 0) {
                    Text((estimates ? "≈" : "") + rest.whole)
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
                // Ring zeigt, was gegessen ist; Schätzungen mit „≈“.
                Text((estimates ? "≈" : "") + totals.kcal.whole)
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
            Image(systemName: icon).font(.title2.weight(.semibold)).foregroundStyle(theme.accent)
            Text(text).font(.caption.weight(.semibold)).multilineTextAlignment(.center)
        }
    }

    /// `approxStep`: Bei einer Schätzung auf so viele Einheiten gerundet (1 = nicht runden).
    /// `span`: Spanne der Schätzung; „erreicht“ erst, wenn auch das untere Ende reicht.
    private func macroRow(_ title: String, value: Double, target: Double, unit: String, color: Color, approx: Bool = false,
                          approxStep: Double = 1, span: (low: Double, high: Double)? = nil, remainingStep: Double = 1) -> some View {
        let shown = approx && approxStep > 1 ? (value / approxStep).rounded() * approxStep : value
        let detail: String
        if remainingMode {
            switch RemainingValue.make(value: value, target: target, low: span?.low, high: span?.high, step: remainingStep) {
            case .open(let rest): detail = T("dash.row.open", (approx ? "≈" : "") + rest.whole + unit)
            case .likely: detail = T("dash.likely")
            case .reached: detail = T("dash.reached")
            }
        } else {
            detail = "\(approx ? "≈" : "")\(shown.whole)/\(target.whole)\(unit)"
        }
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
            ProgressView(value: min(max(value / max(target, 1), 0), 1)).tint(color)
        }
    }

    // MARK: Seite 2: Woche

    private var weekBars: WeekBars { WeekBars.make(meals: meals, plan: plan, selected: day) }

    private var weekNutrients: [WeekBars.Nutrient] {
        targets.carbs == nil ? [.kcal, .protein] : [.kcal, .protein, .carbs, .fat]
    }

    private func color(_ nutrient: WeekBars.Nutrient) -> Color {
        switch nutrient {
        case .kcal: return theme.accent
        case .protein: return theme.accentSecondary
        case .carbs: return .blue.opacity(0.7)
        case .fat: return .purple.opacity(0.7)
        }
    }

    private var weekPage: some View {
        let bars = weekBars
        let rows = weekNutrients
        return HStack(alignment: .top, spacing: 12) {
            HStack(spacing: 4) {
                ForEach(Array(bars.days.enumerated()), id: \.offset) { _, d in
                    VStack(spacing: 6) {
                        ForEach(rows, id: \.self) { n in
                            bar(fill: d.fill(n), color: color(n), future: d.isFuture)
                        }
                        Text(letter(d.date))
                            .font(.caption2.weight(d.isSelected ? .bold : .regular))
                            .foregroundStyle(d.isFuture ? .tertiary : .secondary)
                        // Tag mit Schätzungen: „≈“ unter dem Buchstaben.
                        Text(d.hasEstimates ? "≈" : " ").font(.caption2).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .overlay {
                        if d.isSelected {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.75), lineWidth: 1.5)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(accessibilityText(d))
                }
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(rows, id: \.self) { n in
                    sideValue(n).frame(height: 36, alignment: .center)
                }
            }
            .padding(.vertical, 6)
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    private func bar(fill: Double?, color: Color, future: Bool) -> some View {
        ZStack(alignment: .bottom) {
            Capsule().fill(Color.secondary.opacity(future ? 0.06 : 0.14))
            if let fill, fill > 0 {
                GeometryReader { geo in
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Capsule().fill(color).frame(height: max(geo.size.height * fill, 4))
                    }
                }
            }
        }
        .frame(width: 10, height: 36)
    }

    private func letter(_ date: Date) -> String {
        let symbols = Calendar.current.veryShortStandaloneWeekdaySymbols
        let index = Calendar.current.component(.weekday, from: date) - 1
        return symbols.indices.contains(index) ? symbols[index] : ""
    }

    /// Rechte Spalte: Wert des gezeigten Tages „von Ziel“, Schätzungen mit „≈“ (KH und Fett auf 5 g gerundet).
    private func sideValue(_ n: WeekBars.Nutrient) -> some View {
        let totals = dayMeals.totals
        let estimates = dayMeals.hasEstimates
        let value: String
        let of: String
        switch n {
        case .kcal:
            value = (estimates ? "≈" : "") + Units.energyText(totals.kcal)
            of = T("dash.of", targets.kcal.whole)
        case .protein:
            value = (dayMeals.hasProteinEstimates ? "≈" : "") + totals.protein.whole + " g " + T("dash.short.protein")
            of = T("dash.of", targets.protein.whole + " g")
        case .carbs:
            value = approxGrams(totals.carbs, estimates) + " " + T("dash.short.carbs")
            of = T("dash.of", (targets.carbs ?? 0).whole + " g")
        case .fat:
            value = approxGrams(totals.fat, estimates) + " " + T("dash.short.fat")
            of = T("dash.of", (targets.fat ?? 0).whole + " g")
        }
        return VStack(alignment: .leading, spacing: 0) {
            Text(value).font(.caption.weight(.semibold).monospacedDigit()).lineLimit(1)
            Text(of).font(.caption2.monospacedDigit()).foregroundStyle(.secondary).lineLimit(1)
        }
        .minimumScaleFactor(0.7)
    }

    private func approxGrams(_ value: Double, _ approx: Bool) -> String {
        approx ? "≈" + ((value / 5).rounded() * 5).whole + " g" : value.whole + " g"
    }

    private func accessibilityText(_ d: WeekBars.Day) -> String {
        let name = d.date.formatted(.dateTime.weekday(.wide))
        if d.isFuture { return T("dash.week.ax.future", name) }
        guard d.hasEntries else { return T("dash.week.ax.empty", name) }
        return T("dash.week.ax", name, (d.hasEstimates ? "≈" : "") + d.totals.kcal.whole, d.targets.kcal.whole)
    }

    // MARK: Seite 3: Bilanz

    private var balancePage: some View {
        let s = PeriodSummary.make(meals: meals, plan: plan, days: balanceDays)
        return VStack(alignment: .leading, spacing: 12) {
            Picker(T("dash.balance.range"), selection: $balanceDays) {
                Text(T("period.week")).tag(7)
                Text(T("period.month")).tag(30)
            }
            .pickerStyle(.segmented)
            if s.loggedDays == 0 {
                Text(T("period.empty")).font(.subheadline).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("dash.balance.avg")).font(.caption).foregroundStyle(.secondary)
                    // Schnitt immer mit „≈“ und auf 50 kcal gerundet (PeriodSummary.roundedAvgKcal).
                    Text("≈" + Units.energyText(s.roundedAvgKcal))
                        .font(theme.font(.title2, weight: .bold)).monospacedDigit()
                    Text(s.loggedDays == 1 ? T("period.basis.one") : T("period.basis", s.loggedDays))
                        .font(.caption).foregroundStyle(.secondary)
                }
                if s.comparesWithTarget, s.avgTarget > 0 {
                    balanceBar(avg: s.roundedAvgKcal, target: s.avgTarget)
                    Text(T("period.ofTarget", s.avgTarget.whole) + " · " + T("dash.balance.reached", s.reachedDays, s.loggedDays))
                        .font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("dash.balance.few")).font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("dash.balance.note")).font(.caption2).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Schnitt gegen Ziel als ein Balken mit Ziellinie; über dem Ziel bis zum Rand, ohne Minus- oder Pluszahl.
    private func balanceBar(avg: Double, target: Double) -> some View {
        GeometryReader { geo in
            let scale = max(avg, target) * 1.1
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.14))
                Capsule().fill(theme.accent).frame(width: max(w * avg / max(scale, 1), 6))
                Rectangle().fill(Color.primary).frame(width: 2, height: 18)
                    .offset(x: min(w * target / max(scale, 1), w - 2))
            }
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}
