import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Einstellungen, oben rechts auf Start: Küche, App, Abo, Rechtliches, ganz unten für sich das Löschen.
/// Eigener Aufbau statt `CoreSettingsView`, weil dessen Datenschutz-Block von einem KI-Dienst spricht; diese App hat keinen.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var recipes: [SavedRecipe]
    @Query private var cookbooks: [Cookbook]
    @Query private var entries: [PlanEntry]
    @Query private var staples: [PantryStaple]
    @AppStorage(AppLanguage.key) private var language = ""
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.metric.rawValue
    @AppStorage(Prefs.householdKey) private var household = 2
    @AppStorage(Prefs.mealsKey) private var mealsRaw = "breakfast,lunch,dinner"
    @AppStorage(AppReset.generationKey) private var generation = 0
    @State private var confirmDelete = false
    @State private var restoring = false
    @State private var restoreNote: String?
    @State private var showManage = false
    @State private var deleteFailed = false

    private var weeksPlanned: Int { Set(entries.compactMap { DayKey.date($0.key) }.map { Week.start(of: $0) }).count }

    /// Preis nur, wenn der App Store ihn genannt hat.
    private var plusLine: String {
        if core.purchases.hasAccess { return T("profile.plus.active") }
        guard let yearly = core.purchases.yearly else { return T("profile.plus.noPrice") }
        let days = core.purchases.trialDays(for: yearly)
        return days > 0 ? T("profile.plus.trial", days, yearly.displayPrice) : T("profile.plus.price", yearly.displayPrice)
    }

    var body: some View {
        List {
            Section {
                NavigationLink {
                    MealsEditor()
                } label: {
                    row(T("settings.meals"), value: T("settings.meals.value", mealCount))
                }
                householdRow
                NavigationLink {
                    StaplesEditor()
                } label: {
                    staplesRow
                }
                if core.purchases.hasAccess {
                    NavigationLink {
                        AisleOrderView()
                    } label: {
                        row(T("settings.aisles"), value: aisleValue)
                    }
                } else {
                    tapRow(T("settings.aisles"), value: T("settings.withPlus"), symbol: "lock") {
                        nav.presentPaywall(core)
                    }
                }
            } header: {
                VStack(alignment: .leading, spacing: 0) {
                    FittedTitle(T("home.settings"))
                        .accessibilityAddTraits(.isHeader)
                    if !recipes.isEmpty { signs.padding(.top, 14) }
                    Text(statsLine)
                        .font(Typo.note())
                        .foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                    head(T("profile.kitchen"))
                        .padding(.top, 24)
                }
                .textCase(nil)
                .padding(.bottom, 4)
            }
            .listRowBackground(Palette.bg)

            Section {
                Picker(selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLanguage.codes, id: \.self) { Text(AppLanguage.nativeName($0)).tag($0) }
                } label: {
                    Text(T("settings.language"))
                }
                Picker(selection: $units) {
                    Text(T("units.metric")).tag(UnitSystem.metric.rawValue)
                    Text(T("units.us")).tag(UnitSystem.us.rawValue)
                } label: {
                    Text(T("settings.units"))
                }
            } header: {
                head(T("profile.general")).textCase(nil)
            }
            .listRowBackground(Palette.bg)

            Section {
                if core.purchases.hasAccess {
                    plusRow
                } else {
                    Button { nav.presentPaywall(core) } label: {
                        HStack(spacing: 8) {
                            plusRow.frame(maxWidth: .infinity, alignment: .leading)
                            rowSymbol("chevron.right")
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    guard !restoring else { return }
                    restoring = true
                    Task { await restore() }
                } label: {
                    HStack {
                        Text(T("profile.restore")).foregroundStyle(Palette.ink)
                        if restoring {
                            Spacer(minLength: 8)
                            ProgressView()
                        }
                    }
                }
                .disabled(restoring)
                if core.purchases.hasAccess {
                    tapRow(T("profile.manage"), value: nil, symbol: "chevron.right") { showManage = true }
                }
            } header: {
                head(T("profile.subscription")).textCase(nil)
            } footer: {
                Text(T("profile.subscription.footer"))
            }
            .listRowBackground(Palette.bg)

            Section {
                if let support = core.config.legal.support {
                    tapRow(T("profile.support"), value: nil, symbol: "arrow.up.right") { openURL(support) }
                }
                tapRow(T("profile.privacy"), value: nil, symbol: "arrow.up.right") { openURL(core.config.legal.privacy) }
                tapRow(T("profile.terms"), value: nil, symbol: "arrow.up.right") { openURL(core.config.legal.terms) }
            } header: {
                head(T("profile.legal")).textCase(nil)
            } footer: {
                Text(T("profile.local.strong") + " " + T("profile.local.rest") + " " + T("profile.local.detail"))
            }
            .listRowBackground(Palette.bg)

            Section {
                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Text(T("profile.deleteAll"))
                        .foregroundStyle(Palette.error)
                }
            }
            .listRowBackground(Palette.bg)
        }
        .listStyle(.grouped)
        .scrollContentBackground(.hidden)
        .screenBg()
        .navigationBarTitleDisplayMode(.inline)
        .tint(Palette.ink)
        .manageSubscriptionsSheet(isPresented: $showManage)
        .alert(T("profile.restore"), isPresented: Binding(get: { restoreNote != nil }, set: { if !$0 { restoreNote = nil } })) {
            Button(T("common.close"), role: .cancel) { restoreNote = nil }
        } message: {
            Text(restoreNote ?? "")
        }
        .saveFailedAlert(isPresented: $deleteFailed)
        .confirmationDialog(T("profile.deleteAll.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("profile.deleteAll.confirm"), role: .destructive) { deleteAll() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("profile.deleteAll.message"))
        }
    }

    private func rowSymbol(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(.footnote, design: .default, weight: .semibold))
            .foregroundStyle(Palette.checkLine)
            .accessibilityHidden(true)
    }

    private func head(_ title: String) -> some View {
        Text(title)
            .titleStyle()
            .accessibilityAddTraits(.isHeader)
    }

    /// Bis zu fünf eigene Rezepte (die neuesten) als Zeichen.
    private var signs: some View {
        let own = Array(recipes.sorted { $0.createdAt > $1.createdAt }.prefix(5))
        return HStack(spacing: 0) {
            ForEach(Array(own.enumerated()), id: \.element.id) { index, recipe in
                if index > 0 { Spacer(minLength: 6) }
                RezeptBild(recipe: recipe, width: 58)
            }
            if own.count < 5 { Spacer(minLength: 0) }
        }
        .accessibilityHidden(true)
    }

    /// „Haushalt · 4 Personen“ mit − und +.
    private var householdRow: some View {
        Adaptive(spacing: 10) {
            row(T("settings.household.title"), value: TN("settings.people", household))
            Stepper(T("settings.household.title"), value: $household, in: 1...12)
                .labelsHidden()
                .accessibilityValue(TN("settings.people", household))
        }
    }

    /// „Habe ich immer“ mit den ersten drei Zutaten als Form, dahinter „+ 2“.
    private var staplesRow: some View {
        HStack(spacing: 8) {
            Text(T("shop.staples.title"))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            HStack(spacing: 8) {
                ForEach(Array(staples.prefix(3).enumerated()), id: \.offset) { _, staple in
                    ZutatIcon(staple.name, size: 26)
                }
                if staples.count > 3 {
                    Text(verbatim: "+ \(staples.count - 3)").foregroundStyle(Palette.sub)
                } else if staples.isEmpty {
                    Text(verbatim: "0").foregroundStyle(Palette.sub)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("shop.staples.title") + ", " + TN("settings.staples.value", staples.count))
    }

    /// „CookTab Plus“, darunter „7 Tage gratis, dann 35,99 € im Jahr“.
    private var plusRow: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("paywall.headline"))
                .foregroundStyle(Palette.ink)
            Text(plusLine)
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var mealCount: Int {
        mealsRaw.split(separator: ",").compactMap { Meal(rawValue: String($0)) }.count
    }

    private var aisleValue: String {
        Aisle.ordered == Aisle.allCases ? T("settings.aisles.standard") : T("settings.aisles.own")
    }

    /// „5 Rezepte · 3 Kochbücher · 1 Woche geplant“ als ruhige Zeile.
    private var statsLine: String {
        [TN("books.count", recipes.count), TN("profile.count.books", cookbooks.count), TN("profile.count.weeks", weeksPlanned)]
            .joined(separator: " · ")
    }

    /// Titel links, Wert rechts; bei sehr großer Schrift untereinander.
    private func row(_ title: String, value: String?) -> some View {
        Adaptive(spacing: 4) {
            Text(title)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 12) }
            if let value {
                Text(value)
                    .foregroundStyle(Palette.sub)
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
            }
        }
    }

    /// Zeile, die etwas öffnet: Pfeil nach rechts bleibt in der App, Pfeil nach oben führt hinaus.
    private func tapRow(_ title: String, value: String?, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                row(title, value: value)
                    .frame(maxWidth: .infinity, alignment: .leading)
                rowSymbol(symbol)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @MainActor
    private func restore() async {
        let outcome = await core.purchases.restorePurchases()
        restoring = false
        switch outcome {
        case .restored: restoreNote = T("profile.restore.ok")
        case .notFound: restoreNote = T("profile.restore.none")
        case .unreachable: restoreNote = T("profile.restore.offline")
        case .cancelled: restoreNote = nil
        }
    }

    /// Löscht alles, was die App auf dem iPhone abgelegt hat, und beginnt wieder beim Fragebogen.
    private func deleteAll() {
        wipe(PlanEntry.self)
        wipe(ShoppingCheck.self)
        wipe(ShoppingExtra.self)
        wipe(ShoppingRecipe.self)
        wipe(PantryStaple.self)
        wipe(SavedRecipe.self)
        wipe(Cookbook.self)
        do {
            try context.save()
        } catch {
            context.rollback()
            deleteFailed = true
            return
        }
        CookTimers.shared.stopAll()
        AppReset.clearDefaults()
        URLCache.shared.removeAllCachedResponses()
        Haptics.success()
        core.resetOnboarding()
        generation += 1
    }

    private func wipe<Item: PersistentModel>(_ type: Item.Type) {
        for item in (try? context.fetch(FetchDescriptor<Item>())) ?? [] { context.delete(item) }
    }
}

