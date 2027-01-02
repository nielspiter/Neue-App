import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Start: oben das Rezept von heute als großes Bild aus seinen Zutaten (oder sein Foto) mit Suche und Einstellungen, darunter Titel,
/// „Jetzt kochen“, die Woche in sieben Kacheln und eine Zeile zum Einkauf.
struct HomeView: View {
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @ScaledMetric(relativeTo: .body) private var schrift: CGFloat = 1

    /// Neue Gestaltung; bei sehr großer Schrift gilt der bisherige Aufbau.
    private var isNew: Bool { LookVariant.shown(lookRaw) == .bold && !typeSize.isAccessibilitySize }

    struct CookTarget: Identifiable {
        let id = UUID()
        let recipe: SavedRecipe
        let servings: Int
    }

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

    /// Zeilen der Einkaufsliste dieser Woche mit ihrem Stand.
    private var shoppingRows: [ShoppingProgress.Row] {
        ShoppingBuilder.week(weekStart, entries: entries, recipes: recipes, staples: staples, listed: listedRecipes, checks: checks)
    }

    var body: some View {
        let rows = shoppingRows
        let luecken: [Luecke] = isNew ? todayGaps(rows) : []
        return NavigationStack {
            GeometryReader { proxy in
                let top = proxy.safeAreaInsets.top
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        stage(proxy, luecken: luecken)
                        VStack(alignment: .leading, spacing: 0) {
                            if clipboardHasLink { clipboardLine.padding(.bottom, 16) }
                            if recipes.isEmpty {
                                empty
                            } else {
                                todaySection(rows, luecken: luecken)
                                if isNew {
                                    newWeek(weekDays(rows), side: StartMass.kachel(seite: proxy.size.width), shopping: shoppingFor(rows))
                                        .padding(.top, 20)
                                } else {
                                    WochenZeile(days: weekDays(nil)) { _ in openPlan() }
                                        .padding(.top, typeSize.isAccessibilitySize ? 14 : 28)
                                }
                                shoppingLine(rows.filter { $0.state == .open }.count + extras.filter { !$0.checked }.count,
                                             sub: isNew ? shoppingFor(rows) : nil)
                                    // Große Schrift: Der Strich unter „heute“ braucht Abstand zur Linie darunter.
                                    .padding(.top, typeSize.isAccessibilitySize ? 28 : isNew ? 10 : 14)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                    }
                    .rollEnde()
                    .padding(.bottom, 20)
                }
                .uhrUeberBild(top)
                .festerFuss { cookBar }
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

    private func openPlan() {
        Haptics.tick()
        nav.weekStart = weekStart
        nav.tab = .plan
    }

    // MARK: Link in der Zwischenablage

    private func checkClipboard() {
        let board = UIPasteboard.general
        clipboardHasLink = board.hasURLs && board.changeCount != handledClipboard
    }

    /// „Link gefunden: Rezept einlesen“: ein Tipp öffnet das Plus-Blatt, das den Link liest und das Rezept holt.
    private var clipboardLine: some View {
        HStack(alignment: .center, spacing: 4) {
            Button {
                Haptics.tap()
                handledClipboard = UIPasteboard.general.changeCount
                clipboardHasLink = false
                nav.pasteLinkOnOpen = true
                nav.showAdd = true
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    Image(systemName: "link")
                        .font(.system(.body, design: .default, weight: .medium))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("add.link.found"))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                        Text(T("home.clip.title"))
                            .font(Typo.rowTitle())
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 48)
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
        .padding(.leading, 14)
        .padding(.vertical, 4)
        .overlay(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous).strokeBorder(Palette.line2, lineWidth: Look.line))
    }

    // MARK: Bild

    /// Was oben groß zu sehen ist: das Rezept von heute oder das neueste, ohne Rezepte ein beschriftetes Beispiel.
    @ViewBuilder
    private func stage(_ proxy: GeometryProxy, luecken: [Luecke]) -> some View {
        let top = proxy.safeAreaInsets.top
        let height = stageHeight(proxy)
        if recipes.isEmpty {
            BildKopf(zutaten: Beispiele.zutaten("risotto"), top: top, height: height)
                .overlay(alignment: .bottomLeading) {
                    BildKapsel { Text(T("home.example", T("demo.risotto.title"))) }
                        .padding(.leading, 20)
                        .padding(.bottom, 16)
                }
                .overlay(alignment: .top) { header(onPicture: true) }
        } else if let target = shownRecipe {
            let all = target.recipe.zutaten
            let zutaten = luecken.isEmpty ? all : MengenBild.mitLuecken(all, fehlt: Set(luecken.map(\.zutat)))
            BildKopf(zutaten: zutaten, foto: target.recipe.photo, art: luecken.isEmpty ? .feld(step: nil) : .luecken,
                     factor: Double(target.servings) / Double(max(1, target.recipe.servings)), top: top, height: height,
                     schilder: gapLabels(luecken, target: target, hoechstens: StartMass.schilder(frei: height - top - 41)))
                .overlay(alignment: .top) { header(onPicture: true) }
        } else {
            header(onPicture: false)
        }
    }

    private func stageHeight(_ proxy: GeometryProxy) -> CGFloat {
        guard isNew else { return BildKopf.hoehe(proxy, share: typeSize.isAccessibilitySize ? 0.25 : 0.53) }
        return StartMass.bild(ganz: BildKopf.hoehe(proxy, share: 1), sichtbar: proxy.size.height + proxy.safeAreaInsets.top)
    }

    // MARK: Was heute fehlt (neue Gestaltung)

    private func todayGaps(_ rows: [ShoppingProgress.Row]) -> [Luecke] {
        guard let pair = today else { return [] }
        return Luecken.finde(pair.1.parsedIngredients, rows: rows, recipe: pair.1.title, before: plannedUntilToday)
    }

    /// „Fehlt: 2 Zitronen“ an ihrem leeren Stück, höchstens drei, auf dem SE zwei. Ist ein Teil schon da, steht nur der Name.
    private func gapLabels(_ luecken: [Luecke], target: CookTarget, hoechstens: Int) -> [Schild] {
        guard !luecken.isEmpty else { return [] }
        let recipe = target.recipe
        let lines = recipe.parsedIngredients
        let factor = Double(target.servings) / Double(max(1, recipe.servings))
        let faktor: CGFloat = min(1.1, max(0.88, 0.88 * schrift))
        return Luecken.schilder(luecken, zutaten: recipe.zutaten, hoechstens: hoechstens).compactMap { luecke -> Schild? in
            guard lines.indices.contains(luecke.zutat) else { return nil }
            let line = lines[luecke.zutat].scaled(by: factor)
            let menge: String = luecke.teil ? "" : IngredientFormat.bigAmount(line)
            return Schild(zutat: luecke.zutat, menge: menge, name: line.kurz, faktor: faktor, davor: T("home.gap"))
        }
    }

    /// Für VoiceOver: die Namen der fehlenden Zutaten, die im Bild nur als leere Stücke stehen.
    private func gapNames(_ luecken: [Luecke], recipe: SavedRecipe) -> String {
        let lines = recipe.parsedIngredients
        return luecken.filter { lines.indices.contains($0.zutat) }.map { lines[$0.zutat].kurz }.joined(separator: ", ")
    }

    /// „Für Shakshuka am Samstag“ unter „Einkauf der Woche“; nil, wenn es sich nicht kurz und richtig sagen lässt.
    private func shoppingFor(_ rows: [ShoppingProgress.Row]) -> String? {
        guard extras.allSatisfy(\.checked) else { return nil }
        let ids = byID
        let mahle = weekEntries.compactMap { entry -> Luecken.Mahl? in
            guard let title = entry.recipeID.flatMap({ ids[$0]?.title }) else { return nil }
            return Luecken.Mahl(tag: entry.key, recipe: title)
        }
        switch Luecken.wofuer(rows, mahle: mahle, heute: DayKey.string(nav.now)) {
        case .heute: return T("home.shop.for.today")
        case .gericht(let title, let tag): return T("home.shop.for.dish", title, Self.weekday(tag))
        case .heuteUnd(let tag): return T("home.shop.for.todayAnd", Self.weekday(tag))
        case nil: return nil
        }
    }

    private static func weekday(_ key: String) -> String {
        DayKey.date(key).map { $0.formatted(AppLanguage.dateStyle.weekday(.wide)) } ?? key
    }

    /// Rechts Suche und Einstellungen; ohne Bild links die Wortmarke.
    private func header(onPicture: Bool) -> some View {
        HStack(alignment: .center, spacing: 8) {
            if !onPicture { Wordmark() }
            Spacer(minLength: 8)
            // Suche über alle Rezepte (Titel und Zutaten).
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                knopf("magnifyingglass", onPicture: onPicture)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.search"))
            NavigationLink {
                ProfileView()
            } label: {
                knopf("slider.horizontal.3", onPicture: onPicture)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.settings"))
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private func knopf(_ symbol: String, onPicture: Bool) -> some View {
        if onPicture { BildKnopf(symbol: symbol) } else { RoundIcon(symbol: symbol) }
    }

    // MARK: Woche

    /// `rows` nur in der neuen Gestaltung: Dann sind fehlende Zutaten kommender Gerichte in der Kachel blass.
    private func weekDays(_ rows: [ShoppingProgress.Row]?) -> [WochenZeile.Day] {
        let ids = byID
        let week = weekEntries
        let todayKey = DayKey.string(nav.now)
        return Week.days(from: weekStart).map { day in
            let planned = week.filter { $0.isOn(day) }
                .sorted { (Self.rank($0), $0.createdAt) < (Self.rank($1), $1.createdAt) }
            let titles = planned.map { entry in
                entry.recipeID.flatMap { ids[$0]?.title } ?? (entry.text.isEmpty ? T("plan.entry.missing") : entry.text)
            }
            let isToday = nav.isToday(day)
            let spoken = [
                day.formatted(AppLanguage.dateStyle.weekday(.wide).day().month(.wide)),
                isToday ? T("home.day.today") : "",
                titles.isEmpty ? T("home.day.free") : titles.joined(separator: ", ")
            ].filter { !$0.isEmpty }.joined(separator: ", ")
            let list = planned.map { entry -> WochenZeile.Entry in
                let recipe = entry.recipeID.flatMap { ids[$0] }
                var fehlt: Set<Int> = []
                if let rows, let recipe, entry.key >= todayKey {
                    let sooner = Set(week.filter { $0.key <= entry.key }.compactMap { $0.recipeID.flatMap { ids[$0]?.title } })
                    fehlt = Set(Luecken.finde(recipe.parsedIngredients, rows: rows, recipe: recipe.title, before: sooner).map(\.zutat))
                }
                return WochenZeile.Entry(id: entry.id, recipe: recipe, text: entry.text.isEmpty ? T("plan.entry.missing") : entry.text, fehlt: fehlt)
            }
            return WochenZeile.Day(id: day, isToday: isToday, entries: list, spoken: spoken)
        }
    }

    /// Die Woche in Bildern, unter dem nächsten geplanten Tag der ganze Name seines Gerichts. Steht er schon beim Einkauf, entfällt er hier.
    private func newWeek(_ days: [WochenZeile.Day], side: CGFloat, shopping: String?) -> some View {
        let name: (tag: Int, text: String)? = nextDish(days, shopping: shopping)
        return VStack(alignment: .leading, spacing: 3) {
            WochenZeile(days: days, action: { _ in openPlan() }, side: side, neu: true, benannt: name.map { days[$0.tag].id })
            if let name {
                NameUnterTag(tag: name.tag) {
                    Text(name.text)
                        .font(Typo.small().weight(.medium))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(name.tag > 3 ? .trailing : name.tag < 3 ? .leading : .center)
                }
                .frame(maxWidth: .infinity)
                // Vorgelesen wird es schon bei seinem Tag.
                .accessibilityHidden(true)
            }
        }
    }

    private func nextDish(_ days: [WochenZeile.Day], shopping: String?) -> (tag: Int, text: String)? {
        guard let next = WochenZeile.naechstes(days), let entry = next.entries.first,
              let tag = days.firstIndex(where: { $0.id == next.id }) else { return nil }
        let title: String = entry.recipe?.title ?? entry.text
        if let shopping, shopping.contains(title) { return nil }
        return (tag, title)
    }

    private static func rank(_ entry: PlanEntry) -> Int { mealOrder.firstIndex(of: entry.mealKind) ?? 9 }

    // MARK: Leer

    /// Oben ein beschriftetes Beispiel, darunter der erste Schritt.
    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            FittedTitle(T("home.empty.title"))
                .accessibilityAddTraits(.isHeader)
            Text(T("home.empty.text"))
                .font(Typo.body())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Button(T("home.empty.button")) { nav.showAdd = true }
                .buttonStyle(FilledButtonStyle())
                .padding(.top, 22)
        }
        .padding(.top, 10)
    }

    // MARK: Heute

    /// Ohne Plan für heute: das zuletzt gespeicherte Rezept, mit Link zum Plan.
    @ViewBuilder
    private func todaySection(_ rows: [ShoppingProgress.Row], luecken: [Luecke]) -> some View {
        if let pair = today {
            todayHero(recipe: pair.1, servings: pair.0.servings, kicker: T("home.today.stamp", pair.0.mealKind.title),
                      planLink: false, missing: ShoppingProgress.missing(rows, for: pair.1.title, before: plannedUntilToday), luecken: luecken)
        } else if let free = todayFree {
            freeToday(free)
        } else if let latest = recipes.first {
            todayHero(recipe: latest, servings: latest.servings, kicker: T("home.today.latest"), planLink: true, missing: 0)
        }
    }

    /// Rezepte, die diese Woche bis heute geplant sind (ihre Zutaten werden zuerst gebraucht).
    private var plannedUntilToday: Set<String> {
        let ids = byID
        let last = DayKey.string(nav.now)
        return Set(weekEntries.filter { $0.key <= last }.compactMap { $0.recipeID.flatMap { ids[$0]?.title } })
    }

    /// Heute nur ein freier Eintrag („Reste“): der Text groß.
    private func freeToday(_ entry: PlanEntry) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(T("home.today.stamp", entry.mealKind.title))
            FittedTitle(entry.text, size: 44)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 2)
            Button(T("shop.empty.button")) { openPlan() }
                .buttonStyle(SoftButtonStyle())
                .padding(.top, 18)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 16)
    }

