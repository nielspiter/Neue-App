import SwiftUI
import SwiftData
import UIKit
import UserNotifications
import PhotoCore

/// Zeigt eine Erinnerung auch, wenn die App gerade offen ist. Ohne das verschluckt iOS sie.
final class AlertPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = AlertPresenter()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

@main
struct PaketlotseApp: App {
    @State private var core = Kasse.dienste(CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    init() { UNUserNotificationCenter.current().delegate = AlertPresenter.shared }

    var body: some Scene {
        WindowGroup {
            // Preise und Datum aus dem Kern folgen derselben Sprache wie die Texte, auch nach einem Wechsel in „Ich“.
            let _ = CoreText.apply(language: AppLang.current)
            AppWurzel {
                // Keine Fragen: Nach der Begrüßung geht es direkt zum Hinzufügen.
                CoreRoot(
                    questions: [],
                    onAnswers: { _ in },
                    plan: { _, next in Color.clear.onAppear(perform: next) },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .environment(\.calendar, TextLanguage.calendar)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
        // Bildschirmfotos der CI (`-shotStage`) beginnen jedes Mal leer und im Speicher; sonst liegt alles auf dem iPhone.
        .modelContainer(for: [Shipment.self, ReturnCase.self], inMemory: UserDefaults.standard.object(forKey: "shotStage") != nil)
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let remindersKey = "paket.reminders"
    static let appearanceKey = "paket.appearance"
    /// Die früher ungefragt gesetzten Abholfristen sind schon entfernt.
    static let deadlinesCheckedKey = "paket.deadlinesChecked"
    /// Wann das Klebeband einer Abholung zuletzt zu sehen war (`BandMerker`).
    static let bandGesehenKey = "paket.bandGesehen"

    /// Alles, was diese App außer Sendungen und Retouren speichert und was vom Nutzer kommt: „Alle Daten löschen“ entfernt es.
    /// Einzige Ausnahme ist `deadlinesCheckedKey`: ein innerer Merker ohne Nutzerdaten, sonst liefe die alte Bereinigung noch einmal.
    static var vomNutzer: [String] {
        [AppLang.key, appearanceKey, remindersKey, bandGesehenKey] + ReminderPlanner.Kind.allCases.map(\.key)
    }
}

/// Wo der Nutzer gerade ist: Reiter, Unterseiten, Blatt zum Anlegen und das letzte „Rückgängig“.
@MainActor
@Observable
final class AppNav {
    enum Tab: String { case shipments, pickup, returns }

    enum Ziel: Hashable { case sendung(UUID), offene, archiv, ich, datenblatt }

    enum Blatt: String, Identifiable {
        case sendung, retoure
        var id: String { rawValue }
    }

    struct Undo {
        let id = UUID()
        /// Zu welcher Sendung oder Retoure es gehört: Bekommt sie einen neueren Eintrag, gilt es nicht mehr.
        var zu: UUID? = nil
        let name: String
        /// Was geschehen ist, mit Platz für den Namen: „%@ abgeholt“, „Geld für %@ ist da“.
        let vorlage: String
        /// Beim Erledigen ist ein Klebeband abgerissen: Ein Rest davon klebt links in der Zeile.
        var band = false
        let zurueck: () -> Void

        /// Passt der Name nicht in die Zeile, steht nur da, was geschehen ist: „Abgeholt“, „Geld ist da“. Nie ein halber Name.
        var kurz: String {
            guard vorlage.hasPrefix("%@") else { return T("returns.done.money") }
            return vorlage.dropFirst(2).trimmingCharacters(in: CharacterSet(charactersIn: " :\u{00A0}\u{202F}")).grossAmAnfang
        }
        /// „Kaffeebohnen abgeholt“.
        var ganz: String { vorlage.replacingOccurrences(of: "%@", with: name) }
    }

    var tab: Tab = .shipments
    var path: [Ziel] = []
    var pickupPath: [Ziel] = []
    /// Die Abholung, die der Nutzer nach oben getauscht hat.
    var pickupID: UUID?
    var blatt: Blatt?
    private(set) var undo: Undo?
    /// Der Zeitpunkt, mit dem alle Seiten „heute“ rechnen. Neu gesetzt beim Zurückkommen, um Mitternacht und bei neuer Uhrzeit oder Zeitzone.
    private(set) var heute = Date.now

    /// Alle Seiten lesen `heute` und zeichnen sich damit neu.
    func neuerTag(_ jetzt: Date = .now, calendar: Calendar = TextLanguage.calendar) {
        // An einem neuen Tag kann eine andere Abholung dringender sein.
        if !calendar.isDate(jetzt, inSameDayAs: heute) { pickupID = nil }
        heute = jetzt
    }

    /// Ein zweiter schneller Tipp träfe schon den nächsten Schritt oder das nachgerückte Paket: Nach jedem Erledigen sind die Knöpfe kurz gesperrt.
    nonisolated static let tippPause: TimeInterval = 0.6
    /// So lange, wie das Band reißt, der Karton aufgeht und der Code weggleitet, mit etwas Luft. Am Ende gilt `tippPauseNeu`.
    nonisolated static let bewegungsPause: TimeInterval = 1.6
    /// Nach der Bewegung steht Neues unter dem Finger.
    nonisolated static let nachBewegung: TimeInterval = 0.35
    @ObservationIgnored private var sperre = (ab: Date.distantPast, dauer: AppNav.tippPause)
    /// Solange die Knöpfe gesperrt sind, stehen sie blass da: So ist zu sehen, warum ein Tipp nicht zählt.
    private(set) var blass = false
    @ObservationIgnored private var blassNr = 0

    func tippFrei(_ jetzt: Date = .now, dauer: TimeInterval = AppNav.tippPause) -> Bool {
        // Eine zurückgestellte Uhr sperrt nicht: Dann liegt der letzte Tipp in der Zukunft.
        guard !(0..<sperre.dauer).contains(jetzt.timeIntervalSince(sperre.ab)) else { return false }
        sperren(jetzt, dauer)
        return true
    }

    /// Führt `aktion` nur aus, wenn gerade nichts erledigt wurde.
    func tippe(_ jetzt: Date = .now, _ aktion: () -> Void) { if tippFrei(jetzt) { aktion() } }

    /// Nach einer Bewegung beginnt eine kurze Pause von vorn.
    func tippPauseNeu(_ jetzt: Date = .now) { sperren(jetzt, Self.nachBewegung) }

    private func sperren(_ ab: Date, _ dauer: TimeInterval) {
        sperre = (ab, dauer)
        blass = true
        blassNr += 1
        let nr = blassNr
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(dauer))
            if let self, self.blassNr == nr { self.blass = false }
        }
    }

    /// Reiter antippen. „Abholen“ zeigt dann wieder die Abholung mit der nächsten Frist oben.
    func waehle(_ neu: Tab) {
        if neu == .pickup { pickupID = nil }
        tab = neu
    }

    /// Plus: auf „Retouren“ eine Retoure, sonst eine Sendung. Sind die Gratis-Plätze voll, die Bezahlseite.
    /// `text`: auf dem Start aus der Zwischenablage eingesetzt, das Blatt übernimmt ihn gleich.
    func anlegen(shipments: [Shipment], returns: [ReturnCase], plus: Bool, text: String? = nil) {
        let frei = tab == .returns
            ? Ledger.canAddReturn(openCount: returns.filter { $0.phase != .done }.count, hasAccess: plus)
            : Ledger.canAdd(openCount: shipments.filter(\.isOpen).count, hasAccess: plus)
        eingesetzt = frei && tab != .returns ? text : nil
        if frei { blatt = tab == .returns ? .retoure : .sendung } else { Kasse.shared.offen = true }
    }

    @ObservationIgnored private var eingesetzt: String?

    /// Der eingesetzte Text, genau einmal.
    func nimmEingesetztes() -> String? {
        defer { eingesetzt = nil }
        return eingesetzt
    }

    /// „Nichts abzuholen“ und nichts unterwegs: Was jetzt angelegt wird, soll gleich eine Abholung werden.
    private(set) var fuerAbholung = false
    private var neueAbholung: UUID?
    /// Für diese Sendung öffnet „Abholen“ jetzt das Blatt mit dem Codefeld.
    var codeFuer: UUID?

    func anlegenZumAbholen(shipments: [Shipment], plus: Bool) {
        tab = .pickup
        anlegen(shipments: shipments, returns: [], plus: plus)
        fuerAbholung = blatt == .sendung
    }

    /// Neue Sendung gespeichert: zur Liste, oder zurück zu „Abholen“, wo gleich nach dem Code gefragt wird.
    func angelegt(_ s: Shipment) {
        if fuerAbholung {
            neueAbholung = s.uuid
        } else {
            tab = .shipments
            path = []
        }
    }

    /// Erst wenn das Blatt zum Anlegen ganz zu ist, nimmt iOS das nächste an.
    func blattGeschlossen() {
        codeFuer = neueAbholung
        neueAbholung = nil
        fuerAbholung = false
    }

    /// Nur für Tests: So lässt sich ein voller Speicher nachstellen.
    @ObservationIgnored var schreiben: ((ModelContext) throws -> Void)?

    /// Sichern oder alles zurücknehmen und es sagen. Nur was gesichert ist, bekommt danach ein „Rückgängig“.
    private func sichern(_ context: ModelContext, meldet: Bool = true) -> Bool { context.sichern(meldet: meldet, durch: schreiben) }

    /// Angaben zur Abholung speichern. `bereit`: Das Paket liegt jetzt zur Abholung, auch wenn der Code noch fehlt.
    /// `false`: nicht gesichert, das Blatt bleibt mit dem Getippten offen und sagt es.
    @discardableResult
    func sichere(_ a: Abholangaben, fuer s: Shipment, bereit: Bool, in context: ModelContext) -> Bool {
        s.pickupCode = a.code.trimmingCharacters(in: .whitespacesAndNewlines)
        s.pickupPlace = a.ort
        s.pickupAddress = a.adresse.trimmingCharacters(in: .whitespacesAndNewlines)
        s.pickupDeadline = a.frist
        if bereit, s.status != .pickupReady {
            s.archived = false
            s.record(.pickupReady)
        }
        guard sichern(context, meldet: false) else { return false }
        if bereit {
            vergessen(s.uuid)
            pickupID = s.uuid
        }
        return true
    }

    /// Angekommen oder abgeholt: wandert ins Archiv, fünf Sekunden lang umkehrbar.
    @discardableResult
    func angekommen(_ s: Shipment, in context: ModelContext) -> Bool {
        let vorher = s.snapshot
        let vorlage = s.needsPickup ? T("undo.pickedUp") : Self.vorlage(.delivered)
        s.record(.delivered)
        guard sichern(context) else { return false }
        anbieten(vorlage, name: s.displayTitle, zu: s.uuid, band: true) {
            // Inzwischen gelöscht: nichts mehr zurückzuholen.
            guard s.modelContext != nil, !s.isDeleted else { return }
            s.restore(vorher)
            context.sichern()
        }
        return true
    }

    /// „%@ zugestellt“, in Sprachen mit gebeugten Wörtern „%@: entregado“.
    static func vorlage(_ stand: ShipmentStatus) -> String { "%@" + T("undo.join") + T(stand.titleKey).kleinAmAnfang }

    /// „Ich hab’s abgeschickt“: heute, und das Geld wird nach derselben Regel erwartet wie im Blatt.
    func abgeschickt(_ r: ReturnCase, in context: ModelContext, now: Date = .now) {
        let vorher = r.snapshot
        r.sentAt = now
        r.refundBy = Ledger.defaultRefundBy(sentAt: now)
        umkehrbar(r, vorher, T("undo.sent"), band: true, in: context)
    }

    /// „Geld ist da“: heute angekommen.
    func geldIstDa(_ r: ReturnCase, in context: ModelContext, now: Date = .now) {
        let vorher = r.snapshot
        r.refundedAt = now
        umkehrbar(r, vorher, T("undo.money"), in: context)
    }

    private func umkehrbar(_ r: ReturnCase, _ vorher: ReturnCase.Snapshot, _ vorlage: String, band: Bool = false, in context: ModelContext) {
        guard sichern(context) else { return }
        anbieten(vorlage, name: r.title, zu: r.uuid, band: band) {
            guard r.modelContext != nil, !r.isDeleted else { return }
            r.restore(vorher)
            context.sichern()
        }
    }

    /// Löschen fragt nicht nach, es lässt sich zehn Sekunden lang zurücknehmen.
    func loeschen(_ r: ReturnCase, in context: ModelContext) {
        // Ein zweiter Tipp, während das Blatt schließt, trifft eine schon gelöschte.
        guard r.modelContext != nil else { return }
        let kopie = RetourenKopie(r), name = r.title, id = r.uuid
        context.delete(r)
        guard sichern(context) else { return }
        anbieten(T("undo.deleted"), name: name, zu: id, sekunden: Self.nachLoeschen) {
            context.insert(kopie.neu())
            context.sichern()
        }
    }

    /// Neuer Stand von Hand (nicht „Zugestellt“). Ein altes „Rückgängig“ dieser Sendung würde ihn überschreiben und verfällt.
    @discardableResult
    func eintragen(_ neu: ShipmentStatus, fuer s: Shipment, in context: ModelContext) -> Bool {
        s.archived = false
        s.record(neu)
        guard sichern(context) else { return false }
        vergessen(s.uuid)
        return true
    }

    /// Stand von Hand gewählt. War das Paket versehentlich als Abholung eingetragen, gehen Code und Frist mit: Mit Code gälte es weiter
    /// als Abholung. Lag es schon als zugestellt im Archiv, ist der alte Code verbraucht und bleibt nur bei „Liegt zur Abholung“. Fünf Sekunden lang umkehrbar, damit ein Vertippen den Code nicht kostet.
    @discardableResult
    func waehleStand(_ neu: ShipmentStatus, fuer s: Shipment, in context: ModelContext) -> Bool {
        let code = s.pickupCode, frist = s.pickupDeadline, vorher = s.snapshot
        let warAbholung = s.needsPickup || !code.isEmpty || frist != nil
        let keineAbholung = warAbholung && neu != .pickupReady && (!s.isOpen || neu == .inTransit || neu == .outForDelivery)
        if keineAbholung {
            s.pickupCode = ""
            s.pickupDeadline = nil
        }
        guard eintragen(neu, fuer: s, in: context) else { return false }
        guard keineAbholung, !code.isEmpty || frist != nil else { return true }
        anbieten(Self.vorlage(neu), name: s.displayTitle, zu: s.uuid) {
            guard s.modelContext != nil, !s.isDeleted else { return }
            s.restore(vorher)
            s.pickupCode = code
            s.pickupDeadline = frist
            context.sichern()
        }
        return true
    }

    /// Aus dem Archiv zurück in die Liste, mit Eintrag im Verlauf: der letzte Stand vor „Zugestellt“, mit seinem Tag. Mit dem heutigen
    /// Tag stünde ein Paket, das vorige Woche in Zustellung war, unter „Heute“.
    func wiederherstellen(_ s: Shipment, in context: ModelContext) {
        guard let vorher = s.letzterVorZustellung else {
            eintragen(.inTransit, fuer: s, in: context)
            return
        }
        s.archived = false
        s.record(vorher.status, note: vorher.note, source: vorher.source, at: vorher.date)
        guard sichern(context) else { return }
        vergessen(s.uuid)
    }

    func loeschen(_ s: Shipment, in context: ModelContext) {
        // Ein zweiter Tipp, während die Seite schließt, trifft eine schon gelöschte.
        guard s.modelContext != nil else { return }
        let kopie = SendungKopie(s), name = s.displayTitle, id = s.uuid
        context.delete(s)
        guard sichern(context) else { return }
        anbieten(T("undo.deleted"), name: name, zu: id, sekunden: Self.nachLoeschen) {
            context.insert(kopie.neu())
            context.sichern()
        }
    }

    /// Nach dem Löschen bleibt „Rückgängig“ länger stehen: Hier ginge am meisten verloren.
    nonisolated static let nachLoeschen = 10

    func anbieten(_ vorlage: String, name: String, zu: UUID? = nil, band: Bool = false, sekunden: Int = 5, zurueck: @escaping () -> Void) {
        let neu = Undo(zu: zu, name: name, vorlage: vorlage, band: band, zurueck: zurueck)
        withAnimation(.easeInOut(duration: 0.2)) { undo = neu }
        UIAccessibility.post(notification: .announcement, argument: neu.ganz + ", " + T("action.undo"))
        // Mit VoiceOver dauert der Weg zum Knopf länger.
        let dauer = UIAccessibility.isVoiceOverRunning ? 20 : sekunden
        Task {
            try? await Task.sleep(for: .seconds(dauer))
            if undo?.id == neu.id { vergessen() }
        }
    }

    func zuruecknehmen() {
        guard let u = undo else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            u.zurueck()
            undo = nil
        }
    }

    /// Nur das „Rückgängig“ dieser Sendung oder Retoure verfällt, das einer anderen bleibt.
    func vergessen(_ id: UUID) { if undo?.zu == id { vergessen() } }

    func vergessen() { withAnimation(.easeInOut(duration: 0.2)) { undo = nil } }
}

/// Mitteilungen des iPhones hinter einer kleinen Schnittstelle, damit Tests Frage und Planung mitzählen können.
protocol ReminderCenter: Sendable {
    func isAuthorized() async -> Bool
    func ask() async -> Bool
    func schedule(id: String, at date: Date, title: String, body: String) async
    func removePending(prefix: String) async
    /// Schon zugestellte Mitteilungen aus der Mitteilungszentrale nehmen.
    func removeDelivered(prefix: String) async
}

struct SystemReminderCenter: ReminderCenter {
    func isAuthorized() async -> Bool { await Reminders.isAuthorized() }
    func ask() async -> Bool { await Reminders.requestPermission() }
    func schedule(id: String, at date: Date, title: String, body: String) async {
        await Reminders.scheduleOnce(id: id, at: date, title: title, body: body)
    }
    func removePending(prefix: String) async {
        let ids = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        Reminders.cancel(ids)
    }
    func removeDelivered(prefix: String) async {
        let ids = await UNUserNotificationCenter.current().deliveredNotifications().map(\.request.identifier).filter { $0.hasPrefix(prefix) }
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
    }
}

/// Lokale Erinnerungen: Liefertag, Abholfrist, Rücksendefrist, Erstattung (SOLL.md P6). Alles bleibt auf dem iPhone.
enum ReminderPlanner {
    static let prefix = "paket."

    /// Alle Erinnerungen neu planen (nach jeder Änderung). Ohne Erlaubnis passiert nichts.
    @MainActor
    static func refresh(shipments: [Shipment], returns: [ReturnCase], center: ReminderCenter = SystemReminderCenter()) async {
        // Vor dem Warten rechnen: Danach könnte eine Sendung schon gelöscht sein.
        let items = plans(shipments: shipments, returns: returns, enabled: Kind.enabledNow)
        await nacheinander {
            await center.removePending(prefix: prefix)
            guard eingeschaltet, await center.isAuthorized() else { return }
            for plan in items { await center.schedule(id: plan.id, at: plan.date, title: plan.title, body: plan.body) }
        }
    }

    /// „Erinnere mich“ in „Ich“.
    static var eingeschaltet: Bool { UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true }

    @MainActor private static var letzte: Task<Void, Never>?

    /// Immer nur eine Planung zugleich, in der Reihenfolge der Änderungen. Sonst schriebe eine ältere, die noch läuft, ihre Erinnerungen
    /// nach dem Aufräumen der neueren hinein, und ein schon abgeholtes Paket meldete sich noch einmal.
    @MainActor
    private static func nacheinander(_ arbeit: @escaping @MainActor () async -> Void) async {
        let vorher = letzte
        let neu = Task { @MainActor in
            await vorher?.value
            await arbeit()
        }
        letzte = neu
        await neu.value
    }

    /// „Alle Daten löschen“: nichts mehr geplant, und in der Mitteilungszentrale steht kein Paketname mehr.
    @MainActor
    static func loescheAlles(center: ReminderCenter = SystemReminderCenter()) async {
        await nacheinander {
            await center.removePending(prefix: prefix)
            await center.removeDelivered(prefix: prefix)
        }
    }

    /// Erst um Erlaubnis fragen, dann planen: So geht die erste Erinnerung nicht verloren. Gefragt wird nur, wenn es etwas zu erinnern gibt.
    @MainActor
    static func askAndRefresh(_ context: ModelContext, center: ReminderCenter = SystemReminderCenter()) async {
        func sendungen() -> [Shipment] { (try? context.fetch(FetchDescriptor<Shipment>())) ?? [] }
        func retouren() -> [ReturnCase] { (try? context.fetch(FetchDescriptor<ReturnCase>())) ?? [] }
        if eingeschaltet, !plans(shipments: sendungen(), returns: retouren(), enabled: Kind.enabledNow).isEmpty { _ = await center.ask() }
        // Während der Frage kann sich etwas geändert haben: neu nachsehen.
        await refresh(shipments: sendungen(), returns: retouren(), center: center)
    }

    struct Plan: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar).
    /// Arten von Erinnerungen, einzeln abschaltbar im Profil (Astra Runde 2: „Erinnerungen bearbeiten“).
    enum Kind: String, CaseIterable, Identifiable {
        case expected, pickup, returnBy, refund
        var id: String { rawValue }
        var key: String { "paket.remind.\(rawValue)" }
        var titleKey: String { "settings.remind.\(rawValue)" }

        static var enabledNow: Set<Kind> {
            Set(allCases.filter { UserDefaults.standard.object(forKey: $0.key) as? Bool ?? true })
        }
    }

    /// Uhrzeiten am Fristtag selbst, wenn die übliche Erinnerung davor schon vorbei ist.
    private static let lastDayHours = [9, 12, 15, 18]

    private static func at(_ day: Date, _ hour: Int, _ offset: Int, _ calendar: Calendar) -> Date {
        let d = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: day)) ?? day
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: d) ?? d
    }

    /// Abholfrist: am Vortag um 9 Uhr, bei kurzer Frist am Fristtag. `nil` = es bleibt kein Zeitpunkt mehr.
    static func pickupDate(_ deadline: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        ([at(deadline, 9, -1, calendar)] + lastDayHours.map { at(deadline, $0, 0, calendar) }).first { $0 > now }
    }

    /// Rücksendefrist: zwei Tage vorher um 18 Uhr, bei kurzer Frist am Vorabend oder am Fristtag.
    static func returnDate(_ by: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        ([at(by, 18, -2, calendar), at(by, 18, -1, calendar)] + lastDayHours.map { at(by, $0, 0, calendar) }).first { $0 > now }
    }

    static func plans(shipments: [Shipment], returns: [ReturnCase], calendar: Calendar = TextLanguage.calendar, now: Date = .now,
                      enabled: Set<Kind> = Set(Kind.allCases)) -> [Plan] {
        var out: [Plan] = []
        for s in shipments where s.isOpen {
            let key = s.uuid.uuidString
            if enabled.contains(.expected), let e = s.expectedDate, !s.needsPickup {
                out.append(Plan(id: prefix + "exp." + key, date: at(e, 8, 0, calendar), title: s.displayTitle, body: T("remind.expected")))
            }
            if enabled.contains(.pickup), s.needsPickup, let d = s.pickupDeadline, let when = pickupDate(d, now: now, calendar: calendar) {
                let lastDay = calendar.isDate(when, inSameDayAs: d)
                out.append(Plan(id: prefix + "pick." + key, date: when, title: s.displayTitle,
                                body: T(lastDay ? "remind.pickup.today" : "remind.pickup", d.shortDay)))
            }
        }
        for r in returns {
            let key = r.uuid.uuidString
            switch r.phase {
            case .toSend:
                if enabled.contains(.returnBy), let by = r.returnBy, let when = returnDate(by, now: now, calendar: calendar) {
                    out.append(Plan(id: prefix + "ret." + key, date: when, title: r.title,
                                    body: T("remind.return", by.fullDay)))
                }
            case .waitingRefund:
                if enabled.contains(.refund), let by = r.refundBy {
                    out.append(Plan(id: prefix + "ref." + key, date: at(by, 10, 1, calendar), title: r.title,
                                    body: r.amountText.isEmpty ? T("remind.refund.none", r.title) : T("remind.refund", r.amountText)))
                }
            case .done:
                break
            }
        }
        return out
    }
}
