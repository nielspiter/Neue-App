import Foundation
import Observation
import Photos
import UIKit
import UserNotifications

/// Zustand der App: Fotozugriff, letzte Durchsicht, Gratis-Zähler, Bilanz. Alles nur auf diesem iPhone.
@MainActor
@Observable
final class LibraryStore {
    enum Access: Equatable { case notAsked, denied, limited, full }

    var access: Access = .notAsked
    var report: LibraryReport? { didSet { reportVersion += 1 } }
    /// Zählt jede Änderung des Berichts, damit Ansichten Berechnetes nur dann erneuern.
    private(set) var reportVersion = 0
    var isScanning = false
    /// Weitere Screenshots werden gerade gelesen.
    var isReading = false
    var progress: Double = 0
    let isDemo: Bool
    var allowance: FreeAllowance
    var ledger: Ledger
    /// Gerade gelöscht → Bilanz zeigen.
    var lastDeletion: DeletionResult?
    /// Gratis-Grenze erreicht → ruhiges Blatt zeigen.
    var limitReached = false
    /// Was an der Gratis-Grenze hängen blieb („112 davon löschen“).
    var pending: PendingDeletion?
    /// Echter Fehler beim Löschen (nicht: Rückfrage mit „Nicht erlauben“ beantwortet).
    var deleteFailed = false
    /// Die Mediathek hat sich seit der Durchsicht geändert: nichts gelöscht, Vorschläge erneuert.
    var libraryChanged = false
    private(set) var isDeleting = false
    /// Was im Durchgang zum Löschen gesammelt wurde (Kennungen).
    var passTrash: [String] = []
    /// Bewusst behalten: bleibt auf diesem iPhone gespeichert und kommt im Durchgang nicht wieder (Nachbesserung nach 40 Videos).
    var passKept: Set<String> = [] {
        didSet { if !isDemo { defaults.set(Array(passKept), forKey: Self.keptKey) } }
    }
    static let keptKey = "lichtung.pass.kept"
    /// Serien, bei denen „Alle behalten“ gewählt wurde (Kennungen der Bilder); kommen nicht wieder.
    var seriesKept: Set<String> = [] {
        didSet { if !isDemo { defaults.set(Array(seriesKept), forKey: Self.seriesKeptKey) } }
    }
    static let seriesKeptKey = "lichtung.series.kept"

    @ObservationIgnored private let library: PhotoLibraryServing
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var isObserving = false
    @ObservationIgnored private var syncTask: Task<Void, Never>?
    /// Anzahl der Bilder beim letzten Abgleich: Sind es mehr geworden, lohnt eine neue Durchsicht.
    @ObservationIgnored private var knownCount: Int?
    @ObservationIgnored private var needsScan = false

