import SwiftUI
import SwiftData
import PhotoCore

/// Seite nach dem Fragebogen: eine einzige Frage. Wer sie beantwortet, sieht auf „Heute“ sofort die Vorausschau.
struct PlanView: View {
    @Environment(\.modelContext) private var context
    @Environment(CycleStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    let onContinue: () -> Void
    @State private var start: Date?
    @State private var failed = false
    @State private var isReading = false
    @State private var healthNote: String?

    /// So weit zurück lässt sich der Beginn wählen.
    static let daysBack = 120

    var body: some View {
        FootPage(pinsFoot: true) {
            VStack(alignment: .leading, spacing: 8) {
                AppTitle(T("plan.title"))
                NoteText(T("plan.sub"), font: Typo.body)
                if HealthSync.isAvailable {
                    Button { readHealth() } label: { RowLabel(title: T("health.import"), detail: healthNote ?? T("health.detail")) }
                        .buttonStyle(.plain)
                        .disabled(isReading)
                        .padding(.top, 12)
                }
                MonthPick(day: $start, range: CycleMath.add(-Self.daysBack, to: store.today)...store.today,
                          periodLength: store.settings.usualPeriod)
                    .padding(.top, 20)
                NoteText(T("first.footer", store.settings.usualPeriod)).padding(.top, 8)
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, 24)
        } foot: {
            Button { save() } label: { Text(T("core.common.continue")) }
                .buttonStyle(PillStyle(kind: start == nil ? .idle : .main))
                .disabled(start == nil)
            Button(action: onContinue) { Text(T("plan.unknown")) }
                .buttonStyle(PillStyle(kind: .second))
        }
        .coversStatusBar()
        .limitsLargestType()
        .saveErrorAlert($failed)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.refreshDay(in: context) }
        }
        .onAppear {
            // Nur für Bildschirmfotos: ein gewählter Tag.
            if start == nil, DemoData.isRequested { start = CycleMath.add(-23, to: store.today) }
        }
    }

    /// Alle Perioden auf einmal statt eines Tages. Liegt die jüngste zu weit zurück, bleibt die Frage nach der letzten stehen.
    private func readHealth() {
        isReading = true
        Task {
            let result = await store.importHealth(in: context)
            isReading = false
            healthNote = result.note
            if result == .saveFailed {
                failed = true
            } else if Self.answersQuestion(result, last: Diary.periodSpans(Diary.all(context)).last, today: store.today) {
                Haptics.success()
                onContinue()
            }
        }
    }

    static func answersQuestion(_ result: CycleStore.HealthResult, last: PeriodSpan?, today: Date) -> Bool {
        guard case .added = result, let last else { return false }
        return CycleMath.days(from: last.start, to: today) <= daysBack
    }

    private func save() {
        guard let start else { return }
        Diary.logFirstPeriod(start: start, usualPeriod: store.settings.usualPeriod, today: store.today, in: context)
        guard !Diary.didFail else {
            failed = true
            return
        }
        store.noteChange()
        Haptics.success()
        onContinue()
    }
}
