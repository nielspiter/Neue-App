import Foundation

/// Tagebuch als Tabelle (CSV, Semikolon getrennt): eine Zeile je Satz. Auch ohne Abo (Messlatte A17).
enum LogExport {
    /// Letzte Spalte RPE (leer ohne Angabe). Gewichte stehen in der gewählten Einheit (Spaltenkopf „kg“ oder „lb“); lb mit bis zu zwei Nachkommastellen.
    static func csv(_ workouts: [Workout], custom: [CustomLift], unit: WeightUnit = WeightUnit.current) -> String {
        var lines = [[T("export.date"), T("finish.title"), T("export.exercise"), T("set.col.set"), T("export.kind"),
                      unit.symbol, T("set.col.reps"), T("export.note"), T("rpe.short")].joined(separator: ";")]
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate, .withTime, .withColonSeparatorInTime]
        for workout in workouts.sorted(by: { $0.start < $1.start }) {
            for entry in workout.entries {
                let lift = LiftLibrary.lift(entry.liftID, custom: custom)
                for (index, set) in entry.sets.enumerated() where set.done {
                    lines.append([formatter.string(from: workout.start), workout.title, lift.name, "\(index + 1)", set.kind.title,
                                  set.kg.map { LogMath.kg(unit.value($0)) } ?? "", set.reps.map { "\($0)" } ?? "", entry.note,
                                  set.rpe.map(RPE.number) ?? ""]
                        .map(escape).joined(separator: ";"))
                }
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    static func writeCSV(_ workouts: [Workout], custom: [CustomLift]) -> URL? {
        guard !workouts.isEmpty else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(T("export.log.file") + ".csv")
        do {
            try csv(workouts, custom: custom).data(using: .utf8)?.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    private static func escape(_ value: String) -> String {
        guard value.contains(";") || value.contains("\"") || value.contains("\n") else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
