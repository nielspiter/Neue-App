import Foundation
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// Sicherung als eine Datei: alle Check-ins mit Fotos und Werten, Maße und Training. Zum Wiedereinlesen auf einem neuen iPhone.
/// Die Datei entsteht nur auf Wunsch, und der Nutzer entscheidet, wo sie liegt.
struct BackupArchive: Codable, Equatable {
    static let kind = "formwerk-backup"
    static let version = 1
    static let fileName = "Formwerk-Sicherung"

    struct Entry: Codable, Equatable {
        var id: UUID
        var date: Date
        var photo: Data?
        var extras: [Data]
        var outline: Data?
        var outlineChecked: Bool
        var bfLow: Double
        var bfHigh: Double
        var formIndex: Double
        var weightKg: Double
        var analysis: Data?
        var nudge: Data?
    }

    struct Measure: Codable, Equatable {
        var date: Date
        var weightKg: Double
        var waistCm: Double
    }

    struct Session: Codable, Equatable {
        var date: Date
        var focus: String
    }

    var kind: String = BackupArchive.kind
    var version: Int = BackupArchive.version
    var checkIns: [Entry] = []
    var measures: [Measure] = []
    var workouts: [Session] = []
}

enum BackupError: Error, Equatable {
    /// Keine Formwerk-Sicherung oder beschädigt.
    case unreadable
    /// Aus einer neueren Fassung der App.
    case newer
    /// Ein Foto ließ sich nicht lesen: lieber keine Sicherung als eine unvollständige.
    case photoMissing
}

/// Was beim Einlesen passiert ist.
struct RestoreResult: Equatable {
    var added = 0
    var alreadyThere = 0
    /// Fotos aus der Zeit vor dem 18. Geburtstag kommen nicht in den Verlauf.
    var tooEarly = 0
}

@MainActor
enum Backup {
    static func archive(in context: ModelContext, folder: URL = PhotoVault.folder) throws -> BackupArchive {
        var result = BackupArchive()
        let checkIns = try context.fetch(FetchDescriptor<CheckIn>(sortBy: [SortDescriptor(\CheckIn.date)]))
        for checkIn in checkIns {
            var photo = checkIn.photo
            if !checkIn.photoFile.isEmpty {
                guard let data = PhotoVault.load(checkIn.photoFile, in: folder) else { throw BackupError.photoMissing }
                photo = data
            }
            var extras: [Data] = []
            for name in checkIn.extraFileNames {
                guard let data = PhotoVault.load(name, in: folder) else { throw BackupError.photoMissing }
                extras.append(data)
            }
            if extras.isEmpty, let old = checkIn.extraPhotos {
                guard let stored = try? JSONDecoder().decode([Data].self, from: old) else { throw BackupError.photoMissing }
                extras = stored
            }
            result.checkIns.append(BackupArchive.Entry(
                id: checkIn.id, date: checkIn.date, photo: photo, extras: extras, outline: checkIn.outlineData,
                outlineChecked: checkIn.outlineChecked, bfLow: checkIn.bfLow, bfHigh: checkIn.bfHigh, formIndex: checkIn.formIndex,
                weightKg: checkIn.weightKg, analysis: checkIn.analysisData, nudge: checkIn.nudgeData))
        }
        for measure in try context.fetch(FetchDescriptor<BodyMeasure>()) {
            result.measures.append(BackupArchive.Measure(date: measure.date, weightKg: measure.weightKg, waistCm: measure.waistCm))
        }
        for workout in try context.fetch(FetchDescriptor<Workout>()) {
            result.workouts.append(BackupArchive.Session(date: workout.date, focus: workout.focus))
        }
        return result
    }

    /// Schreibt die Datei in einem Stück in den Zwischenordner; beim nächsten Start wird sie dort gelöscht.
    static func write(_ archive: BackupArchive, to directory: URL = FileManager.default.temporaryDirectory) throws -> URL {
        let url = directory.appendingPathComponent(BackupArchive.fileName + ".json")
        try JSONEncoder().encode(archive).write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }

    static func read(_ data: Data) throws -> BackupArchive {
        guard let archive = try? JSONDecoder().decode(BackupArchive.self, from: data), archive.kind == BackupArchive.kind else {
            throw BackupError.unreadable
        }
        guard archive.version <= BackupArchive.version else { throw BackupError.newer }
        return archive
    }

