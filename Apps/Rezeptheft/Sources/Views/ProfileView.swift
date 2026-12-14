import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil (Entwurf Profil-A1), oben rechts auf Start: Zahlen, Allgemein, Plan & Einkauf, Abo, Rechtliches.
/// Eigener Aufbau statt `CoreSettingsView`, weil dessen Datenschutz-Block von einem KI-Dienst spricht; diese App hat keinen.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query private var recipes: [SavedRecipe]
    @Query private var cookbooks: [Cookbook]
    @Query private var entries: [PlanEntry]
    @Query private var staples: [PantryStaple]
    @AppStorage(AppLanguage.key) private var language = ""
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.metric.rawValue
    @AppStorage(Prefs.householdKey) private var household = 2
    @AppStorage(Prefs.mealsKey) private var mealsRaw = "breakfast,lunch,dinner"
    @State private var confirmDelete = false
    @State private var restoring = false

    private var weeksPlanned: Int { Set(entries.map { Week.start(of: $0.day) }).count }

    private var yearlyPrice: String {
        core.purchases.yearly?.displayPrice
            ?? core.config.subscriptions.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLanguage.locale))
    }

    var body: some View {
        List {
            Section {
                stats
            } header: {
                Text(T("profile.title"))
                    .font(.heft(.largeTitle))
                    .foregroundStyle(Palette.ink)
                    .textCase(nil)
                    .padding(.bottom, 6)
            }
            .listRowBackground(Palette.card)

            Section {
                Picker(selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLanguage.codes, id: \.self) { Text(AppLanguage.nativeName($0)).tag($0) }
                } label: {
                    Label(T("settings.language"), systemImage: "globe")
                }
                Picker(selection: $units) {
                    Text(T("units.metric")).tag(UnitSystem.metric.rawValue)
                    Text(T("units.us")).tag(UnitSystem.us.rawValue)
                } label: {
                    Label(T("settings.units"), systemImage: "ruler")
                }
                Stepper(value: $household, in: 1...12) {
                    Label(T("settings.household", household), systemImage: "person.2")
                }
            } header: {
                Text(T("profile.general"))
            }
            .listRowBackground(Palette.card)

            Section {
                NavigationLink {
                    MealsEditor()
                } label: {
                    row(T("settings.meals"), symbol: "calendar", value: T("settings.meals.value", mealCount))
                }
                NavigationLink {
                    StaplesEditor()
                } label: {
                    row(T("shop.staples.title"), symbol: "archivebox", value: T("settings.staples.value", staples.count))
                }
                if core.purchases.hasAccess {
                    NavigationLink {
                        AisleOrderView()
                    } label: {
                        row(T("settings.aisles"), symbol: "list.bullet", value: aisleValue)
                    }
                } else {
                    Button {
                        nav.presentPaywall(core)
                    } label: {
                        HStack {
                            row(T("settings.aisles"), symbol: "list.bullet", value: nil)
                            PlusBadge()
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text(T("profile.planShop"))
            }
            .listRowBackground(Palette.card)

            Section {
                plusCard
                Button {
                    guard !restoring else { return }
                    restoring = true
                    Task {
                        _ = await core.purchases.restore()
                        restoring = false
                    }
                } label: {
                    Label(T("profile.restore"), systemImage: "arrow.clockwise")
                }
                .disabled(restoring)
                Button {
                    if let url = URL(string: "https://apps.apple.com/account/subscriptions") { openURL(url) }
                } label: {
                    Label(T("profile.manage"), systemImage: "creditcard")
                }
            } header: {
                Text(T("profile.subscription"))
            } footer: {
                Text(T("profile.subscription.footer"))
            }
            .listRowBackground(Palette.card)

            Section {
                Button {
                    openURL(core.config.legal.privacy)
                } label: {
                    Label(T("profile.privacy"), systemImage: "hand.raised")
                }
                Button {
                    openURL(core.config.legal.terms)
                } label: {
                    Label(T("profile.terms"), systemImage: "doc.text")
                }
                if let support = core.config.legal.support {
                    Button {
                        openURL(support)
                    } label: {
                        Label(T("profile.support"), systemImage: "questionmark.circle")
                    }
                }
                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Label(T("profile.deleteAll"), systemImage: "trash")
                }
            } header: {
                Text(T("profile.legal"))
            } footer: {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Image(systemName: "checkmark.shield")
                            .foregroundStyle(Palette.basil)
                        (Text(T("profile.local.strong")).fontWeight(.semibold).foregroundColor(Palette.basil)
                            + Text(" " + T("profile.local.rest")))
                            .font(.subheadline)
                    }
                    Text(T("profile.local.detail"))
                        .font(.footnote)
                }
                .padding(.top, 8)
            }
            .listRowBackground(Palette.card)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationBarTitleDisplayMode(.inline)
        .tint(Palette.tomato)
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

    private var stats: some View {
        HStack(spacing: 0) {
            stat(recipes.count, T("profile.stat.recipes"))
            Rectangle().fill(Palette.line).frame(width: 1, height: 44)
            stat(cookbooks.count, T("profile.stat.books"))
            Rectangle().fill(Palette.line).frame(width: 1, height: 44)
            stat(weeksPlanned, T("profile.stat.weeks"))
        }
        .padding(.vertical, 8)
    }

    private func stat(_ n: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(n)")
                .font(.system(size: 32, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)
            Text(label)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func row(_ title: String, symbol: String, value: String?) -> some View {
        HStack {
            Label(title, systemImage: symbol)
                .foregroundStyle(Palette.ink)
            Spacer(minLength: 8)
            if let value {
                Text(value).foregroundStyle(Palette.muted)
            }
        }
    }

    private var plusCard: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("paywall.headline"))
                    .font(.heft(.title3))
                    .foregroundStyle(Palette.ink)
                Text(core.purchases.hasAccess ? T("profile.plus.active") : T("profile.plus.price", yearlyPrice))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if core.purchases.hasAccess {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title2)
                    .foregroundStyle(Palette.basil)
            } else {
                Button(T("profile.plus.see")) { nav.presentPaywall(core) }
                    .buttonStyle(OutlineButtonStyle(tint: Palette.tomato))
            }
        }
        .padding(.vertical, 6)
    }

    private func deleteAll() {
        try? context.delete(model: PlanEntry.self)
        try? context.delete(model: ShoppingCheck.self)
        try? context.delete(model: ShoppingExtra.self)
        try? context.delete(model: PantryStaple.self)
        try? context.delete(model: SavedRecipe.self)
        try? context.delete(model: Cookbook.self)
        try? context.save()
        Haptics.success()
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
                        Label(meal.title, systemImage: meal.symbol)
                    }
                }
            } footer: {
                Text(T("settings.meals.footer"))
            }
            .listRowBackground(Palette.card)
        }
        .tint(Palette.basil)
        .scrollContentBackground(.hidden)
        .paperBackground()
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
                    Label(aisle.title, systemImage: aisle.symbol)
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
        .paperBackground()
        .navigationTitle(T("settings.aisles"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
