import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Start (Safranfaden, Runde 2): Wortmarke „CookTab“, Wochenstreifen als feine Zeile, offener Heute-Bereich mit großer
/// angeschnittener Gericht-Zeichnung, „Einkauf der Woche“ als Liste mit Mengen-Spalte und Herkunft als Verzweigung,
/// danach „Zuletzt gespeichert“ als schlichte Liste. Keine Karten außer dem Link-Hinweis.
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
    @Environment(\.dynamicTypeSize) private var typeSize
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
    private var weekStart: Date { nav.thisWeek }
    private var byID: [UUID: SavedRecipe] {
        Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }

    private var weekEntries: [PlanEntry] {
        let days = DayKey.week(from: weekStart)
        return entries.filter { days.contains($0.key) }
    }

    /// Heute geplantes Rezept (Abend zuerst, sonst die nächste Mahlzeit).
    private var today: (PlanEntry, SavedRecipe)? {
        let todays = entries.filter { $0.isOn(nav.now) }
        for meal in Self.mealOrder {
            if let e = todays.first(where: { $0.mealKind == meal && $0.recipeID.flatMap { byID[$0] } != nil }),
               let id = e.recipeID, let r = byID[id] { return (e, r) }
        }
        return nil
    }

    private static let mealOrder: [Meal] = [.dinner, .lunch, .breakfast, .snack]

    /// Heute steht nur etwas Freies im Plan („Reste“, „Essen gehen“).
    private var todayFree: PlanEntry? {
        entries.filter { $0.isOn(nav.now) && $0.recipeID == nil && !$0.text.isEmpty }
            .min { (Self.mealOrder.firstIndex(of: $0.mealKind) ?? 9) < (Self.mealOrder.firstIndex(of: $1.mealKind) ?? 9) }
    }

    /// Offene, zusammengezählte Zeilen der Einkaufsliste dieser Woche.
    private var openLines: [ShoppingLine] {
        ShoppingBuilder.week(weekStart, entries: entries, recipes: recipes, staples: staples, listed: listedRecipes, checks: checks)
            .filter { $0.state == .open }.map(\.line)
    }

    private var openExtras: [ShoppingExtra] { extras.filter { !$0.checked } }

    private var openShoppingCount: Int {
        openLines.count + openExtras.count
    }

    private var dateLine: String {
        let date = nav.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))
        return T("home.dateline", date, WeekLabel.isoWeek(of: nav.now))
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
                        todaySection
                        shoppingSection
                        recentSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .clearStatusBar()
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
            RoundIconButton(symbol: "xmark", label: T("home.clip.hide")) {
                Haptics.tick()
                handledClipboard = UIPasteboard.general.changeCount
                clipboardHasLink = false
            }
        }
        .panel(padding: 16)
    }

    // MARK: Kopf

    /// Wortmarke „CookTab“ mit Safran-Punkt, rechts Suche und Einstellungen.
    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            Wordmark()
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
    }

    // MARK: Wochenstreifen

    /// Wochenstreifen ohne Karte als feine Zeile (unten 1-pt-Linie).
    private var weekRail: some View {
        VStack(spacing: 8) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Week.days(from: weekStart), id: \.self) { day in
                    dayColumn(day)
                }
            }
            Hairline()
        }
        // Sieben Spalten: Ziffern wachsen mit, aber nur so weit, wie sie in den Kreis passen.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(dateLine)
    }

    private func dayColumn(_ day: Date) -> some View {
        let isToday = nav.isToday(day)
        let planned = weekEntries.filter { $0.isOn(day) }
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
            .frame(maxWidth: .infinity, minHeight: 76)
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

    /// Heute-Bereich ohne Karte: Titel groß links, Gericht rechts angeschnitten; darunter „Jetzt kochen“ + „Rezept ansehen“.
    /// Ohne Plan für heute: das zuletzt gespeicherte Rezept, mit Link zum Plan.
    @ViewBuilder
    private var todaySection: some View {
        if let pair = today {
            todayHero(recipe: pair.1, servings: pair.0.servings, kicker: T("home.today.stamp", pair.0.mealKind.title),
                      planLink: false)
        } else if let free = todayFree {
            freeToday(free)
        } else if let latest = recipes.first {
            todayHero(recipe: latest, servings: latest.servings, kicker: T("home.today.latest"), planLink: true)
        }
    }

    /// Heute nur ein freier Eintrag: Text groß, Tipp führt zum Plan.
    private func freeToday(_ entry: PlanEntry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("home.today.stamp", entry.mealKind.title))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
            Text(entry.text)
                .titleStyle()
                .accessibilityAddTraits(.isHeader)
            Button {
                Haptics.tick()
                nav.weekStart = weekStart
                nav.tab = .plan
            } label: {
                HStack(spacing: 4) {
                    Text(T("shop.empty.button"))
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                }
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func todayHero(recipe: SavedRecipe, servings: Int, kicker: String, planLink: Bool) -> some View {
        let dish = DishPlate(style: recipe.dishStyle, photo: recipe.imageData, size: Self.heroSize)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .offset(x: Self.heroCut + 16)
        let text = VStack(alignment: .leading, spacing: 6) {
            Text(kicker)
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
            FittedTitle(recipe.title)
                .accessibilityAddTraits(.isHeader)
            Text(metaLine(recipe: recipe, servings: servings))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .lineLimit(2)
        }
        return VStack(alignment: .leading, spacing: 18) {
            if typeSize.isAccessibilitySize {
                // Sehr große Schrift: Titel über die ganze Breite, Gericht darunter.
                VStack(alignment: .leading, spacing: 8) {
                    text
                    dish
                }
            } else {
                // Titel nur so breit, dass er das sichtbare Gericht nicht überdeckt.
                ZStack(alignment: .topLeading) {
                    dish
                    text
                        .padding(.top, 34)
                        .padding(.trailing, Self.heroSize - Self.heroCut - 16 + 8)
                }
                .frame(minHeight: Self.heroSize, alignment: .topLeading)
            }
            Adaptive(spacing: 18) {
                Button {
                    Haptics.tap()
                    cooking = CookTarget(recipe: recipe, servings: servings)
                } label: {
                    Text(T("home.cookNow"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 12)
                }
                .buttonStyle(FilledButtonStyle())
                .fixedSize(horizontal: true, vertical: false)
                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    Text(T("home.recipe"))
                        .font(Typo.button())
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if planLink {
                Button {
                    Haptics.tick()
                    nav.weekStart = weekStart
                    nav.tab = .plan
                } label: {
                    HStack(spacing: 4) {
                        Text(T("home.today.none"))
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                    }
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 6)
    }

    /// Großes Gericht: 222 pt, rechts um 46 pt angeschnitten.
    private static let heroSize: CGFloat = 222
    private static let heroCut: CGFloat = 46

    /// „35 Min · 2 Portionen“ (Minuten als normaler Text: die große Zahl hat nur der Einkauf).
    private func metaLine(recipe: SavedRecipe, servings: Int) -> String {
        var parts: [String] = []
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        parts.append(TN("common.servings", servings))
        return parts.joined(separator: " · ")
    }

    // MARK: Einkauf der Woche

    /// Einkauf der Woche als Liste ohne Karte: Mengen-Spalte (78 pt), Artikel, darunter die Herkunft als Verzweigung.
    private var shoppingSection: some View {
        let lines = Array(openLines.prefix(3))
        let own = Array(openExtras.prefix(max(0, 3 - lines.count)))
        let ids = byID
        let recipeCount = Set((weekEntries.compactMap(\.recipeID)
                               + ShoppingBuilder.extras(listedRecipes, weekStart: weekStart).map(\.recipeID)).filter { ids[$0] != nil }).count
        return VStack(alignment: .leading, spacing: 0) {
            Adaptive(spacing: 8, alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.shop.title"))
                        .font(Typo.section())
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    if recipeCount > 0 {
                        Text(TN("home.shop.sub", recipeCount))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                    }
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                Button {
                    Haptics.tick()
                    nav.weekStart = weekStart
                    nav.tab = .shopping
                } label: {
                    HStack(spacing: 4) {
                        Text(T("home.shop.open", openShoppingCount))
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                    }
                    .font(Typo.bodyBold())
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 6)
            if lines.isEmpty && own.isEmpty {
                Hairline()
                Text(recipeCount > 0 ? T("shop.allDone") : T("home.tile.shopping.empty"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
            }
            ForEach(lines) { line in
                Hairline()
                AmountColumn(amount: IngredientFormat.amount(line.quantity, line.unit)) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(line.name)
                            .font(Typo.body())
                            .fixedSize(horizontal: false, vertical: true)
                        if !line.parts.isEmpty {
                            OriginBranch(parts: line.parts, unit: line.unit)
                        }
                    }
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 12)
                .accessibilityElement(children: .combine)
            }
            ForEach(own) { extra in
                Hairline()
                AmountColumn(amount: "") {
                    Text(extra.text)
                        .font(Typo.body())
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 12)
            }
        }
        .padding(.top, 8)
    }

    // MARK: Zuletzt gespeichert

    /// Zuletzt gespeichert: schlichte Liste ohne Karte (ohne Importzähler: der steht nur im Plus-Blatt).
    /// Ohne Plan für heute steht das neueste Rezept schon oben im Heute-Bereich und wird hier nicht wiederholt.
    @ViewBuilder
    private var recentSection: some View {
        let shown = Array((today == nil && todayFree == nil ? Array(recipes.dropFirst()) : recipes).prefix(3))
        let styles = shown.dishStyles
        if !shown.isEmpty {
            recentList(shown, styles: styles)
        }
    }

    private func recentList(_ shown: [SavedRecipe], styles: [UUID: DishStyle]) -> some View {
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
            ForEach(shown) { recipe in
                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    HStack(spacing: 10) {
                        RecipeRow(recipe: recipe, style: styles[recipe.id])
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
        .padding(.top, 8)
    }
}
