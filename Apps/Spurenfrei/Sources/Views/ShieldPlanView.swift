import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: der eigene Schutzplan. Zeigt, worauf Spurenfrei achtet, wie Spuren gewertet werden und wie
/// man richtig prüft. Danach geht es in die App; die Bezahlseite kommt erst nach dem ersten Ergebnis.
struct ShieldPlanView: View {
    @Environment(\.theme) private var theme
    let onContinue: () -> Void
    private let profile: AllergyProfile

    init(profile: AllergyProfile, onContinue: @escaping () -> Void) {
        self.onContinue = onContinue
        // Nur für Bildschirmfotos (`-seedDemo YES`): Beispielprofil, damit die Seite wie nach dem Fragebogen aussieht.
        if profile.isEmpty && UserDefaults.standard.bool(forKey: "seedDemo") {
            self.profile = AllergyProfile(allergens: [.peanuts, .nuts, .sesame], severity: .severe)
        } else {
            self.profile = profile
        }
    }

    /// Die drei Schritte (Titel, Text). Eigene Zeilen statt der Kern-Karten (D10): keine ausgegrauten "kommenden"
    /// Schritte, denn alle drei gelten gleich.
    static var steps: [(title: String, detail: String)] {
        [
            (T("plan.step1"), T("plan.step1.d")),
            (T("plan.step2"), T("plan.step2.d")),
            (T("plan.step3"), T("plan.step3.d"))
        ]
    }

    /// Ziffer 17 semibold in der Aktionsfarbe (Petrol), Titel 17 semibold fast schwarz, Text 15 grau (#5E6370), mit Dynamic Type
    /// (`.headline` = 17 semibold, `.subheadline` = 15). Trennlinien wie eine Liste.
    private var stepRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(ShieldPlanView.steps.enumerated()), id: \.offset) { index, step in
                if index > 0 { Divider().padding(.leading, 34) }
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text("\(index + 1)")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(theme.accent)
                        .frame(width: 20, alignment: .leading)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title)
                            .font(.headline)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(step.detail)
                            .font(.subheadline)
                            .foregroundStyle(Palette.secondaryInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 12)
                .accessibilityElement(children: .combine)
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.title")).font(theme.font(.largeTitle, weight: .bold))
                    // D16: lesbares Grau (≥ 4,5:1) statt .secondary.
                    Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(Color.readableSecondary)
                }
                .padding(.top, 24)

                Card(padding: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("plan.watch"))
                            .font(theme.font(.footnote, weight: .semibold))
                            .foregroundStyle(Color.readableSecondary)
                        if profile.allergens.isEmpty {
                            Text(T("plan.watch.empty")).font(theme.font(.subheadline)).foregroundStyle(Color.readableSecondary)
                        } else {
                            // Allergene als Text, nicht als Pillen (Prüfrunde 26.12., D1).
                            Text(profile.allergens.map(\.title).formatted(.list(type: .and)))
                                .font(theme.font(.title3, weight: .semibold))
                                .foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Divider()
                        Label(profile.severity.tracesMatter ? T("plan.traces.severe") : T("plan.traces"),
                              systemImage: profile.severity.symbol)
                            .font(theme.font(.subheadline))
                    }
                }

                SectionHeader(T("plan.how"))
                stepRows

                Text(T("plan.footer")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)

                Button(action: onContinue) {
                    Text(T("plan.continue")).frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
            }
            .padding(.horizontal, AppLayout.edge)
            .padding(.bottom, 32)
        }
        .screenBackground()
    }
}
