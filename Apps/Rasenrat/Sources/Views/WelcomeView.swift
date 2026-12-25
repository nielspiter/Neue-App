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

/// Begrüßung: das Rasenjahr mit dem laufenden Monat, darunter was die App tut, an einem Beispiel.
struct WelcomeView: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { proxy in
            if isLarge {
                scroll(field: 150 + proxy.safeAreaInsets.top * 0.7)
            } else {
                // Auf kleinen iPhones wird das Feld niedriger, damit der Text ohne Rollen passt.
                scroll(field: min(max(proxy.size.height - 390, 190), 330) + proxy.safeAreaInsets.top * 0.7)
                    .bottomBar { button }
            }
        }
        .rasenPage()
    }

    private func scroll(field: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                YearField(current: Heute.month, progress: 0.62, height: field, wide: 112, deck: isLarge ? 50 : min(100, field * 0.4), blade: 1.25)
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Rasen.bg.opacity(0.72), Rasen.bg.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 70)
                    }
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    TitleText(T("welcome.title"))
                    Text(T("welcome.sub")).font(.body).foregroundStyle(Rasen.ink).padding(.top, 10)
                    if isLarge { button.padding(.top, 20) }
                    example.padding(.top, 24)
                    Text(T("welcome.promise")).font(.subheadline).foregroundStyle(Rasen.mute).padding(.top, 18)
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

    private var example: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            Color.clear
                .frame(width: 96, height: 96)
                .overlay { if let moss = DemoPhoto.moss { Image(uiImage: moss).resizable().scaledToFill() } }
                .overlay(alignment: .bottomLeading) { ExampleTag() }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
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
