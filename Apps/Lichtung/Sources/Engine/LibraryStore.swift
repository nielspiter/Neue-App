import Foundation
import Observation
import Photos
import PhotoCore
import UIKit
import UserNotifications

/// Zustand der App: Fotozugriff, letzte Durchsicht, Gratis-Zähler, Gelöschtes je Monat. Alles nur auf diesem iPhone.
@MainActor
@Observable
final class LibraryStore {
    enum Access: Equatable { case notAsked, denied, limited, full }

    var access: Access = .notAsked
    /// Ergebnis der Durchsicht ohne Rücksicht auf die Entscheidungen. Nur hier wird etwas entfernt oder ergänzt.
    private(set) var base: LibraryReport?
    /// Was die App zeigt und vorschlägt: `base` nach allen Entscheidungen (behalten, gewählt, vorgemerkt).
    private(set) var shown: LibraryReport?
    var report: LibraryReport? {
        get { shown }
        set { install(newValue) }
    }
    /// Zählt jede neue oder geänderte Durchsicht (nicht jede Entscheidung), damit Ansichten Berechnetes nur dann erneuern.
    private(set) var reportVersion = 0
    /// Behalten, gewählt, vorgemerkt. Ändern nur über `decide`.
    private(set) var choices = Choices()
    /// Durchgang: Stand vor jeder Entscheidung, zum Zurücknehmen. Nach jedem Löschen leer, denn Gelöschtes lässt sich hier nicht
    /// zurückholen und darf nicht wieder als „vorgemerkt“ erscheinen (Nachprüfung 22.12.2026, Fehler 4.3).
    private(set) var passHistory: [Choices] = []
    /// Größen, die erst beim Vormerken gemessen wurden.
    private(set) var measured: [String: Int64] = [:]
    /// Offener Reiter; bleibt beim Sprachwechsel erhalten.
    var tab = "start"
    /// Durchgang öffnen (Menü, aufgeräumter Start, Mitteilung am Monatsersten).
    var showsPass = false {
        // Rückgängig gilt nur innerhalb eines Durchgangs, sonst nähme es auch Entscheidungen aus anderen Ansichten zurück.
        didSet { if showsPass != oldValue { passHistory = [] } }
    }
    var isScanning = false
    /// Weitere Screenshots werden gerade gelesen.
    var isReading = false
    var progress: Double = 0
    let isDemo: Bool
    var allowance: FreeAllowance
    var ledger: Ledger
    /// Gerade gelöscht → Seite „Gelöscht“ zeigen.
    var lastDeletion: DeletionResult?
    /// Gratis-Grenze erreicht → ruhiges Blatt zeigen.
    var limitReached = false
    /// Was an der Gratis-Grenze hängen blieb („112 davon löschen“).
    var pending: PendingDeletion?
    /// Echter Fehler beim Löschen (nicht: Rückfrage mit „Nicht erlauben“ beantwortet).
    var deleteFailed = false
    /// Die Mediathek hat sich seit der Durchsicht geändert: nichts gelöscht, Vorschläge erneuert.
    var libraryChanged = false
    /// Von einem Motiv bliebe kein Bild: erst fragen.
    var wipe: WipeWarning?
    /// Verkleinert, aber das Original wurde nicht gelöscht: Beide Fassungen liegen in Fotos, und die App sagt es.
    var bothKept: BothKept?
    private(set) var isDeleting = false
    @ObservationIgnored private let library: PhotoLibraryServing
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var isObserving = false
    @ObservationIgnored private var syncTask: Task<Void, Never>?
    /// Anzahl der Bilder beim letzten Abgleich: Sind es mehr geworden, lohnt eine neue Durchsicht.
    @ObservationIgnored private var knownCount: Int?
    @ObservationIgnored private var needsScan = false
    /// Monat, an dem man zuletzt war (gewählt oder darin entschieden), auch nach einem Neustart; sonst gilt die Voreinstellung.
    @ObservationIgnored private var chosenMonth: Date?
    /// Der Monat stammt von vor dem Start und wird einmal geprüft: Ist er erledigt, gilt wieder die Voreinstellung.
    @ObservationIgnored private var isRestoredMonth = false
    static let passMonthKey = "lichtung.pass.month"
    /// Erste Funde der laufenden ersten Durchsicht: nur zum Ansehen, gelöscht wird erst danach.
    private(set) var finds: [LibItem] = []
    /// Derselbe Zwischenstand mit seinen Gruppen, für die Bildfelder der neuen Gestaltung.
    private(set) var foundSoFar: LibraryReport?
    /// Steigt bei „Alle Daten löschen“: Eine noch laufende Durchsicht von davor wird dann verworfen statt wieder gespeichert.
    @ObservationIgnored private var epoch = 0
    @ObservationIgnored private let cancelReminder: () -> Void
    /// Ersatz für die echte Durchsicht in den Tests.
    @ObservationIgnored private let scanner: (() async -> LibraryReport)?
    /// Wohin Gelesenes und die letzte Durchsicht gespeichert werden; nil = Zwischenspeicher der App.
    @ObservationIgnored private let folder: URL?

    init(demo: Bool = DemoLibrary.isOn, library: PhotoLibraryServing = SystemPhotoLibrary(), defaults: UserDefaults = .standard,
         cancelReminder: @escaping () -> Void = LibraryStore.removeReminder, folder: URL? = nil, scanner: (() async -> LibraryReport)? = nil) {
        self.folder = folder
        self.scanner = scanner
        isDemo = demo
        self.library = library
        self.defaults = defaults
        self.cancelReminder = cancelReminder
        if demo {
            ledger = DemoLibrary.ledger()
            allowance = FreeAllowance(month: FreeAllowance.monthKey(DemoLibrary.today), used: 38)
            access = .full
            install(DemoLibrary.report())
            prepareDemo()
        } else {
            ledger = Ledger.load(defaults)
            allowance = FreeAllowance.load(defaults)
            access = Self.currentAccess()
            choices = Choices.load(defaults)
            chosenMonth = defaults.object(forKey: Self.passMonthKey) as? Date
            isRestoredMonth = chosenMonth != nil
            // Reste eines Verkleinerns, das mit der App beendet wurde.
            VideoShrinker.clear()
        }
    }

