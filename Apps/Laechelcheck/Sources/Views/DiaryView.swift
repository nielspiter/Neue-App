import SwiftUI
import SwiftData
import PhotoCore

/// Färbe-Tagebuch: die letzten sieben Tage als Punkte in der Farbe des Getränks, darunter mit einem Tipp eintragen.
struct DiaryView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \StainEntry.date, order: .reverse) private var diary: [StainEntry]
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    TitleBlock(title: title, detail: weekCounts.isEmpty ? T("diary.empty.detail") : T("diary.sub"))
                    DotWeek(days: StainLoad.week(diary))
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
    }

    private var weekCounts: [(kind: StainKind, count: Int)] { StainLoad.weekCounts(diary) }

    /// „6 Kaffee, 2 Tee, 1 Rotwein, 1 Cola“
    private var title: String {
        let parts = weekCounts.prefix(4).map { T("stain.count.\($0.kind.rawValue)", $0.count) }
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
                        Text(entry.date.formatted(.dateTime.weekday(.wide).hour().minute())).font(.footnote).foregroundStyle(Smile.mute)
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
        try? context.save()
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
        context.delete(entry)
        try? context.save()
    }
}

/// Sieben Spalten, je Eintrag ein Punkt, von unten gestapelt. Passen sie nicht, werden sie kleiner.
struct DotWeek: View {
    let days: [(day: Date, kinds: [StainKind])]
    static let height: CGFloat = 148
    static let gap: CGFloat = 4

    static func dotSize(_ count: Int) -> CGFloat {
        guard count > 0 else { return 36 }
        let fitting = (height - gap * CGFloat(count - 1)) / CGFloat(count)
        return min(36, max(fitting, 4))
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, item in column(item.day, item.kinds) }
        }
        // Sieben Spalten haben feste Breite; die Summen stehen groß im Titel.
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
            .frame(height: Self.height, alignment: .bottom)
            .clipped()
            Rule().padding(.top, 6)
            Text(isToday ? T("tab.today") : day.formatted(.dateTime.weekday(.abbreviated)))
                .font(.footnote.weight(isToday ? .semibold : .regular))
                .foregroundStyle(isToday ? Smile.ink : Smile.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide)))
        .accessibilityValue(kinds.isEmpty ? T("diary.day.none") : kinds.map(\.title).joined(separator: ", "))
    }
}
