import Foundation
import Photos

/// Die eine letzte Prüfung vor jedem Löschen, egal aus welchem Bereich. Sie verlässt sich nicht auf die gezeigte Liste, sondern
/// sieht nach, was es in der Mediathek wirklich noch gibt und was in der App schon entschieden wurde. Vier Regeln:
/// 1. Von jedem Motiv (Serie und Kopien zusammen) bleibt ein Bild, das noch da und nicht selbst vorgemerkt ist.
/// 2. Favoriten und bewusst Behaltenes werden aus keinem Bereich gelöscht.
/// 3. Wer ein vorgemerktes Bild danach zum Favoriten macht, will es behalten: Es kommt vom Stapel.
/// 4. Im Durchgang darf man jedes Bild selbst wegwischen; bliebe von einem Motiv nichts übrig, fragt die App vorher ausdrücklich.
enum DeletionGuard {
    enum Verdict: Equatable {
        /// Diese Kennungen dürfen gelöscht werden (es gibt sie noch).
        case allowed([String])
        /// Der Vorschlag stimmt nicht mehr. Nichts löschen, neu durchsehen.
        case changed
        /// Nur Durchgang: Von mindestens einem Motiv bliebe kein Bild. `keep` = je Motiv das Bild, das bleiben sollte.
        case wipes(keep: [String])
        /// Nur Durchgang: Diese Bilder wurden nach dem Vormerken zum Favoriten gemacht. Nichts löschen, sondern vom Stapel nehmen.
        case favorites([String])
    }

    private static func groups(_ report: LibraryReport?) -> [[String]] {
        guard let report else { return [] }
        // Motive aus der Durchsicht (mit schon gelöschten Bildern) und die Gruppen, wie sie jetzt sind.
        return report.motifs + report.linkedMotifs()
    }

    /// Alle Kennungen, deren Stand vor dem Löschen in der Mediathek nachgesehen werden muss.
    static func idsToCheck(_ ids: [String], in report: LibraryReport?, choices: Choices = Choices()) -> [String] {
        let wanted = Set(ids)
        var all = wanted
        for group in groups(report) where group.contains(where: { wanted.contains($0) }) { all.formUnion(group) }
        for mark in choices.trash where wanted.contains(mark.id) { all.formUnion(mark.because) }
        return Array(all)
    }

    /// `library`: Kennung → Favorit, nur vorhandene Bilder. `area` = Bereich, dessen Vorschlag gelöscht wird, nil = Durchgang.
    /// `report` = Bericht ohne Rücksicht auf die Entscheidungen, `choices` = die Entscheidungen.
    static func check(_ ids: [String], area: AreaKind?, report: LibraryReport?, choices: Choices = Choices(),
                      library: [String: Bool], allowWipe: Bool = false) -> Verdict {
        let wanted = Set(ids)
        let present = ids.filter { library[$0] != nil }
        guard !present.isEmpty else { return .changed }
        let away = choices.trashIDs
        func survives(_ group: [String]) -> Bool {
            group.contains { !wanted.contains($0) && library[$0] != nil && !away.contains($0) }
        }
        var touched = groups(report).filter { $0.contains { wanted.contains($0) } }

        if let area {
            // In jedem Bereich: nie ein Favorit, nie etwas bewusst Behaltenes. Auch bei selbst Gewähltem (alte Screenshots, Videos)
            // heißt ein Herz, das erst nach dem Auswählen kam: Es soll bleiben.
            let stays = choices.protected
            if ids.contains(where: { library[$0] == true || stays.contains($0) }) { return .changed }
            // In dem Bereich selbst muss in jeder einzelnen Gruppe das versprochene Bild noch da sein.
            if area == .series { touched += (report?.series ?? []).map { $0.members.map(\.id) }.filter { $0.contains { wanted.contains($0) } } }
            if area == .duplicates { touched += (report?.duplicates ?? []).map { $0.items.map(\.id) }.filter { $0.contains { wanted.contains($0) } } }
            return touched.allSatisfy(survives) ? .allowed(present) : .changed
        }

        // Durchgang: Was seit dem Vormerken Favorit wurde, soll offenbar doch bleiben (Nachprüfung 22.12.2026, Fehler 4.4).
        let chosen = Set(choices.trash.lazy.filter { $0.favorite == true }.map(\.id))
        let newFavorites = present.filter { library[$0] == true && !chosen.contains($0) }
        if !newFavorites.isEmpty { return .favorites(newFavorites) }

        // Durchgang: auch die Bilder, auf die sich der Hinweis beim Vormerken stützte.
        for mark in choices.trash where wanted.contains(mark.id) && !mark.because.isEmpty { touched.append(mark.because + [mark.id]) }
        if allowWipe { return .allowed(present) }
        var keep: [String] = []
        for group in touched where !survives(group) && !group.contains(where: { keep.contains($0) }) {
            if let best = group.first(where: { wanted.contains($0) && library[$0] != nil }) { keep.append(best) }
        }
        return keep.isEmpty ? .allowed(present) : .wipes(keep: keep)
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

    /// Dieselbe Abfrage wie die Durchsicht, sonst passten die Zahlen nie zusammen und die App sähe bei jedem Öffnen neu durch.
    func assetCount() -> Int { PHAsset.fetchAssets(with: SystemPhotoSource.fetchOptions()).count }

    func delete(_ ids: [String]) async throws -> Set<String> {
        // Ein einziges Bild, das iOS nicht löschen lässt (etwa vom Computer übertragen), würde sonst den ganzen Auftrag scheitern lassen.
        var allowed: [String] = []
        PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil).enumerateObjects { asset, _, _ in
            if asset.canPerform(.delete) { allowed.append(asset.localIdentifier) }
        }
        guard !allowed.isEmpty else { return [] }
        let targets = allowed
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets(PHAsset.fetchAssets(withLocalIdentifiers: targets, options: nil))
        }
        // Gezählt wird nur, was wirklich weg ist.
        return Set(targets).subtracting(status(of: targets).keys)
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
