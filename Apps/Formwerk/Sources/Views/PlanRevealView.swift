import SwiftUI
import PhotoCore

/// „Dein 12-Wochen-Plan“: Ziel, Termine als Zeitstrahl, Training, Schwerpunkt. Kein künstliches Warten.
struct PlanRevealView: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    let onContinue: () -> Void

    var body: some View {
        Group {
            if let plan = planStore.plan {
                reveal(plan)
            } else {
                // Ohne Plan (z. B. alte Fassung) nicht hängen bleiben.
                Button(T("plan.cta"), action: onContinue).buttonStyle(.formMain).padding(24)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Ink.ground.ignoresSafeArea())
        .onAppear { ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges) }
    }

    private func reveal(_ plan: BodyPlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageTitle(T("plan.title"))
                Text(T("plan.subtitle", plan.effectiveGoal.title, plan.blockEnd.longDay)).font(.body).foregroundStyle(Ink.sub)
                // Die Beispiel-Linie steht auf dem ersten Tag des Maßbands: Hier beginnt es.
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .center, spacing: 12) {
                        GapFigure(newest: ExampleBody.curve(), place: FigurePlace(height: 192, axisX: 46, crownY: ContourShape.inset), lineWidth: 2.4)
                            .frame(width: 92, height: 200)
                        Text(T("pay.drawn")).font(.footnote).foregroundStyle(Ink.sub)
                    }
                    .padding(.leading, -8)
                    .padding(.bottom, -ContourShape.inset - WeekTape.baseline)
                    WeekTape(plan: plan, done: plan.checkInDates.map { _ in false }, now: plan.startDate, gap: 0...0.2, showsDates: true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("plan.dates")).font(.title3.weight(.semibold)).foregroundStyle(Ink.text)
                    Text(rhythm(plan)).font(.subheadline).foregroundStyle(Ink.sub)
                }
                Hairline()
                fact(T("plan.training"), T("plan.training.value", plan.trainingDays))
                Hairline()
                fact(T("plan.focus"), focus(plan))
                Hairline()
                // In dieser Zeit wertet Formwerk nichts aus: dann auch nichts versprechen.
                // Früher eine eigene Seite im Fragebogen; Kleidung und Haltung nennt die Kamera.
                if !plan.pausesAssessment {
                    fact(T("q.ready.title"), T("q.ready.b1"))
                    Hairline()
                }
                fact(T("plan.each"), plan.pausesAssessment ? T("plan.each.pause") : T("plan.each.value"))
                if let care = Care.needed(plan: plan, analysis: nil) {
                    CareNote(text: care.text)
                } else if plan.wellbeingCaution {
                    CareNote(text: T("care.onboarding"))
                } else if plan.effectiveGoal == .defined {
                    Text(T("plan.defined.note")).font(.footnote).foregroundStyle(Ink.sub)
                }
                // Ein Wert, der aus dem Gewicht kommt: weg, wenn jemand keine Zahlen sehen will.
                if !plan.hidesNumbers {
                    Text(T("plan.protein", Int(plan.proteinLow), Int(plan.proteinHigh))).font(.footnote).foregroundStyle(Ink.sub)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 640, alignment: .leading)
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 28)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity)
        }
        .coversStatusBar()
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
    }

    private func rhythm(_ plan: BodyPlan) -> String {
        switch plan.rhythmWeeks {
        case 1: return T("plan.rhythm.1")
        case 4: return T("plan.rhythm.4")
        default: return T("plan.rhythm.2")
        }
    }

    private func focus(_ plan: BodyPlan) -> String {
        let names = plan.focusWish.map { BodyRegion.title(for: $0) }
        return names.isEmpty ? T("plan.focus.open") : names.joined(separator: ", ")
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline).foregroundStyle(Ink.sub)
            Text(value).font(.body.weight(.medium)).foregroundStyle(Ink.text)
        }
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            VStack(spacing: 8) {
                Button(T("plan.cta"), action: onContinue).buttonStyle(.formMain)
                // Preis vor dem ersten Foto nennen (Soll V1, Messlatte A2).
                if !core.purchases.hasAccess, Care.allowsAssessment(plan: planStore.plan) {
                    Text(priceLine)
                        .font(.caption)
                        .foregroundStyle(Ink.sub)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background(Ink.ground)
        .softEdge()
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Einen Betrag nennt die App nur, wenn er vom App Store kommt.
    private var priceLine: String {
        if let price = ScreenshotSupport.yearlyPrice(core.purchases) {
            return T("plan.price", core.gate.freeScans, price)
        }
        return T("plan.price.unknown", core.gate.freeScans)
    }
}
