import SwiftUI
import SwiftData
import UniformTypeIdentifiers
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
    @Query private var entries: [PlanEntry]
    @Query private var staples: [PantryStaple]
    @AppStorage(AppLanguage.key) private var language = ""
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.metric.rawValue
    @AppStorage(Prefs.householdKey) private var household = 2
    @AppStorage(Prefs.mealsKey) private var mealsRaw = "breakfast,lunch,dinner"
    @AppStorage(AppReset.generationKey) private var generation = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var confirmDelete = false
    @State private var restoring = false
    @State private var restoreNote: String?
    @State private var showManage = false
    @State private var deleteFailed = false
    @State private var backup: DateiTeilen?
    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]
    @State private var picking = false
    @State private var working = false
    @State private var fileTask: Task<Void, Never>?
    @State private var fileNote: String?

    private var weeksPlanned: Int { Set(entries.compactMap { DayKey.date($0.key) }.map { Week.start(of: $0) }).count }

    /// Preis nur, wenn der App Store ihn genannt hat.
    private var plusLine: String {
        if core.purchases.hasAccess { return T("profile.plus.active") }
        guard let yearly = core.purchases.yearly else { return T("profile.plus.noPrice") }
        let days = core.purchases.trialDays(for: yearly)
        return days > 0 ? T("profile.plus.trial", days, yearly.textPrice) : T("profile.plus.price", yearly.textPrice)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FittedTitle(T("home.settings"))
                    .accessibilityAddTraits(.isHeader)
                if !recipes.isEmpty { signs.padding(.top, 14) }
                Text(statsLine)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                kitchen
                general
                subscription
                legal
                line {
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        Text(T("profile.deleteAll"))
                            .foregroundStyle(Palette.error)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 28)
            }
            .font(Typo.body())
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 32)
        }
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
        .fileImporter(isPresented: $picking, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url): importArchive(url)
            case .failure: fileNote = T("backup.failed")
            }
        }
        .alert(T("profile.restoreFile"), isPresented: Binding(get: { fileNote != nil }, set: { if !$0 { fileNote = nil } })) {
            Button(T("common.close"), role: .cancel) { fileNote = nil }
        } message: {
            Text(fileNote ?? "")
        }
        .sheet(item: $backup) { $0.presentationDetents([.medium, .large]) }
        .confirmationDialog(T("profile.deleteAll.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("profile.deleteAll.confirm"), role: .destructive) { deleteAll() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("profile.deleteAll.message"))
        }
    }

    // MARK: Abschnitte

    private var kitchen: some View {
        VStack(alignment: .leading, spacing: 0) {
            head(T("profile.kitchen"))
            line {
                NavigationLink {
                    MealsEditor()
                } label: {
                    opening { row(T("settings.meals"), value: T("settings.meals.value", mealCount)) }
                }
                .buttonStyle(.plain)
            }
            line { householdRow }
            line {
                NavigationLink {
                    StaplesEditor()
                } label: {
                    opening { staplesRow }
                }
                .buttonStyle(.plain)
            }
            line {
                if core.purchases.hasAccess {
                    NavigationLink {
                        AisleOrderView()
                    } label: {
                        opening { row(T("settings.aisles"), value: aisleValue) }
                    }
                    .buttonStyle(.plain)
                } else {
                    tapRow(T("settings.aisles"), value: T("settings.withPlus"), symbol: "lock") {
                        nav.presentPaywall(core)
                    }
                }
            }
        }
    }

    private var general: some View {
        VStack(alignment: .leading, spacing: 0) {
            head(T("profile.general"))
            line {
                choice(T("settings.language")) {
                    Picker(T("settings.language"), selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLanguage.codes, id: \.self) { Text(AppLanguage.nativeName($0)).tag($0) }
                    }
                }
            }
            line {
                choice(T("settings.units")) {
                    Picker(T("settings.units"), selection: $units) {
                        Text(T("units.metric")).tag(UnitSystem.metric.rawValue)
                        Text(T("units.us")).tag(UnitSystem.us.rawValue)
                    }
                }
            }
            if !recipes.isEmpty {
                line {
                    Button { exportAll() } label: {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("profile.export"))
                                    .foregroundStyle(Palette.ink)
                                Text(T("profile.export.sub"))
                                    .font(Typo.small())
                                    .foregroundStyle(Palette.sub)
                            }
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            rowSymbol("square.and.arrow.up")
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                line { fileRow("profile.backup", sub: "profile.backup.sub", symbol: "archivebox") { exportArchive() } }
            }
            line { fileRow("profile.restoreFile", sub: "profile.restoreFile.sub", symbol: "square.and.arrow.down") { picking = true } }
            if working {
                line {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(T("backup.busy"))
                            .foregroundStyle(Palette.ink)
                        Spacer(minLength: 8)
                        if let running = fileTask {
                            Button { running.cancel() } label: {
                                Text(T("common.cancel"))
                                    .foregroundStyle(Palette.ink)
                                    .frame(minWidth: 88, minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(minHeight: 44)
                }
            }
            if LookVariant.isTestBuild {
                line {
                    choice(T("look.title")) {
                        Picker(T("look.title"), selection: $lookRaw) {
                            ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                        }
                        .accessibilityIdentifier("profile.lookVariant")
                    }
                }
            }
        }
    }

    private func fileRow(_ title: String, sub: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T(title))
                        .foregroundStyle(Palette.ink)
                    Text(T(sub))
                        .font(Typo.small())
                        .foregroundStyle(Palette.sub)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                rowSymbol(symbol)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(working)
    }

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 0) {
            head(T("profile.subscription"))
            line {
                if core.purchases.hasAccess {
                    plusRow
                } else {
                    Button { nav.presentPaywall(core) } label: { opening { plusRow } }
                        .buttonStyle(.plain)
                }
            }
            line {
                Button {
                    guard !restoring else { return }
                    restoring = true
                    Task { await restore() }
                } label: {
                    HStack {
                        Text(T("profile.restore"))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        if restoring { ProgressView() }
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(restoring)
            }
            if core.purchases.hasAccess {
                line {
                    tapRow(T("profile.manage"), value: nil, symbol: "chevron.right") { showManage = true }
                }
            }
            Hairline()
            small(T("profile.subscription.footer"))
        }
    }

    private var legal: some View {
        VStack(alignment: .leading, spacing: 0) {
            head(T("profile.legal"))
            if let support = core.config.legal.support {
                line { tapRow(T("profile.support"), value: nil, symbol: "arrow.up.right") { openURL(support) } }
            }
            line { tapRow(T("profile.privacy"), value: nil, symbol: "arrow.up.right") { openURL(core.config.legal.privacy) } }
            line { tapRow(T("profile.terms"), value: nil, symbol: "arrow.up.right") { openURL(core.config.legal.terms) } }
            Hairline()
            small(T("profile.local.strong") + " " + T("profile.local.rest") + " " + T("profile.local.detail"))
        }
    }

    // MARK: Zeilen

    /// Eine Zeile: feine Linie, Inhalt über die ganze Breite.
    private func line<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            content()
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.vertical, 5)
        }
    }

    /// Inhalt mit Pfeil nach rechts.
    private func opening<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: 8) {
            content().frame(maxWidth: .infinity, alignment: .leading)
            rowSymbol("chevron.right")
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    /// Auswahl als Menü, der Wert rechts an der Kante.
    private func choice<Auswahl: View>(_ title: String, @ViewBuilder menu: @escaping () -> Auswahl) -> some View {
        Adaptive(spacing: 4) {
            Text(title)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .accessibilityHidden(true)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 12) }
            menu()
                .pickerStyle(.menu)
                .labelsHidden()
                .tint(Palette.sub)
                .padding(.horizontal, -12)
        }
    }

    private func small(_ text: String) -> some View {
        Text(text)
            .font(Typo.small())
            .foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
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
            .padding(.top, 28)
            .padding(.bottom, 6)
    }

    /// Bis zu fünf eigene Rezepte (die neuesten) als Kacheln.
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
            Text(T("settings.household.title"))
                .foregroundStyle(Palette.ink)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
            MengenWahl(TN("settings.people", household), less: T("settings.people.less"), more: T("settings.people.more"),
                       canLess: household > 1, canMore: household < 12, stretch: typeSize.isAccessibilitySize,
                       onLess: { household -= 1 }, onMore: { household += 1 })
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
            if typeSize.isAccessibilitySize {
                GrosseZeile(title)
            } else {
                Text(title)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 12)
            }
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
            .frame(minHeight: 44)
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

    /// Alle Rezepte als Textdatei teilen (in Dateien sichern, verschicken).
    private func exportAll() {
        Haptics.tick()
        do {
            backup = DateiTeilen(url: try RecipeBackup.file(recipes))
        } catch {
            deleteFailed = true
        }
    }

    /// Rezepte mit Fotos und Kochbüchern als eine Datei teilen.
    @MainActor
    private func exportArchive() {
        guard !working else { return }
        Haptics.tick()
        working = true
        let archive = RecipeArchiveFile.snapshot(recipes: recipes, books: cookbooks)
        let now: Date = CoreClock.now
        Task { @MainActor in
            do {
                let url = try await Task.detached { try RecipeArchiveFile.write(archive, now: now) }.value
                backup = DateiTeilen(url: url)
            } catch {
                deleteFailed = true
            }
            working = false
        }
    }

    /// Sicherung einlesen. Abbrechen geht, solange die Datei gelesen wird; gespeichert wird in einem Zug.
    @MainActor
    private func importArchive(_ url: URL) {
        guard !working else { return }
        working = true
        fileTask = Task { @MainActor in
            let read = await Task.detached { () -> Result<RecipeArchive, any Error> in
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                return Result { try RecipeArchiveFile.read(try Data(contentsOf: url)) }
            }.value
            if !Task.isCancelled {
                do {
                    let outcome = try RecipeArchiveFile.merge(try read.get(), into: context)
                    fileNote = T("backup.done", outcome.added, outcome.kept)
                    Haptics.success()
                } catch {
                    fileNote = T("backup.failed")
                }
            }
            working = false
            fileTask = nil
        }
    }

    /// Löscht alles, was die App auf dem iPhone abgelegt hat, und beginnt wieder beim Fragebogen.
    private func deleteAll() {
        do {
            try wipe(PlanEntry.self)
            try wipe(ShoppingCheck.self)
            try wipe(ShoppingExtra.self)
            try wipe(ShoppingRecipe.self)
            try wipe(PantryStaple.self)
            try wipe(SavedRecipe.self)
            try wipe(Cookbook.self)
            try context.save()
        } catch {
            context.rollback()
            deleteFailed = true
            return
        }
        CookTimers.shared.stopAll()
        AppReset.clearDefaults()
        URLCache.shared.removeAllCachedResponses()
        RecipeBackup.removeFiles()
        Haptics.success()
        core.resetOnboarding()
        generation += 1
    }

    private func wipe<Item: PersistentModel>(_ type: Item.Type) throws {
        for item in try context.fetch(FetchDescriptor<Item>()) { context.delete(item) }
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
