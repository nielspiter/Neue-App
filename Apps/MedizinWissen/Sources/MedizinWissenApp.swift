import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

@main
struct MedizinWissenApp: App {
    @State private var core: CoreServices
    /// Gewählte Sprache (Ich → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""
    /// Eigene Begrüßung vor dem Fragebogen des Kerns.
    @AppStorage(WelcomePage.seenKey) private var welcomeSeen = false
    /// Stand des Einstiegs im Kern (0 = Fragebogen, 1 = Lernplan). „Einführung noch einmal zeigen“ setzt ihn zurück.
    @AppStorage("core.stage") private var stage = 0

    init() {
        ScreenshotSupport.prepare()
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        AppRecipe.applyCoreLanguage()
        _core = State(initialValue: CoreServices(
            config: AppRecipe.config, paywall: AppRecipe.paywall(), demoResult: AppRecipe.demoResult()
        ))
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Zeichnen: Auch die Seiten des Kerns folgen der Sprachwahl der App.
            let _ = AppRecipe.applyCoreLanguage()
            Group {
                if stage == 0, !welcomeSeen {
                    WelcomePage { withAnimation(.easeInOut) { welcomeSeen = true } }
                } else if stage == 0 {
                    // Eigener Fragebogen; danach übernimmt der Kern mit Lernplan und Hauptbereich.
                    PlanQuestions { answers in
                        AppRecipe.apply(answers)
                        withAnimation(.easeInOut) { stage = 1 }
                    }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { AppRecipe.apply($0) },
                        plan: { _, next in PlanView(onContinue: next) },
                        main: { RootView().tint(Palette.ink) }
                    )
                }
            }
            .onChange(of: stage) { _, new in if new == 0 { welcomeSeen = false } }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
            .environment(\.paywallPage, { close in AnyView(TintaPaywall(onClose: close)) })
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall() }
        }
        .modelContainer(for: [Deck.self, StudyCard.self, Review.self, ExamRecord.self])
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

/// Fällige Erinnerungen auch zeigen, wenn die App gerade offen ist: iOS verschluckt sie sonst. Ohne Ton, damit niemand mitten in einer Frage erschrickt.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list])
    }
}
