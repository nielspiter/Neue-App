import SwiftUI
import SwiftData
import PhotoCore

/// Färbe-Tagebuch: mit einem Tipp eintragen, Wochen-Last, passende Tipps, dazu die laufende Aufhellung.
struct DiaryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \StainEntry.date, order: .reverse) private var diary: [StainEntry]
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]

    @State private var method = WhiteningPlan.method
    @State private var start = WhiteningPlan.start ?? .now

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    quickAdd
                    weekCard
                    whiteningCard
                    if !diary.isEmpty { recentCard }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.diary"))
        }
    }

    private var quickAdd: some View {
        SmileCard(title: T("diary.today"), systemImage: "plus.circle.fill") {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(StainKind.allCases) { kind in
                    let count = StainLoad.count(kind, in: diary)
                    Button { add(kind) } label: {
                        VStack(spacing: 6) {
                            Image(systemName: kind.symbol).font(.title3)
                            Text(kind.title).font(theme.font(.caption, weight: .semibold)).lineLimit(2)
                                .multilineTextAlignment(.center).minimumScaleFactor(0.8)
                            Text(count > 0 ? "×\(count)" : " ").font(theme.font(.caption2, weight: .heavy))
                        }
                        .frame(maxWidth: .infinity, minHeight: 86)
                        .foregroundStyle(count > 0 ? theme.onAccent : theme.accent)
                        .background(
                            RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                                .fill(count > 0 ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.1)))
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(kind.title)
                    .accessibilityValue(T("diary.a11y.count", count))
                    .accessibilityHint(T("diary.a11y.hint"))
                }
            }
            Text(T("diary.today.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }

    private var weekCard: some View {
        let points = StainLoad.points(diary)
        let level = StainLoad.level(points: points)
        let top = StainLoad.topKinds(diary)
        return SmileCard(title: T("diary.week"), systemImage: "calendar") {
            HStack(alignment: .firstTextBaseline) {
                Text(T("load.\(level.rawValue)")).font(theme.heading(.title2))
                Spacer()
                Text(T("diary.points", points)).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            weekBars
            ForEach(top) { kind in
                InfoRow(title: kind.title, detail: kind.tip, systemImage: kind.symbol)
            }
            SourceNote(.calculated, source: T("source.load"))
        }
    }

    /// Sieben Balken: Färbe-Last je Tag.
    private var weekBars: some View {
        let calendar = Calendar.current
        let days: [Date] = (0..<7).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: .now) }
        let values = days.map { day in diary.filter { calendar.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.kind.weight } }
        let maxValue = max(values.max() ?? 1, 6)
        return HStack(alignment: .bottom, spacing: 8) {
            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(values[index] > 0 ? theme.accent : theme.accent.opacity(0.15))
                        .frame(height: max(6, 70 * CGFloat(values[index]) / CGFloat(maxValue)))
                    Text(day.formatted(.dateTime.weekday(.narrow))).font(theme.font(.caption2)).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 92, alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("diary.week"))
    }

    private var whiteningCard: some View {
        SmileCard(title: T("diary.whitening"), systemImage: "sun.max.fill") {
            Picker(T("diary.whitening"), selection: $method) {
                ForEach(WhiteningMethod.allCases) { m in Text(m.title).tag(m) }
            }
            .pickerStyle(.menu)
            .onChange(of: method) { _, value in
                WhiteningPlan.method = value
                if value != .none, WhiteningPlan.start == nil { WhiteningPlan.start = .now; start = .now }
                if value == .none { WhiteningPlan.start = nil }
                PhotoRhythm.intervalDays = value == .none ? 28 : 7
            }
            if method != .none {
                DatePicker(T("diary.whitening.start"), selection: $start, in: ...Date.now, displayedComponents: .date)
                    .onChange(of: start) { _, value in WhiteningPlan.start = value }
            }
            Text(method.expectation).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if method == .homeKit || method == .dentistHome {
                InfoRow(title: T("whitening.eu.title"), detail: T("whitening.eu.body"), systemImage: "checkmark.seal")
                SourceNote(.verified, source: T("whitening.eu.source"))
            }
            Text(T("whitening.restorations")).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var recentCard: some View {
        SmileCard(title: T("diary.recent"), systemImage: "list.bullet") {
            ForEach(diary.prefix(12)) { entry in
                HStack {
                    Image(systemName: entry.kind.symbol).foregroundStyle(theme.accent).frame(width: 24).accessibilityHidden(true)
                    Text(entry.kind.title).font(theme.font(.subheadline))
                    Spacer()
                    Text(entry.date.formatted(.dateTime.weekday(.abbreviated).hour().minute()))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                    Button { remove(entry) } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("diary.remove"))
                }
            }
        }
    }

    private func add(_ kind: StainKind) {
        context.insert(StainEntry(kind: kind))
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<StainEntry>())) ?? []
        Achievements.evaluate(checks: checks, diary: all, badges: badges)
    }

    private func remove(_ entry: StainEntry) {
        context.delete(entry)
        try? context.save()
    }
}
