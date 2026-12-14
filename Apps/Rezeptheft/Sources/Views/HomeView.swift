import SwiftUI
import SwiftData
import PhotoCore

/// Start (Entwurf Start-A1): Datum und Gruß, heute geplant, zuletzt gespeichert, Einkauf und Woche, Gratis-Importe.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @Query private var staples: [PantryStaple]
    @Query private var checks: [ShoppingCheck]
    @Query private var extras: [ShoppingExtra]
    @State private var cooking: CookTarget?

    struct CookTarget: Identifiable {
        let id = UUID()
        let recipe: SavedRecipe
        let servings: Int
    }

    private var calendar: Calendar { .current }
    private var weekStart: Date { Week.start(of: .now) }
    private var byID: [UUID: SavedRecipe] {
        Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }

    private var weekEntries: [PlanEntry] {
        let days = Set(Week.days(from: weekStart).map { calendar.startOfDay(for: $0) })
        return entries.filter { days.contains(calendar.startOfDay(for: $0.day)) }
    }

    /// Heute geplantes Rezept (Abend zuerst, sonst die nächste Mahlzeit).
    private var today: (PlanEntry, SavedRecipe)? {
        let todays = entries.filter { calendar.isDateInToday($0.day) }
        let order: [Meal] = [.dinner, .lunch, .breakfast, .snack]
        for meal in order {
            if let e = todays.first(where: { $0.mealKind == meal }), let id = e.recipeID, let r = byID[id] { return (e, r) }
        }
        return nil
    }

    private var openShoppingCount: Int {
        let lines = ShoppingBuilder.lines(entries: weekEntries, recipes: recipes, staples: Set(staples.map(\.key)))
        let checked = Set(checks.filter { calendar.isDate($0.weekStart, inSameDayAs: weekStart) }.map(\.key))
        return lines.filter { !checked.contains($0.id) }.count + extras.filter { !$0.checked }.count
    }

    private var plannedRecipeCount: Int {
        Set(weekEntries.compactMap(\.recipeID)).count
    }

    private var firstFreeDay: Date? {
        let todayStart = calendar.startOfDay(for: .now)
        let busy = Set(weekEntries.map { calendar.startOfDay(for: $0.day) })
        return Week.days(from: weekStart).first { $0 >= todayStart && !busy.contains(calendar.startOfDay(for: $0)) }
    }

    private var greeting: String {
        let hour = calendar.component(.hour, from: .now)
        if hour < 11 { return T("home.greeting.morning") }
        if hour < 17 { return T("home.greeting.day") }
        return T("home.greeting.evening")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if recipes.isEmpty {
                        emptyCard
                    } else {
                        todayCard
                        recentSection
                    }
                    tiles
                    if !core.purchases.hasAccess { importDots }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .paperBackground()
            .navigationTitle(T("tab.home"))
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $cooking) { target in
                CookModeView(recipe: target.recipe, servings: target.servings)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Kicker(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale)))
                Text(greeting)
                    .font(.heft(.largeTitle))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 8)
            NavigationLink {
                ProfileView()
            } label: {
                Image(systemName: "person")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44)
                    .background(Palette.card, in: Circle())
                    .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("profile.title"))
        }
        .padding(.top, 8)
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Kicker(T("home.empty.kicker"), color: Palette.tomato)
            Text(T("home.empty.title"))
                .font(.heft(.title2))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("home.empty.text"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                nav.showAdd = true
            } label: {
                Label(T("home.empty.button"), systemImage: "plus")
            }
            .buttonStyle(FilledButtonStyle())
        }
        .heftCard(padding: 20, radius: 20)
    }

    @ViewBuilder
    private var todayCard: some View {
        if let pair = today {
            let entry = pair.0
            let recipe = pair.1
            HStack(alignment: .top, spacing: 14) {
                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    RecipeImage(data: recipe.imageData, title: recipe.title, cornerRadius: 12)
                        .frame(width: 110, height: 110)
                }
                .buttonStyle(.plain)
                VStack(alignment: .leading, spacing: 6) {
                    Kicker(T("home.today"), color: Palette.tomato)
                    Text(recipe.title)
                        .font(.heft(.title3))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(3)
                    HStack(spacing: 6) {
                        Text(entry.mealKind.title)
                        if let m = recipe.minutes {
                            Text("·")
                            Label(T("common.minutes", m), systemImage: "clock")
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    Button {
                        Haptics.tap()
                        cooking = CookTarget(recipe: recipe, servings: entry.servings)
                    } label: {
                        Label(T("detail.cook"), systemImage: "frying.pan")
                    }
                    .buttonStyle(FilledButtonStyle())
                    .padding(.top, 4)
                }
            }
            .heftCard(padding: 14, radius: 20)
        } else {
            Button {
                nav.tab = .plan
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.title2)
                        .foregroundStyle(Palette.tomato)
                    VStack(alignment: .leading, spacing: 3) {
                        Kicker(T("home.today"), color: Palette.tomato)
                        Text(T("home.today.none"))
                            .font(.heft(.headline, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
                }
                .heftCard(padding: 16, radius: 20)
            }
            .buttonStyle(.plain)
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(T("home.recent")) {
                Button(T("home.all")) { nav.tab = .cookbooks }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.tomato)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(Array(recipes.prefix(8))) { recipe in
                        NavigationLink {
                            RecipeDetailView(recipe: recipe)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                RecipeImage(data: recipe.imageData, title: recipe.title, cornerRadius: 12)
                                    .frame(width: 150, height: 112)
                                Text(recipe.title)
                                    .font(.heft(.headline, weight: .semibold))
                                    .foregroundStyle(Palette.ink)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Text(recipe.originLabel)
                                    .font(.footnote)
                                    .foregroundStyle(Palette.muted)
                                    .lineLimit(1)
                            }
                            .frame(width: 150, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 1)
            }
        }
    }

    private var tiles: some View {
        HStack(alignment: .top, spacing: 12) {
            Button { nav.tab = .shopping } label: {
                tile(title: T("tab.shopping"), symbol: "basket", number: openShoppingCount, unit: T("home.tile.open"),
                     detail: plannedRecipeCount > 0 ? T("home.tile.shopping.detail", plannedRecipeCount) : T("home.tile.shopping.empty"))
            }
            .buttonStyle(.plain)
            Button { nav.tab = .plan } label: {
                tile(title: T("home.tile.week"), symbol: "calendar", number: weekEntries.count, unit: T("home.tile.planned"),
                     detail: firstFreeDay.map { T("home.tile.free", $0.formatted(.dateTime.weekday(.wide).locale(AppLanguage.locale))) }
                        ?? T("home.tile.full"))
            }
            .buttonStyle(.plain)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func tile(title: String, symbol: String, number: Int, unit: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title).font(.headline).foregroundStyle(Palette.ink)
                Spacer()
                Image(systemName: symbol).foregroundStyle(Palette.muted)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(number)")
                    .font(.system(size: 34, weight: .bold, design: .serif))
                    .foregroundStyle(Palette.ink)
                Text(unit).font(.headline).foregroundStyle(Palette.ink)
            }
            Text(detail)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .heftCard(padding: 14, radius: 18)
        .accessibilityElement(children: .combine)
    }

    private var importDots: some View {
        let free = ImportAllowance.freePerWeek
        let used = min(free, ImportAllowance.used())
        return HStack(spacing: 6) {
            ForEach(0..<free, id: \.self) { i in
                Circle()
                    .fill(i < used ? Palette.basil : Color.clear)
                    .overlay(Circle().strokeBorder(Palette.basil, lineWidth: 1.2))
                    .frame(width: 10, height: 10)
            }
            Text(T("home.imports", free - used, free))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .padding(.leading, 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("home.imports", free - used, free))
    }
}