    /// Nur hinzufügen: Was schon da ist, bleibt unverändert, nichts wird gelöscht. Scheitert etwas, bleibt nichts Halbes liegen.
    static func restore(_ archive: BackupArchive, in context: ModelContext, plan: BodyPlan?,
                        folder: URL = PhotoVault.folder) throws -> RestoreResult {
        var result = RestoreResult()
        var names: [String] = []
        do {
            var knownIDs = try Set(context.fetch(FetchDescriptor<CheckIn>()).map(\.id))
            for entry in archive.checkIns {
                if knownIDs.contains(entry.id) {
                    result.alreadyThere += 1
                    continue
                }
                if plan?.mayBeMinor(on: entry.date) == true {
                    result.tooEarly += 1
                    continue
                }
                var photoFile = ""
                if let photo = entry.photo {
                    photoFile = try PhotoVault.save(photo, in: folder)
                    names.append(photoFile)
                }
                var extraFiles: [String] = []
                for extra in entry.extras {
                    let name = try PhotoVault.save(extra, in: folder)
                    names.append(name)
                    extraFiles.append(name)
                }
                let checkIn = CheckIn(date: entry.date, photoFile: photoFile, extraFiles: extraFiles, analysis: nil, weightKg: entry.weightKg)
                checkIn.id = entry.id
                checkIn.outlineData = entry.outline
                checkIn.outlineChecked = entry.outlineChecked
                checkIn.bfLow = entry.bfLow
                checkIn.bfHigh = entry.bfHigh
                checkIn.formIndex = entry.formIndex
                checkIn.analysisData = entry.analysis
                checkIn.nudgeData = entry.nudge
                context.insert(checkIn)
                knownIDs.insert(entry.id)
                result.added += 1
            }
            let measures = try context.fetch(FetchDescriptor<BodyMeasure>())
            var knownMeasures = measures.map { BackupArchive.Measure(date: $0.date, weightKg: $0.weightKg, waistCm: $0.waistCm) }
            for item in archive.measures where !knownMeasures.contains(item) {
                let measure = BodyMeasure(date: item.date, weightKg: item.weightKg, waistCm: item.waistCm)
                context.insert(measure)
                knownMeasures.append(item)
            }
            let workouts = try context.fetch(FetchDescriptor<Workout>())
            var knownSessions = workouts.map { BackupArchive.Session(date: $0.date, focus: $0.focus) }
            for item in archive.workouts where !knownSessions.contains(item) {
                let workout = Workout(date: item.date)
                workout.focus = item.focus
                context.insert(workout)
                knownSessions.append(item)
            }
            try context.save()
        } catch {
            context.rollback()
            PhotoVault.remove(names, in: folder)
            throw error
        }
        PhotoCache.shared.clear()
        OutlineCache.shared.clear()
        return result
    }
}

/// Abschnitt unter „Mehr“: Sicherung erstellen, weitergeben und wieder einlesen. Immer gratis.
struct BackupSection: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    /// Keine Fotos und keine Maße. Auch wer nur Training abhakt, kann sichern.
    let isEmpty: Bool
    @Query private var workouts: [Workout]

    @State private var file: URL?
    @State private var picking = false
    @State private var message: String?

    var body: some View {
        Section {
            if let file {
                ShareLink(item: file) { Text(T("backup.share")).frame(minHeight: 44) }
            } else {
                Button(T("backup.make")) { make() }.frame(minHeight: 44).disabled(isEmpty && workouts.isEmpty)
            }
            // Am Knopf und nicht am Abschnitt: Sonst hinge die Auswahl an jeder Zeile.
            Button(T("backup.restore")) { picking = true }.frame(minHeight: 44)
                .fileImporter(isPresented: $picking, allowedContentTypes: [.json]) { picked in
                    restore(picked)
                }
            if let message {
                Text(message).font(.footnote).foregroundStyle(Ink.text)
            }
        } footer: {
            Text(T("backup.footer"))
        }
    }

    private func make() {
        message = nil
        do {
            file = try Backup.write(Backup.archive(in: context))
        } catch {
            message = T("backup.failed")
        }
    }

    private func restore(_ picked: Result<URL, Error>) {
        // Abbrechen kommt hier nicht an. Ein Fehler schon, etwa wenn die Datei nicht aus iCloud geladen werden konnte.
        guard case .success(let url) = picked else {
            message = T("backup.restoreFailed")
            return
        }
        message = nil
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url, options: .mappedIfSafe)
            let result = try Backup.restore(Backup.read(data), in: context, plan: planStore.plan)
            var lines: [String] = [T("backup.done", result.added, result.alreadyThere)]
            if result.tooEarly > 0 { lines.append(T("backup.tooEarly", result.tooEarly)) }
            message = lines.joined(separator: "\n")
            file = nil
        } catch BackupError.unreadable {
            message = T("backup.unreadable")
        } catch BackupError.newer {
            message = T("backup.newer")
        } catch {
            message = T("backup.restoreFailed")
        }
    }
}