    /// Zustände für die Bildschirmfotos, je Startargument einer.
    private func prepareDemo() {
        let shot = UserDefaults.standard
        // Gleich der richtige Reiter, ohne Umweg über den Start.
        switch shot.string(forKey: "startTab") {
        case "series", "serie": tab = "series"
        case "me", "about": tab = "me"
        default: break
        }
        switch shot.string(forKey: "shotAccess") {
        case "limited": access = .limited
        case "denied": access = .denied
        case "ask": access = .notAsked
        default: break
        }
        switch shot.string(forKey: "shotState") {
        case "empty":
            var tidy = DemoLibrary.empty()
            if access == .limited {
                // Freigegeben ist nur, was auch da ist.
                tidy.scannedCount = tidy.items.count
                tidy.scannedBytes = tidy.items.reduce(0) { $0 + $1.bytes }
            }
            install(tidy)
            return
        case "scanning":
            install(nil)
            isScanning = true
            progress = 0.42
            return
        case "scanningFound":
            // Wie kurz vor dem Ende: Screenshots, Kopien und Serien sind schon da.
            var part = DemoLibrary.report()
            part.series = Array(part.series.prefix(24))
            part.duplicates = Array(part.duplicates.prefix(12))
            part.oldScreenshots = Array(part.oldScreenshots.prefix(90))
            let seen = part.applying(choices)
            install(nil)
            isScanning = true
            progress = 0.89
            finds = Self.finds(shown: seen)
            foundSoFar = seen
            return
        case "areaEmpty":
            // Nur der gezeigte Bereich ist leer; der Hauptknopf führt zum nächsten mit Fund. Seine Bilder gibt es dann auch nicht, sonst
            // stünde die abgelaufene Bordkarte unter „bleiben“.
            switch shot.string(forKey: "startTab") {
            case "series": base?.series = []
            case "expired":
                let gone = Set(base?.expired.map(\.id) ?? [])
                base?.items.removeAll { gone.contains($0.id) }
                base?.expired = []
            case "duplicates": base?.duplicates = []
            case "videos": base?.videos = []
            case "old": base?.oldScreenshots = []
            case "blurry": base?.blurry = []
            default: break
            }
            rederive()
        case "oneArea":
            // Nur Serien, sonst nichts.
            base?.expired = []
            base?.duplicates = []
            base?.oldScreenshots = []
            base?.videos = []
            base?.blurry = []
            rederive()
        case "twoAreas":
            // Zwei sehr ungleiche Bereiche, beide nur Screenshots.
            base?.series = []
            base?.duplicates = []
            rederive()
        case "tinyAreas":
            // Fast alles sind Serien; Duplikate und alte Screenshots sind winzig.
            // Erst lesen, dann schreiben: Beides in einer Zeile wäre ein gleichzeitiger Zugriff und beendet die App.
            let lastDuplicate = Array((base?.duplicates ?? []).suffix(1))
            let twoScreenshots = Array((base?.oldScreenshots ?? []).prefix(2))
            base?.duplicates = lastDuplicate
            base?.oldScreenshots = twoScreenshots
            rederive()
        case "onlyVideos":
            base?.expired = []
            base?.series = []
            base?.duplicates = []
            base?.oldScreenshots = []
            rederive()
        case "nothingSure":
            base?.expired.removeAll(where: \.isSure)
            rederive()
        case "failed": deleteFailed = true
        case "changed": libraryChanged = true
        default: break
        }
        guard let r = base else { return }
        // Nur auf den Fotos vom Durchgang ist schon entschieden, sonst fehlte es in der großen Zahl des Starts.
        if ScreenshotSupport.startTab == "pass" {
            let order = r.passOrder.map(\.id)
            let isDone = shot.bool(forKey: "shotPassDone")
            let places = isDone ? DemoLibrary.markedAtTheEnd : DemoLibrary.markedPlaces
            choices.trash = places.filter { $0 < order.count }.map { Choices.Mark(id: order[$0]) }
            choices.kept = Set(isDone ? order : Array(order.prefix(DemoLibrary.decidedPlaces))).subtracting(choices.trashIDs)
            // Damit der Pfeil zum Zurücknehmen zu sehen ist, wie nach echten Entscheidungen.
            var earlier = choices
            if !earlier.trash.isEmpty {
                earlier.trash.removeLast()
                passHistory = [earlier]
            }
        }
        // Weg-Stapel: aus den ersten drei Serien ist schon vorgemerkt, was gehen kann.
        if ScreenshotSupport.startTab == "marked" || shot.bool(forKey: "shotMarked") {
            choices.trash = (shown?.series ?? []).prefix(3).flatMap { s in s.deletable().map { Choices.Mark(id: $0.id) } }
        }
        if ScreenshotSupport.opens("kept") { choices.kept = Set(r.items.prefix(12).map(\.id)) }
        rederive()
        if shot.bool(forKey: "shotBalance") { deleteForPhoto(r) }
        if shot.bool(forKey: "shotLimit") {
            allowance.used = FreeAllowance.limit
            limitReached = true
        }
        if shot.bool(forKey: "shotPart") {
            pending = PendingDeletion(items: Array(r.oldScreenshots.prefix(164)), area: .oldScreenshots)
            limitReached = true
        }
    }

