import SwiftUI
import PhotoCore

/// Vor dem Fragebogen: der Teller, um den sich alles dreht, mit einem leeren Platz. Dann die Fragen am Teller, danach der Kern.
struct AppEntry<Content: View>: View {
    /// Schlüssel des Kerns: 0 = Fragebogen, 1 = Ziele, 2 = fertig.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage("gruen.welcomeSeen") private var seen = false
    /// Fertige Antworten: Ziele berechnen, dann geht es zu den Richtwerten.
    let onAnswers: (OnboardingAnswers) -> Void
    @ViewBuilder var content: () -> Content

    /// Wer schon mitten im Fragebogen war oder eine bestimmte Frage fotografiert, landet dort und nicht wieder am Anfang.
    private var isMidway: Bool {
        UserDefaults.standard.integer(forKey: "core.onboarding.index") > 0 || UserDefaults.standard.object(forKey: "shotQuestion") != nil
    }

    var body: some View {
        Group {
            if stage == 0, !seen, !isMidway {
                WelcomeView { withAnimation(.easeInOut) { seen = true } }
            } else if stage == 0 {
                PlateQuestions(questions: AppRecipe.questions) { answers in
                    OnboardingStore.save(answers)
                    onAnswers(answers)
                    withAnimation(.easeInOut) { stage = 1 }
                }
            } else {
                content()
            }
        }
        .onChange(of: stage, initial: true) { _, new in
            // „Fragebogen neu beantworten“ und „Alles löschen“ beginnen wieder hier.
            if new != 0 { seen = false }
        }
    }
}

struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if typeSize.isAccessibilitySize {
                    texts
                    plate(150).frame(maxWidth: .infinity).padding(.vertical, 28)
                } else {
                    // Der Teller ist größer als der Bildschirm und läuft oben und seitlich hinaus.
                    Color.clear
                        .frame(height: 440)
                        .overlay(alignment: .bottom) { plate(262) }
                    texts.padding(.top, 38)
                }
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.bottom, typeSize.isAccessibilitySize ? Gruen.tail : 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(fade: 16) {
                Button(T("welcome.next"), action: onContinue).buttonStyle(PlateButtonStyle())
            }
        }
        .background(Gruen.page.ignoresSafeArea())
        .overlay { statusGround }
    }

    /// Uhrzeit und Signal stehen auf ruhigem Grund, nicht auf dem Essen; darunter läuft er weich in den Teller aus.
    private var statusGround: some View {
        GeometryReader { area in
            let top = area.safeAreaInsets.top
            let stops: [Gradient.Stop] = [
                .init(color: Gruen.page, location: 0),
                .init(color: Gruen.page, location: 0.7),
                .init(color: Gruen.page.opacity(0), location: 1)
            ]
            LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
                .frame(height: top + 20)
                .offset(y: -top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 9) {
            PageTitle(T("welcome.title"))
            Text(T("welcome.sub")).foregroundStyle(Gruen.ink).fixedSize(horizontal: false, vertical: true)
            SmallPrint(T("welcome.note"))
        }
    }

    private func plate(_ radius: CGFloat) -> some View {
        PlateView(radius: radius, fields: SamplePlate.fields, pictures: SamplePlate.pictures, motifs: SamplePlate.motifs,
                  gap: radius > 200 ? 7 : 5, plus: [.iodine], plusRadius: radius * 0.1, plusAt: 0.54)
            .overlay {
                Text(Nutrient.iodine.title)
                    .font(.system(size: radius * 0.084, weight: .semibold))
                    .foregroundStyle(Gruen.ink)
                    .offset(x: radius * 0.4, y: radius * 0.43)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("welcome.plate"))
            .accessibilityAddTraits(.isImage)
    }
}
