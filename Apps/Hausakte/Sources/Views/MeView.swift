import SwiftUI
import PhotoCore
import StoreKit

/// „Ich“ im Stil „Klammer“: oben die Hauptkarte mit der großen Zahl der genutzten Gratis-Papiere, Fortschrittsbalken
/// und „Voll“ mit Preis, darunter „Nur auf diesem iPhone“, Haushalt und wenige Einstellungen (Face ID, Erinnerungen,
/// Sprache, Aussehen). Abo, Datenschutz, Hilfe und Rechtliches kommen aus dem Kern (`CoreSettingsView`).
struct MeView: View {
    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.lockKey) private var lock = false
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @State private var household = ""
    @State private var newPerson = ""
    @State private var addingPerson = false
    @State private var exporting = false
    @State private var exported: SharedFile?
    @State private var exportFailed = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    usageHero
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 10, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    privacyStamp
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } header: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center) {
                            Text(T("tab.me")).font(Typo.title).foregroundStyle(Palette.ink)
                                .accessibilityAddTraits(.isHeader)
                            Spacer()
                        }
                        Text(T("me.meta", store.docs.count, store.upcoming().count))
                            .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    }
                    .textCase(nil)
                    .padding(.bottom, 8)
                } footer: {
                    Text(core.purchases.hasAccess ? T("me.vollActive") : T("me.freeNote", DocStore.freeDocuments))
                }

                Section {
                    TextField(T("me.householdName"), text: $household)
                        .font(Typo.text(17))
                        .onSubmit { store.setHousehold(household) }
                        .submitLabel(.done)
                        .listRowBackground(Palette.card)
                    ForEach(store.people) { person in
                        HStack(spacing: 12) {
                            Text(String(person.name.prefix(1)).uppercased())
                                .font(Typo.text(15, .semibold)).foregroundStyle(Palette.quiet)
                                .frame(width: 32, height: 32)
                                .background(Palette.surface, in: Circle())
                                .accessibilityHidden(true)
                            Text(person.name).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                            Spacer()
                            Text(T("me.papers", store.count(for: person))).font(Typo.text(14, .regular, .subheadline))
                                .foregroundStyle(Palette.sub)
                        }
                        .listRowBackground(Palette.card)
                    }
                    .onDelete { offsets in
                        offsets.map { store.people[$0] }.forEach(store.removePerson)
                    }
                    Button(T("me.addPerson")) { newPerson = ""; addingPerson = true }
                        .font(Typo.text(16, .semibold)).foregroundStyle(Palette.quiet)
                        .listRowBackground(Palette.card)
                } header: {
                    sectionTitle(T("me.household"))
                }

                Section {
                    Toggle(isOn: $lock) {
                        Text(T("me.faceID")).font(Typo.text(17))
                    }
                    .disabled(!AppLock.isAvailable && !lock)
                    .onChange(of: lock) { _, on in
                        guard on else { return }
                        Task { if !(await AppLock.unlock()) { lock = false } }
                    }
                    .listRowBackground(Palette.card)
                    Toggle(isOn: $reminders) {
                        Text(T("me.reminders")).font(Typo.text(17))
                    }
                    .onChange(of: reminders) { _, on in
                        Task {
                            if on { await ReminderPlanner.askAndPlan(store: store) } else { await ReminderPlanner.refresh(docs: store.docs) }
                        }
                    }
                    .listRowBackground(Palette.card)
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                    } label: {
                        Text(T("settings.language")).font(Typo.text(17))
                    }
                    .listRowBackground(Palette.card)
                    Picker(selection: $appearance) {
                        Text(T("settings.appearance.system")).tag(0)
                        Text(T("settings.appearance.light")).tag(1)
                        Text(T("settings.appearance.dark")).tag(2)
                    } label: {
                        Text(T("settings.appearance")).font(Typo.text(17))
                    }
                    .listRowBackground(Palette.card)
                } header: {
                    sectionTitle(T("me.settings"))
                }

                Section {
                    exportRow.listRowBackground(Palette.card)
                    NavigationLink { DataSheetView() } label: { Text(T("me.datasheet")).font(Typo.text(17)) }
                        .listRowBackground(Palette.card)
                }
            }
            .tint(Palette.ok)
            .scrollContentBackground(.hidden)
            .background(Palette.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $exported, onDismiss: ArchiveExport.clear) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
            .alert(T("me.export.failed"), isPresented: $exportFailed) { Button(T("common.close"), role: .cancel) {} }
            .alert(T("me.addPerson"), isPresented: $addingPerson) {
                TextField(T("me.personName"), text: $newPerson)
                Button(T("common.save")) { store.addPerson(newPerson) }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
        .onAppear {
            household = store.index.household
            // Nur für Bildschirmfotos der CI: Export mit der Beispiel-Akte auslösen.
            if UserDefaults.standard.string(forKey: "shotScreen") == "export", UserDefaults.standard.bool(forKey: "seedDemo") { exportAll() }
        }
        .onDisappear { if household != store.index.household { store.setHousehold(household) } }
    }

    private var exportRow: some View {
        Button(action: exportAll) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("me.export")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    Text(exporting ? T("me.export.working") : T("me.export.detail"))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                if exporting {
                    ProgressView()
                } else {
                    Image(systemName: "square.and.arrow.up").foregroundStyle(Palette.quiet)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(exporting || store.docs.isEmpty)
        .accessibilityIdentifier("exportAll")
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(Typo.section).foregroundStyle(Palette.ink).textCase(nil)
    }

    /// Hauptkarte: große Zahl der abgelegten Papiere von den Gratis-Papieren, Balken, „Voll“ mit Preis.
    private var usageHero: some View {
        let used = store.docs.count
        let free = DocStore.freeDocuments
        let fraction = CGFloat(min(Double(used) / Double(max(free, 1)), 1))
        let full = core.purchases.hasAccess
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("\(used)").font(Typo.hero(64)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(full ? T("me.papers", used) : T("me.freeUsed", free))
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !full {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Palette.surface)
                        Capsule().fill(Palette.ink).frame(width: geo.size.width * fraction)
                    }
                }
                .frame(height: 8)
                .accessibilityHidden(true)
            }
            Button { core.isPaywallPresented = true } label: {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppBrand.displayName + " " + T("me.voll")).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                        Text(full ? T("me.vollActive") : priceLine).font(Typo.text(13, .regular, .footnote))
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if !full {
                        Text(T("me.view")).font(Typo.text(16, .semibold)).foregroundStyle(Palette.quiet)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(full)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
    }

    /// Karte „Nur auf diesem iPhone“ mit Zahlen (grünes Schild als Akzent).
    private var privacyStamp: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(T("me.stamp.title"), systemImage: "checkmark.shield")
                .font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ok)
            Text(T("me.stamp.body")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("me.stamp.stats", store.docs.count)).font(Typo.text(12.5, .regular, .caption)).foregroundStyle(Palette.sub)
                .padding(.top, 2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
        .accessibilityElement(children: .combine)
    }

    private var priceLine: String {
        let yearly = core.purchases.yearly?.displayPrice ?? AppRecipe.config.subscriptions.sampleYearlyPrice.money()
        if let lifetime = core.purchases.lifetime?.displayPrice {
            return T("me.price.both", yearly, lifetime)
        }
        return T("me.price.yearly", yearly)
    }

    /// Alle Papiere als ZIP packen (im Hintergrund) und das Teilen-Menü öffnen. Auch ohne Abo: Es sind Ihre Papiere.
    private func exportAll() {
        let docs = store.docs, people = store.people, root = store.root
        exporting = true
        Task {
            let url = await Task.detached(priority: .userInitiated) {
                try? ArchiveExport.build(docs: docs, people: people) { root.appendingPathComponent($0.fileName) }
            }.value
            exporting = false
            if let url { exported = SharedFile(url: url) } else { exportFailed = true }
        }
    }

    private func deleteAll() {
        store.wipe()
        ArchiveExport.clear()
        ScanInbox.clear()
        Task { await ReminderPlanner.refresh(docs: []) }
    }
}

/// Datenblatt der App (SOLL.md 10): was auf dem iPhone gespeichert wird und was hinausgeht.
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("sheet.local.title")) {
                Text(T("sheet.local.1"))
                Text(T("sheet.local.2"))
                Text(T("sheet.local.3"))
            }
            Section(T("sheet.out.title")) {
                Text(T("sheet.out.1"))
                Text(T("sheet.out.3"))
                Text(T("sheet.out.2"))
            }
            Section(T("sheet.never.title")) {
                Text(T("sheet.never.1"))
            }
        }
        .font(Typo.text(16))
        .navigationTitle(T("me.datasheet"))
    }
}
