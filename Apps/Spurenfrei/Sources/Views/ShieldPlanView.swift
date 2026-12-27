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

    /// Lauf 7 (D49): Symbol je Schritt (Foto, Vergleich, Karte).
    static let stepSymbols: [String] = ["camera.viewfinder", "text.magnifyingglass", "person.text.rectangle"]
    /// Lauf 7 (D49): Seitenrand 24 pt (vorher 20, im Bild 21 px gegenüber 25 px der Karte).
    static let edge: CGFloat = 24
    /// Lauf 7 (D49): Fortschritt, der Fragebogen (3 Schritte) ist fertig.
    static let progressSegments = 3

    /// Lauf 7 (D49): Schritte je eine Zeile mit Symbol (vorher drei dichte Absätze). Der erklärende Satz bleibt für
    /// VoiceOver als Hinweis erhalten.
    private var stepRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(ShieldPlanView.steps.enumerated()), id: \.offset) { index, step in
                if index > 0 { Divider().padding(.leading, 40) }
                HStack(spacing: 14) {
                    Image(systemName: ShieldPlanView.stepSymbols[index % ShieldPlanView.stepSymbols.count])
                        .font(.body.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 26)
                        .accessibilityHidden(true)
                    Text(step.title)
                        .font(.headline)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 13)
                .accessibilityElement(children: .combine)
                .accessibilityHint(step.detail)
            }
        }
    }

    /// Lauf 7 (D49): Schrittanzeige wie im Fragebogen, alle drei Abschnitte voll: „Fertig eingerichtet“.
    private var progress: some View {
        HStack(spacing: 10) {
            HStack(spacing: 4) {
                ForEach(0..<ShieldPlanView.progressSegments, id: \.self) { _ in
                    Capsule().fill(theme.accent).frame(width: 22, height: 4)
                }
            }
            Text(T("plan.progress"))
                .font(theme.font(.footnote, weight: .semibold))
                .foregroundStyle(Palette.secondaryInk)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.progress"))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                progress
                    .padding(.top, 16)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.title")).font(theme.font(.largeTitle, weight: .bold))
                    // D16: lesbares Grau (≥ 4,5:1) statt .secondary.
                    Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(Color.readableSecondary)
                }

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
            }
            .padding(.horizontal, ShieldPlanView.edge)
            .padding(.bottom, 24)
        }
        // Lauf 7 (D49): Knopf fest unten mit Abstand zum Home-Balken (vorher bis y≈897 im Inhalt).
        .safeAreaInset(edge: .bottom) {
            Button(action: onContinue) {
                Text(T("plan.continue")).frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            .padding(.horizontal, ShieldPlanView.edge)
            .padding(.top, 10)
            .padding(.bottom, ShieldPlanView.buttonBottomInset)
            .background(Color(uiColor: .systemGroupedBackground))
        }
        .screenBackground()
    }

    /// Unterer Innenabstand des Knopfs innerhalb der sicheren Fläche: mit dem Home-Balken (34 pt) zusammen mehr als
    /// 34 pt Luft; ohne Home-Balken (Touch-ID-Geräte) mindestens 12 pt.
    static let buttonBottomInset: CGFloat = 12
}