    /// Nur Bildschirmfoto (`-shotBalance YES`): eine Löschung aus den Beispieldaten, durchgerechnet wie eine echte. So stimmen Größen,
    /// Monatssumme und „Kann noch weg“ mit den anderen Seiten überein.
    private func deleteForPhoto(_ r: LibraryReport) {
        let gone = DemoLibrary.deleted(r)
        let bytes = ByteSum(gone).bytes
        let kept = DemoLibrary.varied(Self.survivors(of: gone, in: r, choices: choices))
        var after = r
        after.remove(Set(gone.map(\.id)))
        install(after)
        ledger.record(bytes: bytes, count: gone.count, area: .series, now: DemoLibrary.today)
        allowance.used = min(FreeAllowance.limit, allowance.used + gone.count)
        lastDeletion = DeletionResult(bytes: bytes, count: gone.count, area: .series, date: DemoLibrary.clock(),
                                      areas: Self.areas(for: gone, before: r, after: report), kept: kept,
                                      remaining: report?.proposed ?? ByteSum())
    }

    /// Nur Bildschirmfoto (`-shotWipe YES`): die Rückfrage „Kein Bild bliebe übrig“, sobald der Durchgang ganz offen ist.
    func showWipeForPhoto() {
        guard isDemo, UserDefaults.standard.bool(forKey: "shotWipe"), let s = base?.series.first else { return }
        wipe = WipeWarning(items: s.members.map(\.item), keep: [s.members[s.keepIndex].id], premium: false)
    }

    // MARK: Bericht und Entscheidungen

    private func install(_ report: LibraryReport?) {
        base = report
        if let r = base, r.motifs.isEmpty { base?.motifs = r.linkedMotifs() }
        rederive()
        reportVersion += 1
    }

    private func rederive() { shown = base?.applying(choices) }

    /// Jede Entscheidung läuft hier durch: merken und alle Vorschläge sofort danach richten.
    private func decide(_ change: (inout Choices) -> Void) {
        var next = choices
        change(&next)
        guard next != choices else { return }
        choices = next
        if !isDemo { next.save(defaults) }
        rederive()
    }

    /// Durchgang „Behalten“: Das Bild kommt in keinem Bereich mehr als Vorschlag vor.
    func keep(_ id: String) { decide { $0.keep([id]) } }

    /// Durchgang „Weg“: vormerken. Beruhte der Hinweis darauf, dass ein anderes Bild bleibt, wird das mitgemerkt.
    func mark(_ id: String) {
        var others: [String] = []
        if let hint = shown?.passHints()[id] {
            switch hint {
            case .series, .duplicate:
                let away = choices.trashIDs
                others = (base?.motifs.first { $0.contains(id) } ?? []).filter { $0 != id && !away.contains($0) }
            case .expired: break
            }
        }
        let favorite = base?.items.first { $0.id == id }?.isFavorite == true
        decide { $0.mark(id, because: others, favorite: favorite) }
        measure(id)
    }

    /// Eine Entscheidung im Durchgang, die sich mit `undoPass` zurücknehmen lässt.
    func decideInPass(_ id: String, keep stays: Bool) {
        passHistory.append(choices)
        if stays { keep(id) } else { mark(id) }
        if let month = base?.passMonth, month != chosenMonth { rememberMonth(month) }
    }

    private func rememberMonth(_ month: Date) {
        chosenMonth = month
        isRestoredMonth = false
        if !isDemo { defaults.set(month, forKey: Self.passMonthKey) }
    }

    /// Nach einem Neustart: Ein Monat, in dem nichts mehr offen ist, hält niemanden fest.
    private func settleRestoredMonth(_ report: LibraryReport) {
        guard isRestoredMonth, let month = chosenMonth else { return }
        isRestoredMonth = false
        let open = report.openByMonth(decided: choices.kept.union(choices.trashIDs))[month] ?? 0
        if open == 0 {
            chosenMonth = nil
            defaults.removeObject(forKey: Self.passMonthKey)
        }
    }

    /// Serie durchgesehen: Alles, was nicht bleibt, kommt auf den Weg-Stapel. Gelöscht wird erst dort, gesammelt.
    func markSeries(_ series: PhotoSeries) {
        let away = series.deletable().map(\.id)
        guard !away.isEmpty else { return }
        let stays = series.members.map(\.id).filter { !away.contains($0) }
        passHistory.append(choices)
        decide { next in for id in away { next.mark(id, because: stays) } }
        for id in away { measure(id) }
    }

    /// „Doch behalten“ auf dem Weg-Stapel. Anders als `keep` gilt es auch in allen gemerkten früheren Ständen: Der Pfeil „Zurücknehmen“ stellt
    /// einen ganzen Stand her und würde ein ausdrücklich gerettetes Bild sonst still wieder vormerken (Nachprüfung 27.12.2026, N1).
    func rescue(_ id: String) {
        for i in passHistory.indices { passHistory[i].keep([id]) }
        keep(id)
    }

    /// Eine vorgewählte Kopie oder ein vorgewähltes Ticket abwählen (`true`) oder wieder wählen. Gilt auch nach dem Verlassen der Seite (K1).
    func spare(_ id: String, _ stays: Bool) { decide { $0.spare(id, stays) } }

    /// Letzte Entscheidung im Durchgang oder in den Serien zurücknehmen.
    func undoPass() {
        guard let earlier = passHistory.popLast() else { return }
        restore(earlier)
    }

    /// Früheren Stand wiederherstellen. Vorgemerkt bleibt nur, was es noch gibt.
    func restore(_ earlier: Choices) {
        var next = earlier
        if let known = base?.knownIDs { next.unmark(next.trashIDs.subtracting(known)) }
        // Abgewähltes gehört nicht zum Durchgang und bleibt abgewählt.
        next.spared = choices.spared
        decide { $0 = next }
    }

    /// Serie: Dieses Bild bleibt. Gilt auch für „alle Vorschläge löschen“ und nach einem Neustart.
    /// Wie `rescue` in allen gemerkten früheren Ständen: „Zurücknehmen“ einer anderen Serie darf diese Wahl nicht verlieren (F1).
    func choose(_ id: String, in series: PhotoSeries) {
        let members = series.members.map(\.id)
        for i in passHistory.indices { passHistory[i].choose(id, among: members) }
        decide { $0.choose(id, among: members) }
    }

