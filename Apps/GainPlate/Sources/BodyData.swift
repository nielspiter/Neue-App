import Foundation
import SwiftData

// Körper-Daten neben dem Gewicht (Zeilen 4, 157–162, 166 des Abgleichs): Körperfett, alle Umfangsmaße mit Verlauf,
// Tagesansicht und Zyklus. Alles bleibt auf dem iPhone und geht nie an die KI. Rechenteile sind reine Funktionen,
// damit Tests sie ohne Ansicht prüfen.

/// Körperfett in Prozent, selbst eingetragen (Waage, Zange, DEXA …) oder aus Apple Health übernommen.
/// GainPlate schätzt Körperfett nie aus Fotos: Eine Zahl aus einem Bild wäre genauer dargestellt, als sie ist.
@Model
final class BodyFatEntry {
    var date: Date = Date()
    var percent: Double = 0
    /// Wie gemessen (`BodyFatMethod`): „scale“, „caliper“, „dexa“, „tape“, „other“.
    var method: String = "scale"
    /// Leer = selbst eingetragen, „health“ = aus Apple Health übernommen.
    var source: String = ""

    init(date: Date = .now, percent: Double, method: BodyFatMethod = .scale, source: String = "") {
        self.date = date
        self.percent = percent
        self.method = method.rawValue
        self.source = source
    }
}

enum BodyFatMethod: String, CaseIterable, Identifiable {
    case scale, caliper, dexa, tape, other
    var id: String { rawValue }

    var title: String {
        switch self {
        case .scale: return T("bodyx.method.scale")
        case .caliper: return T("bodyx.method.caliper")
        case .dexa: return T("bodyx.method.dexa")
        case .tape: return T("bodyx.method.tape")
        case .other: return T("bodyx.method.other")
        }
    }
}

/// Ein Tag mit Periode (Zeile 166). Nur das Datum, sonst nichts: keine Stärke, keine Beschwerden, keine Vorhersage.
/// Aus, bis der Nutzer es im Profil einschaltet. Nie gesendet, nie in Apple Health geschrieben, nicht im Export.
@Model
final class CycleDay {
    var day: Date = Date()

    init(day: Date) {
        self.day = day
    }
}

/// Reine Rechnungen zu Körperfett, Maßen und Zyklus.
enum BodyMath {
    /// Sinnvoller Bereich für eingetragenes oder übernommenes Körperfett.
    static let bodyFatRange: ClosedRange<Double> = 3...60

    /// Veränderung in Prozentpunkten, auf 0,1 gerundet; nil ohne zwei Werte.
    static func change(first: Double?, last: Double?) -> Double? {
        guard let first, let last, first > 0, last > 0 else { return nil }
        return ((last - first) * 10).rounded() / 10
    }

    /// Verlauf einer Messstelle: nur gemessene Tage, nach Datum.
    static func series(_ measures: [(date: Date, cm: Double)]) -> [(date: Date, cm: Double)] {
        measures.filter { $0.cm > 0 }.sorted { $0.date < $1.date }
    }

