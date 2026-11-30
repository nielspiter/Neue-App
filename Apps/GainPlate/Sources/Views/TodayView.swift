import SwiftUI
import SwiftData
import PhotoCore

/// Start: Tagesziel, nächster Schritt, heutige Mahlzeiten.
struct TodayView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(CoreServices.self) private var core
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    let onScan: () -> Void
    let onQuickAdd: () -> Void

    /// Gezeigter Tag; vor und zurück wie im Tagebuch der Vorlagen (BULKR, Yazio). Nie in die Zukunft.
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var showWeekPlan = false
    @State private var showFrequentInfo = false
    private var isToday: Bool { Calendar.current.isDateInToday(day) }
    private var todayMeals: [Meal] { meals.on(day) }
    private var totals: Nutrients { todayMeals.totals }
    private var kcalTarget: Double { planStore.plan?.kcalTarget(on: day) ?? 2500 }
    private var proteinTarget: Double { planStore.plan?.proteinTarget ?? 120 }
    private var streak: Int { Streaks.compute(dates: meals.map(\.date)).current }
    /// Für das Startbildschirm-Widget: immer der heutige Tag, egal welcher Tag gerade gezeigt wird.
    private var widgetValues: GainWidgetValues {
        GainWidgetValues(todayMeals: meals.on(.now), kcalTarget: planStore.plan?.kcalTarget(on: .now) ?? 2500, proteinTarget: proteinTarget)
    }

    /// Ziele der nächsten sieben Tage nach Wochentag, fürs Widget nach Mitternacht.
    private var weekdayTargets: [Int: Double] {
        guard let plan = planStore.plan else { return [:] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        var targets: [Int: Double] = [:]
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            targets[calendar.component(.weekday, from: day)] = plan.kcalTarget(on: day, calendar: calendar)
        }
        return targets
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if isToday {
                        // Wiederkehr: zuerst die eine Hauptaktion, dann wiederkehrendes Essen mit einem Tipp,
                        // erst danach die Zahlen (Lehre 4 aus den Prüfungen von Wiederwert und Rotstift).
                        nextStepCard
                        frequentSection
                    }
                    goalCard
                    if isToday {
                        fillUpCard
                        weekPlanCard
                    }
                    mealsSection.id("meals")
                    MedicalDisclaimer().padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .navigationDestination(isPresented: $showWeekPlan) { WeekPlanView() }
            .onChange(of: widgetValues, initial: true) { _, values in values.write(to: GainWidget.store) }
            .onChange(of: weekdayTargets, initial: true) { _, targets in GainWidget.writeWeekdayTargets(targets, to: GainWidget.store) }
            .onAppear {
                // Nur für Bildschirmfotos (`-showWeekPlan YES`, `-scrollTo meals`).
                // Kurz warten, bis die Navigation steht; sofortiges Öffnen ließ den Wochenplan auf Bildschirmfotos leer.
                if ScreenshotSupport.showsWeekPlan {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { showWeekPlan = true }
                }
                if let target = ScreenshotSupport.scrollTarget {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { reader.scrollTo(target, anchor: .top) }
                }
            }
            }
            .screenBackground()
            .navigationTitle(T("tab.today"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    // Mit Wort statt nur Plus: Eintragen ohne Foto (Text, Extras, eigene Zahlen).
                    Button(action: onQuickAdd) {
                        Label(T("today.addNoPhoto"), systemImage: "square.and.pencil")
                            .labelStyle(.titleAndIcon)
                            .font(.system(.subheadline, weight: .semibold))
                    }
                }
            }
        }
    }

    /// Bei großer Schrift rutschen Serie und Gratis-Fotos in eine eigene Zeile, damit der Tag lesbar bleibt.
    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) {
                dayNav
                Spacer()
                pills
            }
            VStack(alignment: .leading, spacing: 6) {
                dayNav
                HStack(spacing: 6) { pills }
            }
        }
    }

    private var dayNav: some View {
        HStack(spacing: 6) {
            Button { shiftDay(-1) } label: {
                Image(systemName: "chevron.left").font(.subheadline.weight(.semibold)).frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("today.prevDay"))
            Text(isToday ? T("today.today") : day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(isToday ? .primary : .secondary)
                .fixedSize()
            Button { shiftDay(1) } label: {
                Image(systemName: "chevron.right").font(.subheadline.weight(.semibold)).frame(width: 44, height: 44)
            }
            .disabled(isToday)
            .accessibilityLabel(T("today.nextDay"))
        }
    }

    @ViewBuilder
    private var pills: some View {
        if planStore.plan?.isTrainingDay(day) == true {
            InfoPill(T("today.trainingDay"), systemImage: "dumbbell.fill", tint: theme.accent)
                .fixedSize()
        }
        if streak > 0 {
            InfoPill(streak == 1 ? T("today.streak.one") : T("today.streak", streak), systemImage: "flame.fill", tint: theme.accent)
                .fixedSize()
        }
        if !core.purchases.hasAccess {
            InfoPill(T("today.free", core.gate.freeScansLeft), systemImage: "camera", tint: .secondary)
                .fixedSize()
        }
    }

    private func shiftDay(_ delta: Int) {
        let cal = Calendar.current
        guard let next = cal.date(byAdding: .day, value: delta, to: day) else { return }
        let today = cal.startOfDay(for: .now)
        withAnimation(.snappy) { day = min(cal.startOfDay(for: next), today) }
        Haptics.tap()
    }

    private var goalCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 22) {
                ZStack {
                    ProgressRing(progress: totals.kcal / kcalTarget, lineWidth: 16)
                    ProgressRing(progress: totals.protein / proteinTarget, lineWidth: 9, color: theme.accentSecondary.opacity(0.9))
                        .padding(24)
                    VStack(spacing: 0) {
                        // Ring zeigt, was gegessen ist; was fehlt, steht oben im nächsten Schritt (Urteil Runde 1, Punkt 4).
                        Text((todayMeals.hasEstimates ? "≈" : "") + totals.kcal.whole)
                            .font(theme.font(.title2, weight: .bold))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Text(T("today.kcalOf", kcalTarget.whole)).font(.caption).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 20)
                    .minimumScaleFactor(0.7)
                }
                .frame(width: 138, height: 138)

                VStack(alignment: .leading, spacing: 12) {
                    macroRow(T("macro.kcal"), value: totals.kcal, target: kcalTarget, unit: "", color: theme.accent,
                             approx: todayMeals.hasEstimates)
                    macroRow(T("macro.protein"), value: totals.protein, target: proteinTarget, unit: "g", color: theme.accentSecondary,
                             approx: todayMeals.hasProteinEstimates)
                    if let plan = planStore.plan {
                        macroRow(T("macro.carbs"), value: totals.carbs, target: plan.carbsTarget, unit: "g", color: .blue.opacity(0.7))
                        macroRow(T("macro.fat"), value: totals.fat, target: plan.fatTarget, unit: "g", color: .purple.opacity(0.7))
                    }
                }
            }
            // Solange Schätzungen drin sind, sagt der Tag, wie weit er danebenliegen kann (gleiche Zahl wie im Tagebuch).
            if todayMeals.hasEstimates {
                let span = todayMeals.kcalSpan
                Label(T("today.span", span.low.whole, span.high.whole), systemImage: "plusminus.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            // Eiweiß genauso: geschätzt heißt Spanne, nicht eine feste Zahl (Messlatte Nr. 37).
            if todayMeals.hasProteinEstimates {
                let protein = todayMeals.proteinSpan
                Label(T("today.proteinSpan", protein.low.whole, protein.high.whole), systemImage: "plusminus.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, todayMeals.hasEstimates ? 4 : 12)
            }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func macroRow(_ title: String, value: Double, target: Double, unit: String, color: Color, approx: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(title).font(.caption.weight(.semibold))
                    Spacer()
                    Text("\(approx ? "≈" : "")\(value.whole)/\(target.whole)\(unit)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(.caption.weight(.semibold))
                    Text("\(approx ? "≈" : "")\(value.whole)/\(target.whole)\(unit)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            ProgressView(value: min(value / max(target, 1), 1)).tint(color)
        }
    }

    /// Der Nutzer soll immer wissen, was als Nächstes kommt.
    private var nextStepCard: some View {
        let remaining = kcalTarget - totals.kcal
        let (title, detail, icon): (String, String, String) = {
            let hour = Calendar.current.component(.hour, from: .now)
            if todayMeals.isEmpty {
                return (hour < 11 ? T("next.breakfast") : T("next.firstMeal"), T("next.firstMeal.d"), "sunrise.fill")
            }
            if remaining <= 0 {
                return (T("next.done"), T("next.done.d"), "checkmark.seal.fill")
            }
            if totals.protein < proteinTarget * 0.6 && hour >= 15 {
                return (T("next.protein", Int(proteinTarget - totals.protein)), T("next.protein.d"), "bolt.fill")
            }
            return (todayMeals.hasEstimates ? T("next.remaining.approx", Int(remaining)) : T("next.remaining", Int(remaining)), T("next.remaining.d"), "fork.knife")
        }()
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 44, height: 44)
                        .background(theme.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("next.label")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                        Text(title).font(theme.font(.headline, weight: .bold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                // Die eine Hauptaktion oben auf „Heute“ (Lehre 4); die Menüleiste bleibt der Weg von jeder anderen Seite.
                if isToday {
                    Button(action: onScan) {
                        Label(T("today.scanMeal"), systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                }
            }
        }
    }

    /// Zwei bis drei Ideen, die offene Menge zu füllen, mit Zahlen aus einer festen Liste (Soll V1).
    @ViewBuilder
    private var fillUpCard: some View {
        let remaining = kcalTarget - totals.kcal
        let ideas = FillUpFood.suggestions(
            remainingKcal: remaining,
            remainingProtein: proteinTarget - totals.protein,
            appetite: planStore.plan?.appetite
        )
        if !todayMeals.isEmpty, !ideas.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("fill.title", Int(MealEstimate.rounded(remaining))))
                        .font(theme.font(.headline, weight: .bold))
                    if planStore.plan?.appetite == "hard" {
                        Text(T("fill.smallAppetite")).font(.caption).foregroundStyle(.secondary)
                    }
                    ForEach(ideas) { food in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(food.name).font(.system(.subheadline, weight: .semibold))
                                    .fixedSize(horizontal: false, vertical: true)
                                Text("+\(food.kcal.whole) kcal · +\(food.protein.whole) g \(T("macro.proteinShort"))")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                context.insert(Meal(name: food.name, kcal: food.kcal, protein: food.protein, origin: .list))
                                try? context.save()
                                Haptics.success()
                            } label: {
                                Image(systemName: "plus.circle.fill").font(.title2)
                            }
                            .foregroundStyle(theme.accent)
                            .accessibilityLabel(T("fill.add", food.name))
                        }
                    }
                    SourceNote(.calculated, source: T("fill.source"))
                }
            }
        }
    }

    /// Einstieg in Wochenplan und Einkaufsliste (Vorlage BULKR, Yazio).
    private var weekPlanCard: some View {
        Button {
            showWeekPlan = true
        } label: {
            Card {
                HStack(spacing: 14) {
                    Image(systemName: "cart.fill")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 44, height: 44)
                        .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("week.card.title")).font(theme.font(.headline, weight: .semibold))
                        Text(T("week.card.body")).font(.footnote).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    /// Oft gegessene Gerichte mit einem Tipp noch einmal eintragen (Vorlage MacroFactor, Yazio).
    @ViewBuilder
    private var frequentSection: some View {
        let frequent = meals.frequent
        if !frequent.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    SectionHeader(T("frequent.title"))
                    Button { showFrequentInfo.toggle() } label: {
                        Image(systemName: "info.circle").font(.subheadline).foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(T("frequent.info"))
                    .popover(isPresented: $showFrequentInfo) {
                        Text(T("frequent.footer")).font(.footnote).padding()
                            .frame(idealWidth: 280).fixedSize(horizontal: false, vertical: true)
                            .presentationCompactAdaptation(.popover)
                    }
                    Spacer()
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(frequent) { meal in
                            Button {
                                repeatMeal(meal, in: context)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(meal.name).font(.subheadline.weight(.semibold))
                                        .lineLimit(3).fixedSize(horizontal: false, vertical: true)
                                    Text("\(meal.kcalText) · \(meal.proteinCompact) \(T("macro.proteinShort"))")
                                        .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                                }
                                .frame(width: 200, alignment: .topLeading)
                                .padding(12)
                                .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("frequent.add", meal.name))
                        }
                    }
                }
            }
        }
    }

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(isToday ? T("today.meals") : T("today.mealsDay"), trailing: todayMeals.isEmpty ? nil : T("today.mealsCount", todayMeals.count))
            if todayMeals.isEmpty {
                Card {
                    EmptyStateView(systemImage: "camera.viewfinder", title: T("today.empty.title"), message: T("today.empty.body"))
                }
            } else {
                // Mahlzeiten nach Tageszeit getrennt (Vorlage BULKR, Yazio).
                ForEach(MealSlot.allCases, id: \.self) { slot in
                    let slotMeals = todayMeals.filter { MealSlot(date: $0.date) == slot }
                    if !slotMeals.isEmpty {
                        HStack {
                            Text(slot.title).font(.system(.footnote, weight: .semibold)).foregroundStyle(.secondary)
                            Spacer()
                            Text("\(slotMeals.hasEstimates ? "≈" : "")\(slotMeals.reduce(0) { $0 + $1.kcal }.whole) kcal")
                                .font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                        }
                        .padding(.top, 4)
                        ForEach(slotMeals) { meal in
                            NavigationLink {
                                MealDetailView(meal: meal)
                            } label: {
                                MealRow(meal: meal)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button {
                                    repeatMeal(meal, in: context)
                                } label: {
                                    Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                                }
                                Button(role: .destructive) {
                                    context.delete(meal)
                                } label: {
                                    Label(T("common.delete"), systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

/// Tageszeit einer Mahlzeit, aus der Uhrzeit (kein Extra-Tipper beim Eintragen).
enum MealSlot: CaseIterable {
    case breakfast, lunch, afternoon, dinner, late

    init(date: Date, calendar: Calendar = .current) {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 4..<11: self = .breakfast
        case 11..<15: self = .lunch
        case 15..<18: self = .afternoon
        case 18..<22: self = .dinner
        default: self = .late
        }
    }

    var title: String {
        switch self {
        case .breakfast: return T("slot.breakfast")
        case .lunch: return T("slot.lunch")
        case .afternoon: return T("slot.afternoon")
        case .dinner: return T("slot.dinner")
        case .late: return T("slot.late")
        }
    }
}

extension View {
    /// Gleiche Mahlzeit noch einmal eintragen, mit heutiger Uhrzeit (Messlatte B1.3).
    @MainActor
    func repeatMeal(_ meal: Meal, in context: ModelContext) {
        // Herkunft, Spanne und Bestätigung wandern mit: eine wiederholte Schätzung bleibt eine Schätzung.
        let copy = Meal(name: meal.name, kcal: meal.kcal, protein: meal.protein, carbs: meal.carbs, fat: meal.fat,
                        confidence: meal.confidence, photo: meal.photo, items: meal.items,
                        origin: meal.origin, kcalLow: meal.kcalLow, kcalHigh: meal.kcalHigh,
                        proteinLow: meal.proteinLow, proteinHigh: meal.proteinHigh)
        copy.confirmed = meal.confirmed
        context.insert(copy)
        try? context.save()
        Haptics.success()
    }
}

/// Zeile einer Mahlzeit mit Vorschaubild.
struct MealRow: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let meal: Meal

    var body: some View {
        // Große Schrift: Werte unter den Namen statt daneben, sonst bricht der Name Silbe für Silbe um.
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 14))
        Card(padding: 12) {
            layout {
                HStack(spacing: 14) {
                MealThumb(data: meal.photo)
                VStack(alignment: .leading, spacing: 4) {
                    Text(meal.name).font(theme.font(.headline, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(meal.date.formatted(date: .omitted, time: .shortened))
                        .font(.caption).foregroundStyle(.secondary)
                    OriginLabel(meal: meal)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                }
                VStack(alignment: typeSize >= .xxLarge ? .leading : .trailing, spacing: 2) {
                    KcalValue(meal: meal, emphasized: true)
                    ProteinValue(meal: meal)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct MealThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var size: CGFloat = 54

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.12)
                    Image(systemName: "fork.knife").foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
