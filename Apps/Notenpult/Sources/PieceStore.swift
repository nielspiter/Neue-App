import Foundation
import Observation
import PhotoCore

/// Alle Daten der App: Stücke, Tagebuch, Aufnahmen. Gespeichert als JSON-Datei in „Application Support/Notenpult“,
/// nur auf diesem iPhone (kein Konto, kein Server). Aufnahmen liegen als Dateien im Unterordner „Takes“.
@MainActor
@Observable
final class PieceStore {
    struct Snapshot: Codable {
        var version = 1
        var pieces: [Piece]
        var sessions: [PracticeSession]
        var takes: [Take]
        var selectedPieceID: UUID?
    }

    private(set) var pieces: [Piece] = []
    private(set) var sessions: [PracticeSession] = []
    private(set) var takes: [Take] = []
    /// Vom Nutzer gewähltes heutiges Stück.
    private(set) var selectedPieceID: UUID?

    let folder: URL

    init(folder: URL? = nil) {
        self.folder = folder ?? Self.defaultFolder
        load()
    }

    static var defaultFolder: URL {
        (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory).appendingPathComponent("Notenpult", isDirectory: true)
    }

    var fileURL: URL { folder.appendingPathComponent("notenpult.json") }
    var takesFolder: URL { folder.appendingPathComponent("Takes", isDirectory: true) }

    // MARK: Laden und Speichern

    func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let snapshot = try? decoder.decode(Snapshot.self, from: data) else { return }
        pieces = snapshot.pieces
        sessions = snapshot.sessions
        takes = snapshot.takes
        selectedPieceID = snapshot.selectedPieceID
    }

    func save() {
        let snapshot = Snapshot(pieces: pieces, sessions: sessions, takes: takes, selectedPieceID: selectedPieceID)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let data = try encoder.encode(snapshot)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            // Speichern fehlgeschlagen (z. B. Speicher voll): Daten bleiben bis zum nächsten Versuch im Arbeitsspeicher.
        }
    }

    // MARK: Stücke

    /// Eigene Stücke (ohne Beispiel).
    var ownPieces: [Piece] { pieces.filter { !$0.isExample } }

    var todayPiece: Piece? {
        PracticePlan.todayPiece(pieces, selected: selectedPieceID, sessions: sessions, now: CoreClock.now)
    }

    func piece(_ id: UUID?) -> Piece? {
        guard let id else { return nil }
        return pieces.first { $0.id == id }
    }

    func add(_ piece: Piece) {
        pieces.insert(piece, at: 0)
        selectedPieceID = piece.id
        save()
    }

    /// Ersetzt ein Stück (z. B. das Gratis-Stück durch ein neues) und behält Tagebuch-Einträge als Text.
    func replace(_ oldID: UUID, with piece: Piece) {
        removeTakes { $0.pieceID == oldID }
        if let old = self.piece(oldID) { removePhotos(of: old) }
        pieces.removeAll { $0.id == oldID }
        add(piece)
    }

    func update(_ piece: Piece) {
        guard let index = pieces.firstIndex(where: { $0.id == piece.id }) else { return }
        pieces[index] = piece
        save()
    }

    func delete(_ id: UUID) {
        removeTakes { $0.pieceID == id }
        if let old = piece(id) { removePhotos(of: old) }
        pieces.removeAll { $0.id == id }
        if selectedPieceID == id { selectedPieceID = nil }
        save()
    }

    func select(_ id: UUID?) {
        selectedPieceID = id
        save()
    }

    func setTarget(_ bpm: Int, for pieceID: UUID) {
        guard var piece = self.piece(pieceID) else { return }
        piece.setTarget(bpm)
        update(piece)
    }

    func setPerformance(_ date: Date?, for pieceID: UUID) {
        guard var piece = self.piece(pieceID) else { return }
        piece.performanceDate = date
        update(piece)
    }

    /// „Sauber“ (`clean == true`) oder „nochmal“ für einen Abschnitt; gibt den neuen Stand zurück.
    @discardableResult
    func record(clean: Bool, pieceID: UUID, sectionID: UUID, now: Date = CoreClock.now) -> SectionState? {
        guard var piece = self.piece(pieceID), let index = piece.sections.firstIndex(where: { $0.id == sectionID }) else { return nil }
        let ladder = piece.ladder(for: piece.sections[index])
        let state = piece.sections[index].state
        piece.sections[index].state = clean ? ladder.clean(state, on: now) : ladder.again(state, on: now)
        update(piece)
        return piece.sections[index].state
    }

    // MARK: Tagebuch

    func addSession(_ session: PracticeSession) {
        sessions.append(session)
        sessions.sort { $0.date > $1.date }
        save()
    }

    func deleteSession(_ id: UUID) {
        sessions.removeAll { $0.id == id }
        save()
    }

    // MARK: Aufnahmen

    func addTake(_ take: Take) {
        takes.insert(take, at: 0)
        save()
    }

    func takeList(pieceID: UUID, sectionID: UUID?) -> [Take] {
        takes.filter { $0.pieceID == pieceID && (sectionID == nil || $0.sectionID == sectionID) }
            .sorted { $0.date > $1.date }
    }

    func deleteTake(_ id: UUID) {
        removeTakes { $0.id == id }
        save()
    }

    private func removeTakes(where match: (Take) -> Bool) {
        for take in takes where match(take) {
            try? FileManager.default.removeItem(at: takesFolder.appendingPathComponent(take.fileName))
        }
        takes.removeAll(where: match)
    }

    // MARK: Alles löschen

    func deleteAll() {
        pieces = []
        sessions = []
        takes = []
        selectedPieceID = nil
        try? FileManager.default.removeItem(at: folder)
        UserDefaults.standard.removeObject(forKey: DemoContent.insertedKey)
    }

    // MARK: Beispiel

    /// Beim ersten Start das Beispielstück auf das Pult legen, damit nichts leer ist.
    func insertExampleIfNeeded(defaults: UserDefaults = .standard) {
        guard pieces.isEmpty, !defaults.bool(forKey: DemoContent.insertedKey) else { return }
        defaults.set(true, forKey: DemoContent.insertedKey)
        pieces = [DemoContent.clementi(now: CoreClock.now, practiced: false)]
        save()
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES`): Beispielstück mit Übe-Stand, Auftritt und einer Woche Tagebuch.
    func seedDemo(now: Date = CoreClock.now) {
        guard ownPieces.isEmpty, sessions.isEmpty else { return }
        let piece = DemoContent.clementi(now: now, practiced: true)
        pieces = [piece]
        selectedPieceID = piece.id
        sessions = DemoContent.sessions(for: piece, now: now)
        save()
    }
}
