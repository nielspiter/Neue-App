import SwiftUI
import SwiftData
import PhotoCore

/// Start: Wohnklima heute, fällige Nachkontrollen und der Stand aller Stellen.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Query(sort: \ClimateReading.date, order: .reverse) private var readings: [ClimateReading]
    @AppStorage(AiringLog.activeKey) private var airingActive = false
    @State private var refresh = 0

    let onScan: () -> Void
    let onRecheck: (Spot) -> Void
    let onOpen: (Spot) -> Void
    let onAir: () -> Void

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var due: [Spot] { open.filter(\.isCheckDue) }
    private var improving: Int { open.filter { $0.trend == .shrinking || $0.trend == .gone }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    greeting
                    if spots.isEmpty {
                        firstSpot
                    } else {
                        statusStrip
                    }
                    airCard
                    if !due.isEmpty {
                        ReportLabel(text: T("home.due"), tint: theme.accentSecondary)
                        ForEach(due) { spot in dueRow(spot) }
                    }
                    if !open.isEmpty {
                        ReportLabel(text: T("home.open"))
                        ForEach(open.prefix(4)) { spot in
                            Button { onOpen(spot) } label: { SpotRow(spot: spot) }.buttonStyle(.plain)
                        }
                    }
                    if let reading = readings.first { climateCard(reading) }
                    Text(T("home.privacy")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("Wandklar")
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(theme.font(.subheadline)).foregroundStyle(.secondary)
            Text(headline).font(theme.heading(.title2)).fixedSize(horizontal: false, vertical: true)
        }
    }

    private var headline: String {
        if spots.isEmpty { return T("home.headline.empty") }
        if due.count == 1 { return T("home.headline.due.one") }
        if !due.isEmpty { return T("home.headline.due", "\(due.count)") }
        if open.isEmpty { return T("home.headline.clear") }
        return T("home.headline.open", "\(open.count)")
    }

    private var firstSpot: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "viewfinder").font(.system(size: 34, weight: .bold)).foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
                Text(T("home.first.title")).font(theme.heading(.headline))
                Text(T("home.first.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                    .buttonStyle(.primary)
            }
        }
    }

    /// Drei Zahlen: offen, wird kleiner, erledigt.
    private var statusStrip: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(open.count)", label: T("home.stat.open"), systemImage: "mappin.and.ellipse")
            StatTile(value: "\(improving)", label: T("home.stat.better"), systemImage: "arrow.down.right")
            StatTile(value: "\(spots.filter(\.isResolved).count)", label: T("home.stat.resolved"), systemImage: "checkmark.seal")
        }
    }

    private var airCard: some View {
        let plan = AiringLog.plan
        let done = AiringLog.doneHours()
        let _ = refresh
        return ReportCard(title: T("home.air")) {
            if airingActive {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("home.air.progress", "\(done.intersection(plan.hours).count)", "\(plan.perDay)"))
                        .font(theme.heading(.title3))
                    Spacer()
                    Text(T("air.minutes", "\(plan.minutes)")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                HStack(spacing: 8) {
                    ForEach(plan.hours, id: \.self) { hour in
                        let isDone = done.contains(hour)
                        Button {
                            AiringLog.toggle(hour: hour, plan: plan)
                            Haptics.tick()
                            refresh += 1
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: isDone ? "checkmark.square.fill" : "square")
                                    .font(.system(size: 18, weight: .semibold))
                                Text(String(format: "%02d:00", hour)).font(theme.font(.caption, weight: .semibold)).monospacedDigit()
                            }
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .foregroundStyle(isDone ? theme.onAccent : theme.accent)
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(isDone ? theme.accent : theme.accent.opacity(0.1))
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("a11y.air.slot", String(format: "%02d:00", hour)))
                        .accessibilityAddTraits(isDone ? .isSelected : [])
                    }
                }
                let streak = Streaks.compute(dates: AiringLog.fullDays()).current
                if streak > 0 {
                    Label(T("home.air.streak", "\(streak)"), systemImage: "flame.fill")
                        .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(theme.accentSecondary)
                }
            } else {
                Text(T("home.air.off")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: onAir) { Label(T("home.air.start"), systemImage: "wind") }
                    .buttonStyle(.secondary)
            }
        }
    }

    private func dueRow(_ spot: Spot) -> some View {
        HStack(spacing: 12) {
            SpotThumb(photo: spot.latest?.photo, kind: spot.kind, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(spot.title).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                Text(T("home.due.sub", spot.latest?.date.formatted(date: .abbreviated, time: .omitted) ?? "–"))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button { onRecheck(spot) } label: { Label(T("home.due.cta"), systemImage: "camera.fill").labelStyle(.iconOnly) }
                .buttonStyle(.plain)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(theme.onAccent)
                .frame(width: 44, height: 44)
                .background(theme.accentSecondary, in: RoundedRectangle(cornerRadius: 6))
                .accessibilityLabel(T("a11y.recheck", spot.title))
        }
        .padding(12)
        .cardSurface()
    }

    private func climateCard(_ reading: ClimateReading) -> some View {
        let rating = Climate.rating(temperature: reading.temperature, humidity: reading.humidity)
        return ReportCard(title: T("home.climate")) {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text("\(reading.humidity.whole) %").font(theme.heading(.title2)).monospacedDigit()
                Text("\(reading.temperature.oneDecimal) °C").font(theme.font(.headline)).foregroundStyle(.secondary).monospacedDigit()
                Spacer()
                Label(rating.title, systemImage: "circle.fill")
                    .font(theme.font(.caption, weight: .bold)).foregroundStyle(rating.tint)
            }
            Text(T("home.climate.sub", reading.room.title, reading.date.formatted(date: .abbreviated, time: .shortened)))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
            Button(action: onAir) { Text(T("home.climate.more")) }
                .font(theme.font(.subheadline, weight: .semibold))
        }
    }
}
