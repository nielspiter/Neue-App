import SwiftUI
import PhotoCore

/// GP-0117: kleiner Serien-Zähler oben auf „Heute“ (nur Stufe 2, nie im Schutzfall). Antippen öffnet das Blatt mit Woche
/// und Abzeichen. Aussehen nur über `SurfaceStyle.current`; Regel in `Z2Streak`.
struct Z2StreakChip: View {
    let dates: [Date]
    @State private var showsSheet = false

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let days: Int = Z2Streak.current(dates: dates)
        Button {
            showsSheet = true
        } label: {
            HStack(spacing: style.spacing.xs) {
                Image(systemName: Z2Streak.symbol)
                    .foregroundColor(style.kcalAccent.color)
                    .accessibilityHidden(true)
                Text("\(days)")
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, style.spacing.m)
            .frame(minWidth: 44, minHeight: 44)
            .background(style.cardBorder.color, in: RoundedRectangle(cornerRadius: style.buttonRadius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Z2Streak.countText(days))
        .accessibilityHint(T("z2.streak.hint"))
        .sheet(isPresented: $showsSheet) {
            Z2StreakSheet(dates: dates)
                .presentationDetents([.medium, .large])
        }
        .task {
            if Z2Streak.shotOpensSheet { showsSheet = true }
        }
    }
}

/// Blatt „Deine Serie“: Zahl, Regel in einem Satz, die Woche, „Tage mit Einträgen“ (D196) und die Abzeichen.
struct Z2StreakSheet: View {
    let dates: [Date]
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.badgesKey) private var badgesStored = ProtectionDefaults.badges
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(Z2StreakSwitch.hiddenKey) private var streakHidden = false

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var gate: GateState { GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers) }

    var body: some View {
        let days: Int = Z2Streak.current(dates: dates)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: style.spacing.l) {
                    HStack(spacing: style.spacing.s) {
                        Image(systemName: Z2Streak.symbol)
                            .font(.title)
                            .foregroundColor(style.kcalAccent.color)
                            .accessibilityHidden(true)
                        Text(Z2Streak.countText(days))
                            .font(.title2.weight(.bold))
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    VStack(alignment: .leading, spacing: style.spacing.xs) {
                        Text(T(days == 0 ? "z2.streak.empty" : "z2.streak.rule"))
                        Text(T("z2.streak.rule2"))
                    }
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    week
                    Text(T("s2.days.title", DaysWithEntries.count(dates: dates), DaysWithEntries.windowDays))
                        .font(.subheadline)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    // GP-0175: Serie auf „Heute“ ausblenden (wieder einschalten unter „Heute anpassen“).
                    Toggle(isOn: Binding(get: { !streakHidden }, set: { streakHidden = !$0 })) {
                        VStack(alignment: .leading, spacing: style.spacing.xs) {
                            Text(T("gp175.toggle"))
                                .font(.subheadline)
                                .foregroundColor(style.primaryText.color)
                            Text(T("gp175.toggle.d"))
                                .font(.footnote)
                                .foregroundColor(style.secondaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(minHeight: 44)
                    if ProtectionGate.badgesOn(stored: badgesStored, gate) {
                        Text(T("progress.badges"))
                            .font(.headline)
                            .foregroundColor(style.primaryText.color)
                        BadgeGrid(store: badges)
                    }
                }
                .padding(style.spacing.m)
            }
            .background(style.background.color)
            .navigationTitle(T("z2.streak.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
    }

    /// Sieben Tage der laufenden Woche (Montag zuerst, wie die Wochenleiste in Stufe 2).
    private var week: some View {
        let weekDays: [Date] = NewTodayWeek.stripDays(containing: .now, stage2: true)
        let marks: [Z2Streak.DayMark] = Z2Streak.marks(for: weekDays, dates: dates)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("z2.streak.week"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            HStack(spacing: style.spacing.xs) {
                ForEach(Array(weekDays.enumerated()), id: \.element) { index, day in
                    weekDay(day, mark: marks[index])
                }
            }
            .frame(maxWidth: .infinity)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }

    private func weekDay(_ day: Date, mark: Z2Streak.DayMark) -> some View {
        VStack(spacing: style.spacing.xs) {
            Text(NewTodayWeek.weekdayLabel(day))
                .font(.caption)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundColor(style.secondaryText.color)
            ZStack {
                switch mark {
                case .entry:
                    Circle().fill(style.kcalAccent.color)
                    Image(systemName: Z2Streak.symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(style.card.color)
                case .bridged:
                    Circle().strokeBorder(style.kcalAccent.color, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                case .open:
                    Circle().strokeBorder(style.primaryText.color, lineWidth: 2)
                case .none, .future:
                    Circle().strokeBorder(style.cardBorder.color, lineWidth: 2)
                }
            }
            .frame(width: 32, height: 32)
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2Streak.label(date: day, mark: mark))
    }
}