    /// „Alle behalten“: Serie verschwindet aus den Vorschlägen und kommt bei der nächsten Durchsicht nicht wieder.
    func keepSeries(_ series: PhotoSeries) {
        passHistory.append(choices)
        decide { $0.keep(series.members.map(\.id)) }
    }

    /// „Ich“: Behaltenes wieder vorschlagen lassen.
    func forgetKept() {
        decide {
            $0.kept = []
            $0.keepers = []
        }
    }

    /// Wie viele der sichtbaren Bilder bewusst behalten sind.
    var keptCount: Int {
        let stays = choices.protected
        guard !stays.isEmpty, let items = base?.items else { return 0 }
        return items.reduce(0) { $0 + (stays.contains($1.id) ? 1 : 0) }
    }

    func choosePassMonth(_ month: Date) {
        rememberMonth(month)
        passHistory = []
        base?.passMonth = month
        rederive()
        reportVersion += 1
    }

    /// Zuletzt zusammengestellter Weg-Stapel: Er wird in jedem Bereich gezeigt, aber nur neu gesucht, wenn sich etwas geändert hat.
    @ObservationIgnored private var stack: (marks: [Choices.Mark], version: Int, items: [LibItem])?

    /// Der Weg-Stapel aus allen Bereichen und Monaten mit gemessenen Größen, in der Reihenfolge des Vormerkens.
    func trashItems() -> [LibItem] {
        let marks = choices.trash, version = reportVersion
        guard !marks.isEmpty, let base else { return [] }
        if let stack, stack.version == version, stack.marks == marks { return stack.items.map(sized) }
        let ids = choices.trashIDs
        var byID: [String: LibItem] = [:]
        for item in base.items where ids.contains(item.id) { byID[item.id] = item }
        if byID.count < ids.count {
            let others = base.series.flatMap { $0.members.map(\.item) } + base.duplicates.flatMap(\.items)
            for item in others where ids.contains(item.id) && byID[item.id] == nil { byID[item.id] = item }
        }
        let items = marks.compactMap { byID[$0.id] }
        stack = (marks, version, items)
        return items.map(sized)
    }

    func sized(_ item: LibItem) -> LibItem { item.isEstimate ? item.sized(measured[item.id]) : item }

    /// Echte Größe eines vorgemerkten Bildes nachmessen, damit die Summe nicht schätzen muss.
    private func measure(_ id: String) {
        guard !isDemo, measured[id] == nil, let item = base?.items.first(where: { $0.id == id }), item.isEstimate else { return }
        Task { [weak self] in
            let bytes = await Task.detached(priority: .utility) { await SystemPhotoSource(remembers: false).size(of: item) }.value
            if let bytes { self?.measured[id] = bytes }
        }
    }

