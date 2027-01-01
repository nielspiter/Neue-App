import SwiftUI
import SwiftData
import PhotoCore

/// Färbe-Tagebuch: die Tage seit dem letzten Foto (mindestens sieben) als Punkte in der Farbe des Getränks, darunter die beiden Fotos, zwischen denen
/// sie liegen, dann mit einem Tipp eintragen.
struct DiaryView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \StainEntry.date, order: .reverse) private var diary: [StainEntry]
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Zuletzt gelöschter Eintrag, bis man die Seite verlässt.
    @State private var removed: DiaryUndo?

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    TitleBlock(title: title, detail: detail)
                    // Neue Gestaltung: „Heute geputzt“ steht hier statt auf „Heute“.
                    if LookVariant.shown(lookRaw) == .bold { BrushRow(checks: checks) }
                    VStack(alignment: .leading, spacing: 8) {
                        DotWeek(days: StainLoad.week(diary, days: dayCount), since: previous?.date)
                        if previous != nil || today != nil || isPhotoDue {
                            PhotoLine(previous: previous, today: today, isDue: isPhotoDue, dayCount: dayCount)
                        }
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(StainKind.allCases) { kind in row(kind) }
                        Text(T("diary.today.hint")).font(.footnote).foregroundStyle(Smile.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                    }
                    if !weekCounts.isEmpty { load }
                    if !diary.isEmpty { recent }
                }
                .padding(.horizontal, Smile.margin)
                .padding(.top, 14)
                .padding(.bottom, 28)
            }
            StatusCover()
        }
        .background(Smile.page.ignoresSafeArea())
        .bottomActions(isShown: removed != nil) { undoBar }
        .onDisappear { removed = nil }
    }

    @ViewBuilder
    private var undoBar: some View {
        if let entry = removed {
            HStack(spacing: 12) {
                Text(T("diary.removed", entry.kind.title)).font(.subheadline).foregroundStyle(Smile.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Button(T("common.undo")) { bringBack(entry) }
                    .font(.body.weight(.semibold)).foregroundStyle(Smile.accent)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityIdentifier("diary.undo")
            }
        }
    }

    private func bringBack(_ entry: DiaryUndo) {
        Haptics.tick()
        if entry.restore(in: context) { removed = nil }
    }

    private var weekCounts: [(kind: StainKind, count: Int)] { StainLoad.weekCounts(diary) }

    private var previous: SmileCheck? { DiaryPhotos.previous(checks) }
    private var today: SmileCheck? { DiaryPhotos.today(checks) }
    private var dayCount: Int { DiaryPhotos.dayCount(since: previous?.date) }
    private var isPhotoDue: Bool {
        guard today == nil, let next = PhotoRhythm.nextPhoto(after: TrendSet.comparable(checks).first?.date) else { return false }
        return next <= .now
    }

    /// Seit dem letzten Foto; liegt keines in der Woche, die ganze Woche.
    private var counts: [(kind: StainKind, count: Int)] {
        guard let previous else { return weekCounts }
        return StainLoad.counts(diary.filter { $0.date > previous.date && $0.date <= .now })
    }

    private var detail: String {
        if counts.isEmpty { return T("diary.empty.detail") }
        return previous.map { T("diary.since", Day.long($0.date)) } ?? T("diary.sub")
    }

    /// „6 Kaffee, 2 Tee, 1 Rotwein, 1 Cola“
    private var title: String {
        let parts = counts.prefix(4).map { T("stain.count.\($0.kind.rawValue)", $0.count).replacingOccurrences(of: " ", with: "\u{00A0}") }
        return parts.isEmpty ? T("diary.empty.title") : parts.joined(separator: ", ")
    }

    private func row(_ kind: StainKind) -> some View {
        let count = StainLoad.count(kind, in: diary)
        return HStack(spacing: 12) {
            Circle().fill(kind.color).frame(width: 12, height: 12).accessibilityHidden(true)
            Text(kind.title).font(.body).foregroundStyle(Smile.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
            if count > 0 {
                Button { undo(kind) } label: {
                    Text("\(count)").font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(Smile.ink)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("diary.undo.a11y", kind.title))
            }
            RoundButton(symbol: "plus", label: kind.title) { add(kind) }
                .accessibilityValue(T("diary.a11y.count", count))
                .accessibilityHint(T("diary.a11y.hint"))
        }
        .frame(minHeight: 52)
    }

    private var load: some View {
        let level = StainLoad.level(points: StainLoad.points(diary))
        return PageSection(T("result.tips")) {
            ForEach(StainLoad.topKinds(diary)) { kind in
                Text(kind.tip).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            }
            Fact(title: T("diary.load", T("load.\(level.rawValue)")), detail: T("source.load"))
        }
    }

    private var recent: some View {
        PageSection(T("diary.recent")) {
            ForEach(diary.prefix(12)) { entry in
                HStack(spacing: 12) {
                    Circle().fill(entry.kind.color).frame(width: 12, height: 12).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(entry.kind.title).font(.body).foregroundStyle(Smile.ink)
                        Text(Day.entry(entry.date)).font(.footnote).foregroundStyle(Smile.mute)
                    }
                    .accessibilityElement(children: .combine)
                    Spacer(minLength: 0)
                    Button { remove(entry) } label: {
                        Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(Smile.mute)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("diary.remove"))
                }
            }
        }
    }

    private func add(_ kind: StainKind) {
        Haptics.tick()
        context.insert(StainEntry(kind: kind))
        guard context.sichernOderMelden() else { return }
        let all = (try? context.fetch(FetchDescriptor<StainEntry>())) ?? []
        Achievements.evaluate(checks: checks, diary: all, badges: badges)
    }

    /// Nimmt den letzten Eintrag von heute zurück.
    private func undo(_ kind: StainKind) {
        guard let entry = diary.first(where: { $0.kind == kind && Calendar.current.isDateInToday($0.date) }) else { return }
        Haptics.tick()
        remove(entry)
    }

    private func remove(_ entry: StainEntry) {
        // Zweiter Tipp auf denselben Eintrag: Er ist schon weg und darf nicht mehr gelesen werden.
        guard !entry.isGone else { return }
        let undo = DiaryUndo(kind: entry.kind, date: entry.date)
        context.delete(entry)
        guard context.sichernOderMelden() else { return }
        removed = undo
    }
}

