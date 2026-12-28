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
        all.filter { $0.vehicleID == vehicleID && period.interval.holds($0.localStart) }
            .sorted { $0.startTime < $1.startTime }
    }

    /// Lücken, die im Zeitraum enden: auch die zwischen der letzten Fahrt des Vormonats und der ersten dieses Monats.
    static func gaps(_ all: [Trip], readings: [OdometerReading] = [], vehicleID: String, period: Period) -> [OdometerGap] {
        Rules.gaps(all, readings: readings, vehicleID: vehicleID, in: period.interval)
    }

    /// Zeilen des Änderungsprotokolls für ein Fahrzeug und einen Zeitraum: geändert am · Fahrt vom · was · Grund.
    /// Änderungen an Name und Kennzeichen und eingelesene Sicherungen stehen in jedem Bericht, weil sie jeden betreffen.
    /// Enthält auch Einträge, die früher zu Fahrzeug oder Zeitraum gehörten und durch eine Änderung herausfielen.
    static func changeRows(chain: SealedChain, vehicles: [Vehicle], vehicleID: String, period: Period,
                           trips: [Trip] = []) -> [[String]] {
        func name(_ id: String) -> String { vehicles.first { $0.id == id }?.name ?? "–" }
        func end(_ check: DifferenceCheck) -> Date {
            Rules.localTime(OdometerReading(vehicleID: check.vehicleID, time: check.toTime, value: check.toKm), trips: trips)
        }
        func subjectOf(_ check: DifferenceCheck) -> String { T("report.difference") + " " + end(check).dayYear }
        func belongs(_ item: BookItem) -> Bool {
            if let trip = item.trip { return trip.vehicleID == vehicleID && period.interval.holds(trip.localStart) }
            if let vehicle = item.vehicle { return vehicle.id == vehicleID }
            if let check = item.check { return check.vehicleID == vehicleID && period.interval.holds(end(check)) }
            guard let reading = item.reading else { return false }
            return reading.vehicleID == vehicleID && period.interval.holds(Rules.localTime(reading, trips: trips))
        }
        var found: [(number: Int, row: [String])] = []
        for entry in chain.entries where entry.corrects == nil {
            let item: BookItem? = ChangeLog.item(entry)
            // Eine Bestätigung ändert nichts am Monat; sie steht hier als eigene Zeile mit ihrem Zeitpunkt.
            if let item, let check = item.check, belongs(item) {
                found.append((entry.index, [entry.date.dayYear + " " + entry.date.timeShort, subjectOf(check),
                                            T("change.check", differenceValue([check.differenceKm])), T("difference.state.checked")]))
            }
            guard let event = item?.event else { continue }
            found.append((entry.index, [entry.date.dayYear + " " + entry.date.timeShort, T("change.book"), ChangeLog.text(event),
                                        T("backup.title")]))
        }
        // Die App korrigiert immer den ursprünglichen Eintrag; deshalb reicht einmal gruppieren.
        let corrections = Dictionary(grouping: chain.entries.filter { $0.corrects != nil }, by: { $0.corrects ?? 0 })
        for (index, changed) in corrections where chain.entries.indices.contains(index) {
            let first = chain.entries[index]
            let versions: [BookItem] = ([first] + changed).compactMap { ChangeLog.item($0) }
            guard versions.contains(where: belongs), let current = versions.last else { continue }
            let subject: String
            if let trip = current.trip {
                subject = trip.localStart.dayYear + " " + trip.localStart.timeShort
            } else if let reading = current.reading {
                subject = T("odo.value") + " " + Rules.localTime(reading, trips: trips).dayYear
            } else if let vehicle = current.vehicle {
                subject = T("report.vehicle") + " " + vehicle.name
            } else if let check = current.check {
                subject = subjectOf(check)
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

    /// Alles, was an einer Fahrt nicht stimmt oder nicht abgelesen ist. Steht gleich in PDF und Tabelle.
    static func remarks(_ trip: Trip, facts: ReportFacts) -> [String] {
        guard !trip.deleted else { return [] }
        var result: [String] = []
        let missing: [MissingField] = trip.purpose == nil ? [] : Rules.missing(trip)
        if !missing.isEmpty { result.append(T("trip.missing", missing.map { T($0.titleKey) }.joined(separator: ", "))) }
        if facts.conflicts.contains(trip.id) { result.append(T("trip.conflict")) }
        if facts.overlaps.contains(trip.id) { result.append(T("trip.overlap")) }
        if let doubt = facts.doubts[trip.id] { result.append(deviationText(doubt)) }
        if [trip.odoStart, trip.odoEnd].contains(where: { $0.map { facts.estimated.contains($0) } ?? false }) {
            result.append(T("trip.estimated"))
        }
        if let km = trip.bridgedKm { result.append(T("trip.bridged", km.kmShort)) }
        if let km = trip.unseenKm { result.append(T("trip.unseen.short", km.kmShort)) }
        if let km = trip.skippedKm { result.append(T("trip.skipped", km.kmShort)) }
        return result
    }

    /// „Tacho weicht von der gemessenen Strecke ab (gemessen 100 km, Tacho 90 km)“.
    /// Ist es kein Prüfpunkt, stehen nur beide Zahlen da; ist es bestätigt, das Datum dazu.
    static func deviationText(_ doubt: TripDoubt) -> String {
        let km: String = T("trip.deviation.km", doubt.measured.kmShort, doubt.odo.kmShort)
        guard doubt.isPoint else { return km }
        let text: String = T("trip.deviation") + " (" + km + ")"
        return doubt.checkedTime.map { text + ". " + T("trip.checked", Date(timeIntervalSince1970: $0).dayYear) } ?? text
    }

    /// „2 Fahrten: Tacho stimmt, Messung ungenau, zusammen +12 km“; `nil` ohne solche Fahrt.
    static func checkedTripsText(_ count: Int, _ km: [Double]) -> String? {
        count == 0 ? nil : TN("trip.checked.count", count) + ", " + T("difference.checked.sum", differenceValue(km))
    }

    static func checkedTripsText(_ facts: ReportFacts) -> String? {
        let list: [TripDoubt] = facts.checkedTrips
        return checkedTripsText(list.count, Rules.plusMinus(list.map(\.km)))
    }

    /// Was an einer Lücke steht: nichts im Buch, oder nur ein Teil davon in Fahrten ohne Tachostand.
    static func gapText(_ gap: OdometerGap) -> String {
        let text: String = !gap.tripIDs.isEmpty ? T("gap.partly", gap.total.kmShort, gap.inTrips.kmShort) : T("csv.gap.remark")
        return gap.mayBeMeasuring ? text + ". " + T("gap.maybe") : text
    }

    /// Unterschied zwischen Tacho und Fahrten in Worten, für App, PDF und Tabelle.
    static func differenceText(_ span: StandSpan) -> String {
        if span.isDoubled { return T("difference.doubled", span.gap.inTrips.kmShort) }
        return T("difference.text", span.gap.fromKm.odo, span.gap.toKm.odo, span.gap.total.kmShort, span.gap.inTrips.kmShort)
    }

    /// Dasselbe mit der Bestätigung und ihrem Datum, wenn es eine gibt.
    static func differenceNote(_ span: StandSpan) -> String {
        guard let time = span.checkedTime else { return differenceText(span) }
        return differenceText(span) + " " + T("difference.checked", Date(timeIntervalSince1970: time).dayYear)
    }

    /// „3 Messabweichungen geprüft, zusammen +12 km“; `nil`, wenn keine bestätigt ist.
    static func checkedText(_ count: Int, _ km: [Double]) -> String? {
        count == 0 ? nil : TN("difference.checked.count", count) + ", " + T("difference.checked.sum", differenceValue(km))
    }

    /// Kilometer mit Vorzeichen.
    static func signed(_ km: Double) -> String { (km < 0 ? "−" : "+") + abs(km).km }

    /// „+20 km“, oder „+5 km / −5 km“, wenn es sich in der Summe aufhebt.
    static func differenceValue(_ km: [Double]) -> String {
        km.map { T("report.km", ($0 < 0 ? "−" : "+") + abs($0).kmShort).keptTogether }.joined(separator: " / ")
    }

    /// Beginn und Ende, wie die Uhr vor Ort sie gezeigt hat; das Enddatum nur, wenn es ein anderer Tag ist.
    static func timeText(_ trip: Trip, calendar: Calendar = .current) -> String {
        let start: Date = trip.localStart
        let end: Date = trip.localEnd
        let head: String = start.dayYear + " " + start.timeShort + "–"
        return calendar.isDate(start, inSameDayAs: end) ? head + end.timeShort : head + end.dayYear + " " + end.timeShort
    }

    /// Zeitzonen der Fahrten eines Berichts, z. B. „Europe/Berlin“.
    static func zones(_ list: [Trip]) -> [String] {
        let names: [String] = list.map { $0.zone.identifier }
        return names.isEmpty ? [TimeZone.current.identifier] : Set(names).sorted()
    }

    /// Kopf des Berichts: Fahrzeug, Zeitraum, Stände und Kilometer, mit denselben Zahlen wie in der App.
    static func summary(_ facts: ReportFacts, vehicle: Vehicle, period: Period, range: (start: Double?, end: Double?)) -> [(String, String)] {
        let sum: RoadSum = facts.sum
        let check: TaxCheck = facts.check
        func counted(_ km: Double, _ count: Int) -> String { count == 0 ? "–" : km.km + " km (\(count))" }
        let plate: String = vehicle.plate.trimmed.isEmpty ? T("report.plate.missing") : vehicle.plate.trimmed
        func stand(_ value: Double?) -> String {
            guard let value else { return "–" }
            return facts.estimated.contains(value) ? T("odo.calculated", value.odo + " km") : value.odo + " km"
        }
        var result: [(String, String)] = [
            (T("report.vehicle"), [vehicle.name, plate].filter { !$0.isEmpty }.joined(separator: " · ")),
            (T("report.period"), period.title),
            (T("report.zone"), zones(facts.trips).joined(separator: ", ")),
            (T("report.odoFirst"), stand(range.start)),
            (T("report.odoLast"), stand(range.end)),
            (T("purpose.business"), sum.booked[.business, default: 0].km + " km"),
            (T("purpose.commute"), sum.booked[.commute, default: 0].km + " km"),
            (T("purpose.privat"), sum.booked[.privat, default: 0].km + " km"),
            (T("report.total"), sum.inBook.km + " km"),
            (T("report.incomplete"), counted(check.incompleteKm, check.incomplete)),
            (T("report.open"), counted(check.unsortedKm, check.unsorted)),
            (T("report.missingKm"), counted(check.gapKm, check.gaps))
        ]
        if abs(sum.difference) >= 0.05 { result.append((T("report.difference"), signed(sum.difference) + " km")) }
        // Nur zur Auskunft: Die geprüften stecken im Unterschied schon drin.
        if let text = checkedText(facts.checked, facts.checkedKm) { result.append((T("difference.checked.part"), text)) }
        if let text = checkedTripsText(facts) { result.append((T("trip.checked.part"), text)) }
        if check.driftKm != 0 { result.append((T("report.needs.drift"), differenceValue([check.driftKm]))) }
        result.append((T("report.drivenAll"), sum.driven.km + " km"))
        // Reicht die Strecke zwischen zwei Ständen über die Grenze des Zeitraums, passen Stände und Summe nur hiermit zusammen.
        if facts.earlierKm > 0 { result.append((T("report.earlierKm"), facts.earlierKm.km + " km")) }
        if facts.looseKm > 0 { result.append((T("report.looseKm"), facts.looseKm.km + " km")) }
        return result
    }

    @MainActor
    static func pdf(store: LogbookStore, vehicle: Vehicle, period: Period) -> Data {
        let facts = ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval, checks: store.checks)
        // Gerechnete Stände sind schon in der Spalte zu erkennen, nicht nur am Vermerk.
        func stand(_ value: Double?) -> String { value.map { (facts.estimated.contains($0) ? "≈ " : "") + $0.odo } ?? "–" }
        let severalZones: Bool = zones(facts.trips).count > 1
        let rows = facts.trips.map { trip -> [String] in
            let details: [String] = [purposeText(trip), trip.reason, trip.partner, trip.detour] + remarks(trip, facts: facts)
            return [
                timeText(trip) + (severalZones ? " (" + trip.zone.identifier + ")" : ""),
                [trip.from, trip.to].filter { !$0.isEmpty }.joined(separator: " → "),
                stand(trip.odoStart),
                stand(trip.odoEnd),
                trip.distance.km,
                details.filter { !$0.isEmpty }.joined(separator: " · ")
            ]
        }
        let range = Rules.odoRange(store.trips, readings: store.readings, vehicleID: vehicle.id, in: period.interval)
        var blocks: [ReportBlock] = [
            .keyValues(summary(facts, vehicle: vehicle, period: period, range: range)),
        ]
        // Ehrlich gesagt statt geglättet: Bei einem Widerspruch steht nicht fest, welcher Stand stimmt.
        if facts.check.conflicts > 0 { blocks.append(.paragraph(T("report.conflicts.sum"))) }
        blocks += [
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
        // Nur wenn es einen Unterschied macht: nach welcher Uhr Fahrten und Stände zu Tag und Monat gehören.
        if zones(facts.trips) != [TimeZone.current.identifier] { blocks.append(.note(T("report.zone.rule"))) }
        if !facts.gaps.isEmpty {
            blocks.append(.heading(T("report.gaps")))
            blocks.append(.table(ReportTable(columns: [
                .init(T("report.col.odoStart"), alignment: .right), .init(T("report.col.odoEnd"), alignment: .right),
                .init(T("report.col.km"), alignment: .right), .init(T("csv.remark"), share: 3)
            ], rows: facts.gaps.map { [stand($0.fromKm), stand($0.toKm), $0.km.km, gapText($0)] })))
        }
        let differences: [StandSpan] = facts.differences.filter { abs($0.difference) >= 0.05 }
        if !differences.isEmpty {
            blocks.append(.heading(T("report.difference")))
            blocks.append(.table(ReportTable(columns: [
                .init(T("report.col.date")), .init(T("csv.remark"), share: 4), .init(T("report.col.km"), alignment: .right)
            ], rows: differences.map {
                [$0.gap.localEnd.dayYear, differenceNote($0), signed($0.difference)]
            })))
        }
        if !facts.readingConflicts.isEmpty {
            blocks.append(.heading(T("report.conflicts")))
            for reading in facts.readingConflicts {
                blocks.append(.paragraph(T("report.conflict.reading", reading.value.odo, Rules.localTime(reading, trips: store.trips).dayYear)))
            }
        }
        blocks.append(.spacer(12))
        blocks.append(.heading(T("report.changes")))
        let changes = changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: vehicle.id, period: period,
                                 trips: store.trips)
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
        blocks.append(.note(T("rules.report", RuleSource.checked)))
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

    /// Schreibweise der Tabelle: Excel erwartet Trennzeichen, Komma und Datum so, wie sie in der jeweiligen Sprache üblich sind.
    struct TableStyle: Equatable {
        let separator: String
        let decimal: String
        /// Datumsmuster, unabhängig von den Einstellungen des iPhones.
        let date: String

        static func style(for language: String) -> TableStyle {
            switch String(language.prefix(2)) {
            case "de", "pl": return TableStyle(separator: ";", decimal: ",", date: "dd.MM.yyyy")
            case "fr", "es", "it", "pt": return TableStyle(separator: ";", decimal: ",", date: "dd/MM/yyyy")
            case "nl": return TableStyle(separator: ";", decimal: ",", date: "dd-MM-yyyy")
            default: return TableStyle(separator: ",", decimal: ".", date: "yyyy-MM-dd")
            }
        }

        /// Sprache, in der die App gerade ihre Texte zeigt (nicht nur die des iPhones).
        static var current: TableStyle {
            let shown: String = WegLanguage.current.isEmpty ? (Bundle.main.preferredLocalizations.first ?? "en") : WegLanguage.current
            return style(for: shown)
        }

        func number(_ value: Double) -> String { String(format: "%.1f", value).replacingOccurrences(of: ".", with: decimal) }
    }

    /// Kopfzeile der Tabelle (Textschlüssel).
    static let tableColumns: [String] = ["report.col.date", "field.start", "csv.endDate", "field.end", "report.zone", "report.vehicle",
                                         "field.from", "field.to", "report.col.odoStart", "report.col.odoEnd", "report.col.km",
                                         "field.purpose", "field.reason", "field.partner", "field.detour", "field.note", "csv.remark"]

    /// Tabelle (CSV) mit Fahrten und Lücken in Fahrtenfolge, nur als Zusatz; maßgeblich ist das PDF (A5).
    static func csv(facts: ReportFacts, vehicle: Vehicle, style: TableStyle = .current, timeZone: TimeZone = .current) -> String {
        func field(_ s: String) -> String {
            let clean = s.replacingOccurrences(of: "\"", with: "\"\"")
            let special = CharacterSet(charactersIn: ";,\n\r\t\"")
            return clean.rangeOfCharacter(from: special) == nil ? clean : "\"\(clean)\""
        }
        func formatter(_ pattern: String) -> DateFormatter {
            let result = DateFormatter()
            result.locale = Locale(identifier: "en_US_POSIX")
            result.timeZone = timeZone
            result.dateFormat = pattern
            return result
        }
        let day = formatter(style.date)
        let clock = formatter("HH:mm")
        let car: String = [vehicle.name, vehicle.plate].map(\.trimmed).filter { !$0.isEmpty }.joined(separator: " · ")
        func stand(_ value: Double?) -> String { value.map { String(format: "%.0f", $0) } ?? "" }
        // Zahlen stehen ohne Anführungszeichen, damit Excel sie als Zahlen liest.
        func line(_ cells: [(text: String, isNumber: Bool)]) -> String {
            cells.map { $0.isNumber ? $0.text : field($0.text) }.joined(separator: style.separator)
        }
        let lines: [String] = Rules.placed(facts.trips, gaps: facts.gaps).map { step in
            switch step {
            case .trip(let t):
                // Ortszeit der Fahrt: Eine Fahrt kurz nach Mitternacht behält ihren Tag.
                let start: Date = t.localStart(in: timeZone)
                let end: Date = t.localEnd(in: timeZone)
                let zone: String = t.timeZone ?? timeZone.identifier
                let notes: [String] = (t.deleted ? [T("report.deleted")] : [])
                    + (!t.deleted && Rules.classifiedLate(t) ? [T("report.late")] : []) + remarks(t, facts: facts)
                // Gelöschte Fahrten ohne Kilometer, damit eine Summe über die Spalte stimmt.
                return line([(day.string(from: start), false), (clock.string(from: start), false), (day.string(from: end), false),
                             (clock.string(from: end), false), (zone, false), (car, false), (t.from, false), (t.to, false),
                             (stand(t.odoStart), true), (stand(t.odoEnd), true), (t.deleted ? "" : style.number(t.distance), true),
                             (T(t.purpose?.titleKey ?? "report.open"), false), (t.reason, false), (t.partner, false),
                             (t.detour, false), (t.note, false), (notes.joined(separator: " · "), false)])
            case .gap(let gap):
                let date: Date = gap.localEnd(in: timeZone)
                let next: Trip? = facts.trips.first { $0.id == gap.beforeTripID }
                return line([(day.string(from: next?.localStart(in: timeZone) ?? date), false), ("", false), ("", false), ("", false),
                             ("", false), (car, false), ("", false), ("", false), (stand(gap.fromKm), true), (stand(gap.toKm), true),
                             (style.number(gap.km), true), (T("csv.gap"), false), ("", false), ("", false), ("", false), ("", false),
                             (gapText(gap), false)])
            }
        }
        // Unterschiede zum Tacho als eigene Zeilen, damit die Summe der Kilometerspalte stimmt.
        let rest: [String] = facts.differences.filter { abs($0.difference) >= 0.05 }.map { span in
            let next: Trip? = facts.trips.first { $0.id == span.gap.beforeTripID }
            let date: Date = next?.localStart(in: timeZone) ?? span.gap.localEnd(in: timeZone)
            return line([(day.string(from: date), false), ("", false), ("", false), ("", false), ("", false), (car, false), ("", false),
                         ("", false), (span.isDoubled ? "" : stand(span.gap.fromKm), true), (span.isDoubled ? "" : stand(span.gap.toKm), true),
                         (style.number(span.difference), true), (T("report.difference"), false), ("", false), ("", false), ("", false),
                         ("", false), (differenceNote(span), false)])
        }
        // Die Summe der geprüften steht als Vermerk, ohne Zahl in der Kilometerspalte: Dort zählt schon jede Zeile einzeln.
        let notes: [String] = [checkedText(facts.checked, facts.checkedKm), checkedTripsText(facts),
                               facts.check.driftKm == 0 ? nil : T("report.needs.drift") + ": " + differenceValue([facts.check.driftKm])].compactMap { $0 }
        let total: [String] = notes.map { note in
            var cells: [(text: String, isNumber: Bool)] = tableColumns.map { _ in ("", false) }
            cells[5].text = car
            cells[11].text = T("report.difference")
            cells[16].text = note
            return line(cells)
        }
        let header: String = tableColumns.map { field(T($0)) }.joined(separator: style.separator)
        return ([header] + lines + rest + total).joined(separator: "\n")
    }

    /// CSV-Datei mit Kennzeichen für UTF-8 am Anfang, damit Excel Umlaute richtig zeigt.
    static func csvFile(facts: ReportFacts, vehicle: Vehicle) -> Data {
        Data([0xEF, 0xBB, 0xBF]) + Data(csv(facts: facts, vehicle: vehicle).utf8)
    }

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
