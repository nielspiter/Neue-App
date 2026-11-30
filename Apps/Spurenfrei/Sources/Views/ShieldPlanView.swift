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

    private var steps: [RoadmapStep] {
        [
            RoadmapStep(id: "s1", title: T("plan.step1"), detail: T("plan.step1.d"), state: .current, systemImage: "arrow.uturn.backward.circle"),
            RoadmapStep(id: "s2", title: T("plan.step2"), detail: T("plan.step2.d"), state: .upcoming, systemImage: "text.magnifyingglass"),
            RoadmapStep(id: "s3", title: T("plan.step3"), detail: T("plan.step3.d"), state: .upcoming, systemImage: "person.text.rectangle.fill")
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.title")).font(theme.font(.largeTitle, weight: .bold))
                    Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
                }
                .padding(.top, 24)

                Card(padding: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label(T("plan.watch"), systemImage: "checkmark.shield.fill")
                            .font(theme.font(.headline, weight: .semibold))
                            .foregroundStyle(theme.accent)
                        if profile.allergens.isEmpty {
                            Text(T("plan.watch.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        } else {
                            FlowLayout(spacing: 8) {
                                ForEach(profile.allergens) { allergen in
                                    HStack(spacing: 6) {
                                        AllergenLetter(allergen: allergen, tint: theme.accent)
                                        Text(allergen.title).font(theme.font(.subheadline, weight: .semibold))
                                    }
                                    .padding(.trailing, 10)
                                    .padding(3)
                                    .background(Capsule().fill(theme.accent.opacity(0.1)))
                                }
                            }
                        }
                        Divider()
                        Label(profile.severity.tracesMatter ? T("plan.traces.severe") : T("plan.traces"),
                              systemImage: profile.severity.symbol)
                            .font(theme.font(.subheadline))
                    }
                }

                SectionHeader(T("plan.how"))
                RoadmapView(steps: steps, style: .cards)

                Text(T("plan.footer")).font(theme.font(.footnote)).foregroundStyle(.secondary)

                Button(action: onContinue) {
                    Text(T("plan.continue")).frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .screenBackground()
    }
}
