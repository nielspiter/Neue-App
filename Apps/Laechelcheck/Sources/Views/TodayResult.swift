import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): oben das Urteil (die Farbstufe, ab vier zählenden Fotos der Vergleich), dann ein großes
// Foto mit der Farbleiste; die Stufen stehen nur auf der Leiste. Beim Vergleich stehen dort zwei Fotos Kante an Kante, die Schneidezähne gleich groß
// und auf gleicher Höhe (`PhotoPair`). Bis dahin sagt eine Zeile darunter, wie viele Fotos fehlen. Zählt das neueste Foto nicht, stehen stattdessen zwei Fotos untereinander: weißes Blatt gegen gelbes.

/// Höhe der Fotos: was neben Titel, Leiste und Text übrig bleibt (getestet). Gerollt wird nur, wenn mehr Text dasteht.
enum TodaySize {
    static func isSmall(_ screen: CGFloat) -> Bool { screen > 0 && screen < 540 }

    /// Platz für die Zeile zum Zahnarzt, damit sie im ersten Bild steht.
    private static func row(_ hasRow: Bool) -> CGFloat { hasRow ? 60 : 0 }

    /// Zwei Fotos nebeneinander, sobald verglichen wird: links das frühere, rechts das neueste, je so hoch. Darunter steht der Tag.
    /// Höher würden sie nicht: Mehr Kinn hilft beim Vergleichen nicht.
    /// - Parameter isOneLine: Unter dem Urteil steht nur „seit …“, nicht auch, wie geschätzt wurde.
    /// - Parameter hasNote: Unter der Leiste steht noch, dass das Blatt fehlt.
    static func compared(screen: CGFloat, hasRow: Bool, isOneLine: Bool, hasNote: Bool = false) -> CGFloat {
        let fixed: CGFloat = isSmall(screen) ? 194 : 242
        let texts: CGFloat = 24 + pairDate + (isOneLine ? 0 : 24) + (hasNote ? 44 : 0)
        let dentist: CGFloat = isPacked(screen: screen, hasRow: hasRow) ? 38 : row(hasRow)
        return min(max(screen - fixed - texts - dentist, 96), 200)
    }

    /// Zeile mit dem Tag unter jedem der beiden Fotos samt Abstand.
    static let pairDate: CGFloat = 26

    /// Weiß zwischen zwei Fotos nebeneinander: Kante an Kante, aber klar zwei Fotos.
    static let pairGap: CGFloat = 2

    /// Kleines iPhone mit Zahnarzt-Zeile: engere Abstände, damit die Lippen im großen Foto ganz bleiben.
    static func isPacked(screen: CGFloat, hasRow: Bool) -> Bool { isSmall(screen) && hasRow }

