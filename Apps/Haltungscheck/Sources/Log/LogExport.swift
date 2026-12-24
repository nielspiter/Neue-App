import Foundation

/// Tagebuch als Tabelle (CSV, Semikolon getrennt): eine Zeile je Satz. Auch ohne Abo (Messlatte A17).
enum LogExport {
    /// Letzte Spalte RPE (leer ohne Angabe). Gewichte stehen in der gewählten Einheit (Spaltenkopf „kg“ oder „lb“); lb mit bis zu zwei Nachkommastellen.
    static func csv(_ workouts: [Workout], custom: [CustomLift], unit: WeightUnit = WeightUnit.current,
                    timeZone: TimeZone = .current) -> String {
        let header: [String] = [T("export.date"), T("finish.title"), T("export.exercise"), T("set.col.set"), T("export.kind"),
                                unit.symbol, T("set.col.reps"), T("set.col.sec"), T("export.note"), T("rpe.short")]
        var lines: [String] = [header.joined(separator: ";")]
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate, .withTime, .withColonSeparatorInTime]
        // Ohne diese Angabe schreibt der Formatierer die Uhrzeit von Greenwich, abends also oft den falschen Tag.
        formatter.timeZone = timeZone
        for workout in workouts.sorted(by: { $0.start < $1.start }) {
            for entry in workout.entries {
                let lift = LiftLibrary.lift(entry.liftID, custom: custom)
                for (index, set) in entry.sets.enumerated() where set.done {
                    let amount: String = set.reps.map { "\($0)" } ?? ""
                    let isTime = lift.measure == .time
                    let weight: String = set.kg.map { LogMath.kg(unit.value($0)) } ?? ""
                    let effort: String = set.rpe.map(RPE.number) ?? ""
                    let row: [String] = [formatter.string(from: workout.start), workout.title, lift.name, "\(index + 1)", set.kind.title,
                                         weight, isTime ? "" : amount, isTime ? amount : "", entry.note, effort]
                    lines.append(row.map(escape).joined(separator: ";"))
                }
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    static func writeCSV(_ workouts: [Workout], custom: [CustomLift]) -> URL? {
        guard !workouts.isEmpty else { return nil }
        do {
            let url = try ShareFolder.file(T("export.log.file") + ".csv")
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
