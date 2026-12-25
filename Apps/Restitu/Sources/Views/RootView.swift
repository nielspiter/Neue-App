import SwiftUI
import Combine
import SwiftData
import PhotoCore

/// Hauptbereich: eigene flache Leiste Fristen · Prüfen · Verfahren · Akten · Ich (Entwurf v2, Platz 1).
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf mit Foto-Auswertung startet.
@MainActor
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @State private var nav = AppNav()
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = Calendar.current.startOfDay(for: .now)
    @State private var catalog = CatalogStore.shared
    @MainActor private static var didSeed = false
    /// Nur für automatische Bildschirmfotos (`-shotPaid YES`): die Erfolgsseite.
    @State private var shotPaid: CaseFile?

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch nav.tab {
                case .deadlines: DeadlinesView()
                case .check: CheckView()
                case .proceedings: ProceedingsView()
                case .files: FilesView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 62) }

            bar
        }
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .sheet(item: $nav.openCase) { c in
            NavigationStack { CaseDetailView(file: c) }
        }
        .sheet(item: $shotPaid) { c in PaidSheet(file: c, showsDone: true) }
        .environment(nav)
        .environment(\.today, today)
        // Mitternacht, Zeitzonenwechsel, Rückkehr in die App: „noch 4 Tage“ neu rechnen.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in newDay() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification).receive(on: RunLoop.main)) { _ in newDay() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { newDay() } }
        .reviewPrompt(core: core, isBusy: nav.openCase != nil)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in
            if want { core.wantsImmediateScan = false; nav.tab = .check }
        }
        .onChange(of: cases.map { "\($0.stageRaw)\($0.sentAt?.description ?? "")\($0.remindedAt?.description ?? "")\($0.travelDay)" }) { _, _ in replan() }
        // Neue Liste: Anmeldefristen vorbereiteter Klagen können sich geändert haben.
        .onChange(of: catalog.updated) { _, _ in replan() }
        // Klagen-Akten haben eine Frist aus der Liste: Darum die Liste einmal je Start nachladen, wenn es solche Akten gibt.
        .task { if cases.contains(where: { $0.kind == .proceeding && $0.isOpen }) { await catalog.refreshIfNeeded() } }
    }

    private func newDay() {
        let now = Calendar.current.startOfDay(for: .now)
        if now != today { today = now }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.deadlines, "tab.deadlines", "clock")
            tabButton(.check, "tab.check", "viewfinder")
            tabButton(.proceedings, "tab.proceedings", "list.bullet")
            tabButton(.files, "tab.files", "folder")
            tabButton(.me, "tab.me", "person")
        }
        .padding(.horizontal, 6)
        .padding(.top, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 19, weight: on ? .semibold : .regular)).frame(height: 24)
                Text(T(key)).font(Typo.fixed(12, on ? .semibold : .regular, max: 15)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(on ? Palette.accent : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("tab.\(tab.rawValue)")
    }

    private func start() {
        // Akten älterer Fassungen: Verbandsklagen ohne Zahlfrist (Nachprüfung Lauf 2, Befund 1).
        let stored = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
        if stored.map({ $0.migrateLegacyProceeding() }).contains(true) { try? context.save() }
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: context, draft: defaults.bool(forKey: "shotDraft"))
        }
        // Nur für automatische Bildschirmfotos (`-shotEmpty YES`): Beispielakten weg, echter Leerzustand.
        if defaults.bool(forKey: "shotEmpty") { DemoData.clear(context) }
        // Nur für automatische Bildschirmfotos (`-shotOpenCase YES`): den Flug-Fall öffnen.
        if defaults.bool(forKey: "shotOpenCase") {
            let all = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
            nav.openCase = all.first { $0.kind == .flight && $0.isOpen }
        }
        if defaults.bool(forKey: "shotPaid") {
            let all = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
            shotPaid = all.first { $0.kind == .flight && $0.isOpen }
        }
        // Nur für automatische Bildschirmfotos (`-shotOpenProceeding YES`): die Verbandsklage-Akte öffnen.
        if defaults.bool(forKey: "shotOpenProceeding") {
            let all = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
            nav.openCase = all.first { $0.kind == .proceeding }
        }
        replan()
    }

    private func replan() {
        let list = cases
        Task { await ReminderPlanner.refresh(cases: list) }
    }
}

