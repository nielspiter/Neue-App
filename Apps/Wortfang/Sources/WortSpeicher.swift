import Foundation
import Observation
import UIKit
import PhotoCore

/// Alle Daten von Wortfang, nur auf dem iPhone: Szenen, Wörter, Lernstand und die Tage mit Runde (JSON-Datei im Ordner
/// „Application Support“ der App), Fotos als JPEG daneben. Nichts davon wird übertragen.
@Observable
final class WortSpeicher {
    private(set) var scenes: [SceneEntry] = []
    /// Zeitpunkte abgeschlossener Tagesrunden (für die Serie).
    private(set) var rounds: [Date] = []

    private let folder: URL
    private var file: URL { folder.appendingPathComponent("wortfang.json") }
    private var photoFolder: URL { folder.appendingPathComponent("Fotos", isDirectory: true) }

    private struct Ablage: Codable {
        var scenes: [SceneEntry]
        var rounds: [Date]
    }

    /// `folder`: nur für Tests ein eigener Ordner.
    init(folder: URL? = nil) {
        let base = folder ?? (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory).appendingPathComponent("Wortfang", isDirectory: true)
        self.folder = base
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        load()
    }

    // MARK: Lesen

    /// Szenen der Lernsprache, eigene zuerst (neueste oben), dann das Startpaket.
    func sceneList(language: String) -> [SceneEntry] {
        let mine = scenes.filter { $0.language == language && !$0.isStarter }.sorted { $0.date > $1.date }
        let starter = scenes.filter { $0.language == language && $0.isStarter }
        return mine + starter
    }

    func words(language: String) -> [WordCard] {
        scenes.filter { $0.language == language }.flatMap(\.words)
    }

    func scene(id: UUID) -> SceneEntry? { scenes.first { $0.id == id } }

    func scene(containing wordID: UUID) -> SceneEntry? {
        scenes.first { $0.words.contains { $0.id == wordID } }
    }

    func photo(for scene: SceneEntry) -> UIImage? {
        guard let name = scene.photoFile else { return nil }
        return UIImage(contentsOfFile: photoFolder.appendingPathComponent(name).path)
    }

    // MARK: Ändern

    /// Startpaket für die Lernsprache einmal anlegen (ohne vorhandene Szenen anzufassen).
    func ensureStarterPack(language: String, native: String, now: Date = CoreClock.now) {
        guard !scenes.contains(where: { $0.language == language && $0.isStarter }),
              let pack = Startpaket.laden() else { return }
        scenes += pack.szenen(lernsprache: language, muttersprache: native, now: now)
        save()
    }

    /// Eine neue Szene aus einem Foto speichern. Gibt die Szene zurück.
    @discardableResult
    func addScene(title: String, language: String, words: [WordCard], image: UIImage?, now: Date = CoreClock.now) -> SceneEntry {
        var photoName: String?
        if let image, let data = Self.jpeg(image) {
            try? FileManager.default.createDirectory(at: photoFolder, withIntermediateDirectories: true)
            let name = UUID().uuidString + ".jpg"
            if (try? data.write(to: photoFolder.appendingPathComponent(name), options: .atomic)) != nil { photoName = name }
        }
        let scene = SceneEntry(title: title.trimmingCharacters(in: .whitespacesAndNewlines), language: language, date: now,
                               photoFile: photoName, symbol: "camera", words: words)
        scenes.append(scene)
        save()
        return scene
    }

