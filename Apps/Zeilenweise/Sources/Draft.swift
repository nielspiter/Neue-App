import PhotoCore
import SwiftData
import SwiftUI

/// Gelesene Seite, die noch nicht in der Mappe liegt, samt Berichtigungen und Fotos.
struct PageDraft: Identifiable {
    let id: String
    let reading: HandwritingReading
    let language: String
    let edits: PageEdits
    let pages: [Data]
}

/// Legt eine frische Lesung sofort auf dem iPhone ab: Beendet iOS die App im Hintergrund, geht nichts verloren und die Seite muss nicht
/// noch einmal gelesen werden. Es gibt immer höchstens einen Entwurf. Er verschwindet, sobald die Seite in der Mappe liegt, verworfen
/// wird oder alle Daten gelöscht werden.
@MainActor
enum DraftStore {
    private struct Head: Codable {
        let id: String
        let language: String
        let reading: HandwritingReading
    }

    nonisolated static let directory = URL.applicationSupportDirectory.appendingPathComponent("ManuLinea-Entwurf", isDirectory: true)

    /// Foto, wie es auch die Mappe ablegt.
    nonisolated static func jpeg(_ image: UIImage) -> Data? { ImagePrep.uploadJPEG(ImagePrep.resized(image, maxSide: 2048), fine: true) }

    /// Neuer Entwurf. Text und Änderungen stehen sofort auf dem iPhone, die Fotos einen Augenblick später.
    static func begin(reading: HandwritingReading, language: String, edits: PageEdits = PageEdits(), images: [UIImage], in folder: URL = directory) async {
        clear(in: folder)
        let id = UUID().uuidString
        guard let head = try? JSONEncoder().encode(Head(id: id, language: language, reading: reading)),
              (try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)) != nil,
              (try? head.write(to: folder.appendingPathComponent("seite.json"), options: .atomic)) != nil else { return }
        update(edits, in: folder)
        for (index, image) in images.enumerated() {
            let data = await Task.detached(priority: .userInitiated) { jpeg(image) }.value
            // Inzwischen gesichert, verworfen oder durch eine neue Seite ersetzt.
            guard self.head(in: folder)?.id == id else { return }
            try? data?.write(to: photo(index, in: folder), options: .atomic)
        }
    }

    /// Berichtigungen nachtragen; ohne Entwurf geschieht nichts.
    static func update(_ edits: PageEdits, in folder: URL = directory) {
        guard FileManager.default.fileExists(atPath: folder.appendingPathComponent("seite.json").path) else { return }
        try? JSONEncoder().encode(edits).write(to: folder.appendingPathComponent("aenderungen.json"), options: .atomic)
    }

    static func load(in folder: URL = directory) -> PageDraft? {
        guard let head = self.head(in: folder), head.reading.isUsable else { return nil }
        let edits = (try? Data(contentsOf: folder.appendingPathComponent("aenderungen.json"))).flatMap { try? JSONDecoder().decode(PageEdits.self, from: $0) }
        var pages: [Data] = []
        while let data = try? Data(contentsOf: photo(pages.count, in: folder)) { pages.append(data) }
        return PageDraft(id: head.id, reading: head.reading, language: head.language, edits: edits ?? PageEdits(), pages: pages)
    }

    static func clear(in folder: URL = directory) { try? FileManager.default.removeItem(at: folder) }

    private static func head(in folder: URL) -> Head? {
        (try? Data(contentsOf: folder.appendingPathComponent("seite.json"))).flatMap { try? JSONDecoder().decode(Head.self, from: $0) }
    }

    private static func photo(_ index: Int, in folder: URL) -> URL { folder.appendingPathComponent("foto-\(index + 1).jpg") }
}

extension SavedDocument {
    /// In die Mappe legen. `false`, wenn das iPhone nicht sichern konnte: Dann bleibt auch kein halber Eintrag zurück.
    @MainActor
    func file(in context: ModelContext, saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        context.insert(self)
        do {
            try saving(context)
        } catch {
            context.delete(self)
            return false
        }
        DraftStore.clear()
        return true
    }

    /// Abzeichen und Bewertungsfrage nach dem Ablegen.
    @MainActor
    func celebrate(_ edits: PageEdits, context: ModelContext, badges: BadgeStore, core: CoreServices) {
        let all = (try? context.fetch(FetchDescriptor<SavedDocument>())) ?? []
        Achievements.evaluate(documents: all, decidedWord: !edits.chosen.isEmpty, badges: badges)
        core.notePositiveMoment()
    }
}

/// Entwurf vom letzten Mal: weiterlesen, berichtigen und in die Mappe legen. Zählt nicht noch einmal.
struct DraftScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    let draft: PageDraft
    let onSaved: () -> Void
    let onClose: () -> Void
    @State private var images: [UIImage]
    @State private var isSaved = false
    @State private var asksToClose = false

    init(draft: PageDraft, onSaved: @escaping () -> Void, onClose: @escaping () -> Void) {
        self.draft = draft; self.onSaved = onSaved; self.onClose = onClose
        _images = State(initialValue: draft.pages.compactMap(UIImage.init(data:)))
    }

    var body: some View {
        ReadingView(reading: draft.reading, images: images, target: draft.language,
                    onClose: { if isSaved { onClose() } else { asksToClose = true } },
                    onSave: save, onSavedChange: { isSaved = $0 }, edits: draft.edits, onEdits: { DraftStore.update($0) })
            .confirmationDialog(T("result.close.title"), isPresented: $asksToClose, titleVisibility: .visible) {
                Button(T("result.close.discard"), role: .destructive) { DraftStore.clear(); onClose() }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("result.close.text"))
            }
    }

    private func save(_ edits: PageEdits) -> SavedDocument? {
        let document = SavedDocument(reading: draft.reading, pages: draft.pages, targetLanguage: draft.language, edits: edits)
        guard document.file(in: context) else { return nil }
        document.celebrate(edits, context: context, badges: badges, core: core)
        onSaved()
        return document
    }
}

/// Zwischengespeicherte Antworten der Auswertung (Text ohne Foto), die der Kern auf dem iPhone ablegt. Wer eine Seite löscht, löscht auch
/// ihre Antwort; abgelaufene Antworten verschwinden dabei gleich mit.
enum AnswerCache {
    /// Ordner und Frist des Kerns (`ResultCache`).
    static let directory = URL.applicationSupportDirectory.appendingPathComponent("PhotoCoreResults", isDirectory: true)
    static let maxAge: TimeInterval = 14 * 24 * 3600

    private struct Answer: Decodable { let result: HandwritingReading }

    static func remove(_ reading: HandwritingReading?, now: Date = .now, in folder: URL = directory) {
        let manager = FileManager.default
        let files = (try? manager.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
        let own = reading.map(stored)
        for url in files where url.pathExtension == "json" {
            let date = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
            let answer = (try? Data(contentsOf: url)).flatMap { try? JSONDecoder().decode(Answer.self, from: $0) }?.result
            let isOwn = own != nil && answer.map(stored) == own
            if isOwn || now.timeIntervalSince(date) >= maxAge { try? manager.removeItem(at: url) }
        }
    }

    /// Kennung, wie sie nach dem Ablegen in der Mappe gilt.
    private static func stored(_ reading: HandwritingReading) -> String {
        let again = (try? JSONEncoder().encode(reading)).flatMap { try? JSONDecoder().decode(HandwritingReading.self, from: $0) }
        return (again ?? reading).fingerprint
    }
}
