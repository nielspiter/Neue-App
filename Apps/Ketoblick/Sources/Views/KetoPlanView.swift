import SwiftUI
import PhotoCore

/// Plan nach dem Fragebogen: die leere Dose mit dem Tagesbudget, dann Hinweise, Stufen und Richtwerte.
struct KetoPlanView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    let onContinue: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Plan aus dem Fragebogen; falls noch keiner gespeichert ist, aus den gespeicherten Antworten berechnen.
    private var plan: KetoPlan { planStore.plan ?? KetoPlan.make(from: OnboardingStore.load()) }

    var body: some View {
        let plan = self.plan
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                PageTitle(plan.limit == nil ? T("plan.title.diary") : T("plan.title"))
                box(plan)
                if plan.hasCaution { PlanCautions(plan: plan) }
                if isLarge { button }
                if let limit = plan.limit { levels(limit) }
                if plan.showsTargets { targets(plan) }
                if plan.showsBodyHint || plan.showsLowWeightNote { BodyHint(plan: plan) }
                // „Müdigkeit und Kopfweh sind häufig“ wäre bei einem Schutz-Hinweis gefährlich; wann ärztliche Hilfe nötig ist, steht immer da.
                if !FirstDays.plan(plan).isEmpty { firstDays(plan) }
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .bottomActions(isFixed: !isLarge) { button }
        .pageGround()
    }

    private var button: some View {
        Button(T("plan.start"), action: onContinue).buttonStyle(MainButtonStyle())
    }

    private func box(_ plan: KetoPlan) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            LunchBox(tiles: [], budget: plan.limit ?? plan.netCarbBudget) { _, _ in EmptyView() } free: { _ in
                VStack(spacing: 2) {
                    if let limit = plan.limit {
                        Text(limit.whole)
                            .font(.system(size: 112, weight: .light))
                            .tracking(-3)
                            .monospacedDigit()
                        Text(T("box.perDay")).font(.body)
                    } else {
                        Text(T("box.noLimit")).font(.title2)
                    }
                }
                .foregroundStyle(Tone.text)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 8)
            }
            .frame(height: isLarge ? 190 : 250)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(plan.limit.map { $0.whole + " " + T("box.perDay") } ?? T("box.noLimit"))
            VStack(alignment: .leading, spacing: 4) {
                if plan.limit != nil { Text(plan.insulinCaution ? T("plan.practice") : T("plan.style.\(plan.style.rawValue)")).font(.body.weight(.semibold)) }
                Text(T("plan.budget.sub")).foregroundStyle(Tone.mute)
            }
            .font(.body)
            .foregroundStyle(Tone.text)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func levels(_ budget: Double) -> some View {
        let more = (budget * 1.5).whole
        return VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("plan.levels.title")).padding(.bottom, 4)
            level(T("plan.levels.fits"), T("plan.levels.upTo", budget.whole), share: 0.9)
            Hairline()
            level(T("plan.levels.over"), T("plan.levels.upTo", more), share: 1.4)
            Hairline()
            level(T("plan.levels.far"), T("plan.levels.above", more), share: 1.9)
        }
    }

    /// Eine Stufe mit kleiner Dose: So weit ragt ein Tag dieser Stufe hinaus.
    private func level(_ title: String, _ limit: String, share: Double) -> some View {
        ValueRow(title, detail: limit) {
            LunchBox(tiles: [BoxTile(id: "day", name: "", net: share)], budget: 1,
                     style: BoxStyle(rim: 3, radius: 14, gap: 1.5, tileRadius: 8, isMini: true, inner: 72))
                .frame(width: 146, height: 40)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 4)
    }

    private func targets(_ plan: KetoPlan) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("plan.targets.title")).padding(.bottom, 4)
            if let protein = plan.shownProtein {
                line(T("macro.protein"), T("unit.g.approx", Self.rounded(protein, to: 5).whole))
                Hairline()
            }
            line(T("macro.fat"), T("unit.g.approx", Self.rounded(plan.fatTarget, to: 10).whole))
            if plan.showsCalories {
                Hairline()
                line(T("macro.kcal"), "≈ " + Self.rounded(plan.kcalTarget, to: 50).whole)
            }
            Text(T(plan.shownProtein == nil ? "plan.targets.source.kidney" : "plan.targets.source", plan.hasDeficit && plan.showsCalories ? T("plan.targets.deficit") : ""))
                .font(.footnote)
                .foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
    }

    private func line(_ title: String, _ value: String) -> some View {
        ValueRow(title) { Text(value).font(.body.monospacedDigit()).foregroundStyle(Tone.text) }
    }

    /// Richtwerte grob runden, damit sie nicht genauer wirken, als sie sind.
    static func rounded(_ value: Double, to step: Double) -> Double { (value / step).rounded() * step }

    private func firstDays(_ plan: KetoPlan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("plan.first.title"))
            ForEach(FirstDays.plan(plan), id: \.self) { keys in
                Text(keys.map { T($0) }.joined(separator: " "))
            }
        }
        .font(.body)
        .foregroundStyle(Tone.text)
        .fixedSize(horizontal: false, vertical: true)
    }
}
