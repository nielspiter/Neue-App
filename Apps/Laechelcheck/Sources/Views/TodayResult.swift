import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): zuerst das Ergebnis des letzten Fotos mit der Farbleiste, dann, wie viele Fotos bis
// zum Vergleich noch fehlen. Zählt das neueste Foto nicht, stehen stattdessen zwei Fotos untereinander: weißes Blatt gegen gelbes.

/// Höhe der Fotos: was neben Titel, Leiste und Text übrig bleibt (getestet). Gerollt wird nur, wenn mehr Text dasteht.
enum TodaySize {
    static func isSmall(_ screen: CGFloat) -> Bool { screen > 0 && screen < 540 }

    /// Platz für die Zeile zum Zahnarzt, damit sie im ersten Bild steht.
    private static func row(_ hasRow: Bool) -> CGFloat { hasRow ? 60 : 0 }

    static func photo(screen: CGFloat, hasRow: Bool) -> CGFloat {
        let rest: CGFloat = screen - (isSmall(screen) ? 272 : 330) - row(hasRow)
        return min(max(rest, 140), isSmall(screen) ? 210 : 300)
    }

    /// Größte Schrift auf dem kleinen iPhone: niedriger, damit Ergebnis, Hinweis und Knopf ohne Rollen dastehen.
    static func isTight(_ screen: CGFloat) -> Bool { screen > 0 && screen < 640 }

    /// Jedes der beiden Fotos untereinander.
    static func pair(screen: CGFloat, hasRow: Bool) -> CGFloat {
        let rest: CGFloat = (screen - 214 - row(hasRow)) / 2
        return min(max(rest, 104), 214)
    }

    /// Ein Foto, das nicht zählt, ohne ein früheres daneben.
    static func alone(screen: CGFloat, hasRow: Bool) -> CGFloat {
        min(max(screen - 250 - row(hasRow), 140), 272)
    }
}

/// Der Abschnitt unter der Farbleiste (getestet).
struct TodayNext: Equatable {
    let title: String
    let detail: String
    /// So viele Punkte sind erledigt; `nil`, sobald verglichen wird.
    var done: Int?
    /// Wann das nächste Foto dran ist, wenn der Titel schon den Vergleich nennt.
    var due: String?

    /// - Parameters:
    ///   - all: Zahl aller Fotos, auch derer, die nicht zählen.
    ///   - nextDay: Tag des nächsten Fotos; `nil` = heute.
    ///   - comparison: Aussage über die Reihe, sobald es eine gibt.
    static func make(counting: Int, all: Int, nextDay: Date?, comparison: SmileStory?) -> TodayNext {
        if counting >= ShadeTrend.photosForMeans, let comparison {
            let due: String = nextDay.map { T("today.photo.next", Day.full($0)) } ?? T("today.photo.due")
            return TodayNext(title: comparison.title, detail: comparison.detail, done: nil, due: due)
        }
        let title: String = nextDay.map { T("today.photo.nextTitle", Day.long($0)) } ?? T("today.next.number", counting + 1)
        // Zählt eines nicht, liegen mehr Fotos im Verlauf als Punkte dastehen: Dann sagt die Zeile, welche gemeint sind.
        let total: Int = ShadeTrend.photosForMeans
        let detail: String = all > counting ? T("today.compare.fromCounting", total) : T("today.compare.from", total)
        return TodayNext(title: title, detail: detail, done: counting, due: nil)
    }
}

extension SmileStory {
    /// Titel und Zeile, wenn das neueste Foto nicht zählt; `nil`, wenn es zählt.
    static func newestPoor(_ newest: SmileCheck?) -> SmileStory? {
        guard let newest, !newest.countsInTrend else { return nil }
        guard let conditions = newest.analysis?.conditions else {
            return SmileStory(title: T("trend.notComparable"), detail: T("reason.unclear"))
        }
        return misleading(conditions, light: newest.light)
    }

