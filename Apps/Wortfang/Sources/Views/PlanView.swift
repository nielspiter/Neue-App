import SwiftUI
import PhotoCore

/// Persönlicher Plan nach dem Fragebogen: Lernsprache, Minuten am Tag, wie Wortfang wiederholt, was gratis ist.
struct PlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var target: String {
        let code = answers["target"] ?? Lernsprache.standard
        return AppSprache.supported.contains(code) ? code : Lernsprache.standard
    }

    private var minutes: Int { answers.int("minutes") ?? 10 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    Text(T("plan.title")).schrift(.kopf).foregroundStyle(Stil.tinte)
                    Text(T("plan.sub", Lernsprache.name(target), minutes))
                        .schrift(.text)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: Stil.abstand) {
                        schritt(1, T("plan.step1.title"), T("plan.step1.body"))
                        schritt(2, T("plan.step2.title"), T("plan.step2.body"))
                        schritt(3, T("plan.step3.title"), T("plan.step3.body"))
                    }
                    Text(T("plan.free"))
                        .schrift(.notiz)
                        .foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Stil.rand)
            }
            Button(T("plan.start"), action: onContinue)
                .buttonStyle(WortTaste())
                .padding(Stil.rand)
        }
        .wortGrund()
    }

    private func schritt(_ nummer: Int, _ titel: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: Stil.abstand) {
            PraegeBand(text: "\(nummer)", rolle: .bandZahl)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(titel).schrift(.textStark).foregroundStyle(Stil.tinte)
                Text(text).schrift(.notiz).foregroundStyle(Stil.leise).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Stil.abstand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wortFlaeche()
    }
}
