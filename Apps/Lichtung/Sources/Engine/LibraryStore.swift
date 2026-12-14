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
    var report: LibraryReport?
    var isScanning = false
    var progress: Double = 0
    let isDemo: Bool
    var allowance: FreeAllowance
    var ledger: Ledger
    /// Gerade gelöscht → Bilanz zeigen.
    var lastDeletion: DeletionResult?
    /// Gratis-Grenze erreicht → ruhiges Blatt zeigen.
    var limitReached = false
    /// iOS hat das Löschen abgebrochen oder es ging nicht.
    var deleteFailed = false
    /// Was im Durchgang zum Löschen gesammelt wurde (Kennungen).
    var passTrash: [String] = []
    /// Bewusst behalten: bleibt auf diesem iPhone gespeichert und kommt im Durchgang nicht wieder (Nachbesserung nach 40 Videos).
    var passKept: Set<String> = [] {
        didSet { if !isDemo { UserDefaults.standard.set(Array(passKept), forKey: Self.keptKey) } }
    }
    static let keptKey = "lichtung.pass.kept"

    init(demo: Bool = DemoLibrary.isOn) {
        isDemo = demo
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
            // Durchgang: 23 Bilder schon auf dem Weg-Stapel
            if let r = report { passTrash = Array(r.passOrder.dropFirst(60).prefix(23).map(\.id)) }
        } else {
            ledger = Ledger.load()
            passKept = Set(UserDefaults.standard.stringArray(forKey: Self.keptKey) ?? [])
            allowance = FreeAllowance.load()
            access = Self.currentAccess()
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
        if hasAccess { await scan() }
    }

    func scanIfNeeded() async {
        guard !isDemo else { return }
        access = Self.currentAccess()
        if hasAccess, report == nil, !isScanning { await scan() }
    }

    func scan() async {
        guard !isDemo, hasAccess, !isScanning else { return }
        isScanning = true
        progress = 0
        let now = Date.now
        let update: (Double) -> Void = { [weak self] value in
            Task { @MainActor in self?.progress = value }
        }
        let result = await Task.detached(priority: .userInitiated) { () -> LibraryReport in
            await LibraryScanner().scan(now: now, progress: update)
        }.value
        report = result
        isScanning = false
        progress = 1
    }

    // MARK: Löschen

    /// Löscht nach iOS-Rückfrage. Prüft vorher die Gratis-Grenze. Danach Bilanz.
    func delete(_ items: [LibItem], area: AreaKind?, premium: Bool) async -> Bool {
        let unique = Array(Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }).values)
        guard !unique.isEmpty else { return false }
        let now = Date.now
        guard allowance.allows(unique.count, premium: premium, now: now) else {
            limitReached = true
            return false
        }
        let ids = unique.map(\.id)
        if !isDemo {
            do {
                try await PHPhotoLibrary.shared().performChanges {
                    let assets = PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil)
                    PHAssetChangeRequest.deleteAssets(assets)
                }
            } catch {
                // Abgebrochen in der iOS-Rückfrage oder nicht möglich: nichts zählen.
                return false
            }
        }
        let bytes = unique.reduce(0) { $0 + $1.bytes }
        allowance = allowance.recording(unique.count, premium: premium, now: now)
        ledger.record(bytes: bytes, count: unique.count, area: area, now: now)
        if !isDemo {
            allowance.save()
            ledger.save()
        }
        let removed = Set(ids)
        report?.remove(removed)
        passTrash.removeAll { removed.contains($0) }
        lastDeletion = DeletionResult(bytes: bytes, count: unique.count, area: area, date: now)
        return true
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
        ledger.save()
        passTrash = []
        passKept = []
    }
}

/// Lädt kleine Vorschaubilder aus der Mediathek.
enum ThumbLoader {
    static func image(id: String, side: CGFloat) async -> UIImage? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject else { return nil }
        guard let cg = await LibraryScanner.cgImage(for: asset, side: side) else { return nil }
        return UIImage(cgImage: cg)
    }
}
