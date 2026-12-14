import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch (Entwurf Tagebuch-B1): Nächte in Wochenkarten mit Zeiten, Dauer, Notiz-Symbolen und Gesicht.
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
            calendar.dateInterval(of: .weekOfYear, for: night.wakeTime ?? night.bedtime)?.start ?? night.bedtime
        }
        return groups.keys.sorted(by: >).map { WeekGroup(start: $0, nights: groups[$0] ?? []) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        SerifTitle(T("tab.diary"))
                        Text(Date.now.formatted(.dateTime.month(.wide).year())).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    Button(action: addManually) {
                        Image(systemName: "plus")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(Palette.accent, in: Circle())
                    }
                    .accessibilityLabel(T("diary.add"))
                }
                if finished.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "book.closed").font(.largeTitle).foregroundStyle(Palette.accent)
                        Text(T("diary.empty.title")).font(.headline).foregroundStyle(Palette.ink)
                        Text(T("diary.empty.body")).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .nachtCard(padding: 24)
                }
                ForEach(weeks) { week in
                    SectionLabel(weekTitle(week.start))
                    VStack(spacing: 0) {
                        ForEach(Array(week.nights.enumerated()), id: \.element.id) { index, night in
                            if index > 0 { Divider().overlay(Palette.line) }
                            row(night)
                        }
                    }
                    .nachtCard(padding: 4)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .nachtBackground()
    }

    private func row(_ night: Night) -> some View {
        let day = night.wakeTime ?? night.bedtime
        return Button { onOpen(night) } label: {
            HStack(spacing: 12) {
                VStack(spacing: 0) {
                    Text(day.formatted(.dateTime.weekday(.abbreviated))).font(.caption).foregroundStyle(Palette.muted)
                    Text(day.formatted(.dateTime.day())).font(.system(.title2, design: .serif, weight: .semibold)).foregroundStyle(Palette.ink)
                }
                .frame(width: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(night.bedtime.formatted(date: .omitted, time: .shortened))–\(night.wakeTime?.formatted(date: .omitted, time: .shortened) ?? "")")
                        .font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(Palette.ink)
                    HStack(spacing: 6) {
                        ForEach(night.notes) { note in
                            Image(systemName: note.symbol).font(.caption).foregroundStyle(Palette.muted)
                                .accessibilityLabel(note.title)
                        }
                    }
                }
                Spacer()
                Text(night.duration.map(SleepMath.durationText) ?? "–")
                    .font(.system(.body, design: .serif, weight: .semibold)).foregroundStyle(Palette.ink)
                FeelingFace(value: night.feeling, size: 30)
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func weekTitle(_ start: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDate(start, equalTo: .now, toGranularity: .weekOfYear) { return T("diary.thisWeek") }
        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
        return "\(start.formatted(.dateTime.day().month(.abbreviated))) – \(end.formatted(.dateTime.day().month(.abbreviated)))"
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
