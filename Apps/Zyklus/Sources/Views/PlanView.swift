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

    /// So weit zurück lässt sich der Beginn wählen.
    static let daysBack = 120

    var body: some View {
        FootPage {
            VStack(alignment: .leading, spacing: 8) {
                AppTitle(T("plan.title"))
                NoteText(T("plan.sub"), font: Typo.body)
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
