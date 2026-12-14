import SwiftUI
import SwiftData
import PhotoCore

@main
struct MedizinWissenApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: MedizinWissenApp.demoData())
    /// Gewählte Sprache (Ich → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    /// Beispiel-Ergebnis für den Demo-Modus (erfundenes Skript „Diabetes“, Resources/DemoStudy.json).
    static func demoData() -> Data? {
        guard let url = Bundle.main.url(forResource: "DemoStudy", withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    static func demoAnalysis() -> StudyAnalysis? {
        demoData().flatMap { try? JSONDecoder().decode(StudyAnalysis.self, from: $0) }
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .id(language)
        }
        .modelContainer(for: [Deck.self, StudyCard.self])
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

/// Fotos verkleinert als JPEG speichern (nur auf dem Gerät, für „Quelle zeigen“).
enum PhotoStore {
    static func jpeg(_ image: UIImage, maxSide: CGFloat = 1400) -> Data? {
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
