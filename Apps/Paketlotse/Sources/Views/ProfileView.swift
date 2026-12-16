import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Zahlen, Einstellungen (Sprache, Erinnerungen, Aussehen), Datenblatt; Abo, Datenschutz, Hilfe und Rechtliches
/// kommen aus dem Kern (`CoreSettingsView`).
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    HStack {
                        stat(shipments.filter(\.isOpen).count, T("me.open"))
                        stat(shipments.filter { !$0.isOpen }.count, T("me.delivered"))
                        stat(returns.filter { $0.phase != .done }.count, T("me.returns"))
                    }
                    .padding(.vertical, 6)
                    if !core.purchases.hasAccess { planRow }
                } header: {
                    Text(T("tab.me")).font(.largeTitle.weight(.heavy)).foregroundStyle(.primary).textCase(nil)
                }

                Section(T("me.settings")) {
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                    } label: {
                        Label(T("settings.language"), systemImage: "character.bubble")
                    }
                    Toggle(isOn: $reminders) {
                        Label(T("settings.reminders"), systemImage: "bell")
                    }
                    .onChange(of: reminders) { _, on in
                        Task {
                            if on { _ = await Reminders.requestPermission() }
                            await ReminderPlanner.refresh(shipments: shipments, returns: returns)
                        }
                    }
                    if reminders {
                        ForEach(ReminderPlanner.Kind.allCases) { kind in
                            ReminderKindToggle(kind: kind) {
                                Task { await ReminderPlanner.refresh(shipments: shipments, returns: returns) }
                            }
                        }
                    }
                    Picker(selection: $appearance) {
                        Text(T("settings.appearance.system")).tag(0)
                        Text(T("settings.appearance.light")).tag(1)
                        Text(T("settings.appearance.dark")).tag(2)
                    } label: {
                        Label(T("settings.appearance"), systemImage: "moon")
                    }
                }

                Section {
                    NavigationLink { DataSheetView() } label: {
                        Label(T("me.datasheet"), systemImage: "list.bullet.rectangle")
                    }
                } footer: {
                    Text(T("me.datasheet.footer"))
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Gratis-Stand in Klartext (Astra Runde 1, Punkt 6): „4 von 5 aktiven Sendungen“, wann ein Platz frei wird, „Plus ansehen“.
    private var planRow: some View {
        let open = shipments.filter(\.isOpen).count
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("me.plan.count", min(open, Ledger.freeOpenShipments), Ledger.freeOpenShipments))
                .font(Typo.text(16, .semibold, .headline)).foregroundStyle(Palette.ink)
            ProgressView(value: Double(min(open, Ledger.freeOpenShipments)), total: Double(Ledger.freeOpenShipments))
                .tint(open >= Ledger.freeOpenShipments ? Palette.signal : Palette.accent)
            Text(T(open >= Ledger.freeOpenShipments ? "me.plan.full" : "me.plan.free"))
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            Button(T("me.plan.see")) { core.isPaywallPresented = true }
                .font(Typo.text(15, .semibold, .subheadline))
                .foregroundStyle(Palette.accent)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .contain)
    }

    private func stat(_ n: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(n)").font(.system(size: 28, weight: .heavy)).foregroundStyle(Palette.accent)
            Text(label).font(.caption).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func deleteAll() {
        try? context.delete(model: Shipment.self)
        try? context.delete(model: ReturnCase.self)
        try? context.save()
        Task { await ReminderPlanner.refresh(shipments: [], returns: []) }
    }
}

/// Einzelner Schalter je Erinnerungsart, eingerückt unter „Erinnerungen“.
struct ReminderKindToggle: View {
    let kind: ReminderPlanner.Kind
    let onChange: () -> Void
    @AppStorage private var on: Bool

    init(kind: ReminderPlanner.Kind, onChange: @escaping () -> Void) {
        self.kind = kind
        self.onChange = onChange
        _on = AppStorage(wrappedValue: true, kind.key)
    }

    var body: some View {
        Toggle(T(kind.titleKey), isOn: $on)
            .font(Typo.text(15, .regular, .subheadline))
            .padding(.leading, 28)
            .onChange(of: on) { _, _ in onChange() }
    }
}

/// Datenblatt der App (SOLL.md 8): was auf dem iPhone gespeichert wird und was wann hinausgeht.
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("sheet.local.title")) {
                row("iphone", T("sheet.local.1"))
                row("camera", T("sheet.local.2"))
                row("bell", T("sheet.local.3"))
            }
            Section(T("sheet.out.title")) {
                row("safari", T("sheet.out.1"))
                row("arrow.triangle.2.circlepath", T("sheet.out.2"))
            }
            Section(T("sheet.never.title")) {
                row("person.crop.circle.badge.xmark", T("sheet.never.1"))
                row("megaphone", T("sheet.never.2"))
                row("envelope", T("sheet.never.3"))
            }
        }
        .navigationTitle(T("me.datasheet"))
    }

    private func row(_ symbol: String, _ text: String) -> some View {
        Label { Text(text).font(.subheadline) } icon: { Image(systemName: symbol).foregroundStyle(Palette.accent) }
    }
}
