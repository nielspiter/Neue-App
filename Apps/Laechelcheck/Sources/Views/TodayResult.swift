import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): oben das Urteil (die Farbstufe, ab vier zählenden Fotos der Vergleich), dann ein großes
// Foto mit der Farbleiste und ein kurzer Abschnitt. Die früheren Fotos stehen im Verlauf. Zählt das neueste Foto nicht,
// stehen stattdessen zwei Fotos untereinander: weißes Blatt gegen gelbes.

/// Höhe der Fotos: was neben Titel, Leiste und Text übrig bleibt (getestet). Gerollt wird nur, wenn mehr Text dasteht.
enum TodaySize {
    static func isSmall(_ screen: CGFloat) -> Bool { screen > 0 && screen < 540 }

    /// Platz für die Zeile zum Zahnarzt, damit sie im ersten Bild steht.
    private static func row(_ hasRow: Bool) -> CGFloat { hasRow ? 60 : 0 }

    /// Das große Foto füllt, was Titel, Leiste, Abstände und der Abschnitt darunter übrig lassen, aber nie so hoch, dass die Nase ins Bild rückt.
    /// Gemessen: iPhone Air 620, iPhone SE 457.
    static func photo(screen: CGFloat, hasRow: Bool, isComparing: Bool) -> CGFloat {
        let fixed: CGFloat = isSmall(screen) ? 194 : 242
        // Zwei Zeilen; sobald verglichen wird, dazu der nächste Termin und oben eine zweite Zeile unter dem Urteil.
        let next: CGFloat = isComparing ? 104 : 49
        let rest: CGFloat = screen - fixed - next - row(hasRow)
        return min(max(rest, 96), isSmall(screen) ? 210 : 284)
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

/// Die Texte über und unter dem Foto (getestet).
struct TodayNext: Equatable {
    /// Das Urteil ganz oben.
    let heading: SmileStory
    /// Der Abschnitt unter der Farbleiste.
    let below: SmileStory
    /// Wann das nächste Foto dran ist, wenn der Abschnitt schon die Farbstufe nennt.
    var due: String?

    /// - Parameters:
    ///   - shade: geschätzte Farbstufe des neuesten Fotos.
    ///   - nextDay: Tag des nächsten Fotos; `nil` = heute.
    ///   - comparison: Aussage über die Reihe, sobald es eine gibt.
    static func make(shade: SmileStory, counting: Int, nextDay: Date?, comparison: SmileStory?) -> TodayNext {
        let later: String? = nextDay.map { T("today.photo.next", Day.full($0)) }
        if counting >= ShadeTrend.photosForMeans, let comparison {
            return TodayNext(heading: comparison, below: shade, due: later ?? T("today.photo.due"))
        }
        let missing: Int = max(ShadeTrend.photosForMeans - counting, 1)
        let title: String = missing == 1 ? T("today.missing.one") : T("today.missing.many", missing)
        return TodayNext(heading: shade, below: SmileStory(title: title, detail: later ?? T("today.next.number", counting + 1)))
    }

    /// „Foto 4 machen“: nur, wenn heute genau dieses Foto der Reihe dran ist. Nach einem Foto, das nicht zählt, und sobald
    /// verglichen wird, nennt die Seite keine Nummer, also auch der Knopf nicht.
    static func dueNumber(counting: Int, newestCounts: Bool, nextDay: Date?) -> Int? {
        nextDay == nil && newestCounts && counting < ShadeTrend.photosForMeans ? counting + 1 : nil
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
        .padding(.bottom, 16)
    }

    // MARK: Das neueste Foto zählt

    @ViewBuilder
    private func resultPage(_ newest: SmileCheck) -> some View {
        let isComparing: Bool = comparable.count >= ShadeTrend.photosForMeans
        let fitting: CGFloat = TodaySize.photo(screen: screenHeight, hasRow: hasRow, isComparing: isComparing)
        let next = TodayNext.make(shade: SmileStory.todayShade(newest), counting: comparable.count, nextDay: nextDay,
                                  comparison: SmileStory.overall(comparable))
        heading(next.heading)
        strip(newest, height: isLarge ? (isTight ? 84 : 104) : fitting, isClose: true)
            .padding(.top, isTight ? 8 : 16)
        BigLadder(range: newest.shadeRange, bar: isTight ? 40 : 60, isInside: true)
            .padding(.horizontal, Smile.margin)
            .padding(.top, isTight ? 8 : 12)
        if isLarge { actions }
        nextBlock(next)
            .padding(.horizontal, Smile.margin)
            .padding(.top, isSmall ? 14 : 22)
    }

    private func nextBlock(_ next: TodayNext) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            block(next.below, tone: Smile.ink, detailTone: next.due == nil ? Smile.ink : Smile.mute)
            if let due = next.due {
                Text(due).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
        .accessibilityElement(children: .combine)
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

    static func label(_ date: Date) -> String { TextLanguage.calendar.isDateInToday(date) ? T("tab.today") : Day.mini(date) }

    /// Zählt das neueste Foto nicht, geht es um das Blatt (weiß gegen gelb): Dort bleibt es breit im Bild.
    private func strip(_ check: SmileCheck, height: CGFloat, isClose: Bool = false) -> some View {
        CheckStrip(check: check, height: height, label: Self.label(check.date), hasCornerDate: true, isClose: isClose)
    }

    private func heading(_ story: SmileStory) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if isSmall && !isLarge {
                titleLine(story.title, size: 30)
            } else if typeSize <= .large {
                // „Kein sicherer Unterschied“ bleibt auch auf schmaleren iPhones in einer Zeile.
                ViewThatFits(in: .horizontal) {
                    TitleText(story.title).lineLimit(1)
                    titleLine(story.title, size: 32).lineLimit(1)
                    TitleText(story.title)
                }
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

    private func block(_ story: SmileStory, tone: Color, detailTone: Color = Smile.mute) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(story.title).font(.title3.weight(.semibold)).foregroundStyle(tone)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Text(story.detail).font(.body).foregroundStyle(detailTone)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Größte Schrift: Der Knopf steht gleich hinter dem Ergebnis und rollt mit.
    private var actions: some View {
        TodayActions(isDue: Self.isDue(checks, nextDay: nextDay), number: Self.dueNumber(checks, comparable: comparable, nextDay: nextDay),
                     onScan: onScan)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 14)
    }

    /// Zählt das neueste Foto nicht, lohnt sich gleich ein neues, egal wann das nächste geplant ist.
    static func isDue(_ checks: [SmileCheck], nextDay: Date?) -> Bool {
        nextDay == nil || SmileStory.newestPoor(checks.first) != nil
    }

    /// Nummer des Fotos, das heute dran ist, für den Knopf.
    static func dueNumber(_ checks: [SmileCheck], comparable: [SmileCheck], nextDay: Date?) -> Int? {
        TodayNext.dueNumber(counting: comparable.count, newestCounts: SmileStory.newestPoor(checks.first) == nil, nextDay: nextDay)
    }
}

/// Hinweis und Foto-Knopf. Der Hinweis steht immer direkt über dem Knopf.
struct TodayActions: View {
    let isDue: Bool
    /// „Foto 4 machen“; `nil` = „Foto machen“.
    let number: Int?
    let onScan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("today.estimate")).font(.footnote).foregroundStyle(Smile.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Haptics.tap()
                onScan()
            } label: {
                CameraLabel(number.map { T("scan.button.number", $0) } ?? T("scan.button"))
            }
            .buttonStyle(PillStyle(isDue ? .main : .soft))
        }
    }
}
