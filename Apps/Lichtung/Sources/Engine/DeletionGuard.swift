import Foundation
import Photos

/// Letzte Prüfung vor dem Löschen (Lichtung-P2). Die Liste der App kann veraltet sein: Wurde das bleibende Bild
/// inzwischen in der Fotos-App gelöscht, dürfen die übrigen nicht auch noch weg.
enum DeletionGuard {
    enum Verdict: Equatable {
        /// Diese Kennungen dürfen gelöscht werden (es gibt sie noch).
        case allowed([String])
        /// Die Mediathek hat sich so geändert, dass der Vorschlag nicht mehr stimmt. Nichts löschen.
        case changed
    }

    /// Alle Kennungen, deren Stand vor dem Löschen in der Mediathek nachgesehen werden muss.
    static func idsToCheck(_ ids: [String], in report: LibraryReport?) -> [String] {
        let wanted = Set(ids)
        var all = wanted
        for s in report?.series ?? [] where s.members.contains(where: { wanted.contains($0.id) }) {
            all.formUnion(s.members.map(\.id))
        }
        for g in report?.duplicates ?? [] where g.items.contains(where: { wanted.contains($0.id) }) {
            all.formUnion(g.items.map(\.id))
        }
        return Array(all)
    }

    /// `library`: Kennung → Favorit, nur vorhandene Bilder. `area` = Bereich, dessen Vorschlag gelöscht wird, nil = Durchgang.
    static func check(_ ids: [String], area: AreaKind?, report: LibraryReport?, library: [String: Bool]) -> Verdict {
        let wanted = Set(ids)
        // Von jeder Serie und jeder Kopien-Gruppe muss mindestens ein Bild, das bleiben soll, noch da sein.
        let groups = (report?.series ?? []).map { $0.members.map(\.id) } + (report?.duplicates ?? []).map { $0.items.map(\.id) }
        for group in groups where group.contains(where: { wanted.contains($0) }) {
            let staying = group.filter { !wanted.contains($0) }
            // Im Durchgang darf man bewusst alle Bilder einer Serie wegwischen, in den Vorschlägen nie.
            if staying.isEmpty && area == nil { continue }
            if !staying.contains(where: { library[$0] != nil }) { return .changed }
        }
        // Seit der Durchsicht zum Favoriten geworden: kein Vorschlag mehr.
        let suggested: Set<AreaKind> = [.expired, .series, .duplicates]
        if let area, suggested.contains(area), ids.contains(where: { library[$0] == true }) { return .changed }
        let present = ids.filter { library[$0] != nil }
        return present.isEmpty ? .changed : .allowed(present)
    }

    /// „Nicht erlauben“ in der iOS-Rückfrage ist kein Fehler.
    static func isUserCancel(_ error: Error) -> Bool {
        let e = error as NSError
        return e.domain == PHPhotosErrorDomain && e.code == PHPhotosError.Code.userCancelled.rawValue
    }
}

/// Zugang zur Fotos-Mediathek. Als Schnittstelle, damit Löschen und Abgleich ohne echte Bilder geprüft werden können.
protocol PhotoLibraryServing: AnyObject, Sendable {
    /// Kennung → Favorit für alle Bilder, die es noch gibt. Fehlende Kennungen stehen nicht drin.
    func status(of ids: [String]) -> [String: Bool]
    /// Anzahl aller Bilder und Videos, die die App sehen darf.
    func assetCount() -> Int
    /// Löscht nach der iOS-Rückfrage. Gibt nur zurück, was danach wirklich nicht mehr in der Mediathek ist.
    func delete(_ ids: [String]) async throws -> Set<String>
    /// Meldet jede Änderung der Mediathek (auch aus der Fotos-App).
    func observe(_ onChange: @escaping @Sendable () -> Void)
}

/// Die echte Mediathek über PhotoKit.
final class SystemPhotoLibrary: NSObject, PhotoLibraryServing, PHPhotoLibraryChangeObserver, @unchecked Sendable {
    private let lock = NSLock()
    private var onChange: (@Sendable () -> Void)?

    func status(of ids: [String]) -> [String: Bool] {
        var result: [String: Bool] = [:]
        result.reserveCapacity(ids.count)
        var start = 0
        while start < ids.count {
            let end = min(ids.count, start + 1000)
            PHAsset.fetchAssets(withLocalIdentifiers: Array(ids[start..<end]), options: nil).enumerateObjects { asset, _, _ in
                result[asset.localIdentifier] = asset.isFavorite
            }
            start = end
        }
        return result
    }

    func assetCount() -> Int { PHAsset.fetchAssets(with: nil).count }

    func delete(_ ids: [String]) async throws -> Set<String> {
        let before = Set(status(of: ids).keys)
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets(PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil))
        }
        // Gezählt wird nur, was wirklich weg ist.
        return before.subtracting(status(of: ids).keys)
    }

    func observe(_ onChange: @escaping @Sendable () -> Void) {
        lock.lock()
        let first = self.onChange == nil
        self.onChange = onChange
        lock.unlock()
        if first { PHPhotoLibrary.shared().register(self) }
    }

    func photoLibraryDidChange(_ changeInstance: PHChange) {
        lock.lock()
        let call = onChange
        lock.unlock()
        call?()
    }
}