    /// Das große Foto füllt, was Titel, Leiste, Abstände und der Abschnitt darunter übrig lassen, aber nie so hoch, dass die Nase ins Bild rückt.
    /// Gemessen: iPhone Air 620, iPhone SE 457.
    static func photo(screen: CGFloat, hasRow: Bool, isComparing: Bool) -> CGFloat {
        let fixed: CGFloat = isSmall(screen) ? 194 : 242
        // Wie viele Fotos fehlen, der nächste Termin und Weiß darum; sobald verglichen wird, Farbstufe, nächster Termin und oben eine zweite Zeile unter dem Urteil.
        let next: CGFloat = isComparing ? 104 : 74
        let dentist: CGFloat = isPacked(screen: screen, hasRow: hasRow) ? 38 : row(hasRow)
        let rest: CGFloat = screen - fixed - next - dentist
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
    /// Überschrift unter der Farbleiste.
    let title: String
    /// Zeile darunter, sobald verglichen wird.
    var detail: String?
    /// Wann das nächste Foto dran ist. Bis zum Vergleich `nil`, wenn es heute ist: Das sagt schon der Knopf.
    var due: String?

    /// - Parameters:
    ///   - shade: geschätzte Farbstufe des neuesten Fotos.
    ///   - nextDay: Tag des nächsten Fotos; `nil` = heute.
    ///   - comparison: Aussage über die Reihe, sobald es eine gibt.
    static func make(shade: SmileStory, counting: Int, nextDay: Date?, comparison: SmileStory?) -> TodayNext {
        if counting >= ShadeTrend.photosForMeans, let comparison {
            let due: String = nextDay.map { T("today.photo.next", Day.full($0)) } ?? T("today.photo.due")
            return TodayNext(heading: comparison, title: shade.title, detail: shade.detail, due: due)
        }
        let missing: Int = max(ShadeTrend.photosForMeans - counting, 1)
        let title: String = missing == 1 ? T("today.missing.one") : T("today.missing.many", missing)
        return TodayNext(heading: shade, title: title, due: nextDay.map { T("today.photo.next", Day.full($0)) })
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

    /// „Hell“: Die Spanne von Stufe 7 bis 9 steht mit ihren Zahlen nur auf der Leiste.
    static func todayShade(_ check: SmileCheck) -> SmileStory {
        let title: String = T("group.\(ShadeScale.group(of: check.stage))")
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
    private var isPacked: Bool { !isLarge && TodaySize.isPacked(screen: screenHeight, hasRow: hasRow) }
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
            row.padding(.horizontal, Smile.margin).padding(.top, isPacked ? 10 : 14)
        }
        .padding(.bottom, isPacked ? 6 : 16)
    }

    // MARK: Das neueste Foto zählt

    @ViewBuilder
    private func resultPage(_ newest: SmileCheck) -> some View {
        let isComparing: Bool = comparable.count >= ShadeTrend.photosForMeans
        let earlier: SmileCheck? = isComparing ? Self.earlier(comparable) : nil
        let fitting: CGFloat = TodaySize.photo(screen: screenHeight, hasRow: hasRow, isComparing: isComparing)
        let pairHeight: CGFloat = TodaySize.compared(screen: screenHeight, hasRow: hasRow, isOneLine: Self.isOneLine(comparable),
                                                     hasNote: Self.pairNote(SmileStory.todayShade(newest).detail) != nil)
        let next = TodayNext.make(shade: SmileStory.todayShade(newest), counting: comparable.count, nextDay: nextDay,
                                  comparison: SmileStory.overall(comparable))
        heading(next.heading)
        Group {
            if let earlier {
                PhotoPair(before: earlier, after: newest, height: isLarge ? (isTight ? 120 : 160) : pairHeight)
            } else {
                strip(newest, height: isLarge ? (isTight ? 84 : 104) : fitting, isClose: true)
            }
        }
        .padding(.top, isTight ? 8 : 16)
        if let earlier {
            Text(Self.ladderTitle(earlier, newest)).font(.subheadline.weight(.semibold)).foregroundStyle(Smile.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Smile.margin)
                .padding(.top, isTight ? 8 : 12)
        }
        BigLadder(range: newest.shadeRange, bar: isTight ? 40 : 60, isInside: true)
            .padding(.horizontal, Smile.margin)
            .padding(.top, earlier != nil ? 6 : (isTight ? 8 : 12))
        if isLarge { actions }
        nextBlock(next, hasPair: earlier != nil)
            .padding(.horizontal, Smile.margin)
            .padding(.top, isPacked ? 12 : (isSmall ? 20 : 26))
    }

    @ViewBuilder
    private func nextBlock(_ next: TodayNext, hasPair: Bool) -> some View {
        if hasPair {
            // Die Stufen stehen auf der Leiste, der Termin am Knopf. Hier nur noch, wenn die Schätzung ungenauer ist.
            if let note = Self.pairNote(next.detail) {
                Text(note).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else if let detail = next.detail {
            VStack(alignment: .leading, spacing: 10) {
                block(SmileStory(title: next.title, detail: detail), tone: Smile.ink)
                if let due = next.due {
                    Text(due).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
            }
            .accessibilityElement(children: .combine)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                rowTitle(next.title)
                if let due = next.due {
                    Text(due).font(.body).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// Das Foto, mit dem der Vergleich beginnt: dasselbe wie im Datum unter dem Urteil. `nil`, wenn es kein Bild mehr hat.
    static func earlier(_ comparable: [SmileCheck]) -> SmileCheck? {
        guard let start = SmileStory.start(comparable), let newest = comparable.first, start.id != newest.id else { return nil }
        return start.isGone || start.photo == nil ? nil : start
    }

    /// Über der Leiste: Haben beide Fotos dieselbe Spanne, gilt sie für beide und steht nur dort.
    static func ladderTitle(_ before: SmileCheck, _ after: SmileCheck) -> String {
        before.shadeRange == after.shadeRange ? T("today.shade.both") : T("today.shade.new")
    }

    /// Dass geschätzt ist, steht schon über der Leiste. Fehlt das Blatt, steht das noch darunter.
    static func pairNote(_ detail: String?) -> String? { detail == T("today.shade.sub") ? nil : detail }

    /// Wann das nächste Foto dran ist, am Knopf: nur wenn zwei Fotos verglichen werden. Sonst sagt es der Text darüber.
    static func dueLine(_ checks: [SmileCheck], comparable: [SmileCheck], nextDay: Date?) -> String? {
        guard SmileStory.newestPoor(checks.first) == nil, comparable.count >= ShadeTrend.photosForMeans, earlier(comparable) != nil else { return nil }
        return nextDay.map { T("today.photo.next", Day.full($0)) } ?? T("today.photo.due")
    }

    /// Ohne sicheren Unterschied steht unter dem Urteil nur der Tag.
    static func isOneLine(_ comparable: [SmileCheck]) -> Bool {
        guard let trend = SmileStory.comparison(comparable)?.trend else { return false }
        if case .withinNoise = trend { return true }
        return false
    }

    /// Bei üblicher Schrift immer eine Zeile (Polnisch auf dem iPhone SE etwas kleiner), sonst rutscht der Termin unter den Hinweis.
    private func rowTitle(_ text: String) -> some View {
        let isOneLine: Bool = typeSize <= .large
        return Text(text).font(.title3.weight(.semibold)).foregroundStyle(Smile.ink)
            .lineLimit(isOneLine ? 1 : nil)
            .minimumScaleFactor(isOneLine ? 0.8 : 1)
            .fixedSize(horizontal: false, vertical: !isOneLine)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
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
        TodayActions(isDue: Self.isDue(checks, nextDay: nextDay), number: Self.dueNumber(checks, comparable: comparable, nextDay: nextDay),
                     due: Self.dueLine(checks, comparable: comparable, nextDay: nextDay), onScan: onScan)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 14 - TodayActions.lift)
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
    /// „Nächstes Foto: Samstag, 9. Januar“, direkt unter dem Knopf: Der Hinweis bleibt direkt darüber.
    var due: String?
    let onScan: () -> Void
    static let lift: CGFloat = 8

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("today.estimate")).font(.footnote).foregroundStyle(Smile.ink)
                .fixedSize(horizontal: false, vertical: true)
                // Abstand zum Knopf; über dem Hinweis wird er eingespart (`lift`), damit das Foto gleich groß bleibt.
                .padding(.bottom, Self.lift)
            Button {
                Haptics.tap()
                onScan()
            } label: {
                CameraLabel(number.map { T("scan.button.number", $0) } ?? T("scan.button"))
            }
            .buttonStyle(PillStyle(isDue ? .main : .line))
            if let due {
                Text(due).font(.subheadline).foregroundStyle(Smile.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

/// Was verglichen wird: links das frühere Foto, rechts das neueste, Kante an Kante. Beide zeigen denselben Ausschnitt der Schneidezähne, gleich groß
/// und auf gleicher Höhe (`PairPlacement`). Die Farben bleiben, wie sie fotografiert wurden. Der Tag steht darunter und verdeckt nichts.
struct PhotoPair: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let before: SmileCheck
    let after: SmileCheck
    /// Höhe jedes Fotos.
    let height: CGFloat
    @State private var old: SmilePicture?
    @State private var new: SmilePicture?

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var oldPicture: SmilePicture? { SmileAlbum.cached(before.id.uuidString) ?? old }
    private var newPicture: SmilePicture? { SmileAlbum.cached(after.id.uuidString) ?? new }

    /// Gerade gelöscht: Bis die Liste ohne das Foto dasteht, bleibt nur der Platz.
    var body: some View {
        if before.isGone || after.isGone {
            Color.clear.frame(height: height + TodaySize.pairDate)
        } else {
            pair
        }
    }

    private var pair: some View {
        HStack(alignment: .top, spacing: TodaySize.pairGap) {
            side(before, isOld: true)
            side(after, isOld: false)
        }
        .task(id: before.id) { await SmileAlbum.load(before, hasPreview: true) { old = $0 } }
        .task(id: after.id) { await SmileAlbum.load(after, hasPreview: true) { new = $0 } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([spoken(before), spoken(after)].joined(separator: ". "))
    }

    /// „Stufe 7 bis 9“
    static func stage(_ check: SmileCheck) -> String {
        let range: ClosedRange<Int> = check.shadeRange
        return range.count == 1 ? T("history.step", range.lowerBound) : T("strip.a11y.range", range.lowerBound, range.upperBound)
    }

    /// „5. Dez.“, und nur wenn sich die Spannen unterscheiden auch „Stufe 8 bis 10“: Dieselbe Spanne steht schon auf der Leiste.
    static func label(_ check: SmileCheck, other: SmileCheck) -> String {
        let day: String = TodayResult<EmptyView>.label(check.date)
        return check.shadeRange == other.shadeRange ? day : day + " · " + stage(check)
    }

    private func side(_ check: SmileCheck, isOld: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in photo(isOld: isOld, strip: geo.size) }
                .frame(height: height)
                .frame(maxWidth: .infinity)
                .background(Smile.soft)
                .clipped()
            Text(Self.label(check, other: isOld ? after : before))
                .font(.subheadline.weight(.semibold)).foregroundStyle(Smile.ink)
                .lineLimit(isLarge ? 3 : 1).minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.leading, isOld ? Smile.margin : 10)
                .padding(.trailing, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Erst wenn beide da sind: Die Lage des einen hängt vom anderen ab.
    @ViewBuilder
    private func photo(isOld: Bool, strip: CGSize) -> some View {
        if let oldPicture, let newPicture, strip.width > 0 {
            let place = PairPlacement(old: oldPicture, new: newPicture, strip: strip, isClose: true)
            let picture: SmilePicture = isOld ? oldPicture : newPicture
            let size: CGSize = isOld ? place.oldSize : place.newSize
            Color.clear
                .overlay(alignment: .topLeading) {
                    Image(uiImage: picture.image)
                        .resizable()
                        .frame(width: size.width, height: size.height)
                        .scaleEffect(x: picture.look.isMirrored ? -1 : 1, y: 1)
                        .transformEffect(isOld ? place.old : place.new)
                }
                .clipped()
                .allowsHitTesting(false)
        }
    }

    /// Tag und geschätzte Spanne.
    private func spoken(_ check: SmileCheck) -> String {
        return [Day.long(check.date), Self.stage(check)].joined(separator: ", ")
    }
}