/// Welche Mahlzeiten der Plan zeigt (mindestens eine).
struct MealsEditor: View {
    @State private var selected: Set<Meal> = Set(Prefs.meals)

    var body: some View {
        List {
            Section {
                ForEach(Meal.allCases) { meal in
                    Toggle(isOn: Binding(
                        get: { selected.contains(meal) },
                        set: { on in
                            if on { selected.insert(meal) } else if selected.count > 1 { selected.remove(meal) }
                            Prefs.setMeals(Array(selected))
                        }
                    )) {
                        Text(meal.title)
                    }
                }
            } footer: {
                Text(T("settings.meals.footer"))
            }
            .listRowBackground(Palette.tile)
        }
        .tint(Palette.ink)
        .scrollContentBackground(.hidden)
        .screenBg()
        .navigationTitle(T("settings.meals"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Eigene Reihenfolge der Gänge im Supermarkt (Plus).
struct AisleOrderView: View {
    @State private var order: [Aisle] = Aisle.ordered

    var body: some View {
        List {
            Section {
                ForEach(order) { aisle in
                    Text(aisle.title)
                }
                .onMove { from, to in
                    order.move(fromOffsets: from, toOffset: to)
                    Aisle.saveOrder(order)
                }
            } footer: {
                Text(T("settings.aisles.footer"))
            }
            .listRowBackground(Palette.tile)
            Section {
                Button(T("settings.aisles.reset")) {
                    order = Aisle.allCases
                    Aisle.saveOrder(order)
                }
            }
            .listRowBackground(Palette.tile)
        }
        .environment(\.editMode, .constant(.active))
        .scrollContentBackground(.hidden)
        .screenBg()
        .navigationTitle(T("settings.aisles"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
