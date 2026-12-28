import SwiftUI
import PhotoCore

/// Einstieg und Hauptbereich. Wie `CoreRoot` des Kerns, aber mit eigenen Seiten (Knoten, Schriftgröße, Vorlesen) und eigener Bezahlseite.
/// Keine Plan-Seite: Nach dem Einstieg kommt sofort „Fragen“.
struct KlariloRoot: View {
    /// Dieselbe Stufe wie im Kern: 0 Einstieg, 2 App (1 gibt es hier nicht). „Alle Daten löschen“ setzt sie zurück.
    @AppStorage("core.stage") private var stage = 0
    @Environment(CoreServices.self) private var core
    @Environment(Asker.self) private var asker
    @State private var page = ScreenshotSupport.introPage

    var body: some View {
        @Bindable var core = core
        ZStack {
            if stage != 0 {
                RootView().transition(.opacity)
            } else {
                switch page {
                case 0: WelcomePage { show(1) }.transition(.opacity)
                case 1: SizePage(onBack: { show(0) }, onNext: { show(2) }).transition(.opacity)
                default: ReadAloudPage(onBack: { show(1) }, onFinish: finish).transition(.opacity)
                }
            }
        }
        .background(Look.paper.ignoresSafeArea())
        .tint(Look.accent)
        .environment(\.theme, AppRecipe.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented, onDismiss: { asker.paywallClosed() }) {
            KlariloPaywall(after: asker.paywallAfter ?? ScreenshotSupport.paywallAfter) { core.isPaywallPresented = false }.keepsTextSize()
        }
    }

    private func show(_ next: Int) {
        withAnimation(.easeInOut(duration: 0.25)) { page = next }
    }

    private func finish(readsAloud: Bool) {
        let size = UserDefaults.standard.string(forKey: Prefs.textSize) ?? TextSize.large.rawValue
        let answers = OnboardingAnswers(values: ["textSize": size, "readAloud": readsAloud ? "yes" : "no"])
        OnboardingStore.save(answers)
        AppRecipe.apply(answers)
        asker.path = []
        withAnimation(.easeInOut(duration: 0.25)) { stage = 2 }
        // Nach „Alle Daten löschen“ beginnt der Einstieg wieder vorn.
        page = 0
    }
}

/// Erste Seite: ein Knoten. Beim Weitergehen zieht er sich gerade; so ist die ganze App erklärt.
struct WelcomePage: View {
    let onNext: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pull: Double = 0
    @State private var isLeaving = false

    var body: some View {
        GeometryReader { proxy in
            let top = proxy.safeAreaInsets.top
            // Der Knoten nimmt den Platz über dem Text; auf kleinen iPhones und bei großer Schrift wird er kleiner.
            let free = proxy.size.height + top - (typeSize.isAccessibilitySize ? 460 : 250)
            let scale = min(max(free / 502, 0.44), 1.05)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    KnotCord(pull: pull, scale: scale, entersCentered: top > 30)
                        .padding(.top, -(KnotCord.overhang * scale + top))
                        .frame(maxWidth: .infinity)
                    Spacer(minLength: 22)
                    Text(T("q.welcome.title"))
                        .font(Look.screenTitle)
                        .tracking(-0.8)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("q.welcome.sub"))
                        .font(Look.lead)
                        .foregroundStyle(Look.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }
                .padding(.horizontal, Look.gutter)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .topLeading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Look.paper.ignoresSafeArea())
        .fixedFoot {
            Button(T("q.next"), action: leave)
                .buttonStyle(.word)
                .disabled(isLeaving)
                .padding(.horizontal, Look.gutter)
                .padding(.vertical, 12)
        }
    }

    private func leave() {
        guard !isLeaving else { return }
        Haptics.tap()
        guard !reduceMotion else { return onNext() }
        isLeaving = true
        withAnimation(.easeInOut(duration: 0.6)) { pull = 1 }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            onNext()
        }
    }
}

/// Zweite Seite: Schriftgröße. Jede Wahl gilt sofort, auch für diese Seite.
struct SizePage: View {
    let onBack: () -> Void
    let onNext: () -> Void
    @AppStorage(Prefs.textSize) private var textSize = TextSize.large.rawValue

    private static let order: [TextSize] = [.large, .larger, .largest, .system]

