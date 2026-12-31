import SwiftUI
import SwiftData
import Combine
import UIKit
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
    @Environment(\.scenePhase) private var phase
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
        .fullScreenCover(item: $nav.blatt, onDismiss: { nav.blattGeschlossen() }) { blatt in
            switch blatt {
            case .sendung: AddShipmentView()
            case .retoure: ReturnEditor(existing: nil)
            }
        }
        .environment(nav)
        .modifier(TagWechsel(nav: nav))
        .meldetNichtGesichert()
        .reviewPrompt(core: core, isBusy: nav.blatt != nil)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in if want { openAdd() } }
        .onChange(of: phase) { _, neu in if neu == .active { geteiltes() } }
        // Wieder ein Platz frei oder Plus: Liegengebliebenes rückt nach, und „Teilen“ kennt die freien Plätze.
        .onChange(of: shipments.filter(\.isOpen).count) { _, _ in geteiltes() }
        .onChange(of: core.purchases.hasAccess) { _, _ in geteiltes() }
        // Verglichen werden die Erinnerungen selbst: Was sie ändert (Termin, Frist, Code, Name, Betrag), plant neu.
        .onChange(of: ReminderPlanner.plans(shipments: shipments, returns: returns)) { _, _ in fragenUndPlanen() }
    }

    /// Direkt nach der Begrüßung: gleich hinzufügen.
    private func openAdd() {
        core.wantsImmediateScan = false
        nav.anlegen(shipments: shipments, returns: returns, plus: core.purchases.hasAccess)
    }

    private func start() {
        Ledger.dropAssumedDeadlines(in: context)
        fotoStart(UserDefaults.standard)
        geteiltes()
        if core.wantsImmediateScan { openAdd() }
        replan()
    }

    /// Über „Teilen“ abgelegte Nummern übernehmen und zurückmelden, wie viel noch hineinpasst. Bildschirmfotos bleiben davon unberührt.
    private func geteiltes() {
        guard UserDefaults.standard.object(forKey: "shotStage") == nil else { return }
        let plus = core.purchases.hasAccess
        if !Ledger.uebernimmGeteiltes(in: context, plus: plus).isEmpty, nav.blatt == nil {
            nav.tab = .shipments
            nav.path = []
        }
        let offen = ((try? context.fetch(FetchDescriptor<Shipment>())) ?? []).filter(\.isOpen).count
        Eingang.melden(frei: Ledger.freiePlaetze(offen: offen, plus: plus), sprache: AppLang.choice)
    }

    /// Startargumente der CI für Bildschirmfotos (`Apps/Paketlotse/screenshots.txt`). Ohne sie passiert hier nichts.
    private func fotoStart(_ werte: UserDefaults) {
        if werte.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: context, art: werte.string(forKey: "demo") ?? "", retouren: werte.string(forKey: "demoReturns") ?? "",
                          code: werte.string(forKey: "demoCode") ?? "")
        }
        switch werte.string(forKey: "startTab") {
        case "pickup": nav.tab = .pickup
        case "returns": nav.tab = .returns
        case "me": nav.path = [.ich]
        case "sheet": nav.path = [.ich, .datenblatt]
        case "archive": nav.path = [.archiv]
        case "open": nav.path = [.offene]
        default: break
        }
        // Beispielnummer in der Zwischenablage: So ist „Einfügen“ zu sehen, wie nach dem Kopieren aus der Versandmail.
        if let nummer = werte.string(forKey: "shotPaste") { UIPasteboard.general.string = nummer }
        if werte.bool(forKey: "shotAdd") { nav.blatt = .sendung }
        if werte.bool(forKey: "shotReturn") { nav.blatt = .retoure }
        if let wunsch = werte.string(forKey: "shotUndo") {
            Task { @MainActor in
                // Nach fünf Sekunden verschwindet die Zeile, das Foto braucht länger: immer wieder zeigen.
                while !Task.isCancelled {
                    let retoure = wunsch == "retoure"
                    nav.anbieten(T(retoure ? "undo.sent" : wunsch == "geloescht" ? "undo.deleted" : "undo.pickedUp"), name: T(retoure ? "demo.dress" : wunsch == "lang" ? "demo.sparepart" : "demo.coffee"), band: wunsch != "geloescht") {}
                    try? await Task.sleep(for: .seconds(4))
                }
            }
        }
        // Bildschirmfotos beginnen jedes Mal mit allen Erinnerungen an, mit `-shotRemindersOff YES` ohne.
        if werte.object(forKey: "shotStage") != nil { werte.set(!werte.bool(forKey: "shotRemindersOff"), forKey: Prefs.remindersKey) }
        // „Alle Daten löschen“ im Betrieb: Das Foto danach muss leere Listen zeigen.
        if werte.bool(forKey: "shotWipe") {
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(700))
                Ledger.deleteAll(in: context)
            }
        }
    }

    /// Der erste Tag, an den erinnert werden soll, ist eingetragen: Jetzt fragt iOS nach Mitteilungen, nicht schon beim Anlegen.
    private func fragenUndPlanen() {
        // Auf Bildschirmfotos läge die Frage von iOS über der Seite.
        guard UserDefaults.standard.object(forKey: "shotStage") == nil else { return replan() }
        Task { await ReminderPlanner.askAndRefresh(context) }
    }

    private func replan() {
        let s = shipments, r = returns
        Task { await ReminderPlanner.refresh(shipments: s, returns: r) }
    }
}

/// Hält „heute“ aktuell: beim Zurückkommen, um Mitternacht, bei Zeitumstellung, neuer Uhrzeit oder Zeitzone.
private struct TagWechsel: ViewModifier {
    let nav: AppNav
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .onChange(of: phase) { _, neu in if neu == .active { nav.neuerTag() } }
            .onReceive(meldung(UIApplication.significantTimeChangeNotification)) { _ in nav.neuerTag() }
            .onReceive(meldung(.NSSystemTimeZoneDidChange)) { _ in nav.neuerTag() }
    }

    private func meldung(_ name: Notification.Name) -> some Publisher<Notification, Never> {
        NotificationCenter.default.publisher(for: name).receive(on: DispatchQueue.main)
    }
}
