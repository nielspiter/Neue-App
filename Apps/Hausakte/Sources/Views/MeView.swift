import SwiftUI
import PhotoCore
import StoreKit

/// „Ich“ als „Datenschutz zuerst“ (Bewertung Claude + Zweitbewerter): oben groß, was wo liegt, darunter wenige
/// Einstellungen (Haushalt, Face ID, Erinnerungen, Sprache) und der sichtbare Preis. Abo, Datenschutz, Hilfe und
/// Rechtliches kommen aus dem Kern (`CoreSettingsView`).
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

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    privacyStamp
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                } header: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("me.meta", store.docs.count, store.upcoming().count).uppercased())
                            .font(Typo.mono(12)).foregroundStyle(Palette.sub)
                        Text(T("tab.me").uppercased()).font(Typo.head(40)).foregroundStyle(Palette.ink)
                    }
                    .textCase(nil)
                }

                Section(T("me.household")) {
                    TextField(T("me.householdName"), text: $household)
                        .font(Typo.text(17))
                        .onSubmit { store.setHousehold(household) }
                        .submitLabel(.done)
                    ForEach(store.people) { person in
                        HStack {
                            Text(person.name).font(Typo.text(17, .semibold))
                            Spacer()
                            Text(T("me.papers", store.count(for: person))).font(Typo.mono(12.5)).foregroundStyle(Palette.sub)
                        }
                    }
                    .onDelete { offsets in
                        offsets.map { store.people[$0] }.forEach(store.removePerson)
                    }
                    Button(T("me.addPerson")) { newPerson = ""; addingPerson = true }
                        .font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                }

                Section(T("me.settings")) {
                    Toggle(isOn: $lock) {
                        Text(T("me.faceID")).font(Typo.text(17))
                    }
                    .disabled(!AppLock.isAvailable && !lock)
                    .onChange(of: lock) { _, on in
                        guard on else { return }
                        Task { if !(await AppLock.unlock()) { lock = false } }
                    }
                    Toggle(isOn: $reminders) {
                        Text(T("me.reminders")).font(Typo.text(17))
                    }
                    .onChange(of: reminders) { _, on in
                        Task {
                            if on { _ = await Reminders.requestPermission() }
                            await ReminderPlanner.refresh(docs: store.docs)
                        }
                    }
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                    } label: {
                        Text(T("settings.language")).font(Typo.text(17))
                    }
                    Picker(selection: $appearance) {
                        Text(T("settings.appearance.system")).tag(0)
                        Text(T("settings.appearance.light")).tag(1)
                        Text(T("settings.appearance.dark")).tag(2)
                    } label: {
                        Text(T("settings.appearance")).font(Typo.text(17))
                    }
                    HStack {
                        Text(T("me.icloud")).font(Typo.text(17))
                        Spacer()
                        Text(T("me.later")).font(Typo.text(14)).foregroundStyle(Palette.sub)
                    }
                }

                Section {
                    Button { core.isPaywallPresented = true } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(T("me.voll")).font(Typo.text(17, .bold)).foregroundStyle(Palette.ink)
                                Text(priceLine).font(Typo.text(15)).foregroundStyle(Palette.ink)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
                        }
                    }
                    .disabled(core.purchases.hasAccess)
                } footer: {
                    Text(core.purchases.hasAccess ? T("me.vollActive") : T("me.freeNote", DocStore.freeDocuments))
                }

                Section {
                    NavigationLink { DataSheetView() } label: { Text(T("me.datasheet")).font(Typo.text(17)) }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert(T("me.addPerson"), isPresented: $addingPerson) {
                TextField(T("me.personName"), text: $newPerson)
                Button(T("common.save")) { store.addPerson(newPerson) }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
        .onAppear { household = store.index.household }
        .onDisappear { if household != store.index.household { store.setHousehold(household) } }
    }

    /// Stempel „Nur auf diesem iPhone“ mit Zahlen; doppelte grüne Linie, leicht schräg wie ein echter Stempel.
    private var privacyStamp: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("me.stamp.title").uppercased()).font(Typo.head(24, .title2)).foregroundStyle(Palette.ok)
            Text(T("me.stamp.body")).font(Typo.text(16)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("me.stamp.ai")).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("me.stamp.stats", store.docs.count).uppercased()).font(Typo.mono(11.5)).foregroundStyle(Palette.sub)
                .padding(.top, 2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().stroke(Palette.ok, lineWidth: 1).padding(3))
        .overlay(Rectangle().stroke(Palette.ok, lineWidth: 1))
        .rotationEffect(.degrees(-0.8))
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }

    private var priceLine: String {
        let yearly = core.purchases.yearly?.displayPrice ?? AppRecipe.config.subscriptions.sampleYearlyPrice.money()
        if let lifetime = core.purchases.lifetime?.displayPrice {
            return T("me.price.both", yearly, lifetime)
        }
        return T("me.price.yearly", yearly)
    }

    private func deleteAll() {
        store.wipe()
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
