import Foundation
import Photos

/// Paket WW-0072 (Einstell-Assistent, Etappe 1c): Fotos des Teils fertig sortiert im Album „Wiederwert“ ablegen,
/// damit sie in der Auswahl der Börsen-App ganz oben als neueste Bilder stehen. Nur hinter `NewSurface.isOn`.
/// Recht „nur hinzufügen“ (`.addOnly`, nie Lesezugriff), erst im Moment der Nutzung erfragt. Ohne Recht geht es ohne Album weiter.
/// Die Mediathek liegt hinter `AlbumLibrary`, damit Tests ohne echte Mediathek laufen.
enum AlbumPrep {
    /// Name des Albums.
    static let albumName = "Wiederwert"
    /// Obergrenze der Fotos je Teil (die Börsen nehmen höchstens so viele).
    static let maxPhotos = 20

    /// Ergebnis. Der Aufrufer (z. B. „Bei <Börse> einstellen“, WW-0071) öffnet die Börse in jedem Fall weiter.
    enum Outcome: Equatable {
        /// Neue Oberfläche aus: nichts getan, alte Fassung bleibt wie sie war.
        case skipped
        /// Keine Fotos zum Ablegen.
        case noPhotos
        /// So viele Fotos liegen jetzt im Album.
        case saved(count: Int)
        /// Zugriff „Fotos hinzufügen“ verweigert oder gesperrt: weiter ohne Album.
        case noAccess
        /// Die Mediathek hat das Ablegen abgelehnt (etwa Speicher voll): weiter ohne Album.
        case failed

        /// Ruhiger Hinweis zum Fall. `nil`, wenn nichts zu sagen ist oder die neue Oberfläche aus ist.
        func notice(surfaceOn: Bool = NewSurface.isOn) -> QuietNotice? {
            guard surfaceOn else { return nil }
            switch self {
            case .noAccess:
                return QuietNotice(title: T("album.noAccess.title"), body: T("album.noAccess.body"),
                                   actionTitle: T("share.photoDenied.action"), action: .openSettings)
            case .failed:
                return QuietNotice(title: T("album.failed.title"), body: T("album.failed.body"),
                                   actionTitle: T("quiet.ok"), action: .dismiss)
            case .skipped, .noPhotos, .saved:
                return nil
            }
        }
    }

    /// Ein Foto mit dem Zeitpunkt, den die Mediathek als Aufnahmezeit bekommt.
    struct Photo: Equatable {
        let data: Data
        let date: Date
    }

    enum Access: Equatable {
        case granted
        case denied
    }

    /// Reihenfolge und Obergrenze: Das beste (erste) Foto zuerst, höchstens `maxPhotos`. Leere Daten fallen weg.
    static func ordered(_ photos: [Data]) -> [Data] {
        Array(photos.filter { !$0.isEmpty }.prefix(maxPhotos))
    }

    /// Fotos in der Reihenfolge, in der sie angelegt werden, mit Aufnahmezeiten.
    /// Die Auswahl der Börsen-Apps zeigt die neuesten Bilder zuerst: Das beste Foto wird deshalb zuletzt angelegt und
    /// bekommt `now`, jedes weitere vorherige eine Sekunde früher. So steht es dort an erster Stelle, danach die übrigen in der gewünschten Reihenfolge.
    static func creationPlan(_ photos: [Data], now: Date) -> [Photo] {
        let list = ordered(photos)
        return list.enumerated().reversed().map { index, data in
            Photo(data: data, date: now.addingTimeInterval(-Double(index)))
        }
    }

    /// Hauptfunktion für „Bei <Börse> einstellen“: legt die Fotos ab, `photos` mit dem besten Foto zuerst.
    static func prepareAlbum(photos: [Data], now: Date = Date(), library: AlbumLibrary = PhotosAlbumLibrary(),
                             surfaceOn: Bool = NewSurface.isOn) async -> Outcome {
        guard surfaceOn else { return .skipped }
        let plan = creationPlan(photos, now: now)
        guard !plan.isEmpty else { return .noPhotos }
        guard await library.requestAddAccess() == .granted else { return .noAccess }
        return await library.add(plan, toAlbum: albumName) ? .saved(count: plan.count) : .failed
    }

    /// Wie oben, für ein Teil: dessen Übergabefoto zuerst, danach die weiteren Fotos der Aufnahme (`more`, falls vorhanden).
    static func prepareAlbum(for item: ClosetItem, more: [Data] = [], now: Date = Date(), library: AlbumLibrary = PhotosAlbumLibrary(),
                             surfaceOn: Bool = NewSurface.isOn) async -> Outcome {
        await prepareAlbum(photos: photoList(main: item.handoverPhoto, more: more), now: now, library: library, surfaceOn: surfaceOn)
    }

    /// Hauptfoto zuerst, danach die weiteren; ohne Hauptfoto gibt es keine Liste (wie `ListingPreview.allPhotos`, aber bis 20).
    static func photoList(main: Data?, more: [Data]) -> [Data] {
        guard let main else { return [] }
        return ordered([main] + more)
    }
}

/// Austauschbare Mediathek (Tests ersetzen sie).
protocol AlbumLibrary {
    /// Fragt „Fotos hinzufügen“ ab und erfragt es nötigenfalls jetzt.
    func requestAddAccess() async -> AlbumPrep.Access
    /// Legt die Fotos in dieser Reihenfolge an und ins Album. `true`, wenn alle drin sind.
    func add(_ photos: [AlbumPrep.Photo], toAlbum name: String) async -> Bool
}

/// Echte Mediathek des iPhones, nur „Fotos hinzufügen“.
struct PhotosAlbumLibrary: AlbumLibrary {
    func requestAddAccess() async -> AlbumPrep.Access {
        // Ohne Eintrag in der Info.plist würde das iPhone die App beenden.
        guard Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") != nil else { return .denied }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        return status == .authorized || status == .limited ? .granted : .denied
    }

    func add(_ photos: [AlbumPrep.Photo], toAlbum name: String) async -> Bool {
        do {
            try await PHPhotoLibrary.shared().performChanges {
                var placeholders: [PHObjectPlaceholder] = []
                for photo in photos {
                    let request = PHAssetCreationRequest.forAsset()
                    request.addResource(with: .photo, data: photo.data, options: nil)
                    request.creationDate = photo.date
                    if let placeholder = request.placeholderForCreatedAsset { placeholders.append(placeholder) }
                }
                // Mit „nur hinzufügen“ kann ein früheres Album nicht gesucht werden; das Album wird darum neu angelegt.
                let album = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: name)
                album.addAssets(placeholders as NSArray)
            }
            return true
        } catch {
            return false
        }
    }
}