    static func currentAccess() -> Access {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized: return .full
        case .limited: return .limited
        case .notDetermined: return .notAsked
        default: return .denied
        }
    }

    var hasAccess: Bool { access == .full || access == .limited }

    func requestAccess() async {
        guard !isDemo else { return }
        #if DEBUG
        UITestSupport.asked += 1
        #endif
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        #if DEBUG
        UITestSupport.answered += 1
        #endif
        switch status {
        case .authorized: access = .full
        case .limited: access = .limited
        default: access = .denied
        }
        if hasAccess { await scan() }
    }

    /// Beim Start und bei jeder Rückkehr in die App: Zugriff prüfen, abgleichen, bei neuen Bildern neu durchsehen.
    func refresh() async {
        guard !isDemo else { return }
        access = Self.currentAccess()
        guard hasAccess else { return }
        if report == nil {
            // Die letzte Durchsicht sofort zeigen und im Hintergrund erneuern.
            let folder = folder
            if !Self.ignoresChanges, !isScanning,
               var saved = await Task.detached(priority: .userInitiated, operation: { ReportArchive.load(in: folder) }).value, report == nil {
                settleRestoredMonth(saved)
                if let chosenMonth { saved.passMonth = chosenMonth }
                install(saved)
                await sync()
            }
            await scan()
        } else if Self.ignoresChanges {
            return
        } else {
            dayChanged()
            await sync()
            if needsScan { await scan() }
        }
    }

    /// Beginn des heutigen Tages. Wechselt er, während die App offen ist, stimmen Gratis-Zähler, Abgelaufenes und Monat sofort wieder.
    private(set) var today: Date = Calendar.current.startOfDay(for: .now)

    /// Neuer Tag (oder Rückkehr in die App): Screenshots neu einordnen und den voreingestellten Monat des Durchgangs nachziehen.
    func dayChanged(now: Date = .now) {
        let start = Calendar.current.startOfDay(for: now)
        if start != today { today = start }
        guard !isDemo, let current = base else { return }
        var next = current
        next.placeScreenshots(now: now)
        // Nicht mitten im Durchgang und nicht gegen die eigene Wahl.
        if chosenMonth == nil, !showsPass { next.passMonth = PassMonth.preset(now: now) }
        guard next.expired.map(\.id) != current.expired.map(\.id) || next.oldScreenshots.map(\.id) != current.oldScreenshots.map(\.id)
                || next.passMonth != current.passMonth else { return }
        install(next)
    }

    func scan() async {
        // Eine nachgebaute Mediathek (Tests) hat keine Bilder zum Durchsehen.
        guard !isDemo, hasAccess, !isScanning, library is SystemPhotoLibrary || scanner != nil else { return }
        isScanning = true
        progress = 0
        needsScan = false
        #if DEBUG
        await UITestSupport.seedIfAsked()
        #endif
        if scanner == nil { startObserving() }
        let now = Date.now
        let update: @Sendable (Double) -> Void = { [weak self] value in
            Task { @MainActor [weak self] in self?.progress = value }
        }
        let limit = Self.videoLimit
        let started = epoch
        finds = []
        foundSoFar = nil
        // Nur bei der ersten Durchsicht ist die Seite noch leer; danach steht das letzte Ergebnis schon da.
        let decisions = choices
        let partial: @Sendable (LibraryReport) -> Void = { [weak self] snapshot in
            let seen = snapshot.applying(decisions)
            let items = LibraryStore.finds(shown: seen)
            Task { @MainActor [weak self] in self?.showFinds(items, report: seen, epoch: started) }
        }
        let wantsFinds = report == nil
        var result: LibraryReport
        if let scanner {
            result = await scanner()
        } else {
            result = await Task.detached(priority: .userInitiated) { () -> LibraryReport in
                let finder = LibraryScanner(videoLimit: limit)
                if wantsFinds { finder.onFound = partial }
                return await finder.scan(now: now, progress: update)
            }.value
        }
        guard started == epoch else {
            // Inzwischen „Alle Daten löschen“: Das alte Ergebnis verwerfen und gleich neu beginnen, sonst bliebe der Start bei
            // „sieht deine Mediathek durch“ stehen (Nachprüfung 22.12.2026, Fehler 4.6).
            FileCache.clear(in: folder)
            isScanning = false
            await scan()
            return
        }
        // Der Monat, an dem man war, bleibt.
        settleRestoredMonth(result)
        if let chosenMonth { result.passMonth = chosenMonth }
        install(result)
        finds = []
        foundSoFar = nil
        knownCount = result.scannedCount
        isScanning = false
        progress = 1
        // Für den nächsten Start merken (Zwischenspeicher auf diesem iPhone).
        remember(result, readings: true)
        // Was während der Durchsicht gelöscht wurde, gleich wieder herausnehmen.
        await sync()
    }

    /// Was bisher gefunden ist und in die große Zahl zählen wird, jedes Bild einmal. Behaltenes und Favoriten fehlen.
    nonisolated static func finds(in report: LibraryReport, choices: Choices) -> [LibItem] {
        finds(shown: report.applying(choices))
    }

    /// Dasselbe für einen Bericht nach allen Entscheidungen.
    nonisolated static func finds(shown report: LibraryReport) -> [LibItem] {
        LibraryReport.counted.flatMap { report.photos($0) }
    }

    /// Ein verspäteter älterer Stand oder einer von vor „Alle Daten löschen“ zählt nicht.
    func showFinds(_ items: [LibItem], report: LibraryReport? = nil, epoch started: Int) {
        guard started == epoch, isScanning, items.count >= finds.count else { return }
        finds = items
        foundSoFar = report
    }

    /// Speichert im Hintergrund. Kam „Alle Daten löschen“ dazwischen, wird gleich wieder aufgeräumt.
    private func remember(_ report: LibraryReport, readings: Bool = false) {
        guard scanner == nil else { return }
        let started = epoch, folder = folder
        Task { [weak self] in
            await Task.detached(priority: .utility) {
                if readings { ReadingCache.save(report.readings, in: folder) }
                ReportArchive.save(report, in: folder)
            }.value
            guard let self, started != self.epoch else { return }
            ReadingCache.clear(in: folder)
            ReportArchive.clear(in: folder)
        }
    }

    /// Nur in Prüf-Läufen kleiner, damit kein 100-MB-Video nötig ist.
    private static var videoLimit: Int64 {
        #if DEBUG
        let test = UserDefaults.standard.integer(forKey: "uiTestVideoLimit")
        if test > 0 { return Int64(test) }
        #endif
        return LibraryScanner.largeVideoBytes
    }

    /// Nur in Prüf-Läufen: Die App bekommt Änderungen der Mediathek nicht mit, um den Schutz vor dem Löschen allein zu prüfen.
    private static var ignoresChanges: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "uiTestNoObserver")
        #else
        return false
        #endif
    }

    /// Weitere ungelesene Screenshots lesen (je Tipp höchstens 400).
    func readMoreScreenshots() async {
        guard !isDemo, !isReading, !isScanning, let next = report?.nextUnread(limit: LibraryScanner.screenshotsPerRun), !next.isEmpty else { return }
        isReading = true
        let started = epoch
        progress = 0
        let update: @Sendable (Double) -> Void = { [weak self] value in
            Task { @MainActor [weak self] in self?.progress = value }
        }
        let fresh = await Task.detached(priority: .userInitiated) { await LibraryScanner().readMore(next, progress: update) }.value
        if started == epoch, var current = base {
            current.take(fresh, tried: next, now: .now)
            install(current)
            ReadingCache.save(current.readings, in: folder)
        }
        isReading = false
    }

    // MARK: Abgleich mit der Mediathek

    private func startObserving() {
        guard !isObserving else { return }
        isObserving = true
        if Self.ignoresChanges { return }
        library.observe { [weak self] in
            Task { @MainActor [weak self] in self?.libraryDidChange() }
        }
    }

    /// Änderungen kommen oft in Schüben: kurz sammeln, dann einmal abgleichen.
    private func libraryDidChange() {
        syncTask?.cancel()
        syncTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            await self?.sync()
        }
    }

    /// Gelöschte Bilder und neue Favoriten aus den Vorschlägen nehmen.
    func sync() async {
        guard !isDemo, let current = base, !isDeleting else { return }
        let known = current.knownIDs
        let ids = Array(known)
        let library = self.library
        let (status, count) = await Task.detached(priority: .userInitiated) { (library.status(of: ids), library.assetCount()) }.value
        guard !isDeleting, var next = base else { return }
        // Zwischenzeitlich neu durchgesehen: Bilder, die nicht abgefragt wurden, gelten als vorhanden.
        var full = status
        for item in next.items where !known.contains(item.id) { full[item.id] = item.isFavorite }
        let removed = next.items.filter { full[$0.id] == nil }.count
        next.sync(with: full)
        let missing = known.subtracting(status.keys)
        // Vormerkungen verschwundener Bilder fallen weg. „Behalten“ bleibt gemerkt: Bei begrenztem Zugriff sind Bilder nur nicht sichtbar.
        if choices.trash.contains(where: { missing.contains($0.id) }) {
            choices.unmark(missing)
            choices.save(defaults)
        }
        // Nach dem Vormerken in der Fotos-App zum Favoriten gemacht: vom Stapel nehmen (Fehler 4.4).
        let loved = Set(choices.trash.filter { $0.favorite != true && status[$0.id] == true }.map(\.id))
        if !loved.isEmpty { dropFromStack(loved) }
        install(next)
        if let knownCount, count > knownCount - removed { needsScan = true }
        self.knownCount = count
    }

    private func dropFromStack(_ ids: Set<String>) {
        decide { $0.unmark(ids) }
        for i in passHistory.indices { passHistory[i].unmark(ids) }
    }

    // MARK: Löschen

    /// Löscht nach iOS-Rückfrage. Prüft vorher die Gratis-Grenze und ob der Vorschlag noch stimmt. Danach „Gelöscht“.
    /// Gezählt wird nur, was wirklich gelöscht wurde. `allowWipe` = Die Person hat ausdrücklich zugestimmt, dass von einem Motiv nichts bleibt.
    /// `replacement` = Kennung der kleineren Fassung, die an die Stelle tritt: Ist sie nicht mehr da, wird nichts gelöscht. Was dann zu sagen
    /// ist, sagt `replace`.
    func delete(_ items: [LibItem], area: AreaKind?, premium: Bool, allowWipe: Bool = false, replacement: String? = nil) async -> Bool {
        var seen = Set<String>()
        let unique = items.filter { seen.insert($0.id).inserted }.map(sized)
        guard !unique.isEmpty, !isDeleting else { return false }
        let now = isDemo ? DemoLibrary.today : Date.now
        guard allowance.allows(unique.count, premium: premium, now: now) else {
            // Ein Ersatz wird nie vorgemerkt: Später wäre nicht mehr geprüft, ob es die neue Fassung noch gibt.
            if replacement != nil { return false }
            pending = PendingDeletion(items: unique, area: area, allowWipe: allowWipe)
            limitReached = true
            return false
        }
        isDeleting = true
        let before = base
        var gone = Set(unique.map(\.id))
        // Schon vorher nicht mehr da: aus den Listen nehmen, aber nicht zählen.
        var missing = Set<String>()
        var refused = 0
        if !isDemo {
            let library = self.library
            let check = DeletionGuard.idsToCheck(unique.map(\.id), in: before, choices: choices) + (replacement.map { [$0] } ?? [])
            let status = await Task.detached(priority: .userInitiated) { library.status(of: check) }.value
            if let replacement, status[replacement] == nil || unique.contains(where: { $0.id == replacement }) {
                isDeleting = false
                await sync()
                return false
            }
            let ids: [String]
            switch DeletionGuard.check(unique.map(\.id), area: area, report: before, choices: choices, library: status, allowWipe: allowWipe) {
            case .allowed(let present):
                ids = present
            case .wipes(let keep):
                isDeleting = false
                wipe = WipeWarning(items: unique, keep: keep, premium: premium)
                return false
            case .favorites(let ids):
                isDeleting = false
                libraryChanged = true
                dropFromStack(Set(ids))
                await sync()
                return false
            case .changed:
                isDeleting = false
                libraryChanged = replacement == nil
                needsScan = true
                await sync()
                Task { await refresh() }
                return false
            }
            missing = gone.subtracting(ids)
            do {
                gone = try await library.delete(ids)
                refused = Set(ids).subtracting(gone).count
            } catch {
                isDeleting = false
                // „Nicht erlauben“ in der iOS-Rückfrage ist kein Fehler; alles andere sagen wir.
                if replacement == nil, !DeletionGuard.isUserCancel(error) { deleteFailed = true }
                await sync()
                return false
            }
            guard !gone.isEmpty else {
                isDeleting = false
                deleteFailed = replacement == nil
                await sync()
                return false
            }
        }
        isDeleting = false
        let deleted = unique.filter { gone.contains($0.id) }
        let bytes = deleted.reduce(0) { $0 + $1.bytes }
        allowance = allowance.recording(deleted.count, premium: premium, now: now)
        let estimated = deleted.contains(where: \.isEstimate)
        ledger.record(bytes: bytes, count: deleted.count, area: area, now: now, isEstimate: estimated)
        if !isDemo {
            allowance.save(defaults)
            ledger.save(defaults)
        }
        let kept = Self.survivors(of: deleted, in: before, choices: choices, missing: missing)
        let removed = gone.union(missing)
        choices.forget(removed)
        passHistory = []
        if !isDemo { choices.save(defaults) }
        if var after = base {
            after.remove(removed)
            install(after)
            if !isDemo { remember(after) }
        }
        if let knownCount { self.knownCount = knownCount - removed.count }
        pending = nil
        lastDeletion = DeletionResult(bytes: bytes, count: deleted.count, area: area, date: now,
                                      areas: Self.areas(for: deleted, before: before, after: report), kept: kept,
                                      remaining: report?.proposed ?? ByteSum(), isEstimate: estimated, refused: refused)
        return true
    }

    // MARK: Verkleinertes Video

    /// Vor dem Verkleinern: Darf das Original danach überhaupt gelöscht werden? Sonst kommt gleich das Grenz-Blatt, nicht erst, wenn schon
    /// eine zweite Fassung in Fotos liegt.
    func mayReplace(premium: Bool) -> Bool {
        if allowance.allows(1, premium: premium, now: isDemo ? DemoLibrary.today : Date.now) { return true }
        pending = nil
        limitReached = true
        return false
    }

    /// Löscht das Original nach der iOS-Rückfrage, wenn es die geprüfte neue Fassung (`copy`) noch gibt. Bleibt das Original, aus welchem
    /// Grund auch immer, sagt die App, dass beide da sind.
    func replace(_ original: LibItem, with copy: String, premium: Bool) async -> Bool {
        if await delete([original], area: .videos, premium: premium, replacement: copy) { return true }
        if await isThere([original.id, copy]) {
            bothKept = BothKept(original: original.id, copy: copy)
        } else {
            libraryChanged = true
        }
        return false
    }

    /// „Neue Fassung entfernen“: löscht nur sie und nur, solange es das Original noch gibt. Sie war nie ein Fund der App, darum zählt sie weder
    /// für die Gratis-Grenze noch in der Bilanz.
    func removeCopy(_ both: BothKept) async -> Bool {
        bothKept = nil
        guard !isDemo, !isDeleting, both.copy != both.original else { return false }
        isDeleting = true
        guard await isThere([both.original, both.copy]) else {
            isDeleting = false
            libraryChanged = true
            await sync()
            return false
        }
        var isGone = false
        do {
            isGone = try await library.delete([both.copy]).contains(both.copy)
            if !isGone { deleteFailed = true }
        } catch {
            if !DeletionGuard.isUserCancel(error) { deleteFailed = true }
        }
        isDeleting = false
        await sync()
        return isGone
    }

    private func isThere(_ ids: [String]) async -> Bool {
        if isDemo { return true }
        let library = self.library
        let status = await Task.detached(priority: .userInitiated) { library.status(of: ids) }.value
        return ids.allSatisfy { status[$0] != nil }
    }

    /// Von dem, was an der Gratis-Grenze hängen blieb, so viele löschen, wie diesen Monat noch gratis sind.
    func deletePendingWithinLimit() async -> Bool {
        guard let pending, freeLeft > 0 else { return false }
        return await delete(Array(pending.items.prefix(freeLeft)), area: pending.area, premium: false, allowWipe: pending.allowWipe)
    }

    /// Das Abo gilt jetzt: Das Grenz-Blatt schließt sich und bietet keinen Teil und keinen Kauf mehr an. Gelöscht wird dabei nichts. Die
    /// gemerkte Auswahl steht unverändert auf der Seite darunter, mit dem Löschknopf für alle (Nachprüfung 27.12.2026, K3).
    func limitLifted(hasAccess: Bool) {
        guard hasAccess, limitReached else { return }
        limitReached = false
        pending = nil
    }

    /// Antwort auf „Von einem Motiv bliebe kein Bild“: je ein Bild behalten oder wirklich alle löschen.
    func resolveWipe(_ warning: WipeWarning, keepOne: Bool) async -> Bool {
        wipe = nil
        guard keepOne else { return await delete(warning.items, area: nil, premium: warning.premium, allowWipe: true) }
        for id in warning.keep { rescue(id) }
        return await delete(warning.items.filter { !warning.keep.contains($0.id) }, area: nil, premium: warning.premium)
    }

    /// Abschnitte für die Seite „Gelöscht“: je Bereich, was weg ist und was noch weg könnte, die größte zuerst. Jedes Bild zählt einmal.
    static func areas(for items: [LibItem], before: LibraryReport?, after: LibraryReport?) -> [DeletionResult.Area] {
        var place: [String: AreaKind] = [:]
        for kind in LibraryReport.counted {
            guard let before else { break }
            // Auch selbst Gewähltes zählt zu seinem Bereich: „Zum Prüfen“, Ungelesenes, ein vorgemerktes bestes Bild.
            let ids: [String]
            switch kind {
            case .expired: ids = before.expired.map(\.id)
            case .series: ids = before.series.flatMap { $0.members.map(\.id) }
            case .duplicates: ids = before.duplicates.flatMap { $0.items.map(\.id) }
            default: ids = before.oldScreenshots.map(\.id)
            }
            for id in ids where place[id] == nil { place[id] = kind }
        }
        var result = LibraryReport.counted.map { DeletionResult.Area(kind: $0, remaining: after?.bytes($0) ?? 0, remainingCount: after?.photos($0).count ?? 0) }
        var other = DeletionResult.Area(kind: nil)
        for item in items {
            if let kind = place[item.id], let i = result.firstIndex(where: { $0.kind == kind }) {
                result[i].freed += item.bytes
                result[i].freedCount += 1
            } else {
                other.freed += item.bytes
                other.freedCount += 1
            }
        }
        result.append(other)
        let found = result.filter { $0.total > 0 }
        return found.indices.sorted { found[$0].total == found[$1].total ? $0 < $1 : found[$0].total > found[$1].total }.map { found[$0] }
    }

    /// Aus jeder Serie, aus der gelöscht wurde, das Bild, das bleibt. Bliebe keins, steht sie nicht in der Liste.
    static func survivors(of items: [LibItem], in report: LibraryReport?, choices: Choices, missing: Set<String> = []) -> [LibItem] {
        guard let report else { return [] }
        let gone = Set(items.map(\.id)), away = choices.trashIDs.union(missing).union(gone)
        return report.series.compactMap { s in
            guard s.members.contains(where: { gone.contains($0.id) }) else { return nil }
            let left = s.members.filter { !away.contains($0.id) }
            if let own = left.first(where: { choices.keepers.contains($0.id) }) { return own.item }
            guard !left.isEmpty else { return nil }
            return left[SeriesGrouping.best(left.map(\.metrics)).index].item
        }
    }

    /// Wie viele man diesen Monat noch gratis löschen kann.
    var freeLeft: Int { allowance.remaining(now: isDemo ? DemoLibrary.today : max(today, .now)) }

    // MARK: Erinnerung „Monats-Lichtung“ (lokal, am 1. um 9:00)

    static let reminderKey = "lichtung.monthlyReminder"
    static let reminderID = "lichtung.monthly"

    nonisolated static func removeReminder() { clearReminder(in: UNUserNotificationCenter.current()) }

    /// Die geplante Erinnerung und die schon angezeigte: Nach „Alle Daten löschen“ bleibt keine Mitteilung stehen (K5).
    nonisolated static func clearReminder(in center: ReminderCenter) {
        let ids = ["lichtung.monthly"]
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
    }

    /// Ist die Erinnerung wirklich geplant und darf sie erscheinen? Nur dann zeigt „Ich“ sie als eingeschaltet.
    static func reminderIsActive() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let status = await center.notificationSettings().authorizationStatus
        guard status == .authorized || status == .provisional else { return false }
        return await center.pendingNotificationRequests().contains { $0.identifier == reminderID }
    }

    /// Nach einem Sprachwechsel mit neuem Text planen.
    static func renewReminder(title: String, body: String) async {
        guard await reminderIsActive() else { return }
        _ = await setMonthlyReminder(true, title: title, body: body)
    }

    /// Der 1. um 9:00, immer gregorianisch: Der Durchgang danach zeigt den gregorianischen Vormonat.
    static var reminderDay: DateComponents {
        var when = DateComponents()
        when.calendar = TextLanguage.calendar
        when.day = 1
        when.hour = 9
        return when
    }

    static func setMonthlyReminder(_ on: Bool, title: String, body: String) async -> Bool {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [reminderID])
        guard on else { return true }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        let trigger = UNCalendarNotificationTrigger(dateMatching: reminderDay, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: reminderID, content: content, trigger: trigger))
        return true
    }

    /// „Alle Daten löschen“: alles, was die App auf diesem iPhone gemerkt hat, auch Zwischenspeicher, Sprache und die geplante
    /// Erinnerung. Nur der Gratis-Zähler des laufenden Monats bleibt; das steht in der Rückfrage (Nachprüfung 22.12.2026, Fehler 15).
    func resetLocalData() {
        epoch += 1
        cancelReminder()
        ledger = Ledger()
        choices = Choices()
        passHistory = []
        measured = [:]
        pending = nil
        wipe = nil
        bothKept = nil
        lastDeletion = nil
        chosenMonth = nil
        isRestoredMonth = false
        finds = []
        foundSoFar = nil
        tab = "start"
        for key in [Ledger.key, Choices.key, "lichtung.pass.kept", "lichtung.series.kept", Self.reminderKey, LichtLanguage.key, "core.positiveMoments",
                    "core.reviewAskedVersion", FirstOffer.key, Self.passMonthKey, LookVariant.storageKey] {
            defaults.removeObject(forKey: key)
        }
        if isDemo { return }
        ReadingCache.clear(in: folder)
        VideoShrinker.clear()
        FileCache.clear(in: folder)
        ReportArchive.clear(in: folder)
        // Auch das gerade Angezeigte (erkannte Titelzeilen) vergessen; beim nächsten Öffnen wird neu durchgesehen.
        install(nil)
    }
}

