import Foundation
import SwiftData

/// Ordner für Dateien zum Teilen. Er liegt im Zwischenspeicher und wird bei jedem Start und beim Löschen aller Daten geleert,
/// damit keine alte Kopie des Tagebuchs liegen bleibt.
enum ShareFolder {
    static var url: URL { FileManager.default.temporaryDirectory.appendingPathComponent("teilen", isDirectory: true) }

    static func file(_ name: String) throws -> URL {
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url.appendingPathComponent(name)
    }

    /// Geteilte Dateien und liegen gebliebene Video-Kopien der Technik-Prüfung entfernen.
    static func clear(in folder: URL = FileManager.default.temporaryDirectory) {
        let manager = FileManager.default
        try? manager.removeItem(at: folder.appendingPathComponent("teilen", isDirectory: true))
        let names = (try? manager.contentsOfDirectory(atPath: folder.path)) ?? []
        for name in names where name.hasPrefix("haltungscheck-") {
            try? manager.removeItem(at: folder.appendingPathComponent(name))
        }
    }
}

/// Sicherung des Tagebuchs als eine Datei: Trainings, Routinen, eigene Übungen und Körpermaße. Nicht enthalten sind
/// Technik-Aufnahmen und Einstellungen; das steht so auch auf der Seite. Die Datei verlässt das iPhone nur, wenn die
/// Person sie selbst teilt oder ablegt.
struct LogBackup: Codable, Equatable {
    static let appMark = "setfolio"
    static let currentVersion = 1

    struct WorkoutItem: Codable, Equatable {
        var id: UUID
        var start: Date
        var end: Date
        var title: String
        var note: String
        var feeling: Int
        var routineID: UUID?
        var entries: [LoggedExercise]
    }

    struct RoutineEntry: Codable, Equatable {
        var id: UUID
        var name: String
        var folder: String
        var created: Date
        var items: [RoutineItem]
    }

    struct LiftItem: Codable, Equatable {
        var liftID: String
        var name: String
        var muscle: String
        var equipment: String
        var measure: String
        var created: Date
        /// Aus der Auswahl genommen (fehlt in älteren Sicherungen).
        var hidden: Bool?
    }

    struct MeasureItem: Codable, Equatable {
        var date: Date
        var value: Double
        var kind: String?
    }

    var app = LogBackup.appMark
    var version = LogBackup.currentVersion
    var created = Date()
    var workouts: [WorkoutItem] = []
    var routines: [RoutineEntry] = []
    var lifts: [LiftItem] = []
    var measures: [MeasureItem] = []

    var isEmpty: Bool { workouts.isEmpty && routines.isEmpty && lifts.isEmpty && measures.isEmpty }

    enum Failure: Error, Equatable { case unreadable, newer }

    /// Wie viele Einträge beim Einlesen neu dazugekommen sind.
    struct Result: Equatable {
        var workouts = 0
        var routines = 0
        var lifts = 0
        var measures = 0
        var total: Int { workouts + routines + lifts + measures }
    }

    // MARK: Schreiben

    static func make(from context: ModelContext, now: Date = Date()) throws -> LogBackup {
        var backup = LogBackup()
        backup.created = now
        backup.workouts = try context.fetch(FetchDescriptor<Workout>(sortBy: [SortDescriptor(\Workout.start)])).map {
            WorkoutItem(id: $0.id, start: $0.start, end: $0.end, title: $0.title, note: $0.note, feeling: $0.feeling,
                        routineID: $0.routineID, entries: $0.entries)
        }
        backup.routines = try context.fetch(FetchDescriptor<Routine>(sortBy: [SortDescriptor(\Routine.created)])).map {
            RoutineEntry(id: $0.id, name: $0.name, folder: $0.folder, created: $0.created, items: $0.items)
        }
        backup.lifts = try context.fetch(FetchDescriptor<CustomLift>(sortBy: [SortDescriptor(\CustomLift.created)])).map {
            LiftItem(liftID: $0.liftID, name: $0.name, muscle: $0.muscleRaw, equipment: $0.equipmentRaw,
                     measure: $0.measureRaw, created: $0.created, hidden: $0.hidden ? true : nil)
        }
        backup.measures = try context.fetch(FetchDescriptor<BodyMeasure>(sortBy: [SortDescriptor(\BodyMeasure.date)])).map {
            MeasureItem(date: $0.date, value: $0.weightKg, kind: $0.kind)
        }
        return backup
    }

