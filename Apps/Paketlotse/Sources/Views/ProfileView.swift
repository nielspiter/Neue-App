import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Zahlen, Einstellungen (Sprache, Erinnerungen, Aussehen), Datenblatt, Abo und Rechtliches (`IchAllgemein`).
/// Nicht `CoreSettingsView`: Deren Datenschutz-Teil beschreibt eine Foto-Auswertung durch einen KI-Dienst, die es hier nicht gibt.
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
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    Text(T("tab.me")).font(Typo.head(32)).foregroundStyle(Palette.ink).padding(.top, 22)
                        .accessibilityAddTraits(.isHeader)
                    IchTeil {
                        IchZeile(T("me.count.shipments")) { Text("\(shipments.filter(\.isOpen).count)").foregroundStyle(Palette.muted) }
                        IchZeile(T("me.count.returns")) { Text("\(returns.filter { $0.phase != .done }.count)").foregroundStyle(Palette.muted) }
                        if !core.purchases.hasAccess { planRow.padding(.top, 14) }
                    }
                    IchTeil(T("me.settings")) {
                        IchZeile(T("settings.language")) {
                            Picker(T("settings.language"), selection: $language) {
                                Text(T("settings.language.system")).tag("")
                                ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                            }
                            .labelsHidden()
                        }
                        IchZeile(T("settings.appearance")) {
                            Picker(T("settings.appearance"), selection: $appearance) {
                                Text(T("settings.appearance.system")).tag(0)
                                Text(T("settings.appearance.light")).tag(1)
                                Text(T("settings.appearance.dark")).tag(2)
                            }
                            .labelsHidden()
                        }
                        IchZeile(T("settings.reminders")) { Toggle(T("settings.reminders"), isOn: $reminders).labelsHidden() }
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
                    }
                    IchTeil {
                        NavigationLink { DataSheetView() } label: { IchPfeilZeile(titel: T("me.datasheet")) }.buttonStyle(.plain)
                    }
                    IchAllgemein(datenschutz: T("me.datasheet.footer") + " " + T("sheet.out.1"), onAllesLoeschen: deleteAll)
                }
                .padding(.horizontal, 16).padding(.bottom, 24)
            }
            .tint(Palette.accent)
            .background(Palette.paper)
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
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .contain)
    }

    private func deleteAll() {
        try? context.delete(model: Shipment.self)
        try? context.delete(model: ReturnCase.self)
        try? context.save()
        Task { await ReminderPlanner.refresh(shipments: [], returns: []) }
    }
}

/// Einzelner Schalter je Erinnerungsart, unter „Erinnerungen“.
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
        IchZeile(T(kind.titleKey)) { Toggle(T(kind.titleKey), isOn: $on).labelsHidden() }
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
