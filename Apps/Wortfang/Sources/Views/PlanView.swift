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
                    Text(T("plan.title")).textRole(.title).foregroundStyle(Stil.tinte)
                    Text(T("plan.sub", Lernsprache.name(target), minutes))
                        .textRole(.body)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: Stil.abstand) {
                        schritt(1, T("plan.step1.title"), T("plan.step1.body"))
                        schritt(2, T("plan.step2.title"), T("plan.step2.body"))
                        schritt(3, T("plan.step3.title"), T("plan.step3.body"))
                    }
                    Text(T("plan.free"))
                        .textRole(.note)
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
            Text("\(nummer)")
                .textRole(.bodyStrong)
                .foregroundStyle(Stil.aufAkzent)
                .frame(width: 30, height: 30)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Stil.akzent))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(titel).textRole(.bodyStrong).foregroundStyle(Stil.tinte)
                Text(text).textRole(.note).foregroundStyle(Stil.leise).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Stil.abstand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wortFlaeche()
    }
}
