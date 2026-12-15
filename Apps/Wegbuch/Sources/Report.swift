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
        all.filter { $0.vehicleID == vehicleID && period.interval.contains($0.start) }
            .sorted { $0.startTime < $1.startTime }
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
        let rows = list.map { trip -> [String] in
            [
                trip.start.formatted(.dateTime.day().month(.twoDigits).year().locale(WegLanguage.locale)),
                [trip.from, trip.to].filter { !$0.isEmpty }.joined(separator: " → "),
                trip.odoStart?.odo ?? "–",
                trip.odoEnd?.odo ?? "–",
                trip.distance.km,
                [purposeText(trip), trip.reason, trip.partner, trip.detour].filter { !$0.isEmpty }.joined(separator: " · ")
            ]
        }
        var blocks: [ReportBlock] = [
            .keyValues([
                (T("report.vehicle"), [vehicle.name, vehicle.plate].filter { !$0.isEmpty }.joined(separator: " · ")),
                (T("report.period"), period.title),
                (T("purpose.business"), totals[.business, default: 0].km + " km"),
                (T("purpose.commute"), totals[.commute, default: 0].km + " km"),
                (T("purpose.privat"), totals[.privat, default: 0].km + " km"),
                (T("report.total"), sum.km + " km")
            ]),
            .spacer(8),
            .table(ReportTable(columns: [
                .init(T("report.col.date"), share: 1.1),
                .init(T("report.col.route"), share: 2.4),
                .init(T("report.col.odoStart"), share: 1, alignment: .right),
                .init(T("report.col.odoEnd"), share: 1, alignment: .right),
                .init(T("report.col.km"), share: 0.7, alignment: .right),
                .init(T("report.col.purpose"), share: 2.6)
            ], rows: rows))
        ]
        let gaps = Rules.gaps(list, vehicleID: vehicle.id)
        if !gaps.isEmpty {
            blocks.append(.heading(T("report.gaps")))
            blocks.append(.table(ReportTable(columns: [
                .init(T("report.col.odoStart"), alignment: .right), .init(T("report.col.odoEnd"), alignment: .right),
                .init(T("report.col.km"), alignment: .right)
            ], rows: gaps.map { [$0.fromKm.odo, $0.toKm.odo, $0.km.km] })))
        }
        blocks.append(.spacer(12))
        blocks += ReportPDF.changeLog(for: store.chain)
        blocks.append(.note(T("report.disclaimer")))
        let report = ReportPDF(
            title: T("report.title", period.title),
            subtitle: T("report.subtitle"),
            blocks: blocks,
            footerNote: T("report.footer", appVersion, String(store.headHash.prefix(12)))
        )
        return report.data()
    }

    /// CSV (Semikolon), nur als Zusatz; maßgeblich ist das PDF (A5).
    static func csv(trips list: [Trip]) -> String {
        let header = ["date", "start", "end", "from", "to", "odo_start", "odo_end", "km", "purpose", "reason", "partner", "detour", "note", "deleted"]
        func field(_ s: String) -> String {
            let clean = s.replacingOccurrences(of: "\"", with: "\"\"")
            return clean.contains(";") || clean.contains("\n") || clean.contains("\"") ? "\"\(clean)\"" : clean
        }
        let iso = ISO8601DateFormatter()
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

    // MARK: Datensicherung

    /// Das ganze Buch als JSON: alle Zeilen der Kette (mit Korrekturen und Prüfsummen), Fahrzeuge, Orte, Arbeitszeiten.
    /// Wird nur erzeugt, wenn der Nutzer „Sicherung exportieren“ tippt; wohin die Datei geht, wählt er im Teilen-Menü.
    @MainActor
    static func backup(store: LogbookStore, now: Date = .now) -> Data? {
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

    /// Schreibt Daten in eine temporäre Datei zum Teilen.
    static func file(_ data: Data, name: String) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do { try data.write(to: url, options: .atomic); return url } catch { return nil }
    }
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
