import Foundation
import PhotoCore

// Änderungsprotokoll: Was stand vorher da, was jetzt? Aus den Zeilen des unveränderlichen Buchs berechnet,
// für die Fahrt-Ansicht und das PDF.

/// Eine geänderte Angabe mit altem und neuem Wert (schon als Text).
struct FieldChange: Equatable, Identifiable, Sendable {
    /// Schlüssel der Feldbezeichnung.
    let titleKey: String
    let old: String
    let new: String
    var id: String { titleKey }
}

/// Eine Korrekturzeile mit den Angaben, die sie geändert hat.
struct ChangeLine: Identifiable, Equatable {
    let entry: SealedEntry
    let changes: [FieldChange]
    var id: Int { entry.index }
}

enum ChangeLog {
    /// Unterschiede zwischen zwei Fassungen einer Fahrt, in der Reihenfolge des Formulars. Leere Werte als Strich.
    static func changes(from old: Trip, to new: Trip, vehicleName: (String) -> String = { $0 }) -> [FieldChange] {
        var result: [FieldChange] = []
        func add(_ key: String, _ a: String, _ b: String) {
            guard a != b else { return }
            result.append(FieldChange(titleKey: key, old: a.isEmpty ? "–" : a, new: b.isEmpty ? "–" : b))
        }
        add("trips.vehicle", vehicleName(old.vehicleID), vehicleName(new.vehicleID))
        add("field.purpose", purpose(old), purpose(new))
        add("field.start", moment(old.localStart), moment(new.localStart))
        add("field.end", moment(old.localEnd), moment(new.localEnd))
        add("field.from", old.from.trimmed, new.from.trimmed)
        add("field.to", old.to.trimmed, new.to.trimmed)
        add("field.odoStart", stand(old.odoStart, old.startIsEstimated), stand(new.odoStart, new.startIsEstimated))
        add("field.odoEnd", stand(old.odoEnd, old.endIsEstimated), stand(new.odoEnd, new.endIsEstimated))
        if new.odoStart == nil || new.odoEnd == nil || old.odoStart == nil || old.odoEnd == nil {
            add("field.km", old.distance.km, new.distance.km)
        }
        add("field.reason", old.reason.trimmed, new.reason.trimmed)
        add("field.partner", old.partner.trimmed, new.partner.trimmed)
        add("field.detour", old.detour.trimmed, new.detour.trimmed)
        add("field.note", old.note.trimmed, new.note.trimmed)
        if old.measureCheck != new.measureCheck {
            func note(_ check: MeasureCheck?) -> String? {
                check.map { T("trip.checked.log", T("trip.deviation.km", $0.measuredKm.kmShort, $0.odoKm.kmShort)) }
            }
            // Weggefallen oder zurückgenommen heißt „nicht mehr bestätigt“, davor stand nichts da.
            result.append(FieldChange(titleKey: "report.difference", old: note(old.measureCheck) ?? "–",
                                      new: note(new.measureCheck) ?? T("difference.state.open")))
        }
        if old.deleted != new.deleted {
            result.append(FieldChange(titleKey: "report.state", old: T("report.state.kept"), new: T("report.deleted")))
        }
        return result
    }

    /// Korrekturen eines Eintrags mit altem und neuem Wert, älteste zuerst.
    static func lines(first: SealedEntry, corrections: [SealedEntry],
                      vehicleName: (String) -> String = { $0 }) -> [ChangeLine] {
        var before: BookItem? = item(first)
        var result: [ChangeLine] = []
        for entry in corrections {
            let after: BookItem? = item(entry)
            var list: [FieldChange] = []
            if let a = before?.trip, let b = after?.trip {
                list = changes(from: a, to: b, vehicleName: vehicleName)
            } else if let a = before?.reading, let b = after?.reading {
                list = changes(from: a, to: b)
            } else if let a = before?.vehicle, let b = after?.vehicle {
                list = changes(from: a, to: b)
            } else if let a = before?.check, let b = after?.check, a.isActive != b.isActive {
                list = [FieldChange(titleKey: "report.difference", old: T("difference.state.checked"), new: T("difference.state.open"))]
            }
            result.append(ChangeLine(entry: entry, changes: list))
            if after != nil { before = after }
        }
        return result
    }

    /// Fahrzeugdaten: Name, Kennzeichen, stillgelegt oder in Nutzung.
    static func changes(from old: VehicleRecord, to new: VehicleRecord) -> [FieldChange] {
        var result: [FieldChange] = []
        func add(_ key: String, _ a: String, _ b: String) {
            guard a != b else { return }
            result.append(FieldChange(titleKey: key, old: a.isEmpty ? "–" : a, new: b.isEmpty ? "–" : b))
        }
        add("vehicle.name", old.name, new.name)
        add("vehicle.plate", old.plate, new.plate)
        if old.retired != new.retired {
            add("report.state", T(old.retired ? "vehicle.state.retired" : "vehicle.state.used"),
                T(new.retired ? "vehicle.state.retired" : "vehicle.state.used"))
        }
        return result
    }

    /// Eingelesene Sicherung: von wann sie war und welches Buch sie ersetzt hat.
    static func text(_ event: BookEvent) -> String {
        let made = Date(timeIntervalSince1970: event.backupTime)
        return T("change.restored", moment(made)) + " "
            + TN("change.replaced", event.replacedEntries, String(event.replacedHash.prefix(12)))
    }

    static func changes(from old: OdometerReading, to new: OdometerReading) -> [FieldChange] {
        var result: [FieldChange] = []
        if old.value != new.value {
            result.append(FieldChange(titleKey: "odo.value", old: old.value.odo, new: new.value.odo))
        }
        if old.time != new.time {
            result.append(FieldChange(titleKey: "setup.readAt", old: moment(Date(timeIntervalSince1970: old.time)),
                                      new: moment(Date(timeIntervalSince1970: new.time))))
        }
        if (old.deleted ?? false) != (new.deleted ?? false) {
            result.append(FieldChange(titleKey: "report.state", old: T("report.state.kept"), new: T("report.deleted")))
        }
        return result
    }

    /// „Zweck: – → Privat; Tacho Ende: 120 → 123“.
    static func text(_ changes: [FieldChange]) -> String {
        changes.map { "\(T($0.titleKey)): \($0.old) → \($0.new)" }.joined(separator: "; ")
    }

    static func item(_ entry: SealedEntry) -> BookItem? {
        try? JSONDecoder().decode(BookItem.self, from: entry.payload)
    }

    /// Tachostand; ein gerechneter steht als solcher da, damit auch seine Bestätigung im Protokoll zu sehen ist.
    private static func stand(_ value: Double?, _ isEstimated: Bool) -> String {
        guard let value else { return "" }
        return isEstimated ? T("odo.calculated", value.kmShort) : value.kmShort
    }

    private static func purpose(_ trip: Trip) -> String {
        trip.purpose.map { T($0.titleKey) } ?? ""
    }

    private static func moment(_ date: Date) -> String { date.dayYear + " " + date.timeShort }
}
