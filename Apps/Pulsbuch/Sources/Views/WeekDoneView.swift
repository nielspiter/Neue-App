import SwiftUI
import PhotoCore

/// Einmal, wenn sieben Tage morgens und abends gemessen sind: das Mittel der Woche, darunter jeder Tag in derselben Zeichnung wie auf „Heute“.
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
    @State private var isComplete = false

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var target: TargetRange? { people.active.target }

    var body: some View {
        let columns = Insights.weekColumns(readings, now: lastDay)
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                if !isLarge { title }
                Spacer(minLength: 0)
                CloseButton(action: onClose).accessibilityIdentifier("week.close")
            }
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 6)
            .padding(.bottom, 8)
            FittingPage(sizes: [190, 150, 110]) { height in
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
        .task { await grow() }
    }

    /// Die Striche wachsen von links nach rechts, dann erscheint das Ergebnis.
    @MainActor
    private func grow() async {
        if reduceMotion {
            progress = 1
        } else {
            withAnimation(.linear(duration: WeekStrokes.duration).delay(0.25)) { progress = 1 }
            try? await Task.sleep(nanoseconds: UInt64((WeekStrokes.duration + 0.25) * 1_000_000_000))
            guard !Task.isCancelled else { return }
        }
        withAnimation(.easeOut(duration: 0.35)) { isComplete = true }
        Haptics.success()
    }

    private var title: some View {
        Text(T("week.done.title")).font(Praxis.title(38)).kerning(-0.8).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func page(_ columns: [WeekColumn], height: CGFloat) -> some View {
        // Gerechnet wird mit denselben Messungen, die in der Zeichnung stehen: morgens und abends.
        let shown = columns.map { day in WeekColumn(day: day.day, readings: day.readings.filter { $0.daypart == .morning || $0.daypart == .evening }) }
        let mean = Insights.average(shown.flatMap(\.readings))
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge { title.padding(.bottom, 12) }
            Text(Self.sentence(columns).withoutWidow).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 20)
            if let mean { result(mean) }
            Spacer(minLength: 20)
            WeekStrokes(days: shown, height: isLarge ? 180 : height, target: target, now: lastDay, showsPairs: !isLarge, progress: progress)
                .accessibilityHidden(true)
            StrokeLegend(shown, target: target).padding(.top, 12)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 8)
    }

    private func result(_ mean: Average) -> some View {
        let check = target?.check(mean) ?? TargetCheck()
        return VStack(alignment: .leading, spacing: 0) {
            GeometryReader { geo in
                let text = mean.shown(target).text
                InkNumber(mean.shown(target), size: InkMetrics.fitting([text], size: isLarge ? 128 : 76, width: geo.size.width), check: check)
            }
            .frame(height: InkMetrics("0", size: isLarge ? 128 : 76).height)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Spoken.mean(mean, target: target))
            VStack(alignment: .leading, spacing: 3) {
                if target != nil { GoalSentence(isUnder: check.isUnder, base: 22) }
                Text(TN("week.mean", mean.count)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 16)
        }
        .opacity(isComplete ? 1 : 0)
    }

    /// Nur, was stimmt: die Woche ist voll, oder welche eine Messung fehlt. Fehlt mehr, nennt die Zeile unter dem Mittel die Anzahl.
    static func sentence(_ columns: [WeekColumn]) -> String {
        let gaps = Insights.missing(columns)
        guard let gap = gaps.first else { return T("week.done.full") + " " + T("week.done.text") }
        guard gaps.count == 1 else { return T("week.done.text") }
        let part = gap.part.title.lowercased(with: LanguageChoice.locale)
        return T("week.done.one", gap.day.weekdayLong, part) + " " + T("week.done.text")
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
