import SwiftUI
import PhotoCore

/// Persönlicher Plan nach dem Fragebogen: eine Szene in der gewählten Sprache, wie die Tage aussehen und was gratis ist.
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
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("plan.title")).schrift(.kopf).foregroundStyle(Stil.tinte)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("plan.sub", Lernsprache.name(target), minutes) + " " + TN("plan.rounds", Tagesziel.runden(minuten: minutes)))
                            .schrift(.text)
                            .foregroundStyle(Stil.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    WillkommensBild(szene: "cafe", hoehe: 190, schilder: 4, sprache: target)
                    VStack(alignment: .leading, spacing: 0) {
                        schritt(T("plan.step1.title"), T("plan.step1.body"))
                        schritt(T("plan.step2.title"), T("plan.step2.body"))
                        schritt(T("plan.step3.title"), T("plan.step3.body"), letzter: true)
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
                .padding(.horizontal, Stil.rand)
                .padding(.vertical, 12)
        }
        .wortGrund()
        .unterUhr()
    }

    private func schritt(_ titel: String, _ text: String, letzter: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(titel).schrift(.textStark).foregroundStyle(Stil.tinte)
            Text(text).schrift(.text).foregroundStyle(Stil.leise)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { if !letzter { Rectangle().fill(Stil.regel).frame(height: Stil.haar) } }
    }
}
