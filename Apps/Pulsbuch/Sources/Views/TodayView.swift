import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Entwurf Start-A1): Knopf ganz oben, letzter Wert groß, Morgen-/Abend-Mittel, nächste Erinnerung.
struct TodayView: View {
    let onAdd: () -> Void
    @Query(sort: \Reading.date, order: .reverse) private var readings: [Reading]
    @State private var target = TargetRange.load()
    @State private var plan = ReminderPlan.load()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    Button(action: onAdd) {
                        Label(T("entry.add"), systemImage: "plus")
                    }
                    .buttonStyle(ApricotButtonStyle())
                    .accessibilityIdentifier("today.add")

                    if let last = readings.first?.value {
                        lastCard(last)
                        if Insights.isVeryHigh(last) { VeryHighNotice() }
                        averages
                    } else {
                        EmptyStateView(systemImage: "heart.text.square", title: T("today.empty.title"),
                                       message: T("today.empty.message"))
                    }
                    reminderCard
                    NotADoctorLine().padding(.top, PremiumMetrics.tight)
                }
                .padding(PremiumMetrics.outer)
            }
            .screenBackground()
            .navigationTitle(T("tab.today"))
            .onAppear {
                target = TargetRange.load()
                plan = ReminderPlan.load()
            }
        }
    }

    private func lastCard(_ last: ReadingValue) -> some View {
        Card {
            VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
                Text(T("today.last", last.date.formatted(date: .abbreviated, time: .shortened)))
                    .textRole(.note).foregroundStyle(Color.readableSecondary)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(last.systolic)/\(last.diastolic)")
                        .font(.system(size: 52, weight: .semibold, design: .rounded)).monospacedDigit()
                        .minimumScaleFactor(0.6).lineLimit(1)
                    Text("mmHg").textRole(.body).foregroundStyle(Color.readableSecondary)
                }
                .accessibilityElement(children: .combine)
                HStack(spacing: PremiumMetrics.row) {
                    Label(T("today.pulse", last.pulse), systemImage: "heart")
                        .textRole(.body)
                    if let target { TargetPill(inTarget: target.contains(last)) }
                }
                Text(target.map { T("today.target", $0.text) } ?? T("today.target.none"))
                    .textRole(.note).foregroundStyle(Color.readableSecondary)
            }
        }
    }

    private var averages: some View {
        let me = Insights.morningEvening(readings.map(\.value))
        return HStack(spacing: PremiumMetrics.row) {
            averageTile(T("today.avg.morning"), "sunrise", me.morning)
            averageTile(T("today.avg.evening"), "moon", me.evening)
        }
    }

    private func averageTile(_ title: String, _ symbol: String, _ avg: Average?) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 4) {
                Label(title, systemImage: symbol).textRole(.note).foregroundStyle(Color.readableSecondary)
                Text(avg?.text ?? "–").textRole(.figure)
                Text(avg.map { T("today.count", $0.count) } ?? T("today.count.none"))
                    .textRole(.note).foregroundStyle(Color.readableSecondary)
            }
        }
    }

    private var reminderCard: some View {
        Card {
            HStack(spacing: PremiumMetrics.row) {
                Image(systemName: "bell").foregroundStyle(AppRecipe.theme.accent).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("today.reminder")).textRole(.bodyStrong)
                    if let next = plan.next() {
                        Text("\(next.date.formatted(date: .omitted, time: .shortened)) · \(next.daypart.title)")
                            .textRole(.note).foregroundStyle(Color.readableSecondary)
                    } else {
                        Text(T("today.reminder.off")).textRole(.note).foregroundStyle(Color.readableSecondary)
                    }
                }
                Spacer()
            }
        }
    }
}
