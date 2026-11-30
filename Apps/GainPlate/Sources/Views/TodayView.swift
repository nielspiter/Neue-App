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
    @Query private var favorites: [FavoriteMeal]

    let onScan: () -> Void
    let onQuickAdd: () -> Void

    /// Gezeigter Tag; vor und zurück wie im Tagebuch der Vorlagen (BULKR, Yazio). Nie in die Zukunft.
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var showWeekPlan = false
    /// Kalender zum Springen auf einen früheren Tag (Vorlage BULKR): Tipp auf das Datum oben.
    @State private var showCalendar = false
    private var isToday: Bool { Calendar.current.isDateInToday(day) }
    private var todayMeals: [Meal] { meals.on(day) }
    private var totals: Nutrients { todayMeals.totals }
    private var kcalTarget: Double { planStore.plan?.kcalTarget(on: day) ?? 2500 }
    private var proteinTarget: Double { planStore.plan?.proteinTarget(on: day) ?? 120 }
    private var streak: Int { Streaks.compute(dates: meals.map(\.date)).current }
    /// Für das Startbildschirm-Widget: immer der heutige Tag, egal welcher Tag gerade gezeigt wird.
    private var widgetValues: GainWidgetValues {
        GainWidgetValues(todayMeals: meals.on(.now), kcalTarget: planStore.plan?.kcalTarget(on: .now) ?? 2500,
                          proteinTarget: planStore.plan?.proteinTarget(on: .now) ?? 120)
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

    /// Eiweiß-Ziele der nächsten sieben Tage nach Wochentag (Programm mit eigenen Zielen je Tag).
    private var weekdayProteinTargets: [Int: Double] {
        guard let plan = planStore.plan else { return [:] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        var targets: [Int: Double] = [:]
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            targets[calendar.component(.weekday, from: day)] = plan.proteinTarget(on: day, calendar: calendar)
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
                        TodayNextStepCard(meals: todayMeals, kcalTarget: kcalTarget, proteinTarget: proteinTarget,
                                          appetite: planStore.plan?.appetite,
                                          // Schutzfall: keine Serie (Protection.showsStreak).
                                          streak: Protection.showsStreak(plan: planStore.plan) ? streak : 0,
                                          onScan: onScan,
                                          protection: Protection(plan: planStore.plan))
                        FrequentMealsRow(meals: meals, showsNumbers: Protection.showsQuickPickNumbers(plan: planStore.plan))
                        // G-A3: einmal ruhig fragen, ob gestern vollständig eingetragen ist (sonst unsichtbar).
                        YesterdayCheckCard(meals: meals)
                    }
                    goalCard
                    // Wochenplan ist ein Essens-Vorschlag: in Schutzfällen nicht auf „Heute“ (G-14).
                    if isToday && Protection.allowsFoodSuggestions(plan: planStore.plan) {
                        weekPlanCard
                    }
                    mealsSection.id("meals")
                    MedicalDisclaimer().padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            // Schnelle Eingabe wie ein Suchfeld, fest über der Menüleiste (Vorlage BULKR).
            .safeAreaInset(edge: .bottom) {
                if isToday { TodayQuickEntryBar() }
            }
            .navigationDestination(isPresented: $showWeekPlan) { WeekPlanView() }
            .sheet(isPresented: $showCalendar) {
                DayPickerSheet(day: $day)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .onChange(of: widgetValues, initial: true) { _, values in values.write(to: GainWidget.store) }
            .onChange(of: weekdayTargets, initial: true) { _, targets in GainWidget.writeWeekdayTargets(targets, to: GainWidget.store) }
            .onChange(of: weekdayProteinTargets, initial: true) { _, targets in
                GainWidget.writeWeekdayProteinTargets(targets, to: GainWidget.store)
            }
            .onAppear {
                // Nur für Bildschirmfotos (`-showWeekPlan YES`, `-scrollTo meals`).
                // Kurz warten, bis die Navigation steht; sofortiges Öffnen ließ den Wochenplan auf Bildschirmfotos leer.
                if ScreenshotSupport.showsWeekPlan {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { showWeekPlan = true }
                }
                // Nur für Bildschirmfotos (`-openCalendar YES`): vorgestern gewählt, Kalender offen.
                if ScreenshotSupport.opensCalendar {
                    let cal = Calendar.current
                    day = cal.date(byAdding: .day, value: -2, to: cal.startOfDay(for: .now)) ?? day
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showCalendar = true }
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

    /// Bei großer Schrift rutschen die Pillen in eine eigene Zeile, bei sehr großer Schrift untereinander,
    /// damit der Tag lesbar bleibt.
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
            VStack(alignment: .leading, spacing: 6) {
                dayNav
                VStack(alignment: .leading, spacing: 6) { pills }
            }
        }
    }

    private var dayTitle: String {
        isToday ? T("today.today") : day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    private var dayNav: some View {
        HStack(spacing: 6) {
            Button { shiftDay(-1) } label: {
                Image(systemName: "chevron.left").font(.subheadline.weight(.semibold)).frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("today.prevDay"))
            // Tipp auf das Datum: Kalender, um auf einen beliebigen früheren Tag zu springen.
            Button {
                showCalendar = true
            } label: {
                HStack(spacing: 4) {
                    Text(dayTitle)
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(isToday ? .primary : .secondary)
                    Image(systemName: "calendar")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.accent)
                }
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("today.calendar.label", dayTitle))
            Button { shiftDay(1) } label: {
                Image(systemName: "chevron.right").font(.subheadline.weight(.semibold)).frame(width: 44, height: 44)
            }
            .disabled(isToday)
            .accessibilityLabel(T("today.nextDay"))
        }
    }

    @ViewBuilder
    private var pills: some View {
        // Zurück zu heute in einem Tipp, wenn ein früherer Tag gezeigt wird.
        if !isToday {
            Button {
                withAnimation(.snappy) { day = Calendar.current.startOfDay(for: .now) }
                Haptics.tap()
            } label: {
                InfoPill(T("today.today"), systemImage: "arrow.uturn.forward", tint: theme.accent)
                    .fixedSize()
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("today.backToToday"))
        }
        // Phase mit Woche seit Planstart (Vorlage BULKR); in Schutzfällen neutral „Dein Plan“ (Protection.phaseLabel).
        if let phase = Protection.phaseLabel(plan: planStore.plan, on: day) {
            InfoPill(phase, systemImage: "calendar.badge.clock",
                     tint: Protection.phaseWording(plan: planStore.plan) == .bulk ? theme.accent : .secondary)
                .fixedSize()
        }
        if planStore.plan?.isTrainingDay(day) == true {
            InfoPill(T("today.trainingDay"), systemImage: "dumbbell.fill", tint: theme.accent)
                .fixedSize()
        }
        // Serie und Gratis-Fotos stehen leise unter der ersten Karte (TodayNextStepCard).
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
                        // Kohlenhydrate und Fett der Schätzungen sind genauso unsicher (Prüfung 30.11.):
                        // dann mit „≈“ und auf 5 g gerundet statt einer festen Grammzahl.
                        macroRow(T("macro.carbs"), value: totals.carbs, target: plan.carbsTarget(on: day), unit: "g", color: .blue.opacity(0.7),
                                 approx: todayMeals.hasEstimates, approxStep: 5)
                        macroRow(T("macro.fat"), value: totals.fat, target: plan.fatTarget(on: day), unit: "g", color: .purple.opacity(0.7),
                                 approx: todayMeals.hasEstimates, approxStep: 5)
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

    /// `approxStep`: Bei einer Schätzung auf so viele Einheiten gerundet (1 = nicht runden).
    private func macroRow(_ title: String, value: Double, target: Double, unit: String, color: Color, approx: Bool = false,
                          approxStep: Double = 1) -> some View {
        let shown = approx && approxStep > 1 ? (value / approxStep).rounded() * approxStep : value
        return VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(title).font(.caption.weight(.semibold))
                    Spacer()
                    Text("\(approx ? "≈" : "")\(shown.whole)/\(target.whole)\(unit)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(.caption.weight(.semibold))
                    Text("\(approx ? "≈" : "")\(shown.whole)/\(target.whole)\(unit)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            ProgressView(value: min(value / max(target, 1), 1)).tint(color)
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
                            // Je Tageszeit ein kleines Plus zum Nachtragen ohne Foto (Vorlage BULKR).
                            if isToday {
                                Button(action: onQuickAdd) {
                                    Image(systemName: "plus.circle").font(.subheadline.weight(.semibold))
                                        .frame(width: 44, height: 44)
                                }
                                .foregroundStyle(theme.accent)
                                .accessibilityLabel(T("slot.add", slot.title))
                            }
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
                                favoriteButton(for: meal, favorites: favorites, in: context)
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
        // Herkunft, Spanne und Bestätigung wandern mit (`Meal.repeated`): eine wiederholte Schätzung bleibt eine Schätzung.
        context.insert(meal.repeated())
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

/// Kompakter Kalender: Tag wählen und dorthin springen, nie in die Zukunft.
private struct DayPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var day: Date
    @State private var picked: Date

    init(day: Binding<Date>) {
        _day = day
        _picked = State(initialValue: day.wrappedValue)
    }

    private var showsToday: Bool { Calendar.current.isDateInToday(day) }

    var body: some View {
        NavigationStack {
            ScrollView {
                DatePicker(T("today.calendar.pick"), selection: $picked, in: ...Date.now, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding(.horizontal, 16)
            }
            .navigationTitle(T("today.calendar.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("today.today")) { choose(.now) }
                        .disabled(showsToday)
                        .accessibilityLabel(T("today.backToToday"))
                }
            }
            .onChange(of: picked) { _, newValue in choose(newValue) }
        }
    }

    private func choose(_ date: Date) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        withAnimation(.snappy) { day = min(cal.startOfDay(for: date), today) }
        Haptics.tap()
        dismiss()
    }
}