    /// Letzter gemessener Wert an oder vor einem Tag (für „zwei Tage vergleichen“).
    static func value(on day: Date, in series: [(date: Date, cm: Double)], calendar: Calendar = .current) -> (date: Date, cm: Double)? {
        let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: day)) ?? day
        return series.filter { $0.cm > 0 && $0.date < end }.max { $0.date < $1.date }
    }

    // MARK: Verfolgte Maße (Zeile 159)

    static let trackedKey = "gain.body.trackedMeasures"
    /// Ohne eigene Auswahl: die vier Maße, die GainPlate von Anfang an hatte.
    static let defaultTracked: [MeasureChange.Part] = [.chest, .arm, .waist, .thigh]

    static func decodeTracked(_ raw: String) -> [MeasureChange.Part] {
        guard !raw.isEmpty else { return defaultTracked }
        let chosen = Set(raw.split(separator: ",").compactMap { MeasureChange.Part(rawValue: String($0)) })
        let ordered = MeasureChange.Part.allCases.filter { chosen.contains($0) }
        return ordered.isEmpty ? defaultTracked : ordered
    }

    static func encodeTracked(_ parts: Set<MeasureChange.Part>) -> String {
        MeasureChange.Part.allCases.filter { parts.contains($0) }.map(\.rawValue).joined(separator: ",")
    }

    // MARK: Zyklus (Zeile 166)

    static let cycleEnabledKey = "gain.cycle.enabled"

    /// Zusammenhängende Tage mit Periode als Abschnitte (Beginn, Anzahl Tage), neueste zuerst.
    /// Nur Zählen der eingetragenen Tage; keine Vorhersage, kein Rat.
    static func periods(_ days: [Date], calendar: Calendar = .current) -> [(start: Date, days: Int)] {
        let sorted = Set(days.map { calendar.startOfDay(for: $0) }).sorted()
        var result: [(start: Date, days: Int)] = []
        for day in sorted {
            if let last = result.last,
               let next = calendar.date(byAdding: .day, value: last.days, to: last.start),
               calendar.isDate(next, inSameDayAs: day) {
                result[result.count - 1].days += 1
            } else {
                result.append((day, 1))
            }
        }
        return result.reversed()
    }

    /// Tage zwischen zwei Beginn-Tagen (für die Liste), neueste zuerst; leer bei weniger als zwei Abschnitten.
    static func gaps(_ periods: [(start: Date, days: Int)], calendar: Calendar = .current) -> [Int] {
        guard periods.count >= 2 else { return [] }
        return zip(periods, periods.dropFirst()).compactMap { newer, older in
            calendar.dateComponents([.day], from: older.start, to: newer.start).day
        }
    }
}

/// Ganzkörper-Seite je Tag (Zeile 161): was an einem Tag gemessen wurde.
struct BodyDaySnapshot: Equatable {
    var weightKg: Double?
    var bodyFat: Double?
    var measures: [MeasureChange.Part: Double]
    var periodLogged: Bool

    var isEmpty: Bool { weightKg == nil && bodyFat == nil && measures.isEmpty && !periodLogged }

    static func make(day: Date, weights: [(date: Date, kg: Double)], bodyFat: [(date: Date, percent: Double)],
                     measures: [(date: Date, values: [MeasureChange.Part: Double])], cycleDays: [Date],
                     calendar: Calendar = .current) -> BodyDaySnapshot {
        let weight = weights.filter { calendar.isDate($0.date, inSameDayAs: day) }.max { $0.date < $1.date }?.kg
        let fat = bodyFat.filter { calendar.isDate($0.date, inSameDayAs: day) }.max { $0.date < $1.date }?.percent
        var values: [MeasureChange.Part: Double] = [:]
        for entry in measures.filter({ calendar.isDate($0.date, inSameDayAs: day) }).sorted(by: { $0.date < $1.date }) {
            for (part, cm) in entry.values where cm > 0 { values[part] = cm }
        }
        let period = cycleDays.contains { calendar.isDate($0, inSameDayAs: day) }
        return BodyDaySnapshot(weightKg: weight, bodyFat: fat, measures: values, periodLogged: period)
    }
}

extension BodyMeasure {
    /// Alle gemessenen Stellen dieser Messung.
    var allValues: [MeasureChange.Part: Double] {
        var out: [MeasureChange.Part: Double] = [:]
        for part in MeasureChange.Part.allCases where value(part) > 0 { out[part] = value(part) }
        return out
    }
}

