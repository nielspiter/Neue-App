import SwiftUI
import PhotoCore

/// Einstieg in drei Schritten: was die App tut, wofür, Einwilligung. Danach beginnt sofort die erste Aufnahme.
/// Eigene Seiten statt `OnboardingFlow`, damit Schrift, Band und Sprache dieselben sind wie in der App.
struct WelcomeView: View {
    /// Antwort auf „Wofür?“.
    let onFinish: (String) -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// `-shotQuestion 1` nur für Bildschirmfotos.
    @State private var step = min(2, max(0, UserDefaults.standard.integer(forKey: "shotQuestion")))
    @State private var use = "other"
    @State private var filled: Double = 0

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    switch step {
                    case 0: welcome
                    case 1: purpose
                    default: consent
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            .id(step)
            footer
        }
        .background(P.paper.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Button { move(to: step - 1) } label: {
                Image(systemName: "chevron.left").font(.body.weight(.semibold)).foregroundStyle(P.ink)
                    .iconSize()
                    .frame(width: 44, height: 44, alignment: .leading).contentShape(Rectangle())
            }
            .opacity(step > 0 ? 1 : 0)
            .disabled(step == 0)
            .accessibilityLabel(T("q.back"))
            Spacer()
            Text(T("q.step", step + 1, 3)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 4)
    }

    private func title(_ text: String) -> some View {
        Text(text)
            .font(AppRecipe.Typo.gantari(36, .semibold, relativeTo: .largeTitle))
            .foregroundStyle(P.ink)
            .bigTitle()
    }

    // MARK: 1 – Was die App tut

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            title(T("q.welcome.title")).padding(.top, 20)
            Text(T("q.welcome.sub")).font(.body).foregroundStyle(P.muted).padding(.top, 10)
                .fixedSize(horizontal: false, vertical: true)
            // Das Gesprächsband füllt sich, wie es später bei jeder Aufnahme entsteht, und läuft rechts aus dem Bild.
            ConversationBand(band: ConversationBand.sample, lane: 16)
                .mask(alignment: .leading) { GeometryReader { geo in Rectangle().frame(width: geo.size.width * filled) } }
                .padding(.trailing, -AppRecipe.margin)
                .padding(.top, 34)
                .padding(.bottom, 24)
                .onAppear {
                    if reduceMotion { filled = 1 } else { withAnimation(.easeInOut(duration: 1.8).delay(0.2)) { filled = 1 } }
                }
            // Darunter, was daraus wird: der Anfang einer Abschrift statt einer Liste von Vorteilen.
            ForEach(Array(DemoData.lines("demo.1").prefix(2).enumerated()), id: \.offset) { index, line in
                VStack(alignment: .leading, spacing: 3) {
                    VoiceLine(name: line.speaker ?? "", time: index == 0 ? 0 : 9)
                    Text(line.text).font(.body).foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 14)
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                        .fill(ConversationBand.color(index == 0 ? .first : .me)).frame(width: 3)
                }
                .padding(.vertical, 9)
                .accessibilityElement(children: .combine)
            }
            // Ehrlich dazu: Die Namen im Beispiel kommen nicht von selbst.
            Text(T("speaker.byHand")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    // MARK: 2 – Wofür

    private var purpose: some View {
        VStack(alignment: .leading, spacing: 0) {
            title(T("q.use.title")).padding(.top, 20)
            Text(T("q.use.sub")).font(.body).foregroundStyle(P.muted).padding(.top, 10).padding(.bottom, 20)
                .fixedSize(horizontal: false, vertical: true)
            ForEach([("health", T("q.use.health")), ("school", T("q.use.school")), ("work", T("q.use.work")), ("other", T("q.use.other"))], id: \.0) { id, name in
                Button { use = id; Haptics.tick(); move(to: 2) } label: {
                    HStack {
                        Text(name).font(AppRecipe.Typo.gantari(20, .semibold, relativeTo: .title3)).foregroundStyle(P.ink)
                            .multilineTextAlignment(.leading)
                            .keepsWordsWhole()
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                    }
                    .frame(minHeight: 64)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(P.line).frame(height: 1)
            }
        }
    }

    // MARK: 3 – Einwilligung

    private var consent: some View {
        VStack(alignment: .leading, spacing: 0) {
            title(T("q.consent.title")).padding(.top, 20)
            Text(T("q.consent.sub")).font(.body).foregroundStyle(P.muted).padding(.top, 10)
                .fixedSize(horizontal: false, vertical: true)
            // Der Satz zum Vorlesen, groß wie die Mitschrift bei der Aufnahme.
            Text(AppLanguageChoice.quoted(T("q.consent.phrase")))
                .font(AppRecipe.Typo.gantari(28, .light, relativeTo: .title))
                .foregroundStyle(P.brick)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 16)
                .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 1.5).fill(P.brick).frame(width: 3) }
                .padding(.vertical, 40)
            Text(T("q.consent.b1")).font(.body).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Fuß

    @ViewBuilder
    private var footer: some View {
        if step != 1 {
            VStack(spacing: 10) {
                Button(step == 0 ? T("q.next") : T("q.finish")) {
                    if step == 0 { move(to: 1) } else { onFinish(use) }
                }
                .buttonStyle(.primary)
                .accessibilityIdentifier("welcome.next")
                // Der Preis steht schon hier, nicht erst später.
                if step == 2, !core.purchases.hasAccess {
                    Text(priceHint).font(.caption).foregroundStyle(P.muted).multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, AppRecipe.margin)
            .padding(.bottom, 12)
        }
    }

    private var priceHint: String {
        let free = Allowance.freePerWeek
        if let product = core.purchases.yearly {
            return Self.priceHint(free: free, price: T("plus.perYear", product.displayPrice), trial: core.purchases.trialDays(for: product))
        }
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let config = core.purchases.config
            let sample = config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLanguageChoice.locale))
            return Self.priceHint(free: free, price: T("plus.perYear", sample), trial: config.trialDays)
        }
        #endif
        return T("q.price.unknown", free)
    }

    static func priceHint(free: Int, price: String, trial: Int) -> String {
        trial > 0 ? T("q.price.trial", free, trial, price) : T("q.price", free, price)
    }

    private func move(to next: Int) {
        guard (0...2).contains(next) else { return }
        step = next
    }
}
