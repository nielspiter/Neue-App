import SwiftUI
import PhotoCore

/// Erste Seite der App: der Winkel zwischen dem Mond von heute und der eigenen Geburt, darunter, was daraus wird.
struct WelcomeView: View {
    let onNext: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Solange der Einstieg nicht begonnen hat; nach „Alle Daten löschen“ wieder.
    static func isShown(stage: Int) -> Bool { stage == 0 }
    /// Danach kommen gleich die Geburtsdaten (Plan-Seite des Kerns). Die Startseite ist „Heute“ und im Profil änderbar.
    static let nextStage = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                WelcomeDome().padding(.top, big ? 8 : 24)
                VStack(alignment: .leading, spacing: 0) {
                    Headline(text: T("welcome.title"))
                    Text(T("welcome.text")).font(InkFont.text(17)).foregroundStyle(Ink.ink).padding(.top, 16)
                    Text(T("welcome.mirror")).font(InkFont.text(17)).foregroundStyle(Ink.ink).padding(.top, 12)
                    Text(T("welcome.local")).font(InkFont.text(15)).foregroundStyle(Ink.mute).padding(.top, 14)
                    // Bei großer Schrift rollen Preis und Knopf mit.
                    if big {
                        price.padding(.top, 20)
                        button.padding(.top, 24)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Ink.gutter)
                .padding(.top, big ? 24 : 40)
            }
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big {
                VStack(spacing: 12) {
                    price
                    button
                }
                .padding(.horizontal, Ink.gutter).padding(.vertical, 10).background(Ink.sheet.ignoresSafeArea())
            }
        }
        .background(Ink.sheet.ignoresSafeArea())
        .coversStatusBar()
        .dynamicTypeSize(...InkFont.largest)
    }

    /// Was gratis ist und was Aspekta Plus kostet, vor der ersten Nutzung.
    @ViewBuilder private var price: some View {
        if !core.purchases.hasAccess {
            Text(Self.priceText(free: core.gate.freeScans, plan: AspektaPlan.first(core.purchases)))
                .font(InkFont.small()).foregroundStyle(Ink.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Ohne Antwort von Apple (`plan` nil) steht kein Betrag da.
    static func priceText(free: Int, plan: AspektaPlan?) -> String {
        guard let plan else { return T("core.onboarding.price.free", free) }
        let period = CoreText.current(plan.isYearly ? "period.year" : "period.month")
        if plan.trialDays > 0 { return T("core.onboarding.price.trial", free, plan.price.glued, period, plan.trialDays) }
        return T("core.onboarding.price", free, plan.price.glued, period)
    }

    private var button: some View {
        InkButton(title: T("welcome.next")) {
            Haptics.tap()
            onNext()
        }
    }
}
