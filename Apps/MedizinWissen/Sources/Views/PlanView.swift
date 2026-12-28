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
    private var phases: [PlanPhase] { exam.map { PlanPhase.phases(until: $0, start: StudyPlan.start()) } ?? [] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageTitle(T("plan.title"))
                Text(T("plan.sub")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    // Mit Abschnitten steht der Prüfungstag am Ende der Zeitleiste.
                    if phases.isEmpty { row(T("plan.exam"), exam.map { $0.local(date: .long, time: .omitted) } ?? T("plan.exam.none")) }
                    row(T("plan.minutes"), T("minutes.value", minutes))
                }
                if !phases.isEmpty { timeline }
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

    /// Eine durchgehende Linie von heute bis zur Prüfung: gefüllter Punkt = hier bist du, Ringe kommen noch, kleine Punkte sind Wochen.
    private var timeline: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(phases) { phase in
                let isNow = phase.id == phases.first?.id
                VStack(alignment: .leading, spacing: 4) {
                    PairRow {
                        Text(title(phase.kind)).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    } trailing: {
                        Text(T("plan.until", phase.end.local(.dateTime.day().month(.wide)))).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Text(detail(phase.kind)).font(.subheadline).foregroundStyle(Palette.muted)
                }
                .padding(.bottom, 26)
                .modifier(TimelineStop(kind: isNow ? .now : .later, weeks: phase.weeks))
            }
            if let exam {
                PairRow {
                    Text(T("plan.exam")).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                } trailing: {
                    Text(exam.local(date: .long, time: .omitted)).font(.subheadline).foregroundStyle(Palette.muted)
                }
                .modifier(TimelineStop(kind: .end, weeks: 0))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 4)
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

/// Eine Haltestelle der Zeitleiste: Punkt auf Höhe der ersten Zeile, die Linie läuft ohne Lücke zur nächsten weiter.
private struct TimelineStop: ViewModifier {
    enum Kind { case now, later, end }
    let kind: Kind
    /// Wochen bis zur nächsten Haltestelle.
    let weeks: Int
    @ScaledMetric(relativeTo: .body) private var center: CGFloat = 11

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 30)
            .background(alignment: .topLeading) {
                Canvas { context, size in draw(context, size) }
                    .frame(width: 16)
                    .accessibilityHidden(true)
            }
            .accessibilityElement(children: .combine)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let x = size.width / 2
        let top: CGFloat = kind == .now ? center : 0
        let bottom: CGFloat = kind == .end ? center : size.height
        var line = Path()
        line.move(to: CGPoint(x: x, y: top))
        line.addLine(to: CGPoint(x: x, y: bottom))
        context.stroke(line, with: .color(Palette.muted.opacity(0.45)), lineWidth: 2)

        // Die nächste Haltestelle liegt um `center` tiefer als dieser Abschnitt.
        let step = size.height / CGFloat(max(weeks, 1))
        if weeks > 1, step >= 8 {
            for week in 1..<weeks {
                let y = center + CGFloat(week) * step
                if y + 3 <= size.height { dot(context, CGPoint(x: x, y: y), radius: 3, color: Palette.muted) }
            }
        }

        let middle = CGPoint(x: x, y: center)
        if kind == .now {
            dot(context, middle, radius: 7, color: Palette.ink)
        } else {
            dot(context, middle, radius: 7, color: kind == .end ? Palette.ink : Palette.muted)
            dot(context, middle, radius: 5, color: Palette.paper)
        }
    }

    private func dot(_ context: GraphicsContext, _ middle: CGPoint, radius: CGFloat, color: Color) {
        let box = CGRect(x: middle.x - radius, y: middle.y - radius, width: 2 * radius, height: 2 * radius)
        context.fill(Path(ellipseIn: box), with: .color(color))
    }
}
