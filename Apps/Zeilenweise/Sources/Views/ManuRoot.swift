import SwiftUI
import PhotoCore

/// Einstieg: Beispielzeilen, Zielsprache, dann gleich die Kamera. Wie `CoreRoot` des Kerns, aber mit eigenem Einstieg und eigener
/// Bezahlseite.
struct ManuRoot: View {
    /// Dieselbe Stufe wie im Kern: 0 Einstieg, 2 App (1 gibt es hier nicht).
    @AppStorage("core.stage") private var stage = 0
    @Environment(CoreServices.self) private var core
    @State private var asksLanguage = UserDefaults.standard.integer(forKey: "shotQuestion") > 0
    let onLanguageChange: () -> Void

    var body: some View {
        @Bindable var core = core
        Group {
            if stage != 0 {
                RootView(onLanguageChange: onLanguageChange)
            } else if asksLanguage {
                TargetPage(onBack: { withAnimation(.easeInOut) { asksLanguage = false } }, onDone: start)
            } else {
                WelcomePage { withAnimation(.easeInOut) { asksLanguage = true } }
            }
        }
        .transition(.opacity)
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            ManuPaywall { core.isPaywallPresented = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
                .environment(\.locale, AppLang.locale)
        }
    }

    private func start() {
        core.wantsImmediateScan = true
        withAnimation(.easeInOut) { stage = 2 }
        // Nach „Alle Daten löschen“ beginnt der Einstieg wieder vorn.
        asksLanguage = false
    }
}

extension CoreServices {
    /// Die Bezahlseite zeigen, sobald der Foto-Ablauf darüber ganz geschlossen ist.
    func offerPaywallSoon() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            isPaywallPresented = true
        }
    }
}

/// Erste Seite: eine alte Zeile, darunter was sie heißt. Mehr braucht es nicht, um die App zu verstehen.
struct WelcomePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void
    private let sample = Samples.sources().first

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let sample { letter(sample) }
                    Spacer(minLength: 28)
                    words
                    if typeSize.isAccessibilitySize { privacy.padding(.horizontal, StyleMetrics.margin).padding(.vertical, 24) }
                }
                .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .topLeading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .deskBackground()
        .keepsClockClear()
        .safeAreaInset(edge: .bottom, spacing: 0) { footer.background(Ink.desk.ignoresSafeArea(edges: .bottom)) }
    }

    private func letter(_ sample: PageSource) -> some View {
        let lines = sample.page.reading.lines
        return VStack(alignment: .leading, spacing: 0) {
            SourceBand(source: sample, lines: Array(lines.prefix(1))).padding(.top, 18)
            Text(T("q.welcome.sample")).font(Typo.medium(26, .title1)).foregroundStyle(Ink.text).lineSpacing(1)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, StyleMetrics.margin).padding(.vertical, 18)
            // Bei sehr großer Schrift genügt die eine Zeile, damit der Text darunter nah bleibt.
            if !typeSize.isAccessibilitySize {
                SourceBand(source: sample, lines: Array(lines.dropFirst().prefix(5)))
            }
            Text(T("q.welcome.source")).font(Typo.small).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, StyleMetrics.margin).padding(.top, 12)
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("q.welcome.title")).font(Typo.bold(34, .largeTitle)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub", AppRecipe.freePages)).font(Typo.body).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, StyleMetrics.margin)
    }

    /// „Weiter“ steht immer im ersten Bild; bei sehr großer Schrift rollt nur der Hinweis mit.
    private var footer: some View {
        VStack(spacing: 12) {
            Button(action: onNext) { Text(T("q.next")).frame(maxWidth: .infinity) }.buttonStyle(BlockButtonStyle(filled: true))
            if !typeSize.isAccessibilitySize { privacy }
        }
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.top, 14)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity)
    }

    private var privacy: some View {
        Text(T("q.welcome.foot")).font(Typo.sans(13, .footnote)).foregroundStyle(Ink.muted)
            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .center).fixedSize(horizontal: false, vertical: true)
    }
}

/// Zweite Seite: in welche Sprache übersetzt wird. Unter der alten Zeile wechselt der Satz mit der Wahl. Vorgewählt ist die Sprache
/// der App; sie steht oben, damit die Wahl gleich zu sehen ist.
struct TargetPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onBack: () -> Void
    let onDone: () -> Void
    @State private var target = TargetLanguage.current
    @State private var codes = [TargetLanguage.current] + AppLang.codes.filter { $0 != TargetLanguage.current }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onBack) { RoundSymbol(symbol: "chevron.left") }.buttonStyle(.plain).accessibilityLabel(T("common.back"))
                .padding(.horizontal, StyleMetrics.margin).padding(.vertical, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("q.target.title")).font(Typo.screenTitle).foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    TargetSample(language: target).padding(.horizontal, -StyleMetrics.margin).padding(.top, 14).padding(.bottom, 8)
                    ForEach(codes, id: \.self) { code in row(code) }
                    Text(T("q.target.sub")).font(Typo.small).foregroundStyle(Ink.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 18)
                }
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.top, 12)
                .padding(.bottom, StyleMetrics.endPadding)
            }
        }
        .deskBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            button.padding(.horizontal, StyleMetrics.margin).padding(.vertical, 12).background(Ink.desk.ignoresSafeArea(edges: .bottom))
                .fadesContentAbove()
        }
    }

    private func row(_ code: String) -> some View {
        let isOn = code == target
        return Button {
            Haptics.tick()
            target = code
        } label: {
            ListRow(title: code == "de" ? T("lang.de.modern") : AppLang.name(code)) { ChoiceMark(isOn: isOn) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private var button: some View {
        Button {
            TargetLanguage.choose(target)
            onDone()
        } label: {
            // Bei sehr großer Schrift nur „Fotografieren“, wie auf „Lesen“.
            Label(T(typeSize.isAccessibilitySize ? "scan.button" : "q.finish"), systemImage: "camera")
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(BlockButtonStyle(filled: true))
    }
}
