import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch (Nachtdruck, Platz 1 Astra-4-1): Nachtregister je Monat als Tabelle Tag · Im Bett · Gefühl, Linien statt Karten.
struct DiaryView: View {
    let onOpen: (Night) -> Void

    @Environment(\.modelContext) private var context
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]

    private var finished: [Night] { nights.filter { $0.wakeTime != nil } }

    struct WeekGroup: Identifiable {
        let start: Date
        let nights: [Night]
        var id: Date { start }
    }

    private var weeks: [WeekGroup] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: finished) { night in
            calendar.dateInterval(of: .month, for: night.wakeTime ?? night.bedtime)?.start ?? night.bedtime
        }
        return groups.keys.sorted(by: >).map { WeekGroup(start: $0, nights: groups[$0] ?? []) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    SerifTitle(T("tab.diary"), style: .title)
                    Spacer()
                    Button(action: addManually) {
                        Text("+ " + T("diary.add.text")).font(Typo.text(17)).foregroundStyle(Palette.mint)
                            .frame(minHeight: 44)
                    }
                    .accessibilityLabel(T("diary.add"))
                }
                if finished.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("diary.empty.title")).font(Typo.book(21, relativeTo: .title3))
                        Text(T("diary.empty.body")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                    }
                    .padding(.top, 24)
                }
                ForEach(weeks) { month in
                    HStack(alignment: .firstTextBaseline) {
                        Text(month.start.local(.dateTime.month(.wide).year())).font(Typo.book(23, relativeTo: .title3))
                        Spacer()
                        Text(T("diary.count", month.nights.count)).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                    }
                    .padding(.top, 22)
                    tableHead
                    ForEach(month.nights) { night in row(night) }
                }
                if !finished.isEmpty {
                    Text(T("diary.foot")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted).padding(.top, 14)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .nachtBackground()
    }

    private var tableHead: some View {
        HStack {
            Text(T("diary.col.day")).frame(width: 52, alignment: .leading)
            Text(T("diary.col.bed"))
            Spacer()
            Text(T("diary.col.feeling"))
        }
        .font(Typo.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
        .padding(.top, 14).padding(.bottom, 8)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.muted).frame(height: 1) }
        .accessibilityHidden(true)
    }

    private func row(_ night: Night) -> some View {
        let day = night.wakeTime ?? night.bedtime
        let isToday = Calendar.current.isDateInToday(day)
        let notes = night.notes.map(\.title).joined(separator: ", ")
        return Button { onOpen(night) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(day.local(.dateTime.weekday(.abbreviated))).font(Typo.text(13, relativeTo: .caption)).textCase(.uppercase).foregroundStyle(Palette.muted)
                    Text(day.local(.dateTime.day(.twoDigits))).font(Typo.book(25, relativeTo: .title2))
                        .foregroundStyle(isToday ? Palette.accent : Palette.ink)
                }
                .frame(width: 52, alignment: .leading)
                .overlay(alignment: .trailing) { Rectangle().fill(Palette.line).frame(width: 1) }
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(night.bedtime.local(date: .omitted, time: .shortened)) – \(night.wakeTime?.local(date: .omitted, time: .shortened) ?? "")")
                        .font(Typo.text(18, relativeTo: .headline, bold: true)).monospacedDigit()
                    Text([night.duration.map(SleepMath.durationText) ?? "–", notes.isEmpty ? T("diary.nonotes") : notes].joined(separator: " · "))
                        .font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                FeelingFace(value: night.feeling, size: 30)
            }
            .padding(.vertical, 12)
            .frame(minHeight: 72)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
    }

    /// Nacht nachtragen (z. B. wenn „Gute Nacht“ vergessen wurde): gestern 23:00 bis heute 07:00, danach anpassen.
    private func addManually() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let bed = calendar.date(byAdding: .hour, value: -1, to: today) ?? today
        let night = Night(bedtime: bed)
        night.wakeTime = calendar.date(byAdding: .hour, value: 7, to: today)
        context.insert(night)
        try? context.save()
        onOpen(night)
    }
}
