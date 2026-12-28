import SwiftUI
import PhotoCore

/// Einmal, wenn sieben Tage morgens und abends gemessen sind: groß das Mittel der Woche, darunter ihre sieben Tage in zwei
/// Spuren wie auf „Heute“. Dann in einem Satz je Tageszeit, wie die eigene Woche war; diese zwei Sätze sind zugleich die Legende.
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
    private var target: TargetRange? { people.active.homeTarget }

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
            FittingPage(sizes: [198, 160, 110]) { height in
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

    /// Die Punkte erscheinen von links nach rechts, dann erscheint das Ergebnis.
    @MainActor
    private func grow() async {
        if reduceMotion {
            progress = 1
        } else {
            withAnimation(.linear(duration: WeekTracks.duration).delay(0.25)) { progress = 1 }
            try? await Task.sleep(nanoseconds: UInt64((WeekTracks.duration + 0.25) * 1_000_000_000))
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
        // Gerechnet wird mit denselben Messungen, die im Bild stehen: morgens und abends.
        let shown = columns.map { day in WeekColumn(day: day.day, readings: day.readings.filter { $0.daypart == .morning || $0.daypart == .evening }) }
        let mean = Insights.average(shown.flatMap(\.readings))
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge {
                // Größte Schrift: erst das Ergebnis, am Ende die sieben Tage als Liste statt des Diagramms.
                title.padding(.bottom, 20)
                if let mean { result(mean, size: 128) }
            } else {
                Spacer(minLength: 12)
                if let mean { result(mean, size: 78) }
                Spacer(minLength: 16)
                WeekTracks(days: shown, height: height, target: target, showsValues: true, now: lastDay, marksToday: false, progress: progress)
                    .accessibilityHidden(true)
                Spacer(minLength: 16)
            }
            own(shown.flatMap(\.readings)).opacity(isComplete ? 1 : 0)
            if Insights.hidesVeryHigh(shown.flatMap(\.readings), target: target) { SingleHighNote().padding(.top, 6) }
            // Fehlen mehrere Messungen, steht ihre Zahl schon beim Mittel.
            if Insights.missing(columns).count < 2 {
                Text(Self.sentence(columns).withoutWidow)
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            if isLarge { WeekList(days: shown, target: target, now: lastDay).padding(.top, 24) }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 8)
    }

    /// Das Mittel der Woche, woraus es ist, und sein Urteil. Ohne Ziel gibt es kein Urteil.
    private func result(_ mean: Average, size: CGFloat) -> some View {
        let check = target?.check(mean) ?? TargetCheck()
        let text = mean.shown(target).text
        return VStack(alignment: .leading, spacing: 14) {
            GeometryReader { geo in
                InkNumber(mean.shown(target), size: InkMetrics.fitting([text], size: size, width: geo.size.width), check: check)
            }
            .frame(height: InkMetrics("0", size: size).height)
            Text(TN("week.mean", mean.count)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            if target != nil { GoalSentence(isUnder: check.isUnder, base: 22) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Spoken.mean(mean, target: target, meta: TN("week.mean", mean.count)))
        .padding(.bottom, isLarge ? 20 : 0)
        .opacity(isComplete ? 1 : 0)
    }

    /// „6 von 7 Morgen im Ziel“, „7 von 7 Abenden im Ziel“, je mit dem Zeichen der Tageszeit. Ohne Ziel bleibt die Legende.
    private func own(_ readings: [ReadingValue]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach([Daypart.morning, .evening], id: \.self) { part in
                HStack(spacing: 10) {
                    Circle().fill(part.color).frame(width: 14, height: 14)
                    Text(Self.days(readings, part, target: target)).font(Praxis.text(22, .semibold, relativeTo: .title2, max: 38)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Der Satz zur eigenen Woche. Gezählt wie im Bericht: das Mittel der Tageszeit je Tag.
    static func days(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange?) -> String {
        guard let target else { return part.title }
        let found = Insights.daysInTarget(readings, part, target: target)
        return T(part == .morning ? "week.days.morning" : "week.days.evening", found.hits, found.days)
    }

    /// Ein Satz, und nur, was stimmt: welche eine Messung fehlt; fehlen mehrere, aus wie vielen das Mittel ist; sonst wohin mit der Woche.
    static func sentence(_ columns: [WeekColumn]) -> String {
        let gaps = Insights.missing(columns)
        if gaps.count == 1, let gap = gaps.first {
            return T("week.done.one", gap.day.weekdayLong, gap.part.title.lowercased(with: LanguageChoice.locale))
        }
        let count = columns.flatMap(\.readings).filter { $0.daypart == .morning || $0.daypart == .evening }.count
        return gaps.isEmpty || count == 0 ? T("week.done.text") : TN("week.mean", count) + "."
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