/// Die zwei Aufrufe der Mitteilungszentrale zum Aufräumen, damit die Tests sie nachstellen können.
protocol ReminderCenter {
    func removePendingNotificationRequests(withIdentifiers identifiers: [String])
    func removeDeliveredNotifications(withIdentifiers identifiers: [String])
}

extension UNUserNotificationCenter: ReminderCenter {}

/// Original und verkleinerte Fassung eines Videos, die beide in Fotos liegen (Kennungen).
struct BothKept: Equatable, Identifiable {
    let original: String
    let copy: String
    var id: String { copy }
}

/// Löschwunsch, der größer war als die Gratis-Grenze.
struct PendingDeletion: Equatable {
    let items: [LibItem]
    let area: AreaKind?
    var allowWipe = false
}

/// Lädt kleine Vorschaubilder aus der Mediathek.
enum ThumbLoader {
    struct Thumb {
        let image: UIImage
        /// Mitte des Motivs, von oben links, 0 bis 1.
        let focus: CGPoint
    }

    /// Einmal gefundene Motive, damit beim Rollen nichts doppelt gerechnet wird.
    private static let found = NSCache<NSString, NSValue>()
    /// Die Motivsuche wartet blockierend. Auf den gemeinsamen Hintergrundfäden belegten viele Vorschaubilder zugleich alle Fäden,
    /// und nichts ging mehr weiter. Darum eigene Fäden, höchstens zwei.
    private static let seeker: OperationQueue = {
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 2
        queue.qualityOfService = .userInitiated
        return queue
    }()

    static func thumb(_ item: LibItem, frame: CGSize, scale: CGFloat) async -> Thumb? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [item.id], options: nil).firstObject else { return nil }
        let side = max(120, max(frame.width, frame.height) * scale)
        guard let cg = await SystemPhotoSource.load(asset, side: side).image else { return nil }
        return Thumb(image: UIImage(cgImage: cg), focus: await focus(of: item, cg, frame: frame))
    }

    private static func focus(of item: LibItem, _ cg: CGImage, frame: CGSize) async -> CGPoint {
        if item.isScreenshot { return PhotoCrop.screenshot }
        guard PhotoCrop.cutsMuch(CGSize(width: cg.width, height: cg.height), in: frame) else { return PhotoCrop.center }
        if let known = found.object(forKey: item.id as NSString) { return known.cgPointValue }
        // Schon weggerollt: nicht mehr suchen und nichts merken.
        if Task.isCancelled { return PhotoCrop.center }
        let point = await withCheckedContinuation { done in
            seeker.addOperation { done.resume(returning: LibraryScanner.focus(cg) ?? PhotoCrop.center) }
        }
        found.setObject(NSValue(cgPoint: point), forKey: item.id as NSString)
        return point
    }
}
