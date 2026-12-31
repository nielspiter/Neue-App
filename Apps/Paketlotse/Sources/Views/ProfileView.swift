import SwiftUI
import SwiftData
import StoreKit
import UIKit
import PhotoCore

/// „Ich“: oben wie viele Plätze belegt sind, dann Erinnerungen, darunter Einstellungen, Abo, Datenblatt und Rechtliches.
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
    @AppStorage(LookVariant.storageKey) private var gestaltung = LookVariant.classic.rawValue
    @State private var verwalten = false
    @State private var loeschen = false
    @State private var meldung: Meldung?
    /// In den iPhone-Einstellungen sind Mitteilungen für Pakuno aus: Dann kommt keine Erinnerung, gleich was hier eingeschaltet ist.
    @State private var gesperrt = UserDefaults.standard.bool(forKey: "shotRemindersBlocked")
    @Environment(\.scenePhase) private var phase

    struct Meldung {
        let titel: String
        var text = ""
    }
    @State private var versionTipps = 0

    private var offeneSendungen: Int { shipments.filter(\.isOpen).count }

    var body: some View {
        ScrollViewReader { rolle in
            Unterseite(titel: T("tab.me")) { EmptyView() } inhalt: {
                lage
                if !core.purchases.hasAccess { plusKnopf.padding(.top, Mass.luecke) }
                Linie().padding(.top, Mass.luecke).padding(.bottom, Mass.knopf)
                erinnerungen
                Linie().padding(.vertical, Mass.knopf)
                zeilen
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
        .alert(meldung?.titel ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button { meldung = nil } label: { Text(verbatim: "OK") }
        } message: {
            Text(meldung?.text ?? "")
        }
        .task(id: phase) { await pruefeMitteilungen() }
    }

    private func pruefeMitteilungen() async {
        // Bildschirmfotos zeigen den Hinweis nur mit `-shotRemindersBlocked YES`.
        guard UserDefaults.standard.object(forKey: "shotStage") == nil else { return }
        gesperrt = await Reminders.promise() == .none
    }

    private func wiederherstellen() async {
        let e = await core.purchases.restorePurchases()
        if e == .restored { return meldung = Meldung(titel: T("ich.plusActive")) }
        meldung = Bezahlseite.ergebnis(e).map { Meldung(titel: $0.titel, text: $0.text) }
    }

    // MARK: Oben

    /// Lagezeile und Satz unter dem Titel: belegte Gratis-Plätze und wann einer frei wird, mit Plus nur die Zahlen.
    private var lage: some View {
        let s = Self.stand(sendungen: offeneSendungen, retouren: returns.filter { $0.phase != .done }.count, plus: core.purchases.hasAccess)
        return VStack(alignment: .leading, spacing: 0) {
            LageText(lage: s.lage)
            Text(s.satz).schrift(.unterzeile).foregroundStyle(Palette.neben)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, Mass.eng)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("meLage")
    }

    static func stand(sendungen: Int, retouren: Int, plus: Bool) -> (lage: Lage, satz: String) {
        if plus {
            let teile = [Mehrzahl("start.open", sendungen), Mehrzahl("returns.open", retouren)]
            return (Lage(text: T("ich.plusActive"), haken: true), teile.joined(separator: ", "))
        }
        let offen = T(sendungen == 1 ? "me.lage.shipments.one" : "me.lage.shipments", sendungen, Ledger.freeOpenShipments)
        let zurueck = T(retouren == 1 ? "me.lage.returns.one" : "me.lage.returns", retouren, Ledger.freeOpenReturns)
        return (Lage(text: offen), zurueck + " " + Ledger.platzSatz(offen: sendungen))
    }

    @ViewBuilder
    private var plusKnopf: some View {
        let knopf = Button(T("ich.plus")) { Kasse.shared.offen = true }.accessibilityIdentifier("seePlus")
        if stufe.isAccessibilitySize { knopf.buttonStyle(UmrissStil()) } else { knopf.buttonStyle(KurzStil()) }
    }

    // MARK: Erinnerungen

    /// Ist „Erinnere mich“ aus, bleiben die vier Punkte zu sehen, aber blass und nicht tippbar; die einzelne Wahl bleibt gemerkt.
    private var erinnerungen: some View {
        VStack(alignment: .leading, spacing: 0) {
            SchalterZeile(T("settings.remind.me"), an: $reminders, stil: .stark, linie: false)
                .accessibilityIdentifier("remindMe")
                .onChange(of: reminders) { _, on in
                    Task {
                        if on { _ = await Reminders.requestPermission() }
                        await ReminderPlanner.refresh(shipments: shipments, returns: returns)
                        await pruefeMitteilungen()
                    }
                }
            if reminders, gesperrt { mitteilungenAus }
            ForEach(ReminderPlanner.Kind.allCases) { kind in
                ReminderKindToggle(kind: kind, aktiv: reminders) {
                    Task { await ReminderPlanner.refresh(shipments: shipments, returns: returns) }
                }
                .padding(.leading, 16)
            }
        }
    }

    /// Erinnerungen sind an, aber iOS lässt keine durch: Das steht da, mit dem Weg, es zu ändern.
    private var mitteilungenAus: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("remind.blocked")).schrift(.neben).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            } label: {
                Text(T("add.scan.settings")).underline().schrift(.neben).foregroundStyle(Palette.text).frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("openNotificationSettings")
        }
        .padding(.top, 4)
    }

    // MARK: Zeilen

    private var zeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            AuswahlZeile(T("settings.language"), linie: false, wahl: $language, werte: [""] + AppLang.codes) {
                $0.isEmpty ? T("settings.language.system") : AppLang.nativeName($0)
            }
            AuswahlZeile(T("settings.appearance"), linie: false, wahl: $appearance, werte: [0, 1, 2]) {
                T(["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"][$0])
            }
            // Nur in Testversionen: bisherige oder neue Gestaltung des Starts.
            if LookVariant.isTestBuild {
                AuswahlZeile(T("look.title"), linie: false, wahl: $gestaltung, werte: LookVariant.allCases.map(\.rawValue)) {
                    (LookVariant(rawValue: $0) ?? .classic).title
                }
                .accessibilityIdentifier("me.lookVariant")
            }
            PfeilZeile(T("ich.manage"), linie: false) { verwalten = true }
            PfeilZeile(T("ich.restore"), linie: false) {
                Task { await wiederherstellen() }
            }
            PfeilZeile(T("me.datasheet"), linie: false) { nav.path.append(.datenblatt) }.accessibilityIdentifier("datasheet")
            PfeilZeile(T("ich.policy"), linie: false) { openURL(core.config.legal.privacy) }
            PfeilZeile(T("ich.terms"), linie: false) { openURL(core.config.legal.terms) }
            if let hilfe = core.config.legal.support { PfeilZeile(T("ich.support"), linie: false) { openURL(hilfe) } }
            PfeilZeile(T("ich.delete"), linie: false) { loeschen = true }.accessibilityIdentifier("deleteAll")
        }
    }

    private var fuss: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("me.datasheet.footer") + " " + T("sheet.local.4")).fixedSize(horizontal: false, vertical: true)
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

    private func deleteAll() {
        nav.vergessen()
        // Nicht gelöscht: Dann bleibt auch der Rest, wie er war, und die App sagt es.
        guard Ledger.deleteAll(in: context) else { return }
        nav.path = []
        Ledger.resetSettings()
        Eingang.leeren()
        Task { await ReminderPlanner.loescheAlles() }
        core.resetOnboarding()
    }
}