    /// „Hell, Stufe 7 bis 9“: Wie weit die Leiste reicht, zeigt sie selbst darunter.
    static func todayShade(_ check: SmileCheck) -> SmileStory {
        let range: ClosedRange<Int> = check.shadeRange
        let group: String = T("group.\(ShadeScale.group(of: check.stage))")
        let title: String = range.count == 1 ? T("today.shade.one", group, range.lowerBound)
            : T("today.shade", group, range.lowerBound, range.upperBound)
        let hasPaper: Bool = check.analysis?.conditions.paper ?? true
        return SmileStory(title: title, detail: hasPaper ? T("today.shade.sub") : T("today.shade.noPaper"))
    }

    /// Unter den Fotos: welches Foto nicht zählt und was beim nächsten hilft.
    static func todayPoor(_ check: SmileCheck, calendar: Calendar = TextLanguage.calendar) -> SmileStory {
        let isToday: Bool = calendar.isDateInToday(check.date)
        let title: String = isToday ? T("today.poor.today") : T("today.poor.day", Day.long(check.date))
        guard let conditions = check.analysis?.conditions else { return SmileStory(title: title, detail: T("today.nonePoor.body")) }
        // Zu hell oder Zähne verdeckt: „Ans Fenster“ hilft da nicht. Was hilft, steht schon unter dem Titel.
        let steps: [Int] = RetakePlan.steps(conditions, light: check.light)
        let helpsWindow: Bool = steps.contains(1) && steps.first != 3
        return SmileStory(title: title, detail: helpsWindow ? T("today.nonePoor.body") : T("poor.why"))
    }
}

/// „Heute“ mit mindestens einem Foto.
struct TodayResult<Row: View>: View {
    @Environment(\.screenHeight) private var screenHeight
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Neueste zuerst.
    let checks: [SmileCheck]
    let comparable: [SmileCheck]
    /// Tag des nächsten Fotos; `nil` = heute.
    let nextDay: Date?
    /// Unten steht noch die Zeile zum Zahnarzt.
    let hasRow: Bool
    let onScan: () -> Void
    @ViewBuilder let row: Row

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isSmall: Bool { TodaySize.isSmall(screenHeight) }
    /// Bei größter Schrift fehlt der feste Knopf, der Ausschnitt ist also höher als bei `isSmall`.
    private var isTight: Bool { isSmall || (isLarge && TodaySize.isTight(screenHeight)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let newest = checks.first {
                if let poor = SmileStory.newestPoor(newest) {
                    poorPage(newest, story: poor)
                } else {
                    resultPage(newest)
                }
            }
            row.padding(.horizontal, Smile.margin).padding(.top, 14)
        }
        .padding(.bottom, 20)
    }

    // MARK: Das neueste Foto zählt

    @ViewBuilder
    private func resultPage(_ newest: SmileCheck) -> some View {
        heading(SmileStory.todayShade(newest))
        strip(newest, height: isLarge ? (isTight ? 84 : 104) : TodaySize.photo(screen: screenHeight, hasRow: hasRow))
            .padding(.top, isTight ? 8 : 16)
        BigLadder(range: newest.shadeRange, bar: isTight ? 40 : 52, isInside: true)
            .padding(.horizontal, Smile.margin)
            .padding(.top, isTight ? 8 : 12)
        if isLarge { actions }
        nextBlock
            .padding(.horizontal, Smile.margin)
            .padding(.top, isSmall ? 14 : 22)
    }

