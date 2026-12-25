import Foundation
import UIKit
import PhotoCore

/// Bericht als PDF (mit Änderungsprotokoll und Prüfsumme, A4/A5) und als Tabelle (CSV, nur Zusatz).
enum ReportBuilder {
    struct Period: Hashable {
        let interval: DateInterval
        let title: String
    }

    static func month(containing date: Date, calendar: Calendar = .current) -> Period {
        let interval = calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, duration: 0)
        return Period(interval: interval, title: date.monthYear)
    }

    static func year(containing date: Date, calendar: Calendar = .current) -> Period {
        let interval = calendar.dateInterval(of: .year, for: date) ?? DateInterval(start: date, duration: 0)
        return Period(interval: interval, title: String(calendar.component(.year, from: date)))
    }

    /// Freier Zeitraum (ganze Tage, beide Tage eingeschlossen; Reihenfolge egal), z. B. für Steuerjahr oder Quartal.
    static func custom(from: Date, to: Date, calendar: Calendar = .current) -> Period {
        let a = calendar.startOfDay(for: min(from, to))
        let lastDay = calendar.startOfDay(for: max(from, to))
        let end = calendar.date(byAdding: .day, value: 1, to: lastDay) ?? lastDay
        let title = a.formatted(.dateTime.day().month(.twoDigits).year().locale(WegLanguage.locale)) + "–"
            + lastDay.formatted(.dateTime.day().month(.twoDigits).year().locale(WegLanguage.locale))
        return Period(interval: DateInterval(start: a, end: end), title: title)
    }

    /// Fahrten im Zeitraum für ein Fahrzeug, älteste zuerst (gelöschte bleiben als Zeile sichtbar).
    static func trips(_ all: [Trip], vehicleID: String, period: Period) -> [Trip] {
        all.filter { $0.vehicleID == vehicleID && period.interval.holds($0.start) }
            .sorted { $0.startTime < $1.startTime }
    }

    /// Lücken, die im Zeitraum enden: auch die zwischen der letzten Fahrt des Vormonats und der ersten dieses Monats.
    static func gaps(_ all: [Trip], vehicleID: String, period: Period) -> [OdometerGap] {
        let ids = Set(trips(all, vehicleID: vehicleID, period: period).map(\.id))
        return Rules.gaps(all, vehicleID: vehicleID).filter { ids.contains($0.beforeTripID) }
    }

    /// Zeilen des Änderungsprotokolls für ein Fahrzeug und einen Zeitraum: geändert am · Fahrt vom · was · Grund.
    /// Enthält auch Einträge, die früher zu Fahrzeug oder Zeitraum gehörten und durch eine Änderung herausfielen.
    static func changeRows(chain: SealedChain, vehicles: [Vehicle], vehicleID: String, period: Period) -> [[String]] {
        func name(_ id: String) -> String { vehicles.first { $0.id == id }?.name ?? "–" }
        func belongs(_ item: BookItem) -> Bool {
            if let trip = item.trip { return trip.vehicleID == vehicleID && period.interval.holds(trip.start) }
            guard let reading = item.reading else { return false }
            return reading.vehicleID == vehicleID && period.interval.holds(Date(timeIntervalSince1970: reading.time))
        }
        var found: [(number: Int, row: [String])] = []
        // Die App korrigiert immer den ursprünglichen Eintrag; deshalb reicht einmal gruppieren.
        let corrections = Dictionary(grouping: chain.entries.filter { $0.corrects != nil }, by: { $0.corrects ?? 0 })
        for (index, changed) in corrections where chain.entries.indices.contains(index) {
            let first = chain.entries[index]
            let versions: [BookItem] = ([first] + changed).compactMap { ChangeLog.item($0) }
            guard versions.contains(where: belongs), let current = versions.last else { continue }
            let subject: String
            if let trip = current.trip {
                subject = trip.start.dayYear + " " + trip.start.timeShort
            } else if let reading = current.reading {
                subject = T("odo.value") + " " + Date(timeIntervalSince1970: reading.time).dayYear
            } else {
                subject = "–"
            }
            for line in ChangeLog.lines(first: first, corrections: changed, vehicleName: name) {
                let row = [line.entry.date.dayYear + " " + line.entry.date.timeShort, subject,
                           ChangeLog.text(line.changes), line.entry.reason ?? ""]
                found.append((line.entry.index, row))
            }
        }
        return found.sorted { $0.number < $1.number }.map { $0.row }
    }

    static func purposeText(_ trip: Trip) -> String {
        if trip.deleted { return T("report.deleted") }
        guard let purpose = trip.purpose else { return T("report.open") }
        var text = T(purpose.titleKey)
        if Rules.classifiedLate(trip) { text += " · " + T("report.late") }
        return text
    }

    @MainActor
    static func pdf(store: LogbookStore, vehicle: Vehicle, period: Period) -> Data {
        let list = trips(store.trips, vehicleID: vehicle.id, period: period)
        let totals = Rules.totals(list, in: period.interval)
        let sum = totals.values.reduce(0, +)
        let conflicts = Rules.odoConflicts(store.trips, vehicleID: vehicle.id)
        let rows = list.map { trip -> [String] in
            var details: [String] = [purposeText(trip), trip.reason, trip.partner, trip.detour]
            if !trip.deleted {
                let missing = trip.purpose == nil ? [] : Rules.missing(trip)
                if !missing.isEmpty { details.append(T("trip.missing", missing.map { T($0.titleKey) }.joined(separator: ", "))) }
                if conflicts.contains(trip.id) { details.append(T("trip.conflict")) }
            }
            return [
                trip.start.dayYear + " " + trip.start.timeShort + "–" + trip.end.timeShort,
                [trip.from, trip.to].filter { !$0.isEmpty }.joined(separator: " → "),
                trip.odoStart?.odo ?? "–",
                trip.odoEnd?.odo ?? "–",
                trip.distance.km,
                details.filter { !$0.isEmpty }.joined(separator: " · ")
            ]
        }
        let range = Rules.odoRange(store.trips, readings: store.readings, vehicleID: vehicle.id, in: period.interval)
        let openTrips = list.filter(\.isOpen)
        let openKm = openTrips.reduce(0.0) { $0 + $1.distance }
        let vehicleText: String = [vehicle.name, vehicle.plate].filter { !$0.isEmpty }.joined(separator: " · ")
        let openText: String = openTrips.isEmpty ? "–" : openKm.km + " km (\(openTrips.count))"
        let firstStand: String = range.start.map { $0.odo + " km" } ?? "–"
        let lastStand: String = range.end.map { $0.odo + " km" } ?? "–"
        let facts: [(String, String)] = [
            (T("report.vehicle"), vehicleText),
            (T("report.period"), period.title),
            (T("report.odoFirst"), firstStand),
            (T("report.odoLast"), lastStand),
            (T("purpose.business"), totals[.business, default: 0].km + " km"),
            (T("purpose.commute"), totals[.commute, default: 0].km + " km"),
            (T("purpose.privat"), totals[.privat, default: 0].km + " km"),
            (T("report.total"), sum.km + " km"),
            (T("report.open"), openText)
        ]
        var blocks: [ReportBlock] = [
            .keyValues(facts),
            .spacer(8),
            .table(ReportTable(columns: [
                .init(T("report.col.date"), share: 1.3),
                .init(T("report.col.route"), share: 2.4),
                .init(T("report.col.odoStart"), share: 1, alignment: .right),
                .init(T("report.col.odoEnd"), share: 1, alignment: .right),
                .init(T("report.col.km"), share: 0.7, alignment: .right),
                .init(T("report.col.purpose"), share: 2.6)
            ], rows: rows))
        ]
        let gaps = Self.gaps(store.trips, vehicleID: vehicle.id, period: period)
        if !gaps.isEmpty {
            blocks.append(.heading(T("report.gaps")))
            blocks.append(.table(ReportTable(columns: [
                .init(T("report.col.odoStart"), alignment: .right), .init(T("report.col.odoEnd"), alignment: .right),
                .init(T("report.col.km"), alignment: .right)
            ], rows: gaps.map { [$0.fromKm.odo, $0.toKm.odo, $0.km.km] })))
        }
        blocks.append(.spacer(12))
        blocks.append(.heading(T("report.changes")))
        let changes = changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: vehicle.id, period: period)
        if changes.isEmpty {
            blocks.append(.paragraph(T("report.changes.none")))
        } else {
            blocks.append(.table(ReportTable(columns: [
                .init(T("report.col.changedAt"), share: 1.2), .init(T("report.col.trip"), share: 1.2),
                .init(T("report.col.what"), share: 3.4), .init(T("report.col.reason"), share: 1.4)
            ], rows: changes)))
        }
        if store.chainProblem == nil {
            blocks.append(.note(T("report.chain.ok", store.chain.entries.count, store.headHash)))
        } else {
            blocks.append(.paragraph(T("report.chain.broken")))
        }
        blocks.append(.note(T("report.disclaimer")))
        let report = ReportPDF(
            title: T("report.title", period.title),
            subtitle: T("report.subtitle"),
            blocks: blocks,
            footerNote: T("report.footer", appVersion, String(store.headHash.prefix(12))),
            pageLabel: { page, count in T("report.page", page, count) }
        )
        return report.data()
    }

    /// CSV (Semikolon), nur als Zusatz; maßgeblich ist das PDF (A5).
    static func csv(trips list: [Trip], timeZone: TimeZone = .current) -> String {
        let header = ["date", "start", "end", "from", "to", "odo_start", "odo_end", "km", "purpose", "reason", "partner", "detour", "note", "deleted"]
        func field(_ s: String) -> String {
            let clean = s.replacingOccurrences(of: "\"", with: "\"\"")
            let quoted = clean.contains(";") || clean.contains("\n") || clean.contains("\r") || clean.contains("\"")
            return quoted ? "\"\(clean)\"" : clean
        }
        // Ortszeit mit Abstand zu UTC: Eine Fahrt kurz nach Mitternacht behält ihren Tag.
        let iso = ISO8601DateFormatter()
        iso.timeZone = timeZone
        let lines = list.map { t -> String in
            let cols: [String] = [
                String(iso.string(from: t.start).prefix(10)), iso.string(from: t.start), iso.string(from: t.end), t.from, t.to,
                t.odoStart.map { String(format: "%.0f", $0) } ?? "", t.odoEnd.map { String(format: "%.0f", $0) } ?? "",
                String(format: "%.1f", t.distance), t.purpose?.rawValue ?? "", t.reason, t.partner, t.detour, t.note,
                t.deleted ? "1" : "0"
            ]
            return cols.map(field).joined(separator: ";")
        }
        return ([header.joined(separator: ";")] + lines).joined(separator: "\n")
    }

    /// CSV-Datei mit Kennzeichen für UTF-8 am Anfang, damit Excel Umlaute richtig zeigt.
    static func csvFile(trips list: [Trip]) -> Data { Data([0xEF, 0xBB, 0xBF]) + Data(csv(trips: list).utf8) }

    // MARK: Datensicherung

    /// Liest eine Sicherungsdatei. `nil`, wenn es keine Kilovia-Sicherung ist oder die Kette darin verändert wurde.
    static func readBackup(_ data: Data) -> BookBackup? {
        guard let backup = try? JSONDecoder().decode(BookBackup.self, from: data) else { return nil }
        guard backup.format == "kilovia-backup", backup.version == 1, !backup.vehicles.isEmpty else { return nil }
        return backup.chain.verify() == nil ? backup : nil
    }

    /// Das ganze Buch als JSON: alle Zeilen der Kette (mit Korrekturen und Prüfsummen), Fahrzeuge, Orte, Arbeitszeiten.
    /// Wird nur erzeugt, wenn der Nutzer „Sicherung exportieren“ tippt; wohin die Datei geht, wählt er im Teilen-Menü.
    @MainActor
    static func backup(store: LogbookStore, now: Date = WegClock.now) -> Data? {
        let content = BookBackup(created: now.timeIntervalSince1970, appVersion: appVersion, vehicles: store.vehicles,
                                 places: store.places, workHours: store.workHours, chain: store.chain)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(content)
    }

    /// Dateiname der Sicherung, z. B. „Kilovia-Sicherung-2026-12-14.json“.
    static func backupFileName(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        formatter.timeZone = .current
        return "\(T("backup.file"))-\(formatter.string(from: date)).json"
    }

    static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    private static var folder: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("kilovia", isDirectory: true)
    }

    /// Schreibt Daten in eine temporäre Datei zum Teilen.
    static func file(_ data: Data, name: String) -> URL? {
        let url = folder.appendingPathComponent(name)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch {
            return nil
        }
    }

    /// Entfernt alle zum Teilen erzeugten Dateien („Alle Daten löschen“).
    static func removeFiles() { try? FileManager.default.removeItem(at: folder) }
}

/// Inhalt der Datensicherung (Format 1). Die Kette ist genau so gespeichert wie im Buch auf dem Gerät,
/// damit ihre Prüfsummen auch in der Sicherung nachprüfbar bleiben.
struct BookBackup: Codable {
    var format = "kilovia-backup"
    var version = 1
    var created: Double
    var appVersion: String
    var vehicles: [Vehicle]
    var places: [Place]
    var workHours: WorkHours
    var chain: SealedChain
}
