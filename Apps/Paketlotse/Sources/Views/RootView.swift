import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: drei Reiter mit eigener Leiste (`Leiste`), „Ich“ über das Personen-Symbol auf dem Start.
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf mit Foto-Auswertung startet; hier legt das Plus an.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @State private var nav = AppNav()
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @MainActor private static var didSeed = false

    var body: some View {
        Group {
            switch nav.tab {
            case .shipments: ShipmentsView()
            case .pickup: PickupView()
            case .returns: ReturnsView()
            }
        }
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .fullScreenCover(item: $nav.blatt) { blatt in
            switch blatt {
            case .sendung: AddShipmentView()
            case .retoure: ReturnEditor(existing: nil)
            }
        }
        .environment(nav)
        .reviewPrompt(core: core, isBusy: nav.blatt != nil)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in if want { openAdd() } }
        // Verglichen werden die Erinnerungen selbst: Was sie ändert (Termin, Frist, Code, Name, Betrag), plant neu.
        .onChange(of: ReminderPlanner.plans(shipments: shipments, returns: returns)) { _, _ in replan() }
    }

    /// Direkt nach der Begrüßung: gleich hinzufügen.
    private func openAdd() {
        core.wantsImmediateScan = false
        nav.anlegen(shipments: shipments, returns: returns, plus: core.purchases.hasAccess)
    }

    private func start() {
        Ledger.dropAssumedDeadlines(in: context)
        fotoStart(UserDefaults.standard)
        if core.wantsImmediateScan { openAdd() }
        replan()
    }

    /// Startargumente der CI für Bildschirmfotos (`Apps/Paketlotse/screenshots.txt`). Ohne sie passiert hier nichts.
    private func fotoStart(_ werte: UserDefaults) {
        if werte.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: context, art: werte.string(forKey: "demo") ?? "")
        }
        switch werte.string(forKey: "startTab") {
        case "pickup": nav.tab = .pickup
        case "returns": nav.tab = .returns
        case "me": nav.path = [.ich]
        case "sheet": nav.path = [.ich, .datenblatt]
        case "archive": nav.path = [.archiv]
        default: break
        }
        if werte.bool(forKey: "shotAdd") { nav.blatt = .sendung }
        if werte.bool(forKey: "shotReturn") { nav.blatt = .retoure }
        if werte.bool(forKey: "shotUndo") {
            Task { @MainActor in
                // Nach fünf Sekunden verschwindet die Zeile, das Foto braucht länger: immer wieder zeigen.
                while !Task.isCancelled {
                    nav.anbieten(T("pickup.done")) {}
                    try? await Task.sleep(for: .seconds(4))
                }
            }
        }
        // „Alle Daten löschen“ im Betrieb: Das Foto danach muss leere Listen zeigen.
        if werte.bool(forKey: "shotWipe") {
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(700))
                Ledger.deleteAll(in: context)
            }
        }
    }

    private func replan() {
        let s = shipments, r = returns
        Task { await ReminderPlanner.refresh(shipments: s, returns: r) }
    }
}
