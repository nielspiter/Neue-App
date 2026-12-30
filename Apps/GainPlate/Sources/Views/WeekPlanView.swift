import SwiftUI
import SwiftData
import PhotoCore

/// Ernährung: Rezepte, Wochenplan mit Tageswahl und Einkaufsliste (Vorlage BULKR „Meal Plan“ und „Recipes“).
/// Drei Teile oben zum Umschalten statt eines eigenen Menüpunkts (die Menüleiste hat höchstens vier).
struct WeekPlanView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    /// 0 Mein Plan, 1 Einkauf, 2 Rezepte. `-weekTab` (nur Bildschirmfotos) oder `initialTab` (Plan › Mein Essen).
    @State private var tab: Int
    @State private var logged: String?
    @State private var dayAsk = DayAsk()
    @AppStorage("gain.shopping.checked") private var checkedRaw = ""
    /// Getauschte Gerichte der laufenden Woche: „Wochen-Kennung|2-1=bolognese;…“ (nur auf dem iPhone).
    @AppStorage("gain.week.swaps") private var swapsRaw = ""
    /// Einstellungen des Plans (nur auf dem iPhone), siehe `PlanSetupSheet`.
    @AppStorage(PlanSetup.Keys.effort) private var effort = 0
    @AppStorage(PlanSetup.Keys.cheap) private var cheapOnly = false
    @AppStorage(PlanSetup.Keys.same) private var sameEveryDay = false
    @AppStorage(PlanSetup.Keys.seed) private var seed = 0
    @State private var openDish: String?
    /// Gewählter Tag im Plan (0 = Montag); nil = heute. `-weekDay 2` (nur Bildschirmfotos) wählt Mittwoch.
    @State private var selectedDay: Int? = ScreenshotSupport.weekDay
    @State private var filter = RecipeFilter()
    @State private var openRecipe: RecipeRoute?
    @State private var showSetup = false
    /// Kein passendes Gericht (G-39): die zwei Auswege „Filter ändern“ und „Eigenes Gericht“.
    @State private var showExclusions = false
    @State private var showOwnDish = false
    /// GP-0371 (D8): für die Kerbe des Sollbereichs am Teller über dem Tagesplan.
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @Environment(\.dynamicTypeSize) private var typeSize

    /// `initialTab`: welcher Teil sich öffnet (Plan › Mein Essen hat je eine Zeile für Plan, Rezepte und Einkauf).
    init(initialTab: Int? = nil) {
        _tab = State(initialValue: initialTab ?? UserDefaults.standard.integer(forKey: "weekTab"))
    }

    private var setup: PlanSetup {
        PlanSetup(effort: effort, cheapOnly: cheapOnly, sameEveryDay: sameEveryDay, seed: seed)
    }

    private var basePlan: WeekPlan {
        WeekPlan.make(kcalTarget: planStore.plan?.kcalTarget ?? 2500, appetite: planStore.plan?.appetite, setup: setup,
                      losing: losing)
    }

    /// Abnehmen: leichtere Gerichte, Summe nie über dem Tagesziel.
    private var losing: Bool { planStore.plan?.isLosing == true }

    private var swaps: [String: String] {
        WeekPlan.swaps(from: swapsRaw, weekKey: basePlan.key)
    }

    private var plan: WeekPlan {
        WeekPlan.make(kcalTarget: planStore.plan?.kcalTarget ?? 2500, appetite: planStore.plan?.appetite, swaps: swaps,
                      targetOn: planStore.plan.map { p in { (date: Date) -> Double in p.kcalTarget(on: date) } },
                      setup: setup, losing: losing)
    }

    /// Eintragen ist ein Essens-Vorschlag: in Schutzfällen nie (G-14).
    private var canLog: Bool { Protection.allowsFoodSuggestions(plan: planStore.plan) }

    private func swap(_ dish: PlanDish, dayIndex: Int, plan: WeekPlan) {
        guard let next = WeekPlan.alternative(to: dish.id, slot: dish.slot, appetite: planStore.plan?.appetite, setup: setup,
                                                losing: losing) else { return }
        var s = swaps
        s[WeekPlan.swapKey(day: dayIndex, slot: dish.slot)] = next.id
        swapsRaw = plan.key + "|" + s.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: ";")
        Haptics.tick()
    }

    /// „Anderer Plan“: neue Reihenfolge der Gerichte, Einstellungen bleiben, getauschte Gerichte fallen weg.
    private func regenerate() {
        seed = (seed + 1) % 1000
        swapsRaw = ""
        openDish = nil
        logged = nil
        Haptics.tick()
    }

    private var recipeShown: Binding<Bool> {
        Binding(get: { openRecipe != nil }, set: { if !$0 { openRecipe = nil } })
    }

    var body: some View {
        let plan = plan
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker("", selection: $tab) {
                    Text(T("week.tab.recipes")).tag(2)
                    Text(T("week.tab.plan")).tag(0)
                    Text(T("week.tab.shopping")).tag(1)
                }
                .pickerStyle(.segmented)
                switch tab {
                case 1:
                    shoppingList(plan)
                case 2:
                    RecipeListSection(filter: $filter, kcalTarget: planStore.plan?.kcalTarget) { dish, factor in
                        openRecipe = RecipeRoute(dish: dish, factor: factor, logsToday: canLog, forGoal: filter.fitsMe && planStore.plan != nil)
                    }
                default:
                    planDay(plan)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite.
            .gpReadableWidth()
        }
        .surfaceScreenBackground()
        .onAppear {
            if ScreenshotSupport.opensFirstDish,
               let i = plan.dayIndex(of: .now),
               let first = plan.days[i].dishes.first {
                openDish = "\(i)-\(first.id)"
            }
            // Nur für Bildschirmfotos: Rezept gleich offen, kurz nach dem Öffnen dieser Seite.
            if let id = ScreenshotSupport.weekRecipe, let dish = PlanDish.all.first(where: { $0.id == id }) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    openRecipe = RecipeRoute(dish: dish, factor: 1, logsToday: canLog, forGoal: false)
                }
            }
        }
        .navigationDestination(isPresented: recipeShown) {
            if let route = openRecipe {
                RecipeDetailView(route: route)
            }
        }
        .dayAsk(dayAsk)
        .sheet(isPresented: $showSetup) {
            PlanSetupSheet()
        }
        .sheet(isPresented: $showExclusions) {
            NavigationStack {
                FoodExclusionView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("setup.done")) { showExclusions = false }
                        }
                    }
            }
        }
        .navigationDestination(isPresented: $showOwnDish) { OwnDishEditor() }
        .navigationTitle(T("week.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if tab == 1 {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: shareText(plan)) { Image(systemName: "square.and.arrow.up") }
                        .accessibilityLabel(T("week.share"))
                }
            }
        }
    }

    // MARK: Mein Plan

    @ViewBuilder
    private func planDay(_ plan: WeekPlan) -> some View {
        let todayIndex = plan.dayIndex(of: .now)
        let index = min(max(selectedDay ?? todayIndex ?? 0, 0), plan.days.count - 1)
        let day = plan.days[index]
        let isToday = index == todayIndex
        daySelector(plan, selected: index, today: todayIndex)
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 16) {
                    // GP-0371 (D8): derselbe Teller wie auf „Heute“, hier mit den geplanten Gerichten.
                    if let plate = dayPlate(day), !typeSize.isAccessibilitySize {
                        Z2PlateRing(plate: plate, side: 104)
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(day.date.shown(.dateTime.weekday(.wide).day().month()))
                            .font(theme.font(.headline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        if planStore.plan?.isTrainingDay(day.date) ?? false {
                            Label(T("week.trainingDay"), systemImage: "figure.strengthtraining.traditional")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(theme.accent)
                        }
                        // Alltagssprache in ruhigem Grau statt „×0,9“ in Warnfarbe (Urteil Runde 1, Punkt 3).
                        Group {
                            // N3: verfehlt der Tag das Ziel um mehr als 10 %, steht das da statt „nah an deinem Ziel“.
                            if day.missesTarget {
                                Text(T("week.missesTarget", day.kcal.whole, day.target.whole))
                            } else if day.factor < 1 {
                                Text(T("week.factor.smaller", day.target.whole))
                            } else if day.factor > 1 {
                                Text(T("week.factor.bigger", day.target.whole))
                            } else {
                                Text(T("week.dayTarget", day.target.whole))
                            }
                        }
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
                // GP-0373: eine Wertzeile statt vier Kästen; die Gerichte darunter sind die Hauptsache.
                Text(PlanText.macroLine(kcal: day.kcal, protein: day.protein, carbs: day.carbs, fat: day.fat))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                // K15: Bleibt das Eiweiß deutlich unter dem eigenen Ziel, steht der Abstand da.
                if let goal = planStore.plan?.proteinTarget(on: day.date), let gap = day.proteinGap(target: goal) {
                    Text(T("gp409.week.protein", day.protein.whole, goal.whole, gap.whole))
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        missingSlotsCard
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(day.dishes) { dish in
                    dishRow(dish, day: day, dayIndex: index, isToday: isToday, plan: plan)
                    if dish.id != day.dishes.last?.id { Divider() }
                }
            }
        }
        HStack(spacing: 10) {
            Button {
                showSetup = true
            } label: {
                Label(T("setup.open"), systemImage: "slider.horizontal.3").frame(maxWidth: .infinity)
            }
            Button {
                withAnimation(.snappy) { regenerate() }
            } label: {
                Label(T("setup.other"), systemImage: "shuffle").frame(maxWidth: .infinity)
            }
            .accessibilityHint(T("setup.other.hint"))
        }
        .font(.subheadline.weight(.semibold))
        .buttonStyle(.bordered)
        .tint(Color.primary)
        Text(setupSummary).font(.footnote).foregroundStyle(Color.surfaceSecondary)
            .fixedSize(horizontal: false, vertical: true)
        Text(T("week.intro")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
            .fixedSize(horizontal: false, vertical: true)
        SourceNote(.calculated, source: T("week.source"))
    }

    /// Feste Kennungen der Bögen (Reihenfolge der Gerichte).
    private static let ringIDs: [UUID] = (0..<8).map { _ in UUID() }

    /// GP-0371 (D8): die geplanten Gerichte des Tags als Teller; ohne Tagesziel keiner. Den Sollbereich nur für heute: er
    /// gilt für das heutige Ziel, und nie im Schutzfall.
    private func dayPlate(_ day: WeekPlan.Day) -> Z2PlateDay? {
        let portions: [Z2PlateDay.Portion] = zip(Self.ringIDs, day.dishes).map { id, dish in
            Z2PlateDay.Portion(id: id, name: dish.id, kcal: dish.kcal * day.factor, protein: dish.protein * day.factor)
        }
        let showsRange: Bool = Z2TargetRange.isOn() && canLog && Calendar.app.isDateInToday(day.date)
        let range: Z2TargetRange.Range? = showsRange
            ? Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first), protection: false) : nil
        return Z2PlateDay.make(portions: portions, shownEaten: day.kcal, goal: day.target, low: range?.low, high: range?.high)
    }

    /// Kein passendes Gericht für einen Platz (G-39): Grund nennen statt still weglassen, dazu zwei Auswege.
    @ViewBuilder
    private var missingSlotsCard: some View {
        let missing: [PlanDish.Slot] = WeekPlan.missingSlots(appetite: planStore.plan?.appetite, setup: setup)
        if !missing.isEmpty {
            let slots: String = missing.map { PlanText.slotTitle($0) }.joined(separator: ", ")
            let saved: Set<FoodExclusion> = FoodExclusion.saved
            let reasons: String = FoodExclusion.allCases.filter { saved.contains($0) }.map(\.title).joined(separator: ", ")
            SurfaceOrCard(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("plan3.fix.noDish.title", slots), systemImage: "info.circle")
                        .font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("plan3.fix.noDish.reason", reasons))
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 10) {
                        Button {
                            showExclusions = true
                        } label: {
                            Label(T("plan3.fix.noDish.filter"), systemImage: "line.3.horizontal.decrease.circle")
                                .frame(maxWidth: .infinity)
                        }
                        Button {
                            showOwnDish = true
                        } label: {
                            Label(T("plan3.fix.noDish.own"), systemImage: "fork.knife")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                }
            }
        }
    }

    /// Kurz, was der Plan gerade beachtet, z. B. „Bis 15 Min. · Günstig · Ohne Laktose“.
    private var setupSummary: String {
        var parts: [String] = []
        let s = setup
        if let m = s.maxMinutes { parts.append(T("recipes.filter.minutes", m)) }
        if s.cheapOnly { parts.append(T("recipes.filter.cheap")) }
        parts.append(s.sameEveryDay ? T("setup.variety.same") : T("setup.variety.mixed"))
        parts += FoodExclusion.allCases.filter { FoodExclusion.saved.contains($0) }.map(\.title)
        return parts.joined(separator: " · ")
    }

    /// Sieben Tage Mo bis So nebeneinander: heute mit Rahmen und Punkt, gewählter Tag gefüllt.
    private func daySelector(_ plan: WeekPlan, selected: Int, today: Int?) -> some View {
        let startOfToday = Calendar.app.startOfDay(for: .now)
        return HStack(spacing: 6) {
            ForEach(Array(plan.days.enumerated()), id: \.offset) { index, day in
                let isSelected = index == selected
                let isToday = index == today
                let isPast = day.date < startOfToday
                Button {
                    withAnimation(.snappy) {
                        selectedDay = index
                        openDish = nil
                    }
                    Haptics.tick()
                } label: {
                    // Auswahl in der einen Akzentfarbe (Kobalt, GP-0370; vorher dunkel).
                    VStack(spacing: 3) {
                        Text(day.date.shown(.dateTime.weekday(.short)))
                            .font(.caption2.weight(.semibold))
                        Text(day.date.shown(.dateTime.day()))
                            .font(.callout.weight(.semibold).monospacedDigit())
                        Circle()
                            .fill(isToday ? (isSelected ? theme.onAccent : Color.primary) : Color.clear)
                            .frame(width: 5, height: 5)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(isSelected ? theme.onAccent : (isPast ? Color.surfaceSecondary : Color.primary))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.08)),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        if isToday && !isSelected {
                            RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.primary.opacity(0.35), lineWidth: 1.5)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(day.date.shown(.dateTime.weekday(.wide).day().month()) + (isToday ? ", " + T("week.today") : ""))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    /// Gericht mit Werten; Tipp zeigt Zutaten mit Mengen und den Weg zum Rezept; ein Tipper tauscht das Gericht.
    @ViewBuilder
    private func dishRow(_ dish: PlanDish, day: WeekPlan.Day, dayIndex: Int, isToday: Bool, plan: WeekPlan) -> some View {
        let key = "\(dayIndex)-\(dish.id)"
        let open = openDish == key
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 0) {
                Button {
                    withAnimation(.snappy) { openDish = open ? nil : key }
                } label: {
                    // GP-0370 (D6): ruhige Zeile mit Bildfeld, Name und einer Wertzeile; alles Weitere erst nach dem Antippen.
                    HStack(spacing: 12) {
                        Z2FoodImage(name: PlanText.dishName(dish.id))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(PlanText.slotTitle(dish.slot)).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            Z2WholeWords.text(PlanText.dishName(dish.id)).font(.body.weight(.semibold))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T("gp370.week.line", (dish.kcal * day.factor).whole, (dish.protein * day.factor).whole))
                                .font(.footnote.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("week.ingredients.hint"))
                // GP-0371 (D11): Tauschen und Rezept im „…“-Menü, darunter das Plus: 44 pt mehr Breite für den Namen.
                VStack(spacing: 0) {
                Menu {
                    Button {
                        swap(dish, dayIndex: dayIndex, plan: plan)
                    } label: {
                        Label(T("week.swap"), systemImage: "arrow.triangle.2.circlepath")
                    }
                    Button {
                        openRecipe = RecipeRoute(dish: dish, factor: day.factor, logsToday: isToday && canLog, forGoal: false)
                    } label: {
                        Label(T("recipe.show"), systemImage: "list.number")
                    }
                } label: {
                    Image(systemName: "ellipsis").font(.body.weight(.semibold))
                        .foregroundStyle(Color.surfaceSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("gp371.week.more", PlanText.dishName(dish.id)))
                if isToday && canLog {
                    Button {
                        dayAsk.log(PlanText.meal(dish, factor: day.factor), in: context) { _ in logged = dish.id }
                    } label: {
                        Image(systemName: logged == dish.id ? "checkmark.circle.fill" : "plus.circle.fill")
                            .font(.title2).foregroundStyle(SurfaceStyle.current.accentTint.color)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(T("week.log"))
                }
                }
            }
            if open {
                VStack(alignment: .leading, spacing: 4) {
                    Text(PlanText.macroLine(kcal: dish.kcal * day.factor, protein: dish.protein * day.factor,
                                            carbs: dish.carbs * day.factor, fat: dish.fat * day.factor))
                        .font(.footnote.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(RecipeText.infoLine(dish))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 4)
                    ForEach(dish.ingredients, id: \.id) { ing in
                        HStack {
                            Text(PlanText.ingredientName(ing.id)).font(.footnote)
                            Spacer()
                            Text(PlanText.amountText(ing.id, ing.grams * day.factor, exact: true))
                                .font(.footnote.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    Button {
                        openRecipe = RecipeRoute(dish: dish, factor: day.factor, logsToday: isToday && canLog, forGoal: false)
                    } label: {
                        Label(T("recipe.show"), systemImage: "list.number").font(.footnote.weight(.semibold))
                    }
                    .foregroundStyle(Color.primary)
                    .padding(.top, 4)
                }
                .padding(10)
                .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    // MARK: Einkauf

    @ViewBuilder
    private func shoppingList(_ plan: WeekPlan) -> some View {
        let checked = checkedSet(plan)
        Text(T("week.shopping.intro")).font(.system(.subheadline)).foregroundStyle(Color.surfaceSecondary)
        ForEach(plan.shoppingByArea, id: \.area) { group in
            let open = group.items.filter { !checked.contains($0.id) }
            if !open.isEmpty {
                Text(group.area.title).font(.footnote.weight(.semibold)).foregroundStyle(Color.surfaceSecondary)
                    .accessibilityAddTraits(.isHeader)
                shoppingCard(open, checked: checked, plan: plan)
            }
        }
        let done = plan.shopping.filter { checked.contains($0.id) }
        if !done.isEmpty {
            Text(T("week.shopping.done")).font(.footnote.weight(.semibold)).foregroundStyle(Color.surfaceSecondary)
                .accessibilityAddTraits(.isHeader)
            shoppingCard(done, checked: checked, plan: plan)
        }
        Text(T("week.shopping.footer")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
    }

    private func shoppingCard(_ items: [WeekPlan.ShoppingItem], checked: Set<String>, plan: WeekPlan) -> some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(spacing: 0) {
                ForEach(items) { item in
                    Button {
                        toggle(item.id, plan: plan)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: checked.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(checked.contains(item.id) ? theme.accent : .secondary)
                            Text(PlanText.ingredientName(item.id))
                                .strikethrough(checked.contains(item.id))
                                .foregroundStyle(checked.contains(item.id) ? .secondary : .primary)
                            Spacer()
                            Text(PlanText.amountText(item.id, item.grams)).font(.subheadline.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        }
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(checked.contains(item.id) ? .isSelected : [])
                    if item.id != items.last?.id { Divider() }
                }
            }
        }
    }

    // MARK: Hilfen

    /// Häkchen gelten nur für die laufende Woche.
    private func checkedSet(_ plan: WeekPlan) -> Set<String> {
        let parts = checkedRaw.split(separator: "|", maxSplits: 1).map(String.init)
        guard parts.count == 2, parts[0] == plan.key else { return [] }
        return Set(parts[1].split(separator: ",").map(String.init))
    }

    private func toggle(_ id: String, plan: WeekPlan) {
        var set = checkedSet(plan)
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
        checkedRaw = plan.key + "|" + set.sorted().joined(separator: ",")
        Haptics.tick()
    }

    private func shareText(_ plan: WeekPlan) -> String {
        var lines = [T("week.share.title")]
        for group in plan.shoppingByArea {
            lines.append("")
            lines.append(group.area.title)
            lines += group.items.map { "• \(PlanText.ingredientName($0.id)): \(PlanText.amountText($0.id, $0.grams))" }
        }
        return lines.joined(separator: "\n")
    }
}

/// „Plan anpassen“: Kochaufwand, Budget, Abwechslung und Zutaten, die nicht in den Plan sollen. Nur auf diesem iPhone gespeichert.
struct PlanSetupSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @AppStorage(PlanSetup.Keys.effort) private var effort = 0
    @AppStorage(PlanSetup.Keys.cheap) private var cheapOnly = false
    @AppStorage(PlanSetup.Keys.same) private var sameEveryDay = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("setup.effort"), selection: $effort) {
                        Text(T("setup.effort.quick")).tag(15)
                        Text(T("setup.effort.normal")).tag(30)
                        Text(T("setup.effort.any")).tag(0)
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text(T("setup.effort"))
                } footer: {
                    Text(T("setup.effort.footer"))
                }
                Section {
                    Picker(T("setup.budget"), selection: $cheapOnly) {
                        Text(T("setup.budget.cheap")).tag(true)
                        Text(T("setup.budget.any")).tag(false)
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text(T("setup.budget"))
                }
                Section {
                    Picker(T("setup.variety"), selection: $sameEveryDay) {
                        Text(T("setup.variety.mixed")).tag(false)
                        Text(T("setup.variety.same")).tag(true)
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text(T("setup.variety"))
                } footer: {
                    Text(T("setup.variety.footer"))
                }
                Section {
                    Text(T(Stage2Wording.key("setup.exclude.body"))).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                } header: {
                    Text(T("setup.exclude"))
                } footer: {
                    Text(T("setup.footer"))
                }
            }
            .tint(theme.accent)
            .navigationTitle(T("setup.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("setup.done")) { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }
}
