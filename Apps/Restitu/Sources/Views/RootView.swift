import SwiftUI
import Combine
import SwiftData
import PhotoCore

/// Hauptbereich: eigene flache Leiste Fristen · Prüfen · Sammelklagen · Akten · Ich (Entwurf v2, Platz 1).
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
    /// Nur für automatische Bildschirmfotos (`-shotPaid YES`): die Erfolgsseite, mit `-shotPaidForm YES` das Eintragen davor.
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
        .sheet(item: $shotPaid) { c in PaidSheet(file: c, showsDone: !UserDefaults.standard.bool(forKey: "shotPaidForm")) }
        .environment(nav)
        .environment(\.today, today)
        // Mitternacht, Zeitzonenwechsel, Rückkehr in die App: „noch 4 Tage“ neu rechnen.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in newDay() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification).receive(on: RunLoop.main)) { _ in newDay() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { newDay(); replan() } }
        // Auch nach dem Erlauben von Mitteilungen in den iOS-Einstellungen: Was die Seite verspricht, ist dann eingetragen.
        .reviewPrompt(core: core, isBusy: nav.openCase != nil)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in
            if want { core.wantsImmediateScan = false; nav.tab = .check }
        }
        .onChange(of: cases.map { "\($0.stageRaw)\($0.sentAt?.description ?? "")\($0.remindedAt?.description ?? "")\($0.travelDay)\($0.changedAt?.description ?? "")\($0.letterIsOutdated)\($0.hasNoClaim)" }) { _, _ in replan() }
        // Neue Liste: Anmeldefristen vorbereiteter Klagen können sich geändert haben.
        .onChange(of: catalog.updated) { _, _ in replan() }
        // Vorgemerkt, abgewählt, gelesen oder inzwischen offen.
        .onChange(of: catalog.memory) { _, _ in replan() }
        // Klagen-Akten haben eine Frist aus der Liste: Darum die Liste einmal je Start nachladen, wenn es solche Akten gibt.
        .task { if cases.contains(where: { $0.kind == .proceeding && $0.isOpen }) { await catalog.refreshIfNeeded() } }
    }

    private func newDay() {
        let now = Calendar.current.startOfDay(for: .now)
        if now != today { today = now }
    }

    /// Alle Beschriftungen gleich groß: Lange Wörter bekommen mehr Breite, statt einzeln zu schrumpfen. Passt es nicht (schmales
    /// iPhone, große Schrift), werden alle zusammen kleiner.
    private var bar: some View {
        ViewThatFits(in: .horizontal) {
            tabs(maxSize: 15)
            tabs(maxSize: 11.5)
            tabs(maxSize: 11)
        }
        .padding(.horizontal, 6)
        .padding(.top, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func tabs(maxSize: CGFloat) -> some View {
        HStack(spacing: 0) {
            tabButton(.deadlines, "tab.deadlines", nil, maxSize)
            tabButton(.check, "tab.check", "viewfinder", maxSize)
            tabButton(.proceedings, "tab.proceedings", "list.bullet", maxSize)
            tabButton(.files, "tab.files", "folder", maxSize)
            tabButton(.me, "tab.me", "person", maxSize)
        }
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String?, _ maxSize: CGFloat) -> some View {
        let on = nav.tab == tab
        let size = min(11.5, maxSize)
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                Group {
                    if let symbol {
                        Image(systemName: symbol).font(.system(size: 19, weight: on ? .semibold : .regular))
                    } else {
                        ReturnSymbol().stroke(style: StrokeStyle(lineWidth: on ? 2.1 : 1.7, lineCap: .round, lineJoin: .round))
                            .frame(width: 25, height: 25)
                    }
                }
                .frame(height: 25)
                Text(T(key)).font(Typo.fixed(size, on ? .semibold : .regular, max: maxSize)).lineLimit(1).fixedSize()
            }
            .foregroundStyle(on ? Palette.accent : Palette.muted)
            .padding(.horizontal, 3)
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
        let found = try? context.fetch(FetchDescriptor<CaseFile>())
        // Nur wenn die Akten lesbar waren: Belege ohne Akte aufräumen.
        if let found { ReceiptStore.shared.sweep(keep: Set(found.map(\.uuid))) }
        let stored = found ?? []
        if stored.map({ $0.migrateLegacyProceeding() }).contains(true) { try? context.save() }
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: context, draft: defaults.bool(forKey: "shotDraft"), state: defaults.string(forKey: "shotState") ?? "")
        }
        // Nur für automatische Bildschirmfotos (`-shotEmpty YES`): Beispielakten weg, echter Leerzustand.
        if defaults.bool(forKey: "shotEmpty") { DemoData.clear(context) }
        // Nur für automatische Bildschirmfotos (`-shotOpenCase YES`): den Flug-Fall öffnen.
        if defaults.bool(forKey: "shotOpenCase") {
            let all = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
            nav.openCase = all.first { $0.kind == .rail && $0.isOpen } ?? all.first { $0.kind == .flight && $0.stage == .draft } ?? all.first { $0.kind == .flight && $0.counterparty == "Lufthansa" }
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

/// Beispieldaten für Bildschirmfotos in der CI (`-seedDemo YES`), wie im Entwurf. Erfunden und nur mit Startargument.
enum DemoData {
    /// Merkmal der Beispielakten; eigene Akten haben hier nie diesen Text.
    static let mark = "restitu.demo"

    /// Der neue Fall auf „Prüfen“ und im Brief: Eurowings EW 7582 HAM → PMI vor sechs Tagen, 3 Std. 40 Min. später.
    static func newCheck(now: Date = .now) -> CheckInput {
        var input = CheckInput()
        input.mode = .flight
        input.carrier = "EW"; input.flightNumber = "7582"
        input.from = "HAM"; input.to = "PMI"
        input.date = Calendar.current.date(byAdding: .day, value: -6, to: now) ?? now
        input.disruption = .delay; input.delayMinutes = 220
        input.passengerName = "Erika Mustermann"; input.bookingCode = "R4MT8L"
        return input
    }

    /// Offene Bahn-Akte mit allen Antworten der Prüfung, zum Ändern unter „Reise und Vorfall“.
    @MainActor
    static func railCase(_ travel: Date, now: Date = .now) -> CaseFile? {
        var i = CheckInput()
        i.mode = .rail
        i.carrier = "Deutsche Bahn"; i.flightNumber = "ICE 597"
        i.from = "Hamburg"; i.to = "Köln"; i.fromCountry = "DE"; i.toCountry = "DE"
        i.date = travel
        i.disruption = .delay; i.delayMinutes = 130; i.ticketPrice = 89.90
        i.passengerName = "Erika Mustermann"
        return i.assess(now: now).map { i.makeCase($0, now: now) }
    }

    /// Löscht nur Beispielakten.
    @MainActor
    static func clear(_ context: ModelContext) {
        for c in (try? context.fetch(FetchDescriptor<CaseFile>())) ?? [] where c.notes == mark { context.delete(c) }
        try? context.save()
    }

    /// Legt die Beispielakten frisch an und ersetzt die alten (Sprache und Tag stimmen dann immer); mit eigenen Akten passiert nichts.
    /// - Parameters:
    ///   - draft: dazu der neue Eurowings-Fall als Entwurf (Foto des Briefs vor dem Absenden).
    ///   - state: anderer Stand der Beispielakten: `overdue`, `early`, `fresh` (Brief vor 3 Tagen), `claim`, `rejected`, `registered`, `rail` (dazu eine offene Bahn-Akte).
    @MainActor
    static func seed(into context: ModelContext, draft: Bool = false, state: String = "") {
        clear(context)
        let existing = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
        guard existing.isEmpty else { return }
        let cal = Calendar.current
        let now = Date()
        func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: now) ?? now }
        // Auszahlungen immer im laufenden Jahr, sonst wäre „zurückgeholt“ im Januar leer.
        let newYear = cal.date(from: cal.dateComponents([.year], from: now)).map { $0.noon } ?? now
        func thisYear(_ n: Int) -> Date { min(max(day(n), newYear), now) }

        // LH 1172 FRA → LIS: Reisetag vor 40 Tagen, Brief vor 26 Tagen, die Frist endet in 4 Tagen.
        let lh = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172", createdAt: day(-27))
        lh.origin = "FRA"; lh.destination = "LIS"; lh.travel = day(-40)
        lh.disruptionRaw = Disruption.delay.rawValue; lh.delayMinutes = 220
        lh.amountLow = 400; lh.amountHigh = 400; lh.sourceKey = "src.eu261"
        lh.reasonKeys = ["why.flight.scope", "why.flight.over3h", "why.flight.band400", "why.cause.unknown"]
        lh.passengerName = "Erika Mustermann"; lh.bookingCode = "X7KQ2P"
        lh.address = "Musterweg 1, 60311 Frankfurt am Main"
        lh.markSent(day(state == "overdue" ? -33 : state == "fresh" ? -3 : ["early", "claim"].contains(state) ? -10 : -26))
        if state == "rejected" { lh.markRejected(day(-1)) }

        let db = CaseFile(kind: .rail, counterparty: "Deutsche Bahn", reference: "ICE 597", createdAt: day(-60))
        db.origin = "Hamburg"; db.destination = "Köln"; db.ticketPrice = 89.90; db.ticketKindRaw = TicketKind.single.rawValue
        db.disruptionRaw = Disruption.delay.rawValue; db.delayMinutes = 75
        db.travel = day(-62); db.amountLow = 22.48; db.amountHigh = 22.48; db.sourceKey = "src.rail2021"
        db.reasonKeys = ["why.rail.25"]
        db.markSent(day(-58)); db.markPaid(amount: 22.48, thisYear(-30))

        let fr = CaseFile(kind: .flight, counterparty: "Ryanair", reference: "FR 1234", createdAt: day(-200))
        fr.disruptionRaw = Disruption.delay.rawValue; fr.delayMinutes = 195
        fr.origin = "BER"; fr.destination = "PMI"; fr.travel = day(-210)
        fr.amountLow = 400; fr.amountHigh = 400; fr.sourceKey = "src.eu261"
        fr.reasonKeys = lh.reasonKeys
        fr.markSent(day(-199)); fr.markPaid(amount: 400, thisYear(-150))

        let fwID = "vzbv-hansewerk-fernwaerme"
        let fw = CaseFile(kind: .proceeding, counterparty: "HanseWerk Natur",
                          reference: CatalogStore.shared.proceeding(id: fwID)?.localTitle() ?? T("demo.heating"), createdAt: day(-28))
        fw.proceedingID = fwID
        fw.passengerName = lh.passengerName; fw.address = lh.address
        if state == "registered" { fw.markRegistered(now) }

        // „early“ zeigt eine Frist mit 20 Tagen ohne Klage daneben; bei „claim“ endet die Anmeldung zuerst und steht oben.
        var all = ["early", "fresh"].contains(state) ? [lh, db, fr] : [lh, fw, db, fr]
        let input = newCheck(now: now)
        if draft, let result = input.assess(now: now) { all.append(input.makeCase(result, now: now)) }
        if state == "rail", let open = railCase(day(-20), now: now) {
            open.markSent(day(-10))
            all.insert(open, at: 0)
        }
        for c in all {
            c.notes = mark
            context.insert(c)
            guard c.kind != .proceeding else { continue }
            c.passengerName = lh.passengerName; c.address = lh.address
            if let sent = c.sentAt { c.letterText = LetterBuilder.full(c, now: sent) }
        }
        try? context.save()
    }
}