    private func todayHero(recipe: SavedRecipe, servings: Int, kicker: String, planLink: Bool, missing: Int,
                           luecken: [Luecke] = []) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Der ganze Titel führt zum Rezept.
            NavigationLink {
                RecipeDetailView(recipe: recipe, servings: servings)
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    Kicker(kicker).dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    HStack(alignment: .center, spacing: 10) {
                        FittedTitle(recipe.title)
                        if !typeSize.isAccessibilitySize {
                            Image(systemName: "chevron.right")
                                .font(.system(.body, design: .default, weight: .semibold))
                                .foregroundStyle(Palette.ink)
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(kicker + ", " + recipe.title)
            .accessibilityAddTraits([.isHeader, .isButton])
            // Bei sehr großer Schrift wachsen die Angaben etwas weniger, damit die Woche ganz über Knopf und Menüleiste steht.
            if missing > 0 && isNew {
                missingText(missing, names: gapNames(luecken, recipe: recipe))
            } else if missing > 0 {
                missingLine(missing).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            } else {
                MetaZeile(metaParts(recipe: recipe, servings: servings))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.top, 4)
            }
            // Bei sehr großer Schrift steht der Knopf fest unten (`cookBar`), sonst schnitte ihn die Menüleiste an.
            if isNew && missing > 0 {
                shopOrCook(CookTarget(recipe: recipe, servings: servings)).padding(.top, 12)
            } else if !typeSize.isAccessibilitySize {
                cookButton(CookTarget(recipe: recipe, servings: servings), height: Look.buttonHeight)
                    .padding(.top, missing > 0 ? 6 : 13)
            }
            if planLink {
                Button { openPlan() } label: { textLink(T("home.today.none")) }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
            }
        }
    }

