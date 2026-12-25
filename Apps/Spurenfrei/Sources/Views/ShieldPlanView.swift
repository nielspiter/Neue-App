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
        Page {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("home.avoid")).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
                if profile.isEmpty {
                    Big(T("home.profile.empty"), 34)
                } else {
                    AvoidWords(words: profile.words)
                }
                traceRule.padding(.vertical, 18)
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
        // Gerollter Text läuft nicht hinter der Uhr weiter.
        .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: 0).background(Palette.page, ignoresSafeAreaEdges: .top) }
    }

    /// Wie Spuren bei mir zählen: Krümel in Beere werden gemieden, graue sind nur ein Hinweis.
    private var traceRule: some View {
        HStack(spacing: 14) {
            if !profile.isEmpty { SeveritySign(tracesCount: profile.severity.tracesMatter, width: 44) }
            Text(profile.isEmpty ? T("plan.watch.empty") : (profile.severity.tracesMatter ? T("plan.traces.severe") : T("plan.traces")))
                .font(.subheadline.weight(.semibold))
        }
        .accessibilityElement(children: .combine)
    }

    private func step(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HairLine().padding(.bottom, 12)
            Text(title).font(.body.weight(.semibold))
            Text(text).font(.subheadline).foregroundStyle(Palette.soft).padding(.top, 2).padding(.bottom, 12)
        }
        .accessibilityElement(children: .combine)
    }
}
