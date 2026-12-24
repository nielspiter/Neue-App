import SwiftUI
import PhotoCore

/// „War gestern vollständig eingetragen?“ (G-A3): einmal, ruhig, nur wenn gestern etwas eingetragen ist, aber weniger als
/// die Hälfte des Ziels. „Nein, nicht alles“ heißt: Der Tag zählt im Wochen-Abgleich nicht mit. Kein Urteil, kein „iss mehr“.
/// In Schutzfällen nie (`DayCompleteness.dayToAsk`).
struct YesterdayCheckCard: View {
    @Environment(PlanStore.self) private var planStore
    /// Alle Mahlzeiten (die Karte sucht sich den gestrigen Tag selbst).
    let meals: [Meal]

    @State private var marks: [String: Bool] = DayCompleteness.load()

    private var day: Date? {
        guard let plan = planStore.plan else { return nil }
        return DayCompleteness.dayToAsk(meals: meals.map { (date: $0.date, kcal: $0.kcal) },
                                        target: { plan.kcalTarget(on: $0) },
                                        marks: marks,
                                        protected: Protection(plan: plan).isActive)
    }

    var body: some View {
        Group {
            if let day {
                Card(padding: GPSpace.outer) {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("yesterday.question"), systemImage: "calendar.badge.clock")
                            .font(GPText.section.font)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("yesterday.hint"))
                            .font(GPText.caption.font)
                            .foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 10) {
                            Button(T("yesterday.yes")) { answer(day, complete: true) }
                                .surfaceSecondaryButton()
                            Button(T("yesterday.no")) { answer(day, complete: false) }
                                .surfaceSecondaryButton()
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .onAppear { marks = DayCompleteness.load() }
    }

    private func answer(_ day: Date, complete: Bool) {
        DayCompleteness.mark(day, complete: complete)
        Haptics.tick()
        withAnimation(.snappy) { marks = DayCompleteness.load() }
    }
}