    private func cookButton(_ target: CookTarget, height: CGFloat) -> some View {
        Button {
            Haptics.tap()
            cooking = target
        } label: {
            Text(T("home.cookNow"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .buttonStyle(FilledButtonStyle(height: height))
    }

    /// Das Rezept, das die Startseite groß zeigt: heute geplant, sonst das neueste.
    private var shownRecipe: CookTarget? {
        if let pair = today { return CookTarget(recipe: pair.1, servings: pair.0.servings) }
        guard todayFree == nil, let latest = recipes.first else { return nil }
        return CookTarget(recipe: latest, servings: latest.servings)
    }

    @ViewBuilder
    private var cookBar: some View {
        if typeSize.isAccessibilitySize, let target = shownRecipe {
            cookButton(target, height: Look.bigButton)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
        }
    }

    /// „Es fehlen noch 3 Zutaten ›“ statt der Zeit: führt zum Einkauf.
    private func missingLine(_ count: Int) -> some View {
        Button { openShopping() } label: {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(TN("home.missing", count))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right").font(.system(.footnote, design: .default, weight: .semibold))
            }
            .font(Typo.bodyBold())
            .foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Dasselbe als ruhige Zeile: Der Weg zum Einkauf ist darunter der Hauptknopf.
    private func missingText(_ count: Int, names: String) -> some View {
        Text(TN("home.missing", count))
            .font(Typo.bodyBold())
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 5)
            .accessibilityLabel(names.isEmpty ? TN("home.missing", count) : TN("home.missing", count) + ": " + names)
    }

    /// Es fehlt etwas: „Zum Einkauf“ zuerst, „Jetzt kochen“ bleibt daneben; lange Wörter stehen untereinander.
    private func shopOrCook(_ target: CookTarget) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                shopButton
                softCookButton(target, wide: false)
            }
            VStack(spacing: 10) {
                shopButton
                softCookButton(target, wide: true)
            }
        }
    }

