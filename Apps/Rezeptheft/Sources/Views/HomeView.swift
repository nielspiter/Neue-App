import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Start (Safranfaden, Platz 1): Kopf „Diese Woche“, feiner Wochenstreifen, Heute-Karte mit großer Minutenzahl,
/// Einkaufskarte (zusammengezählt), danach „Zuletzt gespeichert“ als schlichte Liste ohne Karte.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @Query private var staples: [PantryStaple]
    @Query private var checks: [ShoppingCheck]
    @Query private var extras: [ShoppingExtra]
    @Query private var listedRecipes: [ShoppingRecipe]
    @State private var cooking: CookTarget?
    @Environment(\.scenePhase) private var scenePhase
    /// Link in der Zwischenablage (nur nachgesehen, nicht gelesen: keine Einfüge-Abfrage von iOS).
    @State private var clipboardHasLink = false
    /// Stand der Zwischenablage, dessen Link schon angeboten und genutzt oder weggeklickt wurde.
    @AppStorage("home.clipboard.handled") private var handledClipboard = -1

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

    /// Offene, zusammengezählte Zeilen der Einkaufsliste dieser Woche.
    private var openLines: [ShoppingLine] {
        let lines = ShoppingBuilder.lines(entries: weekEntries, recipes: recipes, staples: Set(staples.map(\.key)),
                                          extras: ShoppingBuilder.extras(listedRecipes, weekStart: weekStart))
        let checked = Set(checks.filter { calendar.isDate($0.weekStart, inSameDayAs: weekStart) }.map(\.key))
        return lines.filter { !checked.contains($0.id) }
    }

    private var openShoppingCount: Int {
        openLines.count + extras.filter { !$0.checked }.count
    }

    private var dateLine: String {
        let date = Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))
        return T("home.dateline", date, WeekLabel.isoWeek(of: .now))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    weekRail
                    if clipboardHasLink { clipboardCard }
                    if recipes.isEmpty {
                        emptyCard
                    } else {
                        todayCard
                        shoppingCard
                        recentSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .screenBg()
            .navigationTitle(T("tab.home"))
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $cooking) { target in
                CookModeView(recipe: target.recipe, servings: target.servings)
            }
            .onAppear(perform: checkClipboard)
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { checkClipboard() }
            }
            .onChange(of: nav.showAdd) { _, open in
                if !open { checkClipboard() }
            }
        }
    }

    // MARK: Link in der Zwischenablage

    private func checkClipboard() {
        let board = UIPasteboard.general
        clipboardHasLink = board.hasURLs && board.changeCount != handledClipboard
    }

    /// „Link gefunden – Rezept einlesen“: ein Tipp öffnet das Plus-Blatt, das den Link liest und das Rezept holt.
    private var clipboardCard: some View {
        HStack(alignment: .center, spacing: 10) {
            Button {
                Haptics.tap()
                handledClipboard = UIPasteboard.general.changeCount
                clipboardHasLink = false
                nav.pasteLinkOnOpen = true
                nav.showAdd = true
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Pill(T("add.link.found"), symbol: "link")
                        Text(T("home.clip.title"))
                            .font(Typo.rowTitle())
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.sub)
                }
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("add.link.found") + ", " + T("home.clip.title"))
            .accessibilityAddTraits(.isButton)
            RoundIconButton(symbol: "xmark", label: T("home.clip.hide"), size: 36) {
                Haptics.tick()
                handledClipboard = UIPasteboard.general.changeCount
                clipboardHasLink = false
            }
        }
        .panel(padding: 16)
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(dateLine)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                Text(T("home.week.title"))
                    .titleStyle()
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 8)
            // Suche über alle Rezepte (Titel und Zutaten).
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                RoundIcon(symbol: "magnifyingglass")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.search"))
            // Einstellungen (bisheriges Profil).
            NavigationLink {
                ProfileView()
            } label: {
                RoundIcon(symbol: "gearshape")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.settings"))
        }
        .padding(.top, 8)
        .padding(.horizontal, 4)
    }

    // MARK: Wochenstreifen

    private var weekRail: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Week.days(from: weekStart), id: \.self) { day in
                dayColumn(day)
            }
        }
        .panel(padding: 10)
    }

    private func dayColumn(_ day: Date) -> some View {
        let isToday = calendar.isDateInToday(day)
        let planned = weekEntries.filter { calendar.isDate($0.day, inSameDayAs: day) }
        let weekday = day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale))
            .replacingOccurrences(of: ".", with: "")
        let titles = planned.map { entry in
            entry.recipeID.flatMap { byID[$0]?.title } ?? entry.text
        }
        let a11y = [
            day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale)),
            isToday ? T("home.day.today") : "",
            titles.isEmpty ? T("home.day.free") : titles.joined(separator: ", ")
        ].filter { !$0.isEmpty }.joined(separator: ", ")

        return Button {
            Haptics.tick()
            nav.weekStart = weekStart
            nav.tab = .plan
        } label: {
            VStack(spacing: 6) {
                Text(weekday)
                    .font(isToday ? Typo.label().weight(.semibold) : Typo.small())
                    .foregroundStyle(isToday ? Palette.ink : Palette.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(day.formatted(.dateTime.day().locale(AppLanguage.locale)))
                    .font(.system(.title3, design: .default, weight: isToday ? .semibold : .regular).monospacedDigit())
                    .foregroundStyle(isToday ? Palette.onAccent : Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(isToday ? Palette.accent : Color.clear))
                HStack(spacing: 3) {
                    if planned.isEmpty {
                        Circle()
                            .strokeBorder(Palette.line2, lineWidth: 1)
                            .frame(width: 5, height: 5)
                    } else {
                        ForEach(0..<min(planned.count, 3), id: \.self) { _ in
                            Circle().fill(Palette.accent).frame(width: 5, height: 5)
                        }
                    }
                }
                .frame(height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: 84)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11y)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Leer

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("home.empty.kicker"))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
            Text(T("home.empty.title"))
                .titleStyle(Typo.dishTitle())
            Text(T("home.empty.text"))
                .font(Typo.body())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                nav.showAdd = true
            } label: {
                Label(T("home.empty.button"), systemImage: "plus")
            }
            .buttonStyle(FilledButtonStyle())
            .padding(.top, 4)
        }
        .panel(padding: 20)
    }

    // MARK: Heute

    @ViewBuilder
    private var todayCard: some View {
        if let pair = today {
            let entry = pair.0
            let recipe = pair.1
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("home.today.stamp", entry.mealKind.title))
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                        Text(recipe.title)
                            .titleStyle(Typo.dishTitle())
                        Text(metaLine(recipe: recipe, servings: entry.servings))
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .lineLimit(2)
                    }
                    Spacer(minLength: 4)
                    if let m = recipe.minutes {
                        VStack(alignment: .trailing, spacing: 0) {
                            BigNumber("\(m)", size: 48)
                            Text(T("home.minutes.unit"))
                                .font(Typo.small())
                                .foregroundStyle(Palette.sub)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(T("common.minutes", m))
                    }
                }
                HStack(spacing: 10) {
                    Button {
                        Haptics.tap()
                        cooking = CookTarget(recipe: recipe, servings: entry.servings)
                    } label: {
                        Text(T("home.cookNow"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .buttonStyle(FilledButtonStyle())
                    .layoutPriority(1)
                    NavigationLink {
                        RecipeDetailView(recipe: recipe)
                    } label: {
                        Text(T("home.recipe"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .buttonStyle(SoftButtonStyle())
                }
            }
            .panel(padding: 20)
        } else {
            Button {
                nav.tab = .plan
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("home.today"))
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                        Text(T("home.today.none"))
                            .font(Typo.rowTitle())
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.sub)
                }
                .panel(padding: 20)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func metaLine(recipe: SavedRecipe, servings: Int) -> String {
        [T("common.servings", servings), recipe.originLabel].joined(separator: " · ")
    }

    // MARK: Einkaufskarte

    private var shoppingCard: some View {
        let lines = Array(openLines.prefix(2))
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("home.shop.title"))
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("home.shop.open", openShoppingCount))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                Spacer(minLength: 4)
                Button {
                    Haptics.tick()
                    nav.tab = .shopping
                } label: {
                    HStack(spacing: 4) {
                        Text(T("home.shop.go"))
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                    }
                    .font(Typo.bodyBold())
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if lines.isEmpty {
                Hairline()
                Text(T("home.tile.shopping.empty"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
            }
            ForEach(lines) { line in
                Hairline()
                HStack(alignment: .center, spacing: 12) {
                    Text(amountText(line))
                        .font(Typo.quantity())
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: 72, alignment: .leading)
                    Text(line.name)
                        .font(Typo.body())
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if line.recipes.count > 1 {
                        Pill(T("shop.fromRecipes", line.recipes.count))
                    }
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, -4)
        .panel(padding: 20)
    }

    private func amountText(_ line: ShoppingLine) -> String {
        guard let q = line.quantity else { return "" }
        let parts: [String?] = [Quantity.format(q), line.unit?.label]
        return parts.compactMap { $0 }.joined(separator: " ")
    }

    // MARK: Zuletzt gespeichert

    /// Zuletzt gespeichert: schlichte Liste ohne Karte (ohne Importzähler: der steht nur im Plus-Blatt).
    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("home.recent"))
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 4)
                Button {
                    nav.tab = .cookbooks
                } label: {
                    Text(T("home.all"))
                        .font(Typo.bodyBold())
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 8)
            ForEach(Array(recipes.prefix(3))) { recipe in
                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    HStack(spacing: 10) {
                        RecipeRow(recipe: recipe)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.sub)
                    }
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 4)
    }
}