/// Beispieldaten für Bildschirmfotos in der CI (`-seedDemo YES`), wie im Entwurf.
enum DemoData {
    /// Der eine Beispielfall aller Bildschirmfotos (LH 1172 FRA → LIS): Reisetag vor 40 Tagen, Anschreiben vor 26 Tagen
    /// (Frist 1 endet in 4 Tagen). Prüfen-Ergebnis, Akte, Brief und Fristen zeigen dieselben Daten.
    static func travelDate(now: Date = .now) -> Date { Calendar.current.date(byAdding: .day, value: -40, to: now) ?? now }

    /// Merkmal der Beispielakten; eigene Akten haben hier nie diesen Text.
    static let mark = "restitu.demo"

    /// Löscht nur Beispielakten.
    @MainActor
    static func clear(_ context: ModelContext) {
        for c in (try? context.fetch(FetchDescriptor<CaseFile>())) ?? [] where c.notes == mark { context.delete(c) }
        try? context.save()
    }

    /// Legt die Beispielakten frisch an (Sprache und Tag stimmen dann immer); mit eigenen Akten passiert nichts.
    /// - Parameter draft: Der Flug-Fall ist noch ein Entwurf (für das Foto des Briefs vor dem Absenden).
    @MainActor
    static func seed(into context: ModelContext, draft: Bool = false) {
        clear(context)
        let existing = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
        guard existing.isEmpty else { return }
        let cal = Calendar.current
        let now = Date()
        func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: now) ?? now }

        let lh = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172", createdAt: day(-27))
        lh.origin = "FRA"; lh.destination = "LIS"; lh.travel = travelDate(now: now)
        lh.disruptionRaw = Disruption.delay.rawValue; lh.delayMinutes = 220
        lh.amountLow = 400; lh.amountHigh = 400; lh.sourceKey = "src.eu261"
        lh.reasonKeys = ["why.flight.scope", "why.flight.band400", "why.flight.over3h", "why.cause.unknown"]
        lh.passengerName = "Erika Mustermann"; lh.bookingCode = "X7KQ2P"
        lh.address = "Musterweg 1, 60311 Frankfurt am Main"
        if !draft { lh.markSent(day(-26)) }

        let db = CaseFile(kind: .rail, counterparty: "Deutsche Bahn", reference: "ICE 597", createdAt: day(-60))
        db.origin = "Hamburg"; db.destination = "Köln"; db.ticketPrice = 89.90; db.ticketKindRaw = TicketKind.single.rawValue
        db.disruptionRaw = Disruption.delay.rawValue; db.delayMinutes = 75
        db.travel = day(-62); db.amountLow = 22.48; db.amountHigh = 22.48; db.sourceKey = "src.rail2021"
        db.markSent(day(-58)); db.markPaid(amount: 22.48, day(-30))

        let fr = CaseFile(kind: .flight, counterparty: "Ryanair", reference: "FR 1234", createdAt: day(-200))
        fr.disruptionRaw = Disruption.delay.rawValue; fr.delayMinutes = 195
        fr.origin = "BER"; fr.destination = "PMI"; fr.travel = day(-210)
        fr.amountLow = 400; fr.amountHigh = 400; fr.sourceKey = "src.eu261"
        fr.markSent(day(-199)); fr.markPaid(amount: 400, day(-150))

        let fwID = "vzbv-hansewerk-fernwaerme"
        let fw = CaseFile(kind: .proceeding, counterparty: "HanseWerk Natur",
                          reference: CatalogStore.shared.proceeding(id: fwID)?.localTitle() ?? T("demo.heating"), createdAt: day(-3))
        fw.proceedingID = fwID

        for c in [lh, db, fr, fw] {
            c.notes = mark
            context.insert(c)
            guard c !== fw else { continue }
            c.passengerName = lh.passengerName; c.address = lh.address
            if let sent = c.sentAt { c.letterText = LetterBuilder.full(c, now: sent) }
        }
        try? context.save()
    }
}
