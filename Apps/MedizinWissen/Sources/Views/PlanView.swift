import SwiftUI
import SwiftData
import PhotoCore

/// „Dein Lernplan“: nach dem Fragebogen und jederzeit unter „Ich“. Prüfungstag, Abschnitte bis dahin.
struct PlanView: View {
    /// Aus „Ich“ geöffnet: anderer Knopf (die Vorschau der nächsten Tage steht dort schon).
    var isReview = false
    let onContinue: () -> Void

    private var exam: Date? { StudyPlan.exam() }
    private var minutes: Int { StudyPlan.dailyMinutes() }
    private var phases: [PlanPhase] { exam.map { PlanPhase.phases(until: $0) } ?? [] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageTitle(T("plan.title"))
                Text(T("plan.sub")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    row(T("plan.exam"), exam.map { $0.local(date: .long, time: .omitted) } ?? T("plan.exam.none"))
                    row(T("plan.minutes"), T("minutes.value", minutes))
                }
                if !phases.isEmpty { phaseList }
                Text(T("plan.how")).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                Text(T("plan.private")).font(.footnote).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
            .padding(.top, 12)
        }
        .topCover()
        .bottomArea { Button(isReview ? T("common.done") : T("plan.start"), action: onContinue).buttonStyle(.ink) }
        .bogenHintergrund()
    }

    /// Je Abschnitt ein Balken pro Woche: dunkel ist diese Woche, blass kommt noch. Kein Grün, denn hier ist nichts verdeckt.
    private var phaseList: some View {
        let most = phases.map(\.weeks).max() ?? 1
        return VStack(alignment: .leading, spacing: 24) {
            ForEach(phases) { phase in
                VStack(alignment: .leading, spacing: 8) {
                    PairRow {
                        Text(title(phase.kind)).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    } trailing: {
                        Text(T("plan.until", phase.end.local(.dateTime.day().month(.wide)))).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    weeks(phase.weeks, most: most, isNow: phase.id == phases.first?.id)
                    Text(detail(phase.kind)).font(.subheadline).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, 4)
    }

    /// Alle Balken gleich breit, auch bei vielen Wochen in einer Reihe.
    private func weeks(_ count: Int, most: Int, isNow: Bool) -> some View {
        GeometryReader { geo in
            let gap: CGFloat = 4
            let width = min(52, max(3, (geo.size.width - gap * CGFloat(most - 1)) / CGFloat(most)))
            HStack(spacing: gap) {
                ForEach(0..<count, id: \.self) { week in
                    let isThisWeek = isNow && week == 0
                    Capsule()
                        .fill(isThisWeek ? Palette.ink : Palette.muted.opacity(0.3))
                        .frame(width: width, height: 8)
                }
            }
        }
        .frame(height: 8)
        .padding(.vertical, 4)
        .accessibilityHidden(true)
    }

    private func title(_ kind: PlanPhase.Kind) -> String {
        switch kind {
        case .collect: return T("plan.phase.collect")
        case .repeating: return T("plan.phase.repeat")
        case .final: return T("plan.phase.final")
        }
    }

    private func detail(_ kind: PlanPhase.Kind) -> String {
        switch kind {
        case .collect: return T("plan.phase.collect.d")
        case .repeating: return T("plan.phase.repeat.d")
        case .final: return T("plan.phase.final.d")
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        ValueRow(title: title) { Text(value).monospacedDigit().foregroundStyle(Palette.muted) }
            .accessibilityElement(children: .combine)
    }
}
