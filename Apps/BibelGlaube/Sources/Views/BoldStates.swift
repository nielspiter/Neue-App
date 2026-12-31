import SwiftUI
import PhotoCore

// Zwei schwierige Zustände in der neuen Gestaltung (`LookVariant.bold`): ein Plan mit offenen Tagen und eine Suche ohne Treffer.

// MARK: Plan mit offenen Tagen

/// Die zwei Wege bei offenen Tagen.
enum BacklogWay: Hashable {
    /// Der Plan rückt nach: Der nächste offene Tag ist heute dran, das Ende verschiebt sich.
    case shift
    /// Alles bis heute lesen, das Ende bleibt.
    case catchUp

    /// Vorgewählt: Ein einzelner Tag ist schnell nachgeholt, ab zwei Tagen rückt der Plan nach.
    static func suggested(delay: Int) -> BacklogWay { delay <= 1 ? .catchUp : .shift }
}

/// Was die beiden Wege bedeuten. Reine Rechnung, getestet.
struct PlanBacklog: Equatable {
    /// Der nächste offene Tag (0-basiert) und was an ihm noch zu lesen ist.
    let current: Int
    let passage: String
    /// Alle Tage, die bis heute einschließlich noch offen sind (0-basiert).
    let days: [Int]
    /// So viele Kapitel sind das.
    let chapters: Int
    /// Letzter Tag des Plans heute; `nil`, wenn er schon vorbei ist.
    let end: Date?
    /// Letzter Tag, wenn der Plan nachrückt.
    let laterEnd: Date
    let delay: Int

    /// `nil`, wenn vor heute nichts offen ist.
    static func make(plan: ReadingPlan, progress: PlanProgress, now: Date, calendar: Calendar = TextLanguage.calendar,
                     isRead: (Int, ChapterRef) -> Bool) -> PlanBacklog? {
        let overdue = progress.openDays(now: now, calendar: calendar)
        guard !overdue.isEmpty, let current = progress.currentDay, let day = plan.days[safe: current] else { return nil }
        let today = progress.scheduledDay(now: now, calendar: calendar)
        let days = progress.completed.contains(today) ? overdue : overdue + [today]
        let left = day.left { isRead(current, $0) }
        var chapters = 0
        for index in days {
            let all = plan.days[safe: index]?.chapters ?? []
            chapters += all.filter { !isRead(index, $0) }.count
        }
        func last(from start: Date) -> Date {
            calendar.date(byAdding: .day, value: max(0, progress.length - 1), to: calendar.startOfDay(for: start)) ?? start
        }
        let end = last(from: progress.startDate)
        return PlanBacklog(current: current, passage: left.chapters.isEmpty ? day.label : left.label, days: days, chapters: chapters,
                           end: end < calendar.startOfDay(for: now) ? nil : end,
                           laterEnd: last(from: progress.caughtUpStart(now: now, calendar: calendar)),
                           delay: progress.delay(now: now, calendar: calendar))
    }
}

/// Beide Wege nebeneinandergestellt: links die Wahl, rechts als Blätter die Tage, die dann heute dran sind. Darunter der eine Knopf.
struct BacklogChoice: View {
    let enrollment: PlanEnrollment
    let backlog: PlanBacklog
    let now: Date
    let onShift: () -> Void
    @State private var picked: BacklogWay?

    /// So viele Blätter stehen höchstens in einer Karte.
    nonisolated static let most = 4

