import Foundation

/// Kennzeichen für die Bildschirmfotos der CI (Startargument `-shotReady YES`): Die Datei `shot-ready` im temporären Ordner liegt nur da,
/// solange nichts mehr gelesen oder gezeichnet wird. `scripts/screenshots.sh` wartet darauf statt auf eine feste Zeit. Ohne das Argument und
/// in der App aus dem Store geschieht nichts.
@MainActor
enum ShotSignal {
    /// Arbeit, auf die ein Foto wartet: Papier lesen, Fundstelle suchen, Vorschau zeichnen.
    static func during(_ work: () async -> Void) async {
        #if DEBUG
        begin()
        await work()
        end()
        #else
        await work()
        #endif
    }

    #if DEBUG
    static let url = FileManager.default.temporaryDirectory.appendingPathComponent("shot-ready")
    private static var isOn: Bool { UserDefaults.standard.bool(forKey: "shotReady") }
    private static var running = 0
    private static var calm: Task<Void, Never>?

    private static func begin() {
        guard isOn else { return }
        running += 1
        calm?.cancel()
        try? FileManager.default.removeItem(at: url)
    }

    private static func end() {
        guard isOn else { return }
        running -= 1
        guard running == 0 else { return }
        // Oft folgt gleich der nächste Schritt (nach dem Lesen die Fundstelle).
        calm = Task {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled, running == 0 else { return }
            FileManager.default.createFile(atPath: url.path, contents: Data())
        }
    }
    #endif
}
