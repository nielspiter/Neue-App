import SwiftUI
import PhotoCore

/// Einmal, wenn sieben Tage morgens und abends gemessen sind: die ganze Woche groß. Die Striche wachsen einer nach dem anderen.
struct WeekDoneView: View {
    let readings: [ReadingValue]
    /// Letzter Tag der vollen Woche.
    let lastDay: Date
    let onReport: () -> Void
    let onClose: () -> Void
    @Environment(People.self) private var people
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var progress: CGFloat = 0

    var body: some View {
        let columns = Insights.weekColumns(readings, now: lastDay)
        VStack(spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                Button(action: onClose) { PillLabel(text: T("common.done")) }.buttonStyle(.plain)
                    .accessibilityIdentifier("week.close")
            }
            .frame(minHeight: 56)
            .padding(.horizontal, Praxis.gutter)
            FittingPage(sizes: [310, 260, 200]) { height in
                page(columns, height: height)
            } foot: {
                Button(T("week.report"), action: onReport)
                    .buttonStyle(ActionButtonStyle())
                    .accessibilityIdentifier("week.report")
                    .padding(.horizontal, Praxis.gutter)
                    .padding(.vertical, 12)
            }
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .onAppear {
            guard !reduceMotion else { progress = 1; return }
            withAnimation(.linear(duration: WeekStrokes.duration(days: columns.count * WeekStrokes.places)).delay(0.25)) { progress = 1 }
        }
    }

    private func page(_ columns: [WeekColumn], height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("week.done.title")).font(Praxis.title(38)).kerning(-0.6).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(Self.sentence(columns).withoutWidow).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            Spacer(minLength: 28)
            WeekStrokes(days: columns, height: height, target: people.active.target, today: lastDay,
                        pitch: 9.5, width: 7, labelSize: 17, progress: progress)
                .accessibilityHidden(true)
            Spacer(minLength: 24)
            numbers(columns)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, 12)
        .padding(.bottom, 16)
    }

    /// Persönlich, aber nur, was stimmt: alle 28 da, oder welche eine fehlt. Fehlt mehr, bleibt es bei der Zählung unten.
    static func sentence(_ columns: [WeekColumn]) -> String {
        let gaps = Insights.missing(columns)
        guard gaps.count < 2 else { return T("week.done.text") }
        guard let gap = gaps.first else { return T("week.done.all", Insights.weekGoal) + " " + T("week.done.text") }
        let part = gap.part.title.lowercased(with: LanguageChoice.locale)
        return T("week.done.one", gap.day.weekdayLong, part) + " " + T("week.done.text")
    }

    @ViewBuilder
    private func numbers(_ columns: [WeekColumn]) -> some View {
        let count = Insights.weekCount(columns)
        let mean = Insights.average(columns.flatMap(\.readings))?.shown(people.active.target)
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 18) { counted(count); averaged(mean) }
        } else {
            HStack(alignment: .top, spacing: 12) { counted(count); averaged(mean) }
        }
    }

    private func counted(_ count: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .bottom, spacing: 8) {
                InkNumber(count, size: 46)
                Text(T("week.done.of", Insights.weekGoal)).font(.system(size: 24)).foregroundStyle(Praxis.mute)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .alignmentGuide(.bottom) { $0[.lastTextBaseline] }
            }
            // Nur so hoch wie die Ziffern, sonst steht die Zeile darunter tiefer als nebenan.
            .frame(height: InkMetrics("0", size: 46).height, alignment: .top)
            label(T("week.done.readings"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(count) \(T("week.done.of", Insights.weekGoal)) \(T("week.done.readings"))")
    }

    private func averaged(_ mean: ShownMean?) -> some View {
        let text = mean?.text ?? "–"
        return VStack(alignment: .leading, spacing: 12) {
            Group {
                if let mean { InkNumber(mean, check: TargetCheck(), size: mean.hasFraction ? 36 : 46) } else { InkNumber(text, size: 46) }
            }
            .frame(height: InkMetrics("0", size: 46).height, alignment: .bottom)
            label(T("week.done.mean"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(text) \(T("week.done.mean"))")
    }

    private func label(_ text: String) -> some View {
        Text(text).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Merkt je Person, wann die volle Messwoche zuletzt groß gezeigt wurde: frühestens nach sieben Tagen wieder.
enum WeekMilestone {
    static let key = "pulsbuch.weekDone"

    static func isDue(person: String, now: Date, defaults: UserDefaults = .standard) -> Bool {
        guard let last = marks(defaults)[name(person)] else { return true }
        return now.timeIntervalSince1970 - last >= 7 * 24 * 3600
    }

    static func mark(person: String, now: Date, defaults: UserDefaults = .standard) {
        var all = marks(defaults)
        all[name(person)] = now.timeIntervalSince1970
        defaults.set(all, forKey: key)
    }

    static func reset(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }

    private static func marks(_ defaults: UserDefaults) -> [String: Double] { defaults.dictionary(forKey: key) as? [String: Double] ?? [:] }
    /// Die Hauptperson hat die leere Kennung.
    private static func name(_ person: String) -> String { person.isEmpty ? "main" : person }
}
