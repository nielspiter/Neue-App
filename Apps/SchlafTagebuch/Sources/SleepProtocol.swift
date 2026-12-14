import Foundation
import PhotoCore

/// Schlafprotokoll als PDF für den Arzttermin: Abend- und Morgenangaben der letzten 14 Nächte, so wie es ein
/// Papier-Schlaftagebuch abfragt. Keine Bewertung, keine Diagnose.
enum SleepProtocol {
    static let nightsCount = 14

    static func rows(_ nights: [NightFacts], calendar: Calendar = .current) -> [[String]] {
        nights.sorted { $0.bedtime < $1.bedtime }.suffix(nightsCount).map { night in
            let day = (night.wakeTime ?? night.bedtime).formatted(.dateTime.weekday(.abbreviated).day().month(.twoDigits))
            let bed = night.bedtime.formatted(date: .omitted, time: .shortened)
            let wake = night.wakeTime?.formatted(date: .omitted, time: .shortened) ?? "–"
            let duration = night.duration.map(SleepMath.durationText) ?? "–"
            let latency = Latency(rawValue: night.latencyMinutes)?.title ?? "–"
            let feeling = (1...5).contains(night.feeling) ? "\(night.feeling)/5" : "–"
            let notes = EveningNote.allCases.filter { night.notes.contains($0) }.map(\.title).joined(separator: ", ")
            return [day, bed, wake, duration, latency, "\(night.wakeups)", feeling, notes.isEmpty ? "–" : notes]
        }
    }

    static func pdf(_ nights: [NightFacts], now: Date = .now) -> Data {
        let recent = Array(nights.sorted { $0.bedtime < $1.bedtime }.suffix(nightsCount))
        var blocks: [ReportBlock] = []
        var summary: [(String, String)] = [(T("pdf.nights"), "\(recent.count)")]
        if let duration = SleepMath.averageDuration(recent) { summary.append((T("pdf.avgDuration"), SleepMath.durationText(duration))) }
        if let bed = SleepMath.bedtimeRegularity(recent) {
            summary.append((T("pdf.avgBedtime"), T("pdf.bedtime.value", SleepMath.clockText(eveningMinutes: bed.eveningMinutes), bed.spread)))
        }
        if let feeling = SleepMath.averageFeeling(recent) {
            summary.append((T("pdf.avgFeeling"), feeling.formatted(.number.precision(.fractionLength(1))) + " / 5"))
        }
        blocks.append(.keyValues(summary))
        blocks.append(.spacer(10))
        blocks.append(.table(ReportTable(
            columns: [
                .init(T("pdf.col.day"), share: 1.1),
                .init(T("pdf.col.bed"), share: 0.8),
                .init(T("pdf.col.wake"), share: 0.8),
                .init(T("pdf.col.sleep"), share: 0.9),
                .init(T("pdf.col.latency"), share: 1.1),
                .init(T("pdf.col.wakeups"), share: 0.6),
                .init(T("pdf.col.feeling"), share: 0.7),
                .init(T("pdf.col.notes"), share: 1.8)
            ],
            rows: rows(recent)
        )))
        blocks.append(.spacer(10))
        blocks.append(.note(T("pdf.note")))
        let report = ReportPDF(
            title: T("pdf.title"),
            subtitle: T("pdf.subtitle", now.formatted(date: .long, time: .omitted)),
            blocks: blocks,
            footerNote: T("pdf.footer")
        )
        return report.data()
    }

    /// Schreibt das PDF in einen vorläufigen Ordner (zum Teilen) und gibt die Adresse zurück.
    static func file(_ nights: [NightFacts], now: Date = .now) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(T("pdf.filename") + ".pdf")
        do {
            try pdf(nights, now: now).write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