    func renameScene(_ id: UUID, title: String) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        scenes[index].title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        save()
    }

    /// Szene für die Reise vormerken (Schalter „Für die Reise“).
    func setTrip(_ id: UUID, _ trip: Bool) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        scenes[index].trip = trip ? true : nil
        save()
    }

    /// Anlass einer Szene festlegen (Gliederung in „Szenen“); `nil` = wieder automatisch ermitteln.
    func setAnlass(_ id: UUID, _ anlass: String?) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        scenes[index].anlass = anlass
        save()
    }

    /// Vorschlag bestätigen („Stimmt so“): gilt als geprüft und darf ab jetzt in die Wiederholung.
    func bestaetige(_ wordID: UUID) {
        for s in scenes.indices {
            if let w = scenes[s].words.firstIndex(where: { $0.id == wordID }) {
                scenes[s].words[w].needsReview = false
                scenes[s].words[w].confirmed = true
                save()
                return
            }
        }
    }

    /// Erklärsprache gewechselt: Übersetzungen des Startpakets neu setzen, Lernstand bleibt.
    func uebersetzeStartpaket(native: String) {
        guard let pack = Startpaket.laden() else { return }
        var geaendert = false
        for sprache in Set(scenes.filter(\.isStarter).map(\.language)) {
            var neu: [String: WordCard] = [:]
            for scene in pack.szenen(lernsprache: sprache, muttersprache: native, now: CoreClock.now) {
                for word in scene.words {
                    if let id = word.starterID { neu[id] = word }
                }
            }
            for s in scenes.indices where scenes[s].language == sprache && scenes[s].isStarter {
                for w in scenes[s].words.indices {
                    guard let id = scenes[s].words[w].starterID, let frisch = neu[id] else { continue }
                    scenes[s].words[w].translation = frisch.translation
                    scenes[s].words[w].exampleTranslation = frisch.exampleTranslation
                    geaendert = true
                }
            }
        }
        if geaendert { save() }
    }

    func deleteScene(_ id: UUID) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        if let name = scenes[index].photoFile {
            try? FileManager.default.removeItem(at: photoFolder.appendingPathComponent(name))
        }
        scenes.remove(at: index)
        save()
    }

    /// Wort ändern (z. B. nach „bitte prüfen“).
    func update(_ word: WordCard) {
        for s in scenes.indices {
            if let w = scenes[s].words.firstIndex(where: { $0.id == word.id }) {
                scenes[s].words[w] = word
                save()
                return
            }
        }
    }

    func deleteWord(_ id: UUID) {
        for s in scenes.indices {
            scenes[s].words.removeAll { $0.id == id }
        }
        save()
    }

    /// Antwort in der Runde in den Plan übernehmen.
    func answer(_ id: UUID, correct: Bool, now: Date = CoreClock.now) {
        for s in scenes.indices {
            if let w = scenes[s].words.firstIndex(where: { $0.id == id }) {
                let word = scenes[s].words[w]
                scenes[s].words[w] = correct ? Wiederholung.richtig(word, now: now) : Wiederholung.falsch(word, now: now)
                save()
                return
            }
        }
    }

    func finishRound(now: Date = CoreClock.now) {
        rounds.append(now)
        save()
    }

    func roundDoneToday(now: Date = CoreClock.now, calendar: Calendar = .current) -> Bool {
        rounds.contains { calendar.isDate($0, inSameDayAs: now) }
    }

    func streak(now: Date = CoreClock.now) -> Int {
        Serie.laenge(runden: rounds, heute: now)
    }

    /// Alles löschen (Profil → Daten löschen).
    func deleteAll() {
        scenes = []
        rounds = []
        try? FileManager.default.removeItem(at: photoFolder)
        save()
    }

    /// Nur für Bildschirmfotos: Tage mit Runde nachtragen.
    func seedRounds(_ dates: [Date]) {
        rounds = dates
        save()
    }

    // MARK: Datei

    private func load() {
        guard let data = try? Data(contentsOf: file) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let stored = try? decoder.decode(Ablage.self, from: data) else { return }
        scenes = stored.scenes
        rounds = stored.rounds
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(Ablage(scenes: scenes, rounds: rounds)) else { return }
        try? data.write(to: file, options: [.atomic, .completeFileProtection])
    }

    /// Foto verkleinert (lange Seite 1280 Pixel) als JPEG.
    static func jpeg(_ image: UIImage) -> Data? {
        let maxSide: CGFloat = 1280
        let size = image.size
        let scale = min(1, maxSide / max(size.width, size.height, 1))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return small.jpegData(compressionQuality: 0.8)
    }
}
