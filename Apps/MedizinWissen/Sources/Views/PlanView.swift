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

    /// Abschnitte als Linie mit Punkten; der laufende ist gefüllt.
    private var phaseList: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(phases) { phase in
                let isFirst = phase.id == phases.first?.id
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        Circle().fill(isFirst ? Palette.strip : Palette.card)
                            .overlay(Circle().stroke(isFirst ? Palette.strip : Palette.muted, lineWidth: 2))
                            .frame(width: 14, height: 14)
                            .padding(.top, 4)
                        if phase.id != phases.last?.id { Rectangle().fill(Palette.line).frame(width: 2).frame(maxHeight: .infinity) }
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title(phase.kind)).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                        Text(T("plan.until", phase.end.local(.dateTime.day().month(.wide)))).font(.footnote).foregroundStyle(Palette.muted)
                        Text(detail(phase.kind)).font(.subheadline).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.bottom, 18)
                    Spacer(minLength: 0)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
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