    private var nextBlock: some View {
        let next = TodayNext.make(counting: comparable.count, all: checks.count, nextDay: nextDay, comparison: SmileStory.overall(comparable))
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return VStack(alignment: .leading, spacing: 8) {
            layout {
                block(SmileStory(title: next.title, detail: next.detail), tone: Smile.ink)
                if let done = next.done { PhotoDots(done: done) }
            }
            if let due = next.due {
                Text(due).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
    }

    // MARK: Das neueste Foto zählt nicht

    @ViewBuilder
    private func poorPage(_ newest: SmileCheck, story: SmileStory) -> some View {
        heading(story)
        photos(newest).padding(.top, isSmall ? 8 : 16)
        if isLarge { actions }
        block(SmileStory.todayPoor(newest), tone: Smile.lamp)
            .padding(.horizontal, Smile.margin)
            .padding(.top, isSmall ? 10 : 20)
    }

    /// Oben das letzte Foto, das zählt (möglichst mit Blatt), darunter das neue. Zählt noch keines, steht das neue allein.
    @ViewBuilder
    private func photos(_ newest: SmileCheck) -> some View {
        if let good = Self.reference(comparable) {
            let height: CGFloat = isLarge ? 72 : TodaySize.pair(screen: screenHeight, hasRow: hasRow)
            VStack(spacing: isLarge ? 10 : 2) {
                strip(good, height: height)
                strip(newest, height: height)
            }
        } else {
            strip(newest, height: isLarge ? 104 : TodaySize.alone(screen: screenHeight, hasRow: hasRow))
        }
    }

    static func reference(_ comparable: [SmileCheck]) -> SmileCheck? {
        comparable.first { $0.analysis?.conditions.paper == true } ?? comparable.first
    }

    // MARK: Bausteine

    static func label(_ date: Date) -> String { TextLanguage.calendar.isDateInToday(date) ? T("tab.today") : Day.short(date) }

    private func strip(_ check: SmileCheck, height: CGFloat) -> some View {
        CheckStrip(check: check, height: height, label: Self.label(check.date))
    }

    private func heading(_ story: SmileStory) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if isSmall && !isLarge {
                titleLine(story.title, size: 30)
            } else if isLarge {
                // Lieber etwas kleiner in einer Zeile als „Stufe 7“ und „bis 9“ getrennt.
                ViewThatFits(in: .horizontal) {
                    titleLine(story.title, size: 48).lineLimit(1)
                    titleLine(story.title, size: 44).lineLimit(1)
                    TitleText(story.title)
                }
            } else {
                TitleText(story.title)
            }
            Text(story.detail).font(.body).foregroundStyle(Smile.mute)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Smile.margin)
        .padding(.top, 8)
    }

    private func titleLine(_ text: String, size: CGFloat) -> some View {
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.6)
            .foregroundStyle(Smile.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private func block(_ story: SmileStory, tone: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(story.title).font(.title3.weight(.semibold)).foregroundStyle(tone)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Text(story.detail).font(.body).foregroundStyle(Smile.mute)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Größte Schrift: Der Knopf steht gleich hinter dem Ergebnis und rollt mit.
    private var actions: some View {
        TodayActions(isDue: Self.isDue(checks, nextDay: nextDay), onScan: onScan)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 14)
    }

    /// Zählt das neueste Foto nicht, lohnt sich gleich ein neues, egal wann das nächste geplant ist.
    static func isDue(_ checks: [SmileCheck], nextDay: Date?) -> Bool {
        nextDay == nil || SmileStory.newestPoor(checks.first) != nil
    }
}

/// Hinweis und Foto-Knopf. Der Hinweis steht immer direkt über dem Knopf.
struct TodayActions: View {
    let isDue: Bool
    let onScan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("today.estimate")).font(.footnote).foregroundStyle(Smile.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Haptics.tap()
                onScan()
            } label: {
                CameraLabel(T("scan.button"))
            }
            .buttonStyle(PillStyle(isDue ? .main : .soft))
        }
    }
}

/// Vier Punkte bis zum Vergleich: gefüllt mit Haken = Foto zählt.
struct PhotoDots: View {
    let done: Int

    private let size: CGFloat = 24

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<ShadeTrend.photosForMeans, id: \.self) { index in dot(isDone: index < done) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ShadeTrend.tooEarly(max(ShadeTrend.photosForMeans - done, 1)).verdict)
    }

    private func dot(isDone: Bool) -> some View {
        ZStack {
            if isDone {
                Circle().fill(Smile.accent)
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Smile.onAccent)
            } else {
                Circle().strokeBorder(Smile.accent, lineWidth: 2)
            }
        }
        .frame(width: size, height: size)
    }
}
