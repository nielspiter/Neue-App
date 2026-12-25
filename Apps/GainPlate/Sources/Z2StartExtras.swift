import SwiftUI
import PhotoCore

/// GP-0120: restliche Einstiegs-Seiten im Fragebogen der neuen Oberfläche (Stufe 2): „Sprache“ direkt nach dem
/// Willkommen und „Wie bist du auf GainPlate gekommen?“ vor der Frage nach anderen Apps. Nur vorhandene Fragearten des
/// Kerns (Auswahl), der Kern bleibt unverändert.
///
/// Datenschutz: Beide Antworten liegen wie alle Fragebogen-Antworten nur in `OnboardingStore` auf dem iPhone. Sie gehen
/// nie an den Vermittler (die Anfragen an die KI tragen nur Foto oder Text und `Recipe.analysisContext`, Test), stehen
/// nicht im Plan und nicht im Export. Enthalten sind sie in der eigenen Sicherung (`BackupSettings.coreKeys` enthält alle
/// Fragebogen-Antworten) und, wie alle App-Daten, in der iCloud- oder Computer-Sicherung des iPhones; der Text sagt beides.
/// „Fragen neu beantworten“ und „Alles löschen“ setzen sie über `core.resetOnboarding()` mit zurück.
///
/// Bitte um Bewertung nach dem fertigen Plan: nicht eingebaut. Der vorhandene Weg im Kern (`reviewPrompt(core:isBusy:)`)
/// fragt erst nach vier gelungenen Momenten und nur im Hauptbereich; ohne Kernänderung lässt er sich nicht nach dem Plan
/// auslösen. Vorschlag für den Kern steht im Pull Request.
enum Z2StartExtras {
    static let languageID = "language"
    static let sourceID = "source"
    /// Neue Antworten dieses Pakets.
    static let answerIDs: [String] = [languageID, sourceID]
    static let sourceRaws: [String] = ["appStore", "friends", "social", "video", "web", "other"]

    enum LanguageChoice {
        static let keep = "keep"
        static let settings = "settings"
    }

    /// Ablage des Kerns für die Fragebogen-Antworten (wie `FirstStart.coreIndexKey`; nur gelesen).
    static let coreAnswersKey = "core.onboarding.answers"

    /// Neue Oberfläche und Stufe 2 an (nie den Schlüssel roh lesen, Test D237).
    static func isActive(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Seite „Sprache“: zeigt die aktuelle Sprache der App; „Sprache ändern“ öffnet die iPhone-Einstellungen der App
    /// (wie die Profil-Zeile D269, `Z2LanguageRow`). Gespeichert wird nur, welcher Knopf getippt wurde.
    static func languagePage(active: @escaping () -> Bool = { Z2StartExtras.isActive() },
                             languageName: String = Z2LanguageRow.currentName()) -> OnboardingQuestion {
        OnboardingQuestion(
            id: languageID, title: T("gp120.lang.title"), subtitle: T("gp120.lang.sub"),
            kind: .choice([
                OnboardingOption(LanguageChoice.keep, title: T("gp120.lang.keep", languageName), systemImage: "checkmark"),
                OnboardingOption(LanguageChoice.settings, title: T("gp120.lang.change"), subtitle: T("gp120.lang.change.sub"),
                                 systemImage: "globe")
            ]),
            isVisible: { _ in active() }
        )
    }

    /// Seite „Wie bist du auf GainPlate gekommen?“: freiwillig, ändert den Plan nicht, wird nie gesendet.
    /// GP-0196: Antwort ohne Wirkung, darum in Stufe 2 ausgeblendet, solange `Z2StartTrim` an ist.
    static func sourcePage(active: @escaping () -> Bool = { Z2StartExtras.isActive() },
                           trimmed: @escaping () -> Bool = { Z2StartTrim.hides(stage2: true) }) -> OnboardingQuestion {
        OnboardingQuestion(
            id: sourceID, title: T("gp120.source.title"), subtitle: T("gp120.source.sub"),
            kind: .choice([
                OnboardingOption("appStore", title: T("gp120.source.appStore"), systemImage: "square.grid.2x2"),
                OnboardingOption("friends", title: T("gp120.source.friends"), systemImage: "person.2"),
                OnboardingOption("social", title: T("gp120.source.social"), systemImage: "bubble.left.and.bubble.right"),
                OnboardingOption("video", title: T("gp120.source.video"), systemImage: "play.rectangle"),
                OnboardingOption("web", title: T("gp120.source.web"), systemImage: "magnifyingglass"),
                OnboardingOption("other", title: T("gp120.source.other"), systemImage: "ellipsis.circle")
            ]),
            isSkippable: true,
            isVisible: { _ in active() && !trimmed() }
        )
    }

    /// Soll die App jetzt die iPhone-Einstellungen öffnen? Nur, wenn die gespeicherte Antwort gerade zu „Sprache ändern“
    /// gewechselt ist (der Kern speichert nach jedem Weiter) und die Seite in dieser Oberfläche gezeigt wird.
    static func opensSettings(old: Data, new: Data, active: Bool) -> Bool {
        guard active else { return false }
        return decode(new)[languageID] == LanguageChoice.settings && decode(old)[languageID] != LanguageChoice.settings
    }

    static func decode(_ data: Data) -> OnboardingAnswers {
        (try? JSONDecoder().decode(OnboardingAnswers.self, from: data)) ?? OnboardingAnswers()
    }
}

/// Öffnet nach „Sprache ändern“ im Fragebogen die iPhone-Einstellungen der App (dort stellt man die Sprache je App um).
/// Ändert die Person dort die Sprache, startet iOS die App neu, und der Fragebogen geht an der nächsten Seite weiter.
private struct Z2LanguageStepOpener: ViewModifier {
    @AppStorage(Z2StartExtras.coreAnswersKey) private var answersData: Data = Data()
    @Environment(\.openURL) private var openURL

    func body(content: Content) -> some View {
        content.onChange(of: answersData) { old, new in
            guard Z2StartExtras.opensSettings(old: old, new: new, active: Z2StartExtras.isActive()),
                  let url = URL(string: UIApplication.openSettingsURLString) else { return }
            openURL(url)
        }
    }
}

extension View {
    /// GP-0120: am Einstieg der App anbringen (`GainPlateApp`).
    func z2LanguageStepOpener() -> some View { modifier(Z2LanguageStepOpener()) }
}
