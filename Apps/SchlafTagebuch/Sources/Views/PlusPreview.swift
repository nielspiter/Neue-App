import SwiftUI
import PDFKit
import PhotoCore

/// Nächte für die Vorschau von Tintono Plus: die eigenen, sobald es ältere als sieben Tage gibt, sonst ein klar benanntes Beispiel.
struct PlusPreview {
    let facts: [NightFacts]
    let isExample: Bool
    /// Bis hierher zeigt die Gratis-Ansicht die Nächte.
    let freeFrom: Date

    /// So viele ältere Nächte braucht es, damit die eigene Vorschau etwas zeigt.
    static let minimumOlder = 5

    static func freeStart(now: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) ?? now
    }

    /// Eigene Nächte der letzten `days` Tage (`nil` = alle) oder ein Beispiel für denselben Zeitraum.
    @MainActor
    static func make(_ nights: [NightFacts], days: Int?, now: Date = .now, calendar: Calendar = .current) -> PlusPreview {
        let start = freeStart(now: now, calendar: calendar)
        let own = TrendView.select(nights, days: days, now: now, calendar: calendar)
        let older = own.filter { ($0.wakeTime ?? .distantPast) < start }
        if older.count >= minimumOlder { return PlusPreview(facts: own, isExample: false, freeFrom: start) }
        return PlusPreview(facts: example(days: days ?? 120, step: days == nil ? 3 : 1, now: now, calendar: calendar),
                           isExample: true, freeFrom: start)
    }

    static func example(days: Int, step: Int, now: Date = .now, calendar: Calendar = .current) -> [NightFacts] {
        let today = calendar.startOfDay(for: now)
        return stride(from: 0, to: days, by: max(1, step)).compactMap { back -> NightFacts? in
            let row = DemoNights.rows[(back / max(1, step)) % DemoNights.rows.count]
            guard let day = calendar.date(byAdding: .day, value: -back - 1, to: today),
                  let six = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) else { return nil }
            let bed = six.addingTimeInterval(Double(row.1) * 60)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(Double(row.2) * 60), feeling: row.3,
                              latencyMinutes: row.4.rawValue, wakeups: row.5, notes: Set(row.6))
        }
    }

    /// Der deutlichste Vergleich; fehlt er in den eigenen Einträgen, `nil`.
    var comparison: SleepMath.NoteComparison? { SleepMath.comparisons(facts).first }
}

/// 30 Tage als stehende Striche auf einer Zeitachse: oben Hinlegen, unten Aufstehen. Gefüllt = gratis, umrandet = mit Plus.
struct MonthOfNights: View {
    let preview: PlusPreview
    var now: Date = .now
    var height: CGFloat = 112

    static let days = 30

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let spans = BedSpan.nights(preview.facts, short: true)
        let wakes = preview.facts.filter { $0.wakeTime != nil }.sorted { $0.bedtime < $1.bedtime }.compactMap(\.wakeTime)
        let low = spans.map(\.start).min() ?? 4
        let high = max(spans.map(\.end).max() ?? 13, low + 1)
        GeometryReader { proxy in
            let step = (proxy.size.width - 6) / CGFloat(Self.days - 1)
            ForEach(0..<Self.days, id: \.self) { index in
                let back = Self.days - 1 - index
                let day = calendar.date(byAdding: .day, value: -back, to: today) ?? today
                let match = wakes.lastIndex { calendar.isDate($0, inSameDayAs: day) }
                let x = 3 + step * CGFloat(index)
                if let match, match < spans.count {
                    let top = height * CGFloat((spans[match].start - low) / (high - low))
                    let bottom = height * CGFloat((spans[match].end - low) / (high - low))
                    let free = back < 7
                    NightStroke(color: free ? Palette.accent : Palette.hollow, hollow: !free)
                        .frame(width: 6, height: max(6, bottom - top))
                        .position(x: x, y: (top + bottom) / 2)
                } else {
                    NightStroke(color: Palette.quiet).frame(width: 4, height: 4).position(x: x, y: height / 2)
                }
            }
        }
        .frame(height: height)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Vergleich einer Abend-Notiz: zwei Striche, mit und ohne.
struct CompareBars: View {
    let item: SleepMath.NoteComparison
    var hollow = false
    var labelWidth: CGFloat = 56

    var body: some View {
        VStack(spacing: 8) {
            bar(T("trend.compare.on"), item.withNote, hollow ? Palette.hollow : Palette.accent)
            bar(T("trend.compare.off"), item.withoutNote, hollow ? Palette.hollow : Palette.quiet)
        }
    }

    private func bar(_ title: String, _ value: Double, _ color: Color) -> some View {
        HStack(spacing: 10) {
            Text(title).font(Typo.text(14)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: labelWidth, alignment: .leading)
            GeometryReader { proxy in
                NightStroke(color: color, hollow: hollow)
                    .frame(width: max(12, proxy.size.width * CGFloat(value / 5)), height: 12)
                    .frame(maxHeight: .infinity)
            }
            .frame(height: 14)
            if !hollow { Text(value.oneDecimal).font(Typo.text(15, bold: true)).monospacedDigit().fixedSize() }
        }
    }
}

/// Die erste Seite des echten Schlafprotokolls als kleines Blatt, oben angeschnitten auf einer ruhigen Fläche.
struct ProtocolSheet: View {
    let facts: [NightFacts]
    var height: CGFloat = 104
    @State private var page: UIImage?

    var body: some View {
        Palette.card
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .top) {
                if let page {
                    Image(uiImage: page)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .padding(.horizontal, 12)
                        .padding(.top, 12)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .accessibilityHidden(true)
            .task(id: facts) { page = Self.render(facts) }
    }

    @MainActor
    static func render(_ facts: [NightFacts]) -> UIImage? {
        guard !facts.isEmpty, let first = PDFDocument(data: SleepProtocol.pdf(facts))?.page(at: 0) else { return nil }
        return first.thumbnail(of: CGSize(width: 900, height: 1300), for: .mediaBox)
    }
}
