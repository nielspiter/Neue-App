import SwiftUI
import PhotoCore

/// Nach den zwei Fragen: worauf Spurenfrei achtet, wie Spuren zählen und wie man richtig prüft. Danach öffnet sich die Kamera;
/// die Bezahlseite kommt erst nach dem ersten Ergebnis.
struct ShieldPlanView: View {
    let onContinue: () -> Void
    private let profile: AllergyProfile

    init(profile: AllergyProfile, onContinue: @escaping () -> Void) {
        self.onContinue = onContinue
        // Nur für Bildschirmfotos (`-seedDemo YES`): Beispielprofil, damit die Seite wie nach dem Fragebogen aussieht.
        self.profile = UserDefaults.standard.bool(forKey: "seedDemo") ? ScreenshotSupport.sampleProfile : profile
    }

    var body: some View {
        NavigationStack {
            Page {
                VStack(alignment: .leading, spacing: 6) {
                    Lead(T("home.avoid"))
                    if profile.isEmpty {
                        Big(T("home.profile.empty"), 34)
                    } else {
                        AvoidWords(words: profile.words)
                    }
                    Text(profile.isEmpty ? T("plan.watch.empty") : (profile.severity.tracesMatter ? T("plan.traces.severe") : T("plan.traces")))
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                .padding(.horizontal, sideMargin)
                .padding(.top, 8)
                .padding(.bottom, 20)
                .berryPlane()
                CrumbleEdge(recipe: .short(seed: 5))
                VStack(alignment: .leading, spacing: 18) {
                    step(T("plan.step1"), T("plan.step1.d"))
                    step(T("plan.step2"), T("plan.step2.d"))
                    step(T("plan.step3"), T("plan.step3.d"))
                    Text(T("plan.footer")).font(.footnote).foregroundStyle(Palette.soft)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, sideMargin)
                .padding(.top, 8)
            } actions: {
                Button(T("home.first"), action: onContinue).buttonStyle(.ink)
            }
            .pageBar(onBerry: true)
            .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: "") } }
        }
    }

    private func step(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.body.weight(.semibold))
            Text(text).font(.subheadline).foregroundStyle(Palette.soft)
        }
        .accessibilityElement(children: .combine)
    }
}
