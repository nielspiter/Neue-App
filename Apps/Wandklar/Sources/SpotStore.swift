import Foundation
import SwiftData
import UIKit
import PhotoCore

/// Einzige Stelle, die ein Foto in den Verlauf einer Stelle schreibt: mit Befund, ohne Befund (kein Netz) und beim Nachholen.
@MainActor
enum SpotStore {
    struct Rated {
        var check: SpotCheck
        var analysis: MoldAnalysis
        var outline: Outline?
    }

    /// - Parameters:
    ///   - analysis: `nil` = Foto ohne Auswertung ablegen.
    ///   - replacing: schon gespeichertes Foto, dessen Auswertung nachgeholt wird.
    ///   - completing: gespeichertes, noch nicht ausgewertetes Foto samt Befund, aus dessen Prüfung dieses Folgefoto stammt.
    ///   - nextCheck: Tag des nächsten Kontrollfotos; gilt nur, wenn dieses Foto das neueste der Stelle ist.
    @discardableResult
    static func add(_ analysis: MoldAnalysis?, photo: Data?, outline: Outline? = nil, date: PhotoDate, to spot: Spot,
                    replacing: SpotCheck? = nil, completing: Rated? = nil, nextCheck: Date, context: ModelContext) -> SpotCheck {
        // Ein neues Foto ändert den Stand der Stelle: Ein altes „Zurücknehmen“ passt dann nicht mehr dazu.
        UndoCenter.shared.clear()
        if let completing, !completing.check.isRated {
            var first = completing.analysis
            if first.languageRaw == nil { first.languageRaw = AppLanguage.currentCode }
            completing.check.rate(first)
            completing.check.outline = completing.outline ?? completing.check.outline
        }
        var analysis = analysis
        if analysis?.languageRaw == nil { analysis?.languageRaw = AppLanguage.currentCode }
        let check: SpotCheck
        if let replacing {
            check = replacing
            check.photoDate = date
            if let photo { check.photo = photo }
            check.outline = outline ?? check.outline
            if let analysis { check.rate(analysis) }
        } else if let analysis {
            check = SpotCheck(analysis: analysis, photo: photo, date: date.date, outline: outline, dateSource: date.source)
            context.insert(check)
            check.spot = spot
        } else {
            check = SpotCheck(unrated: photo, date: date)
            check.outline = outline
            context.insert(check)
            check.spot = spot
        }
        try? context.save()
        if let kind = spot.latestAnalysis?.kind { spot.kindRaw = kind.rawValue }
        // Ein nachgereichtes altes Foto ändert weder Termin noch Stand der Stelle, kann aber einen neuen Grund zeigen.
        guard spot.latest?.id == check.id else {
            spot.dropOutdatedVisit()
            try? context.save()
            return check
        }
        if spot.isResolved {
            // Zeigt das neue Foto keine Stelle, ist sie auch nicht „wieder da“.
            spot.reopen(returned: analysis.map { $0.areaCm2 > 0 || $0.kind == .crack } ?? true)
        } else if analysis != nil, spot.kind != .crack, spot.strictest?.comparison.trend == .returned {
            spot.markReturned()
        }
        // Der Haken „Fachleute“ gilt nur für den Stand beim Abhaken.
        spot.dropOutdatedVisit()
        spot.nextCheckAt = nextCheck
        try? context.save()
        return check
    }
}

extension SpotStore {
    /// Folgefoto ohne Auswertung zum gerade gespeicherten Foto: Das Aufnahmedatum ist nicht bestätigt und steht so im Verlauf.
    @discardableResult
    static func addUnconfirmed(_ photo: Data, after first: PhotoDate, to spot: Spot, nextCheck: Date, context: ModelContext) -> SpotCheck {
        let check = add(nil, photo: photo, date: PhotoDate(date: max(.now, first.date.addingTimeInterval(1)), source: .user), to: spot,
                        nextCheck: nextCheck, context: context)
        check.dateSourceRaw = nil
        try? context.save()
        return check
    }
}

/// Foto, dessen Auswertung gescheitert ist und das die App deshalb behält, bis der Nutzer entscheidet.
struct KeptPhoto: Identifiable {
    let id: UUID
    var image: UIImage
    var target: Spot?
    var room: Room?
    var date: PhotoDate?
    /// Befund zu demselben Foto, wenn nur eine Rückfrage gescheitert ist.
    var analysis: MoldAnalysis?
    var outline: Outline?
    /// `false`: Die Datei zum Foto ließ sich nicht schreiben. Dann wäre es mit dem Ende der App weg, und das Blatt sagt es.
    var isStored = true
}

/// Behaltenes Foto als Datei auf dem iPhone, bis es gespeichert oder verworfen ist: Es übersteht auch das Beenden der App.
struct KeptDraft: Codable {
    var id: UUID
    var photo: Data
    var targetID: UUID?
    var room: String?
    var date: Date?
    var dateSource: String?
    var analysis: MoldAnalysis?
    var outline: String?

    static let defaultURL = (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory)
        .appendingPathComponent("wandklar-kept-photo.json")

    /// `false`: ließ sich nicht ablegen, meist ist der Speicher voll.
    @discardableResult
    func write(to url: URL = defaultURL) -> Bool {
        do {
            let data = try JSONEncoder().encode(self)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            return true
        } catch {
            return false
        }
    }

    static func read(from url: URL = defaultURL) -> KeptDraft? {
        (try? Data(contentsOf: url)).flatMap { try? JSONDecoder().decode(KeptDraft.self, from: $0) }
    }

    static func remove(at url: URL = defaultURL) { try? FileManager.default.removeItem(at: url) }
}

extension KeptPhoto {
    @MainActor
    var draft: KeptDraft? {
        ImagePrep.uploadJPEG(image).map {
            KeptDraft(id: id, photo: $0, targetID: target?.id, room: room?.rawValue, date: date?.date, dateSource: date?.source.rawValue,
                      analysis: analysis, outline: outline?.encoded)
        }
    }

    /// `spots`: vorhandene Stellen. Ist die Stelle inzwischen gelöscht, fragt die App nach dem Raum.
    init?(_ draft: KeptDraft, spots: [Spot]) {
        guard let image = UIImage(data: draft.photo) else { return nil }
        self.init(id: draft.id, image: image, target: spots.first { $0.id == draft.targetID }, room: draft.room.flatMap(Room.init(rawValue:)))
        if let day = draft.date, let source = draft.dateSource.flatMap(PhotoDate.Source.init(rawValue:)) { date = PhotoDate(date: day, source: source) }
        analysis = draft.analysis
        outline = Outline(encoded: draft.outline)
    }
}
