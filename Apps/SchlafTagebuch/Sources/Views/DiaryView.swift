import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch: je Monat ein Band aus Strichen (ein Tag, ein Strich, Höhe = Gefühl am Morgen), darunter die Nächte.
struct DiaryView: View {
    let onOpen: (Night) -> Void
    /// Nacht nachtragen; bekommt die Tage, die schon einen Eintrag haben.
    let onAdd: ([Date]) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @Environment(\.dynamicTypeSize) private var typeSize

    private var finished: [Night] { nights.filter { $0.wakeTime != nil } }

    struct MonthGroup: Identifiable {
        let start: Date
        let nights: [Night]
        var id: Date { start }
    }

    private var months: [MonthGroup] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: finished) { night in
            calendar.dateInterval(of: .month, for: night.wakeTime ?? night.bedtime)?.start ?? night.bedtime
        }
        return groups.keys.sorted(by: >).map { MonthGroup(start: $0, nights: groups[$0] ?? []) }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline) {
                        PageTitle(T("tab.diary")).fixedSize()
                        Spacer(minLength: 12)
                        if !finished.isEmpty { addButton.fixedSize() }
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(T("tab.diary"))
                        if !finished.isEmpty { addButton }
                    }
                }
                if finished.isEmpty { empty }
                ForEach(months) { month in
                    Text(month.start.local(.dateTime.month(.wide).year())).font(Typo.title(21))
                        .padding(.top, 22)
                    Text(T("trend.feeling")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    MonthBand(month: month.start, nights: month.nights.map(\.facts)).padding(.top, 14).padding(.bottom, 12)
                    ForEach(month.nights) { night in row(night) }
                }
                if !finished.isEmpty {
                    Text(T("diary.foot")).font(Typo.text(14)).foregroundStyle(Palette.muted).padding(.top, 14)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .softBottom()
        .nachtBackground()
    }

    private var addButton: some View {
        Button { onAdd(finished.compactMap(\.wakeTime)) } label: {
            Text(T("diary.add.text")).font(Typo.text(16, bold: true)).foregroundStyle(Palette.link).frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("diary.add"))
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 8) {
            StepRamp(levels: StepRamp.full, color: Palette.hollow, barWidth: 6, hollow: true).frame(height: 110).padding(.bottom, 20)
            PageTitle(T("diary.empty.title"), size: 21)
            Text(T("diary.empty.body")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("diary.add")) { onAdd([]) }.buttonStyle(QuietButtonStyle()).padding(.top, 16)
        }
        .padding(.top, 48)
    }

    private func row(_ night: Night) -> some View {
        let day = night.wakeTime ?? night.bedtime
        let notes = night.notes.map(\.title).joined(separator: ", ")
        let inBed = night.inBed.map(SleepMath.durationText) ?? "–"
        return Button { onOpen(night) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(day.local(.dateTime.weekday(.abbreviated))).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    Text(day.local(.dateTime.day(.defaultDigits))).font(Typo.book(24)).monospacedDigit().foregroundStyle(Palette.ink)
                }
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: typeSize.isAccessibilitySize ? 76 : 44, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(inBed).font(Typo.text(18, bold: true)).monospacedDigit().foregroundStyle(Palette.ink)
                    Text([times(night), notes].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                FeelingMark(value: night.feeling, height: 26)
            }
            .padding(.vertical, 11)
            .frame(minHeight: 68)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
    }

    private func times(_ night: Night) -> String {
        "\(night.bedtime.local(date: .omitted, time: .shortened))–\(night.wakeTime?.local(date: .omitted, time: .shortened) ?? "")"
    }
}

/// Ein Monat als Reihe von Strichen: je Tag einer, so hoch wie das Gefühl an diesem Morgen. Tage ohne Angabe bleiben Punkte.
struct MonthBand: View {
    let month: Date
    let nights: [NightFacts]
    var height: CGFloat = 72

    /// Gefühl je Tag des Monats (0 = keine Angabe). Liegen zwei Einträge auf einem Tag, zählt der spätere.
    static func levels(month: Date, nights: [NightFacts], calendar: Calendar = .current) -> [Int] {
        let count = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        var levels = Array(repeating: 0, count: count)
        for night in nights.sorted(by: { $0.bedtime < $1.bedtime }) {
            guard let wake = night.wakeTime, calendar.isDate(wake, equalTo: month, toGranularity: .month) else { continue }
            levels[calendar.component(.day, from: wake) - 1] = max(0, min(5, night.feeling))
        }
        return levels
    }

    var body: some View {
        let levels = Self.levels(month: month, nights: nights)
        GeometryReader { proxy in
            let step = (proxy.size.width - 6) / CGFloat(max(levels.count - 1, 1))
            ForEach(levels.indices, id: \.self) { index in
                let on = levels[index] > 0
                let tall = on ? height * CGFloat(levels[index]) / 5 : 4
                NightStroke(color: on ? Palette.accent : Palette.quiet)
                    .frame(width: on ? 6 : 4, height: tall)
                    .position(x: 3 + step * CGFloat(index), y: height - tall / 2)
            }
            ForEach([1, 8, 15, 22, 29].filter { $0 <= levels.count }, id: \.self) { day in
                Text("\(day)")
                    .font(Typo.scaled(13, weight: .regular, limit: 17)).monospacedDigit().foregroundStyle(Palette.muted)
                    .fixedSize()
                    .position(x: 3 + step * CGFloat(day - 1), y: height + 16)
            }
        }
        .frame(height: height + 26)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("trend.feeling"))
        .accessibilityValue(SleepMath.averageFeeling(nights).map { T("trend.feeling.value", $0.oneDecimal) } ?? "–")
    }
}
