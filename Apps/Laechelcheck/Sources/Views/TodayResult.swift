import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): oben randlos das Foto bis unter die Uhr, direkt darunter das Ergebnis mit der Farbleiste,
// dann eine Zeile mit der Reihe der Fotos und dem Platz für das nächste. Ab vier zählenden Fotos stehen oben zwei breite Fotos untereinander, die
// Zahnreihen gleich groß und an gleicher Stelle (`PhotoPair`). Zählt das neueste Foto nicht, stehen dort zwei untereinander: weißes Blatt
// gegen gelbes. Die Platzrechnung steht in `LeadScreen`.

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

    /// „Hell, Stufe 7 bis 9“, dieselben Zahlen wie auf der Leiste.
    static func todayShade(_ check: SmileCheck) -> SmileStory {
        let word: String = T("group.\(ShadeScale.group(of: check.stage))")
        let range: ClosedRange<Int> = check.shadeRange
        let title: String = range.count == 1 ? T("today.shade.one", word, range.lowerBound)
            : T("today.shade.range", word, range.lowerBound, range.upperBound)
        let hasPaper: Bool = check.analysis?.conditions.paper ?? true
        return SmileStory(title: title, detail: hasPaper ? T("today.shade.sub") : T("today.shade.noPaper"))
    }

}

/// Das neueste Foto zählt nicht: ein Titel, eine Erklärung, ein Rat (getestet). Ohne Vorwissen verständlich; welches Blatt gemeint ist, steht
/// im Foto (`PaperName`).
struct PoorText: Equatable {
    let title: String
    let why: String
    /// `nil`, wenn die Erklärung schon sagt, was hilft.
    let advice: String?

    static func make(_ check: SmileCheck, story: SmileStory) -> PoorText {
        let out: String = T("today.poor.out")
        guard let conditions = check.analysis?.conditions else {
            return PoorText(title: story.title, why: out, advice: T("today.poor.paperTip"))
        }
        // Zu hell geht vor: „Ans Fenster, ohne Lampe“ wäre dann der falsche Rat, auch wenn zusätzlich ein Farbstich gemessen wurde.
        if conditions.paper, conditions.lighting == "too_bright", check.light?.cast == .warm || check.light?.cast == .cool {
            return PoorText(title: story.title, why: out + " " + T("cond.lighting.too_bright"), advice: nil)
        }
        // Gelb oder bläulich nur, wenn das iPhone es am Blatt gemessen hat.
        if conditions.paper, check.light?.cast == .warm {
            return PoorText(title: story.title, why: T("today.poor.warm"), advice: T("today.poor.windowTip"))
        }
        if conditions.paper, check.light?.cast == .cool {
            return PoorText(title: story.title, why: T("today.poor.cool"), advice: T("today.poor.windowTip"))
        }
        // Hier ist die Zeile selbst schon der Rat.
        if story.detail == T("cond.view.d") { return PoorText(title: story.title, why: out, advice: story.detail) }
        // Zu hell: „Ans Fenster“ wäre der falsche Rat. Was hilft, steht in der Erklärung.
        let helpsWindow: Bool = RetakePlan.steps(conditions, light: check.light).contains(1)
        let tip: String = conditions.paper ? T("today.poor.windowTip") : T("today.poor.paperTip")
        return PoorText(title: story.title, why: out + " " + story.detail, advice: helpsWindow ? tip : nil)
    }
}

