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
        guard let price = core.purchases.yearly?.displayPrice else { return T("profile.plus.noPrice") }
        return T("profile.plus.price", price)
    }

    var body: some View {
        List {
            Section {
                NavigationLink {
                    MealsEditor()
                } label: {
                    row(T("settings.meals"), value: T("settings.meals.value", mealCount))
                }
                Stepper(value: $household, in: 1...12) {
                    Text(TN("settings.household", household))
                }
                NavigationLink {
                    StaplesEditor()
                } label: {
                    row(T("shop.staples.title"), value: TN("settings.staples.value", staples.count))
                }
                if core.purchases.hasAccess {
                    NavigationLink {
                        AisleOrderView()
                    } label: {
                        row(T("settings.aisles"), value: aisleValue)
                    }
                } else {
                    tapRow(T("settings.aisles"), value: T("common.plus"), symbol: "chevron.right") {
                        nav.presentPaywall(core)
                    }
                }
            } header: {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("home.settings"))
                            .titleStyle()
                        Text(statsLine)
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("profile.kitchen"))
                }
                .textCase(nil)
                .padding(.bottom, 4)
            }
            .listRowBackground(Palette.card)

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
                Text(T("profile.general")).textCase(nil)
            }
            .listRowBackground(Palette.card)

            Section {
                if core.purchases.hasAccess {
                    row(T("paywall.headline"), value: plusLine)
                } else {
                    tapRow(T("paywall.headline"), value: plusLine, symbol: "chevron.right") { nav.presentPaywall(core) }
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
                tapRow(T("profile.manage"), value: nil, symbol: "chevron.right") { showManage = true }
            } header: {
                Text(T("profile.subscription")).textCase(nil)
            } footer: {
                Text(T("profile.subscription.footer"))
            }
            .listRowBackground(Palette.card)

            Section {
                if let support = core.config.legal.support {
                    tapRow(T("profile.support"), value: nil, symbol: "arrow.up.right") { openURL(support) }
                }
                tapRow(T("profile.privacy"), value: nil, symbol: "arrow.up.right") { openURL(core.config.legal.privacy) }
                tapRow(T("profile.terms"), value: nil, symbol: "arrow.up.right") { openURL(core.config.legal.terms) }
            } header: {
                Text(T("profile.legal")).textCase(nil)
            } footer: {
                Text(T("profile.local.strong") + " " + T("profile.local.rest") + " " + T("profile.local.detail"))
            }
            .listRowBackground(Palette.card)

            Section {
                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Text(T("profile.deleteAll"))
                        .foregroundStyle(Palette.error)
                }
            }
            .listRowBackground(Palette.card)
        }
        .listStyle(.insetGrouped)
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
                Image(systemName: symbol)
                    .font(.system(.footnote, design: .default, weight: .semibold))
                    .foregroundStyle(Palette.checkLine)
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
            .listRowBackground(Palette.card)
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
            .listRowBackground(Palette.card)
            Section {
                Button(T("settings.aisles.reset")) {
                    order = Aisle.allCases
                    Aisle.saveOrder(order)
                }
            }
            .listRowBackground(Palette.card)
        }
        .environment(\.editMode, .constant(.active))
        .scrollContentBackground(.hidden)
        .screenBg()
        .navigationTitle(T("settings.aisles"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
