import SwiftUI
import PhotoCore

/// Rahmen der App: beim allerersten Start (und nach „Einführung zeigen“) zuerst die Begrüßung, danach der Ablauf des Kerns.
struct AppRoot: View {
    /// Schlüssel und Werte wie im Kern (0 = Fragebogen, 1 = Plan, 2 = fertig).
    @AppStorage("core.stage") private var stage = 0
    @AppStorage(AppRoot.seenKey) private var seen = false

    static let seenKey = "rasen.welcomeSeen"

    var body: some View {
        Group {
            if stage == 0 && !seen {
                WelcomeView { withAnimation(.easeInOut) { seen = true } }
                    .transition(.opacity)
            } else {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { _ in Stand.bump() },
                    plan: { answers, next in LawnPlanView(answers: answers, onContinue: next) },
                    main: { RootView() }
                )
                .safeAreaInset(edge: .top, spacing: 0) {
                    if stage == 0 { QuestionStrip(count: AppRecipe.questions.count) }
                }
                .transition(.opacity)
            }
        }
        .tint(AppRecipe.theme.accent)
        .onChange(of: stage) { _, new in
            if new == 0 { seen = false }
        }
    }

    /// Nur für Bildschirmfotos: `-shotStage 0` zeigt die Begrüßung, mit `-shotQuestion n` gleich die Frage.
    static func prepareForShots() {
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: "shotStage") == "0" else { return }
        defaults.set(defaults.object(forKey: "shotQuestion") != nil, forKey: seenKey)
    }
}

/// Über dem Fragebogen: Mit jeder beantworteten Frage mäht der Mäher ein Stück weiter. Die Zahl dazu („3 von 5“) schreibt der Kern.
struct QuestionStrip: View {
    let count: Int
    /// Schlüssel wie im Kern: die Frage, bei der man gerade ist.
    @AppStorage("core.onboarding.index") private var savedIndex = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var index: Int {
        // Nur für Bildschirmfotos (`-shotQuestion 2`).
        let shot = UserDefaults.standard.integer(forKey: "shotQuestion")
        return min(max(savedIndex, shot, 0), count - 1)
    }

    var body: some View {
        // Bei größter Schrift gehört der Platz den Antworten.
        if !typeSize.isAccessibilitySize {
            StripView(height: 72, progress: CGFloat(index + 1) / CGFloat(count + 1))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.7), value: index)
                .background(Rasen.bg)
        }
    }
}

/// Begrüßung: das Rasenjahr mit dem laufenden Monat, darunter was die App tut, an einem Beispiel.
struct WelcomeView: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { proxy in
            if isLarge {
                largePage(field: 150 + proxy.safeAreaInsets.top * 0.7)
            } else {
                // Auf kleinen iPhones wird das Feld niedriger, damit der Text ohne Rollen passt.
                scroll(field: min(max(proxy.size.height - 398, 190), 330) + proxy.safeAreaInsets.top * 0.7)
                    .bottomBar { button }
            }
        }
        .rasenPage()
    }

    private func scroll(field: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                yearField(field)
                VStack(alignment: .leading, spacing: 0) {
                    TitleText(T("welcome.title"))
                    subtitle.padding(.top, 10)
                    example.padding(.top, 24)
                    promise.padding(.top, 18)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Rasen.margin)
                .padding(.top, 14)
                .padding(.bottom, 16)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .top)
    }

    /// Größte Schrift: „Weiter“ steht fest unten, darüber rollt der Rest; im ersten Bild stehen nur ganze Absätze.
    private func largePage(field: CGFloat) -> some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                yearField(field)
                Group {
                    TitleText(T("welcome.title")).padding(.top, 14)
                    subtitle.padding(.top, 10)
                }
                .padding(.horizontal, Rasen.margin)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                Group {
                    example.padding(.top, 24)
                    promise.padding(.top, 18).padding(.bottom, 16)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Rasen.margin)
            }
            button
                .padding(.horizontal, Rasen.margin)
                .padding(.top, 12)
                .padding(.bottom, 14)
        }
        .ignoresSafeArea(edges: .top)
    }

    private func yearField(_ height: CGFloat) -> some View {
        YearField(current: Heute.month, progress: 0.62, height: height, wide: 112, deck: isLarge ? 50 : min(100, height * 0.4), blade: 1.25)
            .overlay(alignment: .top) {
                LinearGradient(colors: [Rasen.bg.opacity(0.72), Rasen.bg.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 70)
            }
            .accessibilityHidden(true)
    }

    private var subtitle: some View {
        Text(T("welcome.sub")).font(.body).foregroundStyle(Rasen.ink).fixedSize(horizontal: false, vertical: true)
    }

    private var promise: some View { Text(T("welcome.promise")).font(.subheadline).foregroundStyle(Rasen.mute) }

    private var example: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            ExamplePhoto()
            VStack(alignment: .leading, spacing: 0) {
                Text(T("welcome.example.title")).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                Text(T("welcome.example.text", Calculator.format(.seedRepair, total: 200))).font(.body).foregroundStyle(Rasen.mute)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var button: some View {
        Button(action: onContinue) { Text(T("welcome.next")) }
            .buttonStyle(PillStyle())
            .accessibilityIdentifier("welcome.next")
    }
}
