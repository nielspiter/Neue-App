import Foundation
import PhotoCore

/// „Alle Daten löschen“: Stücke, Fotos mit Original, Aufnahmen, Tagebuch, jede Einstellung samt Sprache und die tägliche Erinnerung.
/// Es bleiben nur die zufällige Kennung im Schlüsselbund und die Erinnerung an einen laufenden Gratis-Test (`core.trial`);
/// beide nennt der Text der Rückfrage. Stand der Einrichtung und Zustimmung löscht `CoreServices.resetOnboarding()`.
enum DataEraser {
    static let keys = [PracticeReminder.onKey, PracticeReminder.hourKey, PracticeReminder.minuteKey, Instrument.key, AppRecipe.levelKey,
                       AppRecipe.minutesKey, Aussehen.key, AppSprache.key, TunerEngine.a4Key, DemoContent.insertedKey,
                       "core.positiveMoments", "core.reviewAskedVersion", "core.firstOfferShown", LookVariant.storageKey,
                       PultHint.tappedKey]
    /// Kennungen aller Mitteilungen, die diese App plant.
    static let notices = [PracticeReminder.id]

    @MainActor
    static func erase(_ store: PieceStore, tuner: TunerEngine, values: UserDefaults = .standard, cancel: ([String]) -> Void = { Reminders.cancel($0) }) {
        store.deleteAll()
        cancel(notices)
        // Zuerst der Kammerton, denn das Zurücksetzen schreibt ihn selbst noch einmal.
        tuner.setA4(NoteMath.defaultA4)
        for key in keys { values.removeObject(forKey: key) }
        AppSprache.applyToSystem("", defaults: values)
    }
}
