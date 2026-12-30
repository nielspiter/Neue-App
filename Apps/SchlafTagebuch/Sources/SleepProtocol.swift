import Foundation
import PhotoCore

/// Schlafprotokoll als PDF für den Arzttermin: Abend- und Morgenangaben der letzten 14 Nächte, so wie es ein
/// Papier-Schlaftagebuch abfragt. Keine Bewertung, keine Diagnose.
enum SleepProtocol {
    static let nightsCount = 14

    /// Die Nächte im Protokoll, älteste zuerst. Schläfchen gehören nicht dazu.
    static func recent(_ nights: [NightFacts]) -> [NightFacts] { Array(SleepDays.main(nights).sorted { $0.bedtime < $1.bedtime }.suffix(nightsCount)) }

    static func rows(_ nights: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> [[String]] {
        recent(nights).map { night in
            let day = (night.wakeTime ?? night.bedtime).local(.dateTime.weekday(.abbreviated).day().month(.twoDigits), zone: night.wakeZone, device: calendar)
            let bed = night.bedtime.local(date: .omitted, time: .shortened, zone: night.bedZone)
            let wake = night.wakeTime?.local(date: .omitted, time: .shortened, zone: night.wakeZone) ?? "–"
            let inBed = night.inBed.map(SleepMath.durationText) ?? "–"
            let duration = night.duration.map(SleepMath.durationText) ?? "–"
            let latency = night.latencyMinutes > 0 ? (Latency(rawValue: night.latencyMinutes)?.title ?? "–") : "–"
            let wakeups = night.wakeups.map { String($0) } ?? "–"
            let feeling = (1...5).contains(night.feeling) ? "\(night.feeling)/5" : "–"
            let notes = EveningNote.ordered(night.notes).map(\.title).joined(separator: ", ")
            return [day, bed, wake, inBed, duration, latency, wakeups, feeling, notes.isEmpty ? "–" : notes]
        }
    }

    /// Was im Zeitraum des Protokolls im Tagebuch steht und darin fehlt, z. B. „2 × Schläfchen“; `nil` = nichts.
    static func left(_ nights: [Night], calendar: Calendar = TextLanguage.calendar) -> String? {
        guard let first = recent(nights.counted.map(\.facts)).first?.wakeDay(calendar) else { return nil }
        let naps = nights.napIDs
        let inside = nights.filter { $0.wakeTime != nil && $0.facts.wakeDay(calendar) >= first }
        return leftText(naps: inside.filter { naps.contains($0.id) }.count, open: inside.filter { $0.isOpen && !naps.contains($0.id) }.count)
    }

    static func leftText(naps: Int, open: Int) -> String? {
        let parts = [naps > 0 ? "\(naps) × " + T("kind.nap") : "", open > 0 ? "\(open) × " + T("trend.left.open") : ""].filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    static func pdf(_ nights: [NightFacts], left: String? = nil, now: Date = .now) -> Data {
        let recent = Self.recent(nights)
        var blocks: [ReportBlock] = []
        var summary: [(String, String)] = [(T("pdf.nights"), "\(recent.count)")]
        if let inBed = SleepMath.averageInBed(recent) { summary.append((T("pdf.avgInBed"), SleepMath.durationText(inBed))) }
        if let duration = SleepMath.averageDuration(recent) {
            summary.append((T("pdf.avgDuration"), T("pdf.duration.value", SleepMath.durationText(duration), SleepMath.nightsWithDuration(recent))))
        }
        if let bed = SleepMath.bedtimeRegularity(recent) {
            summary.append((T("pdf.avgBedtime"), T("pdf.bedtime.value", SleepMath.clockLabel(minutesOfDay: bed.eveningMinutes + 18 * 60), bed.spread)))
        }
        if let feeling = SleepMath.averageFeeling(recent) {
            summary.append((T("pdf.avgFeeling"), feeling.oneDecimal + " / 5"))
        }
        if let left { summary.append((T("trend.left"), left)) }
        blocks.append(.keyValues(summary))
        blocks.append(.spacer(10))
        blocks.append(.table(ReportTable(
            columns: [
                .init(T("pdf.col.day"), share: 1),
                .init(T("pdf.col.bed"), share: 0.95),
                .init(T("pdf.col.wake"), share: 0.95),
                .init(T("pdf.col.inbed"), share: 0.85),
                .init(T("pdf.col.sleep"), share: 0.85),
                .init(T("pdf.col.latency"), share: 1),
                .init(T("pdf.col.wakeups"), share: 0.8),
                .init(T("pdf.col.feeling"), share: 0.85),
                .init(T("pdf.col.notes"), share: 1.25)
            ],
            rows: rows(recent)
        )))
        blocks.append(.spacer(10))
        blocks.append(.note(T("pdf.note")))
        let report = ReportPDF(
            title: T("pdf.title"),
            subtitle: T("pdf.subtitle", now.local(date: .long, time: .omitted)),
            blocks: blocks,
            footerNote: T("pdf.footer")
        )
        return report.data()
    }

    /// Schreibt das PDF in den Zwischenordner (zum Teilen) und gibt die Adresse zurück.
    static func file(_ nights: [NightFacts], left: String? = nil, now: Date = .now) -> URL? {
        ShareFiles.write(pdf(nights, left: left, now: now), name: T("pdf.filename") + ".pdf")
    }
}
