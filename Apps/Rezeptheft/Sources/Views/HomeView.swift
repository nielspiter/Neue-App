import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Start (Bonschiene, Platz 1): Kopf „Diese Woche“, Wochenschiene mit sieben Tageszetteln, Heute-Bon,
/// Einkaufsbon (zusammengezählt), zuletzt gespeichert mit Quellen-Stempel.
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
        let date = Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.defaultDigits).locale(AppLanguage.locale))
        return T("home.dateline", date, WeekLabel.isoWeek(of: .now))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    weekRail
                        .padding(.bottom, 4)
                    if clipboardHasLink { clipboardBon }
                    if recipes.isEmpty {
                        emptyBon
                    } else {
                        todayBon
                        shoppingBon
                        recentSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .steelBackground()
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
    private var clipboardBon: some View {
        HStack(alignment: .center, spacing: 10) {
            Button {
                Haptics.tap()
                handledClipboard = UIPasteboard.general.changeCount
                clipboardHasLink = false
                nav.pasteLinkOnOpen = true
                nav.showAdd = true
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    SquareIcon(symbol: "link", size: 44)
                    VStack(alignment: .leading, spacing: 5) {
                        Stamp(T("add.link.found"))
                        Text(T("home.clip.title"))
                            .font(Typo.rowTitle(18))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Palette.ink)
                }
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("add.link.found") + ", " + T("home.clip.title"))
            .accessibilityAddTraits(.isButton)
            SquareIconButton(symbol: "xmark", label: T("home.clip.hide"), size: 44) {
                Haptics.tick()
                handledClipboard = UIPasteboard.general.changeCount
                clipboardHasLink = false
            }
        }
        .bon(padding: 14, torn: true)
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Kicker(dateLine, color: Palette.mute)
                Text(T("home.week.title"))
                    .font(Typo.screenTitle())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 8)
            // Suche über alle Rezepte (Titel und Zutaten).
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                SquareIcon(symbol: "magnifyingglass")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.search"))
            // Einstellungen (bisheriges Profil): Zahnrad ohne Rahmen.
            NavigationLink {
                ProfileView()
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(width: Bon.square, height: Bon.square)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.settings"))
        }
        .padding(.top, 8)
    }

    // MARK: Wochenschiene

    private var weekRail: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Palette.rail)
                .frame(height: Bon.rail)
                .accessibilityHidden(true)
            HStack(alignment: .top, spacing: 5) {
                ForEach(Week.days(from: weekStart), id: \.self) { day in
                    dayTicket(day)
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private func dayTicket(_ day: Date) -> some View {
        let isToday = calendar.isDateInToday(day)
        let planned = weekEntries
            .filter { calendar.isDate($0.day, inSameDayAs: day) }
            .sorted { (Meal.allCases.firstIndex(of: $0.mealKind) ?? 0) < (Meal.allCases.firstIndex(of: $1.mealKind) ?? 0) }
        let fg = isToday ? Palette.onAccent : Palette.ink
        let weekday = day.formatted(.dateTime.weekday(.short).locale(AppLanguage.locale))
            .replacingOccurrences(of: ".", with: "")
            .uppercased(with: AppLanguage.locale)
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
            VStack(spacing: 3) {
                Text(weekday)
                    .font(Typo.label(14))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(day.formatted(.dateTime.day().locale(AppLanguage.locale)))
                    .font(Typo.bodyBold(15))
                    .lineLimit(1)
                Spacer(minLength: 2)
                if let first = planned.first {
                    let title = first.recipeID.flatMap { byID[$0]?.title } ?? first.text
                    ZStack {
                        Rectangle().fill(Palette.food[RecipeImage.index(for: title, count: Palette.food.count)])
                        DotGrid().fill(Color.black.opacity(0.2))
                        Text(String(first.mealKind.title.prefix(1)).uppercased(with: AppLanguage.locale))
                            .font(Typo.label(12))
                            .foregroundStyle(Color.black)
                    }
                    .frame(width: 24, height: 24)
                    .overlay(Rectangle().strokeBorder(isToday ? Palette.onAccent : Color.clear, lineWidth: 1))
                } else {
                    Text(T("home.day.free"))
                        .font(Typo.bodyBold(14))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                if isToday {
                    Text(T("home.day.today"))
                        .font(Typo.bodyBold(13))
                        .underline()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .foregroundStyle(fg)
            .padding(.vertical, 6)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(isToday ? Palette.accent : (planned.isEmpty ? Color.clear : Palette.card))
            .overlay {
                if isToday {
                    Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border)
                } else if planned.isEmpty {
                    Rectangle().strokeBorder(Palette.ink, style: StrokeStyle(lineWidth: Bon.stamp, dash: Bon.dash))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11y)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Leer

    private var emptyBon: some View {
        VStack(alignment: .leading, spacing: 12) {
            Stamp(T("home.empty.kicker"))
            Text(T("home.empty.title"))
                .font(Typo.dishTitle(24))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("home.empty.text"))
                .font(Typo.body())
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                nav.showAdd = true
            } label: {
                Label(T("home.empty.button"), systemImage: "plus")
            }
            .buttonStyle(FilledButtonStyle())
        }
        .bon(padding: 16, torn: true)
    }

    // MARK: Heute

    @ViewBuilder
    private var todayBon: some View {
        if let pair = today {
            let entry = pair.0
            let recipe = pair.1
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 8) {
                    Stamp(T("home.today.stamp", entry.mealKind.title))
                    Spacer(minLength: 4)
                    Text(metaLine(recipe: recipe, servings: entry.servings))
                        .font(Typo.note())
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(recipe.title)
                    .font(Typo.dishTitle())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    Button {
                        Haptics.tap()
                        cooking = CookTarget(recipe: recipe, servings: entry.servings)
                    } label: {
                        HStack(spacing: 8) {
                            Text(T("detail.cook"))
                            Image(systemName: "chevron.right").font(.system(size: 15, weight: .bold))
                        }
                    }
                    .buttonStyle(FilledButtonStyle())
                    .layoutPriority(1)
                    NavigationLink {
                        RecipeDetailView(recipe: recipe)
                    } label: {
                        Text(T("home.recipe"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OutlineButtonStyle())
                    .frame(width: 120)
                }
            }
            .bon(padding: 16, torn: true)
        } else {
            Button {
                nav.tab = .plan
            } label: {
                VStack(alignment: .leading, spacing: 10) {
                    Stamp(T("home.today"))
                    HStack(spacing: 12) {
                        Text(T("home.today.none"))
                            .font(Typo.rowTitle())
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Palette.ink)
                    }
                }
                .bon(padding: 16, torn: true)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func metaLine(recipe: SavedRecipe, servings: Int) -> String {
        var parts: [String] = []
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        parts.append(T("common.servings", servings))
        return parts.joined(separator: " · ")
    }

    // MARK: Einkaufsbon

    private var shoppingBon: some View {
        let lines = Array(openLines.prefix(2))
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                Text(T("home.shop.head", openShoppingCount))
                    .font(Typo.section(18))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 4)
                Button {
                    Haptics.tick()
                    nav.tab = .shopping
                } label: {
                    Text(T("home.shop.go"))
                        .font(Typo.button(17))
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 4)
            if lines.isEmpty {
                DashedRule()
                Text(T("home.tile.shopping.empty"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            ForEach(lines) { line in
                DashedRule()
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(amountText(line))
                        .font(Typo.amount(17))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: 66, alignment: .trailing)
                    Text(line.name)
                        .font(Typo.rowTitle(18))
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if line.recipes.count > 1 {
                        Text(T("shop.fromRecipes", line.recipes.count))
                            .font(Typo.note())
                            .foregroundStyle(Palette.mute)
                            .lineLimit(1)
                    }
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
        .bon(padding: 16, torn: true)
    }

    private func amountText(_ line: ShoppingLine) -> String {
        guard let q = line.quantity else { return "" }
        let parts: [String?] = [Quantity.format(q), line.unit?.label]
        return parts.compactMap { $0 }.joined(separator: " ")
    }

    // MARK: Zuletzt gespeichert

    /// Zuletzt gespeichert (ohne Importzähler: der steht nur im Plus-Blatt).
    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Kicker(T("home.recent"))
                Spacer(minLength: 4)
                Button {
                    nav.tab = .cookbooks
                } label: {
                    Text(T("home.all"))
                        .font(Typo.button(16))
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
                        Text(recipe.title)
                            .font(Typo.rowTitle(17))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                        Spacer(minLength: 6)
                        Stamp(recipe.originStamp, color: Palette.ink)
                    }
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                DashedRule()
            }
        }
    }
}
