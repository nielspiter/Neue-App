import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch: oben die Tagesleiste Mo–So mit den vier Tageswerten, darunter wahlweise alle Tage mit Summen
/// (Standard) oder die Zeitleiste des gewählten Tags nach Stunden. Einstellungen über das Zahnrad.
struct DiaryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query private var favorites: [FavoriteMeal]
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(DiaryPrefs.viewKey) private var viewMode = DiaryPrefs.meals
    let onScan: () -> Void

    @State private var selectedDay = Calendar.current.startOfDay(for: .now)
    @State private var showCalendar = false
    @State private var showSettings = false
    @State private var showSummary = false
    @State private var moving: Meal?
    @State private var editing: Meal?
    /// „+“ einer Stunde: Eintragen-Blatt öffnen, danach bekommen die neuen Einträge diese Stunde.
    @State private var showQuickAdd = false
    @State private var pendingHour: Int?
    @State private var pendingDay = Date()
    @State private var knownIDs: Set<UUID> = []

    private var days: [(day: Date, meals: [Meal])] {
        let grouped = Dictionary(grouping: meals) { Calendar.current.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DiaryDayStrip(selectedDay: $selectedDay, meals: meals, plan: planStore.plan)
                Divider()
                content
                    .frame(maxHeight: .infinity)
            }
            .screenBackground()
            .navigationTitle(T("tab.diary"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showCalendar = true } label: {
                        Image(systemName: "calendar")
                    }
                    .accessibilityLabel(T("diary.calendar.title"))
                    Button { showSettings = true } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                    .accessibilityLabel(T("diary.settings.title"))
                    Menu {
                        Button { showSummary = true } label: {
                            Label(T("diary.summary.title"), systemImage: "sum")
                        }
                        Picker(T("diary.settings.view"), selection: $viewMode) {
                            Label(T("diary.view.meals"), systemImage: "list.bullet").tag(DiaryPrefs.meals)
                            Label(T("diary.view.timeline"), systemImage: "clock").tag(DiaryPrefs.timeline)
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel(T("diary.more"))
                }
            }
            .sheet(isPresented: $showCalendar) {
                DiaryDayPickerSheet(day: $selectedDay)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showSettings) {
                DiarySettingsSheet()
            }
            .sheet(isPresented: $showSummary) {
                DaySummarySheet(day: selectedDay)
            }
            .sheet(item: $moving) { meal in
                DiaryMoveSheet(meal: meal)
            }
            .sheet(item: $editing) { meal in
                DiaryEditSheet(meal: meal)
            }
            .sheet(isPresented: $showQuickAdd, onDismiss: applyPendingHour) {
                QuickAddView()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewMode == DiaryPrefs.timeline {
            DiaryTimelineView(
                day: selectedDay,
                meals: meals,
                onAdd: { hour in add(at: hour) },
                onEdit: { editing = $0 },
                onMove: { moving = $0 },
                onYesterday: { moveToYesterday($0) },
                onDelete: { context.delete($0) }
            )
        } else if meals.isEmpty {
            EmptyStateView(systemImage: "book.closed.fill", title: T("diary.empty.title"), message: T("diary.empty.body"), actionTitle: T("next.scan"), action: onScan)
        } else {
            mealList
        }
    }

    private var mealList: some View {
        ScrollViewReader { proxy in
            List {
                ForEach(days, id: \.day) { entry in
                    Section {
                        ForEach(entry.meals) { meal in
                            row(meal)
                        }
                        .onDelete { offsets in
                            for index in offsets { context.delete(entry.meals[index]) }
                        }
                    } header: {
                        dayHeader(entry.day, meals: entry.meals)
                    } footer: {
                        dayFooter(entry.meals)
                    }
                    .id(entry.day)
                }
            }
            .onChange(of: selectedDay) { _, day in
                withAnimation { proxy.scrollTo(Calendar.current.startOfDay(for: day), anchor: .top) }
            }
        }
    }

    private func row(_ meal: Meal) -> some View {
        NavigationLink {
            MealDetailView(meal: meal)
        } label: {
            // Große Schrift: Werte unter den Namen, damit nichts Silbe für Silbe umbricht.
            let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                HStack(spacing: 12) {
                    if meal.isDaySummary {
                        Image(systemName: meal.isFastingDay ? "moon" : "sum")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                    } else {
                        MealThumb(data: meal.photo, size: 44)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(meal.name).fixedSize(horizontal: false, vertical: true)
                        if !meal.isDaySummary {
                            Text(meal.date.formatted(date: .omitted, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                        }
                        OriginLabel(meal: meal)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                VStack(alignment: typeSize >= .xxLarge ? .leading : .trailing, spacing: 2) {
                    KcalValue(meal: meal)
                    ProteinValue(meal: meal)
                }
            }
        }
        .swipeActions(edge: .leading) {
            if !meal.isDaySummary {
                if DiaryMove.suggestsYesterday(meal.date) {
                    Button {
                        moveToYesterday(meal)
                    } label: {
                        Label(T("diary.move.yesterdayShort"), systemImage: "arrow.uturn.backward")
                    }
                    .tint(.indigo)
                }
                Button {
                    repeatMeal(meal, in: context)
                } label: {
                    Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                }
                .tint(theme.accent)
                // Portion merken: erscheint dann mit Stern unter „Oft gegessen“ auf „Heute“.
                favoriteButton(for: meal, favorites: favorites, in: context)
                    .tint(.yellow)
            }
        }
        .contextMenu {
            if !meal.isDaySummary {
                Button { moving = meal } label: { Label(T("diary.move"), systemImage: "clock.arrow.circlepath") }
                if DiaryMove.suggestsYesterday(meal.date) {
                    Button { moveToYesterday(meal) } label: { Label(T("diary.move.yesterday"), systemImage: "arrow.uturn.backward") }
                }
            }
            Button(role: .destructive) { context.delete(meal) } label: { Label(T("common.delete"), systemImage: "trash") }
        }
    }

    /// „+“ einer Stunde: das gewohnte Eintragen-Blatt; was dort neu dazukommt, landet danach in dieser Stunde.
    private func add(at hour: Int) {
        knownIDs = Set(meals.map(\.id))
        pendingDay = selectedDay
        pendingHour = hour
        showQuickAdd = true
    }

    private func applyPendingHour() {
        guard let hour = pendingHour else { return }
        pendingHour = nil
        let all = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        let target = DiaryTimeline.date(on: pendingDay, hour: hour)
        for meal in all where !knownIDs.contains(meal.id) {
            meal.date = target
        }
        knownIDs = []
        try? context.save()
    }

    private func moveToYesterday(_ meal: Meal) {
        withAnimation(.snappy) { meal.date = DiaryMove.toYesterday(meal.date) }
        try? context.save()
        Haptics.success()
    }

    /// Tag als Werkzeug: geplant (Ziel) gegen erreicht, mit Spanne, solange Schätzungen drin sind (Lehre 6 und 1).
    private func dayHeader(_ day: Date, meals: [Meal]) -> some View {
        let totals = meals.totals
        let target = planStore.plan?.kcalTarget(on: day) ?? 0
        let approx = meals.hasEstimates ? "≈" : ""
        return ViewThatFits(in: .horizontal) {
            HStack {
                Text(day.formatted(.dateTime.weekday(.abbreviated).day().month()))
                Spacer()
                Text(target > 0 ? T("diary.ofTarget", approx + totals.kcal.whole, target.whole) : "\(approx)\(totals.kcal.whole) kcal")
                    .monospacedDigit()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(day.formatted(.dateTime.weekday(.abbreviated).day().month()))
                Text(target > 0 ? T("diary.ofTarget", approx + totals.kcal.whole, target.whole) : "\(approx)\(totals.kcal.whole) kcal")
                    .monospacedDigit()
            }
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.primary)
        .textCase(nil)
    }

    /// Unter jedem Tag: erreicht oder wie viel fehlte, Eiweiß, und wie weit die Schätzungen den Tag offenlassen.
    @ViewBuilder
    private func dayFooter(_ meals: [Meal]) -> some View {
        let totals = meals.totals
        if meals.contains(where: \.isFastingDay) {
            // Fastentag: bekannt und vollständig, ohne „unter Ziel“ (neutral, kein Urteil).
            Label(T("diary.summary.fastingDay"), systemImage: "moon")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else if let plan = planStore.plan {
            let verdict = DayVerdict(meals: meals, kcalTarget: plan.kcalTarget(on: meals.first?.date ?? .now))
            VStack(alignment: .leading, spacing: 4) {
                Label(verdict.text, systemImage: verdict.symbol)
                    .foregroundStyle(verdict.reached ? AnyShapeStyle(theme.accent) : AnyShapeStyle(.secondary))
                    .fontWeight(verdict.reached ? .semibold : .regular)
                if meals.hasEstimates {
                    let span = meals.kcalSpan
                    Text(T("diary.eaten", span.low.whole, span.high.whole, totals.kcal.whole))
                }
                if meals.hasProteinEstimates {
                    let protein = meals.proteinSpan
                    Text(T("diary.proteinSpan", protein.low.whole, protein.high.whole, plan.proteinTarget.whole))
                } else {
                    Text(T("diary.protein", totals.protein.whole, plan.proteinTarget.whole))
                }
                // Antwort auf „War gestern vollständig eingetragen?“: Der Tag zählt im Wochen-Abgleich nicht (G-A3).
                if let first = meals.first,
                   DayCompleteness.load()[DayCompleteness.dayKey(first.date)] == false {
                    Label(T("diary.incomplete"), systemImage: "questionmark.circle")
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Einzelne Mahlzeit ansehen und Werte korrigieren.
struct MealDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var meal: Meal

    var body: some View {
        Form {
            if let data = meal.photo, let image = UIImage(data: data) {
                Section {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(height: 200).frame(maxWidth: .infinity).clipped()
                        .listRowInsets(EdgeInsets())
                }
            }
            Section {
                Label(meal.originText, systemImage: meal.originSymbol)
                if meal.isEstimate {
                    let span = meal.kcalSpan
                    LabeledContent(T("detail.span"), value: T("kcal.span", span.low.whole, span.high.whole))
                        .monospacedDigit()
                }
                if meal.proteinIsEstimate {
                    LabeledContent(T("detail.proteinSpan"), value: meal.proteinText)
                        .monospacedDigit()
                }
            } header: {
                Text(T("detail.origin"))
            } footer: {
                Text(meal.isEstimate ? T("detail.origin.estimate") : T("detail.origin.fixed"))
            }
            Section(T("detail.values")) {
                TextField(T("result.name"), text: $meal.name)
                // Eigene Kalorienzahl = vom Nutzer bestätigt: dann gilt sie ohne Spanne, überall.
                numberRow(T("macro.kcal"), value: Binding(
                    get: { meal.kcal },
                    set: { meal.kcal = $0; meal.confirmed = true }
                ), unit: "kcal")
                // Eigene Eiweißzahl gilt ohne Spanne: beide Enden auf den neuen Wert.
                numberRow(T("macro.protein"), value: Binding(
                    get: { meal.protein },
                    set: { meal.protein = $0; meal.proteinLow = $0; meal.proteinHigh = $0 }
                ), unit: "g")
                numberRow(T("macro.carbs"), value: $meal.carbs, unit: "g")
                numberRow(T("macro.fat"), value: $meal.fat, unit: "g")
                DatePicker(T("detail.time"), selection: $meal.date)
            }
            if !meal.items.isEmpty {
                Section(T("result.items")) {
                    ForEach(meal.items) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text("\(item.grams.whole) g · \(item.kcal.whole) kcal").foregroundStyle(.secondary).font(.subheadline)
                        }
                    }
                }
            }
            Section {
                Button {
                    repeatMeal(meal, in: context)
                    dismiss()
                } label: {
                    Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                }
            } footer: {
                Text(T("meal.again.hint"))
            }
            Section {
                Button(T("common.delete"), role: .destructive) {
                    context.delete(meal)
                    dismiss()
                }
            }
        }
        .navigationTitle(meal.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func numberRow(_ title: String, value: Binding<Double>, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(.secondary)
        }
    }
}

/// Schnell ohne Foto eintragen (z. B. Shake oder bekanntes Produkt).
struct QuickAddView: View {
    /// Womit das Blatt startet: alles, Suche mit Tastatur oder gleich die Strichcode-Kamera (Eingabefeld auf „Heute“).
    enum Start: String, Identifiable {
        case all, search, barcode
        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    @State private var name = ""
    @State private var kcal: Double?
    @State private var protein: Double?

    private let presets: [(String, Double, Double)] = [
        (T("quick.preset.shake"), 600, 35),
        (T("quick.preset.milk"), 130, 7),
        (T("quick.preset.nuts"), 180, 6),
        (T("quick.preset.pbtoast"), 290, 11)
    ]
    private let start: Start

    init(start: Start = .all) {
        self.start = start
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
            Form {
                FoodLookupSection(focusSearch: start == .search, startScanner: start == .barcode) { product, amount in
                    // Gegessene Menge mal Wert je 100, Name mit Menge und Einheit (G-13, getestet).
                    insert(product.diaryMeal(amount: amount))
                }
                TextEntrySection(
                    remainingKcal: (planStore.plan?.kcalTarget(on: .now) ?? 2500) - meals.on(.now).totals.kcal,
                    remainingProtein: (planStore.plan?.proteinTarget ?? 120) - meals.on(.now).totals.protein
                ) { analysis, text in
                    let t = analysis.total
                    let span = MealEstimate.span(for: analysis)
                    let protein = MealEstimate.proteinSpan(for: analysis)
                    insert(Meal(name: analysis.mealName.isEmpty ? text : analysis.mealName, kcal: MealEstimate.rounded(t.kcal), protein: t.protein,
                                carbs: t.carbs, fat: t.fat, confidence: span.shown.rawValue, items: analysis.items,
                                origin: .text, kcalLow: span.low, kcalHigh: span.high, proteinLow: protein.low, proteinHigh: protein.high))
                }
                OwnDishSection { meal in insert(meal) }.id("dishes")
                Section(T("quick.presets")) {
                    ForEach(presets, id: \.0) { preset in
                        Button {
                            insert(Meal(name: preset.0, kcal: preset.1, protein: preset.2, origin: .list))
                        } label: {
                            HStack {
                                Text(preset.0)
                                Spacer()
                                Text("\(preset.1.whole) kcal · \(preset.2.whole) g").foregroundStyle(.secondary).font(.subheadline)
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
                Section(T("quick.custom")) {
                    TextField(T("result.name"), text: $name)
                    TextField(T("macro.kcal"), value: $kcal, format: .number).keyboardType(.numberPad)
                    TextField(T("quick.proteinG"), value: $protein, format: .number).keyboardType(.numberPad)
                    Button(T("quick.add")) {
                        add(name: name.isEmpty ? T("quick.defaultName") : name, kcal: kcal ?? 0, protein: protein ?? 0)
                    }
                    .disabled((kcal ?? 0) <= 0)
                }
            }
            .onAppear {
                // Nur für Bildschirmfotos (`-scrollTo dishes`).
                if ScreenshotSupport.scrollTarget == "dishes" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("dishes", anchor: .top) }
                }
            }
            }
            .navigationTitle(T("quick.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        // Ganz deckend: ohne halbe Höhe scheint „Heute“ nicht mehr durch (Urteil Runde 1, Punkt 8).
        .presentationDetents([.large])
        // Ruhiger, deckender Hintergrund statt durchscheinendem Glas (Gegenprüfung 3).
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
    }

    private func add(name: String, kcal: Double, protein: Double) {
        insert(Meal(name: name, kcal: kcal, protein: protein, origin: .own))
    }

    private func insert(_ meal: Meal) {
        context.insert(meal)
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        dismiss()
    }
}

/// Herkunft einer Mahlzeit in einer Zeile, gleich im Tagebuch und auf „Heute“: kurz und je Wert (G-A7), z. B.
/// „Foto-Schätzung · mittel“, „Etikett“ oder „kcal: eigener Wert · Eiweiß: Foto-Schätzung“. Die lange Fassung steht
/// in der Einzelansicht.
struct OriginLabel: View {
    let meal: Meal

    var body: some View {
        Label(meal.originShort, systemImage: meal.originSymbol)
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kalorien einer Mahlzeit: Spanne bei einer Schätzung, sonst die feste Zahl.
struct KcalValue: View {
    let meal: Meal
    var emphasized = false

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(meal.kcalText)
                .font(emphasized ? .subheadline.weight(.bold) : .subheadline)
                .monospacedDigit()
                .foregroundStyle(emphasized ? .primary : .secondary)
                .multilineTextAlignment(.trailing)
            if meal.isEstimate {
                Text(T("kcal.counted", meal.kcal.whole))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .fixedSize()
    }
}

/// Eiweiß einer Mahlzeit kurz: „38–66 g Eiweiß“ bei einer Schätzung, sonst die feste Zahl (Messlatte Nr. 37).
/// Ruhig grau statt in der Akzentfarbe: eine unsichere Zahl soll nicht stärker leuchten als die Kalorien (Prüfung 30.11.).
struct ProteinValue: View {
    let meal: Meal

    var body: some View {
        Text("\(meal.proteinCompact) \(T("macro.proteinShort"))")
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .accessibilityLabel(meal.proteinIsEstimate ? T("protein.a11y.span", meal.proteinSpan.low.whole, meal.proteinSpan.high.whole) : "\(meal.protein.whole) g \(T("macro.proteinShort"))")
    }
}

/// Urteil über einen Tag: Ziel erreicht oder wie viel fehlte. Mit Schätzungen nur „erreicht“, wenn auch das
/// untere Ende der Spanne reicht; liegt nur die Mitte drüber, heißt es „wahrscheinlich erreicht“.
struct DayVerdict {
    let reached: Bool
    let text: String
    let symbol: String

    init(meals: [Meal], kcalTarget: Double) {
        let total = meals.totals.kcal
        let low = meals.kcalSpan.low
        if kcalTarget <= 0 {
            reached = false; text = ""; symbol = "circle"
        } else if low >= kcalTarget {
            reached = true; text = T("diary.reached"); symbol = "checkmark.seal.fill"
        } else if total >= kcalTarget {
            reached = false; text = T("diary.reachedLikely"); symbol = "checkmark.seal"
        } else if meals.hasEstimates {
            // Eine Spanne, kein zweites „1.340“ mit anderer Bedeutung (Urteil Runde 1, Punkt 5).
            let high = meals.kcalSpan.high
            reached = false; text = T("diary.missingSpan", max(kcalTarget - high, 0).whole, (kcalTarget - low).whole); symbol = "circle.dashed"
        } else {
            reached = false; text = T("diary.missing", (kcalTarget - total).whole, Int((total / kcalTarget * 100).rounded())); symbol = "circle.dashed"
        }
    }
}