    init(demo: Bool = DemoLibrary.isOn, library: PhotoLibraryServing = SystemPhotoLibrary(), defaults: UserDefaults = .standard) {
        isDemo = demo
        self.library = library
        self.defaults = defaults
        if demo {
            access = .full
            report = DemoLibrary.report()
            ledger = DemoLibrary.ledger()
            allowance = FreeAllowance(month: FreeAllowance.monthKey(.now), used: 38)
            if UserDefaults.standard.bool(forKey: "shotBalance") { lastDeletion = DemoLibrary.deletion }
            if UserDefaults.standard.bool(forKey: "shotLimit") {
                allowance.used = FreeAllowance.limit
                limitReached = true
            }
            if let r = report {
                // Durchgang: 23 Bilder schon auf dem Weg-Stapel
                passTrash = Array(r.passOrder.dropFirst(60).prefix(23).map(\.id))
                // Bildschirmfoto mit einem Foto statt des Screenshots zuerst
                if UserDefaults.standard.bool(forKey: "shotPassPhoto") { passKept = Set(r.expired.map(\.id)) }
            }
        } else {
            ledger = Ledger.load(defaults)
            allowance = FreeAllowance.load(defaults)
            access = Self.currentAccess()
            passKept = Set(defaults.stringArray(forKey: Self.keptKey) ?? [])
            seriesKept = Set(defaults.stringArray(forKey: Self.seriesKeptKey) ?? [])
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
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        switch status {
        case .authorized: access = .full
        case .limited: access = .limited
        default: access = .denied
        }
        if hasAccess {
            #if DEBUG
            await UITestSupport.seedIfAsked()
            #endif
            await scan()
        }
    }

    /// Beim Start und bei jeder Rückkehr in die App: Zugriff prüfen, abgleichen, bei neuen Bildern neu durchsehen.
    func refresh() async {
        guard !isDemo else { return }
        access = Self.currentAccess()
        guard hasAccess else { return }
        if report == nil {
            await scan()
        } else if Self.ignoresChanges {
            return
        } else {
            await sync()
            if needsScan { await scan() }
        }
    }

    func scan() async {
        guard !isDemo, hasAccess, !isScanning else { return }
        isScanning = true
        progress = 0
        needsScan = false
        startObserving()
        let now = Date.now
        let update: @Sendable (Double) -> Void = { [weak self] value in
            Task { @MainActor [weak self] in self?.progress = value }
        }
        let limit = Self.videoLimit
        var result = await Task.detached(priority: .userInitiated) { () -> LibraryReport in
            await LibraryScanner(videoLimit: limit).scan(now: now, progress: update)
        }.value
        // Schon ganz auf „behalten“ gesetzte Serien nicht wieder zeigen; der gewählte Monat bleibt.
        result.series.removeAll { s in s.members.allSatisfy { seriesKept.contains($0.id) } }
        if let month = report?.passMonth { result.passMonth = month }
        report = result
        knownCount = result.scannedCount
        isScanning = false
        progress = 1
        // Was während der Durchsicht gelöscht wurde, gleich wieder herausnehmen.
        await sync()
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
        progress = 0
        let update: @Sendable (Double) -> Void = { [weak self] value in
            Task { @MainActor [weak self] in self?.progress = value }
        }
        let fresh = await Task.detached(priority: .userInitiated) { await LibraryScanner().readMore(next, progress: update) }.value
        report?.take(fresh, tried: next, now: .now)
        if let readings = report?.readings { ReadingCache.save(readings) }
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
        guard !isDemo, let current = report, !isDeleting else { return }
        let ids = Array(Set(current.items.map(\.id) + current.series.flatMap { $0.members.map(\.id) }
            + current.duplicates.flatMap { $0.items.map(\.id) }))
        let library = self.library
        let (status, count) = await Task.detached(priority: .userInitiated) { (library.status(of: ids), library.assetCount()) }.value
        guard !isDeleting, var next = report else { return }
        let known = Set(ids)
        // Zwischenzeitlich neu durchgesehen: Bilder, die nicht abgefragt wurden, gelten als vorhanden.
        var full = status
        for item in next.items where !known.contains(item.id) { full[item.id] = item.isFavorite }
        let removed = next.items.filter { full[$0.id] == nil }.count
        next.sync(with: full)
        report = next
        let missing = Set(ids).subtracting(status.keys)
        passTrash.removeAll { missing.contains($0) }
        if let knownCount, count > knownCount - removed { needsScan = true }
        self.knownCount = count
    }

    /// „Alle behalten“: Serie verschwindet aus den Vorschlägen und kommt bei der nächsten Durchsicht nicht wieder.
    func keepSeries(_ series: PhotoSeries) {
        seriesKept.formUnion(series.members.map(\.id))
        report?.series.removeAll { $0.id == series.id }
    }

    // MARK: Löschen

    /// Löscht nach iOS-Rückfrage. Prüft vorher die Gratis-Grenze und ob der Vorschlag noch stimmt. Danach Bilanz.
    /// Gezählt wird nur, was wirklich gelöscht wurde.
    func delete(_ items: [LibItem], area: AreaKind?, premium: Bool) async -> Bool {
        var seen = Set<String>()
        let unique = items.filter { seen.insert($0.id).inserted }
        guard !unique.isEmpty, !isDeleting else { return false }
        let now = Date.now
        guard allowance.allows(unique.count, premium: premium, now: now) else {
            pending = PendingDeletion(items: unique, area: area)
            limitReached = true
            return false
        }
        isDeleting = true
        let before = report
        var gone = Set(unique.map(\.id))
        // Schon vorher nicht mehr da: aus den Listen nehmen, aber nicht zählen.
        var missing = Set<String>()
        if !isDemo {
            let library = self.library
            let check = DeletionGuard.idsToCheck(unique.map(\.id), in: before)
            let status = await Task.detached(priority: .userInitiated) { library.status(of: check) }.value
            guard case .allowed(let ids) = DeletionGuard.check(unique.map(\.id), area: area, report: before, library: status) else {
                isDeleting = false
                libraryChanged = true
                needsScan = true
                await sync()
                Task { await refresh() }
                return false
            }
            missing = gone.subtracting(ids)
            do {
                gone = try await library.delete(ids)
            } catch {
                isDeleting = false
                // „Nicht erlauben“ in der iOS-Rückfrage ist kein Fehler; alles andere sagen wir.
                if !DeletionGuard.isUserCancel(error) { deleteFailed = true }
                await sync()
                return false
            }
            guard !gone.isEmpty else {
                isDeleting = false
                deleteFailed = true
                await sync()
                return false
            }
        }
        isDeleting = false
        let deleted = unique.filter { gone.contains($0.id) }
        let bytes = deleted.reduce(0) { $0 + $1.bytes }
        allowance = allowance.recording(deleted.count, premium: premium, now: now)
        ledger.record(bytes: bytes, count: deleted.count, area: area, now: now)
        if !isDemo {
            allowance.save(defaults)
            ledger.save(defaults)
        }
        let lines = Self.lines(for: deleted, in: before)
        report?.remove(gone.union(missing))
        if let knownCount { self.knownCount = knownCount - gone.count - missing.count }
        passTrash.removeAll { gone.contains($0) || missing.contains($0) }
        pending = nil
        lastDeletion = DeletionResult(bytes: bytes, count: deleted.count, area: area, date: now,
                                      lines: lines, remaining: report?.proposedBytes ?? 0)
        return true
    }

    /// Von dem, was an der Gratis-Grenze hängen blieb, so viele löschen, wie diesen Monat noch gratis sind.
    func deletePendingWithinLimit() async -> Bool {
        guard let pending, freeLeft > 0 else { return false }
        return await delete(Array(pending.items.prefix(freeLeft)), area: pending.area, premium: false)
    }

    /// Posten für den Auszug der Bilanz: abgelaufene Screenshots einzeln (bis 5), der Rest nach Art zusammengefasst,
    /// größte zuerst.
    static func lines(for items: [LibItem], in report: LibraryReport?) -> [DeletionLine] {
        var single: [DeletionLine] = []
        var groups: [String: (bytes: Int64, count: Int)] = [:]
        var order: [String] = []
        func add(_ title: String, _ bytes: Int64) {
            if groups[title] == nil { order.append(title) }
            groups[title, default: (0, 0)].bytes += bytes
            groups[title, default: (0, 0)].count += 1
        }
        let sorted = items.sorted { $0.bytes > $1.bytes }
        for item in sorted {
            if let shot = report?.expired.first(where: { $0.id == item.id }) {
                if single.count < 5 { single.append(DeletionLine(title: shot.displayTitle, bytes: item.bytes)) }
                else { add(AreaKind.expired.title, item.bytes) }
            } else if report?.series.contains(where: { s in s.members.contains { $0.id == item.id } }) == true {
                add(AreaKind.series.title, item.bytes)
            } else if report?.duplicates.contains(where: { g in g.extras.contains { $0.id == item.id } }) == true {
                add(AreaKind.duplicates.title, item.bytes)
            } else if item.isVideo {
                add(T("balance.line.videos"), item.bytes)
            } else if item.isScreenshot {
                add(T("balance.line.screenshots"), item.bytes)
            } else {
                add(T("balance.line.photos"), item.bytes)
            }
        }
        let grouped = order.map { t in DeletionLine(title: T("balance.line.count", t, groups[t]?.count ?? 0), bytes: groups[t]?.bytes ?? 0) }
        return single + grouped.sorted { $0.bytes > $1.bytes }
    }

    /// Wie viele man diesen Monat noch gratis löschen kann.
    var freeLeft: Int { allowance.remaining(now: .now) }

    // MARK: Erinnerung „Monats-Lichtung“ (lokal, am 1. um 9:00)

    static let reminderKey = "lichtung.monthlyReminder"
    static let reminderID = "lichtung.monthly"

    static func setMonthlyReminder(_ on: Bool, title: String, body: String) async -> Bool {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [reminderID])
        guard on else { return true }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        var when = DateComponents()
        when.day = 1
        when.hour = 9
        let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: reminderID, content: content, trigger: trigger))
        return true
    }

    /// Alle Daten der App auf diesem iPhone löschen (Bilanz, Zähler bleibt bis Monatsende).
    func resetLocalData() {
        ledger = Ledger()
        ledger.save(defaults)
        ReadingCache.clear()
        passTrash = []
        passKept = []
        seriesKept = []
    }
}

/// Löschwunsch, der größer war als die Gratis-Grenze.
struct PendingDeletion: Equatable {
    let items: [LibItem]
    let area: AreaKind?
}

/// Lädt kleine Vorschaubilder aus der Mediathek.
enum ThumbLoader {
    static func image(id: String, side: CGFloat) async -> UIImage? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject else { return nil }
        return await LibraryScanner.load(asset, side: side).image.map { UIImage(cgImage: $0) }
    }
}
