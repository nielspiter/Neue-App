import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: belegte Gratis-Plätze oder Plus, Einstellungen, Abo, Datenblatt und Rechtliches, als Zeilen in Gruppen.
/// Nicht `CoreSettingsView`: Deren Datenschutz-Teil beschreibt eine Foto-Auswertung durch einen KI-Dienst, die es hier nicht gibt.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var stufe
    @Query private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @State private var verwalten = false
    @State private var loeschen = false
    @State private var meldung: String?
    @State private var versionTipps = 0

    private var offeneSendungen: Int { shipments.filter(\.isOpen).count }

    var body: some View {
        ScrollViewReader { rolle in
            Unterseite(titel: T("tab.me")) { EmptyView() } inhalt: {
                VStack(alignment: .leading, spacing: 24) {
                    gruppePlaetze
                    gruppeEinstellungen
                    gruppeAbo
                    gruppeRechtliches
                }
                .padding(.top, 24)
                fuss
            }
            // Nur für Bildschirmfotos: `-shotScroll YES` zeigt den unteren Teil.
            .task {
                guard UserDefaults.standard.bool(forKey: "shotScroll") else { return }
                try? await Task.sleep(for: .milliseconds(500))
                rolle.scrollTo("fuss", anchor: .bottom)
            }
        }
        .manageSubscriptionsSheet(isPresented: $verwalten)
        .confirmationDialog(T("ich.delete.title"), isPresented: $loeschen, titleVisibility: .visible) {
            Button(T("ich.delete.confirm"), role: .destructive, action: deleteAll)
        } message: {
            Text(T("ich.delete.message"))
        }
        .alert(meldung ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button { meldung = nil } label: { Text(verbatim: "OK") }
        }
    }

    // MARK: Gruppen

    private var gruppePlaetze: some View {
        VStack(alignment: .leading, spacing: 0) {
            if core.purchases.hasAccess {
                wertZeile(T("ich.plusActive")) { Image(systemName: "checkmark").foregroundStyle(Palette.text) }
                wertZeile(T("me.count.shipments")) { Text(verbatim: "\(offeneSendungen)").foregroundStyle(Palette.neben) }
            } else {
                gratisStand.padding(.bottom, 16)
            }
            wertZeile(T("me.count.returns")) { Text(verbatim: "\(returns.filter { $0.phase != .done }.count)").foregroundStyle(Palette.neben) }
            if !core.purchases.hasAccess { PfeilZeile(T("ich.plus")) { Kasse.shared.offen = true } }
        }
    }

    /// Fünf Felder Klebeband, belegte in Farbe, und wann ein Platz frei wird.
    private var gratisStand: some View {
        let plaetze = Ledger.freeOpenShipments, belegt = min(offeneSendungen, plaetze)
        return VStack(alignment: .leading, spacing: 12) {
            Text(T("me.plan.count", belegt, plaetze)).schrift(.stark).foregroundStyle(Palette.text)
            if !stufe.isAccessibilitySize { Klebeband(felder: plaetze, belegt: belegt) }
            Text(T(belegt >= plaetze ? "me.plan.full" : "me.plan.free")).schrift(.neben).foregroundStyle(Palette.neben)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var gruppeEinstellungen: some View {
        VStack(alignment: .leading, spacing: 0) {
            AuswahlZeile(T("settings.language"), wahl: $language, werte: [""] + AppLang.codes) {
                $0.isEmpty ? T("settings.language.system") : AppLang.nativeName($0)
            }
            AuswahlZeile(T("settings.appearance"), wahl: $appearance, werte: [0, 1, 2]) {
                T(["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"][$0])
            }
            SchalterZeile(T("settings.reminders"), an: $reminders)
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
                    .padding(.leading, 16)
                }
            }
        }
    }

    private var gruppeAbo: some View {
        VStack(alignment: .leading, spacing: 0) {
            PfeilZeile(T("ich.manage")) { verwalten = true }
            PfeilZeile(T("ich.restore")) {
                Task { meldung = await core.purchases.restore() ? T("ich.plusActive") : T("pay.restore.none.title") }
            }
        }
    }

    private var gruppeRechtliches: some View {
        VStack(alignment: .leading, spacing: 0) {
            PfeilZeile(T("me.datasheet")) { nav.path.append(.datenblatt) }.accessibilityIdentifier("datasheet")
            PfeilZeile(T("ich.policy")) { openURL(core.config.legal.privacy) }
            PfeilZeile(T("ich.terms")) { openURL(core.config.legal.terms) }
            if let hilfe = core.config.legal.support { PfeilZeile(T("ich.support")) { openURL(hilfe) } }
            PfeilZeile(T("ich.delete")) { loeschen = true }.accessibilityIdentifier("deleteAll")
            Linie()
        }
    }

    private var fuss: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("me.datasheet.footer") + " " + T("sheet.out.1")).fixedSize(horizontal: false, vertical: true)
            Text(T("ich.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
                .frame(minHeight: 44, alignment: .topLeading)
                .contentShape(Rectangle())
                .onTapGesture {
                    // Testzugang nur in TestFlight und Entwicklung (der Kern sperrt ihn sonst).
                    versionTipps += 1
                    guard versionTipps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                    versionTipps = 0
                    core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                }
        }
        .schrift(.klein)
        .foregroundStyle(Palette.neben)
        .padding(.top, 12)
        .id("fuss")
    }

    private func wertZeile<Wert: View>(_ titel: String, @ViewBuilder wert: () -> Wert) -> some View {
        let rechts = wert()
        return Zeile {
            Text(titel).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            rechts
        }
        .accessibilityElement(children: .combine)
    }

    private func deleteAll() {
        nav.vergessen()
        nav.path = []
        Ledger.deleteAll(in: context)
        Ledger.resetSettings()
        Task { await ReminderPlanner.refresh(shipments: [], returns: []) }
        core.resetOnboarding()
    }
}

/// Einzelner Schalter je Erinnerungsart, unter „Erinnerungen“.
private struct ReminderKindToggle: View {
    let kind: ReminderPlanner.Kind
    let onChange: () -> Void
    @AppStorage private var on: Bool

    init(kind: ReminderPlanner.Kind, onChange: @escaping () -> Void) {
        self.kind = kind
        self.onChange = onChange
        _on = AppStorage(wrappedValue: true, kind.key)
    }

    var body: some View {
        SchalterZeile(T(kind.titleKey), an: $on).onChange(of: on) { _, _ in onChange() }
    }
}

/// „Was gespeichert wird“: was auf dem iPhone bleibt, was wann hinausgeht und was es nicht gibt.
struct DataSheetView: View {
    private let teile = [
        ("sheet.local.title", ["sheet.local.1", "sheet.local.2", "sheet.local.3"]),
        ("sheet.out.title", ["sheet.out.1"]),
        ("sheet.never.title", ["sheet.never.1", "sheet.never.2", "sheet.never.3"])
    ]

    var body: some View {
        Unterseite(titel: T("me.datasheet")) { EmptyView() } inhalt: {
            ForEach(teile, id: \.0) { titel, saetze in
                VStack(alignment: .leading, spacing: 0) {
                    Text(T(titel)).schrift(.unterzeile).foregroundStyle(Palette.neben).padding(.bottom, 12)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(saetze, id: \.self) { satz in
                        Zeile { Text(T(satz)).fixedSize(horizontal: false, vertical: true) }
                    }
                }
                .padding(.top, 32)
            }
        }
    }
}