    var body: some View {
        IntroPage(title: T("q.size.title"), text: T("q.size.sub"), onBack: onBack) {
            ForEach(Self.order) { size in
                ChoiceRow(title: size.title, isOn: size.rawValue == textSize, showsLine: size != Self.order.last) {
                    textSize = size.rawValue
                }
            }
        } foot: {
            Button(T("q.next"), action: onNext).buttonStyle(.word)
        }
    }
}

/// Dritte Seite: Vorlesen. Hier steht auch schon ehrlich, was gratis ist und was Premium kostet.
struct ReadAloudPage: View {
    @Environment(CoreServices.self) private var core
    let onBack: () -> Void
    let onFinish: (Bool) -> Void
    @State private var readsAloud = true

    var body: some View {
        IntroPage(title: T("q.read.title"), text: T("q.read.sub"), onBack: onBack) {
            ChoiceRow(title: T("q.read.yes"), isOn: readsAloud) { readsAloud = true }
            ChoiceRow(title: T("q.read.no"), isOn: !readsAloud, showsLine: false) { readsAloud = false }
            Text(priceHint)
                .smallText()
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
        } foot: {
            Button(T("q.finish")) { onFinish(readsAloud) }.buttonStyle(.word)
        }
    }

    /// Der Preis kommt von Apple; ohne Antwort steht keiner da.
    private var priceHint: String {
        let purchases = core.purchases
        if let product = purchases.yearly ?? purchases.monthly {
            let period = coreText(product.id == purchases.config.yearlyID ? "period.year" : "period.month")
            return Self.priceHint(price: product.displayPrice, period: period, trialDays: purchases.trialDays(for: product))
        }
        #if DEBUG
        // Automatische Bildschirmfotos: Im Simulator liefert Apple keinen Preis, dann der geplante.
        if ScreenshotSupport.isShot {
            let config = purchases.config
            let price = config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLanguageChoice.locale))
            return Self.priceHint(price: price, period: coreText("period.year"), trialDays: config.trialDays)
        }
        #endif
        return coreText("onboarding.price.nofree.unknown")
    }

    private static func priceHint(price: String, period: String, trialDays: Int) -> String {
        trialDays > 0
            ? coreText("onboarding.price.nofree.trial", price, period, trialDays)
            : coreText("onboarding.price.nofree", price, period)
    }
}

/// Gerüst der beiden Fragen: „Zurück“, Überschrift, Satz, Auswahl, fester Knopf.
struct IntroPage<Content: View, Foot: View>: View {
    let title: String
    let text: String
    let onBack: () -> Void
    let content: Content
    let foot: Foot

    init(title: String, text: String, onBack: @escaping () -> Void, @ViewBuilder content: () -> Content, @ViewBuilder foot: () -> Foot) {
        self.title = title
        self.text = text
        self.onBack = onBack
        self.content = content()
        self.foot = foot()
    }

    var body: some View {
        PageScroll(pinned: {
            Button(action: onBack) { PillLabel(title: T("common.back"), symbol: "chevron.left") }
                .buttonStyle(.plain)
                .padding(.leading, Look.gutter)
                .padding(.vertical, 6)
        }) { _ in
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(Look.screenTitle)
                    .tracking(-0.8)
                    .foregroundStyle(Look.ink)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(text)
                    .font(Look.lead)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                    .padding(.bottom, 18)
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Look.gutter)
            .padding(.top, 76)
            .padding(.bottom, 24)
        }
        .fixedFoot {
            foot
                .padding(.horizontal, Look.gutter)
                .padding(.vertical, 12)
        }
    }
}

/// Auswahlzeile: Kreis und Wort.
struct ChoiceRow: View {
    let title: String
    let isOn: Bool
    var showsLine = true
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            HStack(spacing: 14) {
                ChoiceMark(isOn: isOn)
                Text(title)
                    .font(isOn ? Look.bodyStrong : Look.body)
                    .foregroundStyle(Look.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 64)
            .overlay(alignment: .bottom) {
                if showsLine { Rectangle().fill(Look.rule).frame(height: Look.hairline) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Kreis der Auswahl: gewählt ein kräftiger grüner Ring.
struct ChoiceMark: View {
    let isOn: Bool

    var body: some View {
        Circle()
            .strokeBorder(isOn ? Look.accent : Look.mute, lineWidth: isOn ? 8 : 2)
            .frame(width: 26, height: 26)
            .accessibilityHidden(true)
    }
}
