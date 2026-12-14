import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Beißzeit“ (Platz des Vorhersage-Reiters im Leitbild): keine erfundene Vorhersage, sondern die Beißzeiten
/// aus den eigenen Fängen und darunter die Schonzeiten des eigenen Bundeslands.
struct BiteView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onScan: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if catches.isEmpty {
                        EmptyStateView(systemImage: "clock", title: T("bite.empty.title"), message: T("bite.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 24)
                    } else {
                        BiteSection(catches: catches)
                    }
                    calendarLink
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.bite"))
        }
    }

    private var calendarLink: some View {
        NavigationLink {
            SeasonCalendarView(region: profile.region)
        } label: {
            Card {
                HStack(spacing: 12) {
                    Image(systemName: "calendar").font(.title3).foregroundStyle(theme.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("calendar.title")).font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                        Text(T("calendar.sub", profile.region.title)).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

/// Beißzeiten nur aus den eigenen Fängen: Tageszeit, Monate, Mond, Luftdruck. Wird im Reiter „Beißzeit“
/// und in den Rekorden gezeigt.
struct BiteSection: View {
    @Environment(\.theme) private var theme
    let catches: [Catch]

    var body: some View {
        let times = CatchInsights.biteTimes(catches)
        let maxCount = max(times.map(\.count).max() ?? 1, 1)
        let months = CatchInsights.biteMonths(catches)
        let maxMonth = max(months.max() ?? 1, 1)
        let best = times.max { $0.count < $1.count }
        let pressure = CatchInsights.bitePressure(catches)
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("bite.title"))
            Card {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(times) { entry in
                            VStack(spacing: 6) {
                                Text("\(entry.count)").font(theme.font(.caption, weight: .semibold)).monospacedDigit()
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(entry.part == best?.part ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.2)))
                                    .frame(height: max(70 * CGFloat(entry.count) / CGFloat(maxCount), 6))
                                Text(entry.part.title).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                    .lineLimit(1).minimumScaleFactor(0.8)
                            }
                            .frame(maxWidth: .infinity)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .frame(height: 110, alignment: .bottom)
                    HStack(alignment: .bottom, spacing: 3) {
                        ForEach(0..<12, id: \.self) { index in
                            VStack(spacing: 3) {
                                Capsule()
                                    .fill(months[index] > 0 ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.15)))
                                    .frame(height: max(36 * CGFloat(months[index]) / CGFloat(maxMonth), 4))
                                Text(Calendar.current.veryShortMonthSymbols[index]).font(.system(size: 9)).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 52, alignment: .bottom)
                    .accessibilityHidden(true)
                    HStack(spacing: 8) {
                        ForEach(CatchInsights.biteMoons(catches)) { entry in
                            VStack(spacing: 4) {
                                Image(systemName: entry.phase.symbol).foregroundStyle(theme.accent)
                                Text("\(entry.count)").font(theme.font(.caption, weight: .semibold)).monospacedDigit()
                                Text(entry.phase.title).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                    .lineLimit(1).minimumScaleFactor(0.7)
                            }
                            .frame(maxWidth: .infinity)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    Text(T("bite.basis", catches.count, catches.filter { $0.pressureHPa != nil }.count))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                    if let top = pressure.max(by: { $0.count < $1.count }), pressure.map(\.count).reduce(0, +) >= 3 {
                        Label(T("bite.pressure", top.band.title), systemImage: "gauge.with.dots.needle.50percent")
                            .font(theme.font(.footnote))
                            .foregroundStyle(.secondary)
                    }
                    if let best, best.count > 0, catches.count >= 3 {
                        Label(T("bite.insight", best.part.title), systemImage: "clock.fill")
                            .font(theme.font(.footnote))
                            .foregroundStyle(theme.accent)
                    }
                }
            }
        }
    }
}
