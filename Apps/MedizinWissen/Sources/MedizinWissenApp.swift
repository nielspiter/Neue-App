import SwiftUI
import SwiftData
import PhotoCore

@main
struct MedizinWissenApp: App {
    @State private var core: CoreServices
    /// Gewählte Sprache (Ich → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    init() {
        ScreenshotSupport.prepare()
        AppRecipe.applyCoreLanguage()
        _core = State(initialValue: CoreServices(
            config: AppRecipe.config, paywall: AppRecipe.paywall(), demoResult: SampleDeck.data()
        ))
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Zeichnen: Auch die Seiten des Kerns folgen der Sprachwahl der App.
            let _ = AppRecipe.applyCoreLanguage()
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView().tint(Palette.accentText) }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .environment(\.onboardingHero, AnyView(WelcomeHero()))
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall() }
        }
        .modelContainer(for: [Deck.self, StudyCard.self, Review.self, ExamRecord.self])
    }
}

/// Bild der Begrüßung: eine Skriptzeile mit Fundklammer, daraus die angekreuzte Antwort.
struct WelcomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Capsule().fill(Palette.line).frame(width: 190, height: 9)
            Capsule().fill(Palette.blueSoft).frame(width: 150, height: 20)
                .overlay(alignment: .leading) { Capsule().fill(Palette.accentText.opacity(0.55)).frame(width: 118, height: 8).padding(.leading, 12) }
                .padding(10)
                .overlay(ClampCorners().stroke(Palette.blue, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)))
            Capsule().fill(Palette.line).frame(width: 160, height: 9)
            HStack(spacing: 10) {
                ForEach(0..<5, id: \.self) { i in Kaestchen(state: i == 1 ? .crossed : .empty, size: 26) }
            }
            .padding(.top, 6)
        }
        .padding(22)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityHidden(true)
    }
}

/// Fach als Text (Schlüssel aus dem Proxy-Rezept).
enum Subjects {
    static let all = ["anatomy", "physiology", "biochemistry", "pathology", "pharmacology", "internal_medicine", "surgery",
                      "neurology", "pediatrics", "gynecology", "psychiatry", "microbiology", "nursing", "emergency", "other"]

    static func title(_ id: String) -> String {
        switch id {
        case "anatomy": return T("subject.anatomy")
        case "physiology": return T("subject.physiology")
        case "biochemistry": return T("subject.biochemistry")
        case "pathology": return T("subject.pathology")
        case "pharmacology": return T("subject.pharmacology")
        case "internal_medicine": return T("subject.internal_medicine")
        case "surgery": return T("subject.surgery")
        case "neurology": return T("subject.neurology")
        case "pediatrics": return T("subject.pediatrics")
        case "gynecology": return T("subject.gynecology")
        case "psychiatry": return T("subject.psychiatry")
        case "microbiology": return T("subject.microbiology")
        case "nursing": return T("subject.nursing")
        case "emergency": return T("subject.emergency")
        default: return T("subject.other")
        }
    }
}

/// Fotos verkleinert als JPEG speichern (nur auf dem Gerät). Groß genug, dass die Stelle im Foto wiedergefunden wird.
enum PhotoStore {
    static func jpeg(_ image: UIImage, maxSide: CGFloat = 2048) -> Data? {
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return small.jpegData(compressionQuality: 0.6)
    }
}
