import Foundation

/// Angefangenes, das sonst verloren wäre, wenn iOS die App beendet: eine laufende Prüfung und ein noch nicht gespeichertes Ergebnis.
/// Liegt nur auf dem iPhone und verschwindet, sobald es abgegeben, gespeichert oder verworfen ist.
enum Unfinished {
    static var folder: URL {
        URL.applicationSupportDirectory.appendingPathComponent("Unfinished", isDirectory: true)
    }

    /// Wie der Zwischenspeicher des Kerns: nicht in die Geräte-Sicherung.
    fileprivate static func prepare(_ folder: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var url = folder
        try? url.setResourceValues(values)
    }

    static func removeAll(in folder: URL = folder) { try? FileManager.default.removeItem(at: folder) }

    fileprivate static func write<Value: Encodable>(_ value: Value, _ name: String, in folder: URL) {
        prepare(folder)
        try? JSONEncoder().encode(value).write(to: folder.appendingPathComponent(name), options: .atomic)
    }

    fileprivate static func read<Value: Decodable>(_ type: Value.Type, _ name: String, in folder: URL) -> Value? {
        (try? Data(contentsOf: folder.appendingPathComponent(name))).flatMap { try? JSONDecoder().decode(type, from: $0) }
    }
}

/// Stand einer laufenden Prüfung. Die Uhr hängt an `startedAt` und läuft weiter, auch wenn die App beendet ist.
struct RunningExam: Codable, Equatable {
    var cards: [UUID]
    var subject: String
    var startedAt: Date
    var index = 0
    var answers: [Int: Int] = [:]
    var struck: [Int: Set<Int>] = [:]

    private static let file = "exam.json"

    func save(in folder: URL = Unfinished.folder) { Unfinished.write(self, Self.file, in: folder) }
    /// Nur eine laufende Prüfung wird abgelegt, keine abgegebene und keine abgebrochene.
    func keep(isFinished: Bool, isDiscarded: Bool, in folder: URL = Unfinished.folder) {
        if !isFinished, !isDiscarded { save(in: folder) }
    }
    static func load(in folder: URL = Unfinished.folder) -> RunningExam? { Unfinished.read(RunningExam.self, file, in: folder) }
    static func remove(in folder: URL = Unfinished.folder) { try? FileManager.default.removeItem(at: folder.appendingPathComponent(file)) }

    /// Karten in der Reihenfolge der Prüfung; `nil`, wenn inzwischen eine fehlt.
    func resolve(_ all: [StudyCard]) -> [StudyCard]? {
        let known = Dictionary(all.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let found = cards.compactMap { known[$0] }.filter(\.isQuestion)
        return found.count == cards.count && !found.isEmpty ? found : nil
    }
}

/// Ergebnis nach dem Foto, solange es nicht gespeichert ist: Vorschlag samt Änderungen, dazu die verkleinerten Fotos.
struct PendingResult: Codable, Equatable {
    var analysis: StudyAnalysis
    var dropped: Set<String> = []
    /// Seitennummern, wenn die Fotos aus einem PDF stammen; fehlt bei älteren Ständen.
    var pdfPages: [Int]?

    private static let file = "result.json"
    private static func photo(_ i: Int) -> String { "photo-\(i).jpg" }

    func save(in folder: URL = Unfinished.folder) { Unfinished.write(self, Self.file, in: folder) }

    static func savePhotos(_ photos: [Data], in folder: URL = Unfinished.folder) {
        removePhotos(in: folder)
        Unfinished.prepare(folder)
        for (i, data) in photos.enumerated() { try? data.write(to: folder.appendingPathComponent(photo(i)), options: .atomic) }
    }

    static func load(in folder: URL = Unfinished.folder) -> (result: PendingResult, photos: [Data])? {
        guard let result = Unfinished.read(PendingResult.self, file, in: folder) else { return nil }
        let photos = (0..<4).compactMap { try? Data(contentsOf: folder.appendingPathComponent(photo($0))) }
        return photos.isEmpty ? nil : (result, photos)
    }

    static func remove(in folder: URL = Unfinished.folder) {
        try? FileManager.default.removeItem(at: folder.appendingPathComponent(file))
        removePhotos(in: folder)
    }

    private static func removePhotos(in folder: URL) {
        for i in 0..<4 { try? FileManager.default.removeItem(at: folder.appendingPathComponent(photo(i))) }
    }
}

/// Zwischenspeicher des Kerns mit den Antworten der letzten Auswertungen (bis zu 14 Tage). Nach dem Löschen eines Skripts darf sein Text auch dort
/// nicht liegen bleiben. Welcher Eintrag zu welchem Skript gehört, steht dort nicht, deshalb wird alles geleert; die Skripte selbst berührt das nicht.
enum AnalysisCache {
    static var folder: URL { URL.applicationSupportDirectory.appendingPathComponent("PhotoCoreResults", isDirectory: true) }

    static func clear(in folder: URL = folder) { try? FileManager.default.removeItem(at: folder) }
}
