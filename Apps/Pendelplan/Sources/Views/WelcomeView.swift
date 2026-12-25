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
                PlanWizard(isOnboarding: true) { withAnimation(.easeInOut) { stage = 2 } }
                    .transition(.opacity)
            default:
                RootView()
                    .transition(.opacity)
            }
        }
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            PlusView { core.isPaywallPresented = false }
                .environment(core)
                .environment(store)
        }
    }
}

/// Zwei Seiten: Die erste zeigt das Bild der App (das Licht wandert von Nacht zu Nacht), die zweite fragt das Bundesland.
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
        .timecardBackground()
        .statusBarCover(showsState ? Style.background : Style.homeTint(.me))
        .onAppear { state = store.data.state?.rawValue ?? "" }
    }

    // MARK: Begrüßung

    private var hello: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Brand.name)
                            .font(Style.text(.subheadline, weight: .semibold))
                            .foregroundStyle(Style.ink.opacity(0.72))
                        ScreenTitle(T("welcome.title"))
                        Text(T("welcome.text"))
                            .font(Style.text(.body))
                            .foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, typeSize.isAccessibilitySize ? 14 : 48)
                    .padding(.bottom, typeSize.isAccessibilitySize ? 24 : 64)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .sky(Style.homeTint(.me))
                    SampleStreet(lit: lit, height: typeSize.isAccessibilitySize ? Style.streetHeight : 190,
                                 names: ParentNames(me: T("bar.me"), other: "Jana"))
                    Text(T("welcome.note"))
                        .font(Style.text(.body))
                        .foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 24)
                }
                .padding(.bottom, 26)
            }
            .scrollBounceBehavior(.basedOnSize)
            BottomBar {
                Button(T("common.next")) { withAnimation(.easeInOut) { showsState = true } }
                    .buttonStyle(BlockButtonStyle.ink)
            }
        }
        .task {
            // Zwei Nächte vergehen, dann bleibt es ruhig.
            guard !reduceMotion else {
                lit = 3
                return
            }
            for night in 2...3 {
                try? await Task.sleep(nanoseconds: 900_000_000)
                if Task.isCancelled { return }
                withAnimation(.easeInOut(duration: 0.5)) { lit = night }
            }
        }
    }

    // MARK: Bundesland

    private var statePage: some View {
        VStack(spacing: 0) {
            ScrollView {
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
                .padding(.bottom, 26)
            }
            BottomBar {
                Button(T("q.finish")) {
                    let chosen = GermanState(rawValue: state)
                    store.update { $0.state = chosen }
                    onDone()
                }
                .buttonStyle(BlockButtonStyle.ink)
            }
        }
    }
}
