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
        do {
            try data.write(to: datei(name + Self.beschaedigt), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            // Kein Platz für eine Kopie: das Original beiseitelegen, das braucht keinen.
            try? FileManager.default.moveItem(at: datei(name), to: datei(name + Self.beschaedigt))
        }
        return nil
    }

    /// Die Datei ist da, lässt sich aber noch nicht lesen (iPhone nach dem Neustart noch nie entsperrt).
    func gesperrt(_ name: String) -> Bool {
        FileManager.default.fileExists(atPath: datei(name).path) && (try? Data(contentsOf: datei(name))) == nil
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

    /// `false`: Etwas davon liegt noch auf dem iPhone.
    @discardableResult
    func loeschen(_ name: String) -> Bool {
        let dateien = [datei(name), datei(name + Self.beschaedigt)]
        for url in dateien { try? FileManager.default.removeItem(at: url) }
        return !dateien.contains { FileManager.default.fileExists(atPath: $0.path) }
    }
}