/// „Heute“ mit mindestens einem Foto.
struct TodayResult<More: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Neueste zuerst.
    let checks: [SmileCheck]
    let comparable: [SmileCheck]
    /// Tag des nächsten Fotos; `nil` = heute.
    let nextDay: Date?
    /// Unten steht noch die Zeile zum Zahnarzt.
    let hasRow: Bool
    let onScan: () -> Void
    @ViewBuilder let row: More

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isComparing: Bool { comparable.count >= ShadeTrend.photosForMeans }

    var body: some View {
        if let newest = checks.first {
            if let poor = SmileStory.newestPoor(newest) {
                poorPage(newest, story: poor)
            } else {
                resultPage(newest)
            }
        }
    }

    // MARK: Das neueste Foto zählt

    private func resultPage(_ newest: SmileCheck) -> some View {
        let earlier: SmileCheck? = isComparing ? Self.earlier(comparable) : nil
        let next = TodayNext.make(shade: SmileStory.todayShade(newest), counting: comparable.count, nextDay: nextDay,
                                  comparison: SmileStory.overall(comparable))
        return PhotoLeadPage(kind: earlier == nil ? .single : .pair) { slot in
            resultPhoto(newest, earlier: earlier, slot: slot)
        } main: { screen in
            resultText(newest, earlier: earlier, heading: next.heading, screen: screen)
        } row: { screen in
            nextBlock(next, screen: screen)
        } more: { _ in
            dentist
        }
    }

    @ViewBuilder
    private func resultPhoto(_ newest: SmileCheck, earlier: SmileCheck?, slot: LeadSlot) -> some View {
        if let earlier {
            PhotoPair(before: earlier, after: newest, height: slot.screen.stacked(slot.height).bottom, clock: slot.screen.clock,
                      isUnderClock: slot.isUnderClock)
        } else {
            CheckHero(check: newest, height: slot.height, clock: slot.screen.clock, isUnderClock: slot.isUnderClock, label: Self.label(newest.date),
                      stage: PhotoPair.mark(newest, framed: newest.shadeRange))
                .id(newest.persistentModelID)
        }
    }

    @ViewBuilder
    private func resultText(_ newest: SmileCheck, earlier: SmileCheck?, heading story: SmileStory, screen: LeadScreen) -> some View {
        heading(earlier == nil ? story : Self.pairStory(story, since: SmileStory.start(comparable)?.date), screen: screen)
        // Zwei Fotos und größte Schrift: Der Knopf steht schon hinter dem Urteil, damit er im ersten Bild bleibt.
        if isLarge, earlier != nil { actions }
        if isComparing, let title = Self.ladderTitle(earlier, newest) {
            Text(title)
                .font(.subheadline.weight(.semibold)).foregroundStyle(Smile.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Smile.margin)
                .padding(.top, screen.isSmall ? 10 : 16)
        }
        BigLadder(range: newest.shadeRange, bar: screen.isSmall ? 36 : (screen.isTall ? 54 : 44), isInside: true)
            .padding(.horizontal, Smile.margin)
            .padding(.top, isComparing ? (screen.isSmall ? 12 : 18) : (screen.isSmall ? 6 : 12))
        if isLarge, earlier == nil { actions }
    }

    /// Bis zum Vergleich die Reihe der Fotos; danach, wann das nächste dran ist, und ob das Blatt fehlte.
    @ViewBuilder
    private func nextBlock(_ next: TodayNext, screen: LeadScreen) -> some View {
        let gap: CGFloat = screen.isSmall ? 8 : (screen.isTall ? 18 : 14)
        VStack(alignment: .leading, spacing: gap) {
            if let detail = next.detail {
                // Direkt bei der Leiste, ohne Linie.
                VStack(alignment: .leading, spacing: 4) {
                    if let due = next.due { line(due, font: .subheadline, color: Smile.ink) }
                    if let note = Self.pairNote(detail) { line(note, font: .subheadline, color: Smile.mute) }
                }
                .accessibilityElement(children: .combine)
            } else {
                Rule()
                SeriesRow(photos: Array(comparable.prefix(ShadeTrend.photosForMeans - 1).reversed()), title: next.title, due: next.due,
                          day: nextDay.map { Day.mini($0) } ?? T("tab.today"), onScan: onScan)
            }
        }
        .padding(.horizontal, Smile.margin)
        .padding(.top, next.detail == nil ? gap : (screen.isSmall ? 12 : 18))
        .padding(.bottom, screen.isSmall ? 10 : 16)
    }

    private func line(_ text: String, font: Font, color: Color) -> some View {
        Text(text).font(font).foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var dentist: some View {
        if hasRow { row.padding(.horizontal, Smile.margin).padding(.bottom, 12) }
    }

    /// Das Foto, mit dem der Vergleich beginnt: dasselbe wie im Datum unter dem Urteil. `nil`, wenn es kein Bild mehr hat.
    static func earlier(_ comparable: [SmileCheck]) -> SmileCheck? {
        guard let start = SmileStory.start(comparable), let newest = comparable.first, start.id != newest.id else { return nil }
        return start.isGone || start.photo == nil ? nil : start
    }

    /// Über der Leiste nur, was Schilder und Titel nicht schon sagen: Haben beide Fotos dieselbe Spanne, tragen beide Schilder denselben
    /// Rahmen wie die Leiste, und es steht nichts da.
    static func ladderTitle(_ before: SmileCheck?, _ after: SmileCheck) -> String? {
        guard let before else { return T("today.shade.sub") }
        return before.shadeRange == after.shadeRange ? nil : T("today.shade.new")
    }

    /// „seit 5. Dezember 2026, Zahnfarbe geschätzt“ in einer Zeile. Andere Aussagen sagen selbst, dass geschätzt ist.
    static func pairStory(_ story: SmileStory, since date: Date?) -> SmileStory {
        guard let date, story.detail == T("story.since", Day.long(date)) else { return story }
        return SmileStory(title: story.title, detail: T("today.pair.sub", story.detail))
    }

    /// Dass geschätzt ist, steht schon unter dem Titel. Fehlt das Blatt, steht das noch darunter.
    static func pairNote(_ detail: String?) -> String? { detail == T("today.shade.sub") ? nil : detail }

    // MARK: Das neueste Foto zählt nicht

    /// Oben das letzte Foto, das zählt (möglichst mit Blatt), darunter das neue. Zählt noch keines, steht das neue allein.
    private func poorPage(_ newest: SmileCheck, story: SmileStory) -> some View {
        let good: SmileCheck? = Self.reference(comparable)
        let text: PoorText = PoorText.make(newest, story: story)
        return PhotoLeadPage(kind: good == nil ? .paper : .stacked) { slot in
            poorPhotos(newest, good: good, slot: slot)
        } main: { screen in
            LeadTitle(text: text.title, isSmall: screen.isSmall)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Smile.margin)
                .padding(.top, screen.isSmall ? 12 : 18)
            plain(text.why, weight: .regular)
                .padding(.top, 6)
            if isLarge { actions }
        } row: { screen in
            if let advice = text.advice { plain(advice, weight: .semibold).padding(.top, screen.isSmall ? 8 : 12) }
            Color.clear.frame(height: 16)
        } more: { _ in
            dentist
        }
    }

    @ViewBuilder
    private func poorPhotos(_ newest: SmileCheck, good: SmileCheck?, slot: LeadSlot) -> some View {
        let clock: CGFloat = slot.screen.clock
        if let good {
            let heights = slot.screen.stacked(slot.height)
            StackedPhotos(topLabel: Self.label(good.date), bottomLabel: Self.label(newest.date), height: heights.bottom) {
                CheckHero(check: good, height: heights.top, style: .paper, clock: clock, isUnderClock: slot.isUnderClock,
                          namesPaper: Self.hasPaper(good))
                    .id(good.persistentModelID)
            } bottom: {
                CheckHero(check: newest, height: heights.bottom, style: .paper, namesPaper: Self.hasPaper(newest))
                    .id(newest.persistentModelID)
            }
        } else {
            CheckHero(check: newest, height: slot.height, style: .alone, clock: clock, isUnderClock: slot.isUnderClock, label: Self.label(newest.date),
                      namesPaper: Self.hasPaper(newest))
                .id(newest.persistentModelID)
        }
    }

    private static func hasPaper(_ check: SmileCheck) -> Bool { check.analysis?.conditions.paper == true }

    static func reference(_ comparable: [SmileCheck]) -> SmileCheck? {
        comparable.first { $0.analysis?.conditions.paper == true } ?? comparable.first
    }

    // MARK: Bausteine

    static func label(_ date: Date) -> String { TextLanguage.calendar.isDateInToday(date) ? T("tab.today") : Day.mini(date) }

    private func heading(_ story: SmileStory, screen: LeadScreen) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            LeadTitle(text: story.title, isSmall: screen.isSmall)
            Text(story.detail).font(.subheadline).foregroundStyle(Smile.mute)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Smile.margin)
        .padding(.top, screen.isSmall ? 10 : 16)
    }

    /// Erklärung und Rat in derselben Schrift; der Rat kräftiger.
    private func plain(_ text: String, weight: Font.Weight) -> some View {
        Text(text).font(.body.weight(weight)).foregroundStyle(Smile.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Smile.margin)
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

/// Titel der neuen Gestaltung: eine Zeile, lieber etwas kleiner als „Stufe 7“ und „bis 9“ getrennt. Nur sehr lange Titel brechen um.
struct LeadTitle: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String
    let isSmall: Bool

    /// Erst groß, dann kleiner; die mittlere Größe gilt auch für zwei Zeilen.
    static func sizes(isSmall: Bool, typeSize: DynamicTypeSize) -> [CGFloat] {
        if typeSize.isAccessibilitySize { return [46, 40, 36] }
        if typeSize > .large { return [38, 34, 30] }
        return isSmall ? [28, 26, 24] : [32, 29, 26]
    }

    var body: some View {
        let sizes: [CGFloat] = Self.sizes(isSmall: isSmall, typeSize: typeSize)
        ViewThatFits(in: .horizontal) {
            line(sizes[0]).lineLimit(1)
            line(sizes[1]).lineLimit(1)
            line(sizes[2]).lineLimit(1)
            line(sizes[1])
        }
    }

    private func line(_ size: CGFloat) -> some View {
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.6)
            .foregroundStyle(Smile.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Foto-Knopf und Hinweis. Der Hinweis steht immer direkt darunter, auch bei größter Schrift.
struct TodayActions: View {
    let isDue: Bool
    /// „Foto 4 machen“; `nil` = „Foto machen“.
    let number: Int?
    let onScan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                Haptics.tap()
                onScan()
            } label: {
                CameraLabel(number.map { T("scan.button.number", $0) } ?? T("scan.button"))
            }
            .buttonStyle(PillStyle(isDue ? .main : .line))
            Text(T("today.estimate")).font(.footnote).foregroundStyle(Smile.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }
}

/// Die Reihe bis zum Vergleich in einer Zeile: die Fotos, die zählen, klein mit Datum, der gestrichelte Platz für das nächste und was noch fehlt.
struct SeriesRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Älteste zuerst, höchstens drei.
    let photos: [SmileCheck]
    /// „Noch 1 gutes Foto bis zum Vergleich“
    let title: String
    /// „Nächstes Foto: Samstag, 9. Januar“, nur vorgelesen: Zu sehen ist der Tag unter dem Platz.
    let due: String?
    /// „Heute“ oder „9. Jan.“
    let day: String
    let onScan: () -> Void

    nonisolated static let spacing: CGFloat = 6
    nonisolated static let textGap: CGFloat = 12
    nonisolated static let slotWidth: CGFloat = 52

    /// Breite, die neben `photos` Fotos und dem freien Platz für den Text bleibt (getestet).
    nonisolated static func textWidth(row: CGFloat, photos: Int) -> CGFloat {
        row - CGFloat(photos + 1) * slotWidth - CGFloat(photos) * spacing - textGap
    }

    /// Bei größerer Schrift steht der Text über den Fotos.
    private var isStacked: Bool { typeSize > .large }
    private var width: CGFloat { typeSize.isAccessibilitySize ? 72 : Self.slotWidth }
    private var height: CGFloat { typeSize.isAccessibilitySize ? 56 : 40 }

    var body: some View {
        let layout = isStacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: Self.textGap))
        layout {
            if isStacked { text }
            series
            if !isStacked { text }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var text: some View {
        Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Smile.ink)
            .lineLimit(isStacked ? nil : 4)
            .minimumScaleFactor(isStacked ? 1 : 0.75)
            .fixedSize(horizontal: false, vertical: isStacked)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var series: some View {
        HStack(alignment: .top, spacing: Self.spacing) {
            ForEach(photos, id: \.persistentModelID) { check in
                VStack(spacing: 3) {
                    CheckHero(check: check, height: height).frame(width: width)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    date(check.isGone ? "" : TodayResult<EmptyView>.label(check.date), isNext: false)
                }
            }
            next
        }
        .fixedSize()
    }

    /// Ein Tipp auf das Plus öffnet dieselbe Kamera wie der Hauptknopf.
    private var next: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "plus").font(.system(size: 18, weight: .semibold)).foregroundStyle(Smile.accent)
                    .frame(width: width, height: height)
                    .overlay {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Smile.accent, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    }
                date(day, isNext: true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func date(_ text: String, isNext: Bool) -> some View {
        Text(text).font(.caption.weight(isNext ? .semibold : .regular)).foregroundStyle(Smile.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(width: width)
    }

    /// Was fehlt, die Tage der Fotos und wann das nächste dran ist.
    private var spoken: String {
        let days: [String] = photos.filter { !$0.isGone }.map { Day.long($0.date) }
        return [title, days.joined(separator: ", "), due ?? T("today.photo.due")].filter { !$0.isEmpty }.joined(separator: ". ")
    }
}

/// Was verglichen wird: oben das frühere Foto bis unter die Uhr, darunter das neueste, randlos mit schmaler Fuge. Beide zeigen denselben
/// Ausschnitt mit der ganzen Zahnreihe, gleich groß und an gleicher Stelle (`PairPlacement`). Die Farben der Zähne bleiben, wie sie
/// fotografiert wurden. Das Schild nennt Tag und geschätzte Stufe.
struct PhotoPair: View {
    let before: SmileCheck
    let after: SmileCheck
    /// Sichtbare Höhe jedes Fotos; das obere füllt zusätzlich den Streifen hinter der Uhr.
    let height: CGFloat
    var clock: CGFloat = 0
    var isUnderClock = false
    @State private var old: SmilePicture?
    @State private var new: SmilePicture?

    private var oldPicture: SmilePicture? { SmileAlbum.cached(before.id.uuidString) ?? old }
    private var newPicture: SmilePicture? { SmileAlbum.cached(after.id.uuidString) ?? new }

    /// Gerade gelöscht: Bis die Liste ohne das Foto dasteht, bleibt nur der Platz.
    var body: some View {
        if before.isGone || after.isGone {
            Color.clear.frame(height: clock + 2 * height + LeadScreen.gap)
        } else {
            pair
        }
    }

    private var pair: some View {
        StackedPhotos(topLabel: Self.label(before), bottomLabel: Self.label(after), topTag: tag(before), bottomTag: tag(after), height: height) {
            side(isOld: true)
        } bottom: {
            side(isOld: false)
        }
        .lightClock(isUnderClock && clock > 0 && oldPicture != nil && newPicture != nil)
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

    /// Die Stufe als Schild; eingerahmt, wenn die Leiste darunter genau diese Spanne einrahmt.
    static func mark(_ check: SmileCheck, framed: ClosedRange<Int>) -> StageMark {
        StageMark(text: stage(check), range: check.shadeRange, framed: framed)
    }

    private func tag(_ check: SmileCheck) -> (text: String, stage: StageMark) {
        (text: TodayResult<EmptyView>.label(check.date), stage: Self.mark(check, framed: after.shadeRange))
    }

    /// „5. Dez. · Stufe 7 bis 9“
    static func label(_ check: SmileCheck) -> String {
        TodayResult<EmptyView>.label(check.date) + " · " + stage(check)
    }

    /// Beide Fotos werden im selben Streifen (samt Uhr) ausgeschnitten; vom unteren fällt der Teil hinter der Uhr weg.
    private func side(isOld: Bool) -> some View {
        let full: CGFloat = clock + height
        return GeometryReader { geo in
            photo(isOld: isOld, strip: CGSize(width: geo.size.width, height: full))
                .frame(width: geo.size.width, height: full)
                .offset(y: isOld ? 0 : -clock)
        }
        .frame(height: isOld ? full : height)
        .frame(maxWidth: .infinity)
        .background(Smile.soft)
        .clipped()
    }

    /// Erst wenn beide da sind: Die Lage des einen hängt vom anderen ab.
    @ViewBuilder
    private func photo(isOld: Bool, strip: CGSize) -> some View {
        if let oldPicture, let newPicture, strip.width > 0, strip.height > 0 {
            let place = PairPlacement(old: oldPicture, new: newPicture, strip: strip, isClose: true, clock: clock)
            let picture: SmilePicture = isOld ? oldPicture : newPicture
            let size: CGSize = isOld ? place.oldSize : place.newSize
            let turn: CGAffineTransform = isOld ? place.old : place.new
            let mouth: CGRect? = StripCrop.mouth(of: picture)
            let lipTop: CGFloat? = mouth.map { CGPoint(x: $0.midX * size.width, y: $0.minY * size.height).applying(turn).y }
            UnderClock(clock: isOld ? clock : 0, lipTop: lipTop, shade: mouth == nil ? 0.6 : 0.45) {
                Color.clear.overlay(alignment: .topLeading) {
                    Image(uiImage: picture.image)
                        .resizable()
                        .frame(width: size.width, height: size.height)
                        .scaleEffect(x: picture.look.isMirrored ? -1 : 1, y: 1)
                        .transformEffect(turn)
                }
            }
            .allowsHitTesting(false)
        }
    }

    /// Tag und geschätzte Spanne.
    private func spoken(_ check: SmileCheck) -> String {
        return [Day.long(check.date), Self.stage(check)].joined(separator: ", ")
    }
}