    func data() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    /// Datei zum Teilen, `nil` ohne Einträge.
    static func writeFile(from context: ModelContext) throws -> URL? {
        let backup = try make(from: context)
        guard !backup.isEmpty else { return nil }
        let day = dayStamp(backup.created)
        let url = try ShareFolder.file("Setfolio-\(day).json")
        try backup.data().write(to: url, options: .atomic)
        return url
    }

    /// „2026-12-24“ nach der Uhr des iPhones, nicht nach der von Greenwich.
    static func dayStamp(_ date: Date, timeZone: TimeZone = .current) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        formatter.timeZone = timeZone
        return formatter.string(from: date)
    }

    // MARK: Einlesen

    static func read(_ data: Data) throws -> LogBackup {
        struct Head: Decodable { let app: String; let version: Int }
        guard let head = try? JSONDecoder().decode(Head.self, from: data), head.app == appMark else { throw Failure.unreadable }
        guard head.version <= currentVersion else { throw Failure.newer }
        guard let backup = try? JSONDecoder().decode(LogBackup.self, from: data) else { throw Failure.unreadable }
        return backup
    }

    /// Fügt nur hinzu, was fehlt. Vorhandenes bleibt, wie es ist, und nichts wird doppelt angelegt. Klappt das Speichern
    /// nicht, bleibt alles beim Alten.
    func restore(into context: ModelContext) throws -> Result {
        var result = Result()
        do {
            var workoutIDs = Set(try context.fetch(FetchDescriptor<Workout>()).map(\.id))
            for item in workouts where workoutIDs.insert(item.id).inserted {
                let workout = Workout(start: item.start, end: item.end, title: item.title, note: item.note,
                                      feeling: item.feeling, routineID: item.routineID, entries: item.entries)
                workout.id = item.id
                context.insert(workout)
                result.workouts += 1
            }
            var routineIDs = Set(try context.fetch(FetchDescriptor<Routine>()).map(\.id))
            for item in routines where routineIDs.insert(item.id).inserted {
                let routine = Routine(name: item.name, folder: item.folder, items: item.items)
                routine.id = item.id
                routine.created = item.created
                context.insert(routine)
                result.routines += 1
            }
            var liftIDs = Set(try context.fetch(FetchDescriptor<CustomLift>()).map(\.liftID))
            for item in lifts where liftIDs.insert(item.liftID).inserted {
                let lift = CustomLift(name: item.name, muscle: .fullBody, equipment: .bodyweight, measure: .weightReps)
                lift.liftID = item.liftID
                lift.muscleRaw = item.muscle
                lift.equipmentRaw = item.equipment
                lift.measureRaw = item.measure
                lift.created = item.created
                lift.hidden = item.hidden ?? false
                context.insert(lift)
                result.lifts += 1
            }
            var known = Set(try context.fetch(FetchDescriptor<BodyMeasure>()).map { Self.key($0.date, $0.kind) })
            for item in measures where known.insert(Self.key(item.date, item.kind)).inserted {
                let measure = BodyMeasure(date: item.date, weightKg: item.value)
                measure.kind = item.kind
                context.insert(measure)
                result.measures += 1
            }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        return result
    }

    private static func key(_ date: Date, _ kind: String?) -> String {
        "\((date.timeIntervalSinceReferenceDate * 1000).rounded())|\(kind ?? "weight")"
    }
}