extension MeasureChange.Part {
    var title: String {
        switch self {
        case .neck: return T("bodyx.site.neck")
        case .shoulders: return T("bodyx.site.shoulders")
        case .chest: return T("measure.chest")
        case .arm: return T("measure.arm")
        // Paket P6: mit „angespannt“ daneben heißen die Oberarme jetzt „locker“.
        case .upperArmLeft: return T("p6.site.upperArmLeft")
        case .upperArmRight: return T("p6.site.upperArmRight")
        case .forearmLeft: return T("bodyx.site.forearmLeft")
        case .forearmRight: return T("bodyx.site.forearmRight")
        case .wrist: return T("bodyx.site.wrist")
        case .waist: return T("measure.waist")
        case .abdomen: return T("bodyx.site.abdomen")
        case .hips: return T("bodyx.site.hips")
        case .thigh: return T("measure.thigh")
        case .thighLeft: return T("bodyx.site.thighLeft")
        case .thighRight: return T("bodyx.site.thighRight")
        case .calfLeft: return T("bodyx.site.calfLeft")
        case .calfRight: return T("bodyx.site.calfRight")
        case .underChest: return T("p6.site.underChest")
        case .upperArmLeftFlexed: return T("p6.site.upperArmLeftFlexed")
        case .upperArmRightFlexed: return T("p6.site.upperArmRightFlexed")
        case .upperAbdomen: return T("p6.site.upperAbdomen")
        case .lowerAbdomen: return T("p6.site.lowerAbdomen")
        case .ankleLeft: return T("p6.site.ankleLeft")
        case .ankleRight: return T("p6.site.ankleRight")
        }
    }

    /// Kurz, wo genau gemessen wird (Messtipp je Stelle).
    var howTo: String {
        switch self {
        case .neck: return T("bodyx.how.neck")
        case .shoulders: return T("bodyx.how.shoulders")
        case .chest: return T("bodyx.how.chest")
        case .arm, .upperArmLeft, .upperArmRight: return T("bodyx.how.upperArm")
        case .forearmLeft, .forearmRight: return T("bodyx.how.forearm")
        case .wrist: return T("bodyx.how.wrist")
        case .waist: return T("bodyx.how.waist")
        case .abdomen: return T("bodyx.how.abdomen")
        case .hips: return T("bodyx.how.hips")
        case .thigh, .thighLeft, .thighRight: return T("bodyx.how.thigh")
        case .calfLeft, .calfRight: return T("bodyx.how.calf")
        case .underChest: return T("p6.how.underChest")
        case .upperArmLeftFlexed, .upperArmRightFlexed: return T("p6.how.upperArmFlexed")
        case .upperAbdomen: return T("p6.how.upperAbdomen")
        case .lowerAbdomen: return T("p6.how.lowerAbdomen")
        case .ankleLeft, .ankleRight: return T("p6.how.ankle")
        }
    }

    /// Paket P6 (Nr. 32): Gruppe für die Auswahl und das Eintragen.
    var group: MeasureGroup {
        switch self {
        case .neck, .shoulders, .chest, .underChest: return .upperBody
        case .arm, .upperArmLeft, .upperArmLeftFlexed, .upperArmRight, .upperArmRightFlexed, .forearmLeft, .forearmRight,
             .wrist: return .arms
        case .upperAbdomen, .waist, .abdomen, .lowerAbdomen, .hips: return .middle
        case .thigh, .thighLeft, .thighRight, .calfLeft, .calfRight, .ankleLeft, .ankleRight: return .legs
        }
    }
}

/// Paket P6 (Nr. 32): Gruppen der Messstellen, von oben nach unten.
enum MeasureGroup: String, CaseIterable, Identifiable {
    case upperBody, arms, middle, legs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .upperBody: return T("p6.group.upperBody")
        case .arms: return T("p6.group.arms")
        case .middle: return T("p6.group.middle")
        case .legs: return T("p6.group.legs")
        }
    }

    /// Stellen dieser Gruppe in der festen Reihenfolge.
    var parts: [MeasureChange.Part] { MeasureChange.Part.allCases.filter { $0.group == self } }

    /// Stellen aus `list`, nach Gruppe geordnet; Gruppen ohne Stelle fehlen.
    static func grouped(_ list: [MeasureChange.Part]) -> [(group: MeasureGroup, parts: [MeasureChange.Part])] {
        allCases.compactMap { (group: MeasureGroup) -> (group: MeasureGroup, parts: [MeasureChange.Part])? in
            let parts: [MeasureChange.Part] = list.filter { $0.group == group }
            if parts.isEmpty { return nil }
            return (group: group, parts: parts)
        }
    }
}
