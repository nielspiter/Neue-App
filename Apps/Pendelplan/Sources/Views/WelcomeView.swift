import SwiftUI
import PhotoCore

/// Einstieg: Begrüßung mit Bundesland, dann der Plan-Assistent, dann die App; darüber die Bezahlseite. Eigene Fassung statt
/// `CoreRoot`, weil Begrüßung und Bezahlseite das Bild der zwei Häuser tragen.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @AppStorage(AppRoot.stageKey) private var stage = 0

    /// Schlüssel und Werte wie im Kern (0 = Begrüßung, 1 = Plan, 2 = fertig), damit `core.resetOnboarding()`,
    /// „Einführung noch einmal“ und die Bildschirmfotos (`-shotStage`) wirken.
    static let stageKey = "core.stage"

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 0:
                WelcomeView { withAnimation(.easeInOut) { stage = 1 } }
                    .transition(.opacity)
            case 1:
                PlanWizard(isOnboarding: true) {
                    withAnimation(.easeInOut) { stage = 2 }
                    offerAfterPlan()
                }
                    .transition(.opacity)
            default:
                RootView()
                    .transition(.opacity)
            }
        }
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .dynamicTypeSize(...Style.largestType)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            PlusView { core.isPaywallPresented = false }
                .environment(core)
                .environment(store)
        }
    }

    /// Schlüssel wie im Kern: Von selbst kommt das Angebot nur ein einziges Mal.
    private static let offeredKey = "core.firstOfferShown"

    /// Angebot erst, wenn ein eigener Plan steht; wer „Später“ wählt oder schon Plus hat, bekommt keins.
    static func offersPlus(hasPlan: Bool, hasAccess: Bool, alreadyOffered: Bool) -> Bool {
        hasPlan && !hasAccess && !alreadyOffered
    }

    private func offerAfterPlan() {
        let offered = UserDefaults.standard.bool(forKey: Self.offeredKey)
        guard Self.offersPlus(hasPlan: store.data.plan != nil, hasAccess: core.purchases.hasAccess, alreadyOffered: offered) else { return }
        UserDefaults.standard.set(true, forKey: Self.offeredKey)
        let services = core
        Task { @MainActor in
            // Erst der eigene Plan auf „Heute“, dann das Angebot darüber.
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if !services.purchases.hasAccess { services.isPaywallPresented = true }
        }
    }
}

/// Zwei Seiten: Die erste zeigt das Bild der App (das Licht wandert einmal von Nacht zu Nacht), die zweite fragt das Bundesland.
struct WelcomeView: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onDone: () -> Void
    // `-shotQuestion 1` (nur Bildschirmfotos) beginnt beim Bundesland.
    @State private var showsState = UserDefaults.standard.integer(forKey: "shotQuestion") > 0
    /// "" = noch nichts gewählt oder anderes Land.
    @State private var state = ""
    @State private var lit = 1

    var body: some View {
        Group {
            if showsState { statePage } else { hello }
        }
        .pageBackground()
        .statusBarCover()
        .onAppear { state = store.data.state?.rawValue ?? "" }
    }

    // MARK: Begrüßung

    private var hello: some View {
        let large = typeSize.isAccessibilitySize
        let top: CGFloat = large ? 24 : 64
        // Der Knopf steht immer fest unten; in größter Schrift beginnt ein Absatz, der nicht mehr ganz passt, erst darunter.
        return FooterPage(isPinned: true) {
            FoldColumn(offset: top, isActive: large, limit: 400) {
                SampleStreet(lit: lit, names: ParentNames(me: T("bar.me"), other: "Jana"), look: large ? .week : .intro)
                ScreenTitle(T("welcome.title"))
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, large ? 20 : 30)
                    .takesSlack()
                paragraph(T("welcome.text"), font: Style.text(.body), color: Style.ink)
                paragraph(T("welcome.note"), font: Style.text(.subheadline), color: Style.mute)
            }
            .padding(.top, top)
        } footer: {
            Button(T("common.next")) { withAnimation(.easeInOut) { showsState = true } }
                .buttonStyle(.ink)
        }
        .task {
            // Die Nächte vergehen einmal, dann bleibt das Licht bei dir und es ist ruhig.
            guard !reduceMotion else { return }
            for night in [0, 1, 2, 3, 1] {
                withAnimation(.easeInOut(duration: 0.5)) { lit = night }
                try? await Task.sleep(nanoseconds: 900_000_000)
                if Task.isCancelled { return }
            }
        }
    }

    private func paragraph(_ text: String, font: Font, color: Color) -> some View {
        Text(text)
            .font(font)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 10)
            .takesSlack()
    }

    // MARK: Bundesland

    private var statePage: some View {
        FooterPage(isPinned: true) {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle(T("q.state.title"))
                Text(T("q.state.sub"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                    .padding(.bottom, 14)
                ChoiceRow(title: T("q.state.none"), isOn: state.isEmpty) { state = "" }
                ForEach(GermanState.allCases) { option in
                    ChoiceRow(title: option.officialName, isOn: state == option.rawValue) { state = option.rawValue }
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 14)
        } footer: {
            Button(T("q.finish")) {
                let chosen = GermanState(rawValue: state)
                store.changeHolidays { $0.state = chosen }
                onDone()
            }
            .buttonStyle(.ink)
        }
    }
}
