import SwiftUI
import SwiftData
import PhotoCore

/// „Dein Lernplan“: nach dem Fragebogen und jederzeit unter „Ich“. Prüfungstag, Abschnitte bis dahin, was die nächsten Tage dran ist.
struct PlanView: View {
    /// Aus „Ich“ geöffnet: anderer Knopf, und die Vorschau der nächsten Tage steht dabei.
    var isReview = false
    let onContinue: () -> Void
    @Query private var cards: [StudyCard]

    private var exam: Date? { StudyPlan.exam() }
    private var minutes: Int { StudyPlan.dailyMinutes() }
    private var phases: [PlanPhase] { exam.map { PlanPhase.phases(until: $0) } ?? [] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title"))
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                Text(T("plan.sub")).foregroundStyle(Palette.muted)
                VStack(spacing: 0) {
                    row(T("plan.exam"), exam.map { $0.local(date: .long, time: .omitted) } ?? T("plan.exam.none"))
                    Rectangle().fill(Palette.line).frame(height: 1)
                    row(T("plan.minutes"), T("minutes.value", minutes))
                }
                .bogenFeld(padding: 0)
                if !phases.isEmpty { phaseList }
                if isReview, !cards.isEmpty { forecast }
                HStack(alignment: .top, spacing: 10) {
                    Kaestchen(state: .crossed, size: 20)
                    Text(T("plan.how")).font(.subheadline).foregroundStyle(Palette.ink)
                }
                Label(T("plan.private"), systemImage: "lock")
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
            }
            .padding(20)
            .padding(.top, 12)
        }
        .safeAreaInset(edge: .bottom) {
            Button(isReview ? T("common.done") : T("plan.start"), action: onContinue)
                .buttonStyle(.ink)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Palette.paper)
        }
        // Text läuft beim Rollen nicht unter die Uhr.
        .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Palette.paper, ignoresSafeAreaEdges: .top) }
        .bogenHintergrund()
    }

    /// Abschnitte als Linie mit Punkten; der laufende ist gefüllt.
    private var phaseList: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(phases) { phase in
                let isFirst = phase.id == phases.first?.id
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        Circle().fill(isFirst ? Palette.blue : Palette.card)
                            .overlay(Circle().stroke(isFirst ? Palette.blue : Palette.muted, lineWidth: 2))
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

    private var forecast: some View {
        let counts = Repetition.forecast(cards)
        let peak = max(counts.max() ?? 1, 1)
        return VStack(alignment: .leading, spacing: 12) {
            Text(T("plan.forecast")).font(.headline).foregroundStyle(Palette.ink)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(counts.indices, id: \.self) { i in
                    let day = Calendar.current.date(byAdding: .day, value: i, to: .now) ?? .now
                    VStack(spacing: 6) {
                        Text("\(counts[i])").font(.caption.monospacedDigit()).foregroundStyle(Palette.ink)
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(i == 0 ? Palette.blue : Palette.muted.opacity(0.45))
                            .frame(height: max(3, 70 * CGFloat(counts[i]) / CGFloat(peak)))
                        Text(day.local(.dateTime.weekday(.short))).font(.caption).foregroundStyle(Palette.muted)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(day.local(.dateTime.weekday(.wide)) + ": " + TN("decks.count", counts[i]))
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .bogenFeld()
    }

    private func row(_ title: String, _ value: String) -> some View {
        PairRow {
            Text(title).foregroundStyle(Palette.ink)
        } trailing: {
            Text(value).font(.body.monospacedDigit().weight(.semibold)).foregroundStyle(Palette.accentText)
        }
        .padding(16)
    }
}