    private var way: BacklogWay { picked ?? BacklogWay.suggested(delay: backlog.delay) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            option(.shift, title: T("plans.way.shift"), days: [backlog.current],
                   lines: [T("plans.way.today", backlog.passage), ends(backlog.laterEnd)])
            option(.catchUp, title: T("plans.way.catchUp"), days: backlog.days,
                   lines: [T("plans.way.chapters", backlog.chapters)] + (backlog.end.map { [ends($0)] } ?? []))
            action
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, 6)
        }
    }

    @ViewBuilder
    private var action: some View {
        if way == .shift {
            Button(action: onShift) { InkTitle(text: T("plans.continueToday")) }
                .buttonStyle(.ink)
        } else {
            NextChapterButton(enrollment: enrollment)
        }
    }

    private func ends(_ date: Date) -> String { T("plans.way.end", PrayersPage.day(date, now: now)) }

    private func option(_ value: BacklogWay, title: String, days: [Int], lines: [String]) -> some View {
        let on = way == value
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        return Button {
            Haptics.tick()
            picked = value
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: on ? "largecircle.fill.circle" : "circle")
                    .font(.title3)
                    .foregroundStyle(on ? Palette.accent : Palette.ring)
                    .padding(.top, 5)
                VStack(alignment: .leading, spacing: 2) {
                    AdaptiveStack(spacing: 8) {
                        Text(title)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                        leaves(days)
                    }
                    ForEach(lines, id: \.self) { line in
                        Text(line)
                            .font(.subheadline)
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(on ? Palette.tint : Palette.card, in: shape)
            .overlay { if on { shape.strokeBorder(Palette.accent, lineWidth: 2) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(([title] + lines).joined(separator: ". "))
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    /// Die Tage als blaue Blätter mit ihrer Nummer; was nicht mehr passt, steht als „+3“ dahinter.
    private func leaves(_ days: [Int]) -> some View {
        let shown = days.count > Self.most ? Array(days.prefix(Self.most - 1)) : days
        let more = days.count - shown.count
        return HStack(spacing: 4) {
            ForEach(shown, id: \.self) { day in
                LeafCell(text: "\(day + 1)", isDone: false, isCurrent: true, height: 32, size: 14).frame(width: 28)
            }
            if more > 0 {
                Text(verbatim: "+\(more)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.accent)
                    .fixedSize()
            }
        }
    }
}

// MARK: Suche ohne Treffer

/// Eine Suche, die Verse findet: `part` steht so in der Bibel, `rest` ist der Teil des getippten Worts, der dort nicht vorkommt.
struct SearchNear: Equatable, Sendable {
    let part: String
    let rest: String
    let count: Int
}

extension BibleText {
    /// Wege aus einer Suche ohne Treffer. Mehrere Wörter: jedes für sich, das seltenste zuerst. Kommt ein Wort nicht vor, sein Anfang:
    /// „Angstzustände“ wird zu „Angst“.
    func near(_ query: String) -> [SearchNear] {
        let words = query.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { word in
            word.count >= 3 && word.rangeOfCharacter(from: .letters) != nil
        }
        var seen: Set<String> = []
        var found: [SearchNear] = []
        for word in words where seen.count < 5 && seen.insert(word.lowercased()).inserted {
            let total = search(word, limit: 1).total
            let next = total > 0 ? SearchNear(part: word, rest: "", count: total) : beginning(of: word)
            if let next, !found.contains(where: { $0.part.lowercased() == next.part.lowercased() }) { found.append(next) }
        }
        return Array(found.sorted { $0.count < $1.count }.prefix(3))
    }

    /// Der Anfang eines Worts, das nicht vorkommt: am liebsten ein ganzes Wort der Bibel („Angst“), sonst mindestens die Hälfte
    /// („Barmh“ bei „Barmhärzig“). `nil`, wenn nichts davon sinnvoll wäre.
    func beginning(of word: String) -> SearchNear? {
        let typed = Array(word)
        guard typed.count >= 5 else { return nil }
        let folded = typed.map(Self.folded)
        let key = String(typed.prefix(4))
        var whole = 0
        var partial = 0
        for byChapter in chapters.values {
            for verses in byChapter.values {
                for (_, text) in verses where text.range(of: key, options: [.caseInsensitive, .diacriticInsensitive]) != nil {
                    for piece in text.split(whereSeparator: { !$0.isLetter }) where piece.count >= 4 {
                        var same = 0
                        for letter in piece {
                            guard same < folded.count, Self.folded(letter) == folded[same] else { break }
                            same += 1
                        }
                        if same == piece.count { whole = max(whole, same) } else { partial = max(partial, same) }
                    }
                }
            }
        }
        let least = max(5, (typed.count + 1) / 2)
        let length = partial < least || whole * 2 >= typed.count ? whole : partial
        guard length >= 4 else { return nil }
        let part = String(typed.prefix(length))
        let total = search(part, limit: 1).total
        return total > 0 ? SearchNear(part: part, rest: String(typed.dropFirst(length)), count: total) : nil
    }

    private static func folded(_ letter: Character) -> String {
        String(letter).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}

/// Nichts gefunden: groß das gesuchte Wort, durchgestrichen der Teil, den es in dieser Übersetzung nicht gibt. Darunter die Suche, die
/// Verse findet, und Themen mit ausgewählten Versen.
struct NoHitsView: View {
    let query: String
    let near: [SearchNear]
    let translation: Translation
    let onSearch: (String) -> Void
    /// `nil`: Von hier führt kein Weg zu den Themen (Suche über dem Leser).
    let onTopic: ((VerseTopic) -> Void)?
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 40

    /// Ein einziges Wort, von dem nur der Anfang vorkommt.
    private var cut: SearchNear? { near.count == 1 && !(near.first?.rest.isEmpty ?? true) && !query.contains(" ") ? near.first : nil }

    /// Themen: zuerst die, in deren Namen ein gefundenes Wort steckt („Angst“: „Gegen die Angst“).
    static func topics(for near: [SearchNear], title: (VerseTopic) -> String = { $0.title }) -> [VerseTopic] {
        func matches(_ topic: VerseTopic) -> Bool {
            near.contains { title(topic).range(of: $0.part, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        }
        return Array((VerseTopic.all.filter(matches) + VerseTopic.all.filter { !matches($0) }).prefix(3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            ways.padding(.top, 14)
            if let onTopic {
                SectionLabel(T("search.byTopic")).padding(.top, 28)
                ForEach(Self.topics(for: near)) { topic in
                    Button { onTopic(topic) } label: { TopicRow(topic: topic, translation: translation) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isButton)
                        .hairlineBelow()
                }
            }
        }
    }

    private var head: some View {
        let isOne = !query.contains(" ")
        let line = T(isOne ? "search.noVerse" : "search.noVerseAll", translation.title)
        let wanted: CGFloat = isOne ? min(size, 60) : min(size * 0.7, 44)
        let fitted: CGFloat = WordFit.size(query, wanted: wanted, isScripture: true)
        return VStack(alignment: .leading, spacing: 4) {
            Text(line)
                .font(.body)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            word
                .font(AppFont.scripture(fixed: fitted))
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(line) \(query)")
        .accessibilityAddTraits(.isHeader)
    }

    private var word: Text {
        guard let cut else { return Text(query).foregroundStyle(Palette.ink) }
        let known: Text = Text(cut.part).foregroundStyle(Palette.ink)
        let unknown: Text = Text(cut.rest).foregroundStyle(Palette.hint).strikethrough(true, color: Palette.hint)
        return known + unknown
    }

    @ViewBuilder
    private var ways: some View {
        if let first = near.first {
            Button { onSearch(first.part) } label: { InkTitle(text: T("search.with", first.part, first.count)) }
                .buttonStyle(.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            ForEach(near.dropFirst(), id: \.part) { other in
                Button { onSearch(other.part) } label: { LineRow(title: T("search.with", other.part, other.count)) }
                    .buttonStyle(.plain)
                    .hairlineBelow()
            }
        } else {
            Text(T("search.hint"))
                .font(.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
