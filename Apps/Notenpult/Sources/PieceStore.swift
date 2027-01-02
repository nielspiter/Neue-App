import Foundation
import Observation
import PhotoCore
import UIKit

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

    enum Loaded {
        case fresh, ok
        /// Datei da, aber noch verschlossen: nichts überschreiben, später neu lesen.
        case locked
        /// Datei nicht lesbar: liegt daneben als `….defekt`, die App beginnt leer und sagt es.
        case damaged
    }

    private(set) var loaded: Loaded = .fresh
    /// Der letzte Stand liegt nur im Arbeitsspeicher, meist weil das iPhone voll ist. `RootView` sagt es, bis es wieder klappt.
    private(set) var saveFailed = false
    /// Zuletzt gelöscht und noch zurückzuholen (`Removed`).
    var removed: Removed?
    /// Zählt hoch, wenn ein neuer Tag beginnt oder Uhr und Zeitzone wechseln; alle Seiten lesen `today` und zeichnen neu.
    private(set) var dayMark = 0
    @ObservationIgnored var now: () -> Date = { CoreClock.now }
    let folder: URL
    @ObservationIgnored var crops: [String: SheetPicture] = [:]
    @ObservationIgnored var plain: [String: PlainSheet] = [:]
    /// Dateien von Gelöschtem. Sie gehen erst, wenn der Stand ohne sie gesichert ist: Sonst stünde nach einem Neustart ein Stück ohne seine
    /// Fotos oder eine Aufnahme ohne Ton da.
    @ObservationIgnored private var leftovers: [URL] = []

    init(folder: URL? = nil) {
        self.folder = folder ?? Self.defaultFolder
        load()
    }

    /// Das „Heute“, mit dem alle Seiten rechnen.
    var today: Date {
        _ = dayMark
        return now()
    }

    /// Beim Zurückkommen, um Mitternacht, bei neuer Uhrzeit oder Zeitzone.
    func refreshDay() {
        if loaded == .locked { unlock() }
        if saveFailed { save() }
        dayMark += 1
    }

    static var defaultFolder: URL {
        (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory).appendingPathComponent("Notenpult", isDirectory: true)
    }

    var fileURL: URL { folder.appendingPathComponent("notenpult.json") }
    /// Hier liegt eine Datei, die sich nicht lesen ließ.
    private var damagedURL: URL { fileURL.appendingPathExtension("defekt") }
    var takesFolder: URL { folder.appendingPathComponent("Takes", isDirectory: true) }

    // MARK: Laden und Speichern

    func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            loaded = .fresh
            return
        }
        guard let data = try? Data(contentsOf: fileURL) else {
            loaded = .locked
            return
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let snapshot = try? decoder.decode(Snapshot.self, from: data) else {
            // Nie überschreiben, was vielleicht noch zu retten ist.
            var copy = damagedURL
            // Eine früher gerettete Datei bleibt auch liegen.
            if FileManager.default.fileExists(atPath: copy.path) { copy = copy.appendingPathExtension(UUID().uuidString) }
            do {
                try FileManager.default.moveItem(at: fileURL, to: copy)
                loaded = .damaged
            } catch {
                // Sie liegt noch an ihrem Platz: nichts darüber schreiben und es später noch einmal versuchen.
                loaded = .locked
            }
            return
        }
        loaded = .ok
        pieces = snapshot.pieces
        sessions = snapshot.sessions
        takes = snapshot.takes.map(withBars)
        selectedPieceID = snapshot.selectedPieceID
    }

    /// Die Datei war noch verschlossen. Was inzwischen eingetragen wurde, kommt zu dem dazu, was in ihr steht.
    private func unlock() {
        let mine = (pieces: pieces, sessions: sessions, takes: takes)
        load()
        guard loaded == .ok else { return }
        pieces = mine.pieces.filter { new in !pieces.contains { $0.id == new.id } } + pieces
        sessions = (mine.sessions.filter { new in !sessions.contains { $0.id == new.id } } + sessions).sorted { $0.date > $1.date }
        takes = mine.takes.filter { new in !takes.contains { $0.id == new.id } } + takes
    }

    func save() {
        guard loaded != .locked else {
            saveFailed = true
            return
        }
        let snapshot = Snapshot(pieces: pieces, sessions: sessions, takes: takes, selectedPieceID: selectedPieceID)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let data = try encoder.encode(snapshot)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            if saveFailed { saveFailed = false }
            clearLeftovers()
        } catch {
            // Zum Beispiel Speicher voll: Die Daten bleiben bis zum nächsten Versuch im Arbeitsspeicher, und die App sagt es.
            saveFailed = true
        }
    }

    /// Dateien löschen, sobald der gesicherte Stand sie nicht mehr nennt.
    func discard(_ files: [URL]) { leftovers += files }

    private func clearLeftovers() {
        for file in leftovers { try? FileManager.default.removeItem(at: file) }
        leftovers = []
    }

    // MARK: Stücke

    /// Eigene Stücke (ohne Beispiel).
    var ownPieces: [Piece] { pieces.filter { !$0.isExample } }

    var todayPiece: Piece? {
        PracticePlan.todayPiece(pieces, selected: selectedPieceID, sessions: sessions, now: today)
    }

    func piece(_ id: UUID?) -> Piece? {
        guard let id else { return nil }
        return pieces.first { $0.id == id }
    }

    func add(_ piece: Piece) {
        // Zweimal schnell getippt: Es bleibt ein Stück.
        guard self.piece(piece.id) == nil else { return }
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
        moveTakes(from: pieces[index], to: piece)
        pieces[index] = piece
        save()
    }

    /// Wurde ein Abschnitt mit einem anderen verbunden oder fiel er weg, gehören seine Aufnahmen zu dem, der jetzt seine Takte hat. Sonst
    /// lägen sie auf dem iPhone, ohne dass man sie noch findet.
    private func moveTakes(from old: Piece, to new: Piece) {
        for i in takes.indices where takes[i].pieceID == new.id {
            guard let gone = old.section(takes[i].sectionID), new.section(gone.id) == nil else { continue }
            guard let home = new.sections.first(where: { $0.contains(bar: gone.fromBar) }) ?? new.sections.last else { continue }
            takes[i].sectionID = home.id
        }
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
        // Mittags: So bleibt der Tag auch in einer anderen Zeitzone derselbe.
        piece.performanceDate = date.flatMap { TextLanguage.calendar.date(bySettingHour: 12, minute: 0, second: 0, of: $0) }
        update(piece)
    }

    func setCurrent(_ bpm: Int, pieceID: UUID, sectionID: UUID) {
        guard var piece = self.piece(pieceID) else { return }
        piece.setCurrent(bpm, sectionID: sectionID)
        update(piece)
    }

    func setArea(_ area: PhotoArea?, pieceID: UUID, sectionID: UUID) {
        guard var piece = self.piece(pieceID), let index = piece.sections.firstIndex(where: { $0.id == sectionID }) else { return }
        piece.sections[index].mark(area)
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

    func updateSession(_ session: PracticeSession) {
        guard let index = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        sessions[index] = session
        sessions.sort { $0.date > $1.date }
        save()
    }

    /// Die laufende Übe-Einheit: Beim Verlassen der App steht sie schon da, bei „Fertig“ zählt der letzte Stand. `nil` = nichts passiert.
    func keepSession(_ session: PracticeSession?, id: UUID) {
        guard session != nil || sessions.contains(where: { $0.id == id }) else { return }
        sessions.removeAll { $0.id == id }
        if var session {
            session.id = id
            sessions.append(session)
            sessions.sort { $0.date > $1.date }
        }
        save()
    }

    func deleteSession(_ id: UUID) {
        guard let session = sessions.first(where: { $0.id == id }) else { return }
        forgetRemoved()
        sessions.removeAll { $0.id == id }
        removed = .session(session)
        save()
    }

    // MARK: Aufnahmen

    func addTake(_ take: Take) {
        takes.insert(withBars(take), at: 0)
        save()
    }

    /// Die Takte, die sein Abschnitt jetzt hat, an der Aufnahme merken: Danach darf er sich ändern oder mit einem anderen verbunden werden.
    /// Aufnahmen aus älteren Fassungen bekommen sie beim Laden.
    private func withBars(_ take: Take) -> Take {
        guard take.bars == nil, let section = piece(take.pieceID)?.section(take.sectionID) else { return take }
        var out = take
        out.bars = [section.fromBar, section.toBar]
        return out
    }

    /// Dateien ohne Eintrag entfernen (App während einer Aufnahme beendet).
    func removeOrphanTakes() {
        // Nach einer beschädigten Datei nichts anfassen: Vielleicht lassen sich die Daten noch retten.
        guard loaded == .ok, !saveFailed, !FileManager.default.fileExists(atPath: damagedURL.path) else { return }
        var known = Set(takes.map(\.fileName))
        if case .take(let take)? = removed { known.insert(take.fileName) }
        for file in (try? FileManager.default.contentsOfDirectory(atPath: takesFolder.path)) ?? [] where !known.contains(file) {
            try? FileManager.default.removeItem(at: takesFolder.appendingPathComponent(file))
        }
    }

    func takeList(pieceID: UUID, sectionID: UUID?) -> [Take] {
        takes.filter { $0.pieceID == pieceID && (sectionID == nil || $0.sectionID == sectionID) }
            .sorted { $0.date > $1.date }
    }

    /// Aufnahmen des ganzen Stücks, ohne die einzelner Abschnitte.
    func wholeTakes(pieceID: UUID) -> [Take] { takeList(pieceID: pieceID, sectionID: nil).filter { $0.sectionID == nil } }

    /// Die Datei geht erst, wenn „Rückgängig“ vorbei ist (`forgetRemoved`).
    func deleteTake(_ id: UUID) {
        guard let take = takes.first(where: { $0.id == id }) else { return }
        forgetRemoved()
        takes.removeAll { $0.id == id }
        removed = .take(take)
        save()
    }

    /// Dieselbe Übe-Einheit oder Aufnahme steht wieder da, wo sie war: Beide Listen gehen nach dem Datum.
    func undoRemove() {
        switch removed {
        case .session(let session)?: sessions = (sessions + [session]).sorted { $0.date > $1.date }
        case .take(let take)?: takes = (takes + [take]).sorted { $0.date > $1.date }
        case nil: return
        }
        removed = nil
        save()
    }

    /// Das Angebot ist vorbei: geschlossen, an anderer Stelle weitergemacht oder etwas anderes gelöscht.
    func forgetRemoved() {
        guard let removed else { return }
        self.removed = nil
        guard case .take(let take) = removed else { return }
        discard([takesFolder.appendingPathComponent(take.fileName)])
        // Der Stand ohne die Aufnahme ist meist schon gesichert; sonst geht die Datei mit dem nächsten Sichern.
        if !saveFailed { clearLeftovers() }
    }

    private func removeTakes(where match: (Take) -> Bool) {
        discard(takes.filter(match).map { takesFolder.appendingPathComponent($0.fileName) })
        takes.removeAll(where: match)
    }

    // MARK: Alles löschen

    func deleteAll() {
        pieces = []
        sessions = []
        takes = []
        selectedPieceID = nil
        removed = nil
        leftovers = []
        crops = [:]
        plain = [:]
        try? FileManager.default.removeItem(at: folder)
        loaded = .fresh
        // Ist noch etwas da, sagt es die App; das nächste Sichern schreibt den leeren Stand und räumt den Rest weg.
        saveFailed = FileManager.default.fileExists(atPath: folder.path)
        if saveFailed { discard(files(in: takesFolder) + files(in: pagesFolder)) }
        UserDefaults.standard.removeObject(forKey: DemoContent.insertedKey)
    }

    private func files(in folder: URL) -> [URL] {
        (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
    }

    // MARK: Beispiel

    /// Beim ersten Start das Beispielstück auf das Pult legen, damit nichts leer ist.
    func insertExampleIfNeeded(defaults: UserDefaults = .standard) {
        guard loaded == .fresh, pieces.isEmpty, !defaults.bool(forKey: DemoContent.insertedKey) else { return }
        defaults.set(true, forKey: DemoContent.insertedKey)
        var piece = DemoContent.etude(now: now(), practiced: false)
        attachExample(to: &piece)
        pieces = [piece]
        loaded = .ok
        save()
    }

    private func attachExample(to piece: inout Piece, photo: UIImage? = DemoContent.photo) {
        guard let photo else { return }
        let ready = SheetStraightener.prepare([photo], piece: piece)
        piece = ready.piece
        attachPhotos(ready.photos, originals: [photo], to: &piece)
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES`): Beispielstück mit Übe-Stand, Auftritt und einer Woche Tagebuch.
    /// `variant` (`-shotDemo`): `many` zwei Stücke ohne Auftritt, `clean` alles sauber, `six` und `sixClean` sechs Abschnitte, `nine` neun, `near` kurz vor dem Ziel, `long` und `longSection` lange Namen, `own` ein eigenes Stück dazu, `second` das ohne Foto auf dem Pult, `bare` ohne Notenfoto,
    /// `hand` ohne Mitlaufen, `shadow`, `blurred` und `tilted` ein schwieriges Foto (nur Debug).
    func seedDemo(second: Bool = false, variant: String = "", now: Date = CoreClock.now) {
        guard (ownPieces.isEmpty && sessions.isEmpty) || UserDefaults.standard.object(forKey: "shotStage") != nil else { return }
        var piece = DemoContent.etude(now: now, practiced: true)
        #if DEBUG
        if ["shadow", "blurred", "tilted"].contains(variant) { attachExample(to: &piece, photo: DemoContent.hardPhoto(variant)) } else if variant != "bare" { attachExample(to: &piece) }
        #else
        if variant != "bare" { attachExample(to: &piece) }
        #endif
        DemoContent.change(&piece, variant)
        pieces = second || ["many", "long", "own", "second"].contains(variant) ? [piece, DemoContent.second(now: now)] : [piece]
        // `second`: Das Stück ohne Foto liegt auf dem Pult.
        selectedPieceID = variant == "second" ? pieces.last?.id : piece.id
        takes = DemoContent.takes(for: piece, in: takesFolder, now: now)
        loaded = .ok
        sessions = DemoContent.sessions(for: piece, now: now, today: variant == "many")
        save()
    }
}
