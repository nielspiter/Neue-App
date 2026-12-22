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
                        // Ohne Plus nennt schon der Gratis-Stand die offenen Sendungen.
                        if core.purchases.hasAccess {
                            IchZeile(T("me.count.shipments")) { Text(verbatim: "\(shipments.filter(\.isOpen).count)").foregroundStyle(Palette.muted).monospacedDigit() }
                        } else {
                            planRow.padding(.bottom, 10)
                        }
                        IchZeile(T("me.count.returns")) { Text(verbatim: "\(returns.filter { $0.phase != .done }.count)").foregroundStyle(Palette.muted).monospacedDigit() }
                    }
                    IchTeil(T("me.settings")) {
                        IchAuswahl(T("settings.language"), wahl: $language, werte: [""] + AppLang.codes) {
                            $0.isEmpty ? T("settings.language.system") : AppLang.nativeName($0)
                        }
                        IchAuswahl(T("settings.appearance"), wahl: $appearance, werte: [0, 1, 2]) {
                            T(["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"][$0])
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
                .font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
            ProgressView(value: Double(min(open, Ledger.freeOpenShipments)), total: Double(Ledger.freeOpenShipments))
                .tint(open >= Ledger.freeOpenShipments ? Palette.signal : Palette.accent)
            Text(T(open >= Ledger.freeOpenShipments ? "me.plan.full" : "me.plan.free"))
                .font(Typo.text(13, .regular)).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 4)
        .accessibilityElement(children: .contain)
    }

    private func deleteAll() {
        Ledger.deleteAll(in: context)
        Ledger.resetSettings()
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
