import SwiftUI
import PhotoCore

/// Persönlicher Plan nach dem Fragebogen: dasselbe Frühstück in der gewählten Sprache, wie die Tage aussehen und was gratis ist.
struct PlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    private var target: String {
        let code = answers["target"] ?? Lernsprache.standard
        return AppSprache.supported.contains(code) ? code : Lernsprache.standard
    }

    private var minutes: Int { answers.int("minutes") ?? 10 }
    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("plan.title", Lernsprache.name(target))).schrift(.kopf).foregroundStyle(Stil.tinte)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("me.minutes.daily", minutes) + ". " + TN("plan.rounds", Tagesziel.runden(minuten: minutes)))
                        .schrift(.text)
                        .foregroundStyle(Stil.leise)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Stil.rand)
                .padding(.top, 5)
                .padding(.bottom, 14)
                BeispielFoto(szene: "fruehstueck", zustand: ["uovo": .wort, "piatto": .wort, "forchetta": .leer], sprache: target,
                             ausschnitt: .mitte(CGPoint(x: 0.5, y: 0.6), zoom: 1), schrift: Schildschrift.groesse(schriftgroesse))
                    .frame(height: 250)
                VStack(alignment: .leading, spacing: 0) {
                    schritt(T("plan.step1.title"), T("plan.step1.body"))
                    Haarlinie()
                    schritt(T("plan.step2.title"), T("plan.step2.body"))
                    Haarlinie()
                    schritt(T("plan.step3.title"), T("plan.step3.body"))
                    Text(T("paywall.free")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 8)
                if gross { knopf.padding(.top, 20) }
            }
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !gross { knopf.padding(.top, 10).background(Stil.papier.ignoresSafeArea(edges: .bottom)) }
        }
        .wortGrund()
        .unterUhr()
    }

    private var knopf: some View {
        Button(T("plan.start"), action: onContinue)
            .buttonStyle(WortTaste())
            .padding(.horizontal, Stil.rand)
            .padding(.bottom, 12)
    }

    private func schritt(_ titel: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titel).schrift(.textStark).foregroundStyle(Stil.tinte)
            Text(text).schrift(.notiz).foregroundStyle(Stil.leise)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
