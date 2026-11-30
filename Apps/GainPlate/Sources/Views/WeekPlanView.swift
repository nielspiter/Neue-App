import SwiftUI
import SwiftData
import PhotoCore

/// Wochenplan und Einkaufsliste: sieben Tage mit festen Gerichten passend zum Tagesziel, Einkauf zum Abhaken und Teilen.
struct WeekPlanView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    /// `-weekTab 1` (nur Bildschirmfotos) öffnet gleich den Einkauf.
    @State private var tab = UserDefaults.standard.integer(forKey: "weekTab")
    @State private var logged: String?
    @AppStorage("gain.shopping.checked") private var checkedRaw = ""
    /// Getauschte Gerichte der laufenden Woche: „Wochen-Kennung|2-1=bolognese;…“ (nur auf dem iPhone).
    @AppStorage("gain.week.swaps") private var swapsRaw = ""
    @State private var openDish: String?

    private var basePlan: WeekPlan {
        WeekPlan.make(kcalTarget: planStore.plan?.kcalTarget ?? 2500, appetite: planStore.plan?.appetite)
    }

    private var swaps: [String: String] {
        let parts = swapsRaw.split(separator: "|", maxSplits: 1).map(String.init)
        guard parts.count == 2, parts[0] == basePlan.key else { return [:] }
        return Dictionary(parts[1].split(separator: ";").compactMap { pair -> (String, String)? in
            let kv = pair.split(separator: "=").map(String.init)
            return kv.count == 2 ? (kv[0], kv[1]) : nil
        }, uniquingKeysWith: { $1 })
    }

    private var plan: WeekPlan {
        WeekPlan.make(kcalTarget: planStore.plan?.kcalTarget ?? 2500, appetite: planStore.plan?.appetite, swaps: swaps,
                      targetOn: planStore.plan.map { p in { (date: Date) -> Double in p.kcalTarget(on: date) } })
    }

    private func swap(_ dish: PlanDish, dayIndex: Int, plan: WeekPlan) {
        guard let next = WeekPlan.alternative(to: dish.id, slot: dish.slot, appetite: planStore.plan?.appetite) else { return }
        var s = swaps
        s[WeekPlan.swapKey(day: dayIndex, slot: dish.slot)] = next.id
        swapsRaw = plan.key + "|" + s.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: ";")
        Haptics.tick()
    }

    var body: some View {
        let plan = plan
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker("", selection: $tab) {
                    Text(T("week.tab.plan")).tag(0)
                    Text(T("week.tab.shopping")).tag(1)
                }
                .pickerStyle(.segmented)
                if tab == 0 { planList(plan) } else { shoppingList(plan) }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .onAppear {
            if ScreenshotSupport.opensFirstDish,
               let i = plan.days.firstIndex(where: { Calendar.current.isDateInToday($0.date) }),
               let first = plan.days[i].dishes.first {
                openDish = "\(i)-\(first.id)"
            }
        }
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

    // MARK: Plan

    @ViewBuilder
    private func planList(_ plan: WeekPlan) -> some View {
        Text(T("week.intro")).font(.system(.subheadline)).foregroundStyle(.secondary)
        // Vergangene Tage der Woche ausblenden; der Einkauf zählt weiter die ganze Woche.
        ForEach(Array(plan.days.enumerated()).filter { $0.element.date >= Calendar.current.startOfDay(for: .now) }, id: \.element.date) { index, day in
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(day.date.formatted(.dateTime.weekday(.wide).day().month()))
                            .font(theme.font(.headline, weight: .semibold))
                        Spacer()
                        Text(T("week.dayTotal", day.kcal.whole, day.protein.whole))
                            .font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                    }
                    // Alltagssprache in ruhigem Grau statt „×0,9“ in Warnfarbe (Urteil Runde 1, Punkt 3).
                    if day.factor < 1 {
                        Text(T("week.factor.smaller", day.target.whole)).font(.caption).foregroundStyle(.secondary)
                    } else if day.factor > 1 {
                        Text(T("week.factor.bigger", day.target.whole)).font(.caption).foregroundStyle(.secondary)
                    }
                    ForEach(day.dishes) { dish in
                        dishRow(dish, day: day, dayIndex: index, plan: plan)
                        if dish.id != day.dishes.last?.id { Divider() }
                    }
                }
            }
        }
        SourceNote(.calculated, source: T("week.source"))
    }

    /// Gericht mit Werten; Tipp zeigt Zutaten mit Mengen; ein Tipper tauscht das Gericht.
    @ViewBuilder
    private func dishRow(_ dish: PlanDish, day: WeekPlan.Day, dayIndex: Int, plan: WeekPlan) -> some View {
        let key = "\(dayIndex)-\(dish.id)"
        let open = openDish == key
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 10) {
                Button {
                    withAnimation(.snappy) { openDish = open ? nil : key }
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(slotTitle(dish.slot)).font(.caption).foregroundStyle(.secondary)
                        Text(dishName(dish.id)).font(.subheadline.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("week.dishValues", (dish.kcal * day.factor).whole, (dish.protein * day.factor).whole))
                            .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        Text(([T("week.minutes", dish.minutes)] + dish.tags.map(\.title)).joined(separator: " · "))
                            .font(.caption).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("week.ingredients.hint"))
                Button {
                    swap(dish, dayIndex: dayIndex, plan: plan)
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath").font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                }
                .foregroundStyle(.secondary)
                .accessibilityLabel(T("week.swap"))
                if Calendar.current.isDateInToday(day.date) {
                    Button {
                        log(dish, factor: day.factor)
                    } label: {
                        Image(systemName: logged == dish.id ? "checkmark.circle.fill" : "plus.circle.fill")
                            .font(.title3).foregroundStyle(theme.accent)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(T("week.log"))
                }
            }
            if open {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(dish.ingredients, id: \.id) { ing in
                        HStack {
                            Text(ingredientName(ing.id)).font(.footnote)
                            Spacer()
                            Text(amountText(ing.id, ing.grams * day.factor, exact: true)).font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                        }
                    }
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
        Text(T("week.shopping.intro")).font(.system(.subheadline)).foregroundStyle(.secondary)
        ForEach(plan.shoppingByArea, id: \.area) { group in
            let open = group.items.filter { !checked.contains($0.id) }
            if !open.isEmpty {
                Text(group.area.title).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                    .accessibilityAddTraits(.isHeader)
                shoppingCard(open, checked: checked, plan: plan)
            }
        }
        let done = plan.shopping.filter { checked.contains($0.id) }
        if !done.isEmpty {
            Text(T("week.shopping.done")).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            shoppingCard(done, checked: checked, plan: plan)
        }
        Text(T("week.shopping.footer")).font(.caption).foregroundStyle(.secondary)
    }

    private func shoppingCard(_ items: [WeekPlan.ShoppingItem], checked: Set<String>, plan: WeekPlan) -> some View {
        Card {
            VStack(spacing: 0) {
                ForEach(items) { item in
                    Button {
                        toggle(item.id, plan: plan)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: checked.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(checked.contains(item.id) ? theme.accent : .secondary)
                            Text(ingredientName(item.id))
                                .strikethrough(checked.contains(item.id))
                                .foregroundStyle(checked.contains(item.id) ? .secondary : .primary)
                            Spacer()
                            Text(amountText(item.id, item.grams)).font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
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

    private func slotTitle(_ slot: PlanDish.Slot) -> String {
        switch slot {
        case .breakfast: return T("slot.breakfast")
        case .lunch: return T("slot.lunch")
        case .dinner: return T("slot.dinner")
        case .snack: return T("week.slot.snack")
        }
    }

    /// Einkaufsübliche Einheiten: Milch in Litern, Eier in Stück (55 g), sonst g/kg.
    private func amountText(_ id: String, _ grams: Double, exact: Bool = false) -> String {
        switch id {
        case "milk": return exact ? "\(((grams / 10).rounded() * 10).whole) ml" : "\((grams / 1000).formatted(.number.precision(.fractionLength(0...1)))) l"
        case "eggs": return T("week.eggs", max(Int((grams / 55).rounded(exact ? .toNearestOrAwayFromZero : .up)), 1))
        default: return exact ? "\(((grams / 5).rounded() * 5).whole) g" : amountText(grams)
        }
    }

    private func amountText(_ grams: Double) -> String {
        grams >= 1000
            ? "\((grams / 1000).formatted(.number.precision(.fractionLength(0...2)))) kg"
            : "\(grams.whole) g"
    }

    private func dishName(_ id: String) -> String {
        switch id {
        case "oatbowl": return T("dish.oatbowl")
        case "eggtoast": return T("dish.eggtoast")
        case "skyrbowl": return T("dish.skyrbowl")
        case "chickenrice": return T("dish.chickenrice")
        case "bolognese": return T("dish.bolognese")
        case "beanwrap": return T("dish.beanwrap")
        case "salmonpotato": return T("dish.salmonpotato")
        case "chickenpasta": return T("dish.chickenpasta")
        case "potatoeggpan": return T("dish.potatoeggpan")
        case "shake": return T("dish.shake")
        case "yoghurtnuts": return T("dish.yoghurtnuts")
        case "cheesebread": return T("dish.cheesebread")
        case "semolinapudding": return T("dish.semolinapudding")
        case "pancakes": return T("dish.pancakes")
        case "quarkbowl": return T("dish.quarkbowl")
        case "avocadotoast": return T("dish.avocadotoast")
        case "lentilstew": return T("dish.lentilstew")
        case "cheesespaetzle": return T("dish.cheesespaetzle")
        case "chiliconcarne": return T("dish.chiliconcarne")
        case "tunapasta": return T("dish.tunapasta")
        case "fishmash": return T("dish.fishmash")
        case "spinachpotato": return T("dish.spinachpotato")
        case "chickpeacurry": return T("dish.chickpeacurry")
        case "creamchicken": return T("dish.creamchicken")
        case "ricepudding": return T("dish.ricepudding")
        case "cocoashake": return T("dish.cocoashake")
        case "smoothie": return T("dish.smoothie")
        case "tunabread": return T("dish.tunabread")
        default: return id
        }
    }

    private func ingredientName(_ id: String) -> String {
        switch id {
        case "oats": return T("ing.oats")
        case "milk": return T("ing.milk")
        case "banana": return T("ing.banana")
        case "peanutbutter": return T("ing.peanutbutter")
        case "eggs": return T("ing.eggs")
        case "bread": return T("ing.bread")
        case "cheese": return T("ing.cheese")
        case "oil": return T("ing.oil")
        case "skyr": return T("ing.skyr")
        case "berries": return T("ing.berries")
        case "honey": return T("ing.honey")
        case "nuts": return T("ing.nuts")
        case "chicken": return T("ing.chicken")
        case "rice": return T("ing.rice")
        case "broccoli": return T("ing.broccoli")
        case "pasta": return T("ing.pasta")
        case "beef": return T("ing.beef")
        case "tomatosauce": return T("ing.tomatosauce")
        case "wraps": return T("ing.wraps")
        case "beans": return T("ing.beans")
        case "salmon": return T("ing.salmon")
        case "potatoes": return T("ing.potatoes")
        case "yoghurt": return T("ing.yoghurt")
        case "semolina": return T("ing.semolina")
        case "butter": return T("ing.butter")
        case "flour": return T("ing.flour")
        case "quark": return T("ing.quark")
        case "avocado": return T("ing.avocado")
        case "lentils": return T("ing.lentils")
        case "carrots": return T("ing.carrots")
        case "spaetzle": return T("ing.spaetzle")
        case "tuna": return T("ing.tuna")
        case "fishfingers": return T("ing.fishfingers")
        case "spinach": return T("ing.spinach")
        case "cream": return T("ing.cream")
        case "chickpeas": return T("ing.chickpeas")
        case "coconutmilk": return T("ing.coconutmilk")
        case "puddingrice": return T("ing.puddingrice")
        case "cocoa": return T("ing.cocoa")
        case "creamcheese": return T("ing.creamcheese")
        default: return id
        }
    }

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
            lines += group.items.map { "• \(ingredientName($0.id)): \(amountText($0.id, $0.grams))" }
        }
        return lines.joined(separator: "\n")
    }

    private func log(_ dish: PlanDish, factor: Double) {
        context.insert(Meal(name: dishName(dish.id), kcal: (dish.kcal * factor).rounded(), protein: (dish.protein * factor).rounded(), origin: .list))
        try? context.save()
        Haptics.success()
        logged = dish.id
    }
}
