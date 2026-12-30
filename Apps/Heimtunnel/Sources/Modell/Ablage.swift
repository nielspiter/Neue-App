import Foundation

/// Speichert kleine JSON-Dateien im Ordner „Application Support/Heimtunnel“ des Geräts. Nichts verlässt das iPhone.
struct Ablage {
    let ordner: URL
    static let beschaedigt = "-beschaedigt"

    /// Standard-Ablage der App.
    static func standard() -> Ablage {
        let basis = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                  appropriateFor: nil, create: true))
            ?? FileManager.default.temporaryDirectory
        return Ablage(ordner: basis.appendingPathComponent("Heimtunnel", isDirectory: true))
    }

    private func datei(_ name: String) -> URL {
        ordner.appendingPathComponent(name + ".json")
    }

    func laden<T: Decodable>(_ name: String, als typ: T.Type) -> T? {
        guard let data = try? Data(contentsOf: datei(name)) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let wert = try? decoder.decode(typ, from: data) { return wert }
        // Unlesbar: Das nächste Sichern überschriebe die Datei. Eine Kopie bleibt daneben liegen, damit sich noch etwas retten lässt.
        try? data.write(to: datei(name + Self.beschaedigt), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        return nil
    }

    @discardableResult
    func speichern<T: Encodable>(_ wert: T, als name: String) -> Bool {
        do {
            try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.sortedKeys]
            let data = try encoder.encode(wert)
            try data.write(to: datei(name), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            return true
        } catch {
            return false
        }
    }

    func loeschen(_ name: String) {
        try? FileManager.default.removeItem(at: datei(name))
        try? FileManager.default.removeItem(at: datei(name + Self.beschaedigt))
    }
}
