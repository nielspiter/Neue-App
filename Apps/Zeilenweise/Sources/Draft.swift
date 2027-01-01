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
    /// So viele Fotos fehlen, weil das iPhone sie nicht mehr sichern konnte.
    var missing = 0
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
        /// Anzahl der Fotos, die dazugehören.
        let photos: Int
    }

    nonisolated static let directory = URL.applicationSupportDirectory.appendingPathComponent("ManuLinea-Entwurf", isDirectory: true)

    /// Foto, wie es auch die Mappe ablegt.
    nonisolated static func jpeg(_ image: UIImage) -> Data? { ImagePrep.uploadJPEG(ImagePrep.resized(image, maxSide: 2048), fine: true) }

    /// Neuer Entwurf. Text und Änderungen stehen sofort auf dem iPhone, die Fotos einen Augenblick später. `false`, wenn etwas davon nicht
    /// gesichert werden konnte (Speicher voll).
    @discardableResult
    static func begin(reading: HandwritingReading, language: String, edits: PageEdits = PageEdits(), images: [UIImage], in folder: URL = directory) async -> Bool {
        clear(in: folder)
        let id = UUID().uuidString
        guard let head = try? JSONEncoder().encode(Head(id: id, language: language, reading: reading, photos: images.count)),
              (try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)) != nil,
              (try? head.write(to: folder.appendingPathComponent("seite.json"), options: .atomic)) != nil else { return false }
        var isComplete = update(edits, in: folder)
        for (index, image) in images.enumerated() {
            let data = await Task.detached(priority: .userInitiated) { jpeg(image) }.value
            // Inzwischen gesichert, verworfen oder durch eine neue Seite ersetzt.
            guard self.head(in: folder)?.id == id else { return true }
            if (try? data?.write(to: photo(index, in: folder), options: .atomic)) == nil { isComplete = false }
        }
        return isComplete
    }

    /// Berichtigungen nachtragen; ohne Entwurf geschieht nichts. `false`, wenn das iPhone sie nicht sichern konnte.
    @discardableResult
    static func update(_ edits: PageEdits, in folder: URL = directory) -> Bool {
        guard FileManager.default.fileExists(atPath: folder.appendingPathComponent("seite.json").path) else { return true }
        return (try? JSONEncoder().encode(edits).write(to: folder.appendingPathComponent("aenderungen.json"), options: .atomic)) != nil
    }

    static func load(in folder: URL = directory) -> PageDraft? {
        guard let head = self.head(in: folder), head.reading.isUsable else { return nil }
        let edits = (try? Data(contentsOf: folder.appendingPathComponent("aenderungen.json"))).flatMap { try? JSONDecoder().decode(PageEdits.self, from: $0) }
        var pages: [Data] = []
        while let data = try? Data(contentsOf: photo(pages.count, in: folder)) { pages.append(data) }
        return PageDraft(id: head.id, reading: head.reading, language: head.language, edits: edits ?? PageEdits(), pages: pages,
                         missing: max(0, head.photos - pages.count))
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

    /// Änderungen an einer Seite in der Mappe sofort sichern. `false`, wenn das iPhone nicht sichern konnte.
    @MainActor
    static func keep(_ context: ModelContext, saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        do {
            try saving(context)
            return true
        } catch {
            return false
        }
    }

    /// Seite löschen und alles, was sonst noch von ihr auf dem iPhone liegt: zwischengespeicherte Antworten, Ausschnitte und Ausfuhren.
    /// `false`, wenn das iPhone das Löschen nicht sichern konnte: Dann ist die Seite noch da.
    @MainActor
    @discardableResult
    func remove(from context: ModelContext, answers: URL = AnswerCache.directory,
                saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        let reading = self.reading
        context.delete(self)
        guard SavedDocument.keep(context, saving: saving) else {
            context.rollback()
            return false
        }
        AnswerCache.remove(reading, in: answers)
        CutStore.clear()
        ExportFolder.clear()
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
    @State private var isUnsafe = false

    init(draft: PageDraft, onSaved: @escaping () -> Void, onClose: @escaping () -> Void) {
        self.draft = draft; self.onSaved = onSaved; self.onClose = onClose
        _images = State(initialValue: draft.pages.compactMap(UIImage.init(data:)))
    }

    var body: some View {
        ReadingView(reading: draft.reading, images: images, target: draft.language,
                    onClose: { if isSaved { onClose() } else { asksToClose = true } },
                    onSave: save, onSavedChange: { isSaved = $0 }, edits: draft.edits,
                    onEdits: { if !DraftStore.update($0) { isUnsafe = true } })
            .draftAlert($isUnsafe)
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

extension View {
    /// Eine Änderung an einer gespeicherten Seite ließ sich nicht sichern: Der Nutzer muss es wissen.
    func changeAlert(_ isPresented: Binding<Bool>) -> some View {
        background {
            Color.clear.alert(T("edit.failed.title"), isPresented: isPresented) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("edit.failed.text"))
            }
        }
    }

    /// Die PDF zum Teilen ließ sich nicht anlegen.
    func pdfAlert(_ isPresented: Binding<Bool>) -> some View {
        background {
            Color.clear.alert(T("pdf.failed.title"), isPresented: isPresented) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("pdf.failed.text"))
            }
        }
    }

    /// Das iPhone kann die offene Seite nicht zwischensichern: Dann muss der Nutzer es wissen, solange sie noch da ist.
    func draftAlert(_ isPresented: Binding<Bool>) -> some View {
        background {
            Color.clear.alert(T("draft.failed.title"), isPresented: isPresented) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("draft.failed.text"))
            }
        }
    }
}

/// Zwischengespeicherte Antworten der Auswertung (Text ohne Foto), die der Kern auf dem iPhone ablegt. Wer eine Seite löscht, löscht auch
/// ihre Antwort; abgelaufene Antworten verschwinden dabei gleich mit. Antworten nachträglicher Übersetzungen nennen ihre Seite nicht, sie
/// gehen deshalb immer mit: Die Übersetzungen selbst stehen in der Mappe.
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
            let isReading = answer?.lines.contains { !$0.original.isEmpty } ?? false
            if isOwn || !isReading || now.timeIntervalSince(date) >= maxAge { try? manager.removeItem(at: url) }
        }
    }

    /// Kennung, wie sie nach dem Ablegen in der Mappe gilt.
    private static func stored(_ reading: HandwritingReading) -> String {
        let again = (try? JSONEncoder().encode(reading)).flatMap { try? JSONDecoder().decode(HandwritingReading.self, from: $0) }
        return (again ?? reading).fingerprint
    }
}