    private var shopButton: some View {
        Button { openShopping() } label: {
            Text(T("detail.toList")).lineLimit(1)
        }
        .buttonStyle(FilledButtonStyle())
        .accessibilityIdentifier("home.toShopping")
    }

    private func softCookButton(_ target: CookTarget, wide: Bool) -> some View {
        Button {
            Haptics.tap()
            cooking = target
        } label: {
            Text(T("home.cookNow"))
                .lineLimit(1)
                .frame(maxWidth: wide ? .infinity : nil)
        }
        .buttonStyle(SoftButtonStyle())
    }

    private func openShopping() {
        Haptics.tick()
        nav.weekStart = weekStart
        nav.tab = .shopping
    }

    private func textLink(_ text: String) -> some View {
        Text(text)
            .font(Typo.bodyBold())
            .foregroundStyle(Palette.ink)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
    }

    /// „35 Min · 2 Portionen“, davor „von Oma“, wenn eingetragen.
    private func metaParts(recipe: SavedRecipe, servings: Int) -> [String] {
        var parts: [String] = []
        if !recipe.person.isEmpty { parts.append(T("detail.from", recipe.person)) }
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        if recipe.servingsKnown { parts.append(TN("common.servings", servings)) }
        return parts
    }

    // MARK: Einkauf der Woche

    /// Eine Zeile: „Einkauf der Woche“, rechts „14 offen ›“.
    /// `sub`: wofür („Für Shakshuka am Samstag“), nur in der neuen Gestaltung.
    private func shoppingLine(_ count: Int, sub: String?) -> some View {
        VStack(spacing: 0) {
            Hairline()
            Button { openShopping() } label: {
                Adaptive(spacing: 8) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("home.shop.title"))
                            .font(Typo.rowTitle())
                            .foregroundStyle(Palette.ink)
                        if let sub {
                            Text(sub)
                                .font(Typo.small())
                                .foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 6) {
                        Text(count > 0 ? T("home.shop.open", count) : T("home.shop.nothing"))
                            .font(Typo.body().monospacedDigit())
                        Image(systemName: "chevron.right")
                            .font(.system(.footnote, design: .default, weight: .semibold))
                    }
                    .foregroundStyle(Palette.sub)
                }
                .padding(.vertical, 8)
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if !isNew { Hairline() }
        }
    }
}
