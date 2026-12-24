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

    /// So weit zurück lässt sich der Beginn wählen.
    static let daysBack = 120

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title"))
                    .font(.system(.title, design: .default, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("plan.sub"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Card { MonthPick(day: $start, range: CycleMath.add(-Self.daysBack, to: store.today)...store.today) }
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 4) {
                Button { save() } label: { Text(T("q.finish")) }
                    .buttonStyle(PillButtonStyle())
                    .disabled(start == nil)
                Button(action: onContinue) {
                    Text(T("plan.unknown"))
                        .font(Typo.body)
                        .foregroundStyle(Palette.coralText)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 4)
            .background(Palette.bg)
        }
        .appBackground()
        .coversStatusBar()
        .limitsLargestType()
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.refreshDay(in: context) }
        }
        .onAppear {
            // Nur für Bildschirmfotos: ein gewählter Tag.
            if start == nil, UserDefaults.standard.bool(forKey: "seedDemo") { start = CycleMath.add(-9, to: store.today) }
        }
    }

    private func save() {
        guard let start else { return }
        Diary.logFirstPeriod(start: start, usualPeriod: store.settings.usualPeriod, today: store.today, in: context)
        Haptics.success()
        onContinue()
    }
}