/// Einzelner Schalter je Erinnerungsart, unter „Erinnere mich“.
private struct ReminderKindToggle: View {
    let kind: ReminderPlanner.Kind
    let aktiv: Bool
    let onChange: () -> Void
    @AppStorage private var on: Bool

    init(kind: ReminderPlanner.Kind, aktiv: Bool, onChange: @escaping () -> Void) {
        self.kind = kind
        self.aktiv = aktiv
        self.onChange = onChange
        _on = AppStorage(wrappedValue: true, kind.key)
    }

    var body: some View {
        // Aus heißt aus: Der Schalter zeigt es, die gemerkte Wahl kommt mit „Erinnere mich“ zurück.
        SchalterZeile(T(kind.titleKey), an: Binding(get: { aktiv && on }, set: { on = $0 }), linie: false, hoehe: 44)
            .disabled(!aktiv)
            .accessibilityLabel(T("settings.remind.me") + " " + T(kind.titleKey))
            .onChange(of: on) { _, _ in onChange() }
    }
}

/// „Was gespeichert wird“: was auf dem iPhone bleibt, was wann hinausgeht und was es nicht gibt.
struct DataSheetView: View {
    private let teile = [
        ("sheet.local.title", ["sheet.local.1", "sheet.local.4", "sheet.local.2", "sheet.local.5", "sheet.local.3"]),
        ("sheet.out.title", ["sheet.out.1"]),
        ("sheet.never.title", ["sheet.never.1", "sheet.never.2", "sheet.never.3"])
    ]

    var body: some View {
        Unterseite(titel: T("me.datasheet")) { EmptyView() } inhalt: {
            ForEach(teile, id: \.0) { titel, saetze in
                VStack(alignment: .leading, spacing: Mass.knopf) {
                    Text(T(titel)).schrift(.unterzeile).foregroundStyle(Palette.neben)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(saetze, id: \.self) { satz in
                        Text(T(satz)).schrift(.zeile).foregroundStyle(Palette.text)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Mass.luecke)
            }
        }
    }
}