/// Sieben oder acht Spalten (siehe `DiaryPhotos.dayCount`), je Eintrag ein Punkt, von unten gestapelt. Passen sie nicht, werden sie kleiner.
struct DotWeek: View {
    let days: [(day: Date, kinds: [StainKind])]
    /// Datum des letzten Fotos: Was davor lag, gehört zum vorigen Vergleich und tritt zurück.
    var since: Date?
    static let height: CGFloat = 148
    static let gap: CGFloat = 4

    static func dotSize(_ count: Int) -> CGFloat {
        guard count > 0 else { return 36 }
        let fitting = (height - gap * CGFloat(count - 1)) / CGFloat(count)
        return min(36, max(fitting, 4))
    }

    /// So hoch wie die vollste Spalte: Eine ruhige Woche schiebt die Liste darunter nicht nach unten.
    private var columnHeight: CGFloat {
        let tallest = days.map { item -> CGFloat in
            let count = CGFloat(item.kinds.count)
            return count * Self.dotSize(item.kinds.count) + max(count - 1, 0) * Self.gap
        }.max() ?? 0
        return min(max(tallest, 36), Self.height)
    }

    private func isBeforePhoto(_ day: Date) -> Bool {
        since.map { day < Calendar.current.startOfDay(for: $0) } ?? false
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, item in column(item.day, item.kinds) }
        }
        // Die Spalten haben feste Breite; die Summen stehen groß im Titel.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func column(_ day: Date, _ kinds: [StainKind]) -> some View {
        let size = Self.dotSize(kinds.count)
        let isToday = Calendar.current.isDateInToday(day)
        return VStack(spacing: 0) {
            VStack(spacing: Self.gap) {
                ForEach(Array(kinds.enumerated().reversed()), id: \.offset) { _, kind in
                    Circle().fill(kind.color).frame(width: size, height: size)
                }
            }
            .frame(height: columnHeight, alignment: .bottom)
            .clipped()
            .opacity(isBeforePhoto(day) ? 0.3 : 1)
            Rule().padding(.top, 6)
            Text(isToday ? T("tab.today") : day.formatted(Day.style(.dateTime.weekday(.abbreviated))))
                .font(.footnote.weight(isToday ? .semibold : .regular))
                .foregroundStyle(isToday ? Smile.ink : Smile.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.formatted(Day.style(.dateTime.weekday(.wide))))
        .accessibilityValue(kinds.isEmpty ? T("diary.day.none") : kinds.map(\.title).joined(separator: ", "))
    }
}

/// Unter der Woche: links das letzte Foto an seinem Tag, rechts das von heute oder das leere Blatt dafür, dazwischen eine Linie.
/// Die Punkte darüber liegen zwischen diesen beiden Fotos.
struct PhotoLine: View {
    let previous: SmileCheck?
    let today: SmileCheck?
    let isDue: Bool
    let dayCount: Int

    private var start: Int? { previous.map { DiaryPhotos.column(of: $0.date, dayCount: dayCount) } }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(0..<dayCount, id: \.self) { index in cell(index).frame(maxWidth: .infinity) }
        }
        // Wie die Woche darüber: Spalten mit fester Breite.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    @ViewBuilder
    private func cell(_ index: Int) -> some View {
        if index == start, let previous {
            mark(Day.short(previous.date)) { PhotoThumb(check: previous) }
        } else if index == dayCount - 1, let today {
            mark(T("diary.photo")) { PhotoThumb(check: today) }
        } else if index == dayCount - 1, isDue {
            mark(T("diary.photo")) { sheet }
        } else if let start, index > start {
            Smile.quiet.frame(height: 1).padding(.top, PhotoThumb.height / 2)
        } else {
            Color.clear.frame(height: 1)
        }
    }

    private func mark<Content: View>(_ text: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: 4) {
            content().frame(height: PhotoThumb.height)
            Text(text).font(.footnote).foregroundStyle(Smile.mute).lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    private var sheet: some View {
        Rectangle().strokeBorder(Smile.quiet, lineWidth: 1)
            .overlay { Image(systemName: "camera").font(.footnote.weight(.medium)).foregroundStyle(Smile.mute) }
    }

    private var spoken: String {
        var parts: [String] = []
        if let previous { parts.append(T("diary.photo.a11y", Day.long(previous.date))) }
        if today != nil { parts.append(T("diary.photo.a11y", T("tab.today"))) } else if isDue { parts.append(T("today.photo.due")) }
        return parts.joined(separator: ", ")
    }
}

/// Winziger Fotostreifen ohne Beschriftung.
private struct PhotoThumb: View {
    static let height: CGFloat = 34
    let check: SmileCheck
    @State private var picture: SmilePicture?

    var body: some View {
        if check.isGone {
            Color.clear
        } else {
            SmileStrip(picture: SmileAlbum.cached(check.id.uuidString) ?? picture, height: Self.height)
                .task(id: check.id) {
                    guard !check.isGone else { return }
                    picture = await SmileAlbum.picture(check.id.uuidString, data: check.photo)
                }
        }
    }
}
