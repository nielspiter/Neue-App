import Foundation
import Photos

/// Paket WW-0072 (Einstell-Assistent, Etappe 1c): Fotos des Teils fertig sortiert als neueste Bilder in der Mediathek ablegen,
/// damit sie in der Auswahl der Börsen-App ganz oben stehen. Nur hinter `NewSurface.isOn`.
/// Recht „nur hinzufügen“ (`.addOnly`, nie Lesezugriff), erst im Moment der Nutzung erfragt. Ohne Recht geht es ohne Ablage weiter.
/// Kein Album: Alben anlegen oder suchen geht mit „nur hinzufügen“ nicht. Die Mediathek liegt hinter `PhotoLibrary`, damit Tests ohne echte Mediathek laufen.
enum PhotoPrep {
    /// Obergrenze der Fotos je Teil (die Börsen nehmen höchstens so viele).
    static let maxPhotos = 20
    /// Innerhalb dieser Zeit wird dasselbe Teil nicht noch einmal abgelegt (keine doppelten Fotos).
    static let repeatWindow: TimeInterval = 10 * 60

    /// Ergebnis. Der Aufrufer (z. B. „Bei <Börse> einstellen“, WW-0071) öffnet die Börse in jedem Fall weiter.
    enum Outcome: Equatable {
        /// Neue Oberfläche aus: nichts getan, alte Fassung bleibt wie sie war.
        case skipped
        /// Keine Fotos zum Ablegen.
        case noPhotos
        /// So viele Fotos liegen jetzt als neueste Bilder in der Mediathek.
        case saved(count: Int)
        /// Dieses Teil wurde vor kurzem schon abgelegt; die Fotos liegen noch oben, es kommt nichts doppelt dazu.
        case alreadyPrepared
        /// Zugriff „Fotos hinzufügen“ verweigert oder gesperrt: weiter ohne Ablage.
        case noAccess
        /// Die Mediathek hat das Ablegen abgelehnt (etwa Speicher voll): weiter ohne Ablage.
        case failed

        /// Ruhiger Hinweis zum Fall. `nil`, wenn nichts zu sagen ist oder die neue Oberfläche aus ist.
        func notice(surfaceOn: Bool = NewSurface.isOn) -> QuietNotice? {
            guard surfaceOn else { return nil }
            switch self {
            case .noAccess:
                return QuietNotice(title: T("photoPrep.noAccess.title"), body: T("photoPrep.noAccess.body"),
                                   actionTitle: T("share.photoDenied.action"), action: .openSettings)
            case .failed:
                return QuietNotice(title: T("photoPrep.failed.title"), body: T("photoPrep.failed.body"),
                                   actionTitle: T("quiet.ok"), action: .dismiss)
            case .skipped, .noPhotos, .saved, .alreadyPrepared:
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

    // MARK: Merken, wann ein Teil zuletzt abgelegt wurde (nur lokal, kein Kernmodell)

    static func historyKey(itemID: UUID) -> String { "wiederwert.photoPrep.last.\(itemID.uuidString)" }

    /// Wurde dieses Teil innerhalb von `repeatWindow` vor `now` schon abgelegt?
    static func isRecent(itemID: UUID, now: Date, defaults: UserDefaults) -> Bool {
        guard let last = defaults.object(forKey: historyKey(itemID: itemID)) as? Double else { return false }
        let age = now.timeIntervalSince1970 - last
        return age >= 0 && age < repeatWindow
    }

    /// Hauptfunktion: legt die Fotos ab, `photos` mit dem besten Foto zuerst.
    /// `itemID`: Kennung zum Merken gegen doppeltes Ablegen; ohne Kennung wird jedes Mal abgelegt.
    static func preparePhotos(photos: [Data], itemID: UUID? = nil, now: Date = Date(), library: PhotoLibrary = PhotosLibrary(),
                              defaults: UserDefaults = .standard, surfaceOn: Bool = NewSurface.isOn) async -> Outcome {
        guard surfaceOn else { return .skipped }
        let plan = creationPlan(photos, now: now)
        guard !plan.isEmpty else { return .noPhotos }
        if let itemID, isRecent(itemID: itemID, now: now, defaults: defaults) { return .alreadyPrepared }
        guard await library.requestAddAccess() == .granted else { return .noAccess }
        guard await library.add(plan) else { return .failed }
        if let itemID { defaults.set(now.timeIntervalSince1970, forKey: historyKey(itemID: itemID)) }
        return .saved(count: plan.count)
    }

    /// Für „Bei <Börse> einstellen“ (WW-0071): das Übergabefoto des Teils zuerst, danach die weiteren Fotos der Aufnahme (`more`).
    static func preparePhotos(for item: ClosetItem, more: [Data] = [], now: Date = Date(), library: PhotoLibrary = PhotosLibrary(),
                              defaults: UserDefaults = .standard, surfaceOn: Bool = NewSurface.isOn) async -> Outcome {
        // WW-0077: gespeicherte Aufnahme-Fotos des Teils gehen vor (auch aus dem Stapel heraus); sonst wie bisher.
        await preparePhotos(photos: item.boersePhotos(fresh: more), itemID: item.id, now: now,
                            library: library, defaults: defaults, surfaceOn: surfaceOn)
    }

    /// Hauptfoto zuerst, danach die weiteren; ohne Hauptfoto gibt es keine Liste (wie `ListingPreview.allPhotos`, aber bis 20).
    static func photoList(main: Data?, more: [Data]) -> [Data] {
        guard let main else { return [] }
        return ordered([main] + more)
    }
}

/// Austauschbare Mediathek (Tests ersetzen sie).
protocol PhotoLibrary {
    /// Fragt „Fotos hinzufügen“ ab und erfragt es nötigenfalls jetzt.
    func requestAddAccess() async -> PhotoPrep.Access
    /// Legt die Fotos in dieser Reihenfolge an. `true`, wenn alle drin sind.
    func add(_ photos: [PhotoPrep.Photo]) async -> Bool
}

/// Echte Mediathek des iPhones, nur „Fotos hinzufügen“ (wie `Handover.saveToPhotos` im Kern, aber mit Aufnahmezeit).
struct PhotosLibrary: PhotoLibrary {
    func requestAddAccess() async -> PhotoPrep.Access {
        // Ohne Eintrag in der Info.plist würde das iPhone die App beenden.
        guard Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") != nil else { return .denied }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        return status == .authorized || status == .limited ? .granted : .denied
    }

    func add(_ photos: [PhotoPrep.Photo]) async -> Bool {
        do {
            try await PHPhotoLibrary.shared().performChanges {
                for photo in photos {
                    let request = PHAssetCreationRequest.forAsset()
                    request.addResource(with: .photo, data: photo.data, options: nil)
                    request.creationDate = photo.date
                }
            }
            return true
        } catch {
            return false
        }
    }
}
