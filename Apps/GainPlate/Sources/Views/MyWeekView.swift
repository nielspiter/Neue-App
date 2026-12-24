import SwiftUI
import SwiftData
import PhotoCore

/// „Meine Woche“ (Navigationskarte Fassung 3, B1 Ebene 2): ob die Woche im Lot ist, nicht nur ein Tag.
/// Seiten „Woche“ (sieben Spalten je Nährwert gegen das Ziel) und „Bilanz“ (Schnitt gegen Ziel), Umschalter
/// „Gegessen / Noch offen“. Haupt: Tag antippen. Weiter: „Ganzen Verlauf ansehen“ (Fortschritt › Essen und Nährstoffe).
/// Früher der Kopf zum Wischen auf „Heute“ (D-4). Ehrliche Zahlen: Schätzungen mit „≈“, nie eine Minuszahl, ein Tag ohne
/// Eintrag bleibt leer. Schutzfall: nur „gegessen“, keine Bilanz (Protection).
struct MyWeekView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @AppStorage(TodayLayout.storageKey) private var layoutRaw = ""
    @AppStorage("gain.today.showRemaining") private var showRemaining = false
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    @State private var page: TodayLayout.Page
    @State private var selected: Date = Calendar.current.startOfDay(for: .now)
    init() {
        // Nur für Bildschirmfotos (`-myWeekPage balance`).
        _page = State(initialValue: ScreenshotSupport.myWeekPage ?? .week)
        // Nur für Bildschirmfotos (`-myWeekDaysBack 5`): ein früherer Tag gewählt, also auch die Woche davor.
        let back: Int = ScreenshotSupport.myWeekDaysBack
        if back > 0 {
            let today: Date = Calendar.current.startOfDay(for: .now)
            let day: Date = Calendar.current.date(byAdding: .day, value: -back, to: today) ?? today
            _selected = State(initialValue: day)
        }
    }

    private var plan: GainPlan? { planStore.plan }
    private var pages: [TodayLayout.Page] { TodayLayout.decode(layoutRaw).pages(plan: plan) }
    /// Gezeigte Seite; ist die gewählte ausgeschaltet oder im Schutzfall nicht erlaubt, die erste erlaubte.
    private var shownPage: TodayLayout.Page { pages.contains(page) ? page : (pages.first ?? .week) }
    /// Zentrale Schutzprüfung (F5): Woche zahlenarm als Tage, kein „noch offen“, keine Ziel-Linie (V3).
    private var showsNumbers: Bool {
        let gate = GateState(status: CareStatus.current(plan: plan), fewNumbersChosen: fewNumbers)
        return ProtectionGate.showsNumbers(.foodHistory, gate)
    }
    private var allowsRemaining: Bool { Protection.showsRemainingToggle(plan: plan) && showsNumbers }
    private var remainingMode: Bool { allowsRemaining && showRemaining }
    private var dayMeals: [Meal] { meals.on(selected) }
    private var targets: DayTargets { DayTargets.make(plan: plan, on: selected) }
    private var today: Date { Calendar.current.startOfDay(for: .now) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PurposeHeader(text: T("casc3.week.purpose"))
                if pages.count > 1 {
                    Picker(T("casc3.week.page"), selection: $page) {
                        ForEach(pages) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                if allowsRemaining {
                    Picker(T("dash.mode"), selection: $showRemaining) {
                        Text(T("dash.eaten")).tag(false)
                        Text(T("dash.remaining")).tag(true)
                    }
                    .pickerStyle(.segmented)
                }
                if showsNumbers {
                    Card(padding: GPSpace.outer) {
                        switch shownPage {
                        case .week: weekPage
                        case .balance: BalanceSummaryView(meals: meals, plan: plan)
                        }
                    }
                } else {
                    FoodDaysCalmCard()
                }
                // Weiter: der ganze Verlauf liegt in Fortschritt (Stammplatz), hier nur eine Verknüpfung zum Reiter.
                Button {
                    TabRouter.shared.requestedTab = TabRouter.progressTab
                    Haptics.tap()
                } label: {
                    Card(padding: GPSpace.outer) {
                        HStack {
                            PurposeRow(title: T("casc3.week.history"), purpose: T("casc3.week.history.d"),
                                       systemImage: "chart.xyaxis.line")
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite.
            .gpReadableWidth()
        }
        .screenBackground()
        .navigationTitle(T("casc3.week.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Woche

    private var weekBars: WeekBars { WeekBars.make(meals: meals, plan: plan, selected: selected) }

    private var weekNutrients: [WeekBars.Nutrient] {
        targets.carbs == nil ? [.kcal, .protein] : [.kcal, .protein, .carbs, .fat]
    }

    private func color(_ nutrient: WeekBars.Nutrient) -> Color {
        GPNutrient(nutrient).color
    }

    private var weekPage: some View {
        let bars = weekBars
        let rows = weekNutrients
        return VStack(alignment: .leading, spacing: 12) {
            weekNavigation(bars)
            HStack(alignment: .top, spacing: 12) {
                HStack(spacing: 4) {
                    ForEach(Array(bars.days.enumerated()), id: \.offset) { _, d in
                        dayColumn(d, rows: rows)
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
            Text(T("casc3.week.tapHint"))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if let day = bars.days.first(where: \.isSelected), day.hasEstimates {
                Text(T("dash.week.approxNote")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
        }
    }

    /// Woche vor und zurück, nie in die Zukunft.
    private func weekNavigation(_ bars: WeekBars) -> some View {
        let first = bars.days.first?.date ?? selected
        let last = bars.days.last?.date ?? selected
        let canGoForward = last < today
        return HStack {
            Button { shiftWeek(-1) } label: {
                Image(systemName: "chevron.left").font(.subheadline.weight(.semibold)).frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("casc3.week.prev"))
            Spacer(minLength: 4)
            Text(T("insight.dates", first.formatted(.dateTime.day().month(.abbreviated)),
                   last.formatted(.dateTime.day().month(.abbreviated))))
                .font(GPText.section.font)
                .monospacedDigit()
            Spacer(minLength: 4)
            Button { shiftWeek(1) } label: {
                Image(systemName: "chevron.right").font(.subheadline.weight(.semibold)).frame(width: 44, height: 44)
            }
            .disabled(!canGoForward)
            .accessibilityLabel(T("casc3.week.next"))
        }
        .foregroundStyle(.primary)
    }

    private func shiftWeek(_ delta: Int) {
        let cal = Calendar.current
        guard let moved = cal.date(byAdding: .day, value: delta * 7, to: selected) else { return }
        let day = min(cal.startOfDay(for: moved), today)
        withAnimation(.snappy) { selected = day }
        Haptics.tap()
    }

    private func dayColumn(_ d: WeekBars.Day, rows: [WeekBars.Nutrient]) -> some View {
        let traits: AccessibilityTraits = d.isSelected ? [.isButton, .isSelected] : [.isButton]
        return Button {
            guard !d.isFuture else { return }
            withAnimation(.snappy) { selected = d.date }
            Haptics.tick()
        } label: {
            VStack(spacing: 6) {
                ForEach(rows, id: \.self) { n in
                    bar(fill: d.fill(n), color: color(n), future: d.isFuture)
                }
                Text(letter(d.date))
                    .font(.caption2.weight(d.isSelected ? .bold : .regular))
                    .foregroundStyle(d.isFuture ? .tertiary : .secondary)
                // Tag mit Schätzungen: „ca.“ unter dem Buchstaben.
                Text(d.hasEstimates ? T("one.short") : " ").font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .overlay {
                if d.isSelected {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.75), lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(d.isFuture)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(d))
        .accessibilityAddTraits(traits)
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

    /// Rechte Spalte: Wert des gewählten Tages „von Ziel“ oder, mit „Noch offen“, was offen ist. Schätzungen mit „ca.“.
    private func sideValue(_ n: WeekBars.Nutrient) -> some View {
        let totals = dayMeals.totals
        let estimates = dayMeals.hasEstimates
        let value: String
        let of: String
        switch n {
        case .kcal:
            value = dayMeals.kcalTotalText
            of = sideDetail(value: totals.kcal, target: targets.kcal, unit: "", approx: estimates, step: estimates ? 100 : 50)
        case .protein:
            value = dayMeals.proteinTotalText + " " + T("dash.short.protein")
            of = sideDetail(value: totals.protein, target: targets.protein, unit: " g",
                            approx: dayMeals.hasProteinEstimates, step: dayMeals.hasProteinEstimates ? 5 : 1)
        case .carbs:
            value = approxGrams(totals.carbs, estimates) + " " + T("dash.short.carbs")
            of = sideDetail(value: totals.carbs, target: targets.carbs ?? 0, unit: " g", approx: estimates, step: estimates ? 5 : 1)
        case .fat:
            value = approxGrams(totals.fat, estimates) + " " + T("dash.short.fat")
            of = sideDetail(value: totals.fat, target: targets.fat ?? 0, unit: " g", approx: estimates, step: estimates ? 5 : 1)
        }
        return VStack(alignment: .leading, spacing: 0) {
            Text(value).font(GPText.caption.font.monospacedDigit()).lineLimit(1)
            Text(of).font(GPText.caption.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary).lineLimit(1)
        }
        .minimumScaleFactor(0.7)
    }

    /// „von 2.800“ oder mit „Noch offen“ der Rest (nie unter null, Schutzfall nie).
    private func sideDetail(value: Double, target: Double, unit: String, approx: Bool, step: Double) -> String {
        guard remainingMode else { return T("dash.of", target.whole + unit) }
        let rest = RemainingValue.make(value: value, target: target, step: step)
        switch rest {
        case .open(let open):
            let text: String = open.whole + unit
            return T("dash.row.open", approx ? T("one.ca", text) : text)
        case .likely: return T("dash.likely")
        case .reached: return T("dash.reached")
        }
    }

    private func approxGrams(_ value: Double, _ approx: Bool) -> String {
        approx ? ApproxDisplay.gramsText(value) : value.whole + " g"
    }

    private func accessibilityText(_ d: WeekBars.Day) -> String {
        let name = d.date.formatted(.dateTime.weekday(.wide))
        if d.isFuture { return T("dash.week.ax.future", name) }
        guard d.hasEntries else { return T("dash.week.ax.empty", name) }
        return T("dash.week.ax", name, ApproxDisplay.kcalNumber(d.totals.kcal, estimate: d.hasEstimates), d.targets.kcal.whole)
    }
}

/// Die eine Bilanz-Ansicht (Schnitt gegen Ziel über Woche oder Monat): Seite „Bilanz“ in „Meine Woche“ und, wenn
/// zugeschaltet, Teil „Bilanz“ auf „Heute“. Nie im Schutzfall (Aufrufer prüfen `Protection.showsBalancePage`).
struct BalanceSummaryView: View {
    @Environment(\.theme) private var theme
    let meals: [Meal]
    let plan: GainPlan?
    @State private var balanceDays = 7

    var body: some View {
        let s = PeriodSummary.make(meals: meals, plan: plan, days: balanceDays,
                                   incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
        return VStack(alignment: .leading, spacing: 12) {
            Picker(T("dash.balance.range"), selection: $balanceDays) {
                Text(T("period.week")).tag(7)
                Text(T("period.month")).tag(30)
            }
            .pickerStyle(.segmented)
            if s.loggedDays == 0 {
                Text(T("period.empty")).font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("dash.balance.avg")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    // Schnitt immer mit „ca.“ und auf 50 kcal gerundet (PeriodSummary.roundedAvgKcal).
                    Text(T("one.kcal", s.roundedAvgKcal.whole))
                        .font(GPText.title.font).monospacedDigit()
                    Text(s.loggedDays == 1 ? T("period.basis.one") : T("period.basis", s.loggedDays))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                }
                if s.comparesWithTarget, s.avgTarget > 0 {
                    balanceBar(avg: s.roundedAvgKcal, target: s.avgTarget)
                    Text(T("period.ofTarget", s.avgTarget.whole) + " · " + T("dash.balance.reached", s.reachedDays, s.loggedDays))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("dash.balance.few")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("dash.balance.note")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Schnitt gegen Ziel als ein Balken mit Ziellinie; über dem Ziel bis zum Rand, ohne Minus- oder Pluszahl.
    private func balanceBar(avg: Double, target: Double) -> some View {
        GeometryReader { geo in
            let scale = max(avg, target) * 1.1
            let w = geo.size.width
            let fillWidth = max(w * avg / max(scale, 1), 6)
            let lineX = min(w * target / max(scale, 1), w - 2)
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.14))
                Capsule().fill(GPNutrient.kcal.color).frame(width: fillWidth)
                Rectangle().fill(Color.primary).frame(width: 2, height: 18)
                    .offset(x: lineX)
            }
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}
