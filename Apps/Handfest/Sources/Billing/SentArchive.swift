import Foundation

/// Gesendete Rechnungen im Wortlaut: Beim Markieren als „gesendet“ werden genau die verschickten Dateien (PDF, XRechnung)
/// abgelegt und später unverändert wieder ausgegeben, egal was danach bezahlt, umbenannt oder umgestellt wird.
/// Nur auf diesem Gerät (Application Support/Handfest/Gesendet). Eine abgelegte Datei wird nie überschrieben.
enum SentArchive {
    static var directory: URL? {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        return base.appendingPathComponent("Handfest/Gesendet", isDirectory: true)
    }

    private static func folder(_ id: UUID) -> URL? { directory?.appendingPathComponent(id.uuidString, isDirectory: true) }

    /// Die abgelegte Datei dieser Art („pdf“ oder „xml“), falls es sie gibt.
    static func file(_ type: String, for id: UUID) -> URL? {
        guard let folder = folder(id), let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return nil }
        return names.sorted().first { $0.lowercased().hasSuffix("." + type) }.map { folder.appendingPathComponent($0) }
    }

    /// Legt die verschickten Dateien ab; was schon abgelegt ist, bleibt, wie es ist.
    static func keep(_ files: [URL], for id: UUID) {
        for url in files {
            if let data = try? Data(contentsOf: url) { keep(data, name: url.lastPathComponent, for: id) }
        }
    }

    static func keep(_ data: Data, name: String, for id: UUID) {
        let type = (name as NSString).pathExtension.lowercased()
        guard let folder = folder(id), file(type, for: id) == nil else { return }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
        } catch {
            // Ohne Platz entsteht die Datei beim nächsten Öffnen aus den festgeschriebenen Angaben der Rechnung.
        }
    }

    static func deleteAll() {
        guard let directory else { return }
        try? FileManager.default.removeItem(at: directory)
    }
}
